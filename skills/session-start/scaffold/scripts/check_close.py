#!/usr/bin/env python3
"""Checks that a session was closed completely. Reads only; changes nothing.

`/session-end` tells the agent what to do. This script looks at the files afterwards and says
whether it was done, so that "closed" is a finding and not the agent's own word for it.

    python3 context/scripts/check_close.py --log 2026-01-15_first-session.md \
        --topic website --started "2026-01-15 09:30"

    python3 context/scripts/check_close.py --no-log --topic website --started "2026-01-15 09:30"
    python3 context/scripts/check_close.py --log 2026-01-15_csv-import.md --no-start
    python3 context/scripts/check_close.py --history --since <commit>

Every check ends in one of three states:

    ok         looked at, and it holds
    FAIL       looked at, and it does not hold
    unchecked  could not be looked at from here (no git, a file of another shape)

Exit code 0 when nothing failed, 1 when something did, 2 when the script could not run.
Standard library only. Python 3.8 or later.
"""

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

HEAD_FIELDS = ("Date", "Closed", "Agent", "Topics", "Summary", "Keywords")
LOG_NAME = re.compile(r"^\d{4}-\d{2}-\d{2}_[a-z0-9][a-z0-9.\-]*\.md$")
STAMP = re.compile(r"^\d{4}-\d{2}-\d{2} \d{2}:\d{2}$")
INDEX_LINE = re.compile(r"^(\d{4}-\d{2}-\d{2} \d{2}:\d{2}) \| (.*?) \| (\S+\.md) \| (.*) \| keys:(.*)$")
OPEN_NOTE = re.compile(r"\(open session, ([^,()]+), started (\d{4}-\d{2}-\d{2} \d{2}:\d{2})\)")

OK, FAIL, UNCHECKED = "ok", "FAIL", "unchecked"


class Receipt:
    def __init__(self):
        self.rows = []

    def add(self, state, name, detail=""):
        self.rows.append({"state": state, "check": name, "detail": detail})

    def failed(self):
        return any(r["state"] == FAIL for r in self.rows)

    def print(self, as_json):
        if as_json:
            print(json.dumps({"closed": not self.failed(), "checks": self.rows}, indent=2))
            return
        for r in self.rows:
            line = f"{r['state']:<10}{r['check']}"
            if r["detail"]:
                line += f": {r['detail']}"
            print(line)
        counts = {s: sum(1 for r in self.rows if r["state"] == s) for s in (OK, FAIL, UNCHECKED)}
        print(f"\n{counts[OK]} ok, {counts[FAIL]} failed, {counts[UNCHECKED]} unchecked")


def read(path):
    try:
        return path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return None


def git(context, *args):
    """Runs git inside the context folder. None when there is no git or no repository."""
    try:
        out = subprocess.run(
            ["git", "-C", str(context), *args],
            capture_output=True, text=True, timeout=20,
        )
    except (OSError, subprocess.SubprocessError):
        return None
    return out.stdout if out.returncode == 0 else None


def parse_head(text):
    """The lines `**Field:** value` above the first `---`."""
    head = {}
    for line in text.splitlines():
        if line.strip() == "---":
            break
        m = re.match(r"^\*\*([A-Za-z ]+):\*\*\s*(.*)$", line.strip())
        if m:
            head[m.group(1)] = m.group(2).strip()
    return head


def table_rows(text):
    """Rows of the markdown tables in a file, without the header and the rule under it."""
    rows, in_table = [], False
    for line in text.splitlines():
        s = line.strip()
        if not s.startswith("|"):
            in_table = False
            continue
        cells = [c.strip() for c in s.strip("|").split("|")]
        if all(re.fullmatch(r":?-{2,}:?", c) for c in cells):
            in_table = True
            continue
        if in_table:
            rows.append(cells)
    return rows


def split_topics(value):
    return [t.strip() for t in value.split(",") if t.strip()]


def check_log(r, context, log_name):
    """Returns the head of the log, or None when the log cannot be read."""
    if not LOG_NAME.match(log_name):
        r.add(FAIL, "log name", f"{log_name} is not <YYYY-MM-DD>_<slug>.md")
    text = read(context / "session-logs" / log_name)
    if text is None:
        r.add(FAIL, "log exists", f"session-logs/{log_name} is not there")
        return None
    r.add(OK, "log exists", f"session-logs/{log_name}")

    head = parse_head(text)
    missing = [f for f in HEAD_FIELDS if not head.get(f) or head[f].startswith("<")]
    if missing:
        r.add(FAIL, "log head", "empty or missing: " + ", ".join(missing))
    elif not STAMP.match(head["Closed"]):
        r.add(FAIL, "log head", f"Closed is not <YYYY-MM-DD HH:MM>: {head['Closed']}")
    else:
        r.add(OK, "log head", "six fields filled")

    body = text.split("\n---", 1)[1] if "\n---" in text else ""
    sections = re.split(r"^## .*$", body, flags=re.M)
    last = sections[-1] if len(sections) > 1 else ""
    last = re.sub(r"\*\*[^*]+:\*\*", "", last)
    if len(sections) < 2:
        r.add(FAIL, "handover", "the log has no sections below its head")
    elif len(re.sub(r"[\s\-<>]", "", last)) < 20 or "<" in last:
        r.add(FAIL, "handover", "the last section of the log is empty or still the template")
    else:
        r.add(OK, "handover", "the last section of the log has text")
    return head


