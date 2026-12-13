# Compatibility

Where Context Loop runs, and what is different in each place.

**Context Loop is built without a tool in mind: plain files and plain text procedures.** It
has been run in Claude (Anthropic), ChatGPT/Codex (OpenAI) and OpenCode. Whatever goes into the
package is built and checked for Claude and Codex, and where the handling differs, the
difference is listed here; OpenCode works and does not carry that promise. A tool that is not
listed is untested, not excluded: one that reads `AGENTS.md` can use the procedures as files. When a platform is added, this list grows by a column.

The loop itself is the same everywhere: the `context` folder has the identical shape, and the
procedures are the same text. One project can be worked on from any of them.

**How to read a cell.** A cell says what happens there. Where it says *not run*, nobody has
tried it yet; that is not the same as "does not work". A row is here because somebody ran it,
not because it should work. The dated runs are in the [README](README.md#install), under the
install instructions.

## The platforms

| | Claude Code | Claude apps (Cowork) | Codex | ChatGPT app | OpenCode |
|---|---|---|---|---|---|
| **Vendor** | Anthropic | Anthropic | OpenAI | OpenAI | open source |
| **Officially supported** | yes | yes | yes | yes, *not run yet* | listed, works |
| **Where the pointer to your context goes** | `CLAUDE.md` | the project's instructions | `AGENTS.md` | the project's instructions, *not run* | `AGENTS.md` |
| **How it is installed** | plugin, or files under `.claude/` | plugin on your account | plugin, or files with `AGENTS.md` | *not run* | files under `.opencode/` |
| **Model** | Claude | Claude | OpenAI models | OpenAI models | whatever you point it at; needs a 32k context and reliable tool calling |

## What differs

| | Claude Code | Claude apps (Cowork) | Codex | OpenCode |
|---|---|---|---|---|
| **How you call a procedure** | `/context-loop:session-start`, with the plugin's name in front | `/session-start` | `$session-start`. Type `$` and they are listed as `context-loop:session-start`. A slash does not find them | `/session-start` |
| **The first run** (1.9.0: one question, where the context lives; a standard agent, no questions about it) | *Run with fresh agents, not with a person* | *Not run* | *Not run* | *Not run* |
| **Questions with options** | a small dialog | a small dialog | plain text, one question at a time | plain text |
| **Finding your context** | the working folder, then the list in your home folder (`.context-loop/contexts.md`) | the folders added to the chat; the standard context is found by its mark, so its folder has to be added | as Claude Code | as Claude Code |
| **State before the first word** (open sessions, uncommitted work, a due audit) | the session-start hook reports it | no hook; `/session-start` works it out from the files | the same hook, once you have trusted the plugin's hooks (see below); otherwise `$session-start` works it out | the `/session-start` command embeds the report, in the terminal interface, not in `opencode run` |
| **A close is checked by a program** (1.9.0: `check_close.py`) | runs where Python does. *Run on 2026-12-13 with fresh agents in four scratch projects, with and without git; not with a person* | runs where the chat has a shell with Python; otherwise the agent checks by reading and says so. *Not run* | as Claude Code. *Not run* | as Claude Code. *Not run* |
| **The handover is kept while the session runs** (1.9.0: `context/handover.md`) | instructed, not enforced. *Run on 2026-12-13 with a fresh agent: a session left open kept its section, and the next start wrote the log from it* | as Claude Code. *Not run* | as Claude Code. *Not run* | as Claude Code. *Not run* |
| **The handover across a shortened conversation** (1.9.0: `hooks/handover-reminder.sh`) | a hook tells the summary what to keep and reminds the agent afterwards. *Script run by hand on 2026-12-13; a real shortening not run* | no hook; the instruction alone | the reminder after the shortening, once you have trusted the plugin's hooks; Codex ignores what a hook says before it. *Not run* | no hook; the instruction alone |
| **The agent cannot delete your context** | enforced by the delete guard | instructed only | enforced by the same guard, once you have trusted the plugin's hooks (see below) | instructed only |
| **The newest state at the start, and what is new since you last worked on this device** | pulls where the context is a git repository with a remote; names the sessions added since. *Run on 2026-11-29: a session closed on a phone was pulled and named at the next start* | a local folder: no pull seen; a session in the cloud clones the repository and has the newest state, without the note of what is new | as Claude Code. Codex keeps the shell offline unless you give it network access. Without it the start says that it could not check, compares with the state on this computer and carries on. *Run on 2026-11-29 without network access; not run with it* | as Claude Code. *Not run* |
| **git at the close** | commits and pushes where there is a remote, unless `push-at-close` says no; never to a repository anyone can read | a local folder: often no repository, the close says so once. A chat in the cloud with the repository attached: commits and pushes. *Run on 2026-11-29 with 1.6.0* | commits. Without network access, or where Codex's own check of what leaves your computer refuses it, the push does not happen: the commit stays local and the close says so. Run `git push` yourself, or close a session in another tool, which pushes it along. *Run on 2026-11-29 without network access* | as Claude Code |
| **Is the repository of the context private?** | asked of the host at start and close, one request without a login. *Run with fresh agents, not with a person* | as Claude Code where the chat has a shell and a network. *Not run* | as Claude Code; the request may be refused where Codex keeps the shell offline, then it counts as not checked. *Run on 2026-11-29 without network access: not checked, and the start said so* | as Claude Code. *Not run* |
| **`session-import`** | reads the file you name. *Run with fresh agents, not with a person* | reads a file in an added folder, or text you paste. *Not run* | as Claude Code. *Not run* | as Claude Code. *Not run* |
| **`reclaim`: reading what the tool has kept about you** | reads the project's memory folder and `CLAUDE.md` directly. *The procedure itself is not run yet; the same move was done by hand on our own memory* | cannot read the app's memory: you paste it, or ask the app what it remembers. *Not run* | reads `AGENTS.md` and Codex's `memories` folder, where it holds files. *Not run; that folder was empty on our machine* | reads `AGENTS.md`. *Not run* |
| **`reclaim`: leaving the pointer** | writes it into `CLAUDE.md`, `AGENTS.md` and the memory index, after a yes | gives you the text to paste into the project's instructions; what the app remembers you delete there yourself | writes it into `AGENTS.md`, after a yes | writes it into `AGENTS.md`, after a yes |
| **Getting a new version** | `/plugin marketplace update chrisbuilds64`, then a new session | Plugins → the marketplace → Check for updates, then a new chat | `codex plugin marketplace upgrade`, then `codex plugin add context-loop@chrisbuilds64` | download the package again |

## The hooks, platform by platform

The package ships three shell scripts as hooks: one reports the state at the start, one refuses
a shell command that would delete the context, and one, new in 1.9.0, reminds the agent of its
handover when a long conversation is shortened. The README says what each does.

- **Claude Code.** All three run as soon as the plugin is installed. The first two were run on
  macOS; the third was run by hand, a real shortening was not.
- **Codex.** Codex reads the same hook file and runs the same scripts, but only after you
  have trusted them: it does not run a plugin's hooks unreviewed. Run on 2026-11-29 with Codex
  0.171 on macOS, in a non-interactive run with the trust check switched off for the test:
  the delete inside the context was refused, the file was still there. Without trust, the
  hooks did not run and the delete went through. **Not seen:** how the interactive Codex asks
  you to review the hooks. Separately, Codex refuses `rm -f` commands by itself in a
  non-interactive run; that is Codex, not Context Loop, and it does not cover a plain `rm`.
- **Claude apps.** No hooks seen running there. The start report comes from `/session-start`;
  nothing but the instruction keeps the agent from deleting the context.
- **OpenCode.** No hook events. The start report is embedded in the command; the guard is not
  there.
- **Windows.** Not run, on any platform.
