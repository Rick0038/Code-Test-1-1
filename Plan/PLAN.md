# CLOUD-1: Least-privilege bucket access (master plan)

## 1. Goal in one line

A team's Kubernetes service can read and write objects in its own S3 bucket, and nothing else in the AWS account. Adding the next team takes a few lines.

```
Pod (service account) --> IAM role (only that service account) --> objects in the team's bucket
```

## 2. Features, in order

One feature = one branch = one pull request. We merge it before starting the next.

| # | Feature | Branch | What you get after merge |
|---|---------|--------|--------------------------|
| 01 | [Project setup](01-project-setup/README.md) | `feature/01-project-setup` | Folders, ignore rules, `.example` files, `CLAUDE.md` |
| 02 | [S3 bucket module](02-s3-bucket/README.md) | `feature/02-s3-bucket` | A secure bucket per team |
| 03 | [IAM role module (IRSA)](03-iam-role-irsa/README.md) | `feature/03-iam-role` | A role only one service account can assume |
| 04 | [Least-privilege policy](04-least-privilege-policy/README.md) | `feature/04-s3-policy` | Object read/write on that bucket only |
| 05 | [Input validation and tests](05-input-validation/README.md) | `feature/05-validation` | Bad input fails at plan time with a clear message |
| 06 | [Helper scripts](06-helper-scripts/README.md) | `feature/06-scripts` | One command per task, per environment |
| 07 | [Remote state](07-remote-state/README.md) | `feature/07-remote-state` | Encrypted, versioned, locked state bucket |
| 08 | [Testing and plan evidence](08-testing/README.md) | `feature/08-testing` | Saved plan, test apply and lock test on LocalStack |
| 09 | [Notes and submission](09-notes-and-submission/README.md) | `feature/09-notes` | `NOTES.md` and the final archive |

## 3. Target layout

```
.
├── modules/
│   ├── s3-bucket/                # one secure bucket
│   └── irsa-s3-role/             # one role + its bucket policy
├── bootstrap/state/              # separate Terraform: creates the state bucket
├── envs/
│   ├── dev/                      # terraform.tfvars + backend.hcl (and .example copies)
│   └── localstack/               # same files, for LocalStack
├── scripts/
│   ├── tf.sh                     # init, plan, apply for one environment
│   ├── bootstrap-state.sh        # creates the state bucket, writes backend.hcl
│   └── check.sh                  # fmt, validate, test
├── main.tf                       # wires the modules, once per team
├── variables.tf  outputs.tf  providers.tf  versions.tf  backend.tf
├── offline_override.tf.example   # plan with dummy credentials, no backend bucket
├── tests/validation.tftest.hcl
├── docs/plan-output.txt
├── .env.example
├── NOTES.md
└── CLAUDE.md
```

## 4. Coding style

- **Modules** are small and do one job. A module has `main.tf`, `variables.tf`, `outputs.tf` and `versions.tf`. It has no provider or backend blocks.
- **The root** only wires modules together. No hard-coded values.
- **Environments** differ only in their `tfvars` and backend file. The code is the same for all. A new environment is a new folder in `envs/`.
- **Variables** always have a type and a description, plus validation where input can be wrong.
- **Outputs** always have a description.
- **Names** use `snake_case` in Terraform and `kebab-case` for AWS resources and folders.
- **Tags** are set once, with `default_tags` on the provider: `Project`, `Environment`, `ManagedBy`. Resources add `Team`.
- **IAM policies** are built with `aws_iam_policy_document`, not JSON strings.
- **Loops** use `for_each`, not `count`, so removing one team does not shift the others.
- **Formatting** is `terraform fmt`. Scripts are bash with `set -euo pipefail`.

## 5. Key decisions

| Decision | Choice | Why |
|----------|--------|-----|
| Pod to AWS identity | IRSA (OIDC) | The "only this service account" rule is visible in the trust policy. Needs no EKS resources, so it is easy to plan and test. |
| Public modules | None | The code is small. A public module would add review work and hide the permissions. |
| Reuse | `for_each` over a `teams` map | The next team is one new entry in `tfvars`. |
| Bucket name | `<team>-<account_id>` | Bucket names are global, so the account ID avoids clashes. |
| Account ID source | Read from the OIDC provider ARN | No extra input, and no AWS call that would break an offline plan. |
| Permissions | `GetObject`, `PutObject`, `AbortMultipartUpload` | "Read and write objects". No delete and no list. |
| Encryption | SSE-S3 | A customer KMS key adds key permissions and cost. |
| State | S3 backend with `use_lockfile` | Encrypted, versioned and locked. DynamoDB locking is deprecated. |
| Terraform version | 1.11 or newer | S3 lock files are no longer experimental from 1.11. |

Pod Identity was the other option. It is AWS's newer method, but it needs an agent add-on on the cluster and an association resource.

The state bucket and scripts are more than the exercise asks for. They are kept small, and the notes say they are extra.

## 6. Git ignore and `.example` files

Rule: every ignored file that a person has to create gets a committed `.example` copy with fake values.

| Real file (ignored) | Committed copy | Holds |
|---------------------|----------------|-------|
| `envs/<env>/terraform.tfvars` | `terraform.tfvars.example` | Team list, cluster OIDC ARN |
| `envs/<env>/backend.hcl` | `backend.hcl.example` | State bucket name, key, region |
| `.env` | `.env.example` | LocalStack auth token |
| `offline_override.tf` | `offline_override.tf.example` | Dummy-credential provider, local backend |

Also ignored, with no copy (tools generate them): `.terraform/`, `*.tfstate*`, `*.tfplan`, `crash.log`.

Committed on purpose: `.terraform.lock.hcl`, so everyone gets the same provider version.

## 7. Tools to install

| Tool | Needed for | When |
|------|------------|------|
| Terraform 1.11 or newer | Everything | Before 01 |
| Git Bash (already installed with Git) | Running the scripts | Ready |
| GitHub CLI (`gh`), optional | Raising PRs from the terminal | Before 01 |
| Node.js LTS | Installing `lstk` | Before 07 |
| Docker Desktop (uses WSL2) | `lstk` runs LocalStack in a container | Before 07 |
| `lstk` (`npm install -g @localstack/lstk`) | LocalStack | Before 07 |

If Docker will not run on this machine, the plan still works with dummy credentials, which the exercise accepts. The state backend is then written but untested, and the notes say so.

## 8. How each feature goes

1. Branch from an up-to-date `main`.
2. Build only what the feature README lists.
3. Run `terraform fmt -check -recursive` and `terraform validate` (from 02 on).
4. You review the changes. Commit and push only when you say so.
5. Open a PR with: what, why, how it was checked.
6. You review and approve the merge.
7. Merge with a merge commit (no squash), so the history shows each feature. Update local `main`.

## 9. Time budget

The exercise says about 1 hour and no more than 2. Tool installs are extra.

Estimates in minutes, with an AI assistant writing the first draft and you reviewing each PR:

| 01 | 02 | 03 | 04 | 05 | 06 | 07 | 08 | 09 |
|----|----|----|----|----|----|----|----|----|
| 5 | 10 | 10 | 5 | 15 | 15 | 15 | 15 | 15 |

Total: 1 h 45 min. If it runs over, drop 07 and describe remote state in the notes.

## 10. Left out on purpose

Creating the EKS cluster or OIDC provider, Kubernetes manifests, CI pipeline, KMS keys, lifecycle rules, access logging, replication.
