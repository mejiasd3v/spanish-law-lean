#!/usr/bin/env python3
"""Generate `EsLaw/Rules/<CODE>.lean` from `rules/<CODE>.json` and `build/parsed/<BOE-ID>.json`.

Usage: python3 tools/rules_gen.py [CODE ...]   (default: every `rules/*.json`)

Each provision of the law becomes a `Coverage`; each subdivision (plus the provision's own
intro text) becomes an `Item` whose `basis` says how its rules were produced:

- `curated`: rules written in `rules/<CODE>.json` by reading the text;
- `auto`: rules produced by the keyword classifier in `tools/rules_auto.py` (CE only);
- `unread`: `read := false`, no rules. Nobody has analysed this text yet.

`tools/rules_check.py` re-reads the generated Lean file and fails if any quote is not verbatim
text of its own subdivision in `build/parsed/`.
"""

from __future__ import annotations

import sys
from collections import Counter

import rules_auto
from rules_lib import (
    OUT_DIR, RULES_DIR, Built, LocEmitter, Stats, Target, curated_norm, format_norm_lean,
    lean_ident, lean_str, load_law, load_rules, provision_items,
)


def auto_norms(law: dict, key: str, it) -> list[dict]:
    out = []
    for p in it.paras:
        n = rules_auto.auto_norm_from_para(law, key, p, it.parent_intro)
        n["refs"] = [Target(law["code"], k, path) for k, path in n["refs"]]
        out.append(n)
    return out


def build_provision(law: dict, key: str, spec: dict, policy: str) -> list[Built]:
    prov = law["provisions"][key]
    items = provision_items(prov)
    paths = [it.path for it in items]
    keys: set[str] = set()
    out: list[Built] = []
    for it in items:
        # A designation used twice in one provision (BOE numbering fault) is keyed "path@index".
        k = it.path if paths.count(it.path) == 1 else f"{it.path}@{it.idx}"
        keys.add(k)
        if k in spec:
            norms = [curated_norm(law["code"], key, prov, it, s) for s in spec[k]]
            if not norms:
                raise ValueError(f"{law['code']}:{key}/{it.path}: curated item with no rules")
            out.append(Built(it.path, it.idx, norms, "curated"))
        elif policy == "auto":
            out.append(Built(it.path, it.idx, auto_norms(law, key, it), "auto"))
        else:
            out.append(Built(it.path, it.idx, [], "unread"))
    unknown = set(spec) - keys
    if unknown:
        raise ValueError(f"{law['code']}:{key}: curated paths not in the text: {sorted(unknown)}")
    return out


