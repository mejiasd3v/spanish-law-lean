#!/usr/bin/env python3
"""Export detected faults and corpus statistics to results/ (CSV, JSONL, summary.json) and REPORT.md."""

from __future__ import annotations

import csv
import json
import re
import sys
from collections import Counter
from pathlib import Path

from check import DESIGNATION_RE, normalize_designation
from corpus import boe_date, load_parsed_laws

STATUSES = {"inForce", "repealed", "suppressed", "annulledTC", "expired"}  # mapped 1:1 to EsLaw.Status
CANONICAL_KEY_RE = re.compile(r"^(?:rd_)?(?:a\d|aunico|da|dt|dd|df)")
HEADING_TITLE_RE = re.compile(r"^(?:SECCI[ÓO]N|CAP[ÍI]TULO|T[ÍI]TULO|LIBRO)\b", re.IGNORECASE)
# List labels the subdivision parser does not model: `a´)` / `a')` sub-letters, `1)` numbers, `i)` romans
UNPARSED_LABEL_RES = {
    "primed_letter": re.compile(r"^[a-zñ]{1,2}\s*['’´]{1,2}\s*\)\s"),
    "parenthesized_number": re.compile(r"^\d{1,3}\s*\)\s"),
}


def parser_gaps(laws: list[dict]) -> dict:
    """What the parser saw in the BOE XML but does not model as a canonical provision or subdivision."""
    stats: Counter = Counter()
    fallback: Counter = Counter()
    unparsed: Counter = Counter()
    dup_path_provs = restarted_list_provs = 0
    unowned_paragraphs = 0
    unknown_provs = unknown_subs = 0
    for law in laws:
        stats.update(law.get("parse_stats", {}))
        stats["provisions_from_range_expansion"] += sum(1 for p in law["provisions"].values() if p.get("from_range"))
        stats["duplicate_key_provisions"] += len(law.get("duplicate_block_keys", []))
        for key, prov in law["provisions"].items():
            if prov["status"] not in STATUSES:
                unknown_provs += 1
            unknown_subs += sum(1 for sd in prov["subs"] if sd["status"] not in STATUSES)
            if not CANONICAL_KEY_RE.match(key):
                if HEADING_TITLE_RE.match(prov["title"]):
                    fallback["heading_block"] += 1
                elif prov["title"].lower().startswith("art"):
                    fallback["unexpanded_article_range"] += 1
                else:
                    fallback["other"] += 1
            paths = [sd["path"] for sd in prov["subs"]]
            if len(paths) != len(set(paths)):
                dup_path_provs += 1
                # LGob art. 26.2: "d) ..." then "Podrá prescindirse ... siguientes:" then a second "a) ... d)"
                first_line: dict[str, int] = {}
                for sd in prov["subs"]:
                    if sd["path"] in first_line and any(
                        prov["paragraphs"][i].rstrip().endswith(":") for i in range(first_line[sd["path"]] + 1, sd["line_idx"])
                        if i not in {x["line_idx"] for x in prov["subs"]}
                    ):
                        restarted_list_provs += 1
                        break
                    first_line.setdefault(sd["path"], sd["line_idx"])
            parsed_lines = {sd["line_idx"] for sd in prov["subs"]}
            # Unlabeled paragraphs right after a letter/ordinal item: a continuation of that item or text for the
            # whole apartado; the subdivision tree cannot tell, so consumers attach them to the last item.
            last_label = ""
            for i in range(len(prov["paragraphs"])):
                if i in parsed_lines:
                    last_label = next(sd["path"] for sd in prov["subs"] if sd["line_idx"] == i)
                elif "/" in last_label:
                    unowned_paragraphs += 1
                    last_label = ""
            for i, line in enumerate(prov["paragraphs"]):
                if i in parsed_lines:
                    continue
                for kind, rx in UNPARSED_LABEL_RES.items():
                    if rx.match(line.strip()):
                        unparsed[kind] += 1
    return {
        **dict(sorted(stats.items())),
        "provisions_with_non_canonical_key": sum(fallback.values()),
        "non_canonical_key_by_cause": dict(sorted(fallback.items())),
        "list_lines_not_parsed_as_subdivisions": dict(sorted(unparsed.items())),
        "provisions_with_repeated_subdivision_path": dup_path_provs,
        "provisions_with_list_restarted_after_lead_in": restarted_list_provs,
        "unlabeled_paragraphs_after_nested_item": unowned_paragraphs,
        "status_unknown": {"provisions": unknown_provs, "subdivisions": unknown_subs},
    }


