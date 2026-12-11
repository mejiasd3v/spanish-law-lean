# Contributing

Thank you for helping. This project turns Spanish legislation into Lean 4 data and proves things about it. Its value depends on one rule: **every published claim must be exactly true**. A smaller, accurate claim is always better than a larger, loose one.

Read [README.md](README.md) for what exists and [ROADMAP.md](ROADMAP.md) for what is planned and what each depth level (L0 to L5) requires.

## Setup

- [elan](https://github.com/leanprover/elan). The Lean version is pinned in `lean-toolchain`.
- Python 3.14, standard library only. Do not add Python dependencies.
- For `web/`: Go (version in `web/go.mod`) and Node.js 22.

```bash
tools/pipeline.sh --check   # unpacks the pinned BOE snapshot and regenerates, offline
lake build
tools/audit.sh
```

The full list of checks is in the "Build and reproduce" section of the README. CI runs all of them.

## Rules that CI enforces

1. **No escape hatches in Lean.** No `sorry`, `native_decide`, custom `axiom`, `implemented_by`, `@[extern]`, `unsafe`, or `partial` in proofs. `tools/audit.sh` checks every declaration; the only axioms allowed are `propext`, `Classical.choice`, and `Quot.sound`. No Mathlib.
2. **Never edit generated files by hand.** These are generated: `EsLaw/Const/`, `EsLaw/Laws/`, `EsLaw/Refs/`, `EsLaw/Rules/`, `EsLaw/Faults.lean`, `EsLaw.lean`, `REPORT.md`, `results/` (except `coverage*.json`), `web/data/`, and the snapshot files in `data/`. Change the tool in `tools/` or the curation data in `rules/`, run `tools/pipeline.sh`, and commit the tool and the regenerated files together. `tools/pipeline.sh --check` fails if they disagree.
3. **Quotes are verbatim.** A `Norm.quote`, a quote in `TaxMandate`, and every statutory figure in `TaxCalc` must appear in the BOE text of the pinned snapshot. `tools/rules_check.py`, `tools/audit_grounding.py`, and `tools/taxcalc_ground.py` check this.

## Rules that reviewers enforce

- **Name theorems for what they prove.** If a statement holds only because of how the model is built, say so in the docstring. If you strengthen or correct a theorem, keep the old name as a `@[deprecated]` alias when the site or README uses it.
- **State the basis of every claim.** A fault is either proved in Lean or recorded, and a recorded fault names its source (`tc_ruling`, `text_pattern`, `definition_comparison`). A rule item is `curated`, `auto`, or unread. Do not mark an item as curated unless you read the text; mark it `read := false` instead of writing a filler rule.
- **A reading is not a proof.** The kernel checks structure. It does not check that a classification, a bearer, or a fault's legal significance is right. Changes to readings need a reviewer who did not write them, ideally with Spanish legal training. Say in the PR who reviewed what.
- **Do not invent legal content.** No tax parameter, threshold, majority, or deadline without a BOE source in the corpus. If the source is outside the corpus, document the limit instead of hardcoding a value.
- **When a total changes, explain it.** If your change moves a headline number (provisions, references, faults), list old and new values and the cause in the PR, and update the README.
- **Tests.** Add a focused test when you fix a bug that could come back. Python tests use `unittest` with small inline fixtures. No broad test matrices.

## Common tasks

**Add a law.** Add one `LawSpec` to `tools/corpus.py`, run `python3 tools/boe_fetch.py <BOE-ID>`, then `tools/pipeline.sh`. The snapshot archive and manifest are repacked for you. Pick laws from `results/external_citations.json` or the batches in the roadmap: the most-cited missing laws close the most references.

**Refresh the snapshot.** `python3 tools/snapshot.py remote` lists laws whose BOE text is newer than the snapshot. `python3 tools/boe_fetch.py` followed by `tools/pipeline.sh` refreshes everything. Do this in its own PR: totals and faults will change.

**Curate rules for a law.** Edit or create `rules/<CODE>.json`, then run `python3 tools/rules_gen.py <CODE> && python3 tools/rules_check.py`. Cross-law references must be `Loc`s into corpus modules so the kernel checks that they exist.

**Fix a detector.** Read at least a sample of its faults against the text in `build/parsed/`, report the precision you measured before and after, and add a test for the case you fixed.

**Web app.** See `web/AGENTS.md`. UI copy is in Spanish. Every figure shown must come from `web/data/` or be literally true of the Lean libraries; do not hardcode totals. Keep "proved" for kernel-proved facts and "registrado" for recorded ones.

## Requests to official sources

The tools call the BOE and Cortes Generales open-data APIs. Keep the delays that are in the code, do not parallelize requests, and do not add other sources without first checking and documenting their reuse terms (see `docs/data-sources.md`). The BOE reuse conditions in [NOTICE](NOTICE) apply to anything derived from BOE data: keep the attribution, the update dates, and the statement that consolidated texts are informative only.

## Licensing

By submitting a contribution you agree that it is licensed under the [Apache License 2.0](LICENSE), the license of this repository.

## Reporting a wrong claim

If a theorem, a fault, a figure, or a sentence in the README or on the site says more than is true, open an issue. Quote the claim and the text or statement that contradicts it. These reports have priority over features.
