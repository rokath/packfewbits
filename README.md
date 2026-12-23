# PackFewBits

**Benchmark of compression + framing for tiny buffers (2...128 bytes): size, speed, RAM, ROM and integration effort, on PC and MCU.**

> **Status: concept phase.** No code and no results yet. See [docs/Concept.md](./docs/Concept.md) and comment via issues.

## Why

General-purpose compressors fail on very small buffers: headers and dictionaries cost more than they save. Embedded systems also need **framing** (for example COBS) to resynchronize after data loss. Several packers combine both, others need a framing step afterwards, and some need offline training.

There are good benchmarks for large data ([lzbench](https://github.com/inikep/lzbench), [TurboBench](https://github.com/powturbo/TurboBench)), but none that answers:

> *"My packets are 10...60 bytes, my MCU has 8 KB flash left: which packer should I use?"*

PackFewBits aims to answer exactly that, with reproducible measurements and a tool to try your own data.

## Compression Basics in One Minute

* **Only non-random data can be compressed.** Encrypted or random data cannot be shrunk by *any* packer; there only the smallest overhead counts.
* **Data comes in categories:** random, many `00`, many `FF`, runs of equal bytes, ASCII, text in a specific language, data with recurring (trainable) patterns, ... Each packer is good at some of them only.
* **Every packer has a dictionary somewhere:** implicit in the code (TCOBS), as a fixed table next to the code (smaz), trained offline on your data (TiP, zstd with dictionary), or even as a set of tables from which the encoder selects the best one per packet. A bigger dictionary usually compresses better but costs more flash.
* **Tiny buffers need shared knowledge.** Standard compressors build their dictionary dynamically from the data itself, which does not pay off in a few bytes. From roughly 128 bytes upwards they become competitive; below that, tiny packers usually win. 128 bytes is not a limit of the tiny packers, just the range where they make the most sense.
* **Framing is part of the job.** Packets need delimiters for resynchronization; some packers include this, others need COBS afterwards.

↩ Details: [docs/Background.md](./docs/Background.md)

## What Is Compared

* **Candidates:** framing-only codecs (COBS), combined framing + compression (TCOBS, rzCOBS, TiP), untrained compressors (heatshrink, LZ4, Tamp) and trained compressors (zstd/LZ4/Tamp with dictionary, FSST, static Huffman). See [docs/Candidates.md](./docs/Candidates.md).
* **Fair pipeline:** every candidate produces zero-free, self-delimitable output; compressors without built-in framing are measured together with COBS.
* **Data:** real embedded logging packets plus synthetic data classes (small integers, byte runs, sensor values, counters, short text, random).
* **Metrics:** packed size per buffer-size bucket (mean, median, p95, worst case), encode and decode speed (PC and MCU cycles), ROM, RAM and integration effort.

## Roadmap

* [ ] Agree on the concept ([docs/Concept.md](./docs/Concept.md))
* [ ] Codec adapter interface and COBS wrapper
* [ ] Datasets: generators and real samples, train/test split
* [ ] PC harness: size and speed for the first candidates
* [ ] Report generator: tables and charts
* [ ] `pfb try`: rank all codecs on user data
* [ ] MCU runner: ROM, RAM, cycles (Cortex-M0, Cortex-M4)
* [ ] Decision matrix in this README

## Disclosure

The maintainer of this repository is also the author of [TCOBS](https://github.com/rokath/tcobs) and [TiP](https://github.com/rokath/tip). To keep the comparison neutral, the methodology, build settings and datasets are open, all results are reproducible with one command, and results where these packers lose are shown as well.

## License

[MIT](./LICENSE)
