---
description: Review the current changes (uncommitted work, or a focus you name) with the read-only reviewer
agent: reviewer
---
Review the current changes in this repository.

Uncommitted work:
!`git status --short`

Diff summary against HEAD:
!`git diff --stat HEAD`

Branch and recent commits:
!`git branch --show-current && git log --oneline -5`

Use `git diff`, `git show`, and `git log` yourself to read the full changes with
context, then report findings per your review procedure.

Focus (may be empty): $ARGUMENTS