def external_citations(laws: list[dict], gaps: dict) -> list[dict]:
    """Rank out-of-corpus statutes by citation count, with a BOE id from the BOE's own análisis when possible."""
    ids: dict[str, Counter] = {}
    for law in laws:
        for norm in law.get("related_norms", []):
            if norm["direction"] == "anterior":
                # "art. 113 de la Ley 33/1987, de 23 de diciembre": the cited norm is named first
                m = DESIGNATION_RE.search(norm["texto"])
            else:
                # "SE MODIFICA el art. 23.2 ..., por Ley 12/2023, de 24 de mayo": the changing norm follows the last "por"
                if re.search(r"\b(?:Sentencia|Recurso|Cuesti[óo]n)\b", norm["texto"]):  # TC proceedings name other norms
                    continue
                tail = re.split(r"\bpor\s+(?:el\s+|la\s+)?", norm["texto"], flags=re.IGNORECASE)[-1]
                m = DESIGNATION_RE.match(tail)
            if m:
                ids.setdefault(normalize_designation(m.group("rango"), m.group("num")).casefold(), Counter())[norm["id_norma"]] += 1
    corpus_designations: dict[str, str] = {}
    for law in laws:
        m = DESIGNATION_RE.search(law["title"])
        if m:
            corpus_designations[normalize_designation(m.group("rango"), m.group("num")).casefold()] = law["code"]
    rows = []
    for r in gaps["external"]:
        if r["kind"] != "numbered" and (r["citations"] < 2 or len(r["citation"].split()) < 2):
            continue  # one-off or generic names ("Ley", "Reglamento") are noise for prioritizing
        cands = ids.get(r["citation"].casefold(), Counter())
        ranked = sorted(cands.items(), key=lambda kv: (-kv[1], kv[0]))
        rows.append({
            "citation": r["citation"],
            "kind": r["kind"],
            "boe_id": ranked[0][0] if ranked else None,
            "boe_id_candidates": [i for i, _ in ranked[1:]],
            "in_corpus_as": corpus_designations.get(r["citation"].casefold()),
            "citations": r["citations"],
            "citing_provisions": r["citing_provisions"],
            "by_law": r["by_law"],
        })
    for i, row in enumerate(rows, 1):
        row["rank"] = i
    return rows

ROOT = Path(__file__).resolve().parent.parent
PARSED_DIR = ROOT / "build" / "parsed"
BUILD_DIR = ROOT / "build"
RESULTS_DIR = ROOT / "results"