def check_index(r, context, log_name, head):
    text = read(context / "session-index.md")
    if text is None:
        r.add(FAIL, "index line", "session-index.md is not there")
        return
    hits = [m for m in map(INDEX_LINE.match, text.splitlines()) if m and m.group(3) == log_name]
    if not hits:
        r.add(FAIL, "index line", f"no line names {log_name}")
        return
    if len(hits) > 1:
        r.add(FAIL, "index line", f"{len(hits)} lines name {log_name}")
        return
    if head is None:
        r.add(UNCHECKED, "index line", "one line; not compared, the log could not be read")
        return
    closed, topics, _, summary, _ = hits[0].groups()
    differs = []
    if closed != head.get("Closed", ""):
        differs.append("time")
    if split_topics(topics) != split_topics(head.get("Topics", "")):
        differs.append("topics")
    if summary.strip() != head.get("Summary", "").strip():
        differs.append("summary")
    if differs:
        r.add(FAIL, "index line", "differs from the head of the log in: " + ", ".join(differs))
    else:
        r.add(OK, "index line", "one line, same as the head of the log")


def check_topics(r, context, head):
    text = read(context / "topics.md")
    if text is None or head is None:
        r.add(UNCHECKED, "topics", "topics.md or the log could not be read")
        return
    known = {row[0] for row in table_rows(text) if row and row[0]}
    unknown = [t for t in split_topics(head.get("Topics", "")) if t not in known]
    if unknown:
        r.add(FAIL, "topics", "not in topics.md: " + ", ".join(unknown))
    else:
        r.add(OK, "topics", "every topic of the log is in topics.md")


def check_released(r, context, topic, started):
    text = read(context / "session-active.md")
    if text is None:
        r.add(FAIL, "session released", "session-active.md is not there")
        return
    if not topic or not started:
        r.add(UNCHECKED, "session released", "no --topic and --started given")
        return
    still = [row for row in table_rows(text) if len(row) >= 2 and row[0] == topic and row[1] == started]
    if still:
        r.add(FAIL, "session released", f"the row {topic} | {started} is still in session-active.md")
    else:
        r.add(OK, "session released", f"no row {topic} | {started}")


def check_handover_removed(r, context, topic, started):
    text = read(context / "handover.md")
    if text is None:
        return  # a context from before 1.9.0 has no such file
    if not topic or not started:
        r.add(UNCHECKED, "handover removed", "no --topic and --started given")
        return
    heads = re.findall(r"^## (.+?) — started (\d{4}-\d{2}-\d{2} \d{2}:\d{2})\s*$", text, flags=re.M)
    if (topic, started) in [(t.strip(), s) for t, s in heads]:
        r.add(FAIL, "handover removed", f"handover.md still holds the section {topic} — started {started}")
    else:
        r.add(OK, "handover removed", "handover.md holds no section of this session")


def check_decisions(r, context, topic, started, log_name, no_start=False):
    text = read(context / "decisions.md")
    if text is None:
        r.add(UNCHECKED, "decisions", "decisions.md is not there")
        return
    notes = OPEN_NOTE.findall(text)
    if topic and started:
        mine = [n for n in notes if n[0].strip() == topic and n[1] == started]
        if mine:
            r.add(FAIL, "decisions", f"{len(mine)} entries still say (open session, {topic}, started {started})")
        else:
            named = text.count(log_name) if log_name else 0
            r.add(OK, "decisions", f"none left open for this session; {named} name the log")
    elif no_start:
        named = text.count(log_name) if log_name else 0
        r.add(OK, "decisions", f"the session had no start, so none can point to it as open; {named} name the log")
    else:
        r.add(UNCHECKED, "decisions", "no --topic and --started given")

    active = read(context / "session-active.md") or ""
    running = {(row[0], row[1]) for row in table_rows(active) if len(row) >= 2}
    orphans = sorted({n for n in ((t.strip(), s) for t, s in notes) if n not in running} - {(topic, started)})
    if orphans:
        r.add(FAIL, "decisions of closed sessions",
              "entries point to a session that is no longer open: "
              + "; ".join(f"{t}, {s}" for t, s in orphans))


def check_state(r, context, head, log_name):
    text = read(context / "PROJECT-STATE.md")
    if text is None:
        r.add(FAIL, "project state", "PROJECT-STATE.md is not there")
        return
    if head is None:
        r.add(UNCHECKED, "project state", "the log could not be read")
        return
    day = head.get("Date", "")
    if log_name in text or (day and day in text):
        r.add(OK, "project state", "names this session's log or its date")
    else:
        r.add(FAIL, "project state", f"names neither {log_name} nor {day}")


