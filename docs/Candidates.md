# Candidate Catalog

> **Status: draft.** Properties are taken from the projects' own documentation and are **not yet verified**. Measured values will replace "claimed" entries.

Legend: ✅ yes, ❌ no, ❓ to be checked.

## Framing Only (Baseline)

| Name   | Link                                                            | Framing | Training | Worst-case overhead     | Language | License |
|--------|-----------------------------------------------------------------|:-------:|:--------:|-------------------------|----------|---------|
| COBS   | [Cheshire/Baker paper](http://www.stuartcheshire.org/papers/COBSforToN.pdf), [rokath/cobs](https://github.com/rokath/cobs) | ✅ | ❌ | +1 byte per 254 bytes | C, many | ❓ |
| rCOBS  | [Dirbaio/rcobs](https://github.com/Dirbaio/rcobs)                | ✅      | ❌       | like COBS               | Rust     | ❓      |

## Framing + Compression

| Name    | Link                                                    | Framing | Training | Worst-case overhead         | Data assumption                  | Language   | License |
|---------|---------------------------------------------------------|:-------:|:--------:|-----------------------------|----------------------------------|------------|---------|
| TCOBSv1 | [rokath/tcobs](https://github.com/rokath/tcobs)          | ✅      | ❌       | +1 byte per 31 bytes        | many `00`/`FF`, byte runs        | C, Go      | MIT     |
| TCOBSv2 | [rokath/tcobs](https://github.com/rokath/tcobs)          | ✅      | ❌       | +1 byte per 31 bytes        | many `00`/`FF`, long byte runs   | C, Go(CGO) | MIT     |
| rzCOBS  | [Dirbaio/rzcobs](https://github.com/Dirbaio/rzcobs)      | ✅      | ❌       | ❓                           | many `00`                        | Rust       | MIT/Apache-2.0 |
| TiP     | [rokath/tip](https://github.com/rokath/tip)              | ✅      | ✅       | +14 % (7 bit) / +33 % (6 bit) | similar to training data       | C, Go      | MIT     |

## Untrained Compressors (measured with +COBS)

| Name       | Link                                                       | Method            | Claimed footprint           | Language | License |
|------------|------------------------------------------------------------|-------------------|-----------------------------|----------|---------|
| heatshrink | [atomicobject/heatshrink](https://github.com/atomicobject/heatshrink) | LZSS   | RAM from ~50 bytes          | C        | ISC     |
| LZ4        | [lz4/lz4](https://github.com/lz4/lz4)                       | LZ77              | ❓                           | C        | BSD-2   |
| Tamp       | [BrianPugh/tamp](https://github.com/BrianPugh/tamp)         | LZSS-like         | < 5 KB code (enc + dec)     | C, Python | Apache-2.0 ❓ |

## Trained Compressors (measured with +COBS)

| Name               | Link                                                   | What is trained               | Language | License |
|--------------------|--------------------------------------------------------|-------------------------------|----------|---------|
| zstd + dictionary  | [facebook/zstd](https://github.com/facebook/zstd)       | dictionary (`zstd --train`)   | C        | BSD/GPLv2 |
| LZ4 + dictionary   | [lz4/lz4](https://github.com/lz4/lz4)                   | dictionary (`LZ4_loadDict`)   | C        | BSD-2   |
| Tamp + dictionary  | [BrianPugh/tamp](https://github.com/BrianPugh/tamp)     | preloaded window              | C        | ❓       |
| FSST               | [cwida/fsst](https://github.com/cwida/fsst)             | symbol table (up to 255 symbols of 1–8 bytes) | C++ | MIT ❓ |
| static Huffman     | for example Huff0 from [facebook/zstd](https://github.com/facebook/zstd) | code table | C | BSD |

## Text Only (measured with +COBS)

| Name   | Link                                                          | What is trained              | Language   | License |
|--------|---------------------------------------------------------------|------------------------------|------------|---------|
| shoco  | [Ed-von-Schleck/shoco](https://github.com/Ed-von-Schleck/shoco) | model (generator script)    | C          | MIT     |
| smaz2  | [antirez/smaz2](https://github.com/antirez/smaz2)              | fixed bigram and word tables | C, Python  | MIT     |

## Considered, Not in Round One

| Name              | Reason                                               |
|-------------------|------------------------------------------------------|
| COBS/ZPE, COBS/ZRE | only specified in a 1997 IETF draft, no maintained implementation found |
| Unishox2          | text only, similar niche as shoco/smaz2              |
| brotli + dictionary | too large for small MCUs                          |
| OpenZL            | server-oriented                                      |
| deflate + preset dictionary (miniz/uzlib) | candidate for round two     |
