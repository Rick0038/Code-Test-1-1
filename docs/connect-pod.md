# Connect your service to its bucket

What to do after `terraform apply`, so your pod can read and write.

> Not tested: we had no real EKS cluster. The steps follow how [IRSA](https://docs.aws.amazon.com/eks/latest/userguide/iam-roles-for-service-accounts.html) works on EKS.

## The idea

You never create or copy an access key. The pod needs only two settings:

| Setting | From Terraform output | Goes into | Used by |
|---------|-----------------------|-----------|---------|
| Role ARN | `role_arns` | Annotation on the service account | EKS and the AWS SDK |
| Bucket name | `bucket_names` | Environment variable of the app | Your code |

Neither is a secret.

```mermaid
sequenceDiagram
    participant K as EKS
    participant P as Your pod
    participant S as AWS STS
    participant B as Your bucket
    K->>P: At pod start: add role ARN and a signed token file
    P->>S: SDK sends the token and asks for the role
    S-->>P: Temporary credentials
    P->>B: Read and write objects
```

The namespace and service account name in Kubernetes **must match exactly** what you put in `teams` in your `tfvars`. Otherwise AWS refuses the role.

## Step 1: get the two values

```bash
terraform output -json role_arns
terraform output -json bucket_names
```

Example result for the team `payments`:

```
{"payments":"arn:aws:iam::111122223333:role/payments-s3-access"}
{"payments":"payments-111122223333"}
```

## Step 2: give them to the service

A complete, runnable version of this is in [app-example](../app-example/README.md).

Save as `payments.yaml`, replacing the ARN, bucket, region and image:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: payments-api            # = service_account_name in tfvars
  namespace: payments           # = namespace in tfvars
  annotations:
    eks.amazonaws.com/role-arn: arn:aws:iam::111122223333:role/payments-s3-access
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: payments
spec:
  replicas: 1
  selector:
    matchLabels: { app: payments-api }
  template:
    metadata:
      labels: { app: payments-api }
    spec:
      serviceAccountName: payments-api   # without this line the pod gets no role
      containers:
        - name: app
          image: <your image>
          env:
            - name: BUCKET_NAME
              value: payments-111122223333
            - name: AWS_REGION
              value: eu-west-1
```

```bash
kubectl create namespace payments   # only if it does not exist
kubectl apply -f payments.yaml
```

If the service account and deployment already exist, add only the annotation, then restart the pods. EKS adds the token when a pod **starts**, so running pods do not change:

```bash
kubectl annotate serviceaccount payments-api -n payments eks.amazonaws.com/role-arn=<role ARN>
kubectl rollout restart deployment payments-api -n payments
```

## Step 3: use it in the code

Create the client with no keys. A current AWS SDK finds the token by itself. Example in Python:

```python
import os
import boto3

s3 = boto3.client("s3")
bucket = os.environ["BUCKET_NAME"]

s3.put_object(Bucket=bucket, Key="hello.txt", Body=b"hello")
print(s3.get_object(Bucket=bucket, Key="hello.txt")["Body"].read())
```

Remove any `AWS_ACCESS_KEY_ID` or `AWS_SECRET_ACCESS_KEY` from the pod. The SDK would use them instead of the role.

## Step 4: check it

EKS should have added these two variables:

```bash
kubectl exec -n payments deploy/payments-api -- env | grep -E "AWS_ROLE_ARN|AWS_WEB_IDENTITY_TOKEN_FILE"
```

For a full check, start a throwaway pod with the AWS CLI on the same service account:

```bash
kubectl run s3-check -n payments --image=public.ecr.aws/aws-cli/aws-cli \
  --overrides='{"spec":{"serviceAccountName":"payments-api"}}' --command -- sleep 600
kubectl wait -n payments --for=condition=Ready pod/s3-check
kubectl exec -n payments -it s3-check -- sh
```

Inside the pod:

```bash
B=payments-111122223333
aws sts get-caller-identity          # must show payments-s3-access
echo hello > /tmp/a.txt
aws s3 cp /tmp/a.txt s3://$B/a.txt   # works
aws s3 cp s3://$B/a.txt /tmp/b.txt   # works
aws s3 ls s3://$B                    # must fail: listing is not granted
aws s3 rm s3://$B/a.txt              # must fail: delete is not granted
```

```bash
kubectl delete pod s3-check -n payments
```

## If it does not work

| What you see | Likely cause | Fix |
|--------------|--------------|-----|
| The two variables are missing | No annotation, no `serviceAccountName`, or the pod is older than the annotation | Fix, then restart the pods |
| `Not authorized to perform sts:AssumeRoleWithWebIdentity` | Namespace or service account name differs from `tfvars`, or wrong OIDC provider ARN | Compare them, then `terraform apply` |
| `get-caller-identity` shows the node's role | The SDK did not use the token | Check the variables, and use a current SDK |
| `AccessDenied` on list or delete | Expected | Not granted on purpose |
| `AccessDenied` when reading | The key may not exist: without list permission, S3 answers 403, not 404 | Check the key name |

## Why Terraform does not do this step

The task asks for the AWS side. Kubernetes objects belong to the service team, who usually deploy them with Helm or GitOps. Adding them here would also mean giving Terraform access to the cluster.
