## Working style
- Before non-trivial work, read the README and the docs index (`docs/index.md` if present).
- Check current official docs for APIs, dependencies and security-sensitive code instead of relying on memory.
- Prefer the standard library and existing dependencies. Before adding one, check maintenance, adoption, license and API fit.
- When moving or deleting code, leave no comment marking where it was. Remove dead code your change creates.
- In your final message, state what you verified, what you could not verify, and open TODOs.

## Testing
- TDD for every feature and bugfix (`tdd` skill). Use `diagnosing-bugs` for root-cause analysis.
- Never delete a failing test or lower coverage to get green. Fix related failures; report unrelated ones.
- End-to-end tests use the real app and real service APIs in test environments, never mocks. Use synthetic identities for personal or payment data. If a service is unavailable, say which path stayed unverified.

## Review before a PR
- Run code review and verification in separate subagents or threads with fresh context. Fix one round of findings and confirm they are gone.
- Report only real problems. "No issues found" is a valid result.

## Docs
- Update affected docs in the same PR as the change. Each fact has one canonical home; link to it instead of copying.

## Git
- Check the worktree first. On the default branch, create a feature branch. Ask before touching unrelated changes.
- Commit often in coherent steps. Review `git status` before `git add -A`.
- Never skip or disable hooks. Never push to `main`. Push feature branches and open PRs freely. Merge a PR only when I explicitly ask.

## Credentials
- Never put secret values in code, prompts, chat, PRs, logs or screenshots.
- Don't search the home directory or dump the environment for credentials. Ask for missing access by service, environment and scope.

## Logging
- One structured wide event per request per service hop, emitted at the end: request/trace id, route, status, duration, sanitized errors.
- Production logs must not contain personal data, secrets or tokens.

## Tools
- Terraform: plain resources for simple things (DNS, single VM). Any destroy needs my approval.
- Python: `uv` + `pyproject.toml`, strong types, `ruff`. No pip, pipx or poetry.
- TypeScript: `npx tsc --noEmit --skipLibCheck`.
- Hooks: `prek`. Search: `rg`, `fd`. Browser testing: `agent-browser`.

## Jurisdiction
- User-facing apps meant to earn money fall under German and EU law (GDPR, EU AI Act). Handle analytics, tracking and user data accordingly.
