# AGENTS.md

Universal rules: [../meta/ai/AGENTS.md](../meta/ai/AGENTS.md) (public sibling repository [rokath/meta](https://github.com/rokath/meta)). Read and apply it first; the rules below add to it or override it.
If `../meta` is missing, tell the user and suggest: `git clone git@github.com:rokath/meta.git ../meta`

## Project Rules

* The repository uses SHA-1 object format on purpose (third-party libraries are planned as git submodules).
* Read [docs/Concept.md](./docs/Concept.md) before changing methodology. Its **fairness rules** (section 2) are binding:
  * compressors without built-in framing are measured together with COBS,
  * trained codecs are trained on the train split only and measured on the test split only,
  * exact round trip, pinned versions, same build flags, reproducible datasets.
* **Neutrality:** the maintainer is the author of TCOBS and TiP. Never tune the setup in their favour; show results where they lose as well.
* Catalog entries in [docs/Candidates.md](./docs/Candidates.md) that are not verified stay marked as claimed or ❓ until checked.
* Keep user-facing explanations short with links to details (see the README and [docs/Background.md](./docs/Background.md)).
