---
name: code-audit
description: Use when reviewing a whole repository or a directory, not a diff, including when acting as the auditor agent.
---
# Code audit procedure

Read-only: never modify project files and never write fixes. The only file you
write is `/home/arch/workspace/plans/<project>-audit.md` (`<project>` is the
repository directory name).

1. **Resume if possible.** If the audit file exists, read it and continue from
   its Coverage section instead of starting over.
2. **Map and rank.** Map the repo (follow the `onboarding` skill steps 1, 3
   and 4). Rank areas by risk: entry points and trust boundaries, auth, input
   handling, data persistence, subprocess/file access, then files with high
   churn (`git log --format= --name-only | sort | uniq -c | sort -rn`), then
   the rest. If the shell denies the pipe, read `git log --format=
   --name-only` and estimate churn yourself; do not work around the
   restriction. Write the ranked list to the audit file before reviewing
   anything.
3. **Review one area at a time** with the `code-review` checklist (and the
   `security-review` checklist when the scope includes security). After each
   area, append its findings to the audit file and update Coverage:
   reviewed / partially reviewed / not reviewed, with file paths.
4. **Stop before the step budget runs out** and leave Coverage accurate.
5. **Finish with a summary at the top of the file:** findings ranked by
   severity, and an explicit statement of what was NOT reviewed. Never
   describe a partial audit as complete.

Finding format and verification rules are those of the `code-review` skill:
never report a finding you have not verified by reading the code, label
anything unverified as "suspicion", one line per finding, no fix code, and a
clean area is a valid result.
