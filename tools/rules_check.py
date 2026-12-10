#!/usr/bin/env python3
"""Offline check of the generated rules modules against the parsed BOE text.

Usage: python3 tools/rules_check.py [EsLaw/Rules/<CODE>.lean ...]   (default: one per rules/*.json)

Lean's `Sec` carries no text, so the kernel cannot check that a `Norm.quote` is BOE text.
This script closes that gap. It parses the *generated Lean file* (not the generator's data) and
fails (exit 1) unless, for every rules module:

1. the coverages appear in the law's provision order, one per provision;
2. each coverage has exactly the items `provision_items` derives from the parsed text, in order,
   and each item `Loc` names the subdivision path stored at its index;
3. every `quote` is a verbatim substring of the text owned by its own item (its own
   subdivision's paragraphs, or the provision's intro text);
4. `read := false` items carry no rules, and every read item has at least one rule.

Trust: the reference text is `build/parsed/<BOE-ID>.json`, produced by `tools/boe_parse.py`
from the cached official BOE XML in `data/boe/`. This script does not re-verify that parse.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from rules_lib import OUT_DIR, RULES_DIR, load_law, provision_items  # noqa: E402

COV_RE = re.compile(r"^noncomputable def cov_(\S+) : Coverage := \{$")
SEC_RE = re.compile(r"^  sec := (?:\S+\.)?«([^»]+)»,$")
LOC_RE = re.compile(r'^      loc := ⟨(?:\S+\.)?«([^»]+)», "((?:[^"\\]|\\.)*)", (none|some (\d+))⟩,$')
QUOTE_RE = re.compile(r'^ +quote := "((?:[^"\\]|\\.)*)"$')
READ_RE = re.compile(r"^      read := (true|false),?$")
BASIS_RE = re.compile(r"^      basis := \.(\w+),?$")


def unescape(s: str) -> str:
    out, i = [], 0
    while i < len(s):
        c = s[i]
        if c == "\\" and i + 1 < len(s):
            nxt = s[i + 1]
            out.append({"n": "\n", "t": "\t", "\\": "\\", '"': '"'}.get(nxt, nxt))
            i += 2
        else:
            out.append(c)
            i += 1
    return "".join(out)


def parse_module(text: str) -> list[dict]:
    """Coverages as {key, sec, items: [{key, path, idx, quotes, read, basis}]}."""
    covs: list[dict] = []
    cur: dict | None = None
    item: dict | None = None
    for line in text.splitlines():
        if m := COV_RE.match(line):
            cur = {"key": m.group(1), "sec": None, "items": []}
            covs.append(cur)
            item = None
        elif cur is None:
            continue
        elif m := SEC_RE.match(line):
            cur["sec"] = m.group(1)
        elif m := LOC_RE.match(line):
            item = {"key": m.group(1), "path": unescape(m.group(2)),
                    "idx": None if m.group(4) is None else int(m.group(4)),
                    "quotes": [], "read": True, "basis": "curated"}
            cur["items"].append(item)
        elif (m := QUOTE_RE.match(line)) and item is not None:
            item["quotes"].append(unescape(m.group(1)))
        elif (m := READ_RE.match(line)) and item is not None:
            item["read"] = m.group(1) == "true"
        elif (m := BASIS_RE.match(line)) and item is not None:
            item["basis"] = m.group(1)
        elif line.startswith("theorem cov_"):
            cur, item = None, None
    return covs


def check_module(code: str, text: str) -> tuple[list[str], dict]:
    law = load_law(code)
    errs: list[str] = []
    covs = parse_module(text)
    order = law["provision_order"]
    if [c["key"] for c in covs] != order:
        errs.append(f"{code}: coverage order differs from provision order")
    stats = {"quotes": 0, "paras": 0, "quoted_paras": 0}
    for c in covs:
        key = c["key"]
        where = f"{code}:{key}"
        if key not in law["provisions"]:
            errs.append(f"{where}: no such provision")
            continue
        if c["sec"] != key:
            errs.append(f"{where}: sec is {c['sec']}")
        prov = law["provisions"][key]
        expected = provision_items(prov)
        got = [(i["path"], i["idx"]) for i in c["items"]]
        want = [(e.path, e.idx) for e in expected]
        if got != want:
            errs.append(f"{where}: items {got} differ from text structure {want}")
            continue
        for it, exp in zip(c["items"], expected):
            w = f"{where}/{it['path']}"
            if it["key"] != key:
                errs.append(f"{w}: item loc points at {it['key']}")
            if it["idx"] is not None and prov["subs"][it["idx"]]["path"] != it["path"]:
                errs.append(f"{w}: index {it['idx']} is not path {it['path']}")
            if not it["read"] and it["quotes"]:
                errs.append(f"{w}: unread item carries rules")
            if it["read"] and not it["quotes"]:
                errs.append(f"{w}: read item has no rules")
            own = "\n".join(exp.paras)
            for q in it["quotes"]:
                stats["quotes"] += 1
                if not q or q not in own:
                    errs.append(f"{w}: quote is not verbatim text of this item: {q[:90]!r}")
            if it["read"]:
                stats["paras"] += len(exp.paras)
                stats["quoted_paras"] += sum(1 for p in exp.paras if any(q in p or p in q for q in it["quotes"]))
    return errs, stats


def main(argv: list[str]) -> int:
    # Default: every generated module, i.e. every `rules/<CODE>.json` (Theorems.lean is hand-written).
    files = [Path(a) for a in argv] or [OUT_DIR / f"{p.stem}.lean" for p in sorted(RULES_DIR.glob("*.json"))]
    bad = 0
    for f in files:
        errs, st = check_module(f.stem, f.read_text(encoding="utf-8"))
        for e in errs:
            print(f"FAIL {e}")
        bad += len(errs)
        print(f"{'OK  ' if not errs else 'FAIL'} {f.name}: {st['quotes']} quotes verbatim-checked; "
              f"{st['quoted_paras']}/{st['paras']} paragraphs of read items are quoted")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
