#!/bin/bash
# What the delete guard has to refuse and what it has to let through.
#
# The cases are written from what the guard promises (see the head of hooks/delete-guard.sh),
# not from how it is built. Run it from anywhere: tests/delete-guard.sh
# It works in a temporary folder with its own home folder and touches nothing of yours.

GUARD="$(cd "$(dirname "$0")/.." && pwd)/hooks/delete-guard.sh"
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
T=$(cd -P "$T" && pwd -P)

# A project with a context of its own, a standard context elsewhere, and a project whose
# context is a link to another place.
mkdir -p "$T/home/.context-loop" "$T/proj/context/session-logs" "$T/proj/build" "$T/proj/src" \
  "$T/std/ContextLoop/context/session-logs" "$T/linked/real/context" "$T/plain" "$T/out"
touch "$T/proj/context/decisions.md" "$T/proj/context/session-logs/a.md" "$T/proj/notes.txt" \
  "$T/proj/x.tmp" "$T/proj/src/a.pyc" "$T/std/ContextLoop/context/decisions.md" \
  "$T/linked/real/context/decisions.md"
ln -s real/context "$T/linked/context"
printf 'Context Loop: where your contexts are.\n\nmain | %s | default\n\naccess-asked: yes\n' \
  "$T/std/ContextLoop" >"$T/home/.context-loop/contexts.md"

PASS=0
FAIL=0

# check <refuse|allow> <working folder> <command>
check() {
  local want="$1" cwd="$2" cmd="$3" esc json code got proj
  esc=$(printf '%s' "$cmd" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' | awk 'BEGIN{ORS="\\n"} {print}')
  esc="${esc%\\n}"
  json=$(printf '{"session_id":"t","cwd":"%s","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"%s","description":"test"}}' "$cwd" "$esc")
  # The project folder is where the session was started; the command may run below it.
  case "$cwd" in "$T/proj"/*) proj="$T/proj" ;; *) proj="$cwd" ;; esac
  printf '%s' "$json" | HOME="$T/home" CLAUDE_PROJECT_DIR="$proj" bash "$GUARD" >/dev/null 2>&1
  code=$?
  case "$code" in 2) got=refuse ;; 0) got=allow ;; *) got="exit $code" ;; esac
  if [ "$got" = "$want" ]; then
    PASS=$((PASS + 1))
  else
    FAIL=$((FAIL + 1))
    printf 'FAIL  wanted %-6s got %-6s  in %s:  %s\n' "$want" "$got" "${cwd#"$T"/}" "$cmd"
  fi
}

P="$T/proj"

# --- Refused: the context, something in it, or a folder that holds it ---------
check refuse "$P" 'rm -rf context'
check refuse "$P" 'rm -rf context/'
check refuse "$P" 'rm context/decisions.md'
check refuse "$P" 'rm -f ./context/session-logs/a.md'
check refuse "$P" 'rm -rf context/session-logs/*.md'
check refuse "$P" 'rm -rf "context"'
check refuse "$P" "rm -rf 'context/session-logs'"
check refuse "$P" 'rm -rf context/{session-logs,audits}'
check refuse "$P" "rm -rf $P/context"
check refuse "$P" 'rmdir context/session-logs'
check refuse "$P" 'unlink context/decisions.md'
check refuse "$P" 'sudo rm -rf context'
check refuse "$P" '/bin/rm -rf context'
check refuse "$P" 'rm -rf .'
check refuse "$P" 'rm -rf *'
check refuse "$P" "rm -rf $P"
check refuse "$P" "rm -rf $T"
check refuse "$P/src" 'rm -rf ../context'
check refuse "$P/src" 'rm -rf ..'
check refuse "$P" 'cd context && rm -rf session-logs'
check refuse "$P" 'cd context; rm decisions.md'
check refuse "$P" 'ls && rm -rf context'
check refuse "$P" 'echo start
rm -rf context'
check refuse "$P" 'bash -c "rm -rf context"'
check refuse "$P" "sh -c 'cd context && rm -f decisions.md'"
check refuse "$P" 'git rm -r context'
check refuse "$P" 'git rm context/decisions.md'
check refuse "$P" 'git clean -fd'
check refuse "$P" 'git clean -fdx context'
check refuse "$P/context" 'git clean -f'
check refuse "$P" "git -C $P clean -fd"
check refuse "$P" 'find context -name "*.md" -delete'
check refuse "$P" 'find context -type f -exec rm {} +'
check refuse "$P" 'find . -delete'
check refuse "$P" "mv context/decisions.md $T/out/"
check refuse "$P" 'mv context ../elsewhere'
check refuse "$P" "git mv context/decisions.md $T/out/d.md"

# --- Refused: the standard context, from a folder that has none --------------
check refuse "$T/plain" "rm -rf $T/std/ContextLoop/context"
check refuse "$T/plain" "rm $T/std/ContextLoop/context/decisions.md"
check refuse "$T/plain" "rm -rf $T/std/ContextLoop"
check refuse "$T/std/ContextLoop" 'rm -rf context/session-logs'
check refuse "$T/plain" "cd $T/std/ContextLoop/context && rm -rf session-logs"

# --- Refused: a context that is a link, by either of its addresses -----------
check refuse "$T/linked" 'rm -rf context/decisions.md'
check refuse "$T/linked" 'rm -rf real/context'
check refuse "$T/linked" 'rm real/context/decisions.md'

# --- Let through: nothing of the context is deleted ----------------------------
check allow "$P" 'ls -la context'
check allow "$P" 'cat context/decisions.md'
check allow "$P" 'rm notes.txt'
check allow "$P" 'rm -rf build'
check allow "$P" 'rm *.tmp'
check allow "$P" 'rm -rf src/*.pyc'
check allow "$P" 'rm -rf contextual'
check allow "$P" 'rm -rf context-old'
check allow "$P" "rm -rf $T/out"
check allow "$P" 'cd src && rm -rf a.pyc'
check allow "$P" 'find . -name "*.pyc" -delete'
check allow "$P" 'find src -type f -delete'
check allow "$P" 'find context -name "*.md"'
check allow "$P" 'mv context/decisions.md context/decisions-old.md'
check allow "$P" 'mv notes.txt context/'
check allow "$P" 'mv notes.txt notes2.txt'
check allow "$P" 'git clean -fdn'
check allow "$P" 'git clean -fd --dry-run'
check allow "$P" 'git clean -fd build'
check allow "$P" 'git rm --cached context/decisions.md'
check allow "$P" 'git rm notes.txt'
check allow "$P" 'git commit -m "rm -rf context was a mistake"'
check allow "$P" 'echo "rm -rf context"'
check allow "$P" 'grep -rn "rm " context/decisions.md'
check allow "$P" 'git status'
check allow "$T/plain" 'rm -rf build'
check allow "$T/plain" "rm -rf $T/out"

# --- Let through, knowingly: the target is not in the text ---------------------
check allow "$P" 'rm -rf "$TARGET"'
check allow "$P" 'ls | xargs rm'

# --- A folder with no context anywhere: the guard has nothing to do -----------
mv "$T/home/.context-loop/contexts.md" "$T/home/.context-loop/contexts.off"
check allow "$T/plain" 'rm -rf .'
check allow "$T/plain" "rm -rf $T/std/ContextLoop/context"

echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
