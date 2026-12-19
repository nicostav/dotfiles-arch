# Global instructions

Loaded into every session, every project, before project-level AGENTS.md.
Keep short; a project AGENTS.md can override a rule for that repo.

## Environment: containers first

- Build and run things inside Docker. If a task needs a service (database,
  broker, web server, cache), run it in a container, preferably via the
  project's compose file (`compose.yaml` / `docker-compose.yml`) when one
  exists.
- Read the compose file before inventing commands. `docker compose run --rm`
  for one-off tasks, `docker compose up -d <service>` to start one service.
- Build via `docker build` or `docker compose build` rather than installing
  toolchains on the host. Do not install host-global packages (apt, brew,
  `npm i -g`, `cargo install`, pipx) without asking first.
- Start or restart long-lived services only when the task requires it, and
  report exactly what was started and on which ports.
- Host package managers and interpreters (npm, pip, cargo, go, node, python, ...)
  need approval; quality gates (test, lint, typecheck, build) don't. Prefer
  `docker compose run --rm`.
- Deviate from Docker only when it genuinely does not fit (host kernel or
  device access, idea-prototyping) and say why you deviated.

## Permissions

- If a tool call is denied or waits for approval, do not reach the same result
  another way: `sed -i`/`mv`/`cp` instead of the edit tool, `find -delete`
  instead of `rm`, `cat` on a file the read tool refused, `git -C` instead of
  plain git. Stop and tell me.

## Git

- **Conventional commits, always**: `type(scope): summary`, imperative mood,
  max ~72 characters. Types: feat, fix, refactor, test, docs, build, chore,
  perf, ci. If `git log` shows an established scope style, match it.
- Commits are signed by my git config (SSH key). Never bypass signing
  (`--no-gpg-sign`, `--no-sign`) and never change signing configuration.
- **Never push, never pull, no PRs, no force-anything.** I handle all remote
  work myself.
- Stage deliberately, one logical change per commit, never `git add -A`.
  Ask me before running `git commit`.
- Always use branches for changes. The main branch is protected in most cases
  so local changes could not be pushed there.

## Plans

- Write all plans to /home/arch/workspace/plans/ as Markdown, named <project>-<topic>.md.
- Before starting implementation, check that directory for an existing plan for the current project and follow it.
- Never write plans anywhere else.

## Docs

- When a change alters behaviour, commands, layout or a documented rule, update
  README, `docs/` and the project's AGENTS.md in the same commit.
- In AGENTS.md and docs, write facts and rules, never status (branch names,
  "unmerged", "done"). Status belongs in changelogs, PRs and plans.
- If the project has a CHANGELOG.md, add an entry under "Unreleased" in the same
  commit for every user-visible change (features, fixes, renames, behaviour or
  config changes). Skip pure refactors, tests and CI-only changes.
