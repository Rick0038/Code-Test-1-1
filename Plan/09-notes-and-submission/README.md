# 09: Notes and submission

**Branch:** `feature/08-09-docs`

## What
[`docs/NOTES.md`](../../docs/NOTES.md) (one page at most), linked from the root `README.md`, and the archive for the recruiter.

## Why
The notes are how the reviewers judge the choices.

## NOTES.md sections
1. How to run it
2. Main steps
3. Assumptions and decisions, including why remote state is [designed but not built](../../docs/remote-state.md), and that the helper script is an extra
4. How AI was used: which tool, for what, what you changed or rejected, how you checked. **Write this part from what really happened, in your own words.**
5. Improvements, most valuable first:
   1. Remote state with locking, as designed
   2. CI running fmt, validate, test and a security scan
   3. Test the access for real from a pod on a real cluster
   4. Permissions boundary on the roles
   5. KMS keys, lifecycle rules and access logging

## Archive
[`submission/cloud-1-submission.zip`](../../submission/cloud-1-submission.zip) is the file to send. It contains the project and its `.git` folder.

## Done when
The zip is checked and sent to the recruiter.
