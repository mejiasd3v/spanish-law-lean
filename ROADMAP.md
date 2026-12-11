# Roadmap: formalizing Spanish law in Lean 4

This document says what "formalized" means in this project, how much of Spanish law exists, how much the repo covers today, and the ordered work to cover the rest. Every number comes from a command in this repo. Refresh them with:

```bash
python3 tools/coverage.py --fetch        # writes results/coverage.json
python3 tools/coverage.py --sample 120   # also writes results/coverage_sample.json
```

Snapshot used below: BOE catalog fetched 2026-12-10, 12,507 items. Method, caveats and raw measurements are in [docs/coverage-method.md](docs/coverage-method.md). Sources and their reuse terms are in [docs/data-sources.md](docs/data-sources.md).

## 1. What "formalized" means

A law moves up a ladder of levels. Each level has a definition of done that a script or the Lean kernel can check. `tools/coverage.py` computes the level of every corpus law and writes it to `results/coverage.json` (`levels.laws`).

| Level | Name | Definition of done | Checked by | Laws today |
|---|---|---|---|---:|
| L0 | Catalogued | BOE id, rank, scope, vigencia and update date known | catalog record exists | 12,507 |
| L1 | Structure | `EsLaw/Laws/<code>.lean` holds every provision as a `Sec` with status and subdivisions; the per-law `Index` and the `size` theorem pass `decide +kernel` | Lean kernel; `tools/audit.sh` | 32 |
| L2 | References closed | L1, and every numbered statute citation in its in-force text resolves to a law that is itself at L1, so each citation is either a proved `Ref` (`Ref.all_sound`) or a `Fault` | `tools/coverage.py` (zero external and zero unresolved citations) plus Lean kernel | 0 |
| L3 | Norms | `EsLaw/Rules/<code>.lean` where every official subdivision has an item (`Coverage.spans`), no item is unread (`Coverage.honest` with zero `read := false`), cited `Loc`s exist (`Coverage.ok`), and every `Norm.quote` is verbatim BOE text. Each item records its basis: curated or automatic | Lean kernel; `tools/rules_check.py` | 2 (CE, LGob); 1 partial (LOTC) |
| L4 | Executable semantics | a computable model of a defined scope of the law, which imports the law's L1 module and cites the `Loc` of every rule it implements, with proved properties (bounds, monotonicity, agreement with BOE tables) | Lean kernel; import check | 0 (IRPF partial) |
| L5 | Cross-statute theorems | kernel-checked theorems whose statements range over `Loc`s of 2 or more laws | Lean kernel; import check | 7 |

Notes on today's counts:

- **L2 is 0 although 6,346 references are proved.** The reference pass proves every citation between corpus laws. It cannot prove a citation to a law outside the corpus; it now records each one in `results/external_citations.json` and in the `gaps` section of `results/summary.json`. A law with even one citation to an out-of-corpus law does not meet L2. The current corpus has 2,324 resolved statute citations: 1,004 point inside the corpus and 1,320 point to 387 laws outside it. Another 292 do not resolve to the catalog at all.
- **L3 is two laws, and only one is curated.** Ley del Gobierno: 34 provisions, 210 items, all curated, 274 rules. Constitution: 184 provisions, 542 items, of which 43 are curated and 499 are classified by a keyword heuristic (measured accuracy on a held-out sample of 40: kind 30, bearer 26). LOTC is partial: 76 of 325 items are curated and 249 are unread. `coverage.py` reports `L3`, `L3_partial` and `L3_all_curated` separately. L3 does not require L2 today; a rule's citation to an out-of-corpus law carries no `Loc`.
- **L4 is partial.** `TaxCalc` computes IRPF with proved properties, but it does not import `EsLaw.Laws.IRPF`, so its rules are not tied to generated provisions. `coverage.py` reports it as `L4_partial_unlinked`.
- **L5 counts** the 7 laws imported by `TaxMandate` (CE, CC, CP, LGT, IRPF, RIRPF, IVA). `BillLint` imports several laws and proves lint results for five enacted amending acts; those are facts about each act's patch, not theorems over the laws themselves, so it does not count.

