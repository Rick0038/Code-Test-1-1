# 07: Remote state

**Branch:** `feature/07-remote-state`

## What
`bootstrap/state/`, `scripts/bootstrap-state.sh`, `backend.tf` and the `backend.hcl.example` files.

## Why
Local state lives on one laptop and has no lock. A company keeps state in a bucket so the team shares it safely. That bucket must exist before the main code can use it, so it has its own small Terraform configuration.

## Details

State bucket: versioning (to recover a bad state), SSE-S3, all public access blocked, TLS only, `prevent_destroy`.

```bash
./scripts/bootstrap-state.sh localstack   # creates the bucket, writes envs/localstack/backend.hcl
./scripts/tf.sh localstack init
```

`backend.hcl`:

```hcl
bucket       = "tfstate-000000000000-eu-west-1"
key          = "team-bucket-access/localstack/terraform.tfstate"
region       = "eu-west-1"
encrypt      = true
use_lockfile = true
```

The bootstrap configuration keeps its own state locally, one file per environment. It cannot store state in a bucket that does not exist yet. If that file is lost, `terraform import` brings the bucket back under control.

## Can LocalStack do it?
- **Expected yes, not tested yet.** Locking needs S3 conditional writes, which LocalStack added in version 3.7. Our LocalStack runs (version 2026.11.3) and accepts the bucket resources.
- **Test it (in 08):** start an `apply` and leave it at the approval prompt. In a second terminal, run `plan`. It must fail with "Error acquiring the state lock".
- **If it fails:** keep the code, and state the drawback in the notes.

## LocalStack drawbacks to put in the notes
- Persistence is off in our setup, so the state bucket is lost when LocalStack stops. Run the bootstrap again after a restart.
- Encryption settings are accepted, but this is not proof that data is encrypted.
- IAM permissions may not be enforced.

## Done when
State is in the bucket and the lock test behaves as above, or the notes explain why not.
