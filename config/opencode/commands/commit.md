---
description: Run quality gates, then stage and commit the current work
---
Load the "commit" skill (skill id `commit`) and follow it exactly.

Optional subject hint: $ARGUMENTS

Given the subject hint: derive the commit type and scope from the actual diff,
not from the hint. Verify the work before committing (lint / typecheck / tests
when the project has fast checks). Stage deliberately, one logical change per
commit. Write a conventional-commit style message. Confirm with me before
running `git commit`. Never push or pull; I handle the remote side.
