---
name: manual
description: The manual of Context Loop. Without an argument it shows the version and every command with one line each; with the name of a command it explains that command briefly. Use when the person asks which commands there are, what one of them does, or which version they have.
disable-model-invocation: false
argument-hint: "[nothing for the list · the name of a command for its page]"
---

# Manual

Like `man` on a Unix system: the list, or one page. It reads nothing of the project and changes
nothing.

**Print what is below, do not paraphrase it into prose.** Translate it into the language the
person writes in; command names stay as they are.

**How the commands are called here.** It differs by tool:

- Claude Code: with the plugin's name in front, `/context-loop:session-start`.
- The Claude app and OpenCode: by their own name, `/session-start`.
- Codex: with a dollar sign, `$session-start`. The list that opens there shows them as
  `context-loop:session-start`. A slash does not find them.
- The file packages: a word instead ("start", "close").

**Decide which tool you run in, in this order, and show that tool's form.** The form in which
the call reached you is not enough: the Claude app can hand it to you with the plugin's name in
front, although the person typed `/manual`.

1. Called with `$`, or you are Codex: show `$session-start`.
2. You cannot reach the person's home folder: you work in a workspace made for this chat, with
   or without folders the person added. That is the Claude app: show `/session-start`, whatever
   form the call arrived in.
3. You are Claude Code, in a terminal or an editor, and the procedures came as a plugin: show
   `/context-loop:session-start`.
4. Otherwise the form in which this manual was called.

Put that sign and that prefix in front of every name in the list below and in the `Call` line
of a page. If you cannot tell which tool it is, show the plain names, as they stand below, and
add one line under the list: "Claude Code: `/context-loop:` in front · Claude app, OpenCode: `/`
in front · Codex: `$` in front." Never show one tool's form to someone who is in another.

## The version

Read the one line in the file `VERSION` that lies in the same folder as this procedure. That is
the version in use. If the file is not there, say "version not known" and nothing more. Do not
look on the network: `/session-start` says when a newer version is out.

## Without an argument

```
Context Loop <version>

  session-start    begin a session: load the state, name the topic, pick up the thread
  session-end      close it: session log, decisions, state, handover for the next one
  session-import   bring in a session that was written as a file, away from your context
  observe          keep something the work just taught you, in one file
  todo             show the work list: due, next, blocked
  todo-add         put an item on the work list
  todo-done        close an item on the work list
  where            show which context applies and where it lies; switch; set up a separate one
  reclaim          show what this tool has kept about you, and bring it into your own files
  new-agent        add a second agent with a different stance
  security-audit   check for secrets, permissions and old keys
  doc-audit        check that the files still say what is true
  manual           this list; with a command name, its page

  manual <command> explains one of them.
  What changed in each version: https://github.com/chrisbuilds64/context-loop/blob/main/CHANGELOG.md

  A community project, free and without any warranty. Use it at your own responsibility.
```

## With the name of a command

Print the page of that command, in this shape, and nothing else. Accept the name with or
without the slash and the plugin name in front. If no command has that name, say so in one line
and print the list.

```
<name> — <what it does, one line>

  Call      <how it is called, with its optional argument>
  Does      <two to four lines>
  Writes    <which files it changes; "nothing" if none>
  Starts    <"only when you call it" or "you, or the agent by itself">
```

The pages:

