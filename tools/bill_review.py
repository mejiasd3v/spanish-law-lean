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

# (act, bill site, target) -> (verdict, class, reason). Verdict: "true" | "false".
# Class: "reference" (a citation that no longer resolves), "instruction" (the instruction's wording
# does not match the state it amends), "style" (Directrices de técnica normativa level word).
REVIEW: dict[tuple[str, str, str], tuple[str, str, str]] = {
    # LO 7/2015 (BOE-A-2015-8167), DF 3: LJCA.
    ("BOE-A-2015-8167", "DF 3.Dos", "a99/LJCA"): (
        "true", "reference", "LJCA art. 10.5 and art. 110.1.b) cite art. 99, which DF 3.Dos suppresses; both citations "
        "are still in force (EsLaw.Faults)."),
    ("BOE-A-2015-8167", "DF 3.Dos", "a101/LJCA"): (
        "true", "reference", "LJCA art. 10.6 cites art. 101, which DF 3.Dos suppresses; still in force."),
    ("BOE-A-2015-8167", "DF 3.Dos", "a96/LJCA#6"): (
        "true", "reference", "LJCA art. 15.1 cites art. 96.6, which DF 3.Dos suppresses; still in force."),
    ("BOE-A-2015-8167", "DF 3.Uno", "a139/LJCA#1"): (
        "false", "reference", "Art. 139.1 exists in substance. The official text of DF 3.Cinco prints «1 En primera» "
        "without the period after the designator, so the subdivision parser finds no apartado 1."),
    # RD 1512/2018 (BOE-A-2018-17995).
    ("BOE-A-2018-17995", "Art. tercero.Cuatro", "a36/RGAT"): (
        "true", "reference", "Art. tercero.Cuatro suppresses RGAT art. 36 while RGAT art. 104 and DT 3 cite «artículo 36 "
        "de este Reglamento» and RIVA arts. 63 and 64 cite «los artículos 33 a 36» of the RGAT; all four citations are "
        "still in force."),
    ("BOE-A-2018-17995", "Art. primero.Cinco", "a43/RIVA#2/b"): (
        "true", "style", "New RIVA art. 43.2.b) says «el párrafo a) anterior» for letter a) of the same apartado "
        "(Directriz 31: «letra a)»)."),
    # LO 1/2015 (BOE-A-2015-3439): Código Penal.
    ("BOE-A-2015-3439", "Art. único.Cuarenta y siete", "a88/CP"): (
        "true", "reference", "Art. único.47 suppresses CP art. 88 while CP art. 94 cites it; still in force."),
    ("BOE-A-2015-3439", "Art. único.Ciento cincuenta y nueve", "a286quinquies/CP"): (
        "true", "reference", "New CP art. 288 as published cites «286 bis al 286 quinquies»; no art. 286 quinquies "
        "exists. The BOE consolidated text of the same version reads «286 quater»."),
    ("BOE-A-2015-3439", "Art. único.Ciento cincuenta y seis", "a286bis/CP"): (
        "true", "instruction", "«Se introduce un nuevo artículo 286 bis» while art. 286 bis was in force; the BOE "
        "records the change as «Se modifica»."),
    ("BOE-A-2015-3439", "Art. único.Ciento ochenta y tres", "a345/CP"): (
        "true", "instruction", "«Se añade un artículo 345» while art. 345 was in force; the BOE records «Se modifica»."),
    ("BOE-A-2015-3439", "Art. único.Ciento setenta y cinco", "a326bis/CP"): (
        "true", "instruction", "«Se modifica el artículo 326 bis» while no art. 326 bis existed; the BOE records "
        "«Se añade»."),
    ("BOE-A-2015-3439", "Art. único.Doscientos cincuenta y cuatro", "a570ter/CP#1"): (
        "true", "style", "New CP art. 570 ter.1.c) says «no incluidos en el apartado a)» for letter a) "
        "(Directriz 31: «letra a)»)."),
    # LO 1/2025 (BOE-A-2025-76).
    ("BOE-A-2025-76", "Art. 1.Treinta y siete", "a98/LOPJ"): (
        "true", "reference", "Art. 1.37 suppresses LOPJ art. 98 while LEC art. 46 and CP DT 5 cite it; both "
        "citations are still in force."),
    ("BOE-A-2025-76", "Art. 1.Veintiséis", "a87ter/LOPJ"): (
        "true", "reference", "LOPJ art. 87 ter is suppressed while LEC art. 49 bis cites «artículo 87 ter de la Ley "
        "Orgánica del Poder Judicial» in an apartado the act leaves unchanged (it rewrites 49 bis.1 only)."),
    ("BOE-A-2025-76", "Art. 1.Veintitrés", "a86/LOPJ"): (
        "true", "instruction", "«Se introduce un nuevo artículo 86» while LOPJ art. 86 was in force; the BOE records "
        "«Se modifica»."),
    ("BOE-A-2025-76", "Art. 22.Tres", "a23/LEC#4"): (
        "true", "instruction", "«Se modifican los apartados 4 y 5 del artículo 23» while LEC art. 23 had apartados 1 "
        "to 3 only."),
    ("BOE-A-2025-76", "Art. 22.Tres", "a23/LEC#5"): (
        "true", "instruction", "Same instruction as apartado 4: apartado 5 did not exist."),
    ("BOE-A-2025-76", "Art. 1.Veintitrés", "a778ter/LOPJ"): (
        "false", "reference", "New LOPJ art. 86 cites «los artículos 778 bis y 778 ter» of the LEC without naming it; "
        "the shared citation resolver attributes a bare citation to the citing law."),
    ("BOE-A-2025-76", "Art. 20.Trece", "a786bis/LECrim"): (
        "true", "reference", "Art. 20.13 renumbers LECrim art. 786 bis as 787 bis while art. 746 still cites "
        "«artículo 786 bis»; still in force."),
}


def main() -> int:
    acts = []
    for p in sorted(REPLAY_DIR.glob("*.json")):
        m = json.loads(p.read_text(encoding="utf-8"))
        faults = []
        for f in m["faults"]:
            key = (m["act"], f["site"], f["target"])
            verdict, cls, reason = REVIEW.get(key, ("unreviewed", "", ""))
            faults.append({**f, "verdict": verdict, "class": cls, "reason": reason})
        found_ins = len(m["instructions"])
        parsed_ins = sum(1 for e in m["instructions"] if not e["unhandled"])
        acts.append({
            "act": m["act"],
            "title": m["title"],
            "url": f"https://www.boe.es/diario_boe/txt.php?id={m['act']}",
            "lean_module": m.get("lean_module"),
            "lean_modules": m.get("lean_modules", []),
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
            print(f"    {f['verdict']:10} {f['class']:11} [{f['kind']}] {f['site']} {f['target']}")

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
