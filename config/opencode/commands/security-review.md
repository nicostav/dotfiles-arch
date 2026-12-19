---
description: Security-review the whole branch (committed changes against the base plus uncommitted work)
agent: security-reviewer
---
Security-review the changes on this branch.

Status:
!`git status --short`

Current branch:
!`git branch --show-current`

Base (merge-base with main/master, or "none"):
!`git merge-base HEAD main 2>/dev/null || git merge-base HEAD master 2>/dev/null || echo none`

Commits on this branch since base:
!`git log --oneline $(git merge-base HEAD main 2>/dev/null || git merge-base HEAD master 2>/dev/null || git rev-list --max-parents=0 HEAD)..HEAD 2>/dev/null`

Uncommitted diff summary against HEAD:
!`git diff --stat HEAD 2>/dev/null`

Review the committed branch changes against the base plus any uncommitted work.
If the base is "none", review the commits listed and the working tree. Use
`git diff <base>...HEAD`, `git diff HEAD`, `git show` and `git log` yourself to
read the full changes with context, then report findings per your security
review procedure.

Focus (may narrow the scope to paths, commits or a topic; may be empty): $ARGUMENTS
