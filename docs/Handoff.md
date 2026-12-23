# Hand-off Notes

Shared state between agent sessions on different PCs. Read at session start, updated by the `handoff` command (see [AGENTS.md](../AGENTS.md#4-the-handoff-command)).

## Current State

* **Date:** 2026-12-23
* **Machine:** PaulPCWin11
* **Branch:** main
* **Phase:** concept, no code yet

## Done in Last Session

* Analysed TCOBS and TiP and researched comparable libraries (framing-only, framing + compression, untrained and trained compressors, text packers).
* Chose the repository name `packfewbits` ("bits" on purpose, to include bitstream packers).
* Wrote the concept draft: [Concept.md](./Concept.md) (fairness rules, metrics, datasets, adapter interface, tools), [Candidates.md](./Candidates.md) (catalog, unverified), [Background.md](./Background.md) (compression basics for users).
* Extended the README with "Compression Basics in One Minute".
* Added [AGENTS.md](../AGENTS.md) with:
  * **start gate**: agents act only on prompts ending with `start` (protection against accidental Enter),
  * session start: read this file, `git fetch`, `git status`, opt-in keybindings check,
  * `handoff` procedure (also as Claude Code command `/handoff`, see `.claude/commands/handoff.md`).
* Added [tools/claude/keybindings.json](../tools/claude/keybindings.json): Enter = newline, Ctrl+Enter = submit (fallback Ctrl+X, S). Copied to `~/.claude/` only after asking the user; it then applies to all repositories on that PC.

## Decisions

* Compare complete pipelines: compressors without built-in framing are measured with COBS.
* Focus range 2...128 bytes, with crossover context buckets up to 512 bytes.
* Keep SHA-1 object format (submodules).
* Harness in C, tools in Go.
* Agent rules stay repository-local (AGENTS.md); nothing is changed in `~/.claude` without asking.
* Command name is `handoff` (not "handsoff").

## Open Questions

1. Which MCUs for round one? Proposal: STM32F030 (Cortex-M0) and one Cortex-M4.
2. Are current-format Trice recordings available?
3. Streaming mode (state across packets) in round one or later?
4. Error resilience: only "corrupted frame detected", or also false-accept rates?
5. Benchmark only C implementations and list other languages in the catalog?

## Next Steps

1. Review and agree on [Concept.md](./Concept.md), answer the open questions.
2. Verify catalog entries (licenses, worst-case overheads).
3. Implement the codec adapter interface and the COBS wrapper.

## History

* 2026-12-23, PaulPCWin11: concept drafts, AGENTS.md (start gate, handoff), keybindings template, hand-off notes created.
