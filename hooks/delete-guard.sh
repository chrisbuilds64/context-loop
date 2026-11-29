#!/bin/bash
# PreToolUse hook for the shell tool — refuses a command that would delete the context.
# Runs in Claude Code, and in Codex, which reads the same hook file (see COMPATIBILITY.md).
#
# It exists because everything else in Context Loop is text the agent is asked to follow, and
# the context is the one thing that cannot be rebuilt from anywhere: the session logs, the
# decisions, the project state. "Do not delete it" as a sentence in a rules file holds until the
# day it does not. This is the one place where the loop does not ask the agent; it stops it.
#
# What it refuses, when the target is a `context` folder, something in it, or a folder above it:
#   rm, rmdir, unlink, shred, trash · git rm · git clean (not a dry run) · find … -delete and
#   find … -exec rm · mv and git mv from inside the context to outside it
# The same inside `bash -c "…"` and after `sudo`.
#
# Which contexts it guards: the `context` folder of the project, and every context listed in
# ~/.context-loop/contexts.md. It reads that list for the places only; it opens no file inside
# a context.
#
# What it does not do, and does not pretend to:
#   - It reads the command as text. A target hidden in a variable, in `$(…)`, behind `xargs` or
#     inside a script file passes. It catches the plain cases, which are the ones that happen.
#   - It guards deleting, not overwriting. An edit or a redirect into a file is not its business.
#   - It can refuse too much: a here-document whose text contains `rm -rf context` is read as a
#     command. The refusal says why, and the file tools are not affected.
#
# There is no switch to turn it off, on purpose: a guard the agent can switch off is a sentence
# again. A person who wants something in the context deleted runs the command themselves.
#
# Contract: the tool call arrives as JSON on stdin. Exit 0 lets it through. Exit 2 refuses it,
# and what is written to stderr is shown to the agent. Anything this script cannot work out, it
# lets through — a broken guard must not stop the work.
#
# Needs nothing but a shell (bash 3.2 or newer), like the session-start hook.

INPUT=$(cat)

# Most commands delete nothing. They leave here, before any parsing. The test is loose on
# purpose (a line break arrives as the two letters \n, glued to the next word); what it lets in
# by mistake is only read more closely.
printf '%s' "$INPUT" | grep -qE '(rm|rmdir|unlink|shred|trash|mv|clean)([^[:alnum:]_-]|$)|-delete' || exit 0

# --- Small tools --------------------------------------------------------------

# A JSON string value by key, still escaped. The last occurrence wins; a key quoted inside the
# command itself is escaped there and does not match.
json_value() {
  printf '%s' "$INPUT" | tr '\n' ' ' | sed -nE 's/.*"'"$1"'"[[:space:]]*:[[:space:]]*"((\\.|[^"\\])*)".*/\1/p'
}

unjson() {
  local s="$1" o="" c n i=0 len=${#1}
  while [ "$i" -lt "$len" ]; do
    c="${s:i:1}"
    if [ "$c" = "\\" ] && [ $((i + 1)) -lt "$len" ]; then
      n="${s:i+1:1}"
      i=$((i + 2))
      case "$n" in
        n) o+=$'\n' ;;
        t) o+=" " ;;
        r) ;;
        *) o+="$n" ;;
      esac
    else
      o+="$c"
      i=$((i + 1))
    fi
  done
  printf '%s' "$o"
}

# C:\Users\ana → /c/Users/ana, so that a Windows path compares with what the shell reports.
posixify() {
  local p="$1"
  case "$p" in
    [A-Za-z]:[\\/]*)
      local drive
      drive=$(printf '%s' "${p:0:1}" | tr 'A-Z' 'a-z')
      p="/$drive/${p:3}"
      p="${p//\\//}"
      ;;
  esac
  printf '%s' "$p"
}

# An absolute path without `.`, `..` and doubled slashes. Text only; nothing is looked up.
norm() {
  local p="$1" out="" part
  local IFS='/'
  set -f
  for part in $p; do
    case "$part" in
      '' | .) ;;
      ..) out="${out%/*}" ;;
      *) out="$out/$part" ;;
    esac
  done
  set +f
  printf '%s' "${out:-/}"
}

