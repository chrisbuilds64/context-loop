# Context Loop

**Your agent forgets. Your files don't.**

This folder carries your work from one agent session to the next. A session starts by reading
where the last one stopped, and ends by writing down what the next one needs — into plain files
that live here, with you.

This is the version for the **Claude apps** (Cowork and the other app surfaces). Nothing to
install, nothing to configure.

**A community project. Use it at your own responsibility.** We built Context Loop for our own
work and use it every day. It is free and comes without any warranty: read what it does before
you run it, and keep a backup of what matters to you. We keep improving it, and we are glad to
hear what you find.

---

## Set it up once

1. In the app, create a project and point it at **this folder**.
2. Open the project's **Instructions** and paste in the whole of `project-instructions.txt`.

That is the setup.

## Then, every session

Say **"start"** to begin and **"close"** to end. Say **"loop?"** to see every procedure and which
ones have run here before.

The first reads `context/` and tells you where the last session on your topic stopped. The last
writes the log, its line in the index, the decisions and the state. If you skip the close, the
next session has no handover to read — that is the surest way to break this.

### Prefer real commands?

Then take the plugin instead of this package: in the app, **Plugins → Add → Add marketplace**,
enter `chrisbuilds64/context-loop` and **Sync**; then search for **Context Loop** on the Plugins
page and select **Add**. You get `/session-start` and the other twelve as commands, in every
project, and the first run creates the `context/` folder for you.
This package exists for the case where you would rather not install anything at all.

## What is here

```
context/             the state: what is being worked on, what happened, what was decided
context/README.md    the map: every file, what it holds, what to edit to change behaviour
context/rules.md     how the loop behaves here — yours to change
loop/                the procedures the agent follows — read them, they are plain text
loop/scaffold/       the starting files, kept so an older project can be brought up to date
project-instructions.txt   the paragraph you paste into the project
example-session-log.md     what a good session log looks like
```

`loop/` holds thirteen procedures: `session-start`, `session-end`, `session-import` for a session written
as a file away from your context, `observe` for the thing you notice
mid-session, `todo`, `todo-add` and `todo-done` for the work list, `where` for which context
applies, `reclaim` for bringing in what a tool has remembered about you, `manual` for the list of
them, two audits to run every couple of weeks, and `new-agent`
for the day a piece of work needs a different stance.

## Working in a terminal as well?

There is a second version of this pack for **Claude Code**, where the same thirteen procedures are
installed as skills and a hook puts the state in front of the agent before the first word. Same
files, same `context/` folder — you can use both on the same project.

github.com/chrisbuilds64/context-loop

---

MIT licence. Do what you like with it.

## Where your context is kept

A plain folder on one computer is the default and needs nothing else. If you work from more
than one device, keep the folder in a **private** git repository: the start then pulls before it
reads and tells you what was added elsewhere, the close commits and pushes, and both check that
the repository cannot be read by anyone. A folder that a sync service keeps on several devices
works as well; the start names the copies the service leaves when two versions collided. A
session that ran where your context could not be reached is written as one file at its close and
brought in later with `session-import`. What is protected and what is not:
https://github.com/chrisbuilds64/context-loop/blob/main/SECURITY.md
