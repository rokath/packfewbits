# Background: Compressing Tiny Buffers

This page explains the basics needed to read the PackFewBits results. The short version is in the [README](../README.md#compression-basics-in-one-minute).

## 1. Only Non-Random Data Can Be Compressed

Compression works by exploiting **redundancy**: some byte values, byte sequences or patterns are more likely than others. Data without redundancy cannot be compressed by **any** algorithm; this is a mathematical limit, not a weakness of a particular tool.

* **Encrypted data** and good random numbers look perfectly random. No packer can shrink them. For such data, only the *worst-case overhead* of a packer matters (see the catalog).
* Already compressed data (JPEG, ZIP, ...) behaves almost the same.
* If data must be both compressed and encrypted, compress **before** encrypting.

## 2. Data Categories

Real packets usually belong to one or more of these categories. Which packer helps depends on the category, not on the packer's general reputation.

| Category                          | Example                                  | What can help                                               |
|-----------------------------------|------------------------------------------|-------------------------------------------------------------|
| Random                            | encrypted payload, hashes, noise         | nothing; choose the packer with the smallest overhead        |
| Many `00` bytes                   | small positive integers in 32-bit fields | zero-aware packers (TCOBS, rzCOBS)                           |
| Many `FF` bytes                   | small negative integers, erased flash    | TCOBS                                                        |
| Runs of equal bytes               | `55 55 55 55`, padding, idle values      | run-length coding (TCOBS)                                    |
| ASCII / printable text            | log strings, commands                    | text packers (smaz2, shoco), trained dictionaries            |
| Text in a specific language       | English user messages                    | language-specific tables (smaz2 for English)                 |
| Recurring structure / patterns    | fixed headers, IDs, protocol fields      | trained packers (TiP, zstd/LZ4/Tamp with dictionary, FSST)   |
| Slowly changing values            | sensor readings, counters, timestamps    | delta coding before packing (application side)               |

## 3. Where the Dictionary Lives

Every compressor uses some knowledge about the data, its **dictionary** (or model). The key question for tiny buffers is *where* this knowledge is stored:

| Kind                         | Where the knowledge is                         | Examples                           | Flash cost          | Fits your data?             |
|------------------------------|------------------------------------------------|------------------------------------|---------------------|-----------------------------|
| **Implicit**                 | hard-coded assumptions in the code             | TCOBS, rzCOBS                      | code only           | if assumptions match        |
| **Fixed**                    | constant table next to the code                | smaz, smaz2, shoco default model   | table size          | if table was made for similar data |
| **Trained**                  | table generated offline from *your* samples    | TiP, zstd/LZ4/Tamp + dictionary, FSST | table size (tunable) | yes, if samples are representative |
| **Selectable set**           | several fixed or trained tables; the encoder picks the best one per packet and stores its index | (concept, for example 256 tables → 1 index byte) | N × table size | best of N |
| **Dynamic**                  | built from the packet data itself and transmitted implicitly | deflate, LZ4, zstd (no dictionary) | small                | needs enough data to pay off |

Consequences:

* A **larger dictionary** usually compresses better but needs more **flash** (and both encoder and decoder need the same dictionary).
* A **selectable set** trades more flash and a little per-packet index cost for a better match per packet.
* Implicit, fixed and trained dictionaries are **shared knowledge**: they cost nothing per packet. This is why they work on tiny buffers.
* A dynamic dictionary must be *learned from the packet itself*. In a 20-byte packet there is almost nothing to learn from, and the format overhead (headers, block markers) often exceeds the savings.

## 4. The Size Range

PackFewBits focuses on **2...128 bytes**. This is not a hard limit of the tiny packers (TCOBS, for example, works on any length). It is the range where they make the most sense:

* **Below ~128 bytes:** shared-knowledge packers (implicit, fixed, trained) usually win, because dynamic compressors cannot amortize their overhead.
* **Above ~128 bytes:** standard compressors with dynamic dictionaries become competitive and, with growing size, usually better. The exact crossover depends on the data; PackFewBits measures it with an extra context bucket above 128 bytes.

## 5. Framing

Packets on a byte stream (UART, log files, radio) need **framing**, so a receiver can resynchronize after data loss. COBS removes all `00` bytes from a packet, so `00` can be used as a delimiter, at a cost of about one byte per packet. Some tiny packers do compression and framing in one step (TCOBS, rzCOBS, TiP), which saves this extra byte and an extra processing pass. To compare fairly, PackFewBits always measures the complete pipeline (see [Concept.md](./Concept.md#11-why-compression--framing)).
