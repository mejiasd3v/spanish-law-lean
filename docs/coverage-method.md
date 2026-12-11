# Coverage method and measurements

This page records how every number in [ROADMAP.md](../ROADMAP.md) was produced, so anyone can refresh it.

## Refresh

```bash
python3 tools/coverage.py --fetch            # full BOE catalog, then results/coverage.json
python3 tools/coverage.py --sample 120       # also results/coverage_sample.json (240 /texto requests, cached)
```

`--fetch` calls `tools/boe_catalog.py`. The catalog endpoint returns items ordered by `fecha_actualizacion`, newest first. A long paged fetch can skip an item that is updated while the fetch runs, because the item jumps ahead of the current offset. The fetcher therefore ends with a catch-up pass (`from=<start day>`) that merges every item updated since the fetch began. `build/boe_catalog.json` carries `complete: true` only for an uncapped fetch, and `tools/coverage.py` refuses an incomplete catalog unless you pass `--allow-partial`. The previous cache held 2,000 items because it was fetched with `--max-items 2000`; the paging loop itself was correct.

Snapshot used in the roadmap: catalog fetched `2026-12-10`, 13 pages of 1,000, 12,507 items, catch-up pass 0 new and 54 refreshed.

## Metric definitions

| Metric | Definition | Source field |
|---|---|---|
| Universe | Every item of `GET /datosabiertos/api/legislacion-consolidada` | catalog |
| Ámbito | `ambito.texto` (`Estatal`, `Autonómico`) | catalog |
| Vigente | `vigencia_agotada == "N"` | catalog |
| Consolidation state | `estado_consolidacion.texto` | catalog |
| Decade | first 3 digits of `fecha_disposicion` | catalog |
| Corpus | `PHASE1_LAWS` in `tools/corpus.py` | repo |
| Level L0 to L5 | see "Detection" below | repo files |
| Citation demand | regex over in-force paragraphs of in-scope corpus laws, resolved through `build/alias_index.json` | `build/parsed/*.json` |
| Drift | `fecha_actualizacion` in cached `data/boe/<id>/metadatos.xml` differs from the catalog | both |
| Sample size | `tipo="precepto"` blocks, `<version>` elements and bytes of `/texto` for a seeded random sample of vigente norms per ámbito | `/texto` |

Caveat on "vigente". The catalog list does not carry `estatus_derogacion`; only the per-law `/metadatos` does. `vigencia_agotada = N` is therefore an upper bound of "in force". Example: `BOE-A-2003-13813` (Ley 22/2003, Concursal) reports `estatus_derogacion N` and `vigencia_agotada N` in its metadata on 2026-12-10, although RDLeg 1/2020 replaced it. Phase work must read `/metadatos` per law before it labels a law as in force.

Caveat on citation demand. The regex sees `Ley 7/1985`, `Real Decreto Legislativo 2/2004`, `Orden HAC/1234/2019` and similar numbered forms. It does not see names without numbers ("Ley de Haciendas Locales") or anaphora ("dicha Ley"). When the only catalog match for a bare number is an autonómico law, the script counts the citation as unresolved, because the corpus is estatal (for example `Ley 21/2001` matched only an Aragonese comarca law). The counts are a lower bound on real demand.

Caveat on precepto counts. `tipo="precepto"` blocks in the 32 corpus texts total 9,887; the parser reports 9,931 provisions (it splits some blocks). The proxy is within 0.5% on the corpus.

## Detection of levels in `tools/coverage.py`

| Level | Check |
|---|---|
| L0 | BOE id present in the catalog |
| L1 | `EsLaw/<module>.lean` exists and contains `by decide +kernel` |
| L2 | L1, in scope, zero citations to catalog laws outside the corpus, zero unresolved citations |
| L3 | `EsLaw/Rules/<code>.lean` exists, uses `Coverage`, and has no `read := false` item. `L3_partial` when it has unread items; `L3_all_curated` when it also has no `basis := .auto` item |
| L4 | a library flagged `executable` models the law and imports its L1 module |
| L5 | a library flagged `cross_statute` imports the law's L1 module, imports at least 2 law modules, and has theorems |

