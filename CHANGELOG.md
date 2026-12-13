# Changelog

What changed in each version, in the words of someone who uses it. Newest first.

An update never touches your own files: `context/rules.md`, your logs, your project state, your
decisions and your work list stay as they are. Where a version brings something new for the rules
file, `/session-start` asks once before it adds anything.

The version you have is the one the plugin page shows. With the file packages it is the one you
downloaded.

**A community project. Use it at your own responsibility.** We built Context Loop for our own
work and use it every day. It is free and comes without any warranty: read what it does before
you run it, and keep a backup of what matters to you. We keep improving it, and we are glad to
hear what you find.

---

## 1.9.0 — 2026-12-13

**It begins with the end: one command keeps a conversation, a program checks the close, and a
session you forget to close is not lost.**

- **A close is checked, not only announced.** After `/session-end` a small script,
  `context/scripts/check_close.py`, reads the files and says for each of eight points whether it
  holds: the log and its head, its line in the index, the topics, the decisions, the project
  state, the open session, the commit and the push. What it finds missing, the close does and
  checks again. The report ends with one line, for example "Checked by a program: 9 ok, 0
  failed, 2 unchecked". The script reads and changes nothing. Without Python the agent goes
  through the same eight points by reading and says that no program checked it.
- **It begins with the end.** `/session-end` works in a conversation that was never started as
  a session: the topic is taken from the conversation, the log is named by its full path, and
  where there is no context yet the close sets one up with one question. A write that is refused
  is reported as not closed, with a file to import instead.
- **A session you forget to close is no longer lost.** The agent keeps a short handover for
  every open session in `context/handover.md` and rewrites it as the work goes on: what is done,
  what is open, the sentence the next session would begin with. `/session-end` turns it into
  the log. If you never close, the next `/session-start` on that topic finds it, asks, and
  writes the log from it. Until now such a session left only its decisions and a log
  reconstructed from traces.
- **The handover survives a shortened conversation.** A third hook tells the summary to keep
  that a session is open, and reminds the agent afterwards to read its section in
  `context/handover.md` and bring it up to date. A reminder, not a guarantee.
- **Three cases the close and the start did not know.** `/session-end` typed twice writes no
  second log. A close that was begun and not finished is completed by the next start from the
  log that is there. A missing `PROJECT-STATE.md` is put back from the starting files.
- **A session log that was changed afterwards is named.** A closed log is history. Where the
  context is in git, the start and the close now say when one was edited or removed after it
  was written, with who and when.

- **One question at the first run.** `/session-start` asks where your context should live and
  then works. Until now it also asked five things about your agent, showed you a draft to
  correct and asked about a pointer file: in the Claude app that came to twelve answers before
  the first "Ready".
- **Your agent starts with a standard description.** It says what it thinks, does not write
  more than you asked for, and asks before anything final and before it changes anything
  outside your folder. When you want one that fits you, `/new-agent` asks the five things and
  writes it. Until you do, nothing is missing.
- **No answer we recommend ends the start.** In the Claude app, with only your work folder
  added, the recommended answer was to stop, make a folder and begin again. Now the recommended
  answer there is "in this folder": it works right away. The one place for everything is still
  on offer.
- **"I already have a context" is the first answer in the Claude app**, in the same question,
  instead of a question of its own before it.
- **The pointer for `CLAUDE.md` and `AGENTS.md` is offered at your first close**, not in the
  first run.
- **The start procedure is split in three.** What every start reads is now about half as long.
  Setting up a context and bringing an older one up to date lie in two files beside it and are
  read only when needed. Nothing about an existing context changes: no new setting, no question
  about your rules file.

Not run with a person yet in any tool.

---

## 1.8.0 — 2026-11-29

**Your context from every device: the start knows the newest state, the close pushes, and
Context Loop checks who can read the place your context is kept.**

This version also carries what was built as 1.7.0, which was never published on its own; its
entry follows below.