What the kernel does and does not check. It checks that generated data satisfies decidable properties: indexes are sorted and complete, cited places exist and are in force, coverage lists match worded subdivisions. It does not check that the parser read the BOE correctly, that a `Norm` captures the meaning of its quote, or that a fault is legally significant. Those rest on tests against the source XML and on human review (section 7).

## 2. The universe

Source: `results/coverage.json`, command `python3 tools/coverage.py`.

### BOE consolidated catalog

| Ámbito | Items | Vigente | Agotada |
|---|---:|---:|---:|
| Estatal | 8,878 | 6,865 | 2,013 |
| Autonómico | 3,629 | 3,180 | 449 |
| **Total** | **12,507** | **10,045** | **2,462** |

Consolidation state: 12,409 `Finalizado`, 98 `Desactualizado`.

Estatal vigente by rank, and current corpus coverage:

| Rango | Estatal vigente | In corpus |
|---|---:|---:|
| Constitución | 1 | 1 |
| Ley Orgánica | 175 | 5 |
| Ley | 768 | 13 |
| Real Decreto Legislativo | 32 | 3 |
| Real Decreto-ley | 270 | 0 |
| Decreto-ley | 2 | 0 |
| Acuerdo Internacional | 240 | 0 |
| Real Decreto | 2,738 | 9 |
| Decreto | 107 | 0 |
| Orden | 1,735 | 0 |
| Resolución | 552 | 0 |
| Circular | 118 | 0 |
| Instrucción | 101 | 0 |
| Acuerdo | 24 | 0 |
| Reglamento | 2 | 0 |
| **Total** | **6,865** | **31** |

The corpus holds 32 laws: 31 estatal vigente (0.45% of 6,865) plus `LRJPAC1992`, which is agotada and kept as a citation target. The 31 include `LOPD1999`, which the catalog marks vigente (vigencia not exhausted) although LO 3/2018 replaced most of it.

By decade of the disposition date, estatal items peak in the 2010s (2,505) and 2020s so far (2,049); autonómico items peak in the 2000s (1,069) and 2010s (1,038). The oldest estatal item dates from the 1830s. Full table: `universe.by_decade`.

Autonómico items by community range from 381 (Cataluña) to 39 (one of the two Balearic department labels); the catalog uses two labels each for the Balearic Islands and the Valencian Community. Full table: `universe.autonomico_by_departamento`.

**Caveat.** "Vigente" here means `vigencia_agotada = N`. The catalog list does not include `estatus_derogacion`; per-law `/metadatos` does. `vigente` is an upper bound of "in force".

### Size of the universe (estimate)

Source: `results/coverage_sample.json`, a seeded random sample of 120 vigente norms per ámbito, sized from `/texto`.

| Stratum | Norms | Mean preceptos (95% CI) | Estimated preceptos |
|---|---:|---|---:|
| Corpus (measured) | 32 | n/a | 9,887 |
| Estatal vigente outside corpus | 6,834 | 23.28 (19.09 to 27.48) | 159,096 (130,461 to 187,798) |
| Autonómico vigente | 3,180 | 58.77 (47.21 to 70.32) | 186,889 (150,128 to 223,618) |

Arithmetic: norms times mean. Estatal vigente total, estimate: 9,887 + 159,096 = **about 169,000 preceptos** (140,000 to 198,000). Adding autonómico vigente: **about 356,000 preceptos**. The corpus today is about 5.9% of the estatal vigente preceptos (9,887 / 168,983), because it holds the largest codes, although it is 0.45% of the norms.

### What lies outside the BOE consolidated catalog