def generate(code: str) -> tuple[str, Stats]:
    rules = load_rules(code)
    law = load_law(code)
    if rules["boe"] != law["boe_id"]:
        raise ValueError(f"rules/{code}.json is for {rules['boe']}, parsed law is {law['boe_id']}")
    policy = rules.get("uncurated", "unread")
    curated = rules["provisions"]
    unknown = set(curated) - set(law["provisions"])
    if unknown:
        raise ValueError(f"rules/{code}.json names provisions not in {code}: {sorted(unknown)}")
    locs = LocEmitter(code)
    st = Stats()
    body: list[str] = []
    cov_names: list[str] = []
    kinds: Counter = Counter()

    for key in law["provision_order"]:
        prov = law["provisions"][key]
        items = build_provision(law, key, curated.get(key, {}), policy)
        cov = f"cov_{key}"
        cov_names.append(cov)
        sec = locs.sec_term(code, key)
        comment = prov["title"].replace("-/", "- /")
        tag = " [curated Hohfeldian rules]" if key in curated else ""
        body.append(f"/-- {comment} (`{prov['id']}`){tag} -/")
        body.append(f"noncomputable def {cov} : Coverage := {{")
        body.append(f"  sec := {sec},")
        body.append("  items := [")
        blocks = []
        for b in items:
            st.items += 1
            st.norms += len(b.norms)
            st.by_basis[b.basis] += 1
            for n in b.norms:
                st.refs += len(n.get("refs", []))
                kinds[n["kind"]] += 1
            idx = "none" if b.idx is None else f"some {b.idx}"
            extra = {"curated": "", "auto": "      basis := .auto,\n", "unread": "      read := false,\n"}[b.basis]
            if b.norms:
                norms = ",\n".join(format_norm_lean(locs, n) for n in b.norms)
                rules_txt = f"      rules := [\n{norms}\n      ]\n"
            else:
                rules_txt = "      rules := []\n"
            blocks.append(
                f"    {{\n"
                f"      loc := ⟨{sec}, {lean_str(b.path)}, {idx}⟩,\n"
                f"{extra}{rules_txt}"
                f"    }}"
            )
        body.append(",\n".join(blocks))
        body.append("  ],")
        worded = ", ".join("none" if b.idx is None else f"some {b.idx}" for b in items)
        body.append(f"  worded := [{worded}]")
        body.append("}")
        body.append(f"theorem {cov}_ok : {cov}.ok = true := by decide +kernel")
        body.append(f"theorem {cov}_complete : {cov}.complete = true := by decide +kernel")
        body.append("")

    chunk_size = 30
    chunks: list[str] = []
    for ci in range(0, len(cov_names), chunk_size):
        part = cov_names[ci:ci + chunk_size]
        cname = f"coverages_{ci // chunk_size}"
        chunks.append(cname)
        body.extend([
            f"noncomputable def {cname} : List Coverage := [{', '.join(part)}]",
            f"theorem {cname}_ok : {cname}.all Coverage.ok = true := by",
            f"  simp only [{cname}, List.all_cons, List.all_nil, Bool.and_true, {', '.join(c + '_ok' for c in part)}]",
            f"theorem {cname}_complete : {cname}.all Coverage.complete = true := by",
            f"  simp only [{cname}, List.all_cons, List.all_nil, Bool.and_true, {', '.join(c + '_complete' for c in part)}]",
            "",
        ])
    n = len(cov_names)
    title = rules.get("title", law["title"])
    body.extend([
        f"/-- Complete typed rule coverage for all {n} preceptos of the {title}. -/",
        f"noncomputable def allCoverages : List Coverage := {' ++ '.join(chunks)}",
        "",
        f"theorem allCoverages_count : allCoverages.length = {n} := by decide +kernel",
        "",
        "theorem allCoverages_ok : allCoverages.all Coverage.ok = true := by",
        f"  simp only [allCoverages, List.all_append, Bool.and_true, {', '.join(c + '_ok' for c in chunks)}]",
        "",
        "theorem allCoverages_complete : allCoverages.all Coverage.complete = true := by",
        f"  simp only [allCoverages, List.all_append, Bool.and_true, {', '.join(c + '_complete' for c in chunks)}]",
        "",
        "/-- Items are exactly each provision's own text plus every official subdivision, in order. -/",
        "theorem allCoverages_spans : allCoverages.all Coverage.spans = true := by decide +kernel",
        "",
        "/-- Read items carry rules; unread items carry none. -/",
        "theorem allCoverages_honest : allCoverages.all Coverage.honest = true := by decide +kernel",
        "",
        "/-- Items whose rules a person wrote, items the keyword classifier wrote, and unread items. -/",
        f"theorem allCoverages_basis : Coverage.countItems allCoverages .curated = {st.by_basis['curated']} ∧",
        f"    Coverage.countItems allCoverages .auto = {st.by_basis['auto']} ∧",
        f"    Coverage.countUnread allCoverages = {st.by_basis['unread']} := by decide +kernel",
        "",
        f"theorem allCoverages_match_{code.lower()} :",
        f"    allCoverages.map (fun c => c.sec.id) = {locs.sec_term(code, law['provision_order'][0]).rsplit('.', 1)[0]}.all.map (fun s => s.id) := by decide +kernel",
        "",
        f"end EsLaw.Rules.{code}",
        "",
    ])
    st.provisions = n
    st.curated_provisions = len(curated)
    st.kinds = dict(kinds)
    head = locs.imports()
    header = ["import EsLaw.Kernel.Norm", *head, "", *rules["docstring"], "", f"namespace EsLaw.Rules.{code}",
              "open EsLaw", *(["open EsLaw.Const"] if "CE" in locs.used else []), ""]
    return "\n".join(header + body), st


def main(argv: list[str]) -> int:
    codes = argv or sorted(p.stem for p in RULES_DIR.glob("*.json"))
    for code in codes:
        text, st = generate(code)
        out = OUT_DIR / f"{code}.lean"
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(text, encoding="utf-8")
        print(
            f"Generated {out}: {st.provisions} provisions ({st.curated_provisions} hand-curated), "
            f"{st.items} items (curated {st.by_basis['curated']}, auto {st.by_basis['auto']}, "
            f"unread {st.by_basis['unread']}), {st.norms} Norm rules, {st.refs} verified Loc refs"
        )
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
