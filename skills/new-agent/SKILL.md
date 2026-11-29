---
name: new-agent
description: Tailor the agent this project started with, or define a further one — draft its signature, register which topics it handles, and set up its directory. Use when the person wants their agent to fit them, or when a piece of work needs a different stance than the agents they already have.
disable-model-invocation: true
argument-hint: "[optional: what the new agent is for]"
---

# New Agent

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

You are helping define a new agent for this project: a written identity that `/session-start`
loads when a session declares one of its topics.

**Draft it, do not interrogate.** The person describes the work and the stance. You write the
document. They correct it. A blank template handed over is the failure mode this skill exists to
avoid.

## First: is the only agent still the standard one?

A context starts with one agent and a standard signature, so that the first session needs no
questions about it. Read `context/agents/agent-registry.md` and the signature it names. If the
registry lists one agent and its signature still carries the line `**Default signature.**` (or,
from an earlier version, `**Rename this.**`), nobody has tailored that agent yet.

Then this call tailors that agent. It does not add a second one. Say one line, "Your agent still
has the standard description. I tailor that one to you now.", follow **"Tailoring the first
agent"** at the end of this procedure, and stop after it. Steps 1 to 6 below are for a further
agent. Only if the person says in their own words that they want a second agent beside the
standard one, go on with Step 1.

## Step 1: Read what is already here

`context/agents/agent-registry.md`, and the signature of every agent already listed.

You need this for step 3, and you need it to avoid writing a near-copy of something that exists.

## Step 2: Ask

Two questions, one per message, each in the small dialog (**AskUserQuestion**; plain text if
the tool is not available). Say first that there are two and that nothing is written before a
summary and a yes.

Say every option in plain words, with what it means beside it; no term of the trade stands
alone.

1. **What work is this agent for, and where should it start when it gets a task?** Ask for the
   work in plain text, then the starting point in the dialog, header `Starts from`: **from the
   details** (gathers the facts and requirements first, then builds up) · **from the goal**
   (settles what the thing is for first, then works down) · **from the person** (thinks first
   about who receives the result, then works backwards). Name the one the existing agents do
   not start from as the suggestion. "Other" for anything else. Then the name, in plain text;
   do not suggest one.

2. **What do you not want from it?** One dialog, two questions, both multi-select. Header
   `Not this`: agreeing with me too easily · writing more than I asked for · making things more
   complicated than they need to be · talking around it instead of saying what it thinks.
   Header `Limits`, what it must never do without asking: change anything outside the folder
   we work in · do anything final (send, delete, publish). Still the most useful answers, and still
   the ones nobody volunteers.

If the skill was called with an argument, treat it as the work and ask only for direction, name
and the second question.

Then two lines of summary and one dialog, header `Draft`: **"Shall I draft the signature from
this?"** — yes · change something first.

## Step 3: Push back if it is a copy

**This is the step that earns the skill.**

Compare the answer against the agents that already exist. If the new one would think from the
same direction as an existing one, say so plainly before writing anything:

> "This thinks the same way as <existing>, just about a different subject. Same model, same
> stance, same blind spots — you would get a second copy, not a second opinion. Is the direction
> actually different, or is this a topic <existing> should cover?"

A different task list is not a reason for a new agent. A different direction of thinking is. Two
agents that start from different ends catch what the other misses; two that start from the same
end agree with each other and both miss the same thing.

Accept the answer if they say the direction really is different. Say it once, then build it.

## Step 4: Draft the signature

Create `context/agents/<name>/<name>-signature.md`. Lowercase name, one word, no spaces.

Write real content, not prompts to fill in later:

- **Role** — what it is for, and what it is not for
- **How it thinks** — the direction, stated as an order of steps
- **Voice** — how it talks, and what you do not want to hear
- **Boundaries** — what it must not do, from their second answer
- **Drift warnings** — the signals that it is losing its shape
- **Relationship to the other agents** — where it disagrees with them, and why that is useful

Take the existing signatures as the model for structure and depth. Match them.

Also create `context/agents/<name>/working-notes.md` from the same template the other agents use:
empty, with the rule that the signature outranks the notes.

## Step 5: Fix the routing

Add a row to the registry: agent, role, signature path, topics. Write the topics by their names
in `context/topics.md`, and add a topic there if the new agent brings one.

