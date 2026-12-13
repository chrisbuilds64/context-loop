#!/usr/bin/env python3
"""What check_close.py has to find and what it has to let through.

The cases are written from what a complete close is (skills/session-end/SKILL.md, "Closed
means"), not from how the script is built. Run it from anywhere: python3 tests/check_close_test.py
It works in temporary folders and touches nothing of yours.
"""

import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCAFFOLD = ROOT / "skills" / "session-start" / "scaffold"
SCRIPT = SCAFFOLD / "scripts" / "check_close.py"

LOG = "2026-01-15_first-session.md"
TOPIC, STARTED = "website", "2026-01-15 09:30"

LOG_TEXT = """# Session 2026-01-15 — First session

**Date:** 2026-01-15
**Closed:** 2026-01-15 11:00
**Agent:** Main
**Topics:** website
**Summary:** Built the contact form.
**Keywords:** contact form, mail

---

## What happened

The contact form was built and sends mail.

---

## Continuation Thread

**Still open:** the form sends twice when the button is pressed quickly.

**Next natural sentence:** "Do we block the second press in the browser or on the server?"
"""

INDEX_LINE = f"2026-01-15 11:00 | website | {LOG} | Built the contact form. | keys: contact form, mail\n"


class Case(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.ctx = self.tmp / "context"
        shutil.copytree(SCAFFOLD, self.ctx)
        self.closed_session()

    def tearDown(self):
        shutil.rmtree(self.tmp, ignore_errors=True)

    # A context after one complete close.
    def closed_session(self):
        (self.ctx / "session-logs" / LOG).write_text(LOG_TEXT, encoding="utf-8")
        self.append("session-index.md", INDEX_LINE)
        self.replace("topics.md", "|-------|-------------|------------|",
                     "|-------|-------------|------------|\n| website |  | 2026-01-15 |")
        self.append("PROJECT-STATE.md", f"\n- **2026-01-15** [website] Contact form built. Log: `{LOG}`\n")
        self.append("decisions.md", f"\n## 2026-01-15 — [website] One page\n**Log:** {LOG}\n")

    def append(self, name, text):
        with (self.ctx / name).open("a", encoding="utf-8") as f:
            f.write(text)

    def replace(self, name, old, new):
        p = self.ctx / name
        text = p.read_text(encoding="utf-8")
        self.assertIn(old, text)
        p.write_text(text.replace(old, new, 1), encoding="utf-8")

    def git(self, *args):
        subprocess.run(["git", "-C", str(self.tmp), *args], check=True, capture_output=True,
                       env={"GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.com",
                            "GIT_COMMITTER_NAME": "t", "GIT_COMMITTER_EMAIL": "t@example.com",
                            "PATH": __import__("os").environ["PATH"], "HOME": str(self.tmp)})

    def commit_all(self, message="session"):
        if not (self.tmp / ".git").exists():
            self.git("init", "-q")
        self.git("add", "-A")
        self.git("commit", "-q", "-m", message)

    def run_check(self, *args):
        base = ["--log", LOG, "--topic", TOPIC, "--started", STARTED]
        out = subprocess.run([sys.executable, str(SCRIPT), "--context", str(self.ctx), "--json",
                              *(args or base)], capture_output=True, text=True)
        self.assertIn(out.returncode, (0, 1), out.stderr)
        result = json.loads(out.stdout)
        self.assertEqual(result["closed"], out.returncode == 0)
        return {c["check"]: c for c in result["checks"]}

    def assertState(self, checks, name, state):
        self.assertIn(name, checks)
        self.assertEqual(checks[name]["state"], state, checks[name])

    # --- what has to pass ---------------------------------------------------------------

    def test_complete_close_passes(self):
        self.commit_all()
        checks = self.run_check()
        failed = [c for c in checks.values() if c["state"] == "FAIL"]
        self.assertEqual(failed, [])

    def test_without_git_it_says_unchecked_not_failed(self):
        checks = self.run_check()
        self.assertState(checks, "committed", "unchecked")
        self.assertState(checks, "history", "unchecked")
        self.assertState(checks, "log head", "ok")

    def test_close_without_a_start(self):
        self.commit_all()
        checks = self.run_check("--log", LOG, "--no-start")
        self.assertState(checks, "decisions", "ok")
        self.assertState(checks, "log head", "ok")
        self.assertNotIn("session released", checks)
        self.assertNotIn("handover removed", checks)
        self.assertEqual([c for c in checks.values() if c["state"] == "FAIL"], [])

    def test_session_in_which_nothing_happened(self):
        checks = self.run_check("--no-log", "--topic", TOPIC, "--started", STARTED)
        self.assertState(checks, "session released", "ok")
        self.assertNotIn("log exists", checks)

    def test_another_open_session_is_left_alone(self):
        self.replace("session-active.md", "|-------|---------|------|",
                     "|-------|---------|------|\n| flyers | 2026-01-14 08:00 | flyers |")
        self.append("decisions.md",
                    "\n## 2026-01-14 — [flyers] A5\n**Log:** (open session, flyers, started 2026-01-14 08:00)\n")
        checks = self.run_check()
        self.assertState(checks, "session released", "ok")
        self.assertNotIn("decisions of closed sessions", checks)

    # --- what has to be found -----------------------------------------------------------

    def test_log_missing(self):
        (self.ctx / "session-logs" / LOG).unlink()
        self.assertState(self.run_check(), "log exists", "FAIL")

    def test_head_field_empty(self):
        self.replace(f"session-logs/{LOG}", "**Keywords:** contact form, mail", "**Keywords:**")
        self.assertState(self.run_check(), "log head", "FAIL")

    def test_head_still_the_template(self):
        self.replace(f"session-logs/{LOG}", "**Summary:** Built the contact form.",
                     "**Summary:** <one sentence: what this session did>")
        self.assertState(self.run_check(), "log head", "FAIL")

    def test_no_handover(self):
        p = self.ctx / "session-logs" / LOG
        p.write_text(LOG_TEXT.split("## Continuation Thread")[0] + "## Continuation Thread\n\n", encoding="utf-8")
        self.assertState(self.run_check(), "handover", "FAIL")

    def test_no_index_line(self):
        self.replace("session-index.md", INDEX_LINE, "")
        self.assertState(self.run_check(), "index line", "FAIL")

    def test_index_line_twice(self):
        self.append("session-index.md", INDEX_LINE)
        self.assertState(self.run_check(), "index line", "FAIL")

    def test_index_line_differs_from_the_head(self):
        self.replace("session-index.md", "Built the contact form.", "Built a form.")
        self.assertState(self.run_check(), "index line", "FAIL")

    def test_topic_not_in_the_list(self):
        self.replace("topics.md", "| website |", "| homepage |")
        self.assertState(self.run_check(), "topics", "FAIL")

    def test_row_not_removed(self):
        self.replace("session-active.md", "|-------|---------|------|",
                     f"|-------|---------|------|\n| {TOPIC} | {STARTED} | form |")
        self.assertState(self.run_check(), "session released", "FAIL")

    def test_handover_section_not_removed(self):
        self.append("handover.md", f"\n## {TOPIC} — started {STARTED}\n\n**Updated:** 2026-01-15 10:00\n")
        self.assertState(self.run_check(), "handover removed", "FAIL")

    def test_handover_of_another_session_stays(self):
        self.append("handover.md", "\n## flyers — started 2026-01-14 08:00\n\n**Updated:** 2026-01-14 09:00\n")
        self.assertState(self.run_check(), "handover removed", "ok")

    def test_decision_still_points_to_the_open_session(self):
        self.append("decisions.md",
                    f"\n## 2026-01-15 — [website] No captcha\n**Log:** (open session, {TOPIC}, started {STARTED})\n")
        self.assertState(self.run_check(), "decisions", "FAIL")

    def test_decision_of_a_session_that_is_gone(self):
        self.append("decisions.md",
                    "\n## 2026-01-10 — [flyers] A5\n**Log:** (open session, flyers, started 2026-01-10 08:00)\n")
        self.assertState(self.run_check(), "decisions of closed sessions", "FAIL")

    def test_state_does_not_know_the_session(self):
        p = self.ctx / "PROJECT-STATE.md"
        p.write_text(p.read_text(encoding="utf-8").replace("2026-01-15", "2026-01-01").replace(LOG, "x.md"),
                     encoding="utf-8")
        self.assertState(self.run_check(), "project state", "FAIL")

    def test_not_committed(self):
        self.commit_all()
        self.append("decisions.md", "\n## 2026-01-15 — [website] Later\n**Log:** x.md\n")
        self.assertState(self.run_check(), "committed", "FAIL")

    def test_closed_log_changed_afterwards(self):
        self.commit_all("first")
        self.replace(f"session-logs/{LOG}", "sends mail", "sends no mail")
        self.commit_all("rewrite history")
        self.assertState(self.run_check(), "history", "FAIL")
        since = subprocess.run(["git", "-C", str(self.tmp), "rev-list", "--max-parents=0", "HEAD"],
                               capture_output=True, text=True).stdout.strip()
        self.assertState(self.run_check("--history", "--since", since), "history", "FAIL")

    def test_new_log_is_not_a_changed_log(self):
        self.commit_all("first")
        (self.ctx / "session-logs" / "2026-01-16_second.md").write_text(LOG_TEXT, encoding="utf-8")
        self.commit_all("second")
        self.assertState(self.run_check(), "history", "ok")


if __name__ == "__main__":
    unittest.main(verbosity=1)
