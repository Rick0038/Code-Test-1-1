# 09: Notes and submission

**Branch:** `feature/09-notes`

## What
`NOTES.md` (one page at most) and the archive for the recruiter.

## Why
The notes are how the reviewers judge the choices.

## NOTES.md sections
1. How to run it
2. Main steps
3. Assumptions and decisions, including that remote state and scripts are extras, and the LocalStack drawbacks from [07](../07-remote-state/README.md)
4. How AI was used: which tool, for what, what you changed or rejected, how you checked. **Write this part from what really happened, in your own words.**
5. Improvements, most valuable first:
   1. CI running fmt, validate, test and a security scan
   2. Test the access for real from a pod on a real cluster
   3. Permissions boundary on the roles
   4. KMS keys for the state and team buckets
   5. Lifecycle rules and access logging

## Archive
Make it from a fresh clone, so ignored files (token, state) cannot get in, and `.git` is included:

```powershell
git clone https://github.com/Rick0038/Code-Test-1-1.git ..\cloud-1-submission
Compress-Archive -Path ..\cloud-1-submission -DestinationPath ..\cloud-1-submission.zip
```

Open the zip and check that `.git` is inside before sending. `Compress-Archive` can skip hidden folders. If `.git` is missing, use Explorer: right-click the folder, then "Compress to ZIP file".

## Done when
The zip is checked and sent to the recruiter.