def main() -> int:
    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    laws = list(load_parsed_laws(PARSED_DIR).values())
    refs = json.loads((BUILD_DIR / "refs.json").read_text(encoding="utf-8"))
    faults = json.loads((BUILD_DIR / "faults.json").read_text(encoding="utf-8"))
    sem_path = BUILD_DIR / "semantic_faults.json"
    if sem_path.exists():
        seen_ids = {f["id"] for f in faults}
        for sf in json.loads(sem_path.read_text(encoding="utf-8")):
            if sf["id"] not in seen_ids:
                seen_ids.add(sf["id"])
                faults.append(sf)

    # Write results/faults.jsonl
    with (RESULTS_DIR / "faults.jsonl").open("w", encoding="utf-8") as fh:
        for f in faults:
            fh.write(json.dumps(f, ensure_ascii=False) + "\n")

    # Write results/faults.csv
    cols = [
        "id", "family", "kind", "proved", "site_code", "site_boe", "site_key",
        "introduced_by", "note", "words",
    ]
    with (RESULTS_DIR / "faults.csv").open("w", encoding="utf-8", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=cols)
        w.writeheader()
        for f in faults:
            w.writerow({c: f.get(c, "") for c in cols})

    # Write results/proved.csv
    with (RESULTS_DIR / "proved.csv").open("w", encoding="utf-8", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=cols)
        w.writeheader()
        for f in faults:
            if f["proved"]:
                w.writerow({c: f.get(c, "") for c in cols})

    # Summary JSON
    total_provs = sum(len(l["provisions"]) for l in laws)
    total_live = sum(sum(1 for p in l["provisions"].values() if p["status"] == "inForce") for l in laws)
    total_subs = sum(sum(len(p["subs"]) for p in l["provisions"].values()) for l in laws)

    summary = {
        "laws_modelled": len(laws),
        "laws_in_scope": sum(1 for l in laws if l["in_scope"]),
        "provisions_total": total_provs,
        "provisions_in_force": total_live,
        "subdivisions_total": total_subs,
        "valid_refs_proved": len(refs),
        "faults_total": len(faults),
        "faults_proved_in_lean": sum(1 for f in faults if f["proved"]),
        "faults_recorded": sum(1 for f in faults if not f["proved"]),
        "by_family": dict(Counter(f["family"] for f in faults)),
        "by_kind": dict(Counter(f["kind"] for f in faults)),
        "by_law": dict(Counter(f["site_code"] for f in faults)),
        "lean_modules": sum(1 for p in ROOT.rglob("*.lean") if not any(part.startswith(".") for part in p.relative_to(ROOT).parts)),
    }
    boe_dates = sorted(d for d in (boe_date(l.get("fecha_actualizacion", "")) for l in laws) if d)
    summary["snapshot"] = {
        "oldest_boe_update": boe_dates[0] if boe_dates else "",
        "newest_boe_update": boe_dates[-1] if boe_dates else "",
    }
    cite_gaps = json.loads((BUILD_DIR / "citation_gaps.json").read_text(encoding="utf-8"))
    ext_rows = external_citations(laws, cite_gaps)
    out = cite_gaps["citation_outcomes"]
    summary["gaps"] = {
        "citations": {
            "detected": cite_gaps["citations_detected"],
            "resolved_to_corpus_law": sum(v for k, v in out.items() if k.startswith("resolved_")),
            "resolved_by_bare_intra_law_assumption": out.get("resolved_bare", 0),
            "unresolved_external_numbered": out.get("unresolved_external_number", 0),
            "unresolved_external_named": out.get("unresolved_external_name", 0),
            "unresolved_anaphoric": out.get("unresolved_anaphoric", 0) + out.get("unresolved_ambiguous_self", 0),
            "valid_subdivision_coarsened_to_article": out.get("valid_subdivision_coarsened_to_article", 0),
            "outcomes": out,
            "forms_not_attempted": cite_gaps["citation_forms_not_attempted"],
            "in_unscanned_amending_provisions": cite_gaps["citations_in_unscanned_amending_provisions"],
            "external_laws_ranked": len(ext_rows),
            "external_laws_with_boe_id": sum(1 for r in ext_rows if r["boe_id"]),
        },
        "parser": parser_gaps(laws),
        # Annulments by the Tribunal Supremo (illegality of a regulation) recorded in BOE <analisis>.
        # Not faults: EsLaw.FaultKind has no kind for them, and heldUnconstitutional would be wrong.
        "court_annulments_without_fault_kind": cite_gaps["ts_annulments"],
    }
    (RESULTS_DIR / "external_citations.json").write_text(
        json.dumps(
            {
                "description": (
                    "Statutes outside the corpus, ranked by how often corpus provisions cite them "
                    "(citation occurrences of the form 'artículo N de <statute>'). boe_id comes from the "
                    "BOE análisis of the citing laws; null means no match in the cached snapshot."
                ),
                "snapshot": summary["snapshot"],
                "laws": ext_rows,
            },
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )

    (RESULTS_DIR / "summary.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    # Generate REPORT.md
    report_lines = [
        "# EsLaw — Phase 1 Verification Report",
        "",
        "Formal structural and cross-reference audit of the **Constitución Española** and core Spanish codes",
        "in **Lean 4**, generated directly from official BOE Open Data consolidated XML.",
        "",
        "## Corpus Summary",
        "",
        f"- **Laws modelled**: {summary['laws_modelled']} ({summary['laws_in_scope']} active + {summary['laws_modelled'] - summary['laws_in_scope']} repealed citation targets)",
        f"- **Provisions (`Sec`)**: {total_provs:,} ({total_live:,} in force, {total_provs - total_live:,} inactive)",
        f"- **Subdivisions**: {total_subs:,}",
        f"- **Cross-references proved live in Lean**: {len(refs):,}",
        f"- **Total faults detected**: {len(faults)} ({summary['faults_proved_in_lean']} proved by Lean's kernel, {summary['faults_recorded']} recorded from BOE/TC metadata)",
        f"- **BOE snapshot**: consolidated texts last updated between {summary['snapshot']['oldest_boe_update']} and {summary['snapshot']['newest_boe_update']} (per-law dates in `data/boe-snapshot.manifest.json`)",
        "",
        "Basado en datos de la Agencia Estatal Boletín Oficial del Estado (https://www.boe.es).",
        "Texto consolidado de carácter meramente informativo; only the BOE gazette edition is official.",
        "",
        "## Faults by Kind",
        "",
        "| Family | Kind | Count | Basis |",
        "|---|---|---:|---|",
    ]
    source_label = {
        "tc_ruling": "Recorded: Tribunal Constitucional ruling (BOE análisis)",
        "text_pattern": "Recorded: text pattern (reading)",
        "definition_comparison": "Recorded: definition comparison (reading)",
        "structure_check": "Recorded: structure check",
        "reference_resolution": "Recorded: reference check",
    }
    kind_meta: Counter = Counter()
    for f in faults:
        basis = "Proved in Lean" if f["proved"] else source_label.get(f.get("source", ""), "Recorded")
        kind_meta[(f["family"], f["kind"], basis)] += 1
    for (fam, kind, basis), cnt in sorted(kind_meta.items()):
        report_lines.append(f"| `{fam}` | `{kind}` | {cnt} | {basis} |")

    report_lines.extend([
        "",
        "## Highlighted Kernel-Proved Reference Faults",
        "",
        "The last column is the act that last amended the citing provision. It is not always the act",
        "that broke the reference: `BillLint.Replay` shows, for example, that LO 7/2015 broke LJCA",
        "Art. 10's citations of Arts. 99 and 101.",
        "",
        "| Law | Provision | Kind | Finding | Text last amended by |",
        "|---|---|---|---|---|",
    ])
    for f in faults:
        if f["kind"] in ("danglingRef", "refToInactive", "extraWord"):
            report_lines.append(
                f"| `{f['site_code']}` | `{f['site_key']}` | `{f['kind']}` | {f['note']} | `{f['introduced_by']}` |"
            )

    (ROOT / "REPORT.md").write_text("\n".join(report_lines) + "\n", encoding="utf-8")
    print(f"Exported results to {RESULTS_DIR} and REPORT.md")
    return 0


if __name__ == "__main__":
    sys.exit(main())
