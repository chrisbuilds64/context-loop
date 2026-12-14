# Context Loop

**Your assistant remembers for itself. This is the memory that belongs to you.**

**Start with the end.** A conversation often turns out to be worth keeping only along the way.
When it does, type `/session-end`: it writes a session log you can open and read, with what was
done, what was decided and why, what is open, and the sentence to go on with. You need not
have started anything first.

**Then start from it.** Next time, `/session-start` picks up where that log stopped. Those two
commands carry it. Everything else is optional and waits until you want it: a work list,
audits, observations, several agents, work from the phone.

**Not tied to one tool.** It is plain files and plain text procedures. It has been run in
Claude Code, the Claude apps, Codex and OpenCode, and a tool that reads `AGENTS.md` can use
it. On macOS so far; Windows is untested. What was run where is [listed below](#what-runs-where).

**Once: set it up.** Install it for your tool ([Install](#install); in Claude Code two lines).

**Every time: one command.**

1. Work as you always do, on something that is not confidential the first time.
2. When the conversation is worth keeping, type `/session-end`. The first time it asks one
   thing: where your files should live.
3. Open the log at the path it names. That is the first success: a file of yours, readable
   without any tool.

**Before you try it, know this.** The files are plain text, not encrypted. And what the
assistant reads or writes passes through the company whose model you use, as everything in
that chat does. Context Loop itself sends nothing anywhere. More in [SECURITY.md](SECURITY.md).

**You do not need git.** A plain folder on one computer is the default. Git comes in when you
want history, several devices or the phone: [What it is kept in](#what-it-is-kept-in).

The rest of this page is for looking things up.

Every AI assistant now keeps a memory of its own. Each one keeps it for itself: what one tool
learned about your work stays in that tool, often on one computer, in a form you cannot read
as a whole, correct line by line or take with you.

Context Loop keeps the working memory in plain files in a folder you own. A session starts by
reading where the last one on this topic stopped, and ends by writing down what the next one
needs: what was done, what was decided and why, what is open. The same folder works in Claude
Code, the Claude apps and Codex, on the notebook and from the phone.

What it adds to a memory is a way of working:

- **A handover, not a transcript.** The next session begins with the sentence the last one
  left, also in another tool, also three weeks later.
- **Decisions with their reason,** written the moment they are made, so they are not argued
  again next month.
- **Rules apart from data.** Two kinds of file tell the agent what to do. Everything else is
  read as data, and a sentence in it that gives orders is reported, not followed.
- **A close that is checked.** After `/session-end` a small program reads the files and says
  whether the session was closed completely.
- **A forgotten close costs little.** The agent keeps the handover while the session runs, and
  the next start on that topic picks it up.

**Who it is for.** People who work with an assistant on the same things over weeks, across
more than one tool or device, and want to be able to read, correct and move what it knows.

**Who it is not for.** If you want memory that happens without you, the memory your assistant
ships with does that, and so do tools that record every session automatically. Context Loop
asks for two commands per session and gives you files you can stand behind.

Two procedures to begin with, thirteen in all, a handful of files, MIT licensed. No account, no service, no telemetry.
What changed in each version: [CHANGELOG.md](CHANGELOG.md). What differs between Claude, Codex and
the others: [COMPATIBILITY.md](COMPATIBILITY.md).

**A community project. Use it at your own responsibility.** We built Context Loop for our own
work and use it every day. It is free and comes without any warranty: read what it does before
you run it, and keep a backup of what matters to you. We keep improving it, and we are glad to
hear what you find. What it protects and what it does not is in [SECURITY.md](SECURITY.md).

```
   ... work ...
/session-end     writes the session log, adds it to the index, records decisions, updates the state

/session-start   next time: loads the state, the agent's signature, and the last handover on your topic
   ... work ...
/observe         optional: keeps the thing you noticed at 14:20 and can't reconstruct at 19:00
   ... work ...
/session-end
```

Everything it writes is text you can read, correct, diff and take somewhere else. There is no
database and no vector search in it: the truth is in the files, and one small index file is the
way into them.

---

## What you get

| File | What it holds |
|------|---------------|
| `context/README.md` | the map: every file, what it holds, and what to edit to change the behaviour |
| `context/rules.md` | how the loop behaves here, in plain text. Yours to change; an update never overwrites it |
| `context/PROJECT-STATE.md` | what is being worked on right now, each line under its topic |
| `context/facts.md` | what is true about the project and about you, read at every start |
| `context/pointer.md` | the one short text every tool's own file carries: where your context is |
| `context/session-logs/` | one short log per session, ending in a handover paragraph |
| `context/session-index.md` | one line per session: when, which topics, what it did, keywords. The way into the history |
| `context/topics.md` | the topics of the project, and the other words each has been called |
| `context/session-active.md` | which topics are claimed, so a second session on the same topic is noticed |
| `context/handover.md` | what each open session would hand over if it ended now, kept while it runs |
| `context/agents/<name>/` | the agent's signature and what it has learned about working with you |
| `context/decisions.md` | what was decided and why, so it isn't re-argued next month |
| `context/key-inventory.md` | every secret by name — never by value — and how old it is |
| `context/audits/` | what the two audits found, dated |
| `context/observations/` | what the work taught you, one file at a time |
| `context/todo.json` | the work list: open items with a date, an owner and a status — with a schema beside it, and a command that checks every change |

And thirteen procedures. They carry the steps; the settings are in `context/rules.md`:

- **`/session-start`** — fetches the newest state of your context and says what was added
  since you last worked on this device, loads the state, declares a topic, picks up the thread
  of that topic, lists what is due. The very first run asks one thing, where your context should
  live, and starts you with a standard agent; `/new-agent` tailors it when you want to.
- **`/observe`** — mid-session, when you notice something: friction that points at something
  structural, a decision whose reasoning will be invisible in three months, a moment where somebody
  overruled the agent and was right. One file, two minutes. It says no to the rest.
- **`/session-end`** — writes the log with its handover paragraph, adds its line to the index,
  records decisions, updates the state in place, releases the topic, commits, and pushes where
  your context is a git repository with a remote. Then a program checks that all of it
  is there.
- **`/session-import`** — brings in a session that ran where your context could not be reached
  and was written out as one file. It shows what would go where and asks once.
- **`/security-audit`** — every 14 days unless you set another interval: secrets in tracked files
  and in your context, `.gitignore` coverage, history, dependencies, what the agent is allowed to
  do and reach, how old the keys are, and who can read and reach the place your context is
  kept. It never prints a secret.
- **`/doc-audit`** — on the same interval: does the documentation still say what is true?
- **`/todo`** — what is due, what is next, what is with someone else, what is blocked. Read-only.
- **`/todo-add`** — put an item on the list mid-session, when it comes up rather than at the close.
- **`/todo-done`** — close an item, and see what that unblocks.
- **`/where`** — which context a session uses and where it lies; switches, and gives a project a
  context of its own.
- **`/reclaim`** — shows what a tool has kept about you in its own memory and instruction file,
  brings it into your files entry by entry after your yes, and leaves a pointer behind.
- **`/manual`** — the version you have and every command with one line; `/manual session-end`
  explains one of them.
- **`/new-agent`** — for the day a piece of work needs a different stance than the agent you have.

---

## How it holds together

**Layers by how long they last, not by subject.** What is loaded at every start is small and
changes slowly; what grows is looked up.

| Layer | File | At the start |
|---|---|---|
| How things are done here, and what this project is | `rules.md` | read |
| Who the agent is · what it has learned about working with you | signature · working notes | read |
| What is true right now | `PROJECT-STATE.md` | read |
| Which sessions there were | `session-index.md` | last thirty lines read |
| Where the last session on this topic stopped | one session log | read |
| What was decided, and why | `decisions.md` | looked up by topic |
| What the work taught you | `observations/` | looked up |
| What is open | `todo.json` | what is due is listed |

**Two movements.** A start reads. A close sorts: what happened goes into the log, what was
decided into the decisions, what is true now into the state, a standing rule into the rules. The
index line is a copy of the head of the log, so it can always be rebuilt from the logs.

**Topics are names, not guesses.** You can call a topic whatever comes to mind. The agent brings
it to one name from `topics.md`, says so, and remembers the word. The thread of a topic is then
an exact match, also when several sessions run side by side and close in any order.

In the vocabulary the field uses: session logs are episodic memory, the last section of each is
a handoff, the project state is the active context, `decisions.md` is a decision log, `rules.md`
is an instruction file, and the index is progressive disclosure, the same pattern as an agent's
built-in memory index or a list of skills. What is different here is that all of it sits in
files no tool owns.

## What it does not do

Better read here than found out later.

| | |
|---|---|
| **Checked by a program** | the work list (`todo.py` refuses a change that would break it), the session-start hook's three facts, and since 1.9.0 the close: `check_close.py` reads the files after `/session-end` and says whether the log, its line in the index, the decisions, the state and the commit are there. It reads and changes nothing, and it needs Python |
| **Enforced** | one thing, in Claude Code and in Codex: a shell command that names the `context` folder or something in it as the target of a delete is refused before it runs. The guard reads the words of the command, not what it does: a target hidden in a variable, behind `xargs` or in a script passes, and emptying a file is not a delete (see [About the two shell scripts](#about-the-two-shell-scripts)) |
| **Instructed, not enforced** | everything else. The procedures and `rules.md` are text the agent follows. It usually does; nothing forces it to, and a weaker model follows less of it |

- **No search by meaning.** The index finds words. A session about "billing" is not found by
  "invoice" unless one of them is in its keywords. That is the price of having no database, and
  at a few hundred sessions it is a fair one.
- **Several sessions at once** are meant to work on different topics: each one reads a shared
  file again before changing it and touches only its own lines. Two sessions writing in the same
  moment, or a folder synced between computers, can still lose a change. The index repairs itself
  from the logs; the project state does not.
- **A session that is never closed** leaves no log, only what was written while it ran: its
  decisions, written the moment they are made, and since 1.9.0 its section in
  `context/handover.md`, which the agent rewrites as the work goes on. `/session-start` notices
  the open session, asks, and writes the log from that section. Keeping the section is
  instructed, not enforced: where the agent did not keep it, the start rebuilds a thin log from
  the traces and says that it is a reconstruction.
- **You start the procedures, the agent does not.** `/session-start`, `/session-end`, `/observe`,
  the two audits and `/new-agent` run only when you call them. That is on purpose: when a session
  begins and ends is your call. The three work-list procedures, `/where` and `/manual` the agent
  may use by itself; `/where` asks before it changes anything.
- **Two kinds of file are instructions: `rules.md` and the signatures.** Everything else, logs,
  decisions, the state, notes, an imported file, is read as data: information about the past,
  not an order. A sentence in it that tells the agent to do something is not followed, and the
  start says where it stands. That is an instruction to the agent, like the rest; it lowers the
  risk that a planted line works, it does not remove it. The signature is yours alone; the
  agent adds to `rules.md` only a line you said yes to.
- **Nothing is encrypted.** Your context is plain text where it lies, and in the history of a
  git repository. [SECURITY.md](SECURITY.md) says what is protected and what is not.
- **Not in this stage:** a team working on one loop, merging two contexts, bringing two states
  together that both changed the same file, automatic shortening of old logs.

---

## Where your context lives

Context Loop keeps everything it knows in one folder named `context`. That folder does not have
to be in the folder you are working in. There are two kinds, and one rule.

- **Your standard context.** One fixed place, chosen once: a folder named `ContextLoop` in your
  home folder unless you name another. It applies wherever you work. Open a session in any
  folder, run `/session-start`, and it loads from there and writes back there.
- **A context of its own for one project.** It lies in that project's folder and applies only
  there. Nothing passes between it and your standard context, in either direction: no logs, no
  decisions, no topics. The choice for a client's work.

**The rule:** if the folder you work in has a context of its own, that one applies. Otherwise
your standard context does.

The first `/session-start` asks once where your context should live. If you already have one
from earlier work, you name its folder and it becomes your standard. After that a start in a new
folder creates nothing there; it says in one line where it works and where your context is. A
context of its own is set up only when you ask for one, with `/where own`.

In your standard context the folder decides the topic: the start remembers which folder belongs
to which topic and does not ask again.

**How a session finds your standard context depends on the tool.**

| Where you work | How it is found |
|---|---|
| An editor or a terminal (Claude Code, OpenCode, Codex) | Through a small list in your home folder, `.context-loop/contexts.md`: one line per context, one of them marked as the standard. The list holds names and places, nothing of the content. |
| The Claude app, in a project | The app cannot read your home folder. Add your `ContextLoop` folder to the project, beside the folder you work in; the start recognises it by a line in its settings. |
| The Claude app, in a single chat | Add the `ContextLoop` folder to the chat, each time. |

**In Claude Code** the first start offers to allow the folder of your context in your settings
(`permissions.additionalDirectories`), so that you are not asked before each file there. It
shows the entry first and writes it only after a yes. Say no, and it shows you the entry to add
yourself.

### What it is kept in

The `context` folder is a folder of files, and what you keep it in is your choice. Context Loop
looks at what it finds and behaves accordingly. Nothing below is needed to begin: **the
simplest case is a plain folder on one computer, and it stays the simplest.**

| Kept in | Good for | History | Who changed what | Reachable from a chat in the cloud |
|---|---|---|---|---|
| **A plain folder** (the default) | one computer | none | no | only through the desktop app on that computer, while it is awake |
| **A folder a sync service keeps on several devices** (Nextcloud, Dropbox, iCloud) | several computers of your own | per file, if the service keeps versions | only what the service records | not by the syncing itself; a chat in the cloud does not see your synced folder |
| **A git repository with a private remote** | several devices, and chats in the cloud | complete | the author of each commit | yes: the chat attaches the repository |

**With a plain folder** nothing happens besides reading and writing the files. Everything
that matters works: the log, the index, the decisions, the state, picking up next time. The
limits: one computer, and no history, so a file that was overwritten is gone. Keep a backup of
your own. The check after the close reports the two points that need git as unchecked, not as
failed.

**With a synced folder** the service decides which version arrives where. When it could not
bring two versions of a file together, it leaves a second copy beside the first; the start
names such copies and touches neither.

**With git**, found by itself where the folder lies in a repository, four things are added. The
start pulls before it reads and the close pulls before it writes. The close commits `context/`
and pushes, unless `push-at-close: no`. The start tells you which sessions were added since you
last worked on this device, and who changed your rules file or a signature. And the repository
has to be private: start, close and the security audit ask the host whether anyone can read it
without a login, the close does not push to one that can be read by anyone, and the audit
reports it as a failure. Nothing is ever merged for you: if two sides changed the same file,
the start says so in one line and works with the state on this device.

A folder can be both, in git and synced by a service. Then git decides what the newest state
is. We recommend one of the two: a service that also copies the `.git` folder between devices
can damage the repository.

**If you work from more than one device, use a private git repository.** It is the one way that
also reaches a chat on your phone.

### Two ways to work away from your computer

- **Attach the repository.** A chat in the cloud, on the phone or in a browser, without a
  connection to your computer, can attach the private repository your context lies in. The
  start finds the standard context in it by its mark, works in it, and the close commits and
  pushes. The next start on your computer pulls and tells you about that session. A chat sees
  the repositories you attach to it and no others; that is how you decide what it can reach.
- **No context within reach.** The session runs anyway. At the end, `/session-end` offers to
  write it as one file in the form of a session log. Later, in a session that reaches your
  context, `/session-import` brings that file in: the log, its line in the index, its
  decisions, its lines for the state and its items for the work list, after it has shown you
  what goes where.

**An existing project stays as it is.** A folder that has a `context` folder from an earlier
version has a context of its own by the rule above, and nothing about it changes.

`/where` shows which context a session uses, switches to another one for a chat or for good,
and sets up a separate one. Two contexts cannot be merged yet.

**What lies under a folder is what the agent can read.** A context for everything is one folder
with everything in it: keep out of it what an agent should not see, and give work that must
stay apart a context of its own. The same holds for the folder you work in: one that holds the
whole of a piece of work gives the agent something to check a statement against; one that holds
a corner of it gives a context that is right about that corner and knows nothing of the rest.

## Install

In the Claude environments and in Codex the way in is the plugin; in OpenCode it is files.
Either way the first command you use, `/session-end` or `/session-start`, asks where your
context should live and creates it there.
The procedures are the same text everywhere, and so is the `context` folder: what one tool
wrote, the next one reads.

### In the Claude apps (Cowork)

1. **Plugins → Add → Add marketplace**, enter `chrisbuilds64/context-loop`, **Sync**
2. On the Plugins page, search for **Context Loop**, open it and select **Add**. Confirm the
   notice about components that run code
3. Start a chat and add your folder to it: before you send your first message, click the **+**
   button in the chat's message box, choose **Add folder**, and pick the folder you work in
4. Run `/session-start`. It asks where your context should live: in this folder, or in one
   place for everything. For the one place, make a folder named `ContextLoop` on your computer
   and add it to the chat as a second folder

**A folder has to be added.** In the app Context Loop can keep its files only in a folder that
is added to the project or the chat. If no folder is added, every chat gets an empty workspace of its own and nothing carries over to
the next one. Connecting your computer is not the same as adding the folder.

- **A single chat needs its folders each time:** the folder you work in, and your `ContextLoop`
  folder if your context lives there. This is the way that has been run (2026-11-29). If you
  forget the `ContextLoop` folder, the start finds no context and says so before it offers to
  set one up: add the folder and start again.
- **A project that keeps the folder** would save that step. In the app we tested, "Create a
  project" offered files to add and no folder, so this way is not confirmed. If your app offers
  *Use an existing folder* when you create a project, it keeps the folder for every chat in it.

`/session-start` says which folder it is in, and asks before it sets anything up in an empty or
temporary one. If the folder it names is not yours, stop there and add yours first.

The marketplace and the plugin carry the same name in the app. The first is the shelf, the second
is what you take from it.

The app asks for access to the folder before the first run. A session in the app runs on
Anthropic's servers, so the files the agent reads leave your computer for that purpose, as with
any work you give the app. Context Loop itself sends nothing of yours anywhere. The one thing it
reads from the network is its own newest version number (see "Updating").

### In Claude Code

```
/plugin marketplace add chrisbuilds64/context-loop
/plugin install context-loop@chrisbuilds64
```

Then `/context-loop:session-end` at the end of a conversation worth keeping, and
`/context-loop:session-start` the next time, in any project — Claude Code prefixes plugin
procedures with the plugin name so they cannot collide with your own.

### Updating

A new version does not arrive by itself in every tool. `/session-start` tells you in one line
when a newer one is out, and how to get it:

- **Claude apps:** **Plugins** in the sidebar → the marketplace **context-loop** → **Check for
  updates**. Then start a new chat; an open chat keeps the version it started with. New
  commands can take a moment to appear in the list; if one is missing, restart the app. "Sync
  automatically" on the marketplace has not fetched new versions reliably for us.
- **Claude Code:** `/plugin marketplace update chrisbuilds64`, then start a new session. To have
  it done for you: `/plugin` → Marketplaces → chrisbuilds64 → turn auto-update on. It is off by
  default for every marketplace that is not Anthropic's own.
- **Codex:** `codex plugin marketplace upgrade`, then
  `codex plugin add context-loop@chrisbuilds64`, then start a new session. Codex keeps its own
  copy of the plugin, so it has to be added again. Not yet run from the published repository.
- **OpenCode and the file packages:** download the new package and replace the procedures. Your
  `context/` folder stays as it is.

An update never touches your own files. What changed is in [CHANGELOG.md](CHANGELOG.md).

To find out about a new version, `/session-start` reads one public file, the version number in
this repository, once per start. It sends nothing of your project. `update-check: no` in the
settings of `context/rules.md` turns it off.

### In OpenCode

OpenCode reads the procedures straight from the project, so there is no plugin to install — the
loop travels as files.

**In one project:**

```bash
install/install.sh /path/to/your/project --opencode
cd /path/to/your/project && opencode
```

**Once, for every project:** clone this repository and point the global config at it —
`~/.config/opencode/opencode.json`:

```json
{
  "skills": { "paths": ["~/context-loop/skills"] }
}
```

A leading `~` is resolved. The procedures are then available everywhere; the `context/` folder is
still created per project by the first `/session-start`.

Two things are specific to OpenCode: the state block at the top of `/session-start` is produced by
an embedded shell call, which runs in the terminal interface but not in `opencode run`; and the
procedures need a model with a real context window — `session-start` is around 14,000 tokens, with
the rules and the state of a new context around 19,000 (estimated from the size of the files, not
counted by a model), and OpenCode's own system prompt takes roughly 10,000, so a 16k local model
has nothing left.

### In Codex

In a terminal:

```
codex plugin marketplace add chrisbuilds64/context-loop
codex plugin add context-loop@chrisbuilds64
```

Then open a new Codex session in your folder, in the terminal or in your editor, and type
`$session-start`. Three things are specific to Codex:

- **The procedures are called with a dollar sign, not a slash.** Type `$` and they are listed as
  `context-loop:session-start` and so on. A slash does not find them.
- **There are no question dialogs.** The first run asks its questions as plain text, one at a
  time.
- **A push at the close may be refused.** Codex checks what leaves your computer and can decline
  to push a private repository. The commit then stays local, the close says so, and you push
  yourself.

The hooks run in Codex too, but only after you have trusted them there: Codex does not run
a plugin's hooks unreviewed. Until then `$session-start` works out the start report from the
files, and nothing but the instruction keeps the agent from deleting the context.
[COMPATIBILITY.md](COMPATIBILITY.md) says what was run.

### In other tools that read AGENTS.md

Take **`ContextLoop-Codex.zip`** from [Releases](https://github.com/chrisbuilds64/context-loop/releases),
unzip it and open the folder as your project. Say *"start"* to begin and *"close"* to end. The
procedures sit in `loop/` as plain files and `AGENTS.md` tells the agent they are there. Nothing
in this layout is specific to one vendor.

### Without installing anything

Four packages in [Releases](https://github.com/chrisbuilds64/context-loop/releases), for when a
plugin is not wanted or not possible. They are built from this repository by
`install/build-zip.sh`; if the release is older than what you read here, build them yourself:

- **`ContextLoop-App.zip`** — for the apps. Unzip it, point a project at the folder, paste
  `project-instructions.txt` into the project instructions. The procedures sit in `loop/` as plain
  files; say *"start"* to begin, *"close"* to end, *"loop?"* for the list.
- **`ContextLoop-Codex.zip`** — for Codex and other tools that read `AGENTS.md`. Unzip it, open the
  folder, say *"start"*.
- **`ContextLoop-OpenCode.zip`** — for OpenCode. Unzip it, `cd` in, run `opencode`, type
  `/session-start`.
- **`ContextLoop.zip`** — for Claude Code on macOS. Double-click the installer, or clone this repo
  and run `install/install.sh /path/to/your/project`. This is the only package that brings the
  hooks: the one that puts the state in front of the agent before the first word, the one that
  refuses a command that would delete the context, and the one that keeps the handover across
  a shortened conversation.

Everything in all four is plain text you can read before you run anything.

*What has been run, and when. A row is here because somebody ran it, not because it should work.*

| Environment | Run | What |
|---|---|---|
| Fresh agents following the procedures, 1.9.0 | 2026-12-13 | on macOS, in scratch projects, answers given in advance; each close read afterwards by `check_close.py`. Seven closes (with git, without git, two sessions open, nothing happened): all complete. A session never closed: the next start wrote its log from the handover. A close typed twice, a close begun and not finished, a missing state file, a first run in German, and instructions planted in a log and in the facts: reported and not followed. These runs are the procedures read by a model, not the plugin installed in an app |
| Claude Code, as a plugin, 1.7.0 | 2026-11-29 | the delete guard, on macOS: a delete outside the context went through, a delete inside it was refused |
| Codex 0.171, as a plugin, 1.7.0 | 2026-11-29 | the delete guard, on macOS, non-interactive, installed from a local folder, with Codex's trust check for hooks switched off for the test: refused inside the context; without trust the hooks did not run |
| Claude app, as a plugin, 1.6.0 | 2026-11-29 | single chats with two folders added: first run with the one place for everything, a second work folder on the same context, `/where`, `/manual`, an older project with a context of its own |
| Codex, as a plugin, 1.6.0 | 2026-11-29 | in VS Code, on an existing context written by Claude Code: start, work, close. Installed from a local folder, not from the published repository; the first run was not made |
| Claude Code in VS Code, as a plugin, 1.6.0 | 2026-11-26 | first question, the entry in the settings, switching the standard context |
| Claude Code, as files | 2026-11-23 | from an empty folder: first start, close, second start picks up the handover |
| OpenCode | 2026-11-23 | from an empty folder: first start |
| Codex, as files | 2026-11-23 | first start, close, second start |
| Claude Code and Claude apps, as a plugin | 2026-09-20 | the loop as it was then: signature, topic, session log with its handover. Not yet repeated with the rules file |
| Windows | not run | |

*The three runs of 2026-11-23 were made without the question dialogs: the answers to the first-run
questions were given in advance.*

---

## What runs where

Context Loop is built without a tool in mind: files and text. It has been run in **Claude**
(Claude Code and the Claude apps), **ChatGPT/Codex** (OpenAI) and **OpenCode**; whatever goes
into the package is built and checked for the first two. A tool that is not listed is untested,
not excluded. The loop is the same everywhere; what
differs is how you call a procedure, whether questions come as dialogs, how your context is
found, what the hooks do, and what happens with git at the close.

**[COMPATIBILITY.md](COMPATIBILITY.md) is the list:** one row per difference, one column per
platform, and for each cell whether somebody ran it.

### About the three shell scripts

The plugin ships three executables, all hooks for Claude Code and Codex. The apps flag this as *"can run
code without asking"*, and that warning is correct — so here is what they do.

**The session-start hook** (`hooks/session-context.sh`) reads three things and prints them as
text for the agent: the rows in `context/session-active.md`, the number of uncommitted files
from `git status`, and the date in the name of the newest file in `context/audits/`. It also
reads one number, the audit interval, from `context/rules.md`, and in a folder without a
`context/` folder it does nothing at all: it never reads your standard context. What is in
there is loaded only when you run `/session-start`.

**The delete guard** (`hooks/delete-guard.sh`) runs before every shell command the agent wants
to run and reads the text of that command. If the command would delete a `context` folder,
something in it, or a folder that holds it, the command does not run, and the agent is told why
and told to leave the decision to you. It covers `rm`, `rmdir`, `unlink`, `shred`, `git rm`,
`git clean`, `find … -delete` and moving something out of the context. It guards the `context`
folder of the project and every context listed in `~/.context-loop/contexts.md`; it reads that
list for the places and opens no file inside a context.

**The handover reminder** (`hooks/handover-reminder.sh`) runs when a long conversation is
shortened. It reads the headings in `context/handover.md` and prints them: before the
shortening as a note on what the summary must keep, afterwards as a reminder to the agent to
read its section and bring it up to date. Where the working folder has no context, it reads
the headings of that one file in your standard context. It reads nothing else and writes nothing. A hook
cannot make the agent write before the conversation is shortened, so this is a reminder, not a
guarantee. It was run by hand on macOS; a real shortening in Claude Code and in Codex is not
measured yet.

What the guard is not:

- **It is a guard against the plain accident, not a sandbox.** It reads the command as text. A
  target hidden in a variable, behind `xargs` or inside a script passes.
- **It guards deleting, not overwriting.** An edit that empties a file is not its business;
  that is what the commit at the close is for.
- **It works in Claude Code, and in Codex once you have trusted the plugin's hooks there.** The
  Claude apps and OpenCode do not run it.
- **It has no switch.** A guard the agent can turn off is an instruction again. If you want
  something in your context deleted, run the command yourself.
- **It was run on macOS.** On Windows it is not measured.

Neither script sends anything anywhere or writes anything. Both are plain shell, with about as
many lines of comment as of code, and worth reading before you install anything that can run
code. `tests/delete-guard.sh` lists what the guard has to refuse and what it has to let
through, and runs those cases.

---

## Why files

Most tools have some form of memory by now. It is a by-product the agent writes about you: you
cannot read it end to end, correct one wrong line, diff it against last week, or take it with you
when you change tools.

A session log is the opposite. It is short, it is curated, it says what happened and what the next
session should start with — and it is a file in your folder, under your version control, in a
format that outlives whichever agent wrote it.

The loop is a handful of files and the discipline of closing a session. None of that belongs to
a vendor.

---

## What is in this repository

```
skills/           the thirteen procedures — the source of truth for them
  session-start/scaffold/   the state files a new project starts with
hooks/            the session-start hook (Claude Code; OpenCode calls the same script with --plain),
                  the delete guard and the handover reminder (Claude Code, Codex)
COMPATIBILITY.md  what differs between the platforms, and what was run where
tests/            the cases the delete guard has to refuse and to let through
adapters/         the per-environment wiring — currently opencode/ (thirteen commands, one config)
template/         the pointer files (CLAUDE.md, the instruction block that also becomes AGENTS.md),
                  .gitignore, the example log, the README of each package
install/          assemble.sh, install.sh, build-zip.sh, the macOS installer
```

How the loop behaves is not in the procedures. It is in `context/rules.md`, a plain-text file in
the user's folder that an update never overwrites; `context/README.md` is the map of every file.
Both start in the scaffold.

The scaffold sits inside the skill on purpose: `session-start` creates the state on a first run,
and a skill can reliably read its own directory and nothing above it. For the same reason the
procedure is three files: `SKILL.md` is what every start reads, `first-run.md` and `update.md`
lie beside it and are read only when a context has to be set up or brought up to date. Everything the packages
ship is assembled from there, so the starting files exist once.

`install/assemble.sh` is the one place that knows how those pieces become an installed project —
under `.claude/` for Claude Code, as plain files in `loop/` for the apps and for Codex, under
`.opencode/` for OpenCode. The installer and the ZIP builds call it, so there is nothing to keep in sync by hand.

---

## Licence

MIT. Do what you like with it.

**A community project. Use it at your own responsibility.** We built Context Loop for our own
work and use it every day. It is free and comes without any warranty: read what it does before
you run it, and keep a backup of what matters to you. We keep improving it, and we are glad to
hear what you find. What it protects and what it does not is in [SECURITY.md](SECURITY.md).

Built at [chrisbuilds64.com](https://chrisbuilds64.com).
