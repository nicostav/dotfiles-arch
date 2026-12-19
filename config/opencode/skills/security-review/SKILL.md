---
name: security-review
description: Use when reviewing code or diffs for security risks, including when acting as the security-reviewer agent.
---
# Security review procedure

Read-only. Never modify files and never write fix code. Read the diff in
context, not hunks in isolation.

1. **Map trust boundaries** the change touches: user input, network, files,
   subprocess, database, deserialisation, auth/session, third-party APIs.
2. **Per boundary, check:** injection (SQL, command, template, path
   traversal), authn/authz (missing checks, IDOR), SSRF, unsafe
   deserialisation, crypto misuse, secrets in code/logs/config, error
   leakage, race conditions on security state.
3. **Supply chain and config:** new or bumped dependencies, lockfile changes,
   Dockerfiles (root user, `latest` tags, secrets in layers), compose
   (privileged, host mounts, exposed ports), CI files, IaC.
4. **Scanners are optional and need user approval.** Propose running, via
   Docker, `gitleaks`, `semgrep`, `osv-scanner` or `trivy fs`, only where
   relevant. Treat their output as leads to verify, never as findings.
5. **Report only what is exploitable or verifiably risky in this code.**

Output format:

- `finding | severity: critical|high|medium|low | file:line | issue | attack scenario (who, how, impact) | suggested direction`
- One line per finding, no fix code.
- Label anything not verified against the code as suspicion.
- A clean result is valid; do not manufacture findings.
- End with `verdict: N critical/high` or `no security blockers`.
