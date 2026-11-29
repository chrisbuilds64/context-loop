---
name: reclaim
description: Brings what an AI tool has kept about the person and the project for itself (its memory, its instruction file) into the context, entry by entry and after a yes, and leaves a pointer behind. Use when the person wants to see what a tool remembers about them, wants it in their own files, or switches tools.
disable-model-invocation: true
argument-hint: "[nothing for everything this tool holds · \"show\" to only list it · a file or folder to take in]"
---

# Reclaim

Most tools keep something about the person by now: a memory the tool writes by itself, an
instruction file that grew over months. It works, and nobody quite knows what is in it. It
belongs to one tool, and the next tool starts without it.

This procedure makes it visible and brings it home. It shows what the tool has kept, proposes
for each entry where it belongs in the context, moves it after a yes, and leaves in its place a
pointer that says where the context is. After that, every tool reads the same.

**Where the context is.** Every path here that begins with `context/` lies in the context of
this session, and that folder is not always in the working folder. If `/session-start` ran in
this conversation, it is the place found there, until `/session-end`. If `/where` switched to a
context in this conversation, it is that one. Otherwise look, in this order: a `context` folder
in the working folder; the place on the line marked `default` in the file
`.context-loop/contexts.md` in the person's home folder; another folder connected to this
session whose `context/rules.md` says `default-context: yes`. Read `context/…` as a path inside
that place, in commands as well. If there is none, say in one line that there is no context yet
and that `/session-start` sets one up, and stop.

**The rules of this project are in `context/rules.md`.** If you have not read that file in this
session, read it now. Where it says something different from this procedure, the rules win.
Its `language:` setting is the language you speak and write in.

**Say everything in plain words.** "What this tool has kept about you", not "the memory store";
"your own files", not "the context directory". Name a command the way it is called in the tool
you run in: `/context-loop:reclaim` in Claude Code, `/reclaim` in the Claude app and in
OpenCode, `$reclaim` in Codex. If you cannot reach the person's home folder, you are in the
Claude app.

**Three things this procedure never does.**

- It never deletes anything in a tool's memory or instruction file before the person has said
  yes to exactly that, at the end (Step 6). Moving comes first, emptying is a separate question.
- It never copies the value of a key, a password or a token, and never shows it. If an entry
  holds one, say so and leave the whole entry where it is, also in Step 6. In the list of
  Step 4 it stands under "not moved", with the offer to note the key's name and where it is
  kept in `context/key-inventory.md`; what is not known about it there reads "not on record".
- It never edits the agent's signature. An entry about who the agent should be is named, and
  the person changes the signature themselves.

It needs no open session and can run at any time. It does not need to run more than once per
tool, and running it again is harmless: what is already in the context is recognised and not
added twice.

## Step 1: Say what is about to happen

One short message before anything is read:

> I look at what this tool has kept about you and your project for itself, and show it to you.
> Then I propose, entry by entry, where it belongs in your own files. Nothing is moved before
> you say yes, a copy of the way it was is kept, and nothing is deleted in the tool unless you
> say so at the end.

## Step 2: Collect what the tool holds

Read, do not change. Which places there are depends on the tool you run in. Look only at the
tool you are; another tool's places are reclaimed from inside that tool, or by naming the file
as the argument.

**Claude Code** (a terminal or an editor):

- The memory of this project: a folder `memory` under `.claude/projects/<name>/` in the
  person's home folder, where `<name>` is the full path of the working folder with every slash
  written as a dash. List `.claude/projects/` and take the one that matches; if two could be
  it, ask. In it, `MEMORY.md` is the index and the other files are the entries.
- The instruction files: `CLAUDE.md` in the working folder, `CLAUDE.local.md` beside it,
  `.claude/CLAUDE.md` in the working folder, and `.claude/CLAUDE.md` in the home folder, which
  applies to every project.

**Codex:**

- The folder `memories` in Codex's own folder in the home folder (`.codex/memories/`), if it
  holds anything.
- The instruction files: `AGENTS.md` in the working folder and `AGENTS.md` in Codex's own
  folder, which applies to every project.

**The Claude app, the ChatGPT app, and any tool whose memory you cannot read as files:**

- You cannot open what the app remembers. Say so, and ask for it: "I cannot read what this app
  has remembered about you. Open its memory in the app's settings and paste the text here, or
  ask in a new chat 'What do you remember about me?' and paste the answer. If the app has none,
  say so." Do not name a path through the app's menus that you have not seen.
