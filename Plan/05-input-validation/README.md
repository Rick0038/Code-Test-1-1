# 05: Input validation and tests

**Branch:** built together with 04 on `feature/04-s3-policy`

## What
`validation` blocks in the modules, plus `tests/validation.tftest.hcl`.

## Why
The exercise requires that impossible input fails at plan time with a message that says what to fix. The tests prove it.

## Details

Each rule lives in the module that uses the input, so it still applies when another project reuses the module.

| Input | Rule |
|-------|------|
| Team name | 3 to 40 characters: lowercase letters, digits, hyphens. Starts and ends with a letter or digit. No reserved S3 prefix (`xn--`, `sthree-`, `amzn-s3-demo-`). |
| Namespace | Kubernetes label: up to 63 characters, lowercase letters, digits, hyphens |
| Service account name | Kubernetes name: up to 253 characters, lowercase letters, digits, hyphens, dots |
| OIDC provider ARN | An EKS OIDC provider ARN with a 12-digit account ID |

The 40-character limit keeps the bucket name (limit 63) and the role name (limit 64) valid.

Each message names the input, the bad value and the rule. Example:

> Team name "Pay_Team" is not valid for a bucket name. Use 3-40 lowercase letters, digits or hyphens, for example "pay-team".

Tests use `mock_provider`, so they need no AWS account: one good case, and one failing case per rule. Each test run points at the module it checks.

## Done when
`terraform test` passes.

## Added while building
- `account_id` must be 12 digits.
- `bucket_arn` must name one bucket. A wildcard here would widen the policy.
- `oidc_provider_arn` is also checked at the root, because the root reads the account ID from it.
- One test asserts the least-privilege result: the three actions, the object-only resource and the single service account.

## Checked (2026-12-15)
- `terraform test`: 10 passed, 0 failed.
- A team named `Pay_Team` and an ARN of `not-an-arn` stop `terraform plan` with the messages above.
- Valid input on LocalStack: no changes.
