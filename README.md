# dotfiles

My Mac setup: dotfiles managed by [chezmoi](https://www.chezmoi.io), installed software, and the instructions and skills shared by my coding agents (Claude Code, Codex, OpenCode, Antigravity).

The machine is the source of truth. Change things where they live, then run `dots` to save the state here.

## Layout

| Path | What it is |
| --- | --- |
| `home/` | chezmoi source, deployed to `~` (set by `.chezmoiroot`) |
| `Brewfile` | Installed Homebrew software, App Store apps and global npm/cargo/uv tools, written by `brew bundle dump` |
| `ai/AGENTS.md` | Global agent instructions. `~/.agents/AGENTS.md` links here, and every agent's global instruction file links to that |
| `skills/` | My own skills, linked into `~/.agents/skills` |
| `skills.txt` | Upstream skills installed with the [skills CLI](https://github.com/vercel-labs/skills), as `<source> <skill>...` |
| `bin/` | `dots` and `agents-sync`, linked into `~/.local/bin` |
| `bootstrap/` | One-time setup for a new Mac: `setup.sh` and the macOS defaults in `osx.sh` |
| `tests/` | Tests for the scripts in `bin/`, run by the pre-commit hook |

## Everyday use

- **Save the machine state:** `dots`. It copies edited dotfiles back with `chezmoi re-add`, rewrites `Brewfile` and `skills.txt`, and commits. A new shell prints a reminder when the machine and the repo differ.
- **Manage a new dotfile:** `chezmoi add <file>`, then `dots`.
- **Add an upstream skill:** `npx skills add <source> -g -a codex -s <skill>`, then `dots`. Don't select Antigravity: it already reads `~/.agents/skills` through `~/.gemini/config/skills.json`, and a second copy would show up twice.
- **Update upstream skills:** `npx skills update -g -y`.
- **Add an own skill:** create `skills/<name>/SKILL.md`, then run `agents-sync`. Skills taken over from upstream record their origin under `metadata` in the frontmatter.

## How agents find skills

Everything goes through `~/.agents/skills`. Codex and OpenCode read it directly, `~/.claude/skills` links to it, and Antigravity reads it through `~/.gemini/config/skills.json`. `agents-sync` links `skills/` into it and installs whatever `skills.txt` lists but is missing. chezmoi re-runs it when either changes.

## New Mac

```sh
curl -fsSL https://raw.githubusercontent.com/axkng/dotfiles/main/bootstrap/setup.sh | bash
```

This installs Homebrew, clones this repo to `~/git/dev/dotfiles` over HTTPS, installs Rust with the official rustup installer (the Brewfile's cargo entries need it), installs the Brewfile and applies the dotfiles. App Store entries need a signed-in App Store. Afterwards, optionally run `bootstrap/osx.sh` for macOS defaults, and switch the remote to SSH once a key is set up.

## Checks

`prek run --all-files` runs gitleaks and `tests/agents-sync.test.sh`. The pre-commit hook runs the same on every commit.