- The project instructions: ask the person to paste them, if the project has any beyond the
  paragraph that points to Context Loop.

**In every tool, also:**

- What you can already see in this conversation that came from the tool and not from the
  person or the context: a memory the tool put in front of you, preferences, standing
  instructions. List it as a source. You may be the only one who can show it to them.
- `OpenCode` and other tools that read `AGENTS.md`: that file, in the working folder.
- A file or folder named as the argument: read that, in place of the search above.
- In the context itself: lines under "About this project" in `context/rules.md`, if
  `context/facts.md` exists. They are facts in the old place.

An instruction file that holds only the pointer to Context Loop is not a source; skip it
without a word. A file made by the person for the tool's mechanics (which commands are
allowed, which servers are connected) is not memory; leave it alone.

**If there is nothing,** say so in one line, "This tool has kept nothing about you that I can
find.", and go to Step 6 for the pointer alone.

## Step 3: Show it

This is the step that matters even if nothing is moved afterwards. Show what was found, as it
is: per place, where it lies (a full path, or "pasted by you"), how many entries, and each
entry in one line, in its own words, shortened if it is long. No sorting yet, no judgement.

Then one line: "That is what this tool has kept. Next I propose where each entry belongs."

With the argument `show`, stop here. Say: "Nothing was changed. `/reclaim` without `show`
brings it into your files."

## Step 4: Propose where each entry belongs

One entry goes to one place. Decide which:

| It is | It goes to |
|---|---|
| a fact about the project: what it is, its systems, where things are, who is involved, what a term means | `context/facts.md`, "About this project" |
| a fact about the person: their role, their background, how they like to work, what they prefer | `context/facts.md`, "About me" |
| a standing rule: how every case of a kind is handled | `context/rules.md`, "Principles" |
| the person's conventions as a block: build commands, naming, a style guide | `context/rules.md`, "Your own rules", as the block it is |
| something about how the agent and the person work together: a correction, a thing that went wrong, a habit to keep | the agent's `working-notes.md` in `context/agents/<agent>/` |
| a choice that was made once, about one thing | `context/decisions.md`, as an entry |
| something still to do | the work list, or a line under "Next" in `context/PROJECT-STATE.md` where there is no list |
| about who the agent is or should be | nowhere by this procedure: name it, the signature is the person's to change |
| a pointer to a place outside (a link, a dashboard, a folder) | `context/facts.md`, "About this project" |
| already in the context, out of date, or true only for one finished task | nowhere: propose to leave it behind, and say why |

If you cannot tell a fact from a rule, it is a fact. If an entry holds two things, split it.
Check each entry against what the context already says: if `facts.md`, `rules.md` or
`decisions.md` already holds it, it is "already there"; if they say the opposite, show both
and ask which holds.

Show the proposal as a numbered list, one line per entry: the entry, an arrow, the place.
Group it by place. Then ask once, with the dialog where there is one, header `Reclaim`:
"Shall I move them like this?"

- **Yes, as proposed**
- **Go through them one by one**
- **Change some** — "You name the numbers and where they go, or which to leave."

More than thirty entries: show the groups with their counts first, and offer to go through one
group at a time.

Nothing is written before this answer.

## Step 5: Keep a copy, then move

**First the copy.** Before anything in the context changes, copy every source file as it is
into `context/reclaimed/<YYYY-MM-DD>_<tool>/` (the tool's name in small letters with hyphens:
`2026-03-14_claude-code`), with its name, and put what was pasted into a
file `pasted.md` there. Add a file `README.md` in that folder: the date, the tool, where each
file came from as a full path. This is the way back; say in one line where it is. A file that
holds the value of a key is not copied: note in the `README.md` that it was left out and why.

**Then move, entry by entry.** Read each target file right before you write to it, and add
only; change nothing that is there. The one exception is a placeholder: the first real line
takes the place of `(none yet)`, and the first real note takes the place of a note that only
says what the file is for.

- **The words stay the person's.** An entry moves as it is written. Shorten only what would
  not fit a line, and never change what it says. Do not improve it.
- **Facts and rules** are lines of the form the file uses, at the bottom of their section, with
  today's date and where they came from:
  `- <YYYY-MM-DD> — <the entry> (reclaimed from <tool>)`. In a standard context, a line that
  holds for one topic only begins with that topic in square brackets after the date.
