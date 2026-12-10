# Data sources and reuse terms

Each row states what was checked on 2026-12-10, and how. "Not verified" means we could not confirm the terms or the access path; the roadmap does not plan bulk ingestion from such a source until someone confirms them.

## BOE (Agencia Estatal Boletín Oficial del Estado)

Access, verified with live requests:

| Endpoint | Use | Check |
|---|---|---|
| `GET /datosabiertos/api/legislacion-consolidada?offset&limit` | full consolidated catalog | 12,507 items in 13 pages of 1,000 |
| same, with `from=YYYYMMDD&to=YYYYMMDD` | items updated in a window | `from=20261210` returned 54 items, all updated that day |
| `GET .../id/{id}/metadatos`, `/analisis`, `/texto` | one law | used by `tools/boe_fetch.py` and `tools/boe_catalog.py` |
| `GET .../id/{id}/texto/bloque/{bloque}` | one block with all versions | `BOE-A-1978-31229` block `a135` returned 2 `<version>` elements |
| `GET /datosabiertos/api/boe/sumario/{YYYYMMDD}` | daily gazette summary, consolidated or not | 2026-12-10 returned 194 dispositions in 5 sections |

The XML endpoints answer HTTP 400 when the `Accept` header is missing or not XML/JSON.

Reuse terms, from the BOE "Aviso legal", conditions approved by Resolution of the Agency of 27 June 2024, in effect from 28 June 2024 (re-read on 2026-12-10):

- Reuse is allowed for commercial and non-commercial purposes.
- Cite the source with a link to `https://www.boe.es`. For derived works and value-added services use: "Basado en datos de la Agencia Estatal Boletín Oficial del Estado". For plain copies use: "Fuente de los datos: Agencia Estatal Boletín Oficial del Estado".
- Do not distort the meaning of the information ("desnaturalizar el sentido").
- Do not reuse it in a way that suggests official status, and do not suggest that the Agency takes part in, sponsors or supports the reuse.
- State the date of last update of the reused documents, when the source carries it.
- Keep, and do not alter or remove, the metadata on update date and on reuse conditions.
- Identify every modification or adaptation as such, so third parties can tell what is not original.
- For consolidated legislation, state that it is "un texto consolidado de carácter meramente informativo". Only the gazette edition is official and authentic.

Consequences for this project:

1. Every generated Lean module and every results export must carry the source BOE id, the `fecha_actualizacion` of the cached `/metadatos`, and the attribution sentence. Today the generated header carries the BOE id and ELI but not the update date (see `EsLaw/Laws/CC.lean`). That is a change in `tools/gen_lean.py`, outside the roadmap lane.
2. README, web app and results must state the "texto consolidado de carácter meramente informativo" notice and say the project is not an official source.
3. Faults, rules and theorems are modifications or derived work and must be labelled as such, not as BOE content.

## Autonomous-community law

- Laws with rank of law (Ley, Ley Foral, Decreto Legislativo, Decreto-ley) of the 17 communities are republished in the BOE. The consolidated catalog holds 3,629 autonómico items (3,180 vigente): `Ley` 2,958, `Decreto-ley` 288, `Ley Foral` 208, `Decreto Legislativo` 118, `Resolución` 30, `Decreto-ley Foral` 16, `Decreto Foral Legislativo` 10, `Acuerdo` 1. Source: `results/coverage.json`, `universe.by_rango`.
- The catalog has no autonómico `Decreto` or `Orden`. Regional regulations are published only in each community's own gazette (DOGC, BOJA, BOCM, BOPV and so on). Each gazette has its own site, data service and reuse terms. **Not verified** in this pass, one by one. Before any phase ingests regional regulations, a contributor must record, per gazette: the access path (API, bulk, or HTML only), the licence text, and the attribution wording.

## Local law (ordenanzas municipales)

Ordinances appear in the provincial gazettes (Boletines Oficiales de la Provincia) and municipal sites. There is no single national consolidated source that we could find. **Not verified**. The roadmap treats local law as a non-goal for now.

## EU law (EUR-Lex and Cellar)

- Access verified: the Publications Office SPARQL endpoint `https://publications.europa.eu/webapi/rdf/sparql` answered a query for CELEX `32016R0679` (GDPR) with one match, without registration.
- The EUR-Lex SOAP web service exists and requires registration (not tested).
- Reuse terms, from the EUR-Lex legal notice as quoted in search results (the page did not render for our fetcher, so we could not read it directly): reuse follows Commission Decision 2011/833/EU; documents can be reused for commercial or non-commercial purposes unless otherwise specified; editorial content, summaries and consolidated texts owned by the EU are under CC BY 4.0 (acknowledge the source, indicate changes); EUR-Lex metadata is CC0 1.0. Re-read the page in a browser before relying on it.
- Authenticity: only the electronic Official Journal is authentic; consolidated EU texts are documentation only. Same rule as the BOE.
- Demand from the current corpus: 560 numbered EU-act mentions; GDPR (`Reglamento 2016/679`) alone accounts for 206, `Directiva 2011/16` for 50.

## International treaties

The BOE consolidated catalog holds 254 `Acuerdo Internacional` items (240 vigente), all estatal. Treaties that the BOE has not consolidated appear in the daily gazette (Section I) and can be found through the `sumario` endpoint. Same BOE reuse terms.

## Non-consolidated dispositions

The consolidated catalog is a selection. The daily gazette publishes many more dispositions (194 on 2026-12-10 alone, most of them appointments, competitions and notices). The `sumario` endpoint gives them with BOE ids. Some repealed laws still cited by the corpus are not in the catalog at all, for example `Real Decreto Legislativo 3/2004` (31 mentions), `Ley 43/1995` (22) and `Ley 230/1963` (9). Their original text is available as a gazette document, not as a consolidated text with versions.

## Case law

**Tribunal Constitucional.** Rulings are free to search at `https://hj.tribunalconstitucional.es` (HTTP 200 on 2026-12-10). We found no official reuse notice or open-data service on that site; **not verified**. TC judgments are also published in the BOE (supplement of the Tribunal Constitucional), which falls under the BOE reuse terms above. The consolidated `/analisis` already records rulings that annul provisions; the corpus has 30 `heldUnconstitutional` faults from that record. A third-party description reports that TC rulings are published with party names, so any reuse must handle personal data.

**Tribunal Supremo and other courts (CENDOJ).** Reuse is regulated by CGPJ Reglamento 3/2010 (`BOE-A-2010-17860`, Acuerdo of 28 October 2010). As published in the BOE, it allows reuse without a licence only for natural persons in teaching or scientific research without commercial purpose, or occasional small-scale use (fewer than one hundred resolutions). All other reuse needs an annual non-exclusive standard licence (licencia-tipo) and a per-resolution public price; files supplied by CENDOJ cannot be passed to third parties except inside value-added products. The BOE page shows the original text only, without later references, and we did not confirm whether newer CGPJ rules replace it. **Bulk ingestion of CENDOJ is out of scope** until a maintainer obtains a licence or confirms current terms in writing.

## Upstream model

`lexifina/lean-us-law` is CC0-1.0 and describes itself as "US federal and state law in force, in Lean 4 · Part of global law". Its layout and the conventions this project should adopt are discussed in [ROADMAP.md](../ROADMAP.md#relation-to-lean-us-law).
