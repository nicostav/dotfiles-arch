---
description: Write a handover note so a fresh session can continue this work
---
Write `/home/arch/workspace/plans/<project>-handover.md` (overwrite if it
exists; `<project>` is the repository directory name). Keep it under ~60
lines. Use paths, not code dumps. Mark anything you have not verified as
"unverified".

Sections:

1. **Goal**: one or two sentences.
2. **Decisions**: what was decided and why, including rejected approaches.
3. **State**: branch, changed files, what works, and for anything failing the
   exact command and error.
4. **Next steps**: ordered, each a checkable item (`- [ ]`).
5. **Open questions**: what needs my input.
6. **Verify commands**: commands to confirm the state above.

Focus (may be empty): $ARGUMENTS

When done, print the file path and then exactly this line:
`Read <path> and continue from "Next steps".` (with the real path).