# The same path with links in its folders followed, as far as the folders exist.
physical() {
  local p="$1" rest="" base
  while [ ! -d "$p" ] && [ "$p" != "/" ] && [ -n "$p" ]; do
    base="${p##*/}"
    rest="/$base$rest"
    p="${p%/*}"
    [ -z "$p" ] && p="/"
  done
  p=$(cd -P "$p" 2>/dev/null && pwd -P) || return 1
  [ "$p" = "/" ] && p=""
  printf '%s' "${p}${rest}"
}

# --- Which contexts there are ---------------------------------------------------

CTX=()

add_ctx() {
  local raw phys e
  raw=$(posixify "$1")
  [ -d "$raw" ] || return 0
  raw=$(norm "$raw")
  phys=$(physical "$raw") || phys="$raw"
  for e in "$raw" "$phys"; do
    case " ${CTX[*]-} " in *" $e "*) continue ;; esac
    CTX+=("$e")
  done
}

CWD=$(unjson "$(json_value cwd)")
[ -z "$CWD" ] && CWD=$(pwd)
CWD=$(norm "$(posixify "$CWD")")

[ -n "${CLAUDE_PROJECT_DIR:-}" ] && add_ctx "$CLAUDE_PROJECT_DIR/context"
add_ctx "$CWD/context"

LIST="$HOME/.context-loop/contexts.md"
if [ -f "$LIST" ]; then
  while IFS='|' read -r _ PLACE _; do
    PLACE="${PLACE#"${PLACE%%[![:space:]]*}"}"
    PLACE="${PLACE%"${PLACE##*[![:space:]]}"}"
    [ -z "$PLACE" ] && continue
    case "$PLACE" in "~"/*) PLACE="$HOME/${PLACE#\~/}" ;; esac
    add_ctx "$PLACE/context"
  done <"$LIST"
fi

[ "${#CTX[@]}" -eq 0 ] && exit 0

# --- Refusing --------------------------------------------------------------------

refuse() {
  # $1 what the command would touch, $2 the context it belongs to
  {
    echo "Context Loop refused this command: it would delete $1"
    echo "That is the context folder $2, something in it, or a folder that holds it. The context"
    echo "is the record of the work: session logs, decisions, the project state. Context Loop does"
    echo "not let an agent delete it, whatever the reason."
    echo "Do not try another way to remove it. If it really should go, tell the person what you"
    echo "were about to delete and why, and let them run the command themselves."
  } >&2
  exit 2
}

# 0 when $1 is $2 or lies inside it.
within() {
  [ "$1" = "$2" ] && return 0
  case "$1" in "$2"/*) return 0 ;; esac
  return 1
}

# Refuses when the path is a context, lies in one, or (with "tree") holds one.
check_path() {
  local target="$1" mode="${2:-tree}" abs phys c t
  case "$target" in
    /*) abs=$(norm "$target") ;;
    *) abs=$(norm "$DIR/$target") ;;
  esac
  phys=$(physical "$abs") || phys="$abs"
  for c in "${CTX[@]}"; do
    for t in "$abs" "$phys"; do
      within "$t" "$c" && refuse "$t" "$c"
      [ "$mode" = "tree" ] && within "$c" "$t" && refuse "$t" "$c"
    done
  done
  return 0
}

# One word of a command that names what is to be deleted.
check_word() {
  local w="$1" mode="${2:-tree}" m
  w=$(posixify "$w")
  case "$w" in
    "~") w="$HOME" ;;
    "~"/*) w="$HOME/${w#\~/}" ;;
  esac
  w="${w//\$\{HOME\}/$HOME}"
  w="${w//\$HOME/$HOME}"
  # A target that is worked out when the command runs cannot be read from the text.
  case "$w" in *'$'* | *'`'*) return 0 ;; esac
  case "$w" in
    *'*'* | *'?'* | *'['*)
      # A pattern deletes what it matches, so look at what it matches. Nothing matched,
      # nothing deleted.
      while IFS= read -r m; do
        [ -n "$m" ] && check_path "$m" "$mode"
      done < <(cd "$DIR" 2>/dev/null && compgen -G "$w")
      ;;
    *) check_path "$w" "$mode" ;;
  esac
  return 0
}

# --- Reading one command ----------------------------------------------------------

DIR="$CWD"
DEPTH=0

is_delete_verb() {
  case "${1##*/}" in rm | rmdir | unlink | shred | trash) return 0 ;; esac
  return 1
}

