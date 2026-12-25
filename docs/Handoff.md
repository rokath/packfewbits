# Hand-off Notes

Shared state between agent sessions on different PCs. Read at session start, updated by the `handoff` command (see `../meta/ai/AGENTS.md` section 4).

## Current State

* **Date:** 2026-12-23
* **Machine:** PaulPCWin11
* **Branch:** main
* **Phase:** concept, no code yet

## Done in Last Session

* Confirmed by the user: the SessionStart hook status is visible (but gray and easy to miss); Ctrl+X, then S submits; Ctrl+Enter does not work in the Git shell on Windows. Not explicitly confirmed: Enter inserts a newline.
* Submit keys documented in AGENTS.md and CLAUDE-Settings.md; hook status now uses a title line and check/warning symbols (new look not yet seen by the user at a real start).
* New rule: `handoff` leaves this file unchanged if nothing essential happened.
* PaulPCWin11 only, outside the repository: Claude Code status line (`~/.claude/statusline.js`, registered in `~/.claude/settings.json`) showing model, context tokens, 5h/7d plan limits with reset times, and estimated cost.

Earlier work is summarized in the history below.

## Decisions

* Compare complete pipelines: compressors without built-in framing are measured with COBS.
* Focus range 2...128 bytes, with crossover context buckets up to 512 bytes.
* Keep SHA-1 object format (submodules).
* Harness in C, tools in Go.
* Universal agent rules moved to the public sibling repository `meta` (`../meta/ai/AGENTS.md`); this repository keeps only its project rules. Nothing is changed in `~/.claude` without asking.
* Command name is `handoff` (not "handsoff").
* Session start checks are enforced by a Claude Code hook in addition to the rule in AGENTS.md; other agents rely on AGENTS.md alone.

## Open Questions

1. Which MCUs for round one? Proposal: STM32F030 (Cortex-M0) and one Cortex-M4.
2. Are current-format Trice recordings available?
3. Streaming mode (state across packets) in round one or later?
4. Error resilience: only "corrupted frame detected", or also false-accept rates?
5. Benchmark only C implementations and list other languages in the catalog?

## Next Steps

0. User: check the new look of the hook status at the next start. On other PCs: hook needs Git Bash (a trust prompt for project hooks may appear once); copy keybindings after asking; the status line has to be set up again if wanted.
1. Review and agree on [Concept.md](./Concept.md), answer the open questions.
2. Verify catalog entries (licenses, worst-case overheads).
3. Implement the codec adapter interface and the COBS wrapper.

## History

* 2026-12-23, PaulPCWin11: concept drafts, AGENTS.md (start gate, handoff), keybindings template, hand-off notes created.
* 2026-12-23, PaulPCWin11: enforced session start (AGENTS.md step 6, SessionStart hook), CLAUDE-Settings.md, keybindings installed locally.
* 2026-12-23, PaulPCWin11: verified that the SessionStart hook reaches the agent and the session start report is given; no other changes.
* 2026-12-23, PaulPCWin11: submit keys clarified, hook status highlighted, no empty hand-offs, local status line set up.
