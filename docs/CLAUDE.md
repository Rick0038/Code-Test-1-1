# Instructions for the AI assistant

Terraform that gives one Kubernetes service account read/write access to the objects of its own S3 bucket. Paths are from the repository root. The task is in `Question/`, the plan in `Plan/PLAN.md`, the documents in `docs/`.

## Workflow
- One feature from the plan per branch and pull request. Merge with a merge commit.
- Build only what the feature README lists. A small finished solution beats a big one.
- Before a commit: `terraform fmt -check -recursive`, `terraform validate` and `terraform test`.
- Commit and push only when asked.
- Test only in the `localstack` environment.

## Coding style
- Modules do one job: `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`. No provider or backend blocks in modules.
- The root only wires modules together. No hard-coded values.
- Environments differ only in the files under `envs/<env>/`.
- Every variable has a type and a description, plus validation where input can be wrong. Every output has a description.
- `snake_case` in Terraform, `kebab-case` for AWS resource names and folders.
- Common tags come from `default_tags`. Resources add `Team`.
- IAM policies use `aws_iam_policy_document`. Least privilege: no `*` actions or resources.
- `for_each`, not `count`.
- Bash scripts start with `set -euo pipefail`.

## Safety
- Never commit tokens, state files or real `tfvars`. Every ignored file a person creates has a `.example` copy.
- Do not apply to a real AWS account.
