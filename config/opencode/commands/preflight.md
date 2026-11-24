---
description: Detect the project's toolchain, run lint/typecheck/tests/build, and triage failures
---
Detect this project's toolchain from its config files (package.json scripts,
Makefile, pyproject.toml / setup.cfg, Cargo.toml, go.mod, CMakeLists.txt,
etc.). Run the quality gates that exist, cheapest first:

1. format / lint check
2. typecheck
3. tests
4. build

Report the exact failing check for each failure with the relevant error
output, then propose the smallest change that fixes each one. Do not change
anything yet. If every gate passes or is absent, say so plainly and list what
you ran.
