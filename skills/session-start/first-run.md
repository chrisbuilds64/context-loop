# Session Start: the first run

This file belongs to the `session-start` procedure and is read only when that procedure sends
you here: there is no context yet, Claude Code has not been asked whether it may reach a context
outside the working folder, or an earlier version left an agent that was never set up. Do the
part the procedure named, then go back to it, to its part "Before loading", and carry on with the cases that follow, from
there: a later case may apply as well. `scaffold/` and
"beside this file" mean the folder this file lies in. `context/` is the context the procedure
found, or the one created here.

What you say to the person is said in plain words, as in the procedure itself, and a command is
named the way it is called in the tool you run in.

## No context yet — ask where it should live, and create it

The procedure sends you here when its search found nothing: then ask, as below. Or when the
working folder holds a `context` folder that is empty, or the person asked for a context of its
own in this folder: then do not ask, and set it up there as described under "Only in this
folder".

This is the case when the loop arrives as a plugin: the procedures are installed, the files are
not. Do not improvise a structure — this skill ships one.

**One question, then work.** A first run asks one thing: where the context should live. It asks
nothing about the agent, the topic or the kind of work. The context starts with a standard
agent, and the person tailors it when they want to.

**Where you cannot read the home folder** (the Claude app), "nothing found" has a second
meaning: the person has a context, and its folder was not added to this chat. You cannot see
which it is. So there the answer **I already have a context** is the first option of the
question below, before every option that sets something up. It is an option of its own, never a
hint in the text of the question: a hint is skipped, people answer the options.

**First look at where you are, and at what you can reach.** Two things decide which answers you
can offer.

*The working folder.* Look at its path and list what is in it:

1. **No good as a place:** the system told you that no folder is connected; the path is a
   temporary or session directory that the environment made for this one chat (its name is an
   id, or it sits under a temp or sessions directory you were given, not one the person
   opened); or it is the home folder itself.
2. **An ordinary folder that holds nothing of the person's:** it is empty, or all it holds are
   hidden files and files the environment or a tool left there (`.DS_Store`, caches, an empty
   `outputs/`). A `.git` folder alone counts as nothing.
3. **A folder with the person's files** (documents, code, anything they put there): this is
   their project.

*The one place for everything.* It has to be a folder that is still there tomorrow and that you
can write to now:

- **You can create a folder in the person's home folder** (a terminal, an editor): the place is
  a folder named `ContextLoop` there. Name it by its full path.
- **You cannot** (the Claude app reaches only the folders that were added): the place has to be
  a connected folder named `ContextLoop`, or one the person names for it under "Other". **You
  never pick the folder they work in for it yourself,** also not when that folder is empty: a
  standard context inside a work folder is found only from there, and the person ends up with
  two. Only if the person says in their own words that this folder is meant for their context
  and for nothing else, take it. If no such folder is connected, the one place cannot be set
  up in this chat. Then "Only in this folder" is the answer you recommend: it works right away.
  **A recommended answer never ends the procedure.** "Set up in two steps" stays on offer for
  the person who wants the one place first.

**Then ask, before creating anything**, once, with the AskUserQuestion tool where it exists,
header `Context`; without the tool, ask the same in plain text. Say first, in one sentence, what
this is about: "Context Loop keeps what it knows in a folder of plain files: where your work
stands, what each session did, what you decided. Where should that live?" Ask it in the
language the person writes to you in. Name folders by their
names; if a name is only an id, say "a temporary workspace".

Offer what can be done, in this order:

- **In one place, for everything** — when the place can be set up now. Put "(recommended)"
  after it.
  - *In the home folder:* "A folder named ContextLoop in your home folder: <full path>. Every
    session finds it there, whichever folder you work in."
  - *A connected folder, in the app:* "Your context lives in the folder <name>. Add that folder
    to every project or chat you work in, and the sessions there use it."
- **Only in this folder** — when the working folder is the person's (case 2 or 3) and is not
  already the one place. "A `context` folder inside <name>. It applies only when you work in
  this folder and stays separate from everything else. The choice for a client's project."
  When the one place cannot be set up in this chat, this option carries "(recommended)" and
  reads: "A `context` folder inside <name>. It works right away. It applies when you work in
  this folder; `/where` shows that and changes it later."
- **In one place, for everything — set up in two steps** — only when the one place cannot be
  set up in this chat. It comes after "Only in this folder" and is not recommended: "It needs a
  folder of its own, named ContextLoop. Nothing is created now; I tell you the two steps."
- **I already have a context** — "It lies in a folder from earlier work with Context Loop.
  Nothing new is created: you name the folder, or you add it to this chat first." Where you
  cannot read the home folder, it is the first option, always. Where you can, it comes here,
  and it is not offered when no folder of the person's can be reached at all.
- **No folder of the person's at all** (case 1, and no place can be reached): say that first,
  "No folder of yours is connected to this chat. I am working in a temporary workspace, and
  what I write here will not be there in your next chat.", and offer **I add a folder first**
  ("Nothing is created.") and **Set it up here anyway** ("Knowing it will not carry over.").

"Other" is where they name a different place for the one place. Take it if you can reach it.

