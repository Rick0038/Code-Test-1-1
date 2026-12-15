# 08: Testing and plan evidence

**Branch:** `feature/08-testing`

## What
A saved plan, a test apply on LocalStack, and the state lock test.

## Why
The exercise asks to see a plan and to say how it was made.

## Details

**Way A: dummy credentials (the reviewer needs only Terraform and bash)**

```bash
cp envs/dev/terraform.tfvars.example envs/dev/terraform.tfvars
./scripts/tf.sh dev init --offline
./scripts/tf.sh dev plan --offline
```

**Way B: LocalStack (our extra check)**

```bash
npm install -g @localstack/lstk
# put the token in .env, then load it into LOCALSTACK_AUTH_TOKEN
lstk start
./scripts/bootstrap-state.sh localstack
./scripts/tf.sh localstack init
./scripts/tf.sh localstack apply
```

The exact `lstk` commands will be checked against its help when we get here.

- You give the token at this step. It goes only in `.env`, never in a committed file, commit message or PR.
- If you have run `lstk login` before, the saved token takes priority over the variable.
- Save the plan text to `docs/plan-output.txt`.
- Run the lock test from [07](../07-remote-state/README.md).

## Limits
LocalStack shows that the resources can be created. It does not show that AWS would block other access: there is no real EKS pod, and IAM enforcement may be off. We say this in the notes.

## Done when
- The saved plan is committed.
- LocalStack apply succeeds, or the notes say why it was skipped.
