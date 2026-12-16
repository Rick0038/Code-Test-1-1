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
The `.git` folder for the submission is copied as is into `submission/git`, without the dot so it is not hidden. Rename it to `.git` to use it. The `submission/` folder is in `.gitignore`, so it stays local and is not pushed.

## Done when
The zip is checked and sent to the recruiter.