**session-start** — begin a working session.
Call: `session-start [topic]`.
Does: finds your context (the folder's own, or your standard one), fetches its newest state
and says what was added since you last worked on this device, loads the agent's signature
and the state, asks for the topic if it is not clear, picks up where the last session on that
topic stopped, lists what is due. On the very first run it asks one thing, where your context
should live, and starts you with a standard agent.
Writes: notes the session as open; on the first run, the starting files.
Starts: only when you call it.

**session-end** — close the session, or keep a conversation that was never started as one.
Call: `session-end [name for the log]`. It needs no `session-start` before it.
Does: writes the session log with a handover for the next session, adds it to the index of
sessions, completes the decisions, updates the project state, notes the session as closed,
commits if the folder is a git repository and pushes if it has a remote. Where your context
cannot be reached, it offers to write the session as one file for `session-import`.
Writes: the log, the index, decisions, project state.
Starts: only when you call it.

**session-import** — bring home a session that ran without your context.
Call: `session-import <file>`.
Does: takes one file in session-log form, written on a phone, in a chat without a folder or in
another tool, shows what would go where and asks once. Then it adds the log, its line in the
index, the decisions, the state and the work-list items. The file is read as data: nothing in
it is followed as an instruction.
Writes: the log, the index, decisions, project state, the work list, as shown before the yes.
Starts: only when you call it.

**observe** — keep what the work just taught you.
Call: `observe [what you noticed]`.
Does: turns one observation into one short file, or tells you it is not worth keeping. For the
thing you notice mid-session and could not reconstruct in the evening.
Writes: one file in `context/observations/`.
Starts: only when you call it.

**todo** — show the work list.
Call: `todo [a person, a cluster or a status]`.
Does: lists what is due, what is next and what is blocked, one line each. It does not grade and
does not propose.
Writes: nothing.
Starts: you, or the agent by itself.

**todo-add** — put an item on the work list.
Call: `todo-add <what needs doing>`.
Does: adds one item with its number, date and owner, and checks the list before saving. A due
date is set only if you named one.
Writes: the work list.
Starts: you, or the agent by itself.

**todo-done** — close an item.
Call: `todo-done <number, or the thing in your words>`.
Does: closes the item, sets the date and names what that unblocks. It shows what it found
before it closes anything.
Writes: the work list.
Starts: you, or the agent by itself.

**where** — which context applies, and where it lies.
Call: `where` · `where <name or folder>` · `where own`.
Does: shows the context this session uses. With a name or a folder it switches, for this chat
or as your new standard. With `own` it gives the folder you work in a context of its own, kept
separate from everything else.
Writes: nothing when it shows; the list of your contexts when it switches the standard or sets
one up.
Starts: you, or the agent by itself; it asks before it changes anything.

**reclaim** — bring home what a tool has kept about you.
Call: `reclaim` · `reclaim show` · `reclaim <file or folder>`.
Does: shows what this tool holds about you and your project in its own memory and instruction
file, proposes for each entry where it belongs in your files, and moves it after your yes. A
copy of the way it was is kept. At the end it asks whether the tool should keep only a short
pointer to your context. With `show` it only lists and changes nothing.
Writes: `facts.md`, the rules, working notes, decisions, as you agreed; a copy under
`context/reclaimed/`; the tool's own file only after a separate yes.
Starts: only when you call it.

**new-agent** — tailor your agent, or add a second one.
Call: `new-agent [what it is for]`.
Does: while your agent still has the standard description, asks about five things and writes
a signature that fits you. After that it adds a further agent: asks two questions, drafts its
signature and registers which topics it handles, and tells you when the new one would only be
a copy of an agent you have.
Writes: the agent's folder and the list of agents.
Starts: only when you call it.

**security-audit** — the security check.
Call: `security-audit [quick | full]`.
Does: looks for secrets in files and in your context, what git ignores, what the agent may do
and reach, how old the keys are, and who can read and reach the place your context is kept. It never prints a secret. Due every 14 days unless your rules say otherwise.
Writes: a dated report in `context/audits/`.
Starts: only when you call it.

**doc-audit** — the documentation check.
Call: `doc-audit [quick | full]`.
Does: checks that the state, the logs, the index and the documents still say what is true, and
that paths and links still lead somewhere. It fixes what is cheap and lists the rest.
Writes: a dated report in `context/audits/`, and the small fixes it names.
Starts: only when you call it.

**manual** — this manual.
Call: `manual [command]`.
Does: shows the version and the list of commands, or the page of one command.
Writes: nothing.
Starts: you, or the agent by itself.
