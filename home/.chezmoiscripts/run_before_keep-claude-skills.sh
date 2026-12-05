#!/usr/bin/env bash
# ~/.claude/skills becomes a link to ~/.agents/skills, and chezmoi silently
# deletes a real folder in its place. Move one aside instead.
set -euo pipefail

skills="$HOME/.claude/skills"
if [[ -d "$skills" && ! -L "$skills" ]]; then
  backup="$skills.backup-$(date +%Y%m%d-%H%M%S)"
  mv "$skills" "$backup"
  echo "Moved the existing $skills to $backup" >&2
fi