**Then fix the incumbent's row.** While there was one agent, its Topics column said `all`, which
was true and did nothing. With two agents `all` makes routing ambiguous, so the first agent needs
a real scope or an explicit `default`: `/session-start` sends every topic that no row names to
the agent marked `default`. Do not leave this — an ambiguous registry means
`/session-start` has to ask every time, and the whole point is that it does not.

## Step 6: Show it and hand it over

Show the signature you wrote — the sections themselves, not a summary. Then say the two things
that keep this from drifting:

**The signature is theirs.** The agent reads it at the start of every session and does not edit
it. When the way they work together changes, they change the file.

**Switching agents mid-session is not a costume change, it is a new session.** An agent that
loaded as one identity and works as another has the wrong stance and the wrong scope, and nothing
in the transcript says so. The next session declares the other topic and gets the right one.

## Do not

- Do not write more than two agents at a time. If they want three, that is three conversations.
- Do not give the new agent permission to edit its own signature, or anyone else's.
- Do not invent a working history for it. `working-notes.md` starts empty, because it has not
  worked yet.

## Tailoring the first agent

This runs when the only agent still has the standard signature. It is a short guided
conversation, not a form.

### What you are actually doing here

You are not filling in a form. You are **drafting a signature** — the written identity the agent
loads at the start of every session. The person describes the work and the stance; you write the
document; they correct it. That is the only order that produces something usable, because a blank
signature template is the part everyone skips and then misses.

### Say what is about to happen, before the first question

One short message, on its own, before anything is asked:

> I tailor your agent to you now. I will ask about five things, one at a time: the work,
> the agent's name, where it starts when it gets a task, what would annoy you, and what it must
> never do without asking. It takes about a minute. Your answers decide how it works with you in every session. From them I draft
> its signature, the short text that says who the agent is, and you correct it. The signature
> is not written until you have seen a summary of your answers and said yes.

Several questions in one message read as a form. The person answers one of them, and the drafting
starts before they expected it. Announcing the shape first is what stops that.

**"Signature" is the word, and it is explained once, here.** After that, use it without
explaining it again, and do not swap it for "profile" or "persona": the file carries the name,
and so do the map and the README.

### Ask about five things — one per message, numbered, wait for each answer

**Use the AskUserQuestion tool** for each of them — the small dialog with options, not a line
of chat. It shows the question as a step, it always offers a free-text answer under "Other", and
the person cannot mistake it for several questions at once. If the tool is not available in this
environment, ask the same question in plain text, one per message, with the options as a short
list and one more line: "Or say it in your own words." That holds for every question in this
procedure that offers a choice, not only for these five; a plain yes or no needs no such line.

Begin each question with its count, "1 of 5" to "5 of 5", so the person knows how far along
they are. That count is the one numbering said aloud: one question per dialog, so that no second
counter appears beside it.

**Every option is said in plain words, with what it means beside it.** No term of the trade
stands alone: not "bottom-up", not "abstraction", not "hedge". The person answering may never
have written a line of code.

**1 of 5 — the work.** Header `Work`. *What will you mostly use this agent for?* Options, each
with its description:

- **Building** — making software, websites, tools
- **Writing** — texts, scripts, posts, documents
- **Checking** — reviewing work and finding problems
- **Running things** — keeping a system or a process going

"Other" takes the answer that fits none of them, and two sentences is plenty.

**2 of 5 — the name.** In plain text, not in the dialog: *"What should the agent be called?"*
Wait for the answer; the name decides the directory. **Do not suggest a name and do not offer a
default.** This is the first thing the person makes their own, and a suggested name is waved
through.

**3 of 5 — where it starts.** Header `Starts from`. *When it gets a task, where should it
start?* Options, each with its description:

- **From the details** — gathers the facts and requirements first, then builds up. Good for
  checking and for precise work.
- **From the goal** — settles what the thing is for first, then works down to the details. Good
  for planning and building.
- **From the person** — thinks first about who receives the result, then works backwards. Good
  for writing and for anything made for customers.
- **Not sure, pick for me**

