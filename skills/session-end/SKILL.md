---
name: session-end
description: Close the current session, or keep the result of a conversation that was never started as one. Writes a session log ending in a Continuation Thread, adds its line to the session index, records the decisions, updates PROJECT-STATE.md in place, releases the topic in session-active.md, and commits. Use at the end of every working session, and whenever a conversation turned out to be worth keeping. `/session-start` is not a condition.
disable-model-invocation: true
argument-hint: "[optional: slug for the session log filename]"
---

# Session End

You are closing a working session. Work through the steps in order.

**This is the step that makes the whole loop work.** A session that is not closed leaves behind
only what was written while it ran.

**Other sessions may be working in the same folder.** Every file this procedure changes is read
again immediately before the change, and changed where it needs changing: a line added, a line
edited, a row removed. Never write a shared file back from what you read at the start of the
session.

## Closed means

A session is closed when these hold. They are what Step 6c checks, with a program where one
runs:

1. The log is there, under its name, with all six lines of its head and a handover at the end.
2. The index holds exactly one line for it, the same as the head.
3. Every topic in the head is in `context/topics.md`.
4. No decision still points to this session as open; each names the log.
5. The project state names this session.
6. The row of this session is gone from `context/session-active.md`, and its section from
   `context/handover.md`.
7. Everything under `context/` is committed, and pushed where the rules ask for it.
8. No log of an earlier session was changed.

## Step 0: Read the rules

**Where the context is.** Every path here that begins with `context/` lies in the context of
this session, and that folder is not always in the working folder. If `/session-start` ran in
this conversation, it is the place found there, until `/session-end`. If `/where` switched to a
context in this conversation, it is that one. Otherwise look, in this order: a `context` folder
in the working folder; the place on the line marked `default` in the file
`.context-loop/contexts.md` in the person's home folder; another folder connected to this
session whose `context/rules.md` says `default-context: yes`. Read `context/…` as a path inside
that place, in commands as well.

**A close without a start.** A conversation often turns out to be worth keeping only along the
way. `/session-start` is not a condition for `/session-end`: if it did not run in this
conversation, close all the same, in the context found above, with these differences:

- **The topic** was never declared. Take the one in `context/topics.md` that the conversation
  was about; if none fits, give it a short name of its own and add it there (Step 1). Do not
  ask. Say one line: "Filed under <topic>. Say so if it belongs somewhere else."
- **The agent** is the one in `context/agents/agent-registry.md`; with several, the one whose
  row names the topic, otherwise the first.
- **There is no row and no handover section to remove,** and no start time. Step 5 has nothing
  to do, and the check of Step 6c runs as
  `python3 context/scripts/check_close.py --log <log file> --no-start`.
- **The decisions** were not written while the conversation ran. Write them now, in Step 3b,
  each with the name of this log.
- **Ask nothing that can wait.** The offer to put something on the work list (Step 3c) is not
  made: what is open stands in the log and in the state. The question about the pointer
  (Step 6b) is not asked at a close that set up the context; it comes at the next close. In a
  context that was there before, it is asked as Step 6b says: the pointer is what lets another
  tool find these files.
- **The report names the log by its full path** before anything else, so that the person can
  open it: "Your session log: <full path>."
- Everything else is the full close: the log in the shape of the rules, its line in the index,
  the decisions, the state, the commit.

A decision is what the person decided. An idea that was raised and dropped is not one: it
belongs in "What happened", or nowhere.

**If there is no context,** look at what can be done, in this order:

1. *The person has none yet, and a folder can be written to.* Then this close sets one up. Read
   `first-run.md` in the folder of the `/session-start` procedure and do its parts "No context
   yet — ask where it should live, and create it", "The language of the context" and, in Claude
   Code, "Claude Code: let it reach the context". That is one question: where the files should
   live. Where that file says to run `/session-start` again, read `/session-end`; do not start
   a session and do not go back to the start procedure. Then close in the new context as "A
   close without a start" above. If you cannot tell whether the person has a context, the
   question of that part answers it: "I already have a context" is one of its options.
