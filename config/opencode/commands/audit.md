---
description: Audit the whole repository (or a path) with the read-only auditor; tracks coverage in a plans file
agent: auditor
---
Audit this repository, or only the path given below if one is given.

Tracked files:
!`git ls-files | wc -l`

Latest commit:
!`git log --oneline -1`

Scope (path to audit; empty means the whole repository): $ARGUMENTS

If the scope above contains the word `security`, include the security
checklist. Follow your audit procedure, including the audit file and the
Coverage section.