- **New: the start fetches before it reads, and says what is new.** If you work from more than
  one device, the last session may have happened somewhere else. Where your context is a git
  repository with a remote, `/session-start` now pulls before it reads a single file, and
  `/session-end` pulls before it writes. Then the start tells you in a few lines which sessions
  were added since you last worked on this device, and whether your rules file or a signature
  was changed, by whom and when. Each device keeps a small note of what it saw last, in
  `.context-loop/seen.md` in your home folder; it holds a path, a time and a commit or a
  checksum, nothing of the content. Nothing is merged for you: if the two sides do not fit
  together by themselves, the start says so in one line, names what is waiting, and works with
  the state on this device.
- **Changed: the close pushes.** After its commit, `/session-end` now pushes where your context
  is a git repository with a remote, so your other devices find the session. `push-at-close: no`
  in your rules file turns it off. If you already use Context Loop, your setting stays as it
  is, and the next start asks once whether to switch it on.
- **New: the repository of your context has to be private, and that is checked.** The start,
  the close and the security audit ask the host, without any login, whether anyone can read the
  repository. If so, the start says it first, the close does not push, and the audit reports a
  failure. It works for GitHub, GitLab, Codeberg and other hosts that speak git over https.
  Where the host cannot be asked, the audit says "not checked".
- **New: only the rules file and the signatures are instructions.** Everything else in your
  context, logs, decisions, the state, notes, is read as data. A sentence in it that reads like
  an order to the agent is named at the start and not followed. If you already use Context
  Loop, the next start adds that one point to your rules file and says so. This is an
  instruction to the agent, not a lock.
- **New: `/session-import`.** A session that ran where your context could not be reached, on a
  phone, in a chat without a folder, in another tool, need not be lost. `/session-end` offers to
  write it as one file, and `/session-import` brings that file into your context later: it
  shows what would go where, asks once, and then adds the log, its line in the index, the
  decisions, the state and the work-list items. The file is read as data.
- **New in the security audit.** It scans your context folder for keys and passwords also when
  it lies outside the folder you work in or is no git repository. It checks who can read the
  place your context is kept, and goes through with you who and what has access to it:
  collaborators, deploy keys, apps, tokens, or for a plain or synced folder the shares.
- **A synced folder.** Where your context lies in a folder that Nextcloud, Dropbox or a similar
  service keeps on several devices, the start names the second copies the service leaves when
  it could not bring two versions together. Without git, the start notices by a checksum that
  your rules file or a signature changed.
- **New: `SECURITY.md`.** What Context Loop protects, how firmly, and what it does not: nothing
  is encrypted, git forgets nothing, your model provider sees what is loaded.
- **Two ways to work away from your computer, written down.** A chat in the cloud can attach
  the private repository your context lies in, work in it and close with commit and push. And
  where no context is within reach, the session is written as a file and imported later. The
  README describes both under "Where your context lives", together with the three ways a
  context can be kept: a plain folder, a synced folder, a git repository. A plain folder stays
  the default and needs nothing else. A start that finds no context in a chat now names the first
  way: attach the repository.
- **Thirteen procedures** in place of twelve.
- **Run with a person on 2026-11-29:** in VS Code with a network, in Codex without one, and from
  a phone in the cloud with the repository attached. `COMPATIBILITY.md` says for each platform
  what was run and what was not.
- **Not there:** the Claude app and a chat in the cloud have no place for the note of what a
  device saw last. They fetch the newest state and do not say what is new. An open session on
  another device is not visible until it is closed.

## 1.7.0 — 2026-11-29, published as part of 1.8.0

**Your tool's memory comes home, the agent cannot delete your context, and a list of what
differs between the platforms.**

- **New: `/reclaim`.** Most tools keep something about you by now: a memory the tool writes by
  itself, an instruction file that grew over months. Nobody quite knows what is in it, and the
  next tool starts without it. `/reclaim` shows what the tool has kept, proposes for each entry
  where it belongs in your own files, and moves it after your yes. A copy of the way it was is
  kept under `context/reclaimed/`. At the end it asks, as a question of its own, whether the
  tool should keep only a short pointer to your context. `/reclaim show` only lists and changes
  nothing. In Claude Code and Codex it reads the files; in the Claude app and the ChatGPT app
  it cannot, and you paste what the app remembers.
