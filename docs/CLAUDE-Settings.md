# Agent Settings in Brief

How AI coding agents are set up in this repository. Binding rules: [AGENTS.md](../AGENTS.md).

## Files

| File | Purpose | Applies to |
| --- | --- | --- |
| [AGENTS.md](../AGENTS.md) | Rules for all agents (start gate, session start, language, git, handoff) | all agents |
| [CLAUDE.md](../CLAUDE.md) | Only imports `AGENTS.md` | Claude Code |
| [.claude/settings.json](../.claude/settings.json) | Registers the SessionStart hook | Claude Code |
| [tools/claude/session-start.sh](../tools/claude/session-start.sh) | Read-only checks at session start | Claude Code |
| [tools/claude/keybindings.json](../tools/claude/keybindings.json) | Optional template: Enter = newline, Ctrl+X then S (or Ctrl+Enter) = submit | Claude Code, per PC |
| [.claude/commands/handoff.md](../.claude/commands/handoff.md) | `/handoff` command | Claude Code |
| [docs/Handoff.md](./Handoff.md) | State shared between sessions and PCs | all agents |

## Key Rules

* **Start gate:** the agent acts only on prompts that end with `start`. Otherwise it repeats what it understood and asks. This protects against half-typed prompts sent by an accidental Enter.
* **Session start:** on the first message of every session, whatever it says, the agent reads `docs/Handoff.md`, runs `git fetch` / `git status`, checks the keybindings and reports this explicitly ("AGENTS.md read", how Enter works, git state).
* **Language:** chat in German, everything in the repository in English.
* **Git:** no commit or push without approval, except during `handoff`.
* **Neutrality and fairness:** see [Concept.md](./Concept.md) section 2.

## SessionStart Hook (Claude Code)

When Claude Code starts, resumes or clears a session, it runs `tools/claude/session-start.sh` before any prompt is typed. The script:

* shows a short status to the user, with ✅ for OK and ⚠️ for anything that needs attention (keybindings installed? branch behind `origin`? local changes?),
* passes the results and `docs/Handoff.md` to the agent.

It changes nothing. It needs `bash` and `git` (on Windows, Git Bash). Claude Code may ask once whether to trust the project's hooks. Review or disable it with `/hooks`.

## Keybindings (Claude Code, optional)

`~/.claude/keybindings.json` is per user and applies to **all repositories on that PC**. The agent offers to copy the template and copies it only after approval. It takes effect at the next start of Claude Code.

| Key | Action |
| --- | --- |
| Enter | insert a newline |
| Ctrl+X, then S | submit (use this if Ctrl+Enter does nothing) |
| Ctrl+Enter | submit, only if the terminal passes it on as a separate key |

Observed: in the Git shell on Windows, Ctrl+Enter does not submit, Ctrl+X then S does.

## Other Agents

Codex, Cursor, Copilot and similar tools ignore `.claude/`. Point them at `AGENTS.md` (many read it automatically). They then have to run the session start checks themselves.

## Switching PCs

Type `handoff` (or `/handoff` in Claude Code). The agent commits pending work after approval, updates `docs/Handoff.md`, then commits and pushes. If nothing essential happened in the session, `docs/Handoff.md` stays unchanged.
