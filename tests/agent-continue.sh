#!/bin/bash
# Exercise the new shell with real quoting and stubbed CLIs, without opening a tab.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp" PATH="$tmp:$PATH"
TEST_ZSH="$(command -v zsh)"
export TEST_ZSH
mkdir "$tmp/my repo"
printf "Keep \"quotes\" and \$variables\nNext line\n" > "$tmp/handoff notes.md"
cat > "$tmp/wezterm" <<'SH'
#!/bin/bash
set -eu
if [[ "$2" == spawn ]]; then
  cd "$4"
  shift 7
  "$TEST_ZSH" -fc "$@"
  echo 31
fi
SH
cat > "$tmp/codex" <<'SH'
#!/bin/bash
set -eu
printf '%s\n' "${0##*/}" "$(pwd -P)" "$@" > "$HOME/actual"
SH
cp "$tmp/codex" "$tmp/claude"
printf '#!/bin/bash\nexit 0\n' > "$tmp/zsh"
chmod +x "$tmp"/{wezterm,codex,claude,zsh}
for client in codex claude legacy; do
  case $client in
    codex) launcher=("$repo/bin/agent-continue" codex); flags=(--model gpt-test) ;;
    claude) launcher=("$repo/bin/agent-continue" claude); flags=(--model sonnet --effort high) ;;
    legacy) launcher=("$repo/bin/claude-continue"); flags=(--model sonnet --effort high) ;;
  esac
  "${launcher[@]}" "${flags[@]}" "$tmp/handoff notes.md" "$tmp/my repo" >/dev/null
  printf '%s\n' "${client/legacy/claude}" "$(cd "$tmp/my repo" && pwd -P)" "${flags[@]}" -- "$(cat "$tmp/handoff notes.md")" > "$tmp/expected"
  cmp "$tmp/expected" "$tmp/actual"
done
if "$repo/bin/agent-continue" unknown "$tmp/handoff notes.md" 2>/dev/null; then exit 1; fi
echo 'handoff checks passed'
