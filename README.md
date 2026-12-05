# dotfiles

My Mac setup: dotfiles managed by [chezmoi](https://www.chezmoi.io), installed software, and the instructions and skills shared by my coding agents (Claude Code, Codex, OpenCode, Antigravity).

The machine is the source of truth. Change things where they live, then run `dots` to save the state here.

## Layout

| Path | What it is |
| --- | --- |
| `home/` | chezmoi source, deployed to `~` (set by `.chezmoiroot`) |
| `Brewfile.<name>` | One per Mac (`laptop`, `mini`): its installed Homebrew software, App Store apps and global npm and uv tools, written by `brew bundle dump` |
| `ai/AGENTS.md` | Global agent instructions. `~/.agents/AGENTS.md` links here, and every agent's global instruction file links to that |
| `skills/` | My own skills, linked into `~/.agents/skills` |
| `skills.txt` | Upstream skills installed with the [skills CLI](https://github.com/vercel-labs/skills), as `<source> <skill>...` |
| `bin/` | `dots` and `agents-sync`, linked into `~/.local/bin` |
| `bootstrap/` | One-time setup for a new Mac: `setup.sh` and the macOS defaults in `osx.sh` |
| `tests/` | Tests for the scripts in `bin/`, run by the pre-commit hook |

## Everyday use

- **Save the machine state:** `dots`. It copies edited dotfiles back with `chezmoi re-add`, rewrites this Mac's Brewfile and `skills.txt`, and commits. It doesn't push. A new shell prints a reminder when the machine and the repo differ.
- **Manage a new dotfile:** `chezmoi add <file>`, then `dots`.
- **Add an upstream skill:** `npx skills add <source> -g -a codex -s <skill>`, then `dots`. Don't select Antigravity: it already reads `~/.agents/skills` through `~/.gemini/config/skills.json`, and a second copy would show up twice.
- **Update upstream skills:** `npx skills update -g -y`.
- **Add an own skill:** create `skills/<name>/SKILL.md`, then run `agents-sync`. Skills taken over from upstream record their origin under `metadata` in the frontmatter.

## How agents find skills

Everything goes through `~/.agents/skills`. Codex and OpenCode read it directly, `~/.claude/skills` links to it, and Antigravity reads it through `~/.gemini/config/skills.json`. `agents-sync` links `skills/` into it and installs whatever `skills.txt` lists but is missing. chezmoi re-runs it when either changes. A full `chezmoi apply` moves a real `~/.claude/skills` folder from before to `~/.claude/skills.backup-<date>`. Applying only selected paths skips that step, and chezmoi then deletes the folder without asking.

## New Mac

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/axkng/dotfiles/main/bootstrap/setup.sh)"
```

This installs Homebrew and clones this repo to `~/git/dev/dotfiles` over HTTPS. It then asks which Brewfile the Mac uses, installs it and applies the dotfiles. chezmoi remembers the choice, and `dots` saves into that file. For a new kind of Mac, commit an empty `Brewfile.<name>` to `main` first; its first `dots` fills it. To switch a Mac to another Brewfile, run `chezmoi init --prompt`. App Store entries need a signed-in App Store. Afterwards, optionally run `bootstrap/osx.sh` for macOS defaults, and switch the remote to SSH once a key is set up.

## Checks

`prek run --all-files` runs gitleaks and the tests in `tests/`. The pre-commit hook runs the same on every commit.
