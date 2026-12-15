# 01: Project setup

**Branch:** `feature/01-project-setup`

## What
The empty but safe skeleton of the project.

## Why
The ignore rules must exist before any secret or state file does. A token committed once stays in git history, and we submit the `.git` folder.

## Details
- Folders from section 3 of the [master plan](../PLAN.md) appear with their first file. Git does not keep empty folders.
- `.gitignore` as described in section 6.
- `variables.tf` with `aws_region` and `environment`, which the provider needs.
- `.gitattributes` with `*.sh text eol=lf`. Windows line endings break bash scripts.
- `.env.example` with `LOCALSTACK_AUTH_TOKEN=replace-me`.
- `versions.tf`: Terraform `>= 1.11`, AWS provider pinned to one major version (latest at build time).
- `providers.tf`: region and `default_tags`. No credentials in code.
- `CLAUDE.md`: the coding style from section 4, for the AI assistant. The exercise asks us to keep it in the repo.
- This `Plan/` folder.

## Done when
- `terraform init` works.
- `git check-ignore .env envs/localstack/terraform.tfvars offline_override.tf` lists all three.