- **New: `context/facts.md`.** What is true about your project and about you has a file of its
  own, read at every start, in two sections. Until now facts were lines under "About this
  project" in the rules file. If you already use Context Loop, the next start creates the file
  and asks once whether to move your lines there.
- **New: one pointer for every tool.** `context/pointer.md` holds the short text that
  `CLAUDE.md`, `AGENTS.md` and an app's project instructions carry: where your context is, read
  its rules and facts, keep nothing here. The first run offers to put it into your folder;
  `/reclaim` leaves it where it empties a file.
- **New: your own checks in the audits.** The rules file has a section "The audits" with two
  lists, one for the security audit and one for the documentation audit. What you put there,
  a sentence, a command or the name of a file that describes a check, both audits run after
  their own checks. A line can also name further folders or repositories to cover. If you
  already use Context Loop, the next start adds the empty section and says so.
- **Twelve procedures** in place of eleven.

- **New: the delete guard.** Until now everything in Context Loop was text the agent is asked
  to follow. One thing is now enforced: a shell command that would delete your `context`
  folder, something in it, or a folder that holds it does not run. The agent is told why and
  told to leave it to you. It covers `rm`, `rmdir`, `unlink`, `shred`, `git rm`, `git clean`,
  `find … -delete` and moving something out of the context, for the context of the project and
  for your standard context.
- **Where it works:** in Claude Code, and in Codex once you have trusted the plugin's hooks
  there. Not in the Claude apps and not in OpenCode.
- **What it is not:** a sandbox. It reads the command as text, so a target hidden in a variable
  or a script passes, and it guards deleting, not overwriting. The README says so under "About
  the two shell scripts".
- **There is no switch for it.** If you want something in your context deleted, run the command
  yourself.
- **You get it with the update.** As a plugin there is nothing to do. With the file package for
  Claude Code, run the installer again; if you keep your own `.claude/settings.json`, the
  installer prints the lines to add.
- **New: `COMPATIBILITY.md`.** Claude and ChatGPT/Codex are the two platforms supported
  officially. The file lists, row by row, what differs between Claude Code, the Claude apps,
  Codex and OpenCode, and for each cell whether somebody ran it. It replaces the table in the
  README.
- **Claude app: a forgotten folder no longer ends in a second context.** If the start finds no
  context there, it first asks one thing, on its own: whether you have used Context Loop
  before. On yes it tells you to add your folder and stops; nothing is created. And "one place
  for everything" is never set up inside the folder you work in. Found in the test of 1.6.1:
  the hint stood in the same message as the setup question, and the recommended answer made a
  second standard context in the work folder.
- **Claude app: commands are shown the way you type them there,** `/session-start` and not
  `/context-loop:session-start`, in `/manual`, in `/where` and in the hints of the start.
- **The work list: what blocks an item can be changed afterwards.** `todo.py set <ID>
  --blocked-by ID,ID` sets it, `--blocked-by -` clears it. Until now it could only be given
  when the item was created. Fixed along the way: a field that was taken away did not count as
  a change and was not saved. The next start brings the tool up to date.
- **A note on what this is,** in the README, here and in every package: a community project,
  free, without warranty, used at your own responsibility.
- **Not run yet:** `/reclaim` with a tool's real memory, in any tool. It was run by a fresh
  agent against a made-up memory folder; we moved our own memory by hand, before the procedure
  existed.
- Run on macOS: in Claude Code and in Codex 0.171, a delete inside the context was refused and
  the files were still there. In Codex this was a non-interactive run with the trust check for
  hooks switched off; how Codex asks you to review the hooks we have not seen. Windows is not
  measured.

---

## 1.6.1 — 2026-11-29

**Codex as a plugin, and what the first test in the Claude app found.**

- **New: Context Loop installs in Codex as a plugin.** Two commands in a terminal, then
  `$session-start`. It uses the same procedures and the same `context` folder: a session
  started in Codex picks up what a session in Claude wrote, and the other way round. The README
  says what is specific to Codex.
