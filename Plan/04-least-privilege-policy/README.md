# 04: Least-privilege S3 policy

**Branch:** `feature/04-s3-policy`

## What
An inline policy inside `modules/irsa-s3-role`, built with `aws_iam_policy_document`.

## Why
This is the "what" half of least privilege. It is the main point of the exercise.

## Details

| Allowed action | Purpose |
|----------------|---------|
| `s3:GetObject` | Read |
| `s3:PutObject` | Write, including multipart upload |
| `s3:AbortMultipartUpload` | Clean up a failed large upload |

Resource: `<bucket_arn>/*`, which means objects only. No `*` actions and no other resources.

Not granted:

| Action | Effect on the service | To change it |
|--------|-----------------------|--------------|
| `s3:DeleteObject` | Cannot delete | Add the action, if the team needs it |
| `s3:ListBucket` | Cannot list keys. Reading a missing key returns 403, not 404. | It is a bucket permission, and the task says objects |

An inline policy is used because it belongs to one role and is removed with it.

## Done when
The plan shows exactly these three actions on `<bucket>/*`.

## Checked (2026-12-15)
- `terraform fmt -check` and `validate` pass.
- [LocalStack](../../docs/localstack.md) apply: 1 policy added, a second plan shows no changes.
- Policy read back: only these three actions, resource `arn:aws:s3:::payments-000000000000/*`.
- Not checked: that other access is denied. IAM enforcement was not turned on in our LocalStack.
