---
description: Commit pending work, update docs/Handoff.md, commit and push (switching PCs)
---

Run the `handoff` procedure exactly as described in section 4 of AGENTS.md:

1. Run `git status`.
2. If there are uncommitted or untracked changes, list them, propose the git commands to commit them (each with a short comment), and ask the user whether to execute them as proposed. Execute only after approval; otherwise show the commands for copying.
3. If nothing essential happened in the session (see AGENTS.md section 4), leave `docs/Handoff.md` unchanged, say so, skip step 4 and push only if there are unpushed commits. Otherwise update `docs/Handoff.md`: date, machine name (`hostname`), branch, what was done in this session, decisions, open questions, next steps, and one new line in the history list. Replace outdated content instead of appending endlessly.
4. Commit it with `git commit -m "docs: update hand-off notes"` and a short summary in the body.
5. Run `git push` and report the pushed commit hash. If the push fails, stop and report; never force.

Talk to the user in German; write everything in the repository in English.
