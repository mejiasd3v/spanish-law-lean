#!/usr/bin/env python3
"""Generate or check the Lean -> Go IRPF conformance vectors.

The verified Lean calculator (`lake exe taxcalc --json`) is the reference. This script runs it
on a fixed, deterministic input set and writes web/irpf/testdata/lean_golden.json. The Go test
`TestLeanGoldenVectors` (web/irpf) compares the Go port against that file to the cent, so the
Go test needs no Lean toolchain.

Usage:
  lake build taxcalc
  python3 tools/taxcalc_golden.py            # regenerate the committed vectors
  python3 tools/taxcalc_golden.py --check    # fail if the committed vectors differ from Lean
                                             # (skips with exit 0 when the binary is absent)
"""

from __future__ import annotations

import argparse
import json
import random
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BIN = ROOT / ".lake" / "build" / "bin" / "taxcalc"
OUT = ROOT / "web" / "irpf" / "testdata" / "lean_golden.json"

FIELDS = ("salary", "ss", "other", "savings", "children", "under3", "age",
          "asc65", "asc75", "disability", "payers", "secondPayer")
DEFAULT = dict(salary=0, ss=0, other=0, savings=0, children=0, under3=0, age=35,
               asc65=0, asc75=0, disability="none", payers=1, secondPayer=0)
FLAG = {"secondPayer": "--second-payer"}


def case(name: str, **kw) -> tuple[str, dict]:
    unknown = set(kw) - set(FIELDS)
    if unknown:
        raise ValueError(f"unknown fields {unknown}")
    return name, {**DEFAULT, **kw}


def vectors() -> list[tuple[str, dict]]:
    v: list[tuple[str, dict]] = []
    # Art. 63 / Art. 65 general scale boundaries (salary 0, so base general = other income).
    for b in (5550, 12450, 20200, 35200, 60000, 300000):
        for d in (-1, 0, 1):
            v.append(case(f"general_boundary_{b}{d:+d}", other=b + d))
    v.append(case("general_minimo_plus_bracket", other=5550 + 12450))
    # Arts. 66 / 76 savings scale boundaries, with and without general base to absorb the minimum.
    for b in (6000, 50000, 200000, 300000):
        for d in (-1, 0, 1):
            v.append(case(f"savings_boundary_{b}{d:+d}", other=5550, savings=b + d))
    v.append(case("savings_absorbs_minimo", savings=12000, salary=8000, age=78))
    v.append(case("savings_only_minimo", savings=4000))
    v.append(case("ultra_savings", other=2000, savings=350000, age=55))
    # Art. 20 breakpoints on rendimiento neto previo (salary - SS), SS = 1.000 €.
    for rnt in (14851, 14852, 14853, 17673, 17674, 19747, 19748):
        v.append(case(f"art20_rnt_{rnt}", salary=rnt + 1000, ss=1000))
    for g in range(14800, 21801, 100):
        v.append(case(f"art20_sweep_{g}", salary=g, ss=1000))
    # Art. 20 and DA 61.ª non-work income test (6.500 €).
    for nw in (6500, 6501):
        v.append(case(f"nonwork_other_{nw}", salary=16000, ss=1000, other=nw))
        v.append(case(f"nonwork_savings_{nw}", salary=16000, ss=1000, savings=nw))
        v.append(case(f"nonwork_mixed_{nw}", salary=18000, ss=1100, other=nw - 3000, savings=3000))
    # DA 61.ª (2026) breakpoints and taper, SS about 6,5 % of gross (an input, not a statute figure).
    for g in (17093, 17094, 17095, 20047, 20048, 20049):
        v.append(case(f"da61_gross_{g}", salary=g, ss=round(g * 0.065)))
    for g in range(16000, 21001, 250):
        v.append(case(f"da61_sweep_{g}", salary=g, ss=round(g * 0.065)))
    v.append(case("da61_limit_binds_low_cuota", salary=12000, ss=780))
    v.append(case("da61_with_savings_share", salary=17000, ss=1100, savings=3000))
    v.append(case("da61_with_children", salary=19000, ss=1235, children=2, under3=1))
    # Theorem witnesses.
    v.append(case("smi2024_theorem8", salary=15876, ss=1024))
    v.append(case("taper_18400", salary=18400, ss=1000))
    v.append(case("taper_18500", salary=18500, ss=1000))
    v.append(case("taper_16500", salary=16500, ss=1000))
    v.append(case("taper_16600", salary=16600, ss=1000))
    v.append(case("taper_19500", salary=19500, ss=1000))
    v.append(case("taper_19600", salary=19600, ss=1000))
    # Art. 19.2.f cap and SS larger than gross.
    v.append(case("art19_cap_low_gross", salary=1500, ss=100))
    v.append(case("ss_exceeds_gross", salary=1000, ss=1500))
    # Arts. 57-60 minimums.
    for age in (64, 65, 66, 74, 75, 76):
        v.append(case(f"age_{age}", salary=28000, age=age, savings=2000))
    for n in range(0, 7):
        for u in sorted({0, min(n, 1), min(n, 2), n}):
            v.append(case(f"children_{n}_under3_{u}", salary=45000, ss=2900, children=n, under3=u))
    v.append(case("under3_exceeds_children", salary=45000, ss=2900, children=1, under3=3))
    for a65, a75 in ((1, 0), (2, 1), (2, 2), (1, 3)):
        v.append(case(f"ascendants_{a65}_{a75}", salary=32000, ss=2050, asc65=a65, asc75=a75))
    for dis in ("moderate", "assistance", "severe"):
        v.append(case(f"disability_{dis}_low", salary=16000, ss=1040, disability=dis))
        v.append(case(f"disability_{dis}_mid", salary=38000, ss=2400, disability=dis))
    # Art. 96 filing thresholds.
    for g in (15876, 15877):
        v.append(case(f"file_two_payers_{g}", salary=g, ss=1000, payers=2, secondPayer=2500))
    for sp in (1500, 1501):
        v.append(case(f"file_second_payer_{sp}", salary=17000, ss=1100, payers=2, secondPayer=sp))
    for g in (22000, 22001):
        v.append(case(f"file_one_payer_{g}", salary=g, ss=1400))
    for s in (1600, 1601):
        v.append(case(f"file_savings_{s}", salary=10000, savings=s))
    for o in (1000, 1001):
        v.append(case(f"file_other_{o}", salary=10000, other=o))
    v.append(case("file_total_le_1000", salary=600, savings=300, other=100))
    v.append(case("payers_zero", salary=17000, ss=1100, payers=0, secondPayer=3000))
    # Demo scenarios and high incomes.
    v.append(case("single_35000", salary=35000, ss=2258))
    v.append(case("family_60000", salary=60000, ss=3600, savings=10000, children=2, under3=1, age=40))
    v.append(case("high_350000", salary=350000, ss=3800, savings=80000, age=48))
    v.append(case("very_high_2m", salary=2000000, ss=4500, other=50000, savings=600000))
    v.append(case("zero_everything"))
    # Deterministic pseudo-random profiles.
    rng = random.Random(20261231)
    for i in range(120):
        salary = rng.choice([0, rng.randint(0, 25000), rng.randint(0, 120000), rng.randint(0, 400000)])
        children = rng.randint(0, 5)
        asc65 = rng.randint(0, 2)
        v.append(case(
            f"random_{i:03d}",
            salary=salary,
            ss=min(salary, round(salary * rng.uniform(0.0, 0.07))),
            other=rng.choice([0, 0, rng.randint(0, 8000), rng.randint(0, 60000)]),
            savings=rng.choice([0, 0, rng.randint(0, 8000), rng.randint(0, 120000)]),
            children=children,
            under3=rng.randint(0, children),
            age=rng.randint(18, 90),
            asc65=asc65,
            asc75=rng.randint(0, asc65),
            disability=rng.choice(["none", "none", "none", "moderate", "assistance", "severe"]),
            payers=rng.randint(1, 3),
            secondPayer=rng.choice([0, rng.randint(0, 5000)]),
        ))
    names = [n for n, _ in v]
    assert len(names) == len(set(names)), "duplicate vector names"
    return v