def check_committed(r, context, push_expected):
    if git(context, "rev-parse", "--show-toplevel") is None:
        r.add(UNCHECKED, "committed", "the context is not in a git repository")
        return
    dirty = git(context, "status", "--porcelain", "--", ".")
    if dirty is None:
        r.add(UNCHECKED, "committed", "git status did not answer")
    elif dirty.strip():
        files = [line[3:] for line in dirty.splitlines()]
        r.add(FAIL, "committed", f"{len(files)} files under the context are not committed: " + ", ".join(files[:5]))
    else:
        r.add(OK, "committed", "nothing under the context is uncommitted")

    if not push_expected:
        return
    if git(context, "rev-parse", "--abbrev-ref", "@{u}") is None:
        r.add(UNCHECKED, "pushed", "the branch follows none on a remote")
        return
    ahead = git(context, "rev-list", "--count", "@{u}..HEAD")
    if ahead is None:
        r.add(UNCHECKED, "pushed", "git did not answer")
    elif ahead.strip() != "0":
        r.add(FAIL, "pushed", f"{ahead.strip()} commits are on this device only")
    else:
        r.add(OK, "pushed", "the remote has every commit (as of the last fetch)")


def check_history(r, context, since):
    """A closed session log is history. Reports logs that were changed or removed afterwards."""
    if git(context, "rev-parse", "--show-toplevel") is None:
        r.add(UNCHECKED, "history", "without git a changed log cannot be told from a new one")
        return
    changed = set()
    ranges = [["diff", "--name-status", "HEAD", "--", "session-logs"]]
    if since:
        ranges.append(["diff", "--name-status", f"{since}..HEAD", "--", "session-logs"])
    else:
        ranges.append(["diff", "--name-status", "HEAD~1..HEAD", "--", "session-logs"])
    for args in ranges:
        out = git(context, *args)
        if out is None:
            continue
        for line in out.splitlines():
            parts = line.split("\t")
            name = parts[-1].rsplit("/", 1)[-1]
            if parts[0][0] in "MDR" and name.lower() != "readme.md":
                changed.add(f"{name} ({'changed' if parts[0][0] == 'M' else 'removed or renamed'})")
    if changed:
        r.add(FAIL, "history", "closed logs were touched after they were written: " + ", ".join(sorted(changed)))
    else:
        r.add(OK, "history", "no closed log was changed" + (f" since {since[:8]}" if since else ""))


def setting(context, name):
    text = read(context / "rules.md") or ""
    m = re.search(rf"^{re.escape(name)}:\s*(\S+)", text, flags=re.M)
    return m.group(1) if m else None


def main():
    p = argparse.ArgumentParser(description="Check that a session was closed completely. Reads only.")
    p.add_argument("--context", help="the context folder; default: the folder above this script")
    p.add_argument("--log", help="file name of the session log this close wrote")
    p.add_argument("--no-log", action="store_true", help="nothing happened in the session; no log was written")
    p.add_argument("--topic", help="the topic the session was started with")
    p.add_argument("--started", help='its start time, "YYYY-MM-DD HH:MM", as in session-active.md')
    p.add_argument("--no-start", action="store_true",
                   help="the session was closed without a start: it has no row and no handover section")
    p.add_argument("--history", action="store_true", help="only check whether closed logs were changed")
    p.add_argument("--since", help="with --history: the commit to compare from")
    p.add_argument("--json", action="store_true")
    a = p.parse_args()

    context = Path(a.context) if a.context else Path(__file__).resolve().parent.parent
    if not (context / "session-active.md").exists() and not (context / "session-logs").exists():
        print(f"{context} does not look like a context folder", file=sys.stderr)
        return 2
    if not (a.log or a.no_log or a.history):
        p.error("give --log <file>, --no-log or --history")
    if a.log:
        a.log = a.log.rsplit("/", 1)[-1]
        if not a.log.endswith(".md"):
            a.log += ".md"

    r = Receipt()
    if a.history:
        check_history(r, context, a.since)
    else:
        head = None
        if a.log:
            head = check_log(r, context, a.log)
            check_index(r, context, a.log, head)
            check_topics(r, context, head)
            check_state(r, context, head, a.log)
        check_decisions(r, context, a.topic, a.started, a.log, a.no_start)
        if not a.no_start:  # a session without a start has neither a row nor a section
            check_released(r, context, a.topic, a.started)
            check_handover_removed(r, context, a.topic, a.started)
        version = setting(context, "rules-version")
        push = setting(context, "push-at-close")
        push_expected = push == "yes" or (push is None and (version or "0").isdigit() and int(version) >= 6)
        check_committed(r, context, push_expected)
        check_history(r, context, None)
    r.print(a.json)
    return 1 if r.failed() else 0


if __name__ == "__main__":
    sys.exit(main())