- **The start asks only about an open session on the same topic.** Sessions that are open on
  other topics are named in one line. With one context for many folders, the question came at
  every start in every folder. If you already use Context Loop, the next start asks once
  which way you want it, because the line on this is in your own rules file.
- **A forgotten folder in the Claude app is named.** If the start finds no context there, it
  says first that your `ContextLoop` folder may not be added to the chat, before it offers to
  set up a new one.
- **Commands are named the way your tool calls them:** `/session-start` in the Claude app and
  OpenCode, `/context-loop:session-start` in Claude Code, `$session-start` in Codex. `/manual`
  and the hints in the other procedures follow the form you used.
- **The setup asks five questions, one per dialog,** in place of four with two in the last. No
  second counter.
- **The signature is drafted only from your answers.** What a tool knows about you from its own
  memory or your preferences there is not written in by itself; it is named, and you are asked.
- **`/where` says what you can do next,** for example how to give the folder a context of its
  own.
- **A topic named after a folder is offered, not set:** you can give it another name on the
  spot.
- **README:** the way into the Claude app is described as it was run (folders added to a chat);
  the update path there is *Plugins* in the sidebar; new commands can need a restart to appear.
- **A push that your tool refuses** at the close is reported with its reason; the commit stays
  local.

---

## 1.6.0 — 2026-11-26

**Your context has an address.** Until now it lay in the folder you worked in, so you always had
to be "in the project". Now it can live in one place and be found from anywhere.

- **One place for everything.** The first `/session-start` asks once where your context should
  live: in one place for all your work (a folder `ContextLoop` in your home folder, or one you
  name), only in the folder you are in, or in a folder that already holds a context from
  earlier work, which then becomes your standard. With the one place, you open a session in any folder
  and it loads from there and writes back there.
- **A start no longer sets anything up in a new folder** once you have a standard context. It
  says in one line where it works and where your context is.
- **A project can have a context of its own,** kept apart from everything else. It is set up
  only when you ask: `/where own`.
- **New: `/where`** shows which context a session uses and where it lies, and switches to
  another one, for a chat or for good.
- **New: `/manual`** shows the version you have and every command with one line; `/manual
  session-end` explains one command.
- **The folder decides the topic.** In your standard context the start remembers which folder
  belongs to which topic and does not ask again.
- **In Claude Code** the start offers to allow the folder of your context in your settings, so
  you are not asked before each file. It shows the entry and writes it only after a yes.
- **In the Claude app,** add your `ContextLoop` folder to the project beside the folder you work
  in. The README says how.

**Nothing changes for a project you already have.** A folder with a `context` folder keeps
using it. You are asked the new question only the first time you start in a folder without one.

- **The commit at the close takes `context/` and nothing else.** Before, a file you had staged
  yourself went into the same commit.

The session hook is unchanged: it reports only on a context in the folder you opened, and never
reads your standard context. That is loaded when you run `/session-start`. Eleven procedures
instead of nine.

**To get this version in the Claude app:** Customize → Plugins → the marketplace context-loop →
Check for updates, then start a new chat. `/manual` shows the version you have.

## 1.5.2 — 2026-11-26

- **The start tells you when a newer version is out,** in one line, with the clicks that get it
  in the tool you are using. Before, the Claude app stayed on an old version until its
  marketplace was checked by hand, and nothing said so.
- For that, `/session-start` reads one public file, the version number in this repository, once
  per start. Nothing of your project is sent. `update-check: no` in the settings of your rules
  file turns it off.
- The README has a section "Updating" with the way for each tool.
- The README names a project on your folder as the way to use Context Loop in the Claude app:
  the project keeps the folder, so you do not add it to every chat.

**To get this version in the Claude app:** Customize → Plugins → the marketplace context-loop →
Check for updates, then start a new chat.

## 1.5.1 — 2026-11-26

From the first run of 1.5.0 by someone who does not write software.

