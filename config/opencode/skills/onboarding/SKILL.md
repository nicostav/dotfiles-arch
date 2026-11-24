---
name: onboarding
description: Use when working in an unfamiliar repository for the first time, or when a task needs understanding of project structure, conventions, or build tooling before making changes.
---
# Repository onboarding procedure

1. **Read the entry points first:** README, package manifest / build config
   (package.json, pyproject.toml, Cargo.toml, go.mod), directory layout.
   Extract the actual build, test, lint, and run commands. Prefer commands
   the repo defines over generic ones.
2. **Read tests before source.** The most recently changed tests show intended
   behavior and the project's testing style. Treat missing tests as a risk to
   flag, not a blank to fill unprompted.
3. **Mine conventions from history:** `git log --oneline -30` for commit
   style and active areas; look for CONTRIBUTING.md, .editorconfig, lint
   configs.
4. **Produce a repo map before editing:**
   - what the project does (one line)
   - structure: key directories and their roles
   - how to build / test / lint / run (exact commands)
   - conventions and risky / fragile areas spotted
5. **Confirm before nontrivial changes.** For anything beyond a trivial fix,
   show me the plan and the files you intend to touch.