| Body of law | Where it lives | Access checked | Reuse terms checked | Plan |
|---|---|---|---|---|
| Regional regulations (decretos, órdenes autonómicas) | 17 regional gazettes | no | no | per-gazette survey before any ingestion (Phase 6) |
| Local ordinances | provincial gazettes, municipal sites | no | no | non-goal for now |
| EU law | EUR-Lex, Cellar | yes: Cellar SPARQL answered without registration | from the EUR-Lex legal notice via search results: Decision 2011/833/EU, CC BY 4.0 for consolidated texts, CC0 metadata | Phase 6, citation targets first |
| International treaties | 254 in the BOE catalog (240 vigente); others in the daily gazette | yes | BOE terms | Phases 3 and 6 |
| Non-consolidated dispositions | BOE daily gazette (`sumario` API) | yes: 194 items on 2026-12-10 | BOE terms | as citation targets only |
| Tribunal Constitucional | `hj.tribunalconstitucional.es`; judgments also in the BOE | site reachable | no notice found on the TC site; BOE copy under BOE terms | via BOE and `/analisis` only |
| Tribunal Supremo and other courts | CENDOJ | site reachable | CGPJ Reglamento 3/2010: licence and per-resolution fee for most reuse | out of scope without a licence |

Details and the exact wording of each term: [docs/data-sources.md](docs/data-sources.md).

## 3. Phases

Phases are ordered by legal hierarchy and by citation demand from laws already in the corpus. Each phase ends when its exit criteria hold in `results/coverage.json`. There are no dates.

Citation demand (from `citation_demand` in `results/coverage.json`): 387 out-of-corpus laws receive 1,320 mentions. Demand is concentrated: the top 25 targets take 34.1% of mentions, the top 100 take 62.7%, the top 200 take 85.8%. 261 of the 387 targets are cited by a single corpus law. 50 of the targets are agotada.

### Phase 0: Baseline (done)

- Full catalog fetch with a catch-up pass; `complete: true` recorded.
- `tools/coverage.py` computes levels, coverage, demand and drift.
- Exit: `catalog.complete == true`; `levels.counts` reported. Met.

### Phase 1: Close the references of the current corpus

Work:

1. Done: the reference pass records every article citation to a law outside the corpus in `results/external_citations.json` (963 citations to 257 statutes, 105 of them with a BOE id). That file counts only article-level citations ("artículo N de <statute>") and excludes amending provisions; `coverage.py` counts every mention of a numbered statute, which is why its total (1,320 to 387 laws) is higher. Remaining work: reconcile the two counts into one metric, and resolve the 96 numbered statutes that have no BOE id.
2. Ingest batch 1A as L1, then regenerate refs.
3. Ingest batch 1B as inactive citation targets, the way `LRJPAC1992` is kept today, so live citations to them become `refToInactive` faults.

Batch 1A, vigente, ranked by number of citing corpus laws, then citing provisions:

| BOE id | Citation | Citing laws | Citing provisions |
|---|---|---:|---:|
| BOE-A-2003-13813 | Ley 22/2003, Concursal (check repeal status first) | 8 | 14 |
| BOE-A-2006-20843 | Ley 36/2006, prevención del fraude fiscal | 7 | 18 |
| BOE-A-2002-24252 | RDLeg 1/2002, planes y fondos de pensiones | 7 | 14 |
| BOE-A-1985-12534 | Ley 16/1985, Patrimonio Histórico Español | 7 | 12 |
| BOE-A-2003-20331 | Ley 35/2003, Instituciones de Inversión Colectiva | 6 | 28 |
| BOE-A-2003-21614 | Ley 47/2003, General Presupuestaria | 6 | 27 |
| BOE-A-2002-25039 | Ley 49/2002, entidades sin fines lucrativos y mecenazgo | 6 | 19 |
| BOE-A-1991-14463 | Ley 20/1991, aspectos fiscales del REF de Canarias | 6 | 9 |
| BOE-A-2013-12632 | RDLeg 1/2013, derechos de las personas con discapacidad | 6 | 9 |
| BOE-A-2006-21990 | Ley 39/2006, autonomía personal y dependencia | 6 | 7 |
| BOE-A-1985-5392 | Ley 7/1985, Bases del Régimen Local | 5 | 14 |
| BOE-A-2013-12887 | Ley 19/2013, transparencia | 5 | 12 |
| BOE-A-2013-10074 | Ley 14/2013, emprendedores | 5 | 8 |
| BOE-A-1990-30735 | Ley 20/1990, régimen fiscal de cooperativas | 5 | 8 |
| BOE-A-2007-13022 | LO 8/2007, financiación de partidos políticos | 5 | 7 |
| BOE-A-1994-26003 | Ley 29/1994, Arrendamientos Urbanos | 5 | 7 |
| BOE-A-2020-4859 | RDLeg 1/2020, texto refundido de la Ley Concursal | 5 | 5 |
| BOE-A-1985-11672 | LO 5/1985, Régimen Electoral General | 5 | 5 |
| BOE-A-2012-14696 | RD 1619/2012, Reglamento de facturación | 4 | 20 |
| BOE-A-2015-3444 | Ley 3/2015, alto cargo de la AGE | 4 | 13 |
| BOE-A-2009-20375 | Ley 22/2009, financiación de las CCAA | 4 | 10 |
| BOE-A-2004-4214 | RDLeg 2/2004, Haciendas Locales | 4 | 6 |
| BOE-A-2007-12946 | Ley 15/2007, Defensa de la Competencia | 4 | 6 |
| BOE-A-2012-9716 | RD 1082/2012, Reglamento de IIC | 4 | 6 |

