# 02: S3 bucket module

**Branch:** `feature/02-s3-bucket`

## What
The module `modules/s3-bucket`, the root code that calls it once per team, and the first `tfvars` example.

## Why
The bucket is what the role and policy point at.

## Details
`envs/dev/terraform.tfvars.example`:

```hcl
aws_region  = "eu-west-1"
environment = "dev"

oidc_provider_arn = "arn:aws:iam::111122223333:oidc-provider/oidc.eks.eu-west-1.amazonaws.com/id/<id>"

teams = {
  payments = { # the key is the team name
    namespace            = "payments"
    service_account_name = "payments-api"
  }
}
```

| Module input | Module output |
|--------------|---------------|
| `team_name`, `account_id`, `tags` | `bucket_name`, `bucket_arn` |

`account_id` comes from the OIDC ARN. The `oidc_provider_arn` variable is added here for that reason.

| Bucket setting | Why |
|----------------|-----|
| Block all public access | The data is private |
| Object ownership: bucket owner enforced | Turns ACLs off |
| Default encryption SSE-S3 | Encrypted at rest |
| Versioning on | An overwrite can be undone |
| Bucket policy denying non-TLS requests | Encrypted in transit |

`force_destroy` stays false, so a bucket with data cannot be deleted by accident.

Root output: `bucket_names`, a map of team to bucket name.

## Done when
- `terraform validate` passes.
- The module has no provider block and no hard-coded names.

## Checked (2026-12-15)
- `terraform fmt -check` and `validate` pass.
- Plan with dummy credentials: 6 to add, bucket `payments-111122223333`.
- [LocalStack](../../docs/localstack.md) apply: 6 added, a second plan shows no changes. Read back: public access blocked, bucket owner enforced, AES256, versioning enabled, TLS-only policy.