L4 reports `L4_partial_unlinked` separately: `TaxCalc` computes IRPF but does not import `EsLaw.Laws.IRPF`, so its rules are not tied to the generated `Sec` values.

## Build measurements

Machine: 28 hardware threads (`nproc`), Lean `v4.36.0`, Lake default parallelism.

Cold full build. Command: `rm -rf .lake/build && lake build` wrapped in a Python `resource.getrusage(RUSAGE_CHILDREN)` timer.

| Measure | Value |
|---|---|
| Wall time | 60.9 s |
| Jobs | 191 |
| Peak RSS of one child process | 4,514 MB |
| Sum of per-module times printed by Lake (88 modules) | 407 s |
| Sum for L1 law modules | 324 s |
| Sum for `EsLaw.Refs.*` | 17.9 s |

Isolated module compile, one at a time, no contention. Command: `lake env lean <file> -o /tmp/x.olean` under `os.wait4`.

| Module | Preceptos | Wall s | CPU s | Peak RSS MB |
|---|---:|---:|---:|---:|
| `EsLaw/Kernel/Basic.lean` | 0 | 0.56 | 0.77 | 503 |
| `EsLaw/Laws/LGob.lean` | 34 | 1.12 | 1.14 | 544 |
| `EsLaw/Laws/IP.lean` | 47 | 1.27 | 1.30 | 570 |
| `EsLaw/Const/CE.lean` | 184 | 4.08 | 4.16 | 843 |
| `EsLaw/Laws/LGT.lean` | 335 | 7.84 | 8.01 | 1,170 |
| `EsLaw/Laws/LOPJ.lean` | 790 | 17.41 | 17.72 | 2,106 |
| `EsLaw/Laws/CC.lean` | 2,076 | 40.08 | 40.84 | 4,508 |
| `EsLaw/Refs/CC.lean` | n/a | 0.54 | 0.58 | 484 |
| `EsLaw/Faults.lean` | n/a | 11.30 | 20.72 | 2,371 |
| `EsLaw/Rules/CE.lean` | n/a | 7.53 | 20.31 | 1,041 |

Least-squares fit over the six law modules: wall time = 0.91 s + 19.1 ms per precepto; peak RSS = 501 MB + 1.94 MB per precepto. The relationship is close to linear; the fit over the 30 module times from the parallel build (with contention) gives 3.67 s + 22.1 ms per precepto, R² 0.977.

Sizes. Commands: `du -cb`, `find .lake/build -name '*.olean'`, `git ls-files | xargs du -cb`.

| Artifact | Bytes | Per unit |
|---|---:|---|
| L1 Lean source (`EsLaw/Const`, `EsLaw/Laws`) | 2,457,997 | 247.5 per precepto (9,931) |
| Refs Lean source (`EsLaw/Refs`) | 446,986 | 98.5 per ref (4,538) |
| L1 `.olean` files | 13,200,224 | 1,329 per precepto |
| All `.olean` files | 30,890,200 | |
| Cached BOE XML (`data/boe`, 34 laws) | 53,917,682 | |
| Tracked working tree (`git ls-files`) | 5,320,035 | |

## Sample of the universe

`python3 tools/coverage.py --sample 120 --seed 1` drew 120 vigente norms per ámbito (excluding the corpus) and fetched each `/texto` once. All 240 fetches succeeded. Results are in `results/coverage_sample.json`.

| Stratum | Pool | Mean preceptos | 95% CI | Median | p90 | Max | Mean bytes |
|---|---:|---:|---|---:|---:|---:|---:|
| Estatal vigente | 6,834 | 23.28 | 19.09 to 27.48 | 16 | 47 | 175 | 171,191 |
| Autonómico vigente | 3,180 | 58.77 | 47.21 to 70.32 | 35 | 150 | 364 | 196,360 |

Two estatal texts in the sample have zero precepto blocks (annex-only texts). The CI is a normal approximation on the sample mean; precepto counts are right-skewed, so treat the upper bound as soft.
