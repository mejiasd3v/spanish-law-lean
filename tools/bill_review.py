#!/usr/bin/env python3
"""Summarize BillLint replays of real amending acts, with a manual verdict for every fault.

Reads `build/bill_replay/<act>.json` (written by `tools/bill_replay.py`), joins each reported
fault with the manual review in `REVIEW` below, prints the measurement table, and stores the
summary under the `replays` key of `build/congreso_bills.json` and `web/data/bills.json`.

Each verdict was checked by reading the pre-amendment consolidated text (rebuilt by
`tools/bill_state.py`) and the official text of the act. A fault without a verdict is reported
as `unreviewed`, never as true or false.

Usage:
    python3 tools/bill_review.py
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REPLAY_DIR = ROOT / "build" / "bill_replay"
TARGETS = [ROOT / "build" / "congreso_bills.json", ROOT / "web" / "data" / "bills.json"]

# (act, bill site, target) -> (verdict, reason). Verdict: "true" | "false".
REVIEW: dict[tuple[str, str, str], tuple[str, str]] = {
    ("BOE-A-2015-8167", "DF 3.Dos", "BOE-A-1998-16718/a99"): (
        "true", "LJCA art. 10.5 and art. 110 still cite art. 99, which DF 3.Dos suppresses; "
                "the consolidated corpus still carries both citations (EsLaw.Faults)."),
    ("BOE-A-2015-8167", "DF 3.Dos", "BOE-A-1998-16718/a101"): (
        "true", "LJCA art. 10.6 still cites art. 101, which DF 3.Dos suppresses; the citation is still in force."),
    ("BOE-A-2015-8167", "DF 3.Dos", "BOE-A-1998-16718/a96#6"): (
        "true", "LJCA art. 15.1 still cites art. 96.6, which DF 3.Dos suppresses; the citation is still in force."),
    ("BOE-A-2015-8167", "DF 3.Uno", "BOE-A-1998-16718/a139#1"): (
        "false", "Art. 139.1 exists in substance. The official text of DF 3.Cinco prints «1 En primera» "
                 "without the period after the designator, so the subdivision parser finds no apartado 1. "
                 "Wrong fault kind; the underlying slip is typographical."),
}


def main() -> int:
    acts = []
    for p in sorted(REPLAY_DIR.glob("*.json")):
        m = json.loads(p.read_text(encoding="utf-8"))
        faults = []
        for f in m["faults"]:
            key = (m["act"], f["site"], f["target"])
            verdict, reason = REVIEW.get(key, ("unreviewed", ""))
            faults.append({**f, "verdict": verdict, "reason": reason})
        found_ins = len(m["instructions"])
        parsed_ins = sum(1 for e in m["instructions"] if not e["unhandled"])
        acts.append({
            "act": m["act"],
            "title": m["title"],
            "url": f"https://www.boe.es/diario_boe/txt.php?id={m['act']}",
            "lean_module": m.get("lean_module"),
            "laws": m["laws"],
            "instructions_found": found_ins,
            "instructions_parsed": parsed_ins,
            "act_instructions_corpus": m["act_instructions_corpus"],
            "act_instructions_corpus_parsed": m["act_instructions_corpus_parsed"],
            "unhandled": m["act_unhandled_corpus"],
            "operations": m["ops"],
            "references_checked": m["refs"],
            "citations_checked": m.get("cites", 0),
            "faults": faults,
            "true_positives": sum(1 for f in faults if f["verdict"] == "true"),
            "false_positives": sum(1 for f in faults if f["verdict"] == "false"),
            "unreviewed": sum(1 for f in faults if f["verdict"] == "unreviewed"),
        })

    print(f"{'act':18} {'instr':>5} {'parsed':>6} {'ops':>5} {'refs':>5} {'cites':>5} {'faults':>6} {'TP':>3} {'FP':>3} {'?':>3}")
    for a in acts:
        print(f"{a['act']:18} {a['instructions_found']:5} {a['instructions_parsed']:6} {a['operations']:5} "
              f"{a['references_checked']:5} {a['citations_checked']:5} {len(a['faults']):6} "
              f"{a['true_positives']:3} {a['false_positives']:3} {a['unreviewed']:3}")
        for f in a["faults"]:
            print(f"    {f['verdict']:10} [{f['kind']}] {f['site']} {f['target']}")

    summary = {
        "method": "Retrospective replay: each act is linted against the corpus state in force before it, "
                  "rebuilt from BOE consolidated version history; faults are kernel-proved in BillLint.Replay.*.",
        "acts": acts,
    }
    for t in TARGETS:
        if not t.exists():
            continue
        data = json.loads(t.read_text(encoding="utf-8"))
        data["replays"] = summary
        t.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return 1 if any(a["unreviewed"] for a in acts) else 0


if __name__ == "__main__":
    sys.exit(main())
