# CLOUD-1: Least-privilege bucket access (master plan)

## 1. Goal in one line

A team's Kubernetes service can read and write objects in its own S3 bucket, and nothing else in the AWS account. Adding the next team takes a few lines.

```
Pod (service account) --> IAM role (only that service account) --> objects in the team's bucket
```

## 2. Features, in order

One feature = one branch = one pull request. We merge it before starting the next. The exceptions: 05 and 06 share the branch of 04, and 09 shares the branch of 08.

| # | Feature | Branch | What you get after merge |
|---|---------|--------|--------------------------|
| 01 | [Project setup](01-project-setup/README.md) | `feature/01-project-setup` | Folders, ignore rules, `.example` files, `CLAUDE.md` |
| 02 | [S3 bucket module](02-s3-bucket/README.md) | `feature/02-s3-bucket` | A secure bucket per team |
| 03 | [IAM role module (IRSA)](03-iam-role-irsa/README.md) | `feature/03-iam-role` | A role only one service account can assume |
| 04 | [Least-privilege policy](04-least-privilege-policy/README.md) | `feature/04-s3-policy` | Object read/write on that bucket only |
| 05 | [Input validation and tests](05-input-validation/README.md) | with 04 | Bad input fails at plan time with a clear message |
| 06 | [Helper script](06-helper-scripts/README.md) | with 04 | One wrapper for Terraform on LocalStack |
| 07 | [Remote state](07-remote-state/README.md) | `feature/07-remote-state` | Design document only, no code |
| 08 | [Testing and plan evidence](08-testing/README.md) | `feature/08-09-docs` | Saved plan and test apply on LocalStack |
| 09 | [Notes and submission](09-notes-and-submission/README.md) | with 08 | [`NOTES.md`](../docs/NOTES.md) and the final archive |

## 3. Target layout

```
.
├── modules/
│   ├── s3-bucket/                # one secure bucket
│   └── irsa-s3-role/             # one role + its bucket policy
├── envs/
│   ├── dev/                      # example tfvars for a real account, not used in testing
│   └── localstack/               # example tfvars for LocalStack
├── scripts/
│   └── tf.sh                     # Terraform against LocalStack (Linux)
├── main.tf                       # wires the modules, once per team
├── variables.tf  outputs.tf  providers.tf  versions.tf
├── offline_override.tf.example   # plan with dummy credentials
├── tests/validation.tftest.hcl
├── app-example/                  # example nginx pod YAML, not tested
├── README.md                     # index of the documents
├── docs/
│   ├── NOTES.md                  # one-page notes
│   ├── CLAUDE.md                 # AI assistant instructions
│   ├── localstack.md             # how to test on LocalStack
│   ├── running.md                # how to run, with and without the script
│   ├── design.md                 # diagrams
│   ├── connect-pod.md            # how a pod uses the role and bucket
│   ├── remote-state.md           # remote state design, not built
│   └── plan-output.txt
└── .env.example
```

## 4. Coding style

- **Modules** are small and do one job. A module has `main.tf`, `variables.tf`, `outputs.tf` and `versions.tf`. It has no provider or backend blocks.
- **The root** only wires modules together. No hard-coded values.
- **Environments** differ only in their `tfvars`. The code is the same for all. A new environment is a new folder in `envs/`.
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
| State | Local, with remote state [designed](../docs/remote-state.md) | Not asked for, and it adds more to review than the task itself. |
| Terraform version | 1.11 or newer | The S3 lock file in the remote state design is stable from 1.11. |

Pod Identity was the other option. It is AWS's newer method, but it needs an agent add-on on the cluster and an association resource.

The helper script is more than the exercise asks for. It is kept small, and the notes say it is extra.

## 6. Git ignore and `.example` files

Rule: every ignored file that a person has to create gets a committed `.example` copy with fake values.

| Real file (ignored) | Committed copy | Holds |
|---------------------|----------------|-------|
| `envs/<env>/terraform.tfvars` | `terraform.tfvars.example` | Team list, cluster OIDC ARN |
| `.env` | `.env.example` | LocalStack auth token |
| `offline_override.tf` | `offline_override.tf.example` | Dummy-credential provider |

Also ignored, with no copy (tools generate them): `.terraform/`, `*.tfstate*`, `*.tfplan`, `crash.log`.

Committed on purpose: `.terraform.lock.hcl`, so everyone gets the same provider version.

## 7. Tools to install

| Tool | Needed for | When |
|------|------------|------|
| Terraform 1.11 or newer | Everything | Before 01 |
| Bash on Linux | Running `scripts/tf.sh` | Ready, in the VM |
| GitHub CLI (`gh`), optional | Raising PRs from the terminal | Before 01 |
| Linux VM with Docker and `lstk` | Running LocalStack | Ready |

Docker is not installed on Windows. LocalStack runs in a Debian VM and Terraform reaches it through an SSH tunnel: see [docs/localstack.md](../docs/localstack.md).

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
| 5 | 10 | 10 | 5 | 15 | 15 | 5 | 15 | 15 |

Total: 1 h 35 min. Feature 07 was cut to a design document to stay within the limit.

## 10. Left out on purpose

Remote state (designed, not built), creating the EKS cluster or OIDC provider, Kubernetes manifests, CI pipeline, KMS keys, lifecycle rules, access logging, replication.
