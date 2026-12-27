#!/bin/bash
# When claude-idle types /compact into an idle tab, with a stubbed wezterm.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp" XDG_CACHE_HOME="$tmp/cache" PATH="$tmp:$PATH" WEZTERM_PANE=1 SENT="$tmp/sent" BOX="$tmp/box"
cat > "$tmp/wezterm" <<'SH'
#!/bin/bash
rule='────────────────────'
case "$2" in
  get-text) [[ "$(cat "$BOX")" == dialog ]] && echo 'Pick one' || printf '%s\n❯ %b\n%s\n  status\n' "$rule" "$(cat "$BOX")" "$rule" ;;
  send-text) text="${!#}"; printf '%q\n' "$text" >> "$SENT"; [[ "$text" == /compact ]] && printf '%s' "$AFTER" > "$BOX" ;;
  list) echo '[]' ;;
esac
SH
chmod +x "$tmp/wezterm"
n=0
# check <what> <expected sends> <box> <tokens> <seconds to expiry> <ttl> <threshold> [box after typing] [idle: yes/no]
check() {
  n=$((n + 1)); local id="s$n" want="$2" now
  : > "$SENT"; printf '%s' "$3" > "$BOX"; export AFTER="${8:-/compact}" CLAUDE_IDLE_COMPACT_TOKENS="$7"
  now=$(date +%s)
  [[ "${9:-yes}" == no ]] || echo "{\"session_id\":\"$id\",\"hook_event_name\":\"Stop\"}" | "$repo/bin/claude-idle" hook
  for _ in 1 2; do
    echo "{\"session_id\":\"$id\",\"prompt_cache\":{\"ttl\":\"$6\",\"expires_at\":$((now + $5)),\"recache_tokens_if_cold\":$4}}" |
      "$repo/bin/claude-idle" statusline >/dev/null
    sleep 1.6
  done
  local got; got=$(paste -sd' ' "$SENT")
  [[ "$got" == "$want" ]] || { echo "FAIL $1: sent '$got', wanted '$want'"; exit 1; }
}
both="/compact \$'\\r'"
check "large, idle, about to expire: once" "$both" "" 150000 300 1h 100000
check "dim suggestion is not a draft" "$both" '\e[0;2mTry this\e[0m' 150000 300 1h 100000
check "draft" "" "half typed" 150000 300 1h 100000
check "dialog" "" dialog 150000 300 1h 100000
check "typed over: no Enter" "/compact" "" 150000 300 1h 100000 "/compacthey"
check "small session" "" "" 50000 300 1h 100000
check "too early" "" "" 150000 1800 1h 100000
check "already expired" "" "" 150000 -5 1h 100000
check "5-minute cache" "" "" 150000 200 5m 100000
check "working, not idle" "" "" 150000 300 1h 100000 /compact no
check "setting off" "" "" 150000 300 1h ""
echo "claude-idle: ok"
