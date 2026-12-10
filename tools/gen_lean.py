#!/usr/bin/env python3
"""Generate Lean 4 modules from build/parsed/*.json, build/refs.json, and build/faults.json.

Generates:
  EsLaw/Const/CE.lean          - Constitución Española structure + verified Index
  EsLaw/Laws/<Code>.lean       - Each Phase 1 statute structure + verified Index
  EsLaw/Refs/<Code>.lean       - Verified live cross-references per law (Ref.all_sound)
  EsLaw/Refs.lean              - Aggregated reference imports
  EsLaw/Faults.lean            - All detected faults with kernel-checked Fault.ok theorems
  EsLaw.lean                   - Root library file
"""

from __future__ import annotations

import json
import sys
from collections import defaultdict
from pathlib import Path

from corpus import boe_date, load_parsed_laws

ROOT = Path(__file__).resolve().parent.parent
PARSED_DIR = ROOT / "build" / "parsed"
BUILD_DIR = ROOT / "build"
ESLAW_DIR = ROOT / "EsLaw"


def lean_str(s: str) -> str:
    """Escape a Python string as a Lean 4 string literal."""
    out = (
        s.replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\n", "\\n")
        .replace("\r", "")
        .replace("\t", " ")
    )
    return f'"{out}"'


def lean_status(st: str) -> str:
    allowed = {"inForce", "repealed", "suppressed", "annulledTC", "expired", "unknown"}
    return f".{st}" if st in allowed else ".unknown"


def key_of(n: str) -> str:
    """Exact Python mirror of EsLaw.keyOf in EsLaw/Kernel/Index.lean."""
    if len(n) >= 2 and n[0] == "a" and n[1].isdigit():
        if len(n) >= 3 and n[2].isdigit():
            return n[:3]
        return n[:2]
    if len(n) >= 1 and n[0] == "a":
        return "a"
    if len(n) >= 2:
        return n[:2]
    return n


def lean_ident(key: str) -> str:
    return f"«{key}»"


def gen_law_module(law: dict) -> str:
    boe_id = law["boe_id"]
    module = law["module"]  # e.g. "Const.CE" or "Laws.CC"
    pfx = f"{boe_id}/"
    provs = law["provisions"]

    lines = [
        "import EsLaw.Kernel.Basic",
        "import EsLaw.Kernel.Index",
        "",
        f"/-! {law['title']} ({boe_id})",
        f"ELI: {law['url_eli']}",
        f"BOE consolidated text last updated: {boe_date(law.get('fecha_actualizacion', '')) or 'unknown'}.",
        "Texto consolidado de carácter meramente informativo; only the BOE gazette edition is official.",
        f"Generated from official BOE Open Data consolidated XML. -/",
        "",
        f"namespace EsLaw.{module}",
        "open EsLaw",
        "",
    ]

    # Emit each Sec definition
    for key in law["provision_order"]:
        p = provs[key]
        subs_str = ", ".join(
            f"({lean_str(s['path'])}, {lean_status(s['status'])})" for s in p["subs"]
        )
        comment = p["title"].replace("-/", "- /")
        lines.append(f"/-- {comment} (BOE block `{p['boe_bloque_id']}`, introduced by `{p['introduced_by']}`) -/")
        lines.append(
            f"noncomputable def {lean_ident(key)} : Sec := "
            f"⟨{lean_str(p['id'])}, {lean_status(p['status'])}, [{subs_str}]⟩"
        )
        lines.append("")

    # Build verified Index grouped by keyOf (strictly ascending key order)
    buckets: dict[str, list[str]] = defaultdict(list)
    for key in law["provision_order"]:
        buckets[key_of(key)].append(key)

    sorted_keys = sorted(buckets.keys())
    index_secs_order: list[str] = []
    group_terms: list[str] = []
    for k in sorted_keys:
        nums = buckets[k]
        index_secs_order.extend(nums)
        nums_str = ", ".join(lean_str(n) for n in nums)
        group_terms.append(f"⟨{lean_str(k)}, [{nums_str}]⟩")

    all_list = ", ".join(lean_ident(k) for k in law["provision_order"])
    idx_secs_list = ", ".join(lean_ident(k) for k in index_secs_order)
    groups_list = ", ".join(group_terms)

    n_provs = len(law["provision_order"])
    n_subs = sum(len(provs[k]["subs"]) for k in law["provision_order"])

    lines.extend([
        f"noncomputable def all : List Sec := [{all_list}]",
        "",
        f"noncomputable def indexSecs : List Sec := [{idx_secs_list}]",
        "",
        f"noncomputable def indexGroups : List Group := [{groups_list}]",
        "",
        f"noncomputable def indexPart : IndexPart :=",
        f"  ⟨{lean_str(pfx)}, \"\", \"\", indexSecs, indexGroups, by decide +kernel⟩",
        "",
        f"noncomputable def index : Index :=",
        f"  ⟨{lean_str(pfx)}, [indexPart], by decide +kernel⟩",
        "",
        f"/-- {n_provs} provisions and {n_subs} subdivisions. -/",
        f"theorem size : all.length = {n_provs} ∧ (all.map (fun s => s.subs.length)).sum = {n_subs} := by decide +kernel",
        "",
        f"end EsLaw.{module}",
        "",
    ])
    return "\n".join(lines)


