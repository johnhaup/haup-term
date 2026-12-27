#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
steps() {
  bin/gcp-android-signin "$tmp" --print --name Example --package org.example.app \
    --email app@example.org --home https://example.org --privacy https://example.org/privacy \
    --debug-sha1 "$debug" --upload-sha1 "$upload" "$@"
}
fingerprint() { local n; for n in {1..19}; do printf '%s:' "$1"; done; printf '%s' "$1"; }
debug=$(fingerprint 01)
upload=$(fingerprint 02)
classic=$(fingerprint 03)
pqc=$(fingerprint 04)
previous=$(fingerprint 05)

steps --play-sha1 "$classic" > "$tmp/basic"
[[ $(grep -c '^## 6\.' "$tmp/basic") == 3 ]]
steps --play-sha1 "$classic" --play-pqc-sha1 "$pqc" --play-previous-sha1 "$previous" > "$tmp/hybrid"
[[ $(grep -c '^## 6\.' "$tmp/hybrid") == 5 ]]
for sha in "$classic" "$pqc" "$previous"; do
  grep -F "SHA-1 certificate fingerprint: \`$sha\`" "$tmp/hybrid" > /dev/null
done
steps --testing test@example.org > "$tmp/testing"
if grep -q 'Play signing' "$tmp/testing"; then exit 1; fi
if steps --play-pqc-sha1 00:00 2>/dev/null; then exit 1; fi