def run_lean(inp: dict) -> dict:
    args = [str(BIN), "--json"]
    for k in FIELDS:
        args += [FLAG.get(k, f"--{k}"), str(inp[k])]
    out = subprocess.run(args, check=True, capture_output=True, text=True).stdout
    return json.loads(out)


def render(vs: list[tuple[str, dict]]) -> str:
    """Serialize with 4-space indentation, the style `vp check` (web/) enforces for JSON."""
    doc = {
        "meta": {
            "source": "lake exe taxcalc --json (TaxCalc, Ley 35/2006, tax year 2026)",
            "regenerate": "lake build taxcalc && python3 tools/taxcalc_golden.py",
            "inputsAreWholeEuros": True,
        },
        "vectors": [{"name": name, "input": inp, "lean": run_lean(inp)} for name, inp in vs],
    }
    return json.dumps(doc, ensure_ascii=False, indent=4) + "\n"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true", help="compare the committed file with fresh Lean output")
    args = ap.parse_args()
    if not BIN.exists():
        msg = f"skip: {BIN.relative_to(ROOT)} not built (run `lake build taxcalc`)"
        if args.check:
            print(msg)
            return 0
        print(msg, file=sys.stderr)
        return 2
    text = render(vectors())
    if args.check:
        if not OUT.exists() or OUT.read_text(encoding="utf-8") != text:
            print(f"FAIL {OUT.relative_to(ROOT)} differs from Lean output; regenerate it", file=sys.stderr)
            return 1
        print(f"ok: {OUT.relative_to(ROOT)} matches lake exe taxcalc --json")
        return 0
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(text, encoding="utf-8")
    print(f"wrote {len(vectors())} vectors to {OUT.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
