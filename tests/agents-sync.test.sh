#!/usr/bin/env bash
# Tests for bin/agents-sync. Each test runs the script against a throwaway
# $HOME and repo copy; npx is replaced by a stub that records its arguments.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
failures=0

setup() {
  tmp="$(mktemp -d)"
  export HOME="$tmp/home"
  repo="$tmp/repo"
  hub="$HOME/.agents/skills"
  mkdir -p "$HOME" "$repo/bin" "$repo/skills" "$tmp/stubs"
  cp "$root/bin/agents-sync" "$repo/bin/"
  printf '#!/usr/bin/env bash\necho "$*" >> "%s/npx.log"\n' "$tmp" > "$tmp/stubs/npx"
  chmod +x "$tmp/stubs/npx"
  export PATH="$tmp/stubs:$PATH"
}

add_own_skill() {
  mkdir -p "$repo/skills/$1"
  echo "---" > "$repo/skills/$1/SKILL.md"
}

install_upstream() { # <source> <skill>: fake an installed upstream skill
  mkdir -p "$hub/$2"
  local lock="$HOME/.agents/.skill-lock.json"
  [[ -f "$lock" ]] || echo '{"version":3,"skills":{}}' > "$lock"
  jq --arg s "$2" --arg src "$1" '.skills[$s] = {source: $src}' "$lock" > "$lock.tmp"
  mv "$lock.tmp" "$lock"
}

run() {
  if ! "$repo/bin/agents-sync" "$@" < /dev/null; then
    echo "FAIL agents-sync $* exited non-zero"
    failures=$((failures + 1))
  fi
}

check() { # <description> <command...>
  local desc="$1"; shift
  if "$@"; then echo "ok   $desc"; else echo "FAIL $desc"; failures=$((failures + 1)); fi
}

test_links_own_skills_into_hub() {
  setup
  add_own_skill my-skill
  touch "$repo/skills.txt"
  run
  check "own skill is linked into the hub" test -L "$hub/my-skill"
  check "link points at the repo copy" \
    test "$(realpath "$hub/my-skill")" = "$(realpath "$repo/skills/my-skill")"
}

test_prunes_links_to_deleted_own_skills() {
  setup
  add_own_skill gone
  touch "$repo/skills.txt"
  run
  check "link exists before the skill is deleted" test -L "$hub/gone"
  rm -r "$repo/skills/gone"
  run
  check "dangling link is removed" test ! -L "$hub/gone"
}

test_refuses_to_replace_real_directory() {
  setup
  add_own_skill clash
  mkdir -p "$hub/clash"
  touch "$repo/skills.txt"
  check "fails when the hub holds a real directory with the same name" \
    bash -c "! '$repo/bin/agents-sync' < /dev/null 2> /dev/null"
  check "real directory is left untouched" test ! -L "$hub/clash"
}

test_installs_only_missing_upstream_skills() {
  setup
  install_upstream owner/repo present
  printf '# comment\nowner/repo missing present\nother/repo solo\n' > "$repo/skills.txt"
  run
  check "installs only the missing skills of each source" test "$(cat "$tmp/npx.log")" = \
"-y skills add owner/repo -g -y -a codex -s missing
-y skills add other/repo -g -y -a codex -s solo"
}

test_skips_npx_when_nothing_is_missing() {
  setup
  install_upstream owner/repo present
  echo "owner/repo present" > "$repo/skills.txt"
  run
  check "npx is not called" test ! -e "$tmp/npx.log"
}

test_dump_writes_installed_upstream_skills_by_source() {
  setup
  install_upstream b/repo zeta
  install_upstream a/repo two
  install_upstream a/repo one
  install_upstream a/repo stale
  rm -r "$hub/stale"
  run dump
  check "dump groups skills by source and skips missing folders" test "$(grep -v '^#' "$repo/skills.txt")" = \
"a/repo one two
b/repo zeta"
}

test_dump_refuses_without_lockfile() {
  setup
  echo "owner/repo kept" > "$repo/skills.txt"
  check "dump fails when no upstream skills were ever installed" \
    bash -c "! '$repo/bin/agents-sync' dump < /dev/null 2> /dev/null"
  check "skills.txt is left untouched" test "$(cat "$repo/skills.txt")" = "owner/repo kept"
}

for t in $(declare -F | awk '$3 ~ /^test_/ {print $3}'); do "$t"; done
exit $((failures > 0))
