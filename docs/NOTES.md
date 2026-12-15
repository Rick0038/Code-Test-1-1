# Notes: least-privilege bucket access

Terraform that gives one Kubernetes service account read and write access to the objects in its team's own S3 bucket, using IRSA.

## How to run

Needs Terraform 1.11 or newer. Run from the project folder, in a fresh clone with no local state. No AWS account is needed:

```bash
cp offline_override.tf.example offline_override.tf      # dummy credentials
terraform init
terraform validate
terraform plan -var-file=envs/localstack/terraform.tfvars.example
terraform test
rm offline_override.tf
```

The plan I got is in [plan-output.txt](plan-output.txt), made this way with dummy credentials. I also applied and destroyed it on LocalStack. More: [running](running.md), [design and diagrams](design.md).

Next team: add one entry to `teams` in the `tfvars`. The service account then needs the annotation `eks.amazonaws.com/role-arn: <role ARN>`: see [connect-pod.md](connect-pod.md).

## Main steps

One pull request per step: project setup, bucket module, IRSA role, S3 policy with input validation and a helper script, remote state design, docs. The plan is in [Plan/](../Plan/PLAN.md).

## Assumptions and decisions

- **IRSA, not Pod Identity:** the "only this service account" rule is visible in the trust policy. The cluster's OIDC provider already exists.
- **Read and write** means `GetObject`, `PutObject` and `AbortMultipartUpload`. No delete and no list, so reading a missing key returns 403.
- **One cluster or environment per AWS account:** bucket (`<team>-<account_id>`) and role (`<team>-s3-access`) names carry no environment. The bucket is in the cluster's account, which is read from the OIDC ARN.
- **Bucket:** private, SSE-S3, versioned, TLS only. No KMS key. `force_destroy` is off.
- **No public modules:** the code is small, and the permissions stay visible.
- **State is local.** Remote state is [designed, not built](remote-state.md): it was not asked for.
- **Helper script** [`scripts/tf.sh`](../scripts/tf.sh) is an extra, for LocalStack, tested only on Linux.
- **Not proven:** that other access is refused. LocalStack was not enforcing IAM and there was no real cluster.

## How AI was used

- **Tool:** Claude Code, for the plan, the Terraform, tests, script, docs and test environment setup.
- **My direction:** one feature per pull request; LocalStack in a Linux VM; a small Linux script for LocalStack only, without the offline mode and extra commands first planned; remote state cut to a design; no automatic commits.
- **Fixed along the way:** the first LocalStack commands it gave had no separate S3 endpoint, so bucket creation hung on HTTP 500 errors.
- **Checks:** `fmt`, `validate`, 10 `terraform test` cases, dummy-credential plan, LocalStack apply with read-back of the settings and a no-change second plan.

## Improvements, most valuable first

1. Test from a pod on a real cluster that allowed calls work and all others are refused.
2. Remote state with locking, as designed.
3. CI running `fmt`, `validate`, `test` and a security scan.
4. Permissions boundary on the roles.
5. Environment in bucket and role names, then KMS keys, lifecycle rules and access logging.