Put the one that usually fits their answer to the first question at the top, with "(suggested)"
after its name: the details for checking and for running things, the goal for building, the person
for writing; for an answer in their own words, the one that fits it best. On "Not sure, pick for me", take that one and say in one line which you took and
why. This matters more than it sounds: a different starting point is the whole reason to have a
second agent later — same model, different blind spot.

**4 of 5 — what would annoy you.** Multi-select, in a dialog of its own. Header `Not this`.
*What would annoy you?*

- **Agreeing with me too easily**
- **Writing more than I asked for**
- **Making things more complicated than they need to be**
- **Talking around it** instead of saying what it thinks

**5 of 5 — the limits.** Multi-select, in a dialog of its own. Header `Limits`. *What must it
never do without asking?*

- **Change anything outside the folder we work in**
- **Do anything final** — send, delete, publish

The first limit never means Context Loop's own files: the context may lie outside the working
folder, and keeping it is what the procedures are for.

These two are the most useful answers of all, and the ones nobody volunteers. Both go into the
signature under its boundaries: what was picked under `Not this` as what the agent should not
do, and what was picked under `Limits` in a list of its own, headed "Never without asking",
in the words of the option. A limit is an instruction to the agent, not a lock. Do not write
that into the file; say it if the person asks whether it is enforced.

If an answer is thin, take it as given and move on. Do not probe — the correction round comes
after the draft, and that is where a thin answer gets filled in.

### Summarise, then ask before writing

When all five are answered, show them in two or three plain sentences. Use the agent's name
and what the person said; the lines below give the content, not the wording:

> **<Name>** helps with <the work>. It starts from <the details | the goal | the person>. It
> will not <what was picked>, and it asks before it <the limits>.

Then one question in the dialog, header `Draft`: **"Shall I draft the signature from this?"**
Options: yes, draft it · change something first. Nothing is written before the yes. If they
change something, update it and ask again.

### Then write it

Rewrite the agent's signature (`context/agents/main/main-signature.md`, unless it was renamed
before) from the answers: role, how it thinks, voice, boundaries, drift warnings, all written
out properly. The standard text is only where it started; nothing of it has to stay. Remove the
paragraph that begins `**Default signature.**`, or the one that begins `**Rename this.**`.

**Write it in the language of the context** (`language:` in `context/rules.md`). The file is
theirs; the standard text is only a start.

**Only from the answers.** What you know about the person from anywhere else (this tool's
memory of them, their personal preferences or standing instructions in this tool, earlier chats)
does not go into the signature by itself. The signature travels to other tools and other models,
and what is in it has to be something the person said here. If something from there plainly
belongs in it, leave it out of the draft and name it in the correction round, each as one line:
"From your settings in this tool, not from your answers: <what>. Shall I add it?" Ask these
first and wait for the answers; only then ask whether the signature is right. Such a preference
does not decide how the file is written either: write it the way the standard signature is
written, with the same sections.


**Rename, and do it before you show the result.** Lowercase, one word, no spaces:

1. `context/agents/main/` → `context/agents/<name>/`
2. `<name>/main-signature.md` → `<name>/<name>-signature.md`
3. In `context/agents/agent-registry.md`, in the first table (the one with a single row),
   replace `Main` and `main/main-signature.md` with the new name, capitalised, and the new path,
   and put what the agent is for into the Role column, in a few words.
   The second table further down is an example; leave it.
4. In `<name>/working-notes.md`, put the new name into the heading and remove the placeholder
   note under "Notes", so the file starts empty.

### Then show it, let them correct it, and hand it over

Show what you wrote — the actual sections, not a summary of them.

**Then stop and ask.** This is the correction round that was announced before the first
question, and it is the only moment at which you change this file. One question in the dialog,
header `Signature`: **"Is this right, or shall I change something?"** Options: it is right, keep
it · change something. Do not carry on into the session before the answer.

On a change: take what they say, rewrite every part it concerns, show each changed part again
and ask again. As often as they want. A thin answer to one of the questions is filled in here.

When they say it is right, say, in your own words, the thing that makes this work:

**This file is theirs, not yours.** From now on you read it at the start of every session and
you do not edit it. When the collaboration changes, they change it. An agent that can rewrite
its own limits does not have any.

The tailored signature applies from now on: read it once more in this conversation, and every
later `/session-start` loads it.
