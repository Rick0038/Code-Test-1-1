# 08: Testing and plan evidence

**Branch:** `feature/08-09-docs`

## What
A saved plan and a test apply on LocalStack.

## Why
The exercise asks to see a plan and to say how it was made.

## Details

**Way A: dummy credentials (the reviewer needs only Terraform)**

Plain commands in [docs/running.md](../../docs/running.md).

**Way B: LocalStack (our extra check)**

Start LocalStack as in [docs/localstack.md](../../docs/localstack.md), then, in the Linux VM:

```bash
bash scripts/tf.sh localstack init
bash scripts/tf.sh localstack apply
```

- The token is never written in a committed file, commit message or PR.
- Save the plan text to `docs/plan-output.txt`.

## Limits
LocalStack shows that the resources can be created. It does not show that AWS would block other access: there is no real EKS pod, and IAM enforcement may be off. We say this in the notes.

## Done when
- The saved plan is committed.
- LocalStack apply succeeds, or the notes say why it was skipped.

## Checked (2026-12-15, fresh copy on Debian 13)
- Dummy-credential plan: 8 to add, saved to [docs/plan-output.txt](../../docs/plan-output.txt).
- `validate` and `fmt -check` pass, `terraform test` 10 passed.
- A team named `Pay_Team` stops the plan with a message that says what to fix.
- LocalStack: 8 added, no changes on the second plan, 8 destroyed.
