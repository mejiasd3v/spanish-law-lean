#!/usr/bin/env python3
"""Sync verified EsLaw artifacts into web/data/ for embedding into the Laravel Go binary."""

from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WEB_DATA = ROOT / "web" / "data"
PARSED_DIR = ROOT / "build" / "parsed"
RESULTS_DIR = ROOT / "results"
BUILD_DIR = ROOT / "build"

sys.path.insert(0, str(ROOT / "tools"))
from corpus import PHASE1_LAWS, boe_date  # noqa: E402

TAX_CODES = {
    "LGT", "IRPF", "RIRPF", "IVA", "RIVA", "IS", "RIS",
    "IP", "ISD", "ITPAJD", "IRNR", "IIEE", "RGAT", "RGR", "RGRST", "RGRVA",
}


def main() -> int:
    WEB_DATA.mkdir(parents=True, exist_ok=True)

    shutil.copy2(RESULTS_DIR / "summary.json", WEB_DATA / "summary.json")
    shutil.copy2(RESULTS_DIR / "faults.jsonl", WEB_DATA / "faults.jsonl")

    bills_src = BUILD_DIR / "congreso_bills.json"
    if bills_src.exists():
        shutil.copy2(bills_src, WEB_DATA / "bills.json")
    elif not (WEB_DATA / "bills.json").exists():
        # Keep the committed bills.json when the bill cache is absent (for example on a clean clone).
        # The web app decodes bills.json into a struct, so the placeholder must be an object.
        (WEB_DATA / "bills.json").write_text("{}\n", encoding="utf-8")

    # Build compact corpus.json with per-law stats
    refs = json.loads((BUILD_DIR / "refs.json").read_text(encoding="utf-8"))
    ref_counts: dict[str, int] = {}
    for r in refs:
        ref_counts[r["src_boe"]] = ref_counts.get(r["src_boe"], 0) + 1

    fault_counts: dict[str, int] = {}
    with (RESULTS_DIR / "faults.jsonl").open(encoding="utf-8") as fh:
        for line in fh:
            if line.strip():
                f = json.loads(line)
                fault_counts[f["site_boe"]] = fault_counts.get(f["site_boe"], 0) + 1

    corpus_entries = []
    for law in PHASE1_LAWS:
        pfile = PARSED_DIR / f"{law.boe_id}.json"
        if not pfile.exists():
            continue
        parsed = json.loads(pfile.read_text(encoding="utf-8"))
        provs = parsed["provisions"]
        n_total = len(provs)
        n_live = sum(1 for p in provs.values() if p["status"] == "inForce")
        n_subs = sum(len(p["subs"]) for p in provs.values())
        if not law.in_scope:
            category = "derogado"
        elif law.code == "CE":
            category = "constitucion"
        elif law.code in TAX_CODES:
            category = "fiscal"
        else:
            category = "codigos"
        corpus_entries.append({
            "code": law.code,
            "boe_id": law.boe_id,
            "name": law.name,
            "category": category,
            "in_scope": law.in_scope,
            "url_eli": parsed.get("url_eli", ""),
            "boe_last_update": boe_date(parsed.get("fecha_actualizacion", "")),
            "provisions": n_total,
            "provisions_in_force": n_live,
            "subdivisions": n_subs,
            "refs_proved": ref_counts.get(law.boe_id, 0),
            "faults": fault_counts.get(law.boe_id, 0),
        })

    (WEB_DATA / "corpus.json").write_text(
        json.dumps(corpus_entries, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"Synced {len(corpus_entries)} laws, summary.json, faults.jsonl, and bills.json -> {WEB_DATA}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