2. *The person has a context that cannot be reached from here* (they say so, or they chose "I
   already have a context" and its folder is not connected), *or an answer of that part ends
   without a place:* nothing is set up. The session need not be lost. Ask once, yes or no: "I
   cannot reach your context from here. Shall I write this session as one file that
   `/session-import` brings into your context later?"
3. *Nothing can be written at all* (a chat without a folder): the same question; on yes the
   file is shown as text to copy.

**If writing fails** (the place refuses the file, at any step), stop at the first refused
write: write nothing further into the context, and name what was already written there (a new
topic, a line). Say so with the reason. Do not report a close, run no check, and do not write
into another context instead. Offer the one file for
`/session-import` as in 2, and say plainly which of the two happened in the end: a log filed in
the context with its line in the index, or a file that still has to be imported.

On yes to the import file, write the session as described in Steps 1 to 3, with these
differences, and then stop:

- It is one file, `<YYYY-MM-DD>_<slug>.md`, in the working folder; where there is no folder to
  write to, show it as text to copy.
- The rules of the context are out of reach, so the form is given here. Use exactly this
  beginning, and then the sections `## What happened`, `## Decisions`, `## Open` and
  `## Continuation Thread` (what is still open, and the sentence the next session would begin
  with):

  ```markdown
  # Session <YYYY-MM-DD> — <title>

  **To import:** written without a reachable context, in <the tool you run in, or "a chat">, on <YYYY-MM-DD>

  **Date:** <YYYY-MM-DD>
  **Closed:** <YYYY-MM-DD HH:MM>
  **Agent:** <the name you worked under, or the name of the tool>
  **Topics:** <what the session was about, in the person's words>
  **Summary:** <one sentence>
  **Keywords:** <words somebody would search for>

  ---
  ```
- Topic names are the person's words; the import brings them to the names of the context.
- Decisions stand in the section "Decisions", one per line, with the reason if one was said.
- Two more sections, each only if it has something to hold: `## For the project state` (lines
  for what is being worked on and what is next) and `## For the work list` (one item per line,
  with a date if one was named).
- No index, no state, no commit: the import does that.

Then say where the file is and how it comes home: "Give this file to `/session-import` in a
session that reaches your context." Print its name without path or extension in a code block
as the last thing, as Step 8 describes. Say as well that this is a file to import, not a log
filed in a context: no index knows it yet. On no, say in one line that nothing was written, and
stop.


Read `context/rules.md` if you have not read it in this session. It says what a session log
contains, what goes into the project state, how decisions are kept, and which steps of your own
this project runs at the close. **Where it differs from this procedure, the rules win.** Its
`language:` setting is the language everything in this procedure is written in; section names
given here in English may stand in that language in the project. Match them by meaning. The
field names in the head of a session log are never translated.

**Fetch the newest state before you write.** While this session ran, another device may have
closed one. If the folder of the context lies in a git repository whose branch follows one on a
remote, run `git -C <place>/context pull --ff-only` once, before the first file is written. If it
brought something, say in one line that a newer state arrived, and read every file again before
you change it, as this procedure asks anyway. The same limit applies as at the start: where
the newer state on the remote changes files outside `context/`, do not pull; say so in one
line and carry on as after a refused pull. If it refuses or cannot reach the remote, say so
in one line with the reason and carry on: no merge, no rebase, no stash. The commit of this
session stays local then, and the report says that the two states have to be brought together
by the person. If the rules say not to fetch, the rules win. In a context that is not a git
repository, list the files under `context/` whose name contains `conflicted copy`, `(conflict`,
`.sync-conflict-` or `-conflict-`, and name them in the report.

If the file does not exist, this project was set up before the rules had a file of their own.
Say so in one line, close the session in the default shape (a log with its head, What happened,
Decisions, Open, Commits and a Continuation Thread; a line in `context/session-index.md`;
decisions appended to `context/decisions.md`; the state updated in place, not versioned), and
tell the user that the next `/session-start` creates the file.

## Step 1: Collect

From this conversation: today's date and the time now, which agent worked, which topic was
declared, and every other topic the session moved to and stayed with. If any of it is missing,
look at the beginning of the conversation before asking. In a conversation without a start,
topic and agent come from "A close without a start" in Step 0, without a question.

Use the topic names from `context/topics.md`. A topic the session moved to that is not in the
list yet is added there now, as `/session-start` does: a short name, today's date, and one line
to the user saying the name.

## Step 2: Summarise

Go through the whole conversation and pull out what the rules ask a session log to hold.

**Read your section in `context/handover.md` as well,** the one headed with this session's
topic and start time. The session kept it while it ran. If the conversation was shortened along
the way, the section holds what you no longer see; where the two differ, the conversation you
can still read is right, and the section fills the gaps. Without such a section, carry on.

**If nothing happened in this session** — no work, no decision, nothing said that should last —
there is nothing to hand over, and a log of it would only stand between the next session and the
last real handover. Do not write one, and add no line to the index or the project state. Read
`context/session-active.md` again, remove this session's row and its section in
`context/handover.md` (Step 5), commit that as Step 6 describes, run the check of Step 6c with
`--no-log`, say one line, "Nothing to record; the session is closed.", add what the rules ask
to be said after closing, and stop.
This holds even where the rules ask for a log at every close: a log records what happened, and
nothing did. What `/session-start` cleared up at the beginning,
such as an earlier session it closed, is not work of this session.

**If this session was already closed in this conversation** — `/session-end` ran before, its log
is written, and nothing has happened since — do nothing: no second log, no line, no commit. Say
one line, "Already closed: <log name>.", and print the label of that log as Step 8 asks. If
work did follow the first close, it is a new session without a start: write its log as usual,
with the topic of the first one, and say in the report that it had no row to release.

## Step 3: Write the session log

Create the file in the place, under the name and in the shape given in the rules, section
"What goes into a session log". Use the slug from the argument if there is one, otherwise derive
it from the main subject. Lowercase, hyphens, underscore after the date. If a file of that name
exists already, add `-2` to the slug; never write over a log.

**Fill the six lines of the head, all of them.** `Closed` is the date and time now. `Topics` is
the declared topic first, then the others. A declared topic on which nothing was done, because
the session moved to another one, is left out: the thread of a topic is the newest log that
names it, and this log would stand in its way. `Summary` is one sentence. `Keywords` are the names,
systems, ids and terms somebody would search for in three months. The index is built from these
lines, and a log with an empty head cannot be found.

**If the context is not in the working folder,** the first line after the `---` that closes the
head names the folder the session worked in, as a full path: `**Worked in:** <folder>`. The head
keeps its six lines. A standard context holds sessions from many
folders, and the log is the only place that says where this one happened. With no folder of the
person's, leave the line out.

**If the session made no commits, leave the "Commits" section out.**

**The handover at the end of the log is written last and is never skipped.** It is what the next
session on this topic begins with. **It holds only what is true.** If the session left nothing
open, say so in one sentence; the next natural sentence is then the next step the person named,
or none. Do not invent an open question to fill the form, and do not carry an invented one into
the project state. A line of the handover that would only be filler is left out.

## Step 3a: Add the line to the index

Read the end of `context/session-index.md`, then add one line at the bottom, in the form the
rules give, copied from the head you just wrote:

```
<Closed> | <Topics> | <log file> | <Summary> | keys: <Keywords>
```

Add the line and change nothing above it. If the file does not exist, create it with a heading
and this line; the next `/session-start` completes it from the logs.

## Step 3b: Record the decisions

Read the end of `context/decisions.md` now. Unless the project's setting is
`decisions-written: at-close`, decisions are written there the moment they are made, so most of
this session's may be in the file already.

- **An entry this session wrote while it ran** ends in the line
  `**Log:** (open session, <topic>, started …)`, with this session's topic and start time. Put the file name of this log in place of that note.
  This is the one change to an existing entry that is allowed: completing your own.
- **A decision in the log that has no entry yet** gets one at the bottom, in the form given in
  the rules, section "How decisions are kept": with the topic in square brackets and the file
  name of this log. The reason is written only if one was given: no reason, no `Why` line.
  Never invent one.

Otherwise add only. Never edit an earlier entry, and never write the file back from an earlier
reading.

## Step 3c: What should outlive this session

Three kinds of thing are said in a session and lost in a log. Look for them now.

**A standing rule, or a fact about the project.** "From now on, always …", "we never …", who is
responsible for what, which system does what. The rules ask for these to be written when they are
said. Whatever was said and is not yet written down, propose now, a rule for "Principles" in
`context/rules.md` and a fact for `context/facts.md` (or for "About this project" in the rules
file, where the rules of the project name that as the place for facts): at most three lines, in one question, each with its date and occasion.
Write the ones the user says yes to, at the bottom of the section. If there are none, skip this
without a word.

One statement goes to one place. A choice about one thing, with a reason and an alternative, is a
decision and is already in `decisions.md` from Step 3b; do not propose it again as a principle. A
principle is a rule for everything that follows, whatever the subject. Whatever already stands
in `decisions.md`, in the rules or on the Focus line of the project state is not proposed a
second time for another place.

**Something to do later, with or without a date.** If the project has a work list and the item is not on
it yet, offer once to put it there, and add it after a yes with the `todo-add` procedure. Do it
here, before the state is updated and before the commit, so the state can name the item by its
number and the commit carries the list. An item on the list that this session moved forward
without finishing keeps its place; if its status changed, set it with
`python3 context/scripts/todo.py set <ID> --status <status>`.

**Something learned about working together.** If the user corrected the way you work in this
session, add one dated note at the bottom of your `working-notes.md`, in the form that file
gives: what was said, and what you do differently from now on. This is your own file; do not ask,
and say in one line that you noted it. No correction, no note.

**Observations from `/observe`.** For every file this session wrote into `context/observations/`
whose "Carry forward" names `decisions.md` or the working notes: propose the entry it would
become, and write it after a yes. An observation on "hold" stays where it is.

## Step 4: Update the state

Read `context/PROJECT-STATE.md` again now. If the file is not there, copy it from
`scaffold/PROJECT-STATE.md` in the folder of `/session-start`, in the language of the context,
and say in the report that it was missing. Then change it in place, as the rules say, section
"What goes into the project state":

- the date at the top;
- lines of **this session's topics** only: finished items out of the working section, anything
  new that came up, each line beginning with its topic in square brackets. An item that is on the
  work list is named with its number: `[website] WRK-03 server side of the contact form`;
- the "Done" section: add this session, and keep as many entries of each topic as the rules name;
- the Focus line only if the user said the focus has changed. One exception: while it still
  holds the placeholder of the starting files, write it now, in one line, from what this
  session was about.

Leave every line of another topic exactly as it is. If a line of another topic looks wrong or
out of date, say so in the report; do not correct it here.

## Step 5: Release the topic

Read `context/session-active.md` again now. Remove the one row this session added: the row with
its topic and its start time. Leave the header and every other row.

Then read `context/handover.md` again and remove the section headed with the same topic and
start time, down to the next `## ` heading. Its content is in the log now. Leave every other
section; they belong to sessions that are still open.

## Step 5b: The project's own steps

Run the steps listed in the rules under "Your own steps at the end", in order. If the list is
empty, skip this step and do not mention it.

## Step 6: Commit

Follow the rules, section "At the end of a session", and any principle there about commits. By
default, in the folder that holds `context/`:

```bash
git add context/
git commit -m "session <YYYY-MM-DD>: <topic>" -- context/
```

**The `-- context/` at the end is not optional.** Without it the commit takes along every file
that somebody had staged before, outside the context. With it, those files stay staged and
untouched.

If the context is not in the working folder, run both there (`git -C <place> …`); that folder
may be a repository when the working folder is not, and the other way round. Check `git status`
first and do not commit if nothing under `context/` changed.

**This commit holds `context/` and nothing else.** If files outside it that **this session**
created or changed are not committed, in the working folder or beside the context, name them
and ask once whether to commit them as well, each in its own repository. Do not commit the
user's work unasked, and do not leave it unmentioned. Uncommitted files this session did not
touch belong to someone else's work: leave them, and say in one line that they are there.

**Only if the folder of the context is a git repository.** Many are not, and that is a legitimate way to use
this. If there is no repository, say so once and do not raise it again in later sessions.

**Then push, if the repository has a remote, unless the rules say `push-at-close: no`.** A
rules file whose `rules-version` is below 6 pushes only where it says `push-at-close: yes`.
Other devices find this session only once it is pushed. If the push fails or the branch has
diverged, say so plainly rather than working around it. With `no`, say in the report that the
commit is local.

**Never push work that is not this session's.** A context can lie in a repository that holds
other things as well, code for one. A push sends every commit of the branch that the remote
does not have, not only yours. So look first:
`git -C <place>/context log --format=%h --name-only @{u}..HEAD`. If a commit other than the one
you just made is in that list and touches a file outside `context/`, do not push. Say in the
report: "Not pushed: this branch holds <n> commits that are not on the remote yet and are not
from this session. A push would send them too. Run `git push` when they are ready to go." If
the rules of the project say to push the whole repository, the rules win.

**Never push to a repository that anyone can read.** Before the push, take the address of the
remote, bring it into the form `https://<host>/<owner>/<repository>.git`, and ask the host
for it without any login:

```bash
curl -sS -m 5 -o /dev/null -w '%{http_code}' "https://<host>/<owner>/<repository>.git/info/refs?service=git-upload-pack"
```

`200` means anyone can read it without a login: do not push, whatever the setting says, and say
in the report: "Not pushed: the repository your context lies in can be read by anyone. Set it
to private at <host>; the commit is on this device." `401`, `403` or `404` means it is not
open to everyone: push. Anything else, or a remote that is no web address, could not be
checked: push, and say in the report in one line that it could not be checked whether the
repository is private.

**If the tool you run in refuses the push** (a sandbox without network, or an approval check
that will not send a private repository, as Codex does), do not look for another way. The commit
stays local. Say so in the report, with the reason the tool gave and the one command the person
can run themselves: `git push`.

**Then note what this device has seen.** If you can write to the person's home folder, set the
line of this context in `.context-loop/seen.md` there to the time now and the commit the
repository stands at after this commit (`-` without git), in the form
`<full path of the place> | <YYYY-MM-DD HH:MM> | <commit>`. Create the file if it is not there;
change no other line. Without git the line carries a fourth part, the checksum over the rules
file and the signatures, made now: `<place> | <time> | - | <checksum>`, with the checksum from
`cat context/rules.md context/agents/*/*-signature.md | shasum -a 256` (or `sha256sum`,
`Get-FileHash`). If the pull at the beginning
of this close was refused, leave the note as it is: what waits on the remote is still not on
this device, and the next start has to name it. The next `/session-start` on
this device then reports what others added, and not this session. Where the home folder cannot be reached, skip this without a word.

## Step 6b: At the first close, once: the pointer for this tool

**Trigger:** this is the first session this context has closed: `context/session-index.md` held
no line of a session before the one added in Step 3a. At every later close, skip this step
entirely and never mention it. A first run asks nothing about this, so that the first session
starts with one question; here is where it is offered.

A session that begins with `/session-start` finds the context. One that does not, in this tool
or another, knows nothing of it unless the tool's own instruction file says so. That file is
`CLAUDE.md` for Claude Code and `AGENTS.md` for Codex, OpenCode and others; `context/pointer.md`
holds the text for it, the same for every tool. Take the first case that applies:

- **The working folder is the person's and has neither file:** ask once, yes or no: "Shall I
  put a short note into this folder, as two small files named `CLAUDE.md` and `AGENTS.md`? It
  tells every session here where your files are, also one that does not begin with
  `/session-start`." On yes, write both files with the text between the two lines of
  `context/pointer.md`, and the context in for `<context>`: the full path of the `context`
  folder, or just `context/` when it lies in this folder. On no, say where the text is.
- **One of the files is there and holds more than a pointer to Context Loop:** do not touch it.
  Say one line: "This folder has a `<file>` of its own. `/reclaim` shows what is in it, brings
  it into your files and leaves the pointer."
- **A file is there and already points to Context Loop:** say nothing.
- **You cannot write to a folder of the person's, or you are in an app that keeps project
  instructions instead of a file:** say one line: "So that every chat in this project finds
  your files, paste the text from `context/pointer.md` into the project's instructions."

## Step 6c: Check the close

Saying that a session is closed is not the same as its being closed. Look, after the commit
and the push and before you report.

If `context/scripts/check_close.py` exists, run it, with the topic and the start time of the row
you removed in Step 5 (on Windows `python` or `py`):

```bash
python3 context/scripts/check_close.py --log <log file> --topic <topic> --started "<YYYY-MM-DD HH:MM>"
```

After a session in which nothing happened, `--no-log` takes the place of `--log <log file>`. The
script reads and changes nothing. Each line it prints is `ok`, `FAIL` or `unchecked`.

- **A line says `FAIL`:** do what is missing now, by the step above that it belongs to, and run
  the script again. Two things you do not repair: a log of an earlier session that was changed
  ("history") is reported and left as it is, and a push that was refused stays refused. If
  something still fails after the second run, leave it and report it.
- **`unchecked`** is not a failure. It means the script could not look from here, most often
  because the context is not in a git repository.

If the script is not there or Python does not answer, go through the eight points of "Closed
means" yourself, reading each file again. That is a check by the same agent that did the work:
say so in the report.

## Step 7: Report

Short:

- the name of the session log;
- the state, as a count: "State: 2 lines added, 1 removed, the rest untouched";
- what was committed, and whether it was pushed;
- anything still open that carries a date, with its number on the work list if it has one;
- the check, in one line: "Checked by a program: 9 ok, 0 failed, 2 unchecked (no git)." Name
  every failed point in plain words. Without the script: "Checked by reading, not by a program."

Then whatever the rules ask to be said after closing, in one sentence.

## Step 8: Label

As the very last output, print the session log filename without path or extension, in a code
block, so it can be copied to name the conversation:

```
2026-01-15_first-session
```

No explanation. Just the label.

**This applies even when this skill was not used.** A session closed by hand still needs its
label at the end of the last message.

---

## Rules of this procedure

- No emoji unless asked for.
- Do not commit if there is nothing to commit.
- Do not push a branch that has diverged. Say so instead.
- Never commit secrets, `.env` files or credentials.