def gen_refs_module(src_law: dict, refs: list[dict], laws_by_boe: dict[str, dict]) -> str:
    code = src_law["code"]
    needed_modules = {src_law["module"]}
    for r in refs:
        needed_modules.add(laws_by_boe[r["dst_boe"]]["module"])

    lines = ["import EsLaw.Kernel.Basic"]
    for mod in sorted(needed_modules):
        lines.append(f"import EsLaw.{mod}")
    lines.extend([
        "",
        f"/-! Verified live cross-references originating in {src_law['title']} ({src_law['boe_id']}). -/",
        "",
        f"namespace EsLaw.Refs.{code}",
        "open EsLaw",
        "",
    ])

    # Split into chunks of 80 refs per theorem for fast, low-memory kernel reduction
    chunk_size = 80
    chunk_names: list[str] = []
    for ci in range(0, len(refs), chunk_size):
        chunk = refs[ci : ci + chunk_size]
        cname = f"refs_{ci // chunk_size}"
        chunk_names.append(cname)
        items = []
        for r in chunk:
            src_mod = f"EsLaw.{laws_by_boe[r['src_boe']]['module']}"
            dst_mod = f"EsLaw.{laws_by_boe[r['dst_boe']]['module']}"
            src_idx = "none" if r["src_idx"] is None else f"some {r['src_idx']}"
            dst_idx = "none" if r["dst_idx"] is None else f"some {r['dst_idx']}"
            items.append(
                f"  ⟨⟨{src_mod}.{lean_ident(r['src_key'])}, {lean_str(r['src_path'])}, {src_idx}⟩, "
                f"⟨{dst_mod}.{lean_ident(r['dst_key'])}, {lean_str(r['dst_path'])}, {dst_idx}⟩⟩"
            )
        lines.append(f"noncomputable def {cname} : List Ref := [")
        lines.append(",\n".join(items))
        lines.append("]")
        lines.append(f"theorem {cname}_ok : {cname}.all Ref.ok = true := by decide +kernel")
        lines.append(
            f"theorem {cname}_sound : ∀ r ∈ {cname}, r.src.sec.has r.src.path = true ∧ "
            f"r.dst.sec.live r.dst.path = true := Ref.all_sound {cname}_ok"
        )
        lines.append("")

    lines.extend([
        f"noncomputable def count : Nat := {len(refs)}",
        f"end EsLaw.Refs.{code}",
        "",
    ])
    return "\n".join(lines)


