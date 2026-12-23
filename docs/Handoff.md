# Hand-off Notes

Shared state between agent sessions on different PCs. Read at session start, updated by the `handoff` command (see [AGENTS.md](../AGENTS.md#4-the-handoff-command)).

## Current State

* **Date:** 2026-12-23
* **Machine:** PaulPCWin11
* **Branch:** main
* **Phase:** concept, no code yet

## Done in Last Session

* Short check session, no changes to code, concept or agent rules.
* Confirmed on PaulPCWin11: the SessionStart hook runs and passes its check results and this file to the agent; the agent gave the session start report in its first reply.
* Not confirmed yet: whether the hook status is visible to the user, and whether Enter inserts a newline.

Earlier work is summarized in the history below.

## Decisions

* Compare complete pipelines: compressors without built-in framing are measured with COBS.
* Focus range 2...128 bytes, with crossover context buckets up to 512 bytes.
* Keep SHA-1 object format (submodules).
* Harness in C, tools in Go.
* Agent rules stay repository-local (AGENTS.md); nothing is changed in `~/.claude` without asking.
* Command name is `handoff` (not "handsoff").
* Session start checks are enforced by a Claude Code hook in addition to the rule in AGENTS.md; other agents rely on AGENTS.md alone.

## Open Questions

1. Which MCUs for round one? Proposal: STM32F030 (Cortex-M0) and one Cortex-M4.
2. Are current-format Trice recordings available?
3. Streaming mode (state across packets) in round one or later?
4. Error resilience: only "corrupted frame detected", or also false-accept rates?
5. Benchmark only C implementations and list other languages in the catalog?

## Next Steps

0. User: confirm that the SessionStart hook status is visible at startup and that Enter inserts a newline. On other PCs: hook needs Git Bash (a trust prompt for project hooks may appear once); copy keybindings after asking.
1. Review and agree on [Concept.md](./Concept.md), answer the open questions.
2. Verify catalog entries (licenses, worst-case overheads).
3. Implement the codec adapter interface and the COBS wrapper.

## History

* 2026-12-23, PaulPCWin11: concept drafts, AGENTS.md (start gate, handoff), keybindings template, hand-off notes created.
* 2026-12-23, PaulPCWin11: enforced session start (AGENTS.md step 6, SessionStart hook), CLAUDE-Settings.md, keybindings installed locally.
* 2026-12-23, PaulPCWin11: verified that the SessionStart hook reaches the agent and the session start report is given; no other changes.
