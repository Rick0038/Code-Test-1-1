# 08: Testing and plan evidence

**Branch:** `feature/08-testing`

## What
A saved plan, a test apply on LocalStack, and the state lock test.

## Why
The exercise asks to see a plan and to say how it was made.

## Details

**Way A: dummy credentials (the reviewer needs only Terraform)**

Plain commands in [docs/running.md](../../docs/running.md).

**Way B: LocalStack (our extra check)**

Start LocalStack and the tunnel as in [docs/localstack.md](../../docs/localstack.md), then:

```bash
./scripts/bootstrap-state.sh localstack
bash scripts/tf.sh localstack init
bash scripts/tf.sh localstack apply
```

- The token is never written in a committed file, commit message or PR.
- Save the plan text to `docs/plan-output.txt`.
- Run the lock test from [07](../07-remote-state/README.md).

## Limits
LocalStack shows that the resources can be created. It does not show that AWS would block other access: there is no real EKS pod, and IAM enforcement may be off. We say this in the notes.

## Done when
- The saved plan is committed.
- LocalStack apply succeeds, or the notes say why it was skipped.
