# EsLaw — Phase 1 Verification Report

Formal structural and cross-reference audit of the **Constitución Española** and core Spanish codes
in **Lean 4**, generated directly from official BOE Open Data consolidated XML.

## Corpus Summary

- **Laws modelled**: 32 (30 active + 2 repealed citation targets)
- **Provisions (`Sec`)**: 9,931 (9,290 in force, 641 inactive)
- **Subdivisions**: 29,778
- **Cross-references proved live in Lean**: 6,346
- **Total faults detected**: 253 (35 proved by Lean's kernel, 218 recorded from BOE/TC metadata)
- **BOE snapshot**: consolidated texts last updated between 2025-12-18 and 2026-12-04 (per-law dates in `data/boe-snapshot.manifest.json`)

Basado en datos de la Agencia Estatal Boletín Oficial del Estado (https://www.boe.es).
Texto consolidado de carácter meramente informativo; only the BOE gazette edition is official.

## Faults by Kind

| Family | Kind | Count | Basis |
|---|---|---:|---|
| `logic` | `conflictingDefinition` | 9 | Recorded: definition comparison (reading) |
| `numbering` | `duplicateDesignation` | 3 | Proved in Lean |
| `outdated` | `expired` | 3 | Recorded: text pattern (reading) |
| `outdated` | `heldUnconstitutional` | 43 | Recorded: Tribunal Constitucional ruling (BOE análisis) |
| `outdated` | `staleName` | 162 | Recorded: text pattern (reading) |
| `reference` | `danglingRef` | 2 | Proved in Lean |
| `reference` | `refToInactive` | 29 | Proved in Lean |
| `wording` | `extraWord` | 1 | Recorded: text pattern (reading) |
| `wording` | `punctuation` | 1 | Proved in Lean |

## Highlighted Kernel-Proved Reference Faults

The last column is the act that last amended the citing provision. It is not always the act
that broke the reference: `BillLint.Replay` shows, for example, that LO 7/2015 broke LJCA
Art. 10's citations of Arts. 99 and 101.

| Law | Provision | Kind | Finding | Text last amended by |
|---|---|---|---|---|
| `LECrim` | `a746` | `refToInactive` | LECrim Artículo 746 cites LECrim Artículo 786 bis (status: repealed) | `BOE-A-2023-15135` |
| `LECrim` | `a796` | `refToInactive` | LECrim Artículo 796 cites LOPJ Artículo ciento diez (status: repealed) | `BOE-A-2010-9953` |
| `LECrim` | `a797bis` | `refToInactive` | LECrim Artículo 797 bis cites LOPJ Artículo ciento diez (status: repealed) | `BOE-A-2004-21760` |
| `LECrim` | `a800` | `refToInactive` | LECrim Artículos 800 cites LOPJ Artículo ciento diez (status: repealed) | `BOE-A-2009-17493` |
| `LECrim` | `a962` | `refToInactive` | LECrim Artículo 962 cites LOPJ Artículo ciento diez (status: repealed) | `BOE-A-2015-3439` |
| `LECrim` | `a965` | `refToInactive` | LECrim Artículo 965 cites LOPJ Artículo ciento diez (status: repealed) | `BOE-A-2015-3439` |
| `CC` | `a80` | `danglingRef` | CC Art 80 cites LEC 'a954', which does not exist | `BOE-A-1981-16216` |
| `LOTC` | `a46` | `refToInactive` | LOTC Artículo cuarenta y seis cites LOTC Artículo cuarenta y cinco (status: repealed) | `BOE-A-1979-23709` |
| `LOTC` | `a73` | `danglingRef` | LOTC Artículo setenta y tres cites apartado '3' of LOTC Artículo cincuenta y nueve, which does not exist | `BOE-A-2007-10483` |
| `LOPJ` | `a349` | `refToInactive` | LOPJ Artículo trescientos cuarenta y nueve cites LOPJ Artículo ciento dieciocho (status: repealed) | `BOE-A-2003-23644` |
| `LOPJ` | `a424` | `refToInactive` | LOPJ Artículo cuatrocientos veinticuatro cites LOPJ Artículo ciento cuarenta y dos (status: repealed) | `BOE-A-2003-23644` |
| `LOPJ` | `a424` | `refToInactive` | LOPJ Artículo cuatrocientos veinticuatro cites LOPJ Artículo ciento cuarenta y tres (status: repealed) | `BOE-A-2003-23644` |
| `LOPJ` | `a468` | `refToInactive` | LOPJ Artículo cuatrocientos sesenta y ocho cites LRJPAC1992 Artículo 35 (status: repealed) | `BOE-A-2015-8167` |
| `LOPJ` | `a535` | `refToInactive` | LOPJ Artículo quinientos treinta y cinco cites LRJPAC1992 Artículo 35 (status: repealed) | `BOE-A-2003-23644` |
| `LOPJ` | `a620bis` | `extraWord` | Repeated word 'Artículo' in LOPJ heading: 'Artículo Artículo seiscientos veinte bis' | `BOE-A-2025-76` |
| `LOPJ` | `da1` | `refToInactive` | LOPJ Disposición adicional primera cites LOPJ Artículo ciento diez (status: repealed) | `BOE-A-2000-9230` |
| `RIVA` | `a63` | `refToInactive` | RIVA Artículo 63 cites RGAT Artículo 36 (status: suppressed) | `BOE-A-2023-8576` |
| `RIVA` | `a64` | `refToInactive` | RIVA Artículo 64 cites RGAT Artículo 36 (status: suppressed) | `BOE-A-2017-15843` |
| `CP` | `a94` | `refToInactive` | CP Artículo 94 cites CP Artículo 88 (status: suppressed) | `BOE-A-2003-21538` |
| `CP` | `da3` | `refToInactive` | CP Disposición adicional tercera cites CP Artículo 621 (status: repealed) | `BOE-A-1995-25444` |
| `LJCA` | `a10` | `refToInactive` | LJCA Artículo 10 cites LJCA Artículo 99 (status: suppressed) | `BOE-A-2023-4513` |
| `LJCA` | `a10` | `refToInactive` | LJCA Artículo 10 cites LJCA Artículo 101 (status: suppressed) | `BOE-A-2023-4513` |
| `LJCA` | `a15` | `refToInactive` | LJCA Artículo 15 cites LJCA Artículo 96 (status: suppressed) | `BOE-A-1998-16718` |
| `LJCA` | `a87` | `refToInactive` | LJCA Artículo 87 cites LJCA Artículo 10 subdivision '8' (status: annulledTC) | `BOE-A-2021-7351` |
| `LJCA` | `a87` | `refToInactive` | LJCA Artículo 87 cites LJCA Artículo 11 subdivision '1/i' (status: annulledTC) | `BOE-A-2021-7351` |
| `LJCA` | `a87ter` | `refToInactive` | LJCA Artículo 87 ter cites LJCA Artículo 10 subdivision '8' (status: annulledTC) | `BOE-A-2021-7351` |
| `LJCA` | `a87ter` | `refToInactive` | LJCA Artículo 87 ter cites LJCA Artículo 11 subdivision '1/i' (status: annulledTC) | `BOE-A-2021-7351` |
| `LJCA` | `a110` | `refToInactive` | LJCA Artículo 110 cites LJCA Artículo 99 (status: suppressed) | `BOE-A-2013-12888` |
| `LEC` | `a46` | `refToInactive` | LEC Artículo 46 cites LOPJ Artículo noventa y ocho (status: suppressed) | `BOE-A-2000-323` |
| `LEC` | `a49bis` | `refToInactive` | LEC Artículo 49 bis cites LOPJ Artículo ochenta y siete ter (status: suppressed) | `BOE-A-2025-76` |
| `LEC` | `a488` | `refToInactive` | LEC Artículo 488 cites LEC Artículo 467 (status: suppressed) | `BOE-A-2000-323` |
| `RGAT` | `a104` | `refToInactive` | RGAT Artículo 104 cites RGAT Artículo 36 (status: suppressed) | `BOE-A-2017-15838` |
