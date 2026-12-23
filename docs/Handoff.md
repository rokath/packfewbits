# Hand-off Notes

Shared state between agent sessions on different PCs. Read at session start, updated by the `handoff` command (see [AGENTS.md](../AGENTS.md#4-the-handoff-command)).

## Current State

* **Date:** 2026-12-23
* **Machine:** PaulPCWin11
* **Branch:** main
* **Phase:** concept, no code yet

## Done in Last Session

* Problem: an agent skipped the session start because the first message was "ignore this" without `start`. Fixed by:
  * [AGENTS.md](../AGENTS.md) section 1 tightened: session start runs on the first message of every session, whatever it says; new mandatory step 6, a session start report ("AGENTS.md read", how Enter works, git state).
  * Claude Code SessionStart hook [tools/claude/session-start.sh](../tools/claude/session-start.sh), registered in [.claude/settings.json](../.claude/settings.json): read-only checks before the first prompt, status shown to the user, results and this file passed to the agent.
* Added [CLAUDE-Settings.md](./CLAUDE-Settings.md): short overview of the agent setup for other contributors and other agents; linked from AGENTS.md.
* Installed the keybindings template on PaulPCWin11 (`~/.claude/keybindings.json`).

Earlier work (concept drafts, catalog, background, start gate, handoff command) is summarized in the history below.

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

0. At the next Claude Code start: verify that the SessionStart hook shows its status and that Enter inserts a newline (trust prompt for project hooks may appear once). On other PCs: hook needs Git Bash; copy keybindings after asking.
1. Review and agree on [Concept.md](./Concept.md), answer the open questions.
2. Verify catalog entries (licenses, worst-case overheads).
3. Implement the codec adapter interface and the COBS wrapper.

## History

* 2026-12-23, PaulPCWin11: concept drafts, AGENTS.md (start gate, handoff), keybindings template, hand-off notes created.
* 2026-12-23, PaulPCWin11: enforced session start (AGENTS.md step 6, SessionStart hook), CLAUDE-Settings.md, keybindings installed locally.
