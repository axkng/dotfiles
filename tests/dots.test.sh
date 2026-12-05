#!/usr/bin/env bash
# Tests for bin/dots. Each test runs the script in a throwaway git repo;
# chezmoi, brew and agents-sync are replaced by stubs.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
failures=0

setup() { # <chosen Brewfile, empty for none>
  tmp="$(realpath "$(mktemp -d)")"
  repo="$tmp/repo"
  mkdir -p "$repo/bin" "$tmp/stubs"
  cp "$root/bin/dots" "$repo/bin/"
  printf '#!/usr/bin/env bash\n' > "$repo/bin/agents-sync"
  cat > "$tmp/stubs/chezmoi" <<EOF
#!/usr/bin/env bash
case "\$1" in
  execute-template) [[ -n "$1" ]] && echo "$1" || exit 1 ;;
esac
EOF
  printf '#!/usr/bin/env bash\necho "$*" >> "%s/brew.log"\necho changed >> "${3#--file=}"\n' "$tmp" > "$tmp/stubs/brew"
  chmod +x "$repo/bin/agents-sync" "$tmp/stubs/chezmoi" "$tmp/stubs/brew"
  export PATH="$tmp/stubs:$PATH"
  git -C "$repo" init -q
  git -C "$repo" config user.name test
  git -C "$repo" config user.email test@example.com
  git -C "$repo" add -A
  git -C "$repo" commit -qm init
}

check() { # <description> <command...>
  local desc="$1"; shift
  if "$@"; then echo "ok   $desc"; else echo "FAIL $desc"; failures=$((failures + 1)); fi
}

test_dumps_into_the_chosen_brewfile() {
  setup mini
  "$repo/bin/dots" > /dev/null
  check "brew dumps into Brewfile.mini" \
    test "$(cat "$tmp/brew.log")" = "bundle dump --file=$repo/Brewfile.mini --force"
  check "the dump is committed" test -z "$(git -C "$repo" status --porcelain)"
}

test_refuses_without_a_chosen_brewfile() {
  setup ""
  check "fails when this Mac has no Brewfile chosen" \
    bash -c "! '$repo/bin/dots' > /dev/null 2>&1"
  check "brew is not called" test ! -e "$tmp/brew.log"
  check "nothing is committed" test "$(git -C "$repo" rev-list --count HEAD)" = 1
}

for t in $(declare -F | awk '$3 ~ /^test_/ {print $3}'); do "$t"; done
exit $((failures > 0))
