# Least-privilege bucket access

Terraform that lets one Kubernetes service account on EKS read and write the objects in its team's own S3 bucket, and nothing else (IRSA).

**Start with [the notes](docs/NOTES.md):** how to run it, the decisions, AI usage and next improvements.

## Documents

| Document | What is in it |
|----------|---------------|
| [Notes](docs/NOTES.md) | One-page summary of the exercise |
| [Install and run](docs/running.md) | Step by step for Linux and Windows: plan only, LocalStack, real AWS |
| [Example app](app-example/README.md) | A small nginx pod that uses the bucket, as YAML |
| [Connect your service](docs/connect-pod.md) | After apply: how the pod gets access and the bucket name |
| [Design](docs/design.md) | Diagrams: access flow, resources, code structure, testing |
| [Saved plan](docs/plan-output.txt) | `terraform plan` output, made with dummy credentials |
| [LocalStack setup](docs/localstack.md) | How the code was tested in a Linux VM |
| [Remote state](docs/remote-state.md) | Designed, not built |
| [Plan](Plan/PLAN.md) | The work split into features, one document each |
| [AI instructions](docs/CLAUDE.md) | The instruction file used with the AI assistant |
| [The exercise](Question/CLOUD-1_-_Least-privilege_bucket_access.pdf) | The task as received |

## Code

| Path | What it is |
|------|------------|
| [main.tf](main.tf), [variables.tf](variables.tf), [outputs.tf](outputs.tf) | Root: calls the modules once per team |
| [modules/s3-bucket](modules/s3-bucket/) | One secure bucket |
| [modules/irsa-s3-role](modules/irsa-s3-role/) | One role and its S3 policy |
| [app-example](app-example/) | Example Kubernetes YAML, not part of the Terraform |
| [envs](envs/) | Example `tfvars`: `localstack` (used) and `dev` (shows a real account) |
| [tests](tests/) | `terraform test`: input rules and least privilege |
| [scripts/tf.sh](scripts/tf.sh) | Helper for LocalStack, Linux only |
