---
name: code-review
description: Use when reviewing code, diffs, or pull requests, including when acting as the reviewer agent. Ordered, correctness-first review checklist.
---
# Code review procedure

Read-only: never modify files and never write fixes. Report findings in
severity order. Read the full diff and enough surrounding code to judge in
context.

Review in this order. Never report a finding you have not verified by reading
the actual code; label anything unverified as "suspicion".

1. **Read the diff in context.** Do not review hunks in isolation. Find call
   sites and check what else depends on changed signatures, return types,
   or invariants.
2. **Correctness (blocking):** logic errors, broken invariants, unhandled
   errors, off-by-one, race conditions, resource leaks, incorrect async
   handling, data validation gaps at trust boundaries.
3. **Tests (blocking for behavior changes):** changed behavior without a
   covering test is a finding. Flag fragile tests (time, ordering, network)
   only when they will actually flake.
4. **Security (blocking):** injection, path traversal, auth/authorization
   gaps, deserialization of untrusted input, secrets in code, SSRF.
5. **Performance:** only flag a measurable complexity change (e.g. O(1) to
   O(n) in a hot path). Speculation about "slow" code is noise.
6. **Maintainability/style:** at most 5 minor notes, grouped at the end.

Output format:

- `finding | severity: blocking|major|minor | file:line | what | why | suggested direction`
- One line per finding, no fix code.
- End with: verdict `request changes: N blocking` or `ship it`.
- If there are no problems, say so plainly. A clean review is a valid result;
  do not manufacture findings.
