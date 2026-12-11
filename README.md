<img src="assets/icon.svg" width="64" height="64" alt="">

# Ley Probada: Spanish Law in Lean 4

Live at **[leyprobada.mejiasdev.com](https://leyprobada.mejiasdev.com)**.

Spanish legislation as Lean 4 data, with machine-checked proofs about its structure, cross-references, rules, and one tax. The corpus is generated from the consolidated texts of the official **BOE Open Data** API (`boe.es/datosabiertos`). The project is modelled on [lexifina/lean-us-law](https://github.com/lexifina/lean-us-law).

Every theorem is checked by Lean 4's kernel (`v4.36.0`). `tools/audit.sh` checks all project declarations (25,539 today): none uses `sorry` or `native_decide`, and the only axioms any of them depend on are Lean's standard `propext`, `Classical.choice`, and `Quot.sound`.

> **Not an official source, not legal advice.** Basado en datos de la Agencia Estatal Boletín Oficial del Estado ([boe.es](https://www.boe.es)). The texts used are consolidated texts "de carácter meramente informativo"; only the BOE gazette edition is official. The corpus is a snapshot: each law's consolidated text was last updated by the BOE between 2025-12-18 and 2026-12-04 (per-law dates in [`data/boe-snapshot.manifest.json`](data/boe-snapshot.manifest.json)). A proof here establishes a property of this project's formal model of a text. It does not establish how a court or the tax administration applies that text. See [NOTICE](NOTICE).

Where this is going: [ROADMAP.md](ROADMAP.md). How to contribute: [CONTRIBUTING.md](CONTRIBUTING.md).

---

## What is in the repository

| Library | What it contains | Scale |
|---|---|---|
| **`EsLaw` structure** (`EsLaw/Const/CE.lean`, `EsLaw/Laws/*.lean`) | 32 laws as Lean values: the Constitución, 13 core codes, 16 tax statutes and reglamentos, and 2 repealed laws kept as citation targets. Each law has a kernel-checked `Index`. | 9,931 provisions (9,290 in force), 29,778 subdivisions |
| **`EsLaw.Refs`** (`EsLaw/Refs/*.lean`) | Cross-references between corpus laws. Each is proved to join an existing source to a destination that exists and is in force (`Ref.all_sound`). | 6,346 references |
| **`EsLaw.Faults`** (`EsLaw/Faults.lean`) | Defects found in the texts: reference, numbering, wording, logic, and outdated. | 253 faults: 35 proved in the kernel, 218 recorded |
| **`EsLaw.Rules`** (`EsLaw/Rules/*.lean`) | Hohfeld-style `Norm` rules (kind, bearer, content, conditions, exceptions, deadlines, cited places, verbatim quote) per subdivision. | 3 laws, 936 rules (table below) |
| **`TaxCalc`** (`TaxCalc/`, `lake exe taxcalc`) | Executable IRPF calculator (Ley 35/2006, tax year 2026) in exact euro-cent arithmetic, with proved properties. | 36 statutory figures checked against the BOE text |
| **`TaxMandate`** (`TaxMandate/`) | A statutory model of when Spanish law requires an IRPF or IVA payment, with boundary cases. | 110 in-force places across 7 laws |
| **`TitleX`** (`TitleX/`) | A model of constitutional reform (Arts. 166 to 169 CE) under two readings. | 4 enacted reforms checked |
| **`BillLint`** (`BillLint/`) | A linter for amendment instructions, run as kernel proofs over the corpus. | 5 enacted amending acts replayed: 24 faults, 22 true by manual review |
| **Web app** (`web/`) | The site: fault explorer, IRPF calculator, and pages for each library. Go backend, React frontend, no database. | |

### What a proof here does and does not show

- **Shown by the kernel:** the generated data has the stated decidable property. For example: this citation's destination exists and its status is in force; this article has two subdivisions with the same designation; this tax function never exceeds the taxable base.
- **Checked by scripts, not by the kernel:** that quotes and hand-written figures appear verbatim in the BOE text (`tools/rules_check.py`, `tools/taxcalc_ground.py`, `tools/audit_grounding.py`), and that the generated files match the pinned snapshot (`tools/pipeline.sh --check`).
- **Not checked by anything:** that the parser read the BOE XML correctly, that a citation points to the provision its author meant, that a rule's classification is the right legal reading, or that a fault matters legally. No lawyer has reviewed the readings.

---

## Faults found

Browse them in [results/index.html](results/index.html), [REPORT.md](REPORT.md), or [results/faults.csv](results/faults.csv). Every fault states its source.

| Kind | Count | Basis | Examples |
|---|---:|---|---|
| `refToInactive` | 29 | Proved in Lean | LJCA Arts. 87 and 87 ter cite Art. 10.8 and Art. 11.1.i, both annulled by the Tribunal Constitucional. LOTC Art. 46 cites Art. 45, repealed in 1984. Five LECrim provisions and LOPJ DA 1.ª cite the repealed LOPJ Art. 110. LOPJ Arts. 468 and 535 cite the repealed Ley 30/1992. |
| `danglingRef` | 2 | Proved in Lean | Código Civil Art. 80 cites LEC Art. 954, which does not exist in Ley 1/2000. LOTC Art. 73 cites Art. 59.3, which does not exist. |
| `duplicateDesignation` | 3 | Proved in Lean | LOPJ Art. 468 bis has two apartados numbered `1`. IRPF Art. 32.2.1.º repeats letters `a)` and `b)`. |
| `punctuation` | 1 | Proved in Lean | Unbalanced parenthesis in the RGAT annex. |
| `heldUnconstitutional` | 43 | Recorded: Tribunal Constitucional ruling in the BOE análisis | Provisions still in the consolidated text that the Tribunal Constitucional declared unconstitutional and void. |
| `staleName` | 162 | Recorded: text pattern | Live provisions that state amounts in pesetas, cite repealed laws (IRNR cites two repealed 2004 texts in 17 articles), or name abolished bodies. |
| `conflictingDefinition` | 9 | Recorded: definition comparison | "valor de mercado" and "administraciones públicas" are defined differently across laws. These are scoped definitions; whether any is a defect is a reading. |
| `expired` | 3 | Recorded: text pattern | Live obligations whose deadline passed (LRJSP DA 4.ª, LCSP DA 32.ª and DA 50.ª). |
| `extraWord` | 1 | Recorded: text pattern | LOPJ Art. 620 bis is headed "Artículo Artículo seiscientos veinte bis". |

Measured precision, by reading each fault against the BOE text: all faults of every kind except `staleName` were reviewed (one `conflictingDefinition` is doubtful); 46 of 162 `staleName` faults were sampled and all 46 were correct.

### Known gaps

The totals count only what the pipeline understood. `results/summary.json` (`gaps`) measures the rest:

- Of 15,738 citations detected, 7,287 resolve to a corpus law and 3,209 are bare article numbers assumed to mean the same law. 963 cite a law outside the corpus (ranked in [`results/external_citations.json`](results/external_citations.json)), 201 are anaphoric ("dicha Ley"), and 497 use forms the resolver does not attempt. 754 more sit in amending provisions that are not scanned.
- The parser does not read 168 list lines (primed letters such as `a´)`), and 40 provisions restart a list after a lead-in, which mis-nests later items. A subdivision's stored text is its first paragraph only.
- 8 Tribunal Supremo annulments have no fault kind yet.
- Three laws (LRJSP, ET, LOPJ) changed in the BOE after the snapshot. `python3 tools/snapshot.py remote` reports this.

---

## Rules (`EsLaw.Rules`)

| Law | Provisions | Items curated / automatic / unread | Rules |
|---|---:|---|---:|
| Constitución Española | 184 | 43 / 499 / 0 | 571 |
| Ley 50/1997, del Gobierno | 34 | 210 / 0 / 0 | 274 |
| LO 2/1979, del Tribunal Constitucional | 116 | 76 / 0 / 249 | 91 |

Each item records its basis: `curated` (a person read the text), `auto` (keyword heuristic, Constitución only), or unread (`read := false`, no rules). The kernel proves that items cover every official subdivision in order (`Coverage.spans`), that cited places exist (`Coverage.ok`), that only read items carry rules (`Coverage.honest`), and the counts above. On a held-out sample of 40 automatic rules, 30 had the right kind and 26 the right bearer (one rater, not a lawyer).

`EsLaw/Rules/Theorems.lean` adds law-wide results, for example `lgob_caretaker_limits_withdraw_granted_powers`: each limit that Art. 21.4 and 21.5 of the Ley del Gobierno place on a caretaker Government withdraws a power the same law grants in ordinary times.

---

## IRPF calculator (`TaxCalc`)

```bash
# Built-in scenarios and the Art. 20 marginal-rate analysis
lake exe taxcalc

# A custom taxpayer (add --json for machine-readable output)
lake exe taxcalc --salary 45000 --ss 2900 --savings 5000 --children 2 --age 40
```

**Scope.** Individual filing by a resident of the common territory, tax year 2026: work income with Art. 19 expenses and the Art. 20 reduction, personal and family minimums (Arts. 56 to 60), the State scales (Arts. 63 and 66), savings scales, the DA 61.ª low-wage deduction, and the Art. 96 filing thresholds.

**Limits.** The regional half of the general scale is a stand-in: the model uses the Art. 65 scale for every taxpayer, because the scales each Comunidad Autónoma approves are not in the corpus. So results are exact for the model, not for a real resident of any region. Also not modelled: joint filing, regional deductions, base reductions (Arts. 51 to 55), Art. 68 deductions, foral regimes, and withholdings. The full list is in [`TaxCalc/Irpf.lean`](TaxCalc/Irpf.lean).

Proved in [`TaxCalc/Theorems.lean`](TaxCalc/Theorems.lean) and [`TaxCalc/Liquidacion.lean`](TaxCalc/Liquidacion.lean):

- `applyScale_monotone`, `totalTax_le_taxableBases`, `totalTax_le_rate_bound`: the tax grows with the base, never exceeds it, and is at most 24,50% plus the top regional rate on the general base, plus 30% on the savings base.
- `boe_scales_valid`, `boe_tables_exact_milestones`: the scales reproduce every cumulative figure printed in the BOE tables, to the cent.
- `universal_positive_cuota_integra_above_minimo`: the tax before deductions is positive whenever the general base exceeds the personal minimum. After the DA 61.ª deduction this is false in general (`da61_zero_tax_above_minimo`); `universal_positive_cuotaResultante_above_minimo` states the condition under which it still holds.
- `art20_taper_elevated_marginal_rate`: going from 18.400 € to 18.500 € gross raises the tax before deductions by 66,00 €, an effective marginal rate of 66%, because the Art. 20 reduction is withdrawn. `art20_da61_combined_marginal_rate` gives the rate once the DA 61.ª deduction is also withdrawn.
- `smi_worker_zero_tax`: a worker earning 15.876 € gross with 1.024 € of Social Security (the minimum wage that the 2024 wording of Art. 20 targets) owes no IRPF and need not file.

The Go calculator on the site (`web/irpf`) is a separate implementation. A test compares it to 333 vectors produced by the Lean binary, to the cent.

---

## Other libraries

**`TaxMandate`.** A "mandate" is a defined proposition built from in-force flags in the corpus, hand-written statutory tests, and a `TaxCalc` amount. It has no notion of culpability or violation. Results include `universal_typical_wage_earner_mandate`, `typical_median_spaniard_mandate`, and `universal_iva_consumer_mandate`. Boundary cases show that nationality alone and zero income create no IRPF or IVA mandate (`spanish_nationality_alone_not_sufficient`), and that the 22.000 € filing exemption is not a tax exemption: an 18.400 € worker need not file but owes 1.006,99 € (`below_22k_exempt_from_filing_but_owes_irpf`). Of the 27 links between provisions, 9 name their destination in the BOE text and 18 are asserted by the author.

**`TitleX`.** `art167_cannot_directly_touch_protected` proves that no single Art. 167 reform can amend a part protected by Art. 168. `literal_reading_two_step_loophole` proves that, under a literal reading, two Art. 167 reforms can: the first removes the protection, the second amends the part. `entrenched_reading_blocks_loophole` proves that a reading which treats Art. 168 as self-protecting blocks this, and `literal_and_entrenched_readings_diverge` proves the two readings differ. Which reading is correct is a doctrinal question the model does not settle. `historical_reforms_valid` checks the reforms of 1992, 2011, 2024, and 2026 as valid Art. 167 reforms.

**`BillLint`.** Checks amendment instructions in Lean's kernel. It models an amending act as a patch over the provisions and live cross-references it touches, and reports: targets that are missing or not in force, duplicate and skipped designations, references the act breaks (by suppression, deletion, or renumbering without a concordance), new citations to places that do not exist or are not in force after the whole act, and a few wording slips.

`tools/bill_parse.py` turns Spanish instructions ("Se modifica el apartado 2 del artículo 5…") into operations and counts the forms it does not handle instead of guessing. `tools/bill_replay.py` replays five enacted acts against the corpus as it stood before each one, rebuilt from the BOE's version history. The `BillLint.Replay` modules prove the exact fault list for each with `decide +kernel`.

| Act | Instructions found | Parsed | Faults | True | False |
|---|---:|---:|---:|---:|---:|
| LO 1/2015 (Código Penal) | 265 | 243 | 6 | 6 | 0 |
| LO 7/2015 (LOPJ, LJCA, LEC) | 136 | 135 | 5 | 4 | 1 |
| RD 1512/2018 (RIVA, RGAT) | 21 | 20 | 5 | 5 | 0 |
| Ley 2/2023 (control) | 4 | 4 | 0 | | |
| LO 1/2025 (LOPJ, LEC, LECrim, LJCA, Código Civil) | 228 | 216 | 8 | 7 | 1 |

Each fault was read against the pre-act text and the act; the verdicts and reasons are in `tools/bill_review.py`. Nine of the 22 true faults are broken references that are still in force today and would have been caught before enactment, for example LJCA Art. 10 citing Arts. 99 and 101 (LO 7/2015) and LECrim Art. 746 citing Art. 786 bis (LO 1/2025).

Limits: the proofs establish what the linter computes on the parsed patch. They do not establish that the parser read the act correctly, that the reconstructed pre-act state is complete, or that a fault matters legally. For the largest acts the result is proved separately for independent groups of provisions; the claim that the groups together equal the whole-act result is argued in the module text, not proved. No pending bill has been linted. `DemoOriginal` and `DemoRevised` remain as a synthetic example (7 planted defects, then 0).

---

## Build and reproduce

Requirements: [elan](https://github.com/leanprover/elan) (Lean 4), Python 3.14 (standard library only). For the web app: Go and Node.js.

```bash
# 1. Regenerate every derived file from the pinned BOE snapshot, offline,
#    and fail if anything differs from what is committed
tools/pipeline.sh --check

# 2. Check all proofs and audit the trust base
lake build
tools/audit.sh

# 3. Check quotes and hand-written figures against the BOE text
python3 tools/rules_check.py
python3 tools/taxcalc_ground.py
python3 -I tools/audit_grounding.py

# 4. Run the pipeline tests
python3 -m unittest discover -s tests
python3 -m unittest discover -s tests/rules
python3 -m unittest discover -s tests/taxcalc
python3 -m unittest discover -s tests/bill

# 5. Build and test the web app
cd web
npm ci && npm run build:ssr
go vet ./... && go test ./...
```

The snapshot lives in `data/boe-snapshot.tar.xz` (3 MB) with a checksum manifest. `tools/pipeline.sh` unpacks it when `data/boe/` is absent and makes no network requests.

To refresh from the BOE, run `python3 tools/boe_fetch.py` and then `tools/pipeline.sh`. This replaces the pinned snapshot, and every generated file and total can change. To add a law, add one entry to `tools/corpus.py`, fetch it with `python3 tools/boe_fetch.py <BOE-ID>`, and run `tools/pipeline.sh`.

Coverage against the full BOE catalog (12,507 norms): `python3 tools/coverage.py --fetch` writes [`results/coverage.json`](results/coverage.json).

---

## License

Code, proofs, and models: [Apache License 2.0](LICENSE). Legislative data: reused under the BOE conditions described in [NOTICE](NOTICE). The web app started from the Laravel for Go starter (MIT, [`web/LICENSE.md`](web/LICENSE.md)).