# The words of one simple command, in W.
run_segment() {
  local n=${#W[@]} i=0 verb a
  [ "$n" -eq 0 ] && return 0

  # Skip what stands in front of the command itself.
  while [ "$i" -lt "$n" ]; do
    a="${W[$i]}"
    case "$a" in
      sudo | command | exec | time | nohup | env | builtin) i=$((i + 1)) ;;
      [A-Za-z_]*=*) i=$((i + 1)) ;;
      -*) [ "$i" -gt 0 ] && i=$((i + 1)) || break ;;
      *) break ;;
    esac
  done
  [ "$i" -ge "$n" ] && return 0
  verb="${W[$i]##*/}"
  i=$((i + 1))

  case "$verb" in
    cd | pushd)
      a="${W[$i]-}"
      case "$a" in
        '') DIR="$HOME" ;;
        - | *'$'* | *'`'*) ;;
        "~") DIR="$HOME" ;;
        "~"/*) DIR=$(norm "$HOME/${a#\~/}") ;;
        /*) DIR=$(norm "$a") ;;
        *) DIR=$(norm "$DIR/$a") ;;
      esac
      ;;

    rm | rmdir | unlink | shred | trash)
      local opts=1
      while [ "$i" -lt "$n" ]; do
        a="${W[$i]}"
        i=$((i + 1))
        if [ "$opts" = 1 ]; then
          [ "$a" = "--" ] && { opts=0; continue; }
          case "$a" in -*) continue ;; esac
        fi
        check_word "$a"
      done
      ;;

    mv)
      local -a args=()
      while [ "$i" -lt "$n" ]; do
        a="${W[$i]}"
        i=$((i + 1))
        case "$a" in -*) continue ;; esac
        args+=("$a")
      done
      check_move "${args[@]-}"
      ;;

    git)
      local saved="$DIR" sub="" dry=0 cached=0
      local -a args=()
      # Options before the subcommand; -C changes where git works.
      while [ "$i" -lt "$n" ]; do
        a="${W[$i]}"
        case "$a" in
          -C)
            a="${W[$((i + 1))]-}"
            case "$a" in
              /*) DIR=$(norm "$a") ;;
              *'$'* | '') ;;
              *) DIR=$(norm "$DIR/$a") ;;
            esac
            i=$((i + 2))
            ;;
          -c) i=$((i + 2)) ;;
          -*) i=$((i + 1)) ;;
          *) break ;;
        esac
      done
      sub="${W[$i]-}"
      i=$((i + 1))
      while [ "$i" -lt "$n" ]; do
        a="${W[$i]}"
        i=$((i + 1))
        case "$a" in
          --dry-run) dry=1 ;;
          --cached) cached=1 ;;
          --) ;;
          --*) ;;
          -*) case "$a" in *n*) dry=1 ;; esac ;;
          *) args+=("$a") ;;
        esac
      done
      case "$sub" in
        clean)
          if [ "$dry" = 0 ]; then
            if [ "${#args[@]}" -eq 0 ]; then
              check_path "$DIR"
            else
              for a in "${args[@]}"; do check_word "$a"; done
            fi
          fi
          ;;
        rm)
          if [ "$cached" = 0 ] && [ "${#args[@]}" -gt 0 ]; then
            for a in "${args[@]}"; do check_word "$a"; done
          fi
          ;;
        mv) check_move "${args[@]-}" ;;
      esac
      DIR="$saved"
      ;;

    find)
      local -a paths=()
      local deletes=0 filtered=0 inexpr=0 prev=""
      while [ "$i" -lt "$n" ]; do
        a="${W[$i]}"
        i=$((i + 1))
        if [ "$inexpr" = 0 ]; then
          case "$a" in
            -H | -L | -P) continue ;;
            -* | '(' | '!') inexpr=1 ;;
            *) paths+=("$a"); continue ;;
          esac
        fi
        case "$a" in
          -delete) deletes=1 ;;
          -depth | -mindepth | -maxdepth | -exec | -execdir | -ok | -print | -print0) ;;
          -*) filtered=1 ;;
          *)
            case "$prev" in
              -exec | -execdir | -ok) is_delete_verb "$a" && deletes=1 ;;
            esac
            ;;
        esac
        prev="$a"
      done
      if [ "$deletes" = 1 ]; then
        [ "${#paths[@]}" -eq 0 ] && paths=(".")
        # With a test such as -name, a find that starts above the context may well mean
        # something else (`find . -name '*.pyc' -delete`). It is refused only when it starts
        # in the context, or deletes everything below its start.
        for a in "${paths[@]}"; do
          if [ "$filtered" = 1 ]; then check_word "$a" inside; else check_word "$a"; fi
        done
      fi
      ;;

    bash | sh | zsh | dash)
      while [ "$i" -lt "$n" ]; do
        a="${W[$i]}"
        i=$((i + 1))
        case "$a" in
          -*c*)
            [ "$i" -lt "$n" ] && [ "$DEPTH" -lt 3 ] && {
              DEPTH=$((DEPTH + 1))
              scan "${W[$i]}"
              DEPTH=$((DEPTH - 1))
            }
            return 0
            ;;
          -*) ;;
          *) return 0 ;;
        esac
      done
      ;;
  esac
  return 0
}

# Moving something out of a context takes it away from there just the same.
check_move() {
  local n=$# dest last abs phys c s t inside
  [ "$n" -lt 2 ] && return 0
  dest="${!n}"
  case "$dest" in *'$'* | *'`'*) dest="" ;; esac
  for c in "${CTX[@]}"; do
    inside=0
    if [ -n "$dest" ]; then
      dest=$(posixify "$dest")
      case "$dest" in
        "~") abs="$HOME" ;;
        "~"/*) abs=$(norm "$HOME/${dest#\~/}") ;;
        /*) abs=$(norm "$dest") ;;
        *) abs=$(norm "$DIR/$dest") ;;
      esac
      phys=$(physical "$abs") || phys="$abs"
      for t in "$abs" "$phys"; do
        [ "$t" != "$c" ] && within "$t" "$c" && inside=1
      done
    fi
    [ "$inside" = 1 ] && continue
    last=$((n - 1))
    for s in "${@:1:$last}"; do
      SAVED_CTX=("${CTX[@]}")
      CTX=("$c")
      check_word "$s" inside
      CTX=("${SAVED_CTX[@]}")
    done
  done
  return 0
}

# Splits a command line into simple commands and their words: quotes, backslashes, and the
# signs that separate one command from the next.
scan() {
  local s="$1" len=${#1} i=0 c q="" word="" has=0
  local -a W=()
  while [ "$i" -lt "$len" ]; do
    c="${s:i:1}"
    i=$((i + 1))
    if [ "$q" = "'" ]; then
      if [ "$c" = "'" ]; then q=""; else word+="$c"; fi
      continue
    fi
    if [ "$q" = '"' ]; then
      if [ "$c" = '"' ]; then
        q=""
      elif [ "$c" = "\\" ] && [ "$i" -lt "$len" ]; then
        case "${s:i:1}" in
          '"' | "\\" | '$' | '`') word+="${s:i:1}"; i=$((i + 1)) ;;
          *) word+="$c" ;;
        esac
      else
        word+="$c"
      fi
      continue
    fi
    case "$c" in
      "'" | '"') q="$c"; has=1 ;;
      "\\")
        if [ "$i" -lt "$len" ]; then
          [ "${s:i:1}" != $'\n' ] && { word+="${s:i:1}"; has=1; }
          i=$((i + 1))
        fi
        ;;
      ' ' | $'\t')
        [ "$has" = 1 ] && { W+=("$word"); word=""; has=0; }
        ;;
      ';' | '|' | '&' | $'\n' | '(' | ')')
        [ "$has" = 1 ] && { W+=("$word"); word=""; has=0; }
        # `\;` and `+` end a find -exec, not a command; a bare `;` after -exec is rare enough.
        run_segment
        W=()
        ;;
      *) word+="$c"; has=1 ;;
    esac
  done
  [ "$has" = 1 ] && W+=("$word")
  run_segment
  return 0
}

COMMAND=$(unjson "$(json_value command)")
[ -z "$COMMAND" ] && exit 0

scan "$COMMAND"
exit 0