Batch 1B, agotada citation targets still cited by in-force text:

| BOE id | Citation | Citing laws | Citing provisions |
|---|---|---:|---:|
| BOE-A-2004-4456 | RDLeg 4/2004, texto refundido del Impuesto sobre Sociedades | 8 | 42 |
| BOE-A-1988-18764 | Ley 24/1988, Mercado de Valores | 8 | 16 |
| BOE-A-2011-17887 | RDLeg 3/2011, texto refundido de Contratos del Sector Público | 4 | 11 |
| BOE-A-2004-14600 | RD 1777/2004, Reglamento del Impuesto sobre Sociedades | 4 | 8 |
| BOE-A-1985-9680 | Ley 13/1985, coeficientes de inversión | 3 | 7 |
| BOE-A-1986-7900 | Ley 11/1986, Patentes | 3 | 4 |
| BOE-A-1988-18845 | Ley 26/1988, Disciplina de Entidades de Crédito | 3 | 4 |
| BOE-A-1990-6396 | RDLeg 339/1990, Tráfico | 3 | 4 |

Batches 1A and 1B together take 494 of the 1,320 external mentions (37.4%). Arithmetic: 367 + 127 = 494.

Exit criteria:

- every citation to an out-of-corpus law is recorded (new field in `results/coverage.json` equals `statute_mentions_external`);
- all 32 laws of batches 1A and 1B are at L1;
- `citation_demand.statute_mentions_external` is at most 826 (1,320 minus 494) after regenerating, measured against the same snapshot;
- `RGRVA`, `RGRST` and `RGR` reach L2. They are the closest today: external mentions 2, 5 and 6 (to 2, 2 and 4 laws), unresolved mentions 7, 7 and 4. Their remaining targets are added to the batch if 1A and 1B do not cover them; unresolved targets that are not in the catalog are added as inactive targets from the gazette text.

### Phase 2: Constitutional block and primary codes

Ordered by hierarchy: all Leyes Orgánicas (170 not yet in corpus) and all Reales Decretos Legislativos (29 not yet in corpus), because textos refundidos are where most codified statute law lives. Batch 2A, by demand from the corpus:

| BOE id | Citation |
|---|---|
| BOE-A-1980-21166 | LO 8/1980, Financiación de las CCAA (LOFCA) |
| BOE-A-2012-5730 | LO 2/2012, Estabilidad Presupuestaria |
| BOE-A-2007-6115 | LO 3/2007, igualdad efectiva de mujeres y hombres |
| BOE-A-1982-11196 | LO 1/1982, derecho al honor, intimidad y propia imagen |
| BOE-A-2015-11724 | RDLeg 8/2015, Ley General de la Seguridad Social |
| BOE-A-2015-11719 | RDLeg 5/2015, Estatuto Básico del Empleado Público |
| BOE-A-2010-10544 | RDLeg 1/2010, Ley de Sociedades de Capital |
| BOE-A-2000-15060 | RDLeg 5/2000, Infracciones y Sanciones en el Orden Social |
| BOE-A-1996-8930 | RDLeg 1/1996, Propiedad Intelectual |

