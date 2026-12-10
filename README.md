<img src="assets/icon.svg" width="64" height="64" alt="">

# Ley Probada: Spanish Law in Lean 4 (`EsLaw`, `BillLint`, `TitleX`, `TaxCalc`, `TaxMandate`)

Live at **[leyprobada.mejiasdev.com](https://leyprobada.mejiasdev.com)**.

Formal structural, cross-reference, semantic, fiscal, and constitutional verification of **Spanish legislation in force** in **Lean 4**, modelled on [lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) and generated directly from the official **BOE Open Data** consolidated legislation API (`boe.es/datosabiertos`).

Every structural, reference, rule-coverage, bill-linting, tax-calculation, tax-mandate, and constitutional-amendment theorem is checked directly by **Lean 4's kernel (`v4.36.0`)** with zero `sorry`, zero `native_decide`, and zero custom axioms (`tools/audit.sh`).

---

## Verified Totals

| Library / Layer | What is Verified | Scale |
|---|---|---|
| **`EsLaw` Structure** (`EsLaw/Const/CE.lean`, `EsLaw/Laws/*.lean`) | **32 Spanish statutes** (Constitución Española + 14 core codes + **16 Spanish tax statutes & reglamentos** + 2 repealed citation targets) + verified per-law `Index` | **9,931** provisions (**9,290** in force), **29,678** subdivisions |
| **`EsLaw.Refs`** (`EsLaw/Refs/*.lean`) | Every live cross-reference proved sound (`Ref.all_sound`) | **4,538** live cross-references |
| **`EsLaw.Rules.CE`** (`EsLaw/Rules/CE.lean`) | Complete Hohfeldian `Norm` decomposition + verbatim BOE quotes + `Coverage.ok` & `Coverage.complete` proofs for the entire Constitución Española | **184 / 184** CE preceptos, **542** items, **571** `Norm` rules, **58** verified intra-CE `Loc` refs |
| **`EsLaw.Faults`** (`EsLaw/Faults.lean`) | Structural, reference, numbering, wording, logic, and outdated faults | **243** faults (**36** proved in Lean's kernel, **207** recorded from BOE/TC & semantic checks) |
| **`TaxCalc`** (`TaxCalc/`, `lake exe taxcalc`) | Executable & formally verified **Spanish IRPF (Ley 35/2006)** calculator grounded in live 2026 BOE XML | Exact integer euro-cent arithmetic, universal monotonicity, non-confiscatoriness, strict positivity above minimum, plus axiom-free proof of the **66.00%** Art. 20 effective marginal-rate spike |
| **`TaxMandate`** (`TaxMandate/`) | Formal deontic & BOE-grounded proof of Spain's legal mandate to pay taxes (CE → CC → LGT → LIRPF/RIRPF & LIVA → LGT/CP enforcement) plus sharp boundary disproofs | **110** live BOE `Loc`s & **27** sound `Ref`s across **7** statutes; proves `universal_typical_wage_earner_mandate`, `typical_median_spaniard_mandate`, `universal_iva_consumer_mandate`, and disproves citizenship-alone taxation, zero-capacity taxation, under-€22k "no IRPF", and sovereign-citizen opt-out |
| **`BillLint`** (`BillLint/`) | Pre-enactment linter for Spanish *Proyectos de Ley* (`DemoOriginal` → 7 proved defects; `DemoRevised` → `[]` proved) + Cortes Generales bill fetcher | **7 → 0** faults proved by `decide +kernel`; 22 XV Legislatura bills fetched |
| **`TitleX`** (`TitleX/`) | Formal analysis of Title X CE (Arts. 166–169): Spain's counterpart to Kurt Gödel's 1947 constitutional loophole | Proves `literal_reading_two_step_loophole`, `entrenched_reading_blocks_loophole`, `art169_emergency_lock`, `no_popular_initiative`, and all 4 enacted reforms (1992, 2011, 2024, 2026) |

---

## Key Findings Across Spanish Law (Core Codes + Spanish Tax Pack)

Browse interactively in [results/index.html](results/index.html) or inspect [REPORT.md](REPORT.md) and [results/faults.csv](results/faults.csv):

| Family | Kind | Count | Basis | Highlights |
|---|---|---:|---|---|
| `reference` | `danglingRef` | 2 | **Proved in Lean** | *Código Civil* Art. 80 cites non-existent *LEC* Art. 954 (from the repealed 1881 LEC); *LOTC* Art. 73 cites non-existent *LOTC* Art. 59.3 (renumbered to 59.1.c in 1999). |
| `reference` | `refToInactive` | 20 | **Proved in Lean** | *RGAT* Art. 104 cites suppressed *RGAT* Art. 36; *LOPJ* Arts. 468 & 535 cite repealed *Ley 30/1992* Art. 35; *CP* Art. 94 cites suppressed Art. 88; 5 *LECrim* articles + *LOPJ* DA 1.ª cite repealed *LOPJ* Art. 110; *LJCA* Arts. 87 & 87 ter cite TC-annulled Art. 10.8; *LEC* Arts. 46 & 49 bis cite suppressed *LOPJ* Arts. 98 & 87 ter. |
| `numbering` | `duplicateDesignation` | 13 | **Proved in Lean** | *IRPF* Art. 32.2.1.º nests duplicate `a)`/`b)` inside `a)`; *RIVA* Art. 13 & DA 2.ª reuse `1.`–`3.` inside apartados; *LOPJ* Art. 468 bis has two top-level `1.` apartados. |
| `wording` | `punctuation` | 1 | **Proved in Lean** | Unclosed parenthesis in *RGAT* ANEXO paragraph 18 (`Evidence.parens`). |
| `wording` | `extraWord` | 1 | Recorded | Official BOE heading typo in *LOPJ* Art. 620 bis: `"Artículo Artículo seiscientos veinte bis"`. |
| `logic` | `conflictingDefinition` | 11 | Recorded (`Evidence.overlap`) | `"valor de mercado"` has 4 divergent definitions across *ISD*, *ITPAJD*, *IVA*, and *IS*; `"administraciones públicas"` diverges across *LJCA*, *LPACAP/LRJSP*, and *LCSP*; `"gasto deducible"` diverges between *RIRPF* and *IS*. |
| `outdated` | `staleName` | 162 | Recorded | Live tax & criminal statutes still denominated in `pesetas` (*ISD* Art. 22 `"669.000.000 de pesetas"`, *IVA* Art. 108, *IIEE* Art. 30, *ITPAJD* Arts. 14 & 37, *LECrim*, *CC*); *IRNR* citing repealed 2004 *RDL 3/2004* & *RDL 4/2004* across 17 live articles; live tax codes citing repealed *Ley 22/2003* (Ley Concursal) & *LO 15/1999*; abolished offices & defunct ministries. |
| `outdated` | `expired` | 3 | Recorded | Live non-transitional obligations with elapsed hard deadlines (*LRJSP* DA 4.ª `2024`, *LCSP* DA 32.ª `2018`, *LCSP* DA 50.ª `2017`). |
| `outdated` | `heldUnconstitutional` | 30 | Official BOE/TC record | Tribunal Constitucional `SE DECLARA inconstitucional y nulo` records from BOE `<analisis>`. |

---

## Executable & Verified Spanish IRPF Calculator (`TaxCalc`)

Run worked scenarios or custom calculations directly from the compiled Lean 4 binary:

```bash
# Run the 5 built-in scenarios + Art. 20 marginal-rate spike analysis
lake exe taxcalc

# Compute IRPF for a custom taxpayer (exact euro-cent arithmetic, Ley 35/2006)
lake exe taxcalc --salary 45000 --ss 2900 --savings 5000 --children 2 --age 40
```

Machine-checked theorems in [TaxCalc/Theorems.lean](TaxCalc/Theorems.lean):
- `applyScale_monotone`, `applyScale_le_base`, `cuotaGeneral_zero_below_minimo`, `universal_positive_irpf_above_minimo`, `totalTax_le_taxableBases` (universal non-confiscatoriness), `minimo_monotone_in_children` / `totalTax_antitone_in_children`
- `boe_scales_valid` & `boe_tables_exact_milestones` (every cumulative quota figure in BOE Arts. 63, 66, 74, 76 verified to the exact cent)
- `smi_worker_zero_tax` (verifies the RDL 4/2024 SMI zero-tax equation)
- `art20_taper_elevated_marginal_rate` (proves `+100 €` gross at `18.400 € → 18.500 €` increases IRPF by **`+66,00 €`** = **`66,00%`** effective marginal rate due to the Art. 20 reduction clawback, exceeding the 47% top statutory bracket on €300k+)

---

## Build & Reproduce

```bash
# 1. Fetch official BOE consolidated XML for all 32 laws (cached in data/boe/)
python3 tools/boe_fetch.py

# 2. Parse XML, run structural + semantic checks, generate Lean modules & HTML explorer
python3 tools/boe_parse.py
python3 tools/check.py
python3 tools/semantic_check.py
python3 tools/rules_ce.py
python3 tools/gen_lean.py
python3 tools/export_results.py
python3 tools/build_explorer.py

# 3. Verify all proofs across EsLaw, BillLint, TitleX, TaxCalc, and TaxMandate, and audit the trust base
lake build
tools/audit.sh

# 4. Run the executable Spanish IRPF calculator
lake exe taxcalc

# 5. Sync verified data and run/test the Laravel Go web app locally
python3 tools/sync_web_data.py
cd web
npm ci && npm run build
go test ./...
# Deploy to Railway (uses web/Dockerfile & web/railway.json, zero DB needed)
railway up

# Optional: refresh full BOE catalog / batch-fetch organic or estatal laws / fetch active bills
python3 tools/boe_catalog.py --fetch-catalog --stats
python3 tools/boe_catalog.py --batch-fetch --tier organic --limit 20
python3 tools/bill_fetch.py
```
