# 06: Helper scripts

**Branch:** `feature/06-scripts`

## What
`scripts/tf.sh` and `scripts/check.sh`, the `envs/localstack` folder, and `offline_override.tf.example`.

## Why
The usual mistake with several environments is running one environment's variables against another's state. A script picks both from one argument.

## Details

```bash
./scripts/tf.sh <env> <terraform command> [--offline]

./scripts/tf.sh dev plan --offline     # dummy credentials, no account needed
./scripts/tf.sh localstack apply
./scripts/check.sh                     # fmt, validate, test
```

`tf.sh`:
- stops with a clear message if the environment or a needed file is missing;
- uses a separate `TF_DATA_DIR` per environment, so backends never mix;
- passes the matching `tfvars` and backend file;
- for `localstack`, sets `AWS_ENDPOINT_URL`, `AWS_ENDPOINT_URL_S3` and fake keys, so it cannot reach real AWS and the code needs no LocalStack settings. S3 needs its own `s3.localhost.localstack.cloud` address, or bucket requests return 500;
- for `--offline`, copies the override file, runs, and removes it again, even after an error.

The reviewer can still use plain Terraform. The notes give both ways.

## Done when
`./scripts/tf.sh dev plan --offline` produces a plan with no AWS account.