Precondition: the build sharding of section 4 is in place before the corpus passes about 250 laws.

Exit criteria: `corpus.estatal_vigente_by_rango["Ley Orgánica"].in_corpus == 175` and `["Real Decreto Legislativo"].in_corpus == 32`; every new law at L1; L2 count at least 50% of in-scope laws.

### Phase 3: All primary estatal legislation

All vigente `Ley` (768), `Real Decreto-ley` (270), `Decreto-ley` (2) and `Acuerdo Internacional` (240). Exit: those four ranks fully at L1; `statute_mentions_external` counts only citations to regulations, EU acts and non-consolidated texts.

### Phase 4: Estatal regulations

All vigente `Real Decreto` (2,738), `Decreto` (107), `Orden` (1,735), `Resolución` (552), `Circular` (118), `Instrucción` (101), `Acuerdo` (24), `Reglamento` (2). Order inside the phase by demand from Phases 1 to 3. Exit: `corpus.estatal_vigente_in_corpus == corpus.estatal_vigente_universe` (6,865 today) at L1, and at least 90% of them at L2.

### Phase 5: Autonómico law in the BOE catalog

3,180 vigente items, community by community. Each community gets its own Lean library (the analogue of `States/` in lean-us-law). Exit: per-community L1 at 100% of its vigente catalog items, L2 measured against estatal plus same-community law.

### Phase 6: Beyond the catalog

EU acts as citation targets through Cellar (GDPR first: 206 mentions), regional regulations after the per-gazette terms survey, non-consolidated BOE texts as citation targets. Exit criteria are set per source once its access and terms are verified.

### Semantic tracks (run alongside Phases 1 to 4)

| Track | Next target | Exit |
|---|---|---|
| L3 | LGT, then IRPF and ET | `Coverage.complete` for every in-force provision of each law |
| L4 | link `TaxCalc` to `EsLaw.Laws.IRPF` | `coverage.py` reports `L4 == 1` |
| L4 | social security contributions and benefits (RDLeg 8/2015, after Phase 2) | computable model with proved bounds |
| L5 | deadlines across LPACAP, LJCA, LEC | theorem over `Loc`s of 3 laws |

## 4. Scaling engineering

