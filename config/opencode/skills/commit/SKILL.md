---
name: commit
description: Use when creating git commits, staging changes, or writing commit messages. Covers pre-commit verification, staging discipline, and commit message format.
---
# Commit procedure

1. **Verify before committing.** If the project has fast checks (lint,
   typecheck, unit tests under ~60s), run them first. If anything fails,
   stop and report. Never commit known-broken work.
2. **Read the full diff.** Run `git status` and `git diff` on everything you
   stage. Never `git add -A` or `git add .` blindly.
3. **Stage one logical change per commit.** If the working tree mixes
   unrelated changes, split them and tell me the split you propose.
4. **Never stage:** secrets, credentials, `.env*` files, tokens, or anything
   sensitive. If you spot a credential in the diff, warn me before doing
   anything else. Respect `.gitignore`.
5. **Commit message format (conventional commits):**
   - `type(scope): summary` in the imperative, max ~72 characters.
   - Types: feat, fix, refactor, test, docs, chore, build, perf, ci.
   - Add a body only when the *why* is not obvious from the diff.
   - Match the repo's existing commit style if `git log` shows one.
6. **Ask me before running `git commit`.** Show the staged files and the
   final message.
7. **Signing**: commits are signed automatically by my git config (SSH
   signing key). Never bypass it: no `--no-gpg-sign`, no `--no-sign`, no
   altering `commit.gpgsign` or `user.signingkey`.
8. **Never push or pull.** I handle all remote operations and pull requests
   myself. If a task seems to need them, stop and tell me what to run.
