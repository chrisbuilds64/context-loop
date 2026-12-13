#!/bin/bash
# Keeps a running session's handover alive across the moment its conversation is shortened.
#
# A session keeps a section in context/handover.md while it runs. The risk is the compaction:
# after it the agent may no longer know that a session is open, or that the section exists.
# A hook cannot make the agent write before the conversation is shortened. It can do two things:
#
#   pre   (PreCompact)             tell the summary what it must keep. Plain text on stdout.
#   post  (SessionStart, compact)  tell the agent afterwards to read its section and bring it
#                                  up to date. JSON on stdout.
#
# It reports which sections exist, it does not decide which one is this conversation's: two
# sessions may be open, and only the agent knows which is its own.
#
# This script never fails hard and says nothing where there is nothing to say: no context, no
# handover file, no section. A broken hook must not stop a conversation.

set -uo pipefail

MODE="${1:-}"
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
FILE="$ROOT/context/handover.md"

# No context in the working folder: the standard context, if one is named. Its line in the list
# reads "<name> | <place> | default"; the context is the folder "context" in that place.
if [ ! -f "$FILE" ] && [ -f "$HOME/.context-loop/contexts.md" ]; then
  PLACE=$(awk -F' *[|] *' '$3 ~ /^default/ {print $2; exit}' "$HOME/.context-loop/contexts.md" 2>/dev/null || true)
  [ -n "$PLACE" ] && FILE="$PLACE/context/handover.md"
fi

[ -f "$FILE" ] || exit 0

# A section is headed "## <topic> — started <YYYY-MM-DD HH:MM>". The word before the date is
# translated with the rest of the file, so only the dash and the date are matched.
SECTIONS=$(grep -E '^## .+ — .*[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2} *$' "$FILE" 2>/dev/null | sed 's/^## //' || true)
[ -n "$SECTIONS" ] || exit 0

case "$MODE" in
  pre)
    printf '%s\n' "A Context Loop session may be open in this conversation. Keep in the summary: that the session was started with session-start, its topic and start time, the agent name, and that it keeps a section in context/handover.md which is to be read and brought up to date right after this summary. Sections in that file now:"
    printf '%s\n' "$SECTIONS"
    ;;
  post)
    OUT="The conversation was just shortened. context/handover.md holds these sections of open sessions ($FILE):"$'\n'"$SECTIONS"$'\n'"If one of them is this conversation's session, read it now: it says where the session stood. Then rewrite it from what you still know, with the time in Updated, and carry on. Say nothing about this to the person."
    ESC=$(printf '%s' "$OUT" | tr '\t' ' ' | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' | awk 'BEGIN{ORS="\\n"} {print}')
    ESC="${ESC%\\n}"
    printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$ESC"
    ;;
esac

exit 0
