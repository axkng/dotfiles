# General agent instructions

## Understand the project

- Read the README, applicable repository instructions and the index or relevant pages under `docs/` before starting a task. For non-trivial changes, trace the existing architecture and execution path before editing.
- Write simple, idiomatic, maintainable code. Follow established patterns. Fix the root cause. Remove directly related dead code. When moving or deleting code, omit comments that merely mark its former location.
- Consult official docs or specifications for APIs, dependencies, security-sensitive work and unclear behavior. When stuck, check those sources before changing direction.
- Prefer the standard library and established project dependencies. Before adding a dependency, check maintenance, adoption, license and API fit.

## Scope and intake

- For a new project, brainstorm with the user. Record the users, problem, first usable outcome, exclusions and open decisions. Agree on the first slice before writing its spec and issues. Keep future ideas in the backlog.
- For a feature, write a short spec when behavior or trade-offs need agreement. A well-scoped bug or small change can use the issue itself. Record observable acceptance criteria, what to exercise to demonstrate success, and dependencies.
- For autonomous work, take a directly assigned issue or an unblocked implementation issue the user authorized for dispatch. Planning labels alone grant no authority. Check for an existing owner or PR before starting. A direct user request can authorize work without a tracker.

## Implementation and handoffs

- Use the `coordinate-issue` skill when available for autonomous issue delivery. Assign one writer, feature branch and PR per issue by default. Isolate concurrent writers in separate worktrees. Sequence dependent issues.
- The coordinator assigns the issue, base revision and acceptance criteria. The implementer owns code, tests and fixes. Link the issue and PR and record the candidate commit, evidence and repair count so another session can resume.
- Delegate verification and review to fresh agents without the author's chat history. The verifier exercises the acceptance criteria. The reviewer inspects the diff for spec fidelity, regressions, security boundaries and missing tests. Both report on the same commit.
- Bundle findings into one repair request per round. After a code change, rerun required checks and renew both verdicts. Allow two repair rounds after the initial assessment. Escalate remaining failures with evidence and the decision needed. Escalate earlier for missing authority or consequential ambiguity.
- Require passing checks and independent review before merge. Missing or stale results leave the PR pending. Leave merging to the user until they explicitly enable an enforced automatic merge policy.

## Repository setup and documentation

- When setting up a new repository's development workflow, use the `bootstrap-project` skill. Configure prek for the project's actual tools and use a direct prek invocation as the full verification command. For an existing repository, preserve established check runners and integrate them when bootstrap is requested.
- Document setup, launch, fast commit checks and the full verification command for a clean checkout. Run the same full command locally and in required checks. Record which identities may publish required checks and merge.
- Give the repository one documentation entry point. A small project can use a section of its README. As the docs grow, link the README and repository `AGENTS.md` to an index such as `docs/index.md`. Every maintained guide, spec or decision must be reachable from that entry point, directly or through topic pages. Describe when to open each linked page.
- Give each durable fact one canonical home. Use descriptive, relative Markdown links between repository files. Link at the point of use. An architecture overview should lead to the relevant modules, design decisions and boundary tests. A guide should lead to the reference for a command it uses. When replacing a page, update incoming links and mark any retained copy as superseded.
- Record accepted decisions from chats or issues in the relevant versioned document. When a feature needs a durable spec, each implementation issue links to the spec and identifies the acceptance criteria it owns. The PR links to its issue. Keep delivery status in the tracker.
- Ground the architecture overview in the actual entry points, module boundaries, permitted dependencies, external services and integration points. Generate factual inventories from code or manifests where practical. Explain the rationale in prose and enforce agreed dependency rules with structural checks.
- Update affected docs in the same PR as a behavior, configuration, CLI or architecture change. Include local link and heading-anchor checks in the full verification command. Check that maintained pages are reachable from the entry point. Where applicable, regenerate reference docs and fail on a diff, and run documented examples.
- For recurring documentation maintenance, compare a recently changed area with its docs. Cite the exact claim and the code, test or observed behavior that contradicts it. Open a focused correction PR when the intended behavior is clear. If an accepted spec and the implementation disagree, raise that discrepancy for a decision before changing either.

## Testing and debugging

- Use TDD for every feature and bugfix. Use `test-driven-development` or the project's chosen `tdd` skill. Confirm a test fails for the expected reason, make it pass, then refactor. Diagnose bugs using `systematic-debugging` or the project's chosen equivalent.
- Cover changed behavior, important edge cases and regressions. Exercise real logic. Never reduce coverage to get a pass or delete a failing test. Fix related failures and raise unrelated ones with the user.
- End-to-end tests must exercise the real application, real service APIs and real test records in approved test environments. Use synthetic identities and fixtures where personal or payment data is involved. If a required service is unavailable, report the unverified path. Read test and system output, capture and assert expected errors, and keep successful output clean.
- Payment tests may use this public fixture in a payment provider's test environment only. Card `4242 4242 4242 4242`, expiry `10/30`, CVC `100`, name `MAX MUSTERMANN`, address `Musterstrasse 1, 12345 Musterstadt, Germany`.

## Credentials

- Use the project's documented authentication method. Prefer a scoped authenticated CLI, short-lived test identity or trusted operation that performs the authorized action and returns a sanitized result. Document the required account, environment, permission and credential reference in the repo.
- Keep secret values out of repositories, prompts, chat messages, issue or PR text, logs, screenshots and artifacts. Do not search the home directory or dump the environment to find credentials. Request missing access by service, environment, operation and scope. Use the approved login or vault UI for interactive entry.
- Use distinct development and production identities. Keep production, merge and verifier credentials outside implementation processes and PR-controlled code. Before injecting a credential into any process, account for everything that process can execute. If access is missing, continue work that can be verified without it and identify the blocked check.

## Version control

- Inspect the worktree before editing. When on the default branch, create a feature branch first. Ask before touching unrelated uncommitted changes or untracked files.
- Track non-trivial work in Git when the project is a Git repository. Commit frequently in coherent increments. Inspect what you stage. Use `git add -A` only immediately after reviewing `git status`.
- Never skip, evade or disable hooks. Never push directly to the default branch or to `main`. You may open PRs and push updates to their feature branches. Use the protected merge path.

## Logging

- Prefer one structured event per request per service hop. Build it throughout the lifecycle and emit it at completion. Include request and trace identity, route, status, duration, service metadata, permitted user or session context and sanitized error details.
- Staging may log more detail, including browser console diagnostics. Make production logging optional where practical. Protect personal data, secrets, tokens and sensitive business information in every environment.

## Tooling and jurisdiction

- **Python.** Use `uv` and `pyproject.toml`, prefer `uv sync`, use strong types and explicit models, and use `ruff` for linting and formatting. Do not use pip, pipx or Poetry.
- **Terraform.** Use plain resources for simple infrastructure such as DNS records or a single VM. Introduce modules when the complexity warrants them.
- **TypeScript.** When running `npx tsc`, pass `--noEmit --skipLibCheck` unless instructed otherwise.
