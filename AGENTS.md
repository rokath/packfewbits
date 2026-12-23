# AGENTS.md

Rules for AI coding agents working in this repository. Short overview of the setup (files, hook, keybindings, other agents): [docs/CLAUDE-Settings.md](./docs/CLAUDE-Settings.md).

## 0. Start Gate (highest priority)

The user sometimes presses Enter before a prompt is complete. Therefore:

* **Do not act on a prompt unless it ends with the word `start`** (last word, case-insensitive, punctuation ignored).
* Without `start`: use **no tools** and change nothing. Reply with one or two lines: what you understood the task to be, then ask: *"Soll ich loslegen? → `start`"*. The user may then add details or simply send `start`.
* The user's next message `start` (alone, or ending a prompt with additions) releases the pending task, including the additions.
* Exceptions that need no `start`:
  * the read-only checks of the session start (section 1), including the keybindings question,
  * the `handoff` / `/handoff` command (section 4), which is itself an explicit command,
  * answers to the agent's own questions (for example "yes" to "Shall I execute these git commands?").

## 1. Session Start (mandatory)

When an agent session starts in this repository, **before doing anything else**, carry out the steps below.

**No exceptions.** The session start runs on the **first message of every session, whatever that message says**: also for "ignore this", a half-typed prompt, a prompt without `start` or a plain question. Neither the start gate (section 0) nor the content of the first message suspends it. The start gate only decides whether the *task* in the message is executed afterwards.

**Claude Code:** the hook [tools/claude/session-start.sh](./tools/claude/session-start.sh) (registered in [.claude/settings.json](./.claude/settings.json)) already runs the read-only checks when the session starts, before the user types anything. It shows the user a short status (keybindings, git) and passes the results and `docs/Handoff.md` to the agent. The agent must still give the report in step 6 with its first reply; the hook does not replace it. If the hook result is missing, run the checks yourself.

1. Read [docs/Handoff.md](./docs/Handoff.md). It describes the current state, open questions and next steps from the last session, possibly on another PC.
2. Run `git fetch` and check whether the local branch is behind `origin`. If it is, tell the user and ask whether to run `git pull --ff-only`.
3. Run `git status` to detect unexpected local changes early (uncommitted edits, untracked files, a different branch). If there are any, list them and ask the user how to proceed before changing anything. Never discard changes without explicit approval.
4. **Claude Code only – keybindings:** check whether `~/.claude/keybindings.json` exists.
   * If it is **missing**: ask the user whether to copy [tools/claude/keybindings.json](./tools/claude/keybindings.json) there. Mention that it then applies to **all repositories on this PC** and takes effect at the next Claude Code start. Copy only after approval.
   * If it **exists**: never change or overwrite it. If it differs from the template, mention the difference briefly.
   * The template makes Enter insert a newline and Ctrl+X, then S submit, to avoid sending half-typed prompts. Ctrl+Enter also submits, but only in terminals that pass it on as a separate key (it does not work in the maintainer's Git shell on Windows).
5. Briefly summarize the hand-off state to the user (a few lines).
6. **Session start report (mandatory, first reply of the session).** Begin the first reply with an explicit confirmation block, for example:

   ```text
   ✓ AGENTS.md read and applied (start gate active: I act only on prompts ending with `start`).
   ⌨ Keybindings: installed → Enter = newline, Ctrl+X then S = submit (Ctrl+Enter only in some terminals).
      (or: ⚠ missing → Enter submits immediately; shall I copy the template?)
   ⎇ Git: branch main, up to date with origin, working tree clean.
   ```

   Then the hand-off summary (step 5), the open questions (pull, local changes, keybindings copy), and finally handle the first message according to the start gate (section 0).

Background: the maintainer works alternately on different PCs. `docs/Handoff.md` is the shared memory between those sessions.

## 2. Communication and Language

* Talk to the user in **German**, freely mixed with English technical terms (for example "Framing", not "Rahmung").
* Everything written **into the repository** is **English**: code, comments, documentation, file names, commit messages, issue and PR texts.

## 3. Git

* Do not commit or push without the user's approval, except within the `handoff` command (section 4), where the user approves the plan once.
* Commit messages: short English imperative summary line, optional body.
* The repository uses SHA-1 object format on purpose (third-party libraries are planned as git submodules).

## 4. The `handoff` Command

When the user types `handoff` or `/handoff` (Claude Code command in [.claude/commands/handoff.md](./.claude/commands/handoff.md)):

1. **Check the working tree** with `git status`.
2. **If there are uncommitted or untracked changes:** list them and propose the git commands to commit them, each with a short comment, for example:

   ```bash
   git add docs/Concept.md docs/Background.md   # concept and background drafts
   git commit -m "docs: add background on tiny-buffer compression"
   ```

   Then **ask the user whether to execute them as proposed**. Execute only after approval; if declined, show the commands so the user can copy them.
3. **Skip steps 3 and 4 if nothing essential happened** in the session (no relevant changes, decisions, answered or new open questions, or changed next steps). Do not create a hand-off commit just to record that a session took place; tell the user that the notes were left unchanged and continue with step 5 if there are unpushed commits. Otherwise **update [docs/Handoff.md](./docs/Handoff.md)** (see its structure): date, machine name, branch, what was done in this session, decisions taken, open questions, next steps. Keep it concise; replace outdated content instead of appending endlessly. Keep a short history list of past sessions at the end.
4. **Commit** it: `git commit -m "docs: update hand-off notes"` (add a short summary in the body).
5. **Push** with `git push`. Report the result (pushed commit hash). If the push fails (for example because the remote is ahead), stop and tell the user instead of forcing anything.

## 5. Project Rules

* Read [docs/Concept.md](./docs/Concept.md) before changing methodology. Its **fairness rules** (section 2) are binding:
  * compressors without built-in framing are measured together with COBS,
  * trained codecs are trained on the train split only and measured on the test split only,
  * exact round trip, pinned versions, same build flags, reproducible datasets.
* **Neutrality:** the maintainer is the author of TCOBS and TiP. Never tune the setup in their favour; show results where they lose as well.
* Catalog entries in [docs/Candidates.md](./docs/Candidates.md) that are not verified stay marked as claimed or ❓ until checked.
* Keep user-facing explanations short with links to details (see the README and [docs/Background.md](./docs/Background.md)).
