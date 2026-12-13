#!/bin/bash
# Tests for hooks/handover-reminder.sh. Run: bash tests/handover-reminder.sh
set -u
HERE="$(cd "$(dirname "$0")/.." && pwd)"
HOOK="$HERE/hooks/handover-reminder.sh"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/cl-handover.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
PASS=0; FAIL=0
check() { if [ "$2" = "$3" ]; then PASS=$((PASS+1)); else FAIL=$((FAIL+1)); echo "FAIL: $1 (got: $2)"; fi; }
run() { HOME="$TMP/home" CLAUDE_PROJECT_DIR="$1" bash "$HOOK" "$2"; }

# No context at all: silent, exit 0.
mkdir -p "$TMP/none"
check "no context, pre" "$(run "$TMP/none" pre; echo "rc=$?")" "rc=0"
check "no context, post" "$(run "$TMP/none" post; echo "rc=$?")" "rc=0"

# The starting file alone holds no section: silent.
mkdir -p "$TMP/empty/context"
cp "$HERE/skills/session-start/scaffold/handover.md" "$TMP/empty/context/handover.md"
check "starting file, pre" "$(run "$TMP/empty" pre)" ""
check "starting file, post" "$(run "$TMP/empty" post)" ""

# Two open sessions, one with a quote and a backslash in its topic.
mkdir -p "$TMP/two/context"
cp "$TMP/empty/context/handover.md" "$TMP/two/context/handover.md"
printf '\n## website — started 2026-12-13 15:02\n\n**Updated:** 2026-12-13 15:09\n\n## a "b" \\c — begonnen 2026-12-13 16:00\n' >> "$TMP/two/context/handover.md"
PRE="$(run "$TMP/two" pre)"
check "pre names both" "$(printf '%s\n' "$PRE" | grep -c -- ' — ')" "2"
check "pre is plain text" "$(printf '%s' "$PRE" | head -c 1)" "A"
POST="$(run "$TMP/two" post)"
if command -v python3 >/dev/null 2>&1; then
  TEXT="$(printf '%s' "$POST" | python3 -c 'import json,sys; d=json.load(sys.stdin)["hookSpecificOutput"]; assert d["hookEventName"]=="SessionStart"; print(d["additionalContext"])' 2>&1)"
  check "post is valid JSON naming both" "$(printf '%s\n' "$TEXT" | grep -c -- ' — ')" "2"
  check "post keeps quote and backslash" "$(printf '%s\n' "$TEXT" | grep -c 'a "b" \\c')" "1"
fi

# No context in the working folder, a standard context named in the home folder.
mkdir -p "$TMP/home/.context-loop"
printf 'main | %s | default\naccess-asked: yes\n' "$TMP/two" > "$TMP/home/.context-loop/contexts.md"
check "standard context found" "$(run "$TMP/none" pre | grep -c -- ' — ')" "2"
rm "$TMP/home/.context-loop/contexts.md"

# An unknown mode prints nothing.
check "unknown mode" "$(run "$TMP/two" other; echo "rc=$?")" "rc=0"

echo "$PASS passed, $FAIL failed"
[ "$FAIL" = "0" ]