- **Working notes** take the form the file uses, with the entry in its own words as the body.
  They keep the date of their occasion if the entry names one; otherwise today's, with
  "(reclaimed from <tool>; occasion not on record)". Add no conclusion the entry does not draw.
- **A block for "Your own rules"** moves whole, also when a sentence in it would be a rule by
  itself. Its headings go one level below the section's, and one line under it says where it
  came from: `*Reclaimed from <tool>, <YYYY-MM-DD>.*`
- **Decisions** are entries in the form `context/decisions.md` uses. The date is the one the
  entry names, otherwise today's. `**Why:**` only if the entry gives a reason. The topic in
  square brackets is one from `context/topics.md` if one plainly fits; otherwise the bracket is
  left out. The last line is `**Log:** (reclaimed from <tool>, <YYYY-MM-DD>)`.
- **Something to do** goes on the work list through `todo-add`, after the yes that was given
  for the list above.
- **Lines from "About this project" in `rules.md`** move to `context/facts.md` word for word,
  with their own dates; in `rules.md` the section then says that the facts are in `facts.md`.

If `context/facts.md` does not exist yet, create it from `scaffold/facts.md` beside the
`session-start` procedure; if that is not there, write it with the two sections "About this
project" and "About me".

## Step 6: The pointer, and what happens to the old place

What was moved now exists twice: in the context and in the tool. As long as both stand, the
tool keeps reading its own copy, and the two drift apart. So ask, as a question of its own,
header `Old place`:

> "Everything is in your files now, and the copy of the way it was is in <the folder>. Shall I
> replace what the tool kept with a short pointer to your context? Then this tool reads your
> files like every other."

- **Yes, leave only the pointer** — "I show you the pointer first."
- **No, leave the tool as it is** — "Nothing changes there. Your files hold everything now;
  the tool keeps its own copy as well."

On **no**, change nothing in the tool and go to Step 7.

On **yes**: take the pointer from `context/pointer.md` (the text between its two lines); if
that file is not there, from `scaffold/pointer.md` beside the `session-start` procedure. Put
the context in for `<context>`: the full path of the `context` folder, or, when the file lies
in the same folder as the context, just `context/`. Show it; the yes that was just given
covers the writing, do not ask a second time. Then:

- **An instruction file** (`CLAUDE.md`, `AGENTS.md`): its content becomes the pointer. What is
  truly specific to the tool and cannot live anywhere else stays below it, under a heading
  "Only for this tool". If `CLAUDE.md` and `AGENTS.md` both exist in the folder, both get the
  same text. A file that applies to every project (in the home folder) is changed only if the
  context is the person's standard context; otherwise leave it and say so.
- **Claude Code's memory:** `MEMORY.md` becomes the pointer, with one line added: "Nothing is
  stored here. If something should be remembered, propose the line for the context." The
  entry files that were moved are removed; the copy from Step 5 holds them. An entry that was
  left behind in Step 4 stays, unless the person said to drop it.
- **Codex's memory folder:** the same, where it holds files.
- **An app whose memory you cannot write:** you cannot do it for them. Give them the pointer
  as text and say: "Paste this into the project's instructions in the app. What the app has
  remembered about you, you delete in its settings yourself; I cannot reach it."
- **If the tool refuses a write** outside the working folder, do not try another way. Show the
  pointer and say which file it goes into.

## Step 7: Say what was done

Short, as a list: how many entries went where; what was left behind and why, in a line; where
the copy is; whether the tool now holds the pointer or its own copy. If an entry with the value
of a key is still in the tool's memory, say so as a line of its own: where it lies, that a key
does not belong in a memory, and that moving it to where they keep keys and removing the entry
is theirs to do. Then one line: "From the
next `/session-start` on, every session reads this, in any tool."

If a session is open in this conversation, `/session-end` will name this in its log; do not
write a log here. If the folder of the context is a git repository, do not commit: the close
does that, or the person.

## What this procedure is not

- **It does not empty a tool for good.** A tool goes on writing its memory. The pointer asks
  it not to, and an agent that follows it proposes a line for the context instead; nothing
  enforces that. Running `/reclaim` again later brings home what has gathered since.
- **It does not judge what the tool kept.** It shows it and sorts it. Whether an entry is still
  true is the person's call.
- **It cannot read every tool.** Where a memory is not a file, the person pastes it. What they
  do not paste stays where it is.
