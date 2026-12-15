# Example app: nginx that uses the bucket

A small example of a service using the role and bucket this project creates. It is not part of the Terraform code.

> Not tested: we had no Kubernetes cluster. The YAML has not been applied anywhere, and its script has not been run.

## What it does

When the pod starts:

1. An init container (AWS CLI) **writes** a page to `s3://<bucket>/nginx-example/index.html`.
2. The same container **reads** it back into a shared folder.
3. nginx serves that page.

If the page appears, the pod can both write and read its bucket, using no access keys. That is all the role allows, so the example does nothing else.

| File | What it is |
|------|------------|
| [00-namespace.yaml](00-namespace.yaml) | The namespace |
| [01-serviceaccount.yaml](01-serviceaccount.yaml) | The service account, with the role ARN annotation |
| [02-configmap.yaml](02-configmap.yaml) | Bucket name, region and the init script |
| [03-deployment.yaml](03-deployment.yaml) | One nginx pod, running as the service account |

## Use it

1. Run `terraform apply` and take the two values (see [connect-pod.md](../docs/connect-pod.md)):

   ```bash
   terraform output -json role_arns
   terraform output -json bucket_names
   ```

2. Put them in the files:
   - role ARN: `01-serviceaccount.yaml`
   - bucket name and region: `02-configmap.yaml`

   The namespace and service account name already match the example `tfvars`. If you use other names, change them in every file.

3. Apply and look at the page:

   ```bash
   kubectl apply -f app-example/
   kubectl rollout status deployment/nginx-example -n payments
   kubectl port-forward -n payments deploy/nginx-example 8080:8080
   ```

   Open <http://localhost:8080>. It should show `Hello from s3://<your bucket>`.

4. If the pod stays in `Init`, read the init container's log:

   ```bash
   kubectl logs -n payments deploy/nginx-example -c publish-page
   ```

   The troubleshooting table in [connect-pod.md](../docs/connect-pod.md) explains the usual errors.

5. Remove it: `kubectl delete -f app-example/`. The page stays in the bucket, because the role cannot delete. Empty the bucket yourself before `terraform destroy`.
