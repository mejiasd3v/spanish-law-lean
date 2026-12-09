#!/usr/bin/env python3
"""Export detected faults and corpus statistics to results/ (CSV, JSONL, summary.json) and REPORT.md."""

from __future__ import annotations

import csv
import json
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PARSED_DIR = ROOT / "build" / "parsed"
BUILD_DIR = ROOT / "build"
RESULTS_DIR = ROOT / "results"


def main() -> int:
    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    laws = [json.loads(p.read_text(encoding="utf-8")) for p in sorted(PARSED_DIR.glob("*.json"))]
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
    }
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
        "",
        "## Faults by Kind",
        "",
        "| Family | Kind | Count | Basis |",
        "|---|---|---:|---|",
    ]
    kind_meta = {}
    for f in faults:
        kind_meta[(f["family"], f["kind"], "Proved in Lean" if f["proved"] else "Official record / reading")] = (
            kind_meta.get((f["family"], f["kind"], "Proved in Lean" if f["proved"] else "Official record / reading"), 0) + 1
        )
    for (fam, kind, basis), cnt in sorted(kind_meta.items()):
        report_lines.append(f"| `{fam}` | `{kind}` | {cnt} | {basis} |")

    report_lines.extend([
        "",
        "## Highlighted Kernel-Proved Reference Faults",
        "",
        "| Law | Provision | Kind | Finding | Introduced by |",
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