- **The first run asks in plain words.** "Where should it start when it gets a task: from the
  details, from the goal, or from the person?" replaces bottom-up, top-down and outside-in.
  Every option says what it means.
- **"Not sure, pick for me."** The start suggests the starting point that usually fits your
  kind of work, and says which one it took.
- **Limits have a place.** You can say that the agent must not change anything outside the
  project folder, and must not do anything final without asking. Both go into its signature.
  They are instructions to the agent, not locks.
- **It says once what a signature is,** and why the questions matter, before it asks.
- **No internal words in the chat.** What the agent tells you while it works is said in plain
  words.
- The README says where to add the folder in the Claude app.

## 1.5.0 — 2026-11-26

From the first test runs by people outside the team.

- **The start checks the folder first.** In an empty or temporary folder it says where it is and
  asks before it sets anything up. Before, a chat with no folder added got an empty workspace of
  its own, the start set it up without a word, and nothing carried over to the next chat.
- **You can correct the signature.** After the draft is shown, the first run stops and asks
  whether it is right. Before, it carried straight on into the session.
- **Decisions are written the moment they are made,** not at the close. A session that is never
  closed no longer loses them. `/session-end` fills in the name of the log afterwards.
- **A decision without a reason is written without one.** The form no longer expects a `Why`.
- **Rules and project facts are proposed when they are said,** not after the session is over.
- **No audit notice on day one.** A project younger than the audit interval is not told that no
  audit has run yet.
- **The starter files carry no old date.** The project state is dated on the day it is created.
- The README says that the folder has to be added to the chat, and that you start the procedures
  and the agent does not.
- **The first run asks one question less.** The topic of the first session is taken from what
  you just said about the work.
- **A session log written afterwards no longer takes over the thread.** It is named
  `…-reconstructed`, says only what is known, and the next start picks up from the last log you
  closed yourself.
- **A session in which nothing happened leaves no log.** It is closed with one line, so it
  cannot stand between you and your last real handover.
- **Something you want to do later is kept when you say it:** offered for the work list, or
  noted under "Next".
- **A project with one topic is not asked for the topic.**
- **A handover holds only what is true.** After a short session with nothing left open it says
  so, instead of inventing an open question.

**For an existing project:** the next `/session-start` asks once which way you want decisions
kept: written the moment they are made, or at the end of the session as before. Your answer is
noted as `decisions-written` in the settings of your rules file, and you are not asked again.
You can change that line at any time.

## 1.4.0 — 2026-11-24

- **An index of all sessions,** one line each, built from the heads of the session logs. It
  repairs itself from the logs when a line is missing.
- **The thread is picked up per topic.** The start reads the last session on the topic you name,
  not simply the newest log.
- **A list of topics** with the other words each one has been called, so "homepage" and "website"
  find the same thread.
- **The project state is updated in place,** each line under its topic, so several sessions can
  keep it without overwriting each other.
- **Standing rules and project facts** have a place of their own in the rules file.
- The README names the limits and says what is checked by a program and what is only instructed.

## 1.3.0 — 2026-11-23

- **The start clears up sessions that were never closed.** It names each one, asks, and can
  rebuild a thin log from the traces, marked as a reconstruction.

## 1.2.0 — 2026-11-23

- **The language of the project is a setting.** The first answer decides it; rules, map, logs and
  what the agent says follow.
- **A session is not a chat.** The rules say so, and one chat may hold several sessions.

## 1.1.0 — 2026-11-23

- **`context/rules.md`:** how the loop behaves in your project is a file of yours. Where it
  differs from a procedure, it wins, and an update never overwrites it.
- **`context/README.md`** is the map of every file.
- A package for Codex and any tool that reads `AGENTS.md`.

## 1.0.0 — 2026-09-24

- **The work list:** `/todo`, `/todo-add`, `/todo-done`, with a schema and one guarded way in.
  Nine procedures in all.

## 0.2.0 — 2026-09-24

- **`/observe`:** keeps what you notice in the middle of a session.

## 0.1.0 — 2026-09-20

- First version: `/session-start`, `/session-end`, two audits, `/new-agent`, the template and the
  installer.
