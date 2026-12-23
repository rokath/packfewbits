# PackFewBits Concept

> **Status: draft for discussion.** Nothing here is final. The goal of this document is to agree on scope, rules and metrics *before* any code is written.

## 1. Goal

Help users decide quickly **which packer fits their tiny buffers** (2...128 bytes), by showing comparable, reproducible measurements of

* packed size (compression **and** framing together),
* speed in both directions (encode and decode),
* ROM and RAM needs,
* integration effort,

on a PC and on typical MCUs, for several kinds of data.

### 1.1 Why "compression + framing"?

Small packets usually need **framing** (for example COBS, `0x00` as delimiter) to allow resynchronization after data loss. Some packers do framing and compression in one step (TCOBS, TiP, rzCOBS). General compressors do not. To compare them fairly, every candidate is measured as a complete pipeline that produces **zero-free, self-delimitable output**:

| Candidate kind                 | Measured pipeline        |
|--------------------------------|--------------------------|
| Framing + compression built in | candidate alone          |
| Framing only                   | candidate alone          |
| Compression only               | candidate → COBS         |

### 1.2 Non-Goals

* Large files and throughput records ([lzbench](https://github.com/inikep/lzbench) and [TurboBench](https://github.com/powturbo/TurboBench) cover that).
* Lossy compression.
* Choosing a single "winner". The result is a decision aid that depends on the data.

## 2. Fairness Rules

1. **Exact round trip.** `decode(encode(x)) == x` for every packet. If a codec cannot reproduce the exact length by itself (for example rzCOBS may append zeros), the cost of transmitting the length (1 byte for lengths up to 127) is added to its packed size.
2. **Same framing cost for all.** Reported packed sizes **exclude** the single `0x00` delimiter byte, because every candidate needs exactly one.
3. **No hidden headers removed silently.** Where a codec allows dropping magic numbers, checksums or size fields (for example the zstd magicless format), the variant is listed under its own name (for example `zstd-dict-magicless`).
4. **Train/test separation.** Codecs that need training (dictionaries, symbol tables, pattern tables) are trained **only** on the train split and measured **only** on the test split. The model size is reported as ROM.
5. **Same build settings.** Identical compiler, flags and optimization level for all candidates per platform. Results are given for `-O2` and `-Os`.
6. **Pinned versions.** Each upstream library is pinned to a commit (git submodule). Versions appear in every result file.
7. **Packet-wise operation.** Each packet is encoded independently. Streaming state across packets is a separate, explicitly labeled mode, because it breaks the "lose one packet, lose only one packet" property.
8. **Reproducible.** Synthetic datasets are generated with fixed seeds. Anyone can rerun everything with one command and their own data.

## 3. Metrics

### 3.1 Size

Per packet: `ratio = packedSize / rawSize`.

Reported per dataset and per size bucket:

| Bucket (raw bytes) | 2–8 | 9–16 | 17–32 | 33–64 | 65–128 | 129–256, 257–512 (crossover context) |
|--------------------|-----|------|-------|-------|--------|--------------------------------------|

The buckets above 128 bytes show where standard compressors with dynamic dictionaries catch up (see [Background.md](./Background.md#4-the-size-range)).

Statistics: mean, median, p95, maximum (worst case), plus *average bytes saved per packet*. Additionally the theoretical worst-case overhead formula of each codec.

### 3.2 Speed

* PC (x86-64): ns per packet and ns per byte, encode and decode separately, median of repeated runs.
* MCU: cycles per packet, encode and decode separately.
  * Cortex-M3/M4/M7: DWT cycle counter.
  * Cortex-M0/M0+: SysTick based (no DWT cycle counter).

### 3.3 Memory

* **ROM**: linked code size of encoder and decoder separately (`arm-none-eabi-size`), plus constant tables and trained models.
* **RAM**: static data + peak stack (`-fstack-usage` and stack painting on target) + heap (if any).

### 3.4 Integration Effort

Collected per codec, no measurement needed:

* language(s) and license,
* number of source files and lines needed on the device,
* dependencies, heap usage (`malloc`) yes/no, static allocation possible,
* configuration knobs that must be tuned,
* training step needed yes/no, tooling for it,
* available in C / Go / Rust / Python.

## 4. Datasets

Every dataset is a list of packets. Each is split deterministically into **train** and **test** (50/50, by packet index hash).

| Name              | Kind      | Content                                                                                     |
|-------------------|-----------|---------------------------------------------------------------------------------------------|
| `trice-legacy`    | real      | Trice packets from [tcobs/testdata](https://github.com/rokath/tcobs/tree/main/testdata), in stream order (not sort/uniq) |
| `trice-current`   | real      | Packets in the current Trice format (to be recorded)                                        |
| `tip-samples`     | real      | Samples from [tip/test/samples](https://github.com/rokath/tip/tree/main/test/samples)        |
| `int-small`       | synthetic | Little-endian 16/32-bit integers with small positive and negative values (many `00` / `FF`) |
| `runs`            | synthetic | Byte runs of varying length (`55 55 55 ...`)                                                |
| `sensor`          | synthetic | Slowly varying 16-bit sensor values with noise                                              |
| `counters`        | synthetic | Packets with incrementing counters and timestamps                                           |
| `text-short`      | synthetic | Short ASCII messages (license-clean, generated)                                             |
| `random`          | synthetic | Incompressible data (shows the pure worst-case overhead, like encrypted data)               |
| `user`            | external  | Anything a user drops into the tool (see 6.)                                                |

## 5. Candidates (first round)

See [Candidates.md](./Candidates.md) for the catalog. First round proposal, grouped:

* **Framing only (baseline):** COBS, rCOBS
* **Framing + compression:** TCOBSv1, TCOBSv2, rzCOBS, TiP
* **Untrained compressors (+COBS):** heatshrink, LZ4, Tamp
* **Trained compressors (+COBS):** zstd with dictionary, LZ4 with dictionary, Tamp with dictionary, FSST, static Huffman
* **Text only (+COBS):** shoco, smaz2

## 6. Architecture

### 6.1 Repository Layout (planned)

```text
packfewbits/
├── README.md
├── docs/            concept, candidate catalog, results interpretation
├── third_party/     upstream libraries as pinned git submodules
├── codecs/          one adapter per candidate: codecs/<name>/adapter.c
├── harness/         C runner for the PC (size + speed)
├── mcu/             MCU runner projects (ROM, RAM, cycles)
├── datasets/        small real sample files + generator definitions
├── tools/           Go tools: dataset generation, orchestration, report, plots
└── results/         generated CSV files and charts (versioned)
```

### 6.2 Codec Adapter Interface (C, draft)

All candidates are wrapped behind one small C interface, so the harness, the MCU runner and the `+COBS` wrapper treat them alike.

```c
#include <stddef.h>
#include <stdint.h>

enum pfb_flags {
    PFB_FRAMING_BUILTIN = 1u << 0, // output is already zero-free
    PFB_NEEDS_TRAINING  = 1u << 1, // train() must be called first
    PFB_TEXT_ONLY       = 1u << 2, // meaningful only for text data
    PFB_NEEDS_LENGTH    = 1u << 3, // decoder needs the raw length (cost is added)
};

typedef struct pfb_codec {
    const char *name;     // for example "tcobs2"
    const char *version;  // upstream version or commit
    unsigned    flags;    // pfb_flags

    // Worst-case packed size for a raw length.
    size_t (*max_packed_size)(size_t rawLen);

    // Optional (NULL if not needed). Builds a model from train samples.
    int (*train)(const uint8_t *const *samples, const size_t *lengths, size_t count,
                 void **model, size_t *modelSize);

    // Return 0 on success.
    int (*encode)(const void *model, const uint8_t *in, size_t inLen,
                  uint8_t *out, size_t outCap, size_t *outLen);
    int (*decode)(const void *model, const uint8_t *in, size_t inLen,
                  uint8_t *out, size_t outCap, size_t *outLen);
} pfb_codec;
```

Training runs only on the PC. The trained model is exported as a C source file and linked into the MCU runner, so the device never trains.

### 6.3 Tools

Written in Go:

* `pfb gen` – generate the synthetic datasets (fixed seeds).
* `pfb run` – run all codecs on all datasets on the PC, write CSV.
* `pfb report` – produce Markdown tables and charts from CSV.
* `pfb try <your-packets>` – rank all codecs on user data: **the quick decision tool**.

User packet input formats: one hex packet per line (like `tricePackagesGrep.txt`), or a folder with one binary file per packet.

## 7. Presentation

* README: a short **decision matrix** ("data like X, Y KB flash available → consider Z").
* Per dataset: ratio-versus-bucket charts and tables.
* Catalog table with the static properties of all candidates.
* Optionally later: a filterable page (GitHub Pages).

## 8. Open Questions

1. Which MCUs for the first round? Proposal: Cortex-M0 (STM32F030, as used in the Trice tests) and one Cortex-M4.
2. Current-format Trice recordings: available?
3. Should streaming mode (state across packets) be part of round one or later?
4. Error resilience: measure only "a corrupted frame is detected and dropped", or also false-accept rates?
5. Language bindings: benchmark only the C implementations (proposal), and list the other languages in the catalog?
