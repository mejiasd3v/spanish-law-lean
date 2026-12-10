#!/usr/bin/env python3
"""Replay a real amending act against the corpus as it stood before the act, and lint it in Lean.

Steps:
1. Load the act's official text (`build/bill_acts/<id>.xml`; fetched once from the BOE
   `diario_boe/xml.php` endpoint if missing).
2. Parse its amendment instructions with `bill_parse.parse_act`.
3. For each corpus law the act amends, rebuild the state in force the day before the act's
   changes to that law took effect (`bill_state.build_state`). The cut-off is the earliest
   `fecha_vigencia` of the act's versions in that law's consolidated XML.
4. Turn the parsed instructions into `BillLint.AmendmentOp` values against that state, and
   generate `BillLint/Replay/<Name>.lean` with the pre-amendment provisions, the live
   cross-references that point into amended provisions, the patch, and two theorems proved
   with `decide +kernel`: `pre_refs_ok` and `replay_faults` (the exact fault list).
5. Write a measurement record (`build/bill_replay/<id>.json`): instructions found / parsed /
   linted, unhandled forms, and recall/precision of the parsed targets against the blocks that
   the BOE consolidated XML records as changed by the act (ground truth).

The expected fault list in the module is computed by Lean itself (a first pass with `#eval`)
and then proved by the kernel; this tool does not reimplement the linter.

Usage:
    python3 tools/bill_replay.py BOE-A-2015-8167 --name LO7_2015 --laws BOE-A-1998-16718
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import time
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import bill_parse  # noqa: E402
import check  # noqa: E402
from bill_state import build_state  # noqa: E402
from boe_parse import parse_subdivisions  # noqa: E402
from corpus import BY_BOE_ID  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
ACTS_DIR = ROOT / "build" / "bill_acts"
OUT_DIR = ROOT / "build" / "bill_replay"
LEAN_DIR = ROOT / "BillLint" / "Replay"
BOE_ACT_URL = "https://www.boe.es/diario_boe/xml.php?id={id}"
USER_AGENT = "spanish-law-lean/0.1 (BOE open data client)"

STATUS_LEAN = {
    "inForce": ".inForce", "repealed": ".repealed", "suppressed": ".suppressed",
    "annulledTC": ".annulledTC", "expired": ".expired", "unknown": ".unknown",
}
PROVISION_KEY_RE = re.compile(r"^(?:rd_)?(?:a\d|a[a-z]|da|dt|dd|df)")
ART_HEADING_RE = re.compile(rf"^«?\s*Art[íi]culo\s+(?P<num>{bill_parse.ARTNUM})\s*\.", re.IGNORECASE)


# ---------------------------------------------------------------- inputs

def load_act(act_id: str) -> ET.Element:
    path = ACTS_DIR / f"{act_id}.xml"
    if not path.exists():
        ACTS_DIR.mkdir(parents=True, exist_ok=True)
        req = urllib.request.Request(BOE_ACT_URL.format(id=act_id), headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=60) as resp:
            path.write_bytes(resp.read())
        time.sleep(1.0)
    return ET.parse(path).getroot()


def law_versions(law_id: str, act_id: str) -> tuple[str | None, set[str]]:
    """(earliest vigencia of the act's versions, block ids with a version from the act)."""
    root = ET.parse(ROOT / "data" / "boe" / law_id / "texto.xml").getroot()
    dates, blocks = [], set()
    for b in root.iter("bloque"):
        for v in b.findall("version"):
            if v.get("id_norma") == act_id:
                dates.append(v.get("fecha_vigencia") or "")
                if b.get("tipo") == "precepto":
                    blocks.add(b.get("id"))
    return (min(dates) if dates else None), blocks


def bloque_to_keys(law_id: str) -> dict[str, list[str]]:
    d = json.loads((ROOT / "build" / "parsed" / f"{law_id}.json").read_text(encoding="utf-8"))
    out: dict[str, list[str]] = {}
    for k, p in d["provisions"].items():
        out.setdefault(p["boe_bloque_id"], []).append(k)
    return out


# ---------------------------------------------------------------- quoted text helpers

def unquote(paragraphs: list[str]) -> list[str]:
    out = []
    for i, x in enumerate(paragraphs):
        if i == 0:
            x = re.sub(r"^«\s*", "", x)
        if i == len(paragraphs) - 1:
            x = re.sub(r"»\s*\.?\s*$", "", x)
        out.append(x)
    return out


def split_articles(paragraphs: list[str]) -> list[tuple[str, list[str]]]:
    """Split quoted text into (article key, paragraphs) chunks at 'Artículo N.' headings."""
    chunks: list[tuple[str, list[str]]] = []
    for x in paragraphs:
        m = ART_HEADING_RE.match(x)
        if m:
            k = bill_parse.art_key(m.group("num"))
            if k:
                chunks.append((k, [x]))
                continue
        if chunks:
            chunks[-1][1].append(x)
    return chunks


def body_paragraphs(paragraphs: list[str]) -> list[str]:
    """Drop an 'Artículo N. Título.' heading line."""
    if paragraphs and ART_HEADING_RE.match(paragraphs[0]):
        return paragraphs[1:]
    return paragraphs


def sub_paths(paragraphs: list[str]) -> list[str]:
    subs, _ = parse_subdivisions(paragraphs, "inForce")
    seen, out = set(), []
    for s in subs:
        if s["path"] not in seen:
            seen.add(s["path"])
            out.append(s["path"])
    return out


def chunk_for_leaf(paragraphs: list[str], leaf: str) -> list[str] | None:
    """Paragraphs of the top-level subdivision `leaf` in quoted text, or None."""
    subs, _ = parse_subdivisions(paragraphs, "inForce")
    tops = [s for s in subs if "/" not in s["path"]]
    for i, s in enumerate(tops):
        if s["path"] == leaf:
            end = tops[i + 1]["line_idx"] if i + 1 < len(tops) else len(paragraphs)
            return paragraphs[s["line_idx"]: end]
    return None


def relative_subs(paragraphs: list[str], leaf: str) -> list[str] | None:
    """Subdivisions below the top-level `leaf` in quoted text, relative to it."""
    paths = sub_paths(paragraphs)
    if leaf not in paths:
        return None
    return [p[len(leaf) + 1:] for p in paths if p.startswith(leaf + "/")]


# ---------------------------------------------------------------- citations in new text

_LAW_MATCHERS, _NUM_MATCHERS = check.compile_law_matchers()


def extract_cites(paragraphs: list[str], src_boe: str, laws: dict) -> list[tuple[str, str, str, str]]:
    """Citations to corpus provisions in new text: (dst_boe, key, sub1, sub2)."""
    out = []
    for para in paragraphs:
        clean = check.strip_guillemet_quotes(para)
        for m in check.CITE_RE.finditer(clean):
            num = m.group("num").replace(".", "")
            latin = re.sub(r"\s+", "", (m.group("latin") or "")).lower().replace("á", "a")
            bislet = (m.group("bislet_p") or m.group("bislet") or "").lower()
            raw_sub1 = m.group("sub1")
            sub1 = check.WORD_SUB_MAP.get(raw_sub1.lower(), raw_sub1) if raw_sub1 else ""
            sub2 = (m.group("sub2") or "").replace(".", "")
            pre_ctx = clean[max(0, m.start() - 35): m.start()]
            target, _ = check.resolve_target_law(src_boe, pre_ctx, m.group("tail") or "", _LAW_MATCHERS, _NUM_MATCHERS)
            if target is None or target not in laws:
                continue
            provs = laws[target]["provisions"]
            cand_let = f"a{num}{latin}{bislet}" if (latin and bislet) else ""
            key = cand_let if cand_let and cand_let in provs else f"a{num}{latin}"
            out.append((target, key, sub1, sub2))
    return out


# ---------------------------------------------------------------- Lean emission

def lean_str(s: str) -> str:
    s = s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", " ").replace("\r", "")
    return f'"{s}"'


def lean_chars(s: str) -> str:
    """A `List Char` literal. The kernel checks these far faster than `String.toList` on a literal,
    which decodes UTF-8 bytes one by one."""
    esc = {"'": "'\\''", "\\": "'\\\\'", "\n": "'\\n'", "\t": "' '", "\r": "' '"}
    cs = [esc.get(c, f"'{c}'") for c in s]
    # Chunks keep each list literal shallow enough for the elaborator.
    chunks = ["[" + ", ".join(cs[i: i + 200]) + "]" for i in range(0, len(cs), 200)] or ["[]"]
    return " ++\n    ".join(chunks)


def ident(sec_id: str) -> str:
    return "s_" + re.sub(r"[^A-Za-z0-9]", "_", sec_id)


def emit_op(op: dict) -> str:
    k = op["k"]
    s = lean_str
    if k == "deleteSub":
        return f".deleteSub {s(op['sec'])} {s(op['path'])} {s(op['site'])}"
    if k == "suppressSec":
        return f".suppressSec {s(op['sec'])} {s(op['site'])}"
    if k == "addSub":
        return f".addSub {s(op['sec'])} {s(op['path'])} {s(op['site'])}"
    if k == "renumberSub":
        return f".renumberSub {s(op['sec'])} {s(op['old'])} {s(op['new'])} {s(op['site'])}"
    if k == "replaceText":
        return f".replaceText {s(op['sec'])} {s(op['path'])} [] {op['text_def']} {s(op['site'])}"
    if k == "addSec":
        return f".addSec {s(op['sec'])} {s(op['site'])}"
    if k == "setSubs":
        subs = ", ".join(s(x) for x in op["subs"])
        return f".setSubs {s(op['sec'])} {s(op['path'])} [{subs}] {s(op['site'])}"
    if k == "cite":
        return f".cite {s(op['src'])} {s(op['dst'])} {s(op['path'])} {s(op['site'])}"
    if k == "renumberSec":
        return f".renumberSec {s(op['old'])} {s(op['new'])} {s(op['site'])}"
    raise ValueError(k)


def emit_module(name: str, act_id: str, title: str, header_notes: list[str], secs: dict[str, dict],
                refs: list[dict], ops: list[dict], expected: list[dict] | None) -> str:
    L = []
    L.append("import BillLint.Kernel")
    L.append("")
    L.append("/-!")
    L.append(f"# Replay of {act_id}: {title}")
    L.append("")
    L.append("Generated by `tools/bill_replay.py`; do not edit. Every provision, subdivision, and")
    L.append("cross-reference below is the state in force before the act, rebuilt from the per-block")
    L.append("version history of the BOE consolidated XML (`tools/bill_state.py`). Every operation and")
    L.append(f"every replacement text comes from the official text of {act_id} (BOE `diario_boe/xml.php`).")
    L.append("")
    for n in header_notes:
        L.append(n)
    L.append("-/")
    L.append("")
    L.append(f"namespace BillLint.Replay.{name}")
    L.append("open EsLaw BillLint")
    L.append("")
    L.append(f'/-- Official identifier of the replayed act. -/\ndef actId : String := {lean_str(act_id)}')
    L.append("")
    for sid, sec in secs.items():
        subs = ", ".join(f"({lean_str(p)}, {STATUS_LEAN[st]})" for p, st in sec["subs"])
        L.append(f"def {ident(sid)} : Sec := ⟨{lean_str(sid)}, {STATUS_LEAN[sec['status']]}, [{subs}]⟩")
    L.append("")
    L.append("/-- Provisions before the act: every provision the act names or cites, and every provision")
    L.append("whose live cross-references point into a provision the act changes. -/")
    L.append("def secs : List Sec := [")
    L.append(",\n".join(f"  {ident(s)}" for s in secs))
    L.append("]")
    L.append("")
    L.append("/-- Live cross-references before the act that point into a provision the act changes. -/")
    L.append("def refs : List (String × Ref) := [")
    rl = []
    for r in refs:
        idx = "none" if r["dst_idx"] is None else f"some {r['dst_idx']}"
        rl.append(f"  ({lean_str(r['label'])}, ⟨⟨{ident(r['src'])}, \"\", none⟩, ⟨{ident(r['dst'])}, {lean_str(r['dst_path'])}, {idx}⟩⟩)")
    L.append(",\n".join(rl))
    L.append("]")
    L.append("")
    for i, o in enumerate(ops):
        if o["k"] == "replaceText":
            L.append(f"/-- New text at {o['site']} for `{o['sec']}`{(' ' + o['path']) if o['path'] else ''}. -/")
            L.append(f"def text{i} : List Char :=\n    {lean_chars(o['text'])}")
            o["text_def"] = f"text{i}"
    L.append("")
    L.append("/-- The act's amendment instructions for the replayed laws, as parsed by `tools/bill_parse.py`. -/")
    L.append("def patch : LawPatch := [")
    L.append(",\n".join(f"  {emit_op(o)}" for o in ops))
    L.append("]")
    L.append("")
    L.append("/-- The references before the act are all live (so every reported break is caused by the act). -/")
    L.append("theorem pre_refs_ok : (refs.map Prod.snd).all Ref.ok = true := by\n  decide +kernel")
    L.append("")
    if expected is None:
        L.append("#eval (lintBill secs refs patch).forM fun f =>")
        L.append('  IO.println ("@@" ++ fmtFaultKind f.kind ++ "\\t" ++ f.billSite ++ "\\t" ++ f.target ++ "\\t" ++ f.detail)')
    else:
        L.append("/-- Faults BillLint reports for the act, computed before the act took effect. -/")
        L.append("def expectedFaults : List BillFault := [")
        el = []
        for f in expected:
            el.append(f"  ⟨.{f['kind']}, {lean_str(f['site'])}, {lean_str(f['target'])}, {lean_str(f['detail'])}⟩")
        L.append(",\n".join(el))
        L.append("]")
        L.append("")
        L.append("/-- Kernel proof of the exact fault list for the replayed act. -/")
        L.append("set_option maxHeartbeats 0 in")
        L.append("theorem replay_faults : lintBill secs refs patch = expectedFaults := by\n  decide +kernel")
    L.append("")
    L.append(f"end BillLint.Replay.{name}")
    L.append("")
    return "\n".join(L)


# ---------------------------------------------------------------- main replay

def build_ops(disps, law_ids: set[str], states: dict[str, dict], measure: dict) -> tuple[list[dict], dict[str, set[str]]]:
    """Turn parsed instructions into concrete operations against the pre-act state."""
    ops: list[dict] = []
    touched: dict[str, set[str]] = {lid: set() for lid in law_ids}
    new_subs: dict[str, set[str]] = {}
    cite_jobs: list[tuple[str, str, list[str], str]] = []  # (law, src key, paragraphs, site)
    for d in disps:
        for ins in d.instructions:
            if ins.law not in law_ids:
                continue
            entry = {"site": ins.site, "text": ins.text[:300], "unhandled": ins.unhandled, "ops": []}
            measure["instructions"].append(entry)
            if ins.unhandled:
                continue
            law = ins.law
            provs = states[law]["provisions"]
            quoted = unquote(ins.quoted)
            replace_targets = [o for o in ins.ops if o["op"] in ("replace", "add_sub") and not o.get("text_only")]
            for o in ins.ops:
                site = ins.site
                if o["op"] == "structural_text":
                    for key, chunk in split_articles(quoted):
                        sid = f"{law}/{key}"
                        touched[law].add(key)
                        p = provs.get(key)
                        if p is None or p["status"] != "inForce":
                            ops.append({"k": "addSec", "sec": sid, "site": site})
                        ops.append({"k": "replaceText", "sec": sid, "path": "", "text": "\n".join(chunk), "site": site})
                        subs = sub_paths(body_paragraphs(chunk))
                        ops.append({"k": "setSubs", "sec": sid, "path": "", "subs": subs, "site": site})
                        new_subs.setdefault(sid, set()).update(subs)
                        cite_jobs.append((law, key, chunk, site))
                    continue
                key = o["prov"]
                sid = f"{law}/{key}"
                touched[law].add(key)
                if o["op"] == "suppress_sec":
                    ops.append({"k": "suppressSec", "sec": sid, "site": site})
                elif o["op"] == "delete_sub":
                    ops.append({"k": "deleteSub", "sec": sid, "path": o["path"], "site": site})
                elif o["op"] == "renumber_sub":
                    ops.append({"k": "renumberSub", "sec": sid, "old": o["old"], "new": o["new"], "site": site})
                elif o["op"] == "renumber_sec":
                    new_key = o["new"]
                    touched[law].add(new_key)
                    ops.append({"k": "renumberSec", "old": sid, "new": f"{law}/{new_key}", "site": site})
                elif o["op"] == "add_sec":
                    ops.append({"k": "addSec", "sec": sid, "site": site})
                    chunks = [c for k, c in split_articles(quoted) if k == key] or [quoted]
                    text = chunks[0]
                    ops.append({"k": "replaceText", "sec": sid, "path": "", "text": "\n".join(text), "site": site})
                    subs = sub_paths(body_paragraphs(text))
                    ops.append({"k": "setSubs", "sec": sid, "path": "", "subs": subs, "site": site})
                    new_subs.setdefault(sid, set()).update(subs)
                    cite_jobs.append((law, key, text, site))
                elif o["op"] in ("replace", "add_sub"):
                    path = o["path"]
                    if o["op"] == "add_sub":
                        ops.append({"k": "addSub", "sec": sid, "path": path, "site": site})
                    if not quoted:
                        if o["op"] == "replace":
                            ops.append({"k": "replaceText", "sec": sid, "path": path, "text": "", "site": site})
                        continue
                    if path == "":
                        text = quoted
                        rel = None if o.get("text_only") else sub_paths(body_paragraphs(quoted))
                    else:
                        leaf = path.rsplit("/", 1)[-1]
                        text = quoted
                        if len(replace_targets) > 1:
                            text = chunk_for_leaf(quoted, leaf) or []
                        rel = None if o.get("text_only") else relative_subs(text, leaf)
                    ops.append({"k": "replaceText", "sec": sid, "path": path, "text": "\n".join(text), "site": site})
                    if rel is not None:
                        ops.append({"k": "setSubs", "sec": sid, "path": path, "subs": rel, "site": site})
                        new_subs.setdefault(sid, set()).update(
                            [path] + [f"{path}/{r}" for r in rel] if path else rel)
                    cite_jobs.append((law, key, text, site))
            entry["ops"] = [o["op"] for o in ins.ops]
    # Citations in the new text.
    all_laws = {lid: st for lid, st in states.items()}
    n_cites = 0
    for law, key, paragraphs, site in cite_jobs:
        for dst_boe, dkey, sub1, sub2 in extract_cites(paragraphs, law, all_laws):
            dsid = f"{dst_boe}/{dkey}"
            path = ""
            if sub1:
                cand = f"{sub1}/{sub2}" if sub2 else sub1
                existing = {s["path"] for s in all_laws[dst_boe]["provisions"].get(dkey, {}).get("subs", [])}
                if cand in existing or cand in new_subs.get(dsid, set()):
                    path = cand
            src = f"{law}/{key}"
            if dsid == src and path == "":
                continue  # self-citation of the whole provision
            ops.append({"k": "cite", "src": src, "dst": dsid, "path": path, "site": site})
            n_cites += 1
    measure["cites"] = n_cites
    return ops, touched


def run(act_id: str, name: str, laws_filter: list[str] | None) -> dict:
    root = load_act(act_id)
    meta = root.find("metadatos")
    title = (meta.findtext("titulo") or "").strip() if meta is not None else act_id
    act_vig = (meta.findtext("fecha_vigencia") or "").strip() if meta is not None else ""
    disps = bill_parse.parse_act(root)

    all_ins = [i for d in disps for i in d.instructions]
    corpus_ins = [i for i in all_ins if i.law in BY_BOE_ID]
    law_ids = sorted({i.law for i in corpus_ins})
    if laws_filter:
        law_ids = [x for x in law_ids if x in laws_filter]

    measure: dict = {"act": act_id, "title": title, "laws": {}, "instructions": []}
    # Parser coverage over the whole act (all corpus laws), for the report.
    measure["act_instructions_total"] = len(all_ins)
    measure["act_instructions_corpus"] = len(corpus_ins)
    measure["act_instructions_corpus_parsed"] = sum(1 for i in corpus_ins if not i.unhandled)
    measure["act_unhandled_corpus"] = sorted(
        ({"site": i.site, "reason": i.unhandled, "text": i.text[:200]} for i in corpus_ins if i.unhandled),
        key=lambda x: x["site"])
    measure["act_unhandled_noncorpus"] = sum(1 for i in all_ins if i.unhandled and i.law not in BY_BOE_ID)

    states: dict[str, dict] = {}
    cutoffs: dict[str, str] = {}
    truth: dict[str, set[str]] = {}
    headings: dict[str, list[str]] = {}
    for lid in law_ids:
        cut, blocks = law_versions(lid, act_id)
        cutoffs[lid] = cut or act_vig
        sdir = build_state(cutoffs[lid])
        states[lid] = json.loads((sdir / "parsed" / f"{lid}.json").read_text(encoding="utf-8"))
        b2k = bloque_to_keys(lid)
        keys = {k for b in blocks for k in b2k.get(b, [])}
        # Section/chapter heading blocks are not provisions in the `Sec` model; count them apart.
        truth[lid] = {k for k in keys if PROVISION_KEY_RE.match(k)}
        headings[lid] = sorted(keys - truth[lid])
    # Citation targets in other corpus laws use the state of the earliest cut-off.
    base_cut = min(cutoffs.values())
    base_dir = build_state(base_cut)
    for p in (base_dir / "parsed").glob("*.json"):
        bid = p.stem
        if bid not in states:
            states[bid] = json.loads(p.read_text(encoding="utf-8"))

    ops, touched = build_ops(disps, set(law_ids), states, measure)

    # Ground truth comparison per law.
    for lid in law_ids:
        parsed_keys = touched[lid]
        t = truth[lid]
        measure["laws"][lid] = {
            "code": BY_BOE_ID[lid].code, "cutoff": cutoffs[lid],
            "boe_changed_provisions": len(t), "parsed_targets": len(parsed_keys),
            "found": len(t & parsed_keys),
            "missed": sorted(t - parsed_keys), "extra": sorted(parsed_keys - t),
            "boe_changed_heading_blocks": headings[lid],
        }

    # Snapshot: named provisions + provisions on either side of relevant refs.
    touched_ids = {f"{lid}/{k}" for lid in law_ids for k in touched[lid]}
    refs = []
    for lid in law_ids:
        rjson = json.loads((build_state(cutoffs[lid]) / "refs.json").read_text(encoding="utf-8"))
        for r in rjson:
            if r["dst_boe"] != lid:
                continue
            dst = f"{r['dst_boe']}/{r['dst_key']}"
            if dst in touched_ids:
                refs.append({
                    "src": f"{r['src_boe']}/{r['src_key']}", "dst": dst, "dst_path": r["dst_path"],
                    "dst_idx": r["dst_idx"],
                    "label": f"{r['src_code']} {r['src_key']} → {r['dst_code']} {r['dst_key']}"
                             + (f".{r['dst_path']}" if r["dst_path"] else ""),
                })
    needed = set(touched_ids)
    for r in refs:
        needed.update([r["src"], r["dst"]])
    for o in ops:
        if o["k"] == "cite":
            needed.update([o["src"], o["dst"]])
    secs: dict[str, dict] = {}
    for sid in sorted(needed):
        bid, key = sid.split("/", 1)
        st = states.get(bid)
        p = st["provisions"].get(key) if st else None
        if p is not None:
            secs[sid] = {"status": p["status"], "subs": [(s["path"], s["status"]) for s in p["subs"]]}

    notes = [f"Cut-off per law (state in force before this date, `fecha_vigencia` of the act's versions):"]
    for lid in law_ids:
        notes.append(f"* `{lid}` ({BY_BOE_ID[lid].code}): {cutoffs[lid]}")
    notes.append("")
    notes.append(f"Instructions: {sum(1 for e in measure['instructions'] if not e['unhandled'])} parsed of "
                 f"{len(measure['instructions'])} for these laws; operations: {len(ops)}; references: {len(refs)}.")

    LEAN_DIR.mkdir(parents=True, exist_ok=True)
    lean_path = LEAN_DIR / f"{name}.lean"
    lean_path.write_text(emit_module(name, act_id, title, notes, secs, refs, ops, None), encoding="utf-8")
    env = dict(os.environ, PATH=f"{Path.home()}/.elan/bin:" + os.environ.get("PATH", ""))
    t0 = time.time()
    res = subprocess.run(["lake", "env", "lean", str(lean_path)], cwd=ROOT, capture_output=True, text=True, env=env)
    if res.returncode != 0:
        sys.stderr.write(res.stdout[-4000:] + res.stderr[-4000:])
        raise SystemExit(f"lean eval failed for {lean_path}")
    faults = []
    for line in res.stdout.splitlines():
        if line.startswith("@@"):
            kind, site, target, detail = line[2:].split("\t", 3)
            faults.append({"kind": kind, "site": site, "target": target, "detail": detail})
    lean_path.write_text(emit_module(name, act_id, title, notes, secs, refs, ops, faults), encoding="utf-8")
    res = subprocess.run(["lake", "env", "lean", str(lean_path)], cwd=ROOT, capture_output=True, text=True, env=env)
    if res.returncode != 0:
        sys.stderr.write(res.stdout[-4000:] + res.stderr[-4000:])
        raise SystemExit(f"kernel proof failed for {lean_path}")
    measure["lean_module"] = f"BillLint.Replay.{name}"
    measure["lean_check_seconds"] = round(time.time() - t0, 1)
    measure["ops"] = len(ops)
    measure["refs"] = len(refs)
    measure["secs"] = len(secs)
    measure["faults"] = faults
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    (OUT_DIR / f"{act_id}.json").write_text(json.dumps(measure, ensure_ascii=False, indent=1), encoding="utf-8")
    return measure


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("act_id")
    ap.add_argument("--name", required=True, help="Lean module name under BillLint.Replay")
    ap.add_argument("--laws", default="", help="comma-separated corpus BOE ids to replay (default: all amended)")
    args = ap.parse_args()
    m = run(args.act_id, args.name, [x for x in args.laws.split(",") if x] or None)
    print(f"{m['act']}: {m['act_instructions_corpus_parsed']}/{m['act_instructions_corpus']} corpus instructions parsed "
          f"(act total {m['act_instructions_total']}); replayed laws: {', '.join(v['code'] for v in m['laws'].values())}")
    for lid, v in m["laws"].items():
        print(f"  {v['code']}: cutoff {v['cutoff']}, BOE-changed {v['boe_changed_provisions']}, parsed targets "
              f"{v['parsed_targets']}, found {v['found']}, missed {v['missed'][:12]}, extra {v['extra'][:12]}")
    print(f"  ops {m['ops']}, refs {m['refs']}, secs {m['secs']}, cites {m['cites']}, lean {m['lean_check_seconds']}s")
    print(f"  faults: {len(m['faults'])}")
    for f in m["faults"]:
        print(f"    [{f['kind']}] {f['site']} ({f['target']}): {f['detail'][:200]}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