def gen_faults_module(faults: list[dict], laws_by_boe: dict[str, dict]) -> str:
    needed_modules: set[str] = set()
    for f in faults:
        needed_modules.add(laws_by_boe[f["site_boe"]]["module"])
        ev = f["evidence"]
        if "target_boe" in ev:
            needed_modules.add(laws_by_boe[ev["target_boe"]]["module"])
        if "sec_boe" in ev:
            needed_modules.add(laws_by_boe[ev["sec_boe"]]["module"])
        if "other_boe" in ev:
            needed_modules.add(laws_by_boe[ev["other_boe"]]["module"])

    lines = [
        "import EsLaw.Kernel.Fault",
        "import EsLaw.Kernel.Chars",
    ]
    for mod in sorted(needed_modules):
        lines.append(f"import EsLaw.{mod}")

    lines.extend([
        "",
        "/-! All faults detected across Phase 1 Spanish laws.",
        "Every fault with `Evidence.proves = true` is proved directly by Lean's kernel via `decide +kernel`.",
        "Official TC rulings and reading-based findings are recorded with `Evidence.proves = false`. -/",
        "",
        "namespace EsLaw.Faults",
        "open EsLaw",
        "",
    ])

    proved_names: list[str] = []
    recorded_names: list[str] = []

    for i, f in enumerate(faults):
        fname = f"f_{i:03d}_{f['id']}"
        site_mod = f"EsLaw.{laws_by_boe[f['site_boe']]['module']}"
        site_idx = "none" if f["site_idx"] is None else f"some {f['site_idx']}"
        site_term = f"⟨{site_mod}.{lean_ident(f['site_key'])}, {lean_str(f['site_path'])}, {site_idx}⟩"

        ev = f["evidence"]
        etype = ev["type"]
        if etype == "notAmong":
            tmod = f"EsLaw.{laws_by_boe[ev['target_boe']]['module']}"
            ev_term = f"Evidence.notAmong {lean_str(ev['num'])} {lean_str(ev['target_code'])} {tmod}.index 0 1"
        elif etype == "missing":
            tmod = f"EsLaw.{laws_by_boe[ev['sec_boe']]['module']}"
            ev_term = f"Evidence.missing {tmod}.{lean_ident(ev['sec_key'])} {lean_str(ev['path'])}"
        elif etype == "inactive":
            tmod = f"EsLaw.{laws_by_boe[ev['sec_boe']]['module']}"
            ev_term = f"Evidence.inactive {tmod}.{lean_ident(ev['sec_key'])} {lean_str(ev['path'])}"
        elif etype == "duplicate":
            tmod = f"EsLaw.{laws_by_boe[ev['sec_boe']]['module']}"
            ev_term = f"Evidence.duplicate {tmod}.{lean_ident(ev['sec_key'])} {lean_str(ev['path'])}"
        elif etype == "parens":
            ev_term = f"Evidence.parens (chars! {lean_str(f['words'])})"
        elif etype == "annulledByTC":
            ev_term = f"Evidence.annulledByTC {site_term} {lean_str(ev['stc'])} {lean_str(ev['holding'])}"
        elif etype == "reading":
            ev_term = f"Evidence.reading {lean_str(ev['quote'])} {lean_str(ev['why'])}"
        elif etype == "overlap":
            omod = f"EsLaw.{laws_by_boe[ev['other_boe']]['module']}"
            oidx = "none" if ev.get("other_idx") is None else f"some {ev['other_idx']}"
            oloc = f"⟨{omod}.{lean_ident(ev['other_key'])}, {lean_str(ev.get('other_path', ''))}, {oidx}⟩"
            ev_term = f"Evidence.overlap {oloc} {lean_str(ev['term'])} {lean_str(ev['why'])}"
        elif etype == "gap":
            tmod = f"EsLaw.{laws_by_boe[ev['sec_boe']]['module']}"
            ev_term = (
                f"Evidence.gap {tmod}.{lean_ident(ev['sec_key'])} "
                f"{lean_str(ev['before'])} {lean_str(ev['skipped'])} {lean_str(ev['after'])}"
            )
        else:
            raise ValueError(f"Unknown evidence type: {etype}")

        if f["proved"]:
            proved_names.append(fname)
        else:
            recorded_names.append(fname)

        note_clean = f["note"].replace("-/", "- /")
        lines.extend([
            f"/-- [{f['kind']}] {note_clean} -/",
            f"noncomputable def {fname} : Fault := {{",
            f"  id := {lean_str(f['id'])},",
            f"  kind := .{f['kind']},",
            f"  site := {site_term},",
            f"  words := {lean_str(f['words'])},",
            f"  evidence := {ev_term},",
            f"  note := {lean_str(f['note'])},",
            f"  introducedBy := {lean_str(f['introduced_by'])}",
            "}",
            f"theorem {fname}_ok : {fname}.ok = true := by decide +kernel",
        ])
        if etype == "parens":
            # Fault.ok does not tie the proved characters to `words`; Fault.counted does.
            lines.append(f"theorem {fname}_counted : {fname}.counted := by simp only [Fault.counted, {fname}]")
        lines.append("")

    proved_list = ", ".join(proved_names)
    recorded_list = ", ".join(recorded_names)
    lines.extend([
        f"noncomputable def provedFaults : List Fault := [{proved_list}]",
        f"noncomputable def recordedFaults : List Fault := [{recorded_list}]",
        "noncomputable def allFaults : List Fault := provedFaults ++ recordedFaults",
        "",
        "theorem proved_are_proved : provedFaults.all (fun f => f.evidence.proves) = true := by decide +kernel",
        "theorem recorded_are_not_proved : recordedFaults.all (fun f => !f.evidence.proves) = true := by decide +kernel",
        f"theorem counts : provedFaults.length = {len(proved_names)} ∧ recordedFaults.length = {len(recorded_names)} := by decide +kernel",
        "",
        "end EsLaw.Faults",
        "",
    ])
    return "\n".join(lines)


