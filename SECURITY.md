# Security

Context Loop is a community project. It is free, it comes without any warranty, and you use it
at your own responsibility. This page says plainly what it protects, what it does not, and how
to tell us about a problem.

## What a context is, seen from here

A `context` folder holds what you would not publish: your decisions, the state of your work,
session logs, notes about how you work. It is also what steers the agent: the rules file and
the signatures are read at every start and followed. Whoever can read the folder knows your
work. Whoever can write into it can try to steer your agent.

## What Context Loop does about it

| Risk | What is done | How firmly |
|---|---|---|
| The repository your context lies in is public by mistake | The start, the close and the security audit ask the host whether anyone can read it without a login. The start says so, the close does not push to it, the audit reports a failure | Checked by a command. Where the host cannot be asked, the audit says "not checked" and never "passed" |
| Somebody or something has access you do not know of | The security audit lists collaborators and deploy keys of a GitHub repository and asks you to account for each; for apps, tokens and for a plain or synced folder it asks you and records your answers | A review with you, every audit. It finds what is listed, not what is hidden |
| Your rules file or a signature is changed without you noticing | With git, the start names the change with author and date. Without git, each device keeps a checksum outside the context and the start says that something changed | Checked by a command at every start on a device that can keep the note. Not in the Claude app or a chat in the cloud |
| A line in a log, a note or an imported file tells the agent to do something | Only the rules file and the signatures count as instructions. Everything else is read as data; the start names a sentence that reads like an order and does not follow it. `/session-import` shows such a sentence before anything is written | Instructed, not enforced. It lowers the risk; a model can still be talked into things |
| A key or a password ends up in the context | The security audit scans the context folder, also outside the working folder and without git, and reports file and line, never the value | Checked by a command, when the audit runs |
| The agent deletes your context | A hook refuses a shell command that would delete the `context` folder or something in it | Enforced in Claude Code and Codex. Instructed only elsewhere |

## What it does not protect

- **Nothing is encrypted.** Your context is plain text in the folder, on every device that
  holds it, at the sync service or git host you chose, and in every backup.
- **Git forgets nothing.** What was committed once is in the history, also after you deleted
  it. A secret that landed there has to be rotated; removing the line is not enough.
- **Your model provider sees what is loaded.** Everything the agent reads goes to the service
  that runs the model. No setting of Context Loop changes that.
- **A session that is already compromised.** If the agent has been steered by something it
  read, in your context or anywhere else, it can do whatever your tool allows it to do.
- **Your own computer and your accounts.** Somebody with your login, your unlocked notebook or
  a token of yours has what you have.
- **The package itself.** The procedures are instructions with access to a shell, and the two
  hooks are shell scripts. Read them; they are short. Update only from the repository you
  installed from, and read the changelog first.
- **Private is not the same as safe.** A private repository is readable by everyone and
  everything that has access to it. That is why the audit asks who that is.

## What you can do

- Keep your context in a private repository or in a folder nobody else can reach.
- Give each tool a token of its own, limited to that one repository, with an expiry date, and
  read-only where the tool only reads. List every token by name in `context/key-inventory.md`.
- Run `/security-audit` on its interval, and after you connected a new tool or device.
- Keep out of the context what an agent should never see. A project that must stay apart gets
  a context of its own (`/where own`).
- Keep a backup.

## Reporting a problem

If you find a way in which Context Loop exposes or damages a context, open an issue at
https://github.com/chrisbuilds64/context-loop/issues. Describe what you did and what happened,
and leave out anything from your own context. If the problem should not be public before it is
fixed, say only that you found a security problem and ask how to send the details; we answer
there.