**What each answer does:**

- **In one place, for everything.** Where you cannot create a folder in the home folder, check
  once more that the place is not the folder being worked in, unless the person named that
  folder for it themselves; if it is, treat the answer as "set up in two steps". Create the
  folder if it is not there. Create the state in
  it, as below. In its `context/rules.md`, add the line `default-context: yes` under Settings,
  below the other settings. If you can write to the home folder, create
  `.context-loop/contexts.md` there, with a first line that says what the file is ("Context
  Loop: where your contexts are. One line each; `default` marks the one that applies when a
  folder has none of its own.") and the line `main | <full path of the place> | default`. Say the line that it is set up (below),
  and at the very end of this part, in Claude Code, do "Claude Code: let it reach the context"
  below.
- **Only in this folder.** Create the state in the working folder, as below. Write nothing
  anywhere else.
- **I already have a context.** Create nothing. Ask in plain text: "Which folder is it in?" The
  folder has to be one you can reach, and it has to hold a `context` folder; in the Claude app
  it has to be added to the project or the chat. If it does not hold one, say so and ask again;
  if they have none after all, ask the first question again. **If the folder is not connected
  to this chat** (the Claude app reaches only what was added), say how: "Add the folder that
  holds your context to this chat (in the Claude app: + → Add folder; it is usually named
  ContextLoop). If your computer is not at hand and your context is kept in a git repository,
  attach that repository to this chat instead: name it, and I attach it where this chat can.
  Then send `/session-start` again. I have created nothing." **The whole procedure ends
  there:** create nothing, ask nothing further, start no session. When the folder holds a
  `context` folder: in its
  `context/rules.md`, add the line `default-context: yes` under Settings, below the other
  settings; if you can write to the home folder, create `.context-loop/contexts.md` as
  described above, with the line `<name of the folder> | <its full path> | default`. Say one
  line: "<full path> is your standard context now. Nothing was created." Then, in Claude Code,
  do "Claude Code: let it reach the context" below, and carry on with the steps that follow in
  that context. Its agent, its topics and its sessions are already there.
- **Set up in two steps,** or **I add a folder first.** **The whole procedure ends here.**
  Create nothing, run none of the steps that follow, and do not start a session. Tell the person
  three things, briefly: that nothing was created; the two steps ("1. Make a folder named
  ContextLoop on your computer. 2. Add that folder to this project, or to this chat, beside
  the folder you work in."); and that they then run `/session-start` again.
- **Set it up here anyway.** Create the state where you are.
- **Anything else** (they ask what this means): explain in one or two plain sentences and ask
  again. You cannot move to another folder yourself.

**Never over a context that is there.** If the place an answer names already holds a `context`
folder with files in it, create nothing and copy nothing over it. Say one line, "<place> already
holds a context. I use that one; nothing was created.", and treat the answer as "I already have
a context" for that folder.

**Creating the state.** The starting files are in `scaffold/`, in this skill's own directory,
beside this file. Copy that folder into the chosen place as `context/` (into the empty `context`
folder if `/where` made one), and set the date at the top of `context/PROJECT-STATE.md` to
today.

**Write first, explain after.** Once the place is settled, do not announce the copy and do not go
looking elsewhere for it: a first run that talks for five minutes without a file appearing looks
broken, and it was — an earlier version of this step sent the agent hunting for a folder outside
its reach.

If `scaffold/` is genuinely not readable from where you are, do not search for it. Write the
files yourself, short, each with a heading that says what it is for: `rules.md` (how the loop
behaves here: audit interval 14 days, what a session log and the project state contain, the
working rules, and two empty lists for the project's own steps at start and end), `README.md`
(the map: which file holds what), `PROJECT-STATE.md` (a Focus
line and an empty list of open items), `session-active.md` (a three-column table: topic, started,
slug), `decisions.md` (append-only, newest at the bottom), `key-inventory.md` (secrets by name,
never by value), `agents/agent-registry.md` (one row per agent: name, topics, signature path),
`agents/main/main-signature.md` (the standard signature, carrying the line
`**Default signature.**`: what the agent is for, how it works, what it does not do and what it
never does without asking),
`agents/main/working-notes.md` (empty, self-maintained), `session-index.md` (one line per
session: time, topics, log file, summary, keywords), `topics.md` (a table: topic, also called,
first used), and the folders `session-logs/`, `audits/` and `observations/`. The work list
(`todo.json`, its schema and `scripts/`) cannot be written from memory; leave it out and say that
the work list is off until Context Loop is installed with its files.

Then say one line: "Context Loop is set up in <the place, as a full path>: a `context` folder
with the starting files." In the Claude app, name the folder by its name; the path there is the
app's own and means nothing to the person. What you add depends on the answer:

- For the one place, where you can reach the home folder: "It is your standard context: a
  session in any folder uses it."
- For the one place, where you cannot, as in the Claude app: "It is your standard context: add
  this folder to any project or chat, and the sessions there use it."
- For "Only in this folder": "It applies when you work in this folder. It is not your standard
  context."

Then, in this order: the part "The language of the context", the part "The standard agent",
and, where an answer above said so, "Claude Code: let it reach the context". Then go back to the
procedure.

## The language of the context

**Then bring the rest into that language.** The language the person writes to you in is the
language of this context. If it is not English, say one line before you begin, in their
language: "I am putting your files into <language>. That takes a moment longer than a start in
English, and it happens only this once." Then:

1. In `context/rules.md`, set the `language:` line under Settings to its code (`de`, `fr`, `ja` …).
2. Translate `context/rules.md`, `context/README.md`, `context/facts.md` and
   `context/pointer.md` into that language, in place. Translate
   the text and the headings, and inside the template blocks the section names, the labels and
   the placeholders. Keep every section; change no rule while translating it. These stay exactly
   as they are:
   - the names of the settings (`rules-version`, `language`, `audit-interval-days`,
     `done-sessions-kept`, `push-at-close`, `decisions-written`, `update-check`, `default-context`) and the values `when-made` and
     `at-close`;
   - the six field names in the head of a session log (`Date`, `Closed`, `Agent`, `Topics`,
     `Summary`, `Keywords`);
   - the marker `(none yet)`, wherever it stands, and the placeholder `<context>` in the pointer;
   - in `context/handover.md`, which you translate as well: the heading of a section,
     `## <topic> — started <YYYY-MM-DD HH:MM>`, and the label `**Updated:**`;
   - file and folder names, command names, and code in single backticks;
   - the names of parts of files that are not translated: "Working on now", "Next", "Done",
     "Blocked", "Debt" and "Focus" in the project state, "Also called" in the list of topics.
3. Fill `context/PROJECT-STATE.md` in that language from now on.

Translate the standard signature, `context/agents/main/main-signature.md`, as well; its line
`**Default signature.**` stays exactly as it is.

Do this quietly, as part of the same step. One line afterwards is enough: the rules and the map
are now in their language, and where to find them.

## The standard agent

A new context starts with one agent, `main`, and a signature that is ready to use: it says what
the agent is for, how it works, what it does not do and what it never does without asking. It
carries the line `**Default signature.**`, which says that nobody has tailored it yet.

**Do not ask anything about the agent in a first run.** No name, no kind of work, no questions
about style. Say one line, after the line that the context is set up:

> Your agent starts with a standard description. `/new-agent` tailors it to you in about a
> minute, whenever you like.

Leave the **Focus** line in `context/PROJECT-STATE.md` as the starting files have it; the first
close fills it from what the session did. Say nothing in a first run about the pointer for
`CLAUDE.md` and `AGENTS.md` and nothing about `/reclaim`: the first `/session-end` offers the
pointer.

## An agent that was never set up

The procedure sends you here when `context/agents/main/main-signature.md` still contains the
line `**Rename this.**`. An earlier version of Context Loop created this context and its
questions about the agent were never answered; the file holds prompts, not a signature.

Copy `scaffold/agents/main/main-signature.md`, beside this file, over it, translated if the
language of the context is not English. If the file holds text the person plainly wrote
themselves, leave the file as it is. Do not ask. Say one line: "Your agent now has a standard
description. `/new-agent` tailors it to you in about a minute, whenever you like." Then go back
to the procedure.

A rules file from an earlier version may say that the very first start asks a few questions to
draft the agent's signature. That sentence describes the earlier first run; nothing is asked.

## Claude Code: let it reach the context

**Only if you are Claude Code** (in a terminal or an editor), and only if the context lies
outside the working folder. Claude Code asks before each file it touches outside the working
folder, unless that folder is allowed in the person's settings. A plugin cannot set that; the
person can, and you can do it for them after a yes.

1. Read `.claude/settings.json` in the home folder. If the list
   `permissions.additionalDirectories` holds the place of the context already, there is nothing
   to ask: add the line of point 5 and say nothing.
2. If the list in `.context-loop/contexts.md` carries the line `access-asked: yes`, the person
   was asked before: say nothing.
3. Otherwise ask once, header `Access`:

   > "Your context is in <place>, outside the folder you are working in. Claude Code asks you
   > before each file it reads or writes there, unless that folder is allowed in your settings.
   > Shall I allow it? I would add this one entry to <full path of settings.json>:
   > `"additionalDirectories": ["<place>"]` under `"permissions"`. Nothing else in the file
   > changes."

   Options: **Yes, add it** · **No, leave my settings alone** ("I show you the entry, and you
   can add it yourself whenever you like."). On no, change nothing and say: "Nothing changed.
   The entry, if you want it later: `"additionalDirectories": ["<place>"]` under
   `"permissions"` in <full path of settings.json>."
4. On yes: read the file again, add the place to `permissions.additionalDirectories` as a full
   path (no `~`), and keep every other key as it is. If the file or the keys do not exist yet,
   create them. Claude Code shows its own prompt for this file; that is expected. If the write
   is refused, do not try another way: show the entry and say where it goes. Then say one line:
   "Added. It applies from your next session at the latest."
5. Either way, add the line `access-asked: yes` at the bottom of `.context-loop/contexts.md`, so
   no later session asks again.

In every other tool, skip this part without a word.
