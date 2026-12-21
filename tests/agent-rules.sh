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
# Real directories stay with the provider or repo that owns them.
for source in "$HOME/Projects/brain/skills/example" "$HOME/.claude/skills/gh-stack" "$HOME/.claude/skills/other"; do
  mkdir -p "$source"
  echo local > "$source/SKILL.md"
done
bin/agent-rules install
bin/agent-rules install
for provider in .agents .claude; do
  cmp agents/skills/plan-harness/REFERENCE.md "$HOME/$provider/skills/plan-harness/REFERENCE.md"
  test "$(readlink "$HOME/$provider/skills/done-check")" = "$root/agents/skills/done-check"
  cmp "$HOME/Projects/brain/skills/example/SKILL.md" "$HOME/$provider/skills/example/SKILL.md"
done
test ! -e "$HOME/.agents/skills/other"
cmp "$HOME/.claude/skills/gh-stack/SKILL.md" "$HOME/.agents/skills/gh-stack/SKILL.md"
mkdir agents/skills/new-task
echo 'new task' > agents/skills/new-task/SKILL.md
bin/agent-rules install
bin/agent-rules skills > "$tmp/list"
grep -Fq "$root/agents/skills/new-task/SKILL.md" "$tmp/list"
echo 'updated task' > agents/skills/new-task/SKILL.md
grep -q updated "$HOME/.agents/skills/new-task/SKILL.md"
rm agents/skills/new-task/SKILL.md
bin/agent-rules install
test ! -L "$HOME/.agents/skills/new-task"
test ! -L "$HOME/.claude/skills/new-task"
rmdir agents/skills/new-task
rm "$HOME/.agents/skills/done-check"
mkdir "$HOME/.agents/skills/done-check"
echo personal > "$HOME/.agents/skills/done-check/SKILL.md"
if bin/agent-rules install 2>/dev/null; then exit 1; fi
test "$(cat "$HOME/.agents/skills/done-check/SKILL.md")" = personal
rm -r "$HOME/.agents/skills/done-check"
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
