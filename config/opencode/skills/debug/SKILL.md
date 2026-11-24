---
name: debug
description: Use when debugging an error, crash, test failure, or unexpected behavior. Systematic reproduce-isolate-hypothesize-fix procedure.
---
# Debugging procedure

1. **Reproduce.** Capture the exact error message, stack trace, and exit code.
   If you cannot reproduce it, say so and stop. Do not guess at a fix for a
   bug you have not seen.
2. **Isolate.** Reduce to the smallest input or command that triggers it.
   Read stack traces bottom-up: the deepest frame in project code first. For
   regressions, `git bisect` beats code reading.
3. **Hypothesize one cause at a time.** State the hypothesis, then test it
   directly: run the suspect function in isolation, add a temporary log or
   assert, check the actual runtime state. Change one thing per experiment.
   If an experiment disproves the hypothesis, say so and form the next one.
4. **Fix minimally.** The smallest change that removes the root cause, in the
   layer where the cause lives. Never paper over a root cause with a
   try/catch or fallback that hides it.
5. **Prove the fix.** Re-run the original reproduction after fixing. Add a
   regression test that fails on the old code and passes on the new code.
6. **Report root cause**, not just the patch: what actually went wrong, why
   the fix addresses it, and what the regression test covers.