All measurements: [docs/coverage-method.md](docs/coverage-method.md#build-measurements). Machine: 28 threads, Lean v4.36.0.

### Measured today

These figures were measured on the corpus before the citation fixes that raised proved references from 4,538 to 6,346, so Refs modules are now larger than the totals below. The per-precepto and per-reference rates still apply.

- Cold `lake build`: 60.9 s wall, 191 jobs, peak child RSS 4,514 MB.
- One law module compiled alone: `LGob` (34 preceptos) 1.12 s, `CE` (184) 4.08 s, `LGT` (335) 7.84 s, `LOPJ` (790) 17.41 s, `CC` (2,076) 40.08 s and 4,508 MB.
- Fit over those modules: **0.91 s + 19.1 ms per precepto**, **501 MB + 1.94 MB per precepto**.
- Generated L1 source: 247.5 bytes per precepto. Refs: 98.5 bytes per reference. L1 `.olean`: 1,329 bytes per precepto.
- Hub modules: `EsLaw/Faults.lean` (243 faults when measured; 253 now) takes 11.3 s wall, 20.7 s CPU, 2,371 MB, and imports every law. `EsLaw.lean` imports every module.
- Cached BOE XML: 53.9 MB for 34 laws. Tracked working tree: 5.3 MB.

### Extrapolation to the estatal vigente corpus (estimate)

Assumes the linear fit holds and one module per law. 6,865 laws, about 168,983 preceptos.

| Quantity | Arithmetic | Estimate |
|---|---|---|
| L1 compile CPU | 6,865 × 0.91 s + 168,983 × 0.0191 s | 9,475 s, about 2.6 CPU hours |
| Ideal wall on 28 threads | 9,475 / 28 | about 5.6 min, before hub modules |
| L1 Lean source | 168,983 × 247.5 B | about 42 MB |
| L1 `.olean` | 168,983 × 1,329 B | about 225 MB |
| BOE XML cache | 6,834 × 171,191 B + 53.9 MB | about 1.2 GB |
| Faults (if density stays 253 per 9,931 preceptos) | 168,983 × 253 / 9,931 | about 4,300 faults |

Two thirds of the CPU estimate (6,247 of 9,475 s) is per-module fixed cost, so many small laws cost more than their size suggests. Adding autonómico vigente adds about 6,500 CPU s (3,180 × 0.91 + 186,889 × 0.0191).

### What breaks first

1. **Hub modules.** `Faults.lean` and the root `EsLaw.lean` import every law. Any regenerated law invalidates them, and `Faults.lean` grows with the fault count, about 17 times today's size by the estimate above. This breaks incremental builds long before kernel time is a problem.
2. **CI time and memory.** A cold rebuild of about 2.6 CPU hours does not fit one CI job per commit. Peak memory per module is bounded by the largest law (CC, 4.5 GB), but 28 parallel workers on large laws can exceed a CI runner. lean-us-law reports about 30 GB with ten workers for its full build.
3. **Git churn.** 42 MB of generated source is manageable once, but BOE updates touch many laws (next section), and every regeneration rewrites files.
4. **Kernel reduction per law is not the bottleneck.** It is linear per precepto, and the largest law we have seen (CC, 2,076 preceptos) compiles in 40 s. The sample max is 175 preceptos for estatal and 364 for autonómico.

### Mitigations, in order

1. Split faults into per-law `EsLaw/Faults/<code>.lean` modules; keep a thin aggregate that only the audit imports. Remove the all-import root from the default target.
2. Shard into Lake libraries by scope and rank (for example `EsLawEstatalLO`, `EsLawEstatalRD`, one per community), so a change rebuilds one shard and its dependents.
3. Regenerate only laws whose content hash changed (section 5). Keep generator output byte-stable.
4. Cache `.olean` builds in CI keyed by toolchain and module hash; publish built shards as release artifacts.
5. Above Phase 3, move generated `EsLaw/Laws/*` and `EsLaw/Refs/*` out of the main repo into a generated-data repo or release artifacts pinned by snapshot id. The hand-written kernel, generators, rules and theorems stay here.

## 5. Keeping up with change

Measured churn (`drift.catalog_churn`): 54 catalog items updated on the snapshot day, 139 in the last 7 days, 662 in the last 30 days. 15 corpus laws were updated in the last 30 days. 3 cached corpus laws already differ from upstream (`LRJSP`, `ET`, `LOPJ`).

`fecha_actualizacion` alone is a weak signal: 12,343 of 12,507 items carry an update stamp from the last 365 days, which suggests bulk metadata touches. Drift detection must compare content, not stamps.

Plan:

1. **Detect.** A scheduled job calls the catalog with `from=<last run>` and lists changed BOE ids. For each id in the corpus it fetches `/metadatos` and `/texto`, hashes the normalized text per block, and compares with the stored hashes.
2. **Pin.** A snapshot is a manifest: for every law, BOE id, `fecha_actualizacion`, and SHA-256 of each cached XML. The manifest is committed; generated Lean modules and results record the snapshot id. Reproducing a build means fetching that manifest's texts.
3. **Carry the update date.** The BOE terms require stating the last update date and preserving update metadata. Every generated module header and every export row must carry the law's `fecha_actualizacion` and the attribution sentence. Today the headers carry the BOE id and ELI but not the date.
4. **Point-in-time versions.** Verified in `data/boe/`: each `<bloque>` in `/texto` holds one `<version>` per wording, with `id_norma` (the amending law), `fecha_publicacion` and `fecha_vigencia`. The 32 corpus texts hold 20,778 versions for 9,887 preceptos. `CE` block `a135` has the 1978 and 2011 wordings. A later kernel extension can index `Sec` by version, so a theorem can state "as in force on date D". The block endpoint `/texto/bloque/{id}` returns all versions of one block, which makes incremental updates cheap.
5. **Review.** A drift PR shows changed provisions, new or lost refs, and new or closed faults, so a reviewer sees the legal change and not a file diff.

## 6. Semantic layer strategy

L3 and L4 do not scale by hand. The CE has 571 `Norm`s for 184 preceptos, and only 57 of them are hand-curated; the other 514 come from a keyword classifier. At that density the estatal vigente corpus would need on the order of 500,000 rules (168,983 × 571 / 184, estimate).

1. **Deterministic extraction first.** Deadlines ("en el plazo de diez días"), amounts, percentages, actor phrases ("la Administración tributaria", "el contribuyente"), and modal verbs ("deberá", "podrá", "queda prohibido") are regular in Spanish statutory drafting. A pattern extractor proposes `Norm` skeletons with `kind`, `when`, `amt`, `who`.
2. **LLM-assisted drafting under kernel checks.** A model may draft `Norm`s, but generated modules only keep a rule if (a) `quote` is a verbatim substring of the BOE text of its `Loc` (checked by `tools/rules_check.py` on the generated module), (b) every `refs` entry is a valid `Loc` (`Coverage.ok`), (c) every official subdivision has an item (`Coverage.spans`), and (d) the item is marked with its basis, so drafted rules are never counted as curated. The kernel then proves coverage. Fidelity of meaning is still a reading claim.
3. **Human legal review.** Each L3 law needs a review by someone with Spanish legal training. Review records go in the repo next to the rules, with reviewer and snapshot id. Reading-based claims are labelled as readings, never as proved, and need a second reading, as in lean-us-law.
4. **Where executable semantics pay off first.** Domains with numbers, dates and closed formulas, where a wrong reading has a measurable cost and tests exist in official tables:
   - tax (IRPF already started; IVA rates and IS next), because the BOE publishes scales and the AEAT publishes worked examples;
   - social security contributions and benefits (RDLeg 8/2015), for the same reason;
   - procedural deadlines (LPACAP, LJCA, LEC), because day-counting rules (hábiles, August) are precise and errors lose cases;
   - penalties (LGT sanctions, LISOS, CP penalty ranges), because they are bounded numeric ranges.

## 7. Contribution model

| Level | What a contributor can pick up | Skills needed |
|---|---|---|
| L0 | fix catalog edge cases, alias collisions, unresolved citations listed in `citation_demand.top_unresolved` | Python |
| L1 | add a law from a phase batch to `tools/corpus.py`, fix parser cases it breaks | Python, BOE XML |
| L2 | resolve external citations, add citation patterns, review new faults | Python, some legal reading |
| L3 | draft and review `Norm`s for one law | legal training plus Lean basics |
| L4 | build a computable model for one scope and prove properties | Lean |
| L5 | state and prove cross-statute theorems | Lean, legal training |

Review rules:

- Generated files change only through generators. A PR that edits `EsLaw/Laws/*`, `EsLaw/Refs/*` or `EsLaw/Faults.lean` by hand is rejected.
- A new fault states its basis: proved, mechanical, or reading. Reading faults need a second reviewer.
- A new `Norm` needs a verbatim quote and a reviewer who did not draft it.

What CI must enforce:

1. `lake build` and `tools/audit.sh` (every declaration: no `sorry`, no `native_decide`, no axiom beyond `propext`, `Classical.choice`, `Quot.sound`). In CI today.
2. Regenerating from the pinned snapshot gives byte-identical generated files (`tools/pipeline.sh --check`). In CI today.
3. `python3 tools/coverage.py --allow-partial` runs, and level counts in `results/coverage.json` never decrease without a note in the PR.
4. Generated modules carry BOE id, update date and attribution. Done in the generator; covered by step 2.
5. Quotes and hand-written figures match the BOE text: `tools/rules_check.py`, `tools/taxcalc_ground.py`, `tools/audit_grounding.py`. In CI today.

Step 3 is not in CI yet: `coverage.py` needs the full catalog, which is fetched from the BOE and is not pinned.

## 8. Relation to lean-us-law

`lexifina/lean-us-law` is CC0-1.0 and describes itself as "US federal and state law in force, in Lean 4 · Part of global law". This project adapted its kernel design (`Sec`, `Loc`, `Ref`, `Norm`, `Coverage`, `Fault`) for Spanish structure and statuses. Conventions worth adopting:

- a `REPRODUCE.md` that rebuilds every generated layer from official sources (here: `tools/pipeline.sh` and the pinned snapshot, described in `CONTRIBUTING.md`);
- a `tests/` directory with mechanical test results for the build (proof mutations, quote fidelity, broken references) and for the law;
- fault labels proved, mechanical, reading, with second reading for reading faults;
- `results/SCHEMA.md` and multi-format exports;
- per-sub-jurisdiction directories (their `States/`, our communities in Phase 5).

Whether to join the "global law" family is a maintainer decision; this roadmap does not assume it.

## 9. Risks and non-goals

Risks:

- **Parser fidelity.** The kernel proves facts about the generated data, not about the BOE. A parser bug produces a proved falsehood about the law. Mitigation: per-law tests against the source XML and byte-stable regeneration.
- **"Vigente" is not "in force".** The catalog flag is an upper bound (section 2). Laws must be checked against `/metadatos` before labelling.
- **Citation detection is a lower bound.** Unnumbered and anaphoric citations are missed, so L2 can be met while some citations remain unchecked.
- **Upstream change.** BOE identifiers, block ids and XML shape can change. Snapshots and hashes limit the damage; they do not prevent it.
- **Reuse terms.** Terms can change. CENDOJ terms already restrict bulk reuse.
- **Review capacity.** L3 and above need legal reviewers. Without them, those levels stay small.

Non-goals and claims the project will not make:

- It is not an official source. Consolidated texts are "de carácter meramente informativo"; only the gazette edition is authentic. The project is not sponsored by or affiliated with the BOE.
- It does not give legal advice. A proved theorem is a statement about a model of the text.
- "All Spanish law" is open-ended: regional regulations, local ordinances, EU law, treaties and case law have no single source. This roadmap covers the BOE consolidated catalog fully and treats the rest as sources to verify one by one.
- It will not ingest CENDOJ case law in bulk without a licence.
- It will not claim a law is "formalized" without naming the level.

## 10. Resumen en español

Este proyecto formaliza legislación española en Lean 4 a partir de los datos abiertos del BOE. El catálogo de legislación consolidada contiene **12.507 normas** (8.878 estatales, 3.629 autonómicas; 10.045 con vigencia no agotada). El corpus actual tiene **32 normas**, el 0,45% de las 6.865 normas estatales vigentes, pero cerca del 5,9% de sus preceptos (estimación: unos 169.000 preceptos estatales vigentes).

Niveles de formalización, comprobables por máquina: L0 catalogada (12.507), L1 estructura verificada por el kernel (32), L2 referencias cerradas (0: las 32 citan normas fuera del corpus), L3 normas hohfeldianas con cobertura completa (2: la Constitución, en su mayor parte clasificada automáticamente, y la Ley del Gobierno, revisada a mano; la LOTC está a medias), L4 semántica ejecutable enlazada (0; IRPF parcial), L5 teoremas entre leyes (7).

Fases: 0) línea base (hecha); 1) cerrar las referencias del corpus actual con las 32 normas más citadas; 2) todas las leyes orgánicas y reales decretos legislativos; 3) toda la legislación estatal con rango de ley y tratados; 4) reglamentos estatales; 5) normas autonómicas del catálogo del BOE; 6) fuentes fuera del catálogo tras verificar sus condiciones de reutilización.

El cuello de botella no es el kernel sino los módulos centrales que importan todo, el tiempo de CI (unas 2,6 horas de CPU estimadas para todo lo estatal) y el volumen de cambios. El proyecto no es una fuente oficial: los textos consolidados tienen carácter meramente informativo. Basado en datos de la Agencia Estatal Boletín Oficial del Estado (https://www.boe.es).
