#!/bin/bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home"
mkdir -p "$HOME/.claude/rules" "$tmp/repo/bin"
cp -R "$repo/agents" "$tmp/repo/"
cp "$repo/bin/agent-rules" "$tmp/repo/bin/"
cd "$tmp/repo"
root=$(pwd -P)
ln -s "$root/plugins/haup/rules/linear.md" "$HOME/.claude/rules/linear.md"
ln -s "$root/plugins/haup/rules/react-native.md" "$HOME/.claude/rules/react-native.md"
printf 'local services\n' > "$HOME/.claude/CLAUDE.md"
printf 'other rules\n' > "$HOME/.claude/rules/local.md"
bin/agent-rules install
bin/agent-rules install
test ! -L "$HOME/.claude/rules/linear.md"
test "$(cat "$HOME/.claude/CLAUDE.md")" = 'local services'
test "$(cat "$HOME/.claude/rules/local.md")" = 'other rules'
cmp agents/AGENTS.md "$HOME/.claude/rules/haup-global.md"
cmp agents/AGENTS.md "$HOME/.codex/AGENTS.md"
cmp agents/rules/react-native.md "$HOME/.claude/rules/react-native.md"
bin/agent-rules runner > "$tmp/output"
grep -q 'Motion state lives on the UI thread' "$tmp/output"
grep -q 'A header that stays on screen' "$tmp/output"
! grep -q 'The board' "$tmp/output" || exit 1
printf 'one change\n' > agents/rules/new.md
bin/agent-rules install
cmp agents/rules/new.md "$HOME/.claude/rules/new.md"
bin/agent-rules runner > "$tmp/output"
grep -q 'one change' "$tmp/output"
rm agents/rules/new.md
bin/agent-rules install
test ! -L "$HOME/.claude/rules/new.md"
rm "$HOME/.codex/AGENTS.md"
echo local > "$HOME/.codex/AGENTS.md"
if bin/agent-rules install 2>/dev/null; then exit 1; fi
test "$(cat "$HOME/.codex/AGENTS.md")" = local
export HOME="$tmp/clean"
bin/agent-rules install
cmp agents/AGENTS.md "$HOME/.claude/CLAUDE.md"
test ! -e "$HOME/.claude/rules/haup-global.md"
echo "agent-rules checks passed"
# An update from main reaches existing links. A dirty checkout remains untouched.
git init -q -b main
git add agents bin
git -c user.name=Test -c user.email=test@example.invalid commit -qm first
git clone -q . "$tmp/remote"
git remote add origin "$tmp/remote"
echo "new mobile standard" >> "$tmp/remote/agents/rules/react-native.md"
git -C "$tmp/remote" -c user.name=Test -c user.email=test@example.invalid commit -qam next
bin/agent-rules sync
grep -q 'new mobile standard' "$HOME/.claude/rules/react-native.md"
echo 'unsaved' >> agents/rules/git.md
if bin/agent-rules sync 2>/dev/null; then exit 1; fi
grep -q unsaved agents/rules/git.md
echo "sync checks passed"
