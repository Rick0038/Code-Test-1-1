# 06: Helper script

**Branch:** built together with 04 and 05 on `feature/04-s3-policy`

## What
`scripts/tf.sh`, a thin wrapper around Terraform, plus `offline_override.tf.example` and [docs/running.md](../../docs/running.md) with the plain commands.

## Why
The LocalStack endpoints, fake keys and `tfvars` path are easy to get wrong by hand.

## Decisions
| Question | Choice |
|----------|--------|
| Language | Bash |
| Shape | Thin wrapper: `tf.sh <env> <command>` |
| Environments | `localstack` only, so it cannot reach real AWS |
| Offline mode in the script | No. The plain commands cover the dummy-credential plan. |
| Extra commands | None |
| Platform | Written for Linux, tested only on Linux |

## Behaviour
- Stops with a clear message for a missing argument, unknown environment, missing `tfvars` or unreachable LocalStack.
- Sets `AWS_ENDPOINT_URL`, `AWS_ENDPOINT_URL_S3` and fake keys. S3 needs its own `s3.localhost.localstack.cloud` address, or bucket requests return 500.
- Adds `-var-file` to the commands that take it. Anything else passes through to Terraform.

## Checked (2026-12-15, Debian 13, Terraform 1.17.3)
- The four error messages above appear as expected.
- `apply`: 8 added. Second `plan`: no changes. `destroy`: 8 destroyed.
- `terraform test`: 10 passed.
- Dummy-credential plan with plain commands: 8 to add.