def main() -> int:
    laws_by_boe = load_parsed_laws(PARSED_DIR)

    refs = json.loads((BUILD_DIR / "refs.json").read_text(encoding="utf-8"))
    faults = json.loads((BUILD_DIR / "faults.json").read_text(encoding="utf-8"))
    sem_path = BUILD_DIR / "semantic_faults.json"
    if sem_path.exists():
        seen_ids = {f["id"] for f in faults}
        for sf in json.loads(sem_path.read_text(encoding="utf-8")):
            if sf["id"] not in seen_ids:
                seen_ids.add(sf["id"])
                faults.append(sf)

    # 1. Generate law structure modules
    (ESLAW_DIR / "Const").mkdir(parents=True, exist_ok=True)
    (ESLAW_DIR / "Laws").mkdir(parents=True, exist_ok=True)
    (ESLAW_DIR / "Refs").mkdir(parents=True, exist_ok=True)

    law_modules: list[str] = []
    for boe_id, law in sorted(laws_by_boe.items(), key=lambda kv: kv[1]["module"]):
        mod_path = ESLAW_DIR / (law["module"].replace(".", "/") + ".lean")
        mod_path.write_text(gen_law_module(law), encoding="utf-8")
        law_modules.append(law["module"])
        print(f"Generated EsLaw/{law['module'].replace('.', '/')}.lean")

    # 2. Generate reference modules per source law
    refs_by_src: dict[str, list[dict]] = defaultdict(list)
    for r in refs:
        refs_by_src[r["src_boe"]].append(r)

    ref_modules: list[str] = []
    for boe_id, rlist in sorted(refs_by_src.items(), key=lambda kv: laws_by_boe[kv[0]]["code"]):
        src_law = laws_by_boe[boe_id]
        code = src_law["code"]
        mod_path = ESLAW_DIR / "Refs" / f"{code}.lean"
        mod_path.write_text(gen_refs_module(src_law, rlist, laws_by_boe), encoding="utf-8")
        ref_modules.append(f"Refs.{code}")
        print(f"Generated EsLaw/Refs/{code}.lean ({len(rlist)} refs)")

    (ESLAW_DIR / "Refs.lean").write_text(
        "\n".join(f"import EsLaw.{m}" for m in ref_modules) + "\n",
        encoding="utf-8",
    )

    # 3. Generate Faults module
    (ESLAW_DIR / "Faults.lean").write_text(gen_faults_module(faults, laws_by_boe), encoding="utf-8")
    print(f"Generated EsLaw/Faults.lean ({len(faults)} faults)")

    # 4. Generate root EsLaw.lean
    root_imports = ["import EsLaw.Kernel"]
    root_imports.extend(f"import EsLaw.{m}" for m in law_modules)
    # Every rules module (generated or hand-written) under EsLaw/Rules/, so regeneration never drops one
    root_imports.extend(
        f"import EsLaw.Rules.{p.relative_to(ESLAW_DIR / 'Rules').with_suffix('').as_posix().replace('/', '.')}"
        for p in sorted((ESLAW_DIR / "Rules").rglob("*.lean"))
    )
    root_imports.append("import EsLaw.Refs")
    root_imports.append("import EsLaw.Faults")
    (ROOT / "EsLaw.lean").write_text("\n".join(root_imports) + "\n", encoding="utf-8")
    print("Updated EsLaw.lean")
    return 0


if __name__ == "__main__":
    sys.exit(main())
