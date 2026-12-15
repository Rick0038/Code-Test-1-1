# 03: IAM role module (IRSA)

**Branch:** `feature/03-iam-role`

## What
The module `modules/irsa-s3-role`: one IAM role per team, assumable only by that team's Kubernetes service account.

## Why
This is the "who" half of least privilege. A wrong trust policy would let any pod in the cluster use the bucket.

## Details

| Module input | Module output |
|--------------|---------------|
| `team_name`, `namespace`, `service_account_name`, `oidc_provider_arn`, `bucket_arn`, `tags` | `role_arn`, `role_name` |

- The cluster's OIDC provider already exists (one per cluster, owned by the platform team).
- The issuer host is taken from the ARN, so the two values cannot disagree.
- Trust policy: action `sts:AssumeRoleWithWebIdentity`, with `StringEquals` on both:
  - `<issuer>:sub` = `system:serviceaccount:<namespace>:<service_account_name>`
  - `<issuer>:aud` = `sts.amazonaws.com`
- `StringEquals`, never `StringLike`, so no wildcard can widen access.
- Role name: `<team>-s3-access`.
- Root output: `role_arns`, a map of team to role ARN.

The service team then adds this to their service account (it goes in the notes):

```yaml
eks.amazonaws.com/role-arn: <role ARN>
```

## Done when
The plan shows the trust policy with the exact `sub` and `aud` values.

## Assumption
IAM role names are unique across an account, and bucket names include only the team and account. So this expects one environment or cluster per AWS account. Two clusters in one account would need the environment in both names.

## Checked (2026-12-15)
- `terraform fmt -check` and `validate` pass.
- [LocalStack](../../docs/localstack.md) apply: 1 role added, a second plan shows no changes.
- Trust policy read back: `StringEquals` on `sub` = `system:serviceaccount:payments:payments-api` and `aud` = `sts.amazonaws.com`.
- Not checked: that another service account is refused. That needs a real cluster.
