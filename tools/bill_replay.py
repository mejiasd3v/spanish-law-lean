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
   generate `BillLint/Replay/<Name>.lean` (plus `<Name>_T<k>.lean` parts holding the replacement
   texts) with the pre-amendment provisions, the live cross-references that point into amended
   provisions, the patch, and kernel proofs (`decide +kernel`): `pre_refs_ok` and
   `replay_faults` (the exact fault list), per bin when the patch is split into independent bins.
5. Write a measurement record (`build/bill_replay/<Name>.json`): instructions found / parsed /
   linted, unhandled forms, recall/precision of the parsed targets against the blocks that the
   BOE consolidated XML records as changed by the act (ground truth), and wall time and peak RSS
   of every generated module.

The expected fault list in the module is computed by Lean itself (a first pass with `#eval`)
and then proved by the kernel; this tool does not reimplement the linter.

Usage:
    python3 tools/bill_replay.py BOE-A-2015-8167 --name LO7_2015_LJCA --laws BOE-A-1998-16718 --jobs 8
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
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import bill_parse  # noqa: E402
import check  # noqa: E402
from bill_state import build_state  # noqa: E402
from boe_parse import WORD_APARTADO_MAP, parse_subdivisions  # noqa: E402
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


def law_versions(law_id: str, act_id: str) -> tuple[str | None, set[str], set[str]]:
    """(earliest vigencia of the act's versions, block ids changed by an instruction of the act,
    block ids changed only by a law-wide term substitution of the act).

    The BOE marks term substitutions with a note "Se modifican las referencias a ...".
    """
    root = ET.parse(ROOT / "data" / "boe" / law_id / "texto.xml").getroot()
    dates, blocks, terms = [], set(), set()
    for b in root.iter("bloque"):
        for v in b.findall("version"):
            if v.get("id_norma") == act_id:
                dates.append(v.get("fecha_vigencia") or "")
                if b.get("tipo") == "precepto":
                    notes = [
                        "".join(p.itertext()) for p in v.iter("p")
                        if p.get("class") == "nota_pie" and act_id in "".join(p.itertext())
                    ]
                    if notes and all(re.match(r"\s*Se modifica(?:n)? (?:la|las) referencias?", n) for n in notes):
                        terms.add(b.get("id"))
                    else:
                        blocks.add(b.get("id"))
    return (min(dates) if dates else None), blocks, terms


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


_NUM_WORD = {}
for _w, _n in WORD_APARTADO_MAP.items():
    _NUM_WORD.setdefault(str(_n), _w)


def align_path(prov: dict | None, path: str) -> str:
    """Map numeric segments to word designations when the provision uses them ("1" -> "Uno")."""
    if not prov or not path:
        return path
    existing = {s["path"] for s in prov["subs"]}
    segs = path.split("/")
    for i, seg in enumerate(segs):
        prefix = "/".join(segs[:i])
        cand = f"{prefix}/{seg}" if prefix else seg
        word = _NUM_WORD.get(seg)
        wcand = f"{prefix}/{word}" if prefix else word
        if cand not in existing and word and wcand in existing:
            segs[i] = word
    return "/".join(segs)


def citing_subdivision(prov: dict, dst_key: str) -> tuple[str, int | None]:
    """Subdivision of `prov` whose paragraphs cite article `dst_key`, if exactly one does.

    Corpus references record the citing side at article level. A bill that rewrites only one
    apartado removes only the citations in that apartado, so the replay narrows the citing side
    when the citation can be placed in a single top-level subdivision; otherwise it stays at
    article level.
    """
    m = re.fullmatch(r"a(\d+)([a-z]*)", dst_key)
    if not m or not prov.get("subs"):
        return "", None
    num, suf = m.group(1), m.group(2)
    pat = re.compile(rf"\bart[íi]culos?\b[^;]{{0,120}}?\b{num}{(r'\s+' + suf) if suf else ''}(?![\d\w])", re.IGNORECASE)
    paras = prov["paragraphs"]
    hits = {i for i, x in enumerate(paras) if pat.search(x)}
    if not hits:
        return "", None
    # Owner of a paragraph: the last subdivision that starts on or before it (the deepest one).
    tops = [(s["line_idx"], s["path"]) for s in prov["subs"]]
    owners = set()
    for h in hits:
        owner = None
        for li, path in tops:
            if li <= h:
                owner = path
        if owner is None:
            return "", None
        owners.add(owner)
    if len(owners) != 1:
        return "", None
    path = owners.pop()
    idx = next(i for i, s in enumerate(prov["subs"]) if s["path"] == path)
    return path, idx


# ---------------------------------------------------------------- citations in new text

_LAW_MATCHERS, _NUM_MATCHERS = check.compile_law_matchers()


def extract_cites(paragraphs: list[str], src_boe: str, laws: dict) -> list[tuple[str, str, str, str]]:
    """Citations to corpus provisions in new text: (dst_boe, key, sub1, sub2)."""
    out = []
    for para in paragraphs:
        clean, _ = check.normalize_citations(check.strip_guillemet_quotes(para))
        for m in check.CITE_RE.finditer(clean):
            num = m.group("num").replace(".", "")
            latin = re.sub(r"\s+", "", (m.group("latin") or "")).lower().replace("á", "a")
            bislet = (m.group("bislet_p") or m.group("bislet") or "").lower()
            raw_sub1 = m.group("sub1")
            sub1 = check.WORD_SUB_MAP.get(raw_sub1.lower(), raw_sub1) if raw_sub1 else ""
            sub2 = (m.group("sub2") or "").replace(".", "").replace("°", "º")
            pre_ctx = clean[max(0, m.start() - 35): m.start()]
            target, _, _ = check.resolve_target_law(src_boe, pre_ctx, m.group("tail") or "", _LAW_MATCHERS, _NUM_MATCHERS)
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
    # Balanced concatenation keeps the term depth logarithmic in the text length.
    while len(chunks) > 1:
        # `List.append` rather than `++`: the `binop%` elaborator analyses a whole `++` tree at once.
        chunks = [f"(List.append {chunks[i]}\n    {chunks[i + 1]})" if i + 1 < len(chunks) else chunks[i]
                  for i in range(0, len(chunks), 2)]
    return chunks[0]


def ident(sec_id: str) -> str:
    return "s_" + re.sub(r"[^A-Za-z0-9]", "_", sec_id)


def lid(sid: str) -> str:
    """Provision id inside replay modules: `a88/CP` for `BOE-A-1995-25444/a88`.

    The kernel decides string equality byte by byte on UTF-8 arrays; putting the article key
    first makes almost every comparison fail at the first bytes instead of after the shared
    17-byte BOE prefix. The `Sec` values themselves are the pre-act state, not `EsLaw.Laws` values.
    """
    bid, key = sid.split("/", 1)
    spec = BY_BOE_ID.get(bid)
    return f"{key}/{spec.code if spec else bid}"


def emit_op(op: dict) -> str:
    k = op["k"]
    s = lean_str
    if k == "deleteSub":
        return f".deleteSub {s(lid(op['sec']))} {s(op['path'])} {s(op['site'])}"
    if k == "suppressSec":
        return f".suppressSec {s(lid(op['sec']))} {s(op['site'])}"
    if k == "addSub":
        return f".addSub {s(lid(op['sec']))} {s(op['path'])} {s(op['site'])}"
    if k == "renumberSub":
        return f".renumberSub {s(lid(op['sec']))} {s(op['old'])} {s(op['new'])} {s(op['site'])}"
    if k == "replaceText":
        return f".replaceText {s(lid(op['sec']))} {s(op['path'])} [] {op['text_def']} {s(op['site'])}"
    if k == "addSec":
        return f".addSec {s(lid(op['sec']))} {s(op['site'])}"
    if k == "setSubs":
        subs = ", ".join(s(x) for x in op["subs"])
        return f".setSubs {s(lid(op['sec']))} {s(op['path'])} [{subs}] {s(op['site'])}"
    if k == "cite":
        return f".cite {s(lid(op['src']))} {s(lid(op['dst']))} {s(op['path'])} {s(op['site'])}"
    if k == "renumberSec":
        return f".renumberSec {s(lid(op['old']))} {s(lid(op['new']))} {s(op['site'])}"
    raise ValueError(k)


def op_ids(o: dict, removed: frozenset[str] = frozenset()) -> list[str]:
    """Provisions an op depends on, primary first. A citation depends on the cited provision's
    final state, and on the citing provision only if the act suppresses or renumbers it
    (`checkCites` reads nothing else; a citing provision absent from a bin counts as live)."""
    if o["k"] == "cite":
        return [o["dst"], o["src"]] if o["src"] in removed else [o["dst"]]
    if o["k"] == "renumberSec":
        return [o["old"], o["new"]]
    return [o["sec"]]


MAX_BIN_OPS = 60


def make_bins(ops: list[dict], refs: list[dict]) -> list[list[int]]:
    """Group ops into bins of whole connected components of the provision graph.

    An op reads and writes only the provisions it names; faults couple provisions only through
    references (citing provision, cited provision), citations written by the bill, and
    renumbered provisions. Components never split across bins, so each bin's lint result does
    not depend on the other bins.
    """
    parent: dict[str, str] = {}

    def find(x: str) -> str:
        parent.setdefault(x, x)
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a: str, b: str) -> None:
        parent[find(a)] = find(b)

    removed = frozenset(o["sec"] for o in ops if o["k"] == "suppressSec") | frozenset(
        o["old"] for o in ops if o["k"] == "renumberSec")
    for o in ops:
        ids = op_ids(o, removed)
        for x in ids[1:]:
            union(ids[0], x)
    for r in refs:
        union(r["src"], r["dst"])
    comps: dict[str, list[int]] = {}
    for i, o in enumerate(ops):
        comps.setdefault(find(op_ids(o, removed)[0]), []).append(i)
    bins: list[list[int]] = []
    for idx in sorted(comps.values(), key=lambda v: v[0]):
        if bins and len(bins[-1]) + len(idx) <= MAX_BIN_OPS:
            bins[-1].extend(idx)
        else:
            bins.append(list(idx))
    for b in bins:
        b.sort()
    return bins or [[]]


def emit_module(name: str, act_id: str, title: str, header_notes: list[str], secs: dict[str, dict],
                refs: list[dict], ops: list[dict], expected: list[list[dict]] | None, dirty: set[int] = frozenset(),
                parts: list[list[int]] = (), bins: list[list[int]] = ([],)) -> str:
    in_part = {i for idx in parts for i in idx}
    single = len(bins) == 1
    removed = frozenset(o["sec"] for o in ops if o["k"] == "suppressSec") | frozenset(
        o["old"] for o in ops if o["k"] == "renumberSec")
    L = ["import BillLint.Kernel"]
    for k in range(len(parts)):
        L.append(f"import BillLint.Replay.{name}_T{k}")
    L += ["", "/-!", f"# Replay of {act_id}: {title}", "",
          "Generated by `tools/bill_replay.py`; do not edit. Every provision, subdivision, and",
          "cross-reference below is the state in force before the act, rebuilt from the per-block",
          "version history of the BOE consolidated XML (`tools/bill_state.py`). Every operation and",
          f"every replacement text comes from the official text of {act_id} (BOE `diario_boe/xml.php`).",
          "Provision ids are written key first (`a88/CP` for `BOE-A-1995-25444/a88`) to keep kernel",
          "string comparisons short.", ""]
    L += header_notes
    if not single:
        L += ["",
              f"The patch is split into {len(bins)} bins (`patch_b0` ..), each a union of whole connected",
              "components of the graph whose edges are references (citing and cited provision) and",
              "renumberings. A citation written by the act goes to the bin of the provision it cites, joined",
              "to the citing provision only when the act suppresses or renumbers that provision. Each",
              "`replay_faults_bK` is a kernel proof about its bin only. That the bins together give the",
              "whole-act result (up to the order of the list) follows from `lintBill` reading only the",
              "provisions an operation, reference, or citation depends on; this argument is not itself",
              "kernel-checked."]
    L += ["-/", "", f"namespace BillLint.Replay.{name}", "open EsLaw BillLint", "",
          f"/-- Official identifier of the replayed act. -/\ndef actId : String := {lean_str(act_id)}", ""]
    for sid, sec in secs.items():
        subs = ", ".join(f"({lean_str(p)}, {STATUS_LEAN[st]})" for p, st in sec["subs"])
        L.append(f"def {ident(sid)} : Sec := ⟨{lean_str(lid(sid))}, {STATUS_LEAN[sec['status']]}, [{subs}]⟩")
    L.append("")
    if parts:
        L.append(f"/-! Replacement texts and their wording checks are in `BillLint.Replay.{name}_T0` ..")
        L.append(f"`_T{len(parts) - 1}`, split by size to bound memory per module. -/")
        L.append("")
    for i, o in enumerate(ops):
        if i not in in_part:
            L.append(f"def op{i} : AmendmentOp := {emit_op(o)}")
    L.append("")
    CH = 16
    for b, bidx in enumerate(bins):
        sfx = "" if single else f"_b{b}"
        bin_ids = {x for i in bidx for x in op_ids(ops[i], removed)}
        brefs = [r for r in refs if r["dst"] in bin_ids or r["src"] in bin_ids]
        for r in brefs:
            bin_ids.update([r["src"], r["dst"]])
        bsecs = [sid for sid in secs if sid in bin_ids]
        chunks = [bidx[i: i + CH] for i in range(0, len(bidx), CH)] or [[]]
        L.append("/-- Provisions before the act: every provision the act names or cites, and every provision")
        L.append("whose live cross-references point into a provision the act changes. -/")
        L.append(f"def secs{sfx} : List Sec := [" + ", ".join(ident(x) for x in bsecs) + "]")
        L.append("")
        L.append("/-- Live cross-references before the act that point into a provision the act changes. -/")
        L.append(f"def refs{sfx} : List (String × Ref) := [")
        rl = []
        for r in brefs:
            idx = "none" if r["dst_idx"] is None else f"some {r['dst_idx']}"
            sidx = "none" if r.get("src_idx") is None else f"some {r['src_idx']}"
            rl.append(f"  ({lean_str(r['label'])}, ⟨⟨{ident(r['src'])}, {lean_str(r.get('src_path', ''))}, {sidx}⟩, ⟨{ident(r['dst'])}, {lean_str(r['dst_path'])}, {idx}⟩⟩)")
        L.append(",\n".join(rl))
        L.append("]")
        L.append("")
        for c, idx in enumerate(chunks):
            L.append(f"def chunk{sfx}_{c} : LawPatch := [{', '.join(f'op{i}' for i in idx)}]")
        L.append("/-- The act's amendment instructions, as parsed by `tools/bill_parse.py`. -/")
        L.append(f"def patch{sfx} : LawPatch := " + " ++ ".join(f"chunk{sfx}_{c}" for c in range(len(chunks))))
        L.append("")
        L.append("/-- The references before the act are all live (so every reported break is caused by the act). -/")
        L.append(f"theorem pre_refs_ok{sfx} : (refs{sfx}.map Prod.snd).all Ref.ok = true := by\n  decide +kernel")
        L.append("")
        if expected is None:
            L.append(f"#eval (lintBill secs{sfx} refs{sfx} patch{sfx}).forM fun f =>")
            L.append(f'  IO.println ("@@{b}\\t" ++ fmtFaultKind f.kind ++ "\\t" ++ f.billSite ++ "\\t" ++ f.target ++ "\\t" ++ f.detail)')
            continue
        for c, idx in enumerate(chunks):
            L.append(f"def schunk{sfx}_{c} : LawPatch := [{', '.join(f'sop{i}' for i in idx)}]")
            L.append(f"theorem chunk{sfx}_{c}_strip : chunk{sfx}_{c}.map stripText = schunk{sfx}_{c} := by")
            L.append(f"  simp only [chunk{sfx}_{c}, schunk{sfx}_{c}, List.map_cons, List.map_nil{''.join(f', strip{i}' for i in idx)}]")
        L.append(f"def patchStripped{sfx} : LawPatch := " + " ++ ".join(f"schunk{sfx}_{c}" for c in range(len(chunks))))
        L.append(f"theorem patch_strip{sfx} : patch{sfx}.map stripText = patchStripped{sfx} := by")
        L.append(f"  rw [patch{sfx}, patchStripped{sfx}]")
        lemmas = (["List.map_append"] if len(chunks) > 1 else []) + [f"chunk{sfx}_{c}_strip" for c in range(len(chunks))]
        L.append("  simp only [" + ", ".join(lemmas) + "]")
        L.append("")
        L.append("/-- Faults BillLint reports, computed on the state before the act took effect. -/")
        L.append(f"def expectedFaults{sfx} : List BillFault := [")
        L.append(",\n".join(
            f"  ⟨.{f['kind']}, {lean_str(f['site'])}, {lean_str(f['target'])}, {lean_str(f['detail'])}⟩"
            for f in expected[b]))
        L.append("]")
        L.append(f"theorem stripped_faults{sfx} : lintBill secs{sfx} refs{sfx} patchStripped{sfx} = expectedFaults{sfx} := by")
        L.append("  decide +kernel")
        L.append("/-- The exact fault list BillLint reports for the replayed act" + ("" if single else f" (bin {b})") + ". -/")
        L.append(f"theorem replay_faults{sfx} : lintBill secs{sfx} refs{sfx} patch{sfx} = expectedFaults{sfx} := by")
        L.append(f"  rw [← lintBill_map_stripText, patch_strip{sfx}]")
        L.append(f"  exact stripped_faults{sfx}")
        L.append("")
    if expected is None:
        L.append("#eval (patch_all.zip (patch_all.map stripText)).forM fun (a, b) =>")
        L.append('  IO.println ("@@S" ++ toString (decide (a = b)))')
    L.append(f"end BillLint.Replay.{name}")
    L.append("")
    out = "\n".join(L)
    if expected is None:
        allp = "def patch_all : LawPatch := [" + ", ".join(f"op{i}" for i in range(len(ops))) + "]\n"
        out = out.replace("#eval (patch_all.zip", allp + "#eval (patch_all.zip", 1)
    else:
        sops = []
        for i, o in enumerate(ops):
            if i not in in_part:
                sops.append(f"def sop{i} : AmendmentOp := {stripped_op(o, i, dirty)}")
                sops.append(f"theorem strip{i} : stripText op{i} = sop{i} := rfl")
        marker = "/-- Provisions before the act"
        out = out.replace(marker, "\n".join(sops) + "\n\n" + marker, 1)
    return out


def stripped_op(o: dict, i: int, dirty: set[int]) -> str:
    if o["k"] == "replaceText" and i not in dirty:
        return f".replaceText {lean_str(lid(o['sec']))} {lean_str(o['path'])} [] [] {lean_str(o['site'])}"
    return emit_op(o)


def text_parts(ops: list[dict], limit: int = 10000) -> list[list[int]]:
    """Group replaceText ops into parts of at most `limit` text characters (one op may exceed it)."""
    parts: list[list[int]] = []
    size = limit
    for i, o in enumerate(ops):
        if o["k"] != "replaceText":
            continue
        n = len(o["text"])
        if size + n > limit:
            parts.append([])
            size = 0
        parts[-1].append(i)
        size += n
    return parts


def emit_part(name: str, k: int, act_id: str, ops: list[dict], idx: list[int], final: bool, dirty: set[int]) -> str:
    L = ["import BillLint.Kernel", "", "/-!", f"# Replay of {act_id}: replacement texts, part {k}", "",
         f"Generated by `tools/bill_replay.py`; do not edit. Texts are the official text of {act_id}.",
         "Each `strip` theorem checks one text for wording slips (`lintTextSlips`) in the kernel.", "-/", "",
         f"namespace BillLint.Replay.{name}", "open EsLaw BillLint", ""]
    for i in idx:
        o = ops[i]
        o["text_def"] = f"text{i}"
        if len(o["text"]) > 4000:
            # Long literal: the elaborator and code generator recurse once per list element.
            L.append("set_option maxRecDepth 20000 in")
        L.append(f"/-- New text at {o['site']} for `{o['sec']}`{(' ' + o['path']) if o['path'] else ''}. -/")
        L.append(f"def text{i} : List Char :=\n    {lean_chars(o['text'])}")
        L.append(f"def op{i} : AmendmentOp := {emit_op(o)}")
        if final:
            L.append(f"def sop{i} : AmendmentOp := {stripped_op(o, i, dirty)}")
            L.append(f"theorem strip{i} : stripText op{i} = sop{i} := by\n  decide +kernel")
        L.append("")
    L.append(f"end BillLint.Replay.{name}")
    L.append("")
    return "\n".join(L)


# ---------------------------------------------------------------- main replay

def added_elsewhere(disps, law_ids: set[str]) -> dict[str, str]:
    """Provisions the act adds in corpus laws outside `law_ids`: {sec id: bill site}."""
    out: dict[str, str] = {}
    for d in disps:
        for ins in d.instructions:
            if ins.unhandled or ins.law in law_ids or ins.law is None:
                continue
            quoted = unquote(ins.quoted)
            for o in ins.ops:
                if o["op"] == "add_sec":
                    out.setdefault(f"{ins.law}/{o['prov']}", ins.site)
                elif o["op"] == "renumber_sec":
                    out.setdefault(f"{ins.law}/{o['new']}", ins.site)
                elif o["op"] == "structural_text":
                    for key, _ in split_articles(quoted):
                        out.setdefault(f"{ins.law}/{key}", ins.site)
    return out


def build_ops(disps, law_ids: set[str], states: dict[str, dict], measure: dict) -> tuple[list[dict], dict[str, set[str]]]:
    """Turn parsed instructions into concrete operations against the pre-act state.

    When new text cites a provision that the same act adds in another corpus law that is not
    replayed in this module, an `addSec` for it is included as context (no text, no checks of
    that law), so the citation is checked against the state after the whole act.
    """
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
                if re.match(r"Disposici[óo]n\s+\w+\s+\w+\.\s+Modificaci[óo]n\s+del\s+Real\s+Decreto\b.*\bpor\s+el\s+que\s+se\s+aprueba",
                            d.heading) and f"rd_{o.get('prov')}" in provs:
                    # The disposition amends the approving Real Decreto, not the Reglamento it approves.
                    o = {**o, "prov": f"rd_{o['prov']}"}
                if o.get("alt_prov") in provs:
                    # "artículo 216 bis.3" names the article `a216bis3`, not apartado 3 of `a216bis`.
                    dot = o["alt_strip"]
                    path = o.get("path", "")
                    path = "" if path == dot else path[len(dot) + 1:] if path.startswith(dot + "/") else path
                    o = {**o, "prov": o["alt_prov"], "path": path}
                key = o["prov"]
                for f in ("path", "old", "new"):
                    if f in o:
                        o = {**o, f: align_path(provs.get(key), o[f])}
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
    elsewhere = added_elsewhere(disps, law_ids)
    context = []
    for dsid in sorted({o["dst"] for o in ops if o["k"] == "cite"}):
        bid, key = dsid.split("/", 1)
        if bid not in law_ids and dsid in elsewhere:
            p = states.get(bid, {}).get("provisions", {}).get(key)
            if p is None or p["status"] != "inForce":
                context.append({"k": "addSec", "sec": dsid, "site": elsewhere[dsid]})
    measure["context_ops"] = len(context)
    return context + ops, touched


_MEASURE = (
    "import json, resource, subprocess, sys, time\n"
    "t = time.time()\n"
    "r = subprocess.run(sys.argv[1:], capture_output=True, text=True)\n"
    "u = resource.getrusage(resource.RUSAGE_CHILDREN)\n"
    "print(json.dumps({'s': time.time() - t, 'kb': u.ru_maxrss, 'rc': r.returncode, 'out': r.stdout[-4000:], 'err': r.stderr[-4000:]}))\n"
)


def measured_run(cmd: list[str], env: dict) -> tuple[float, int, subprocess.CompletedProcess]:
    """Run `cmd` in a fresh Python child; return (wall seconds, peak RSS in MB of its descendants, result)."""
    p = subprocess.run([sys.executable, "-c", _MEASURE, *cmd], cwd=ROOT, capture_output=True, text=True, env=env)
    d = json.loads(p.stdout)
    res = subprocess.CompletedProcess(cmd, d["rc"], d["out"], d["err"])
    return round(d["s"], 1), d["kb"] // 1024, res


def run(act_id: str, name: str, laws_filter: list[str] | None, jobs: int = 1) -> dict:
    root = load_act(act_id)
    meta = root.find("metadatos")
    title = (meta.findtext("titulo") or "").strip() if meta is not None else act_id
    act_vig = (meta.findtext("fecha_vigencia") or "").strip() if meta is not None else ""
    act_pub = (meta.findtext("fecha_publicacion") or "").strip() if meta is not None else ""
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
    term_only: dict[str, int] = {}
    for lid in law_ids:
        cut, blocks, terms = law_versions(lid, act_id)
        # The act can end blocks on publication (`fecha_caducidad`) before its dated versions apply.
        cutoffs[lid] = min(x for x in (cut, act_vig, act_pub) if x)
        sdir = build_state(cutoffs[lid])
        states[lid] = json.loads((sdir / "parsed" / f"{lid}.json").read_text(encoding="utf-8"))
        b2k = bloque_to_keys(lid)
        keys = {k for b in blocks for k in b2k.get(b, [])}
        # Section/chapter heading blocks are not provisions in the `Sec` model; count them apart.
        truth[lid] = {k for k in keys if PROVISION_KEY_RE.match(k)}
        headings[lid] = sorted(keys - truth[lid])
        term_only[lid] = len({k for b in terms for k in b2k.get(b, [])})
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
            "boe_changed_by_term_substitution_only": term_only[lid],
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
                src_prov = states.get(r["src_boe"], {}).get("provisions", {}).get(r["src_key"])
                src_path, src_idx = citing_subdivision(src_prov, r["dst_key"]) if src_prov else ("", None)
                refs.append({
                    "src": f"{r['src_boe']}/{r['src_key']}", "dst": dst, "dst_path": r["dst_path"],
                    "dst_idx": r["dst_idx"], "src_path": src_path, "src_idx": src_idx,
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
    env = dict(os.environ, PATH=f"{Path.home()}/.elan/bin:" + os.environ.get("PATH", ""))
    for old in LEAN_DIR.glob(f"{name}_T*.lean"):
        old.unlink()
    parts = text_parts(ops)
    olean_dir = ROOT / ".lake" / "build" / "lib" / "lean" / "BillLint" / "Replay"
    olean_dir.mkdir(parents=True, exist_ok=True)

    def compile_part(k: int, idx: list[int], final: bool, dirty: set[int]) -> dict:
        pp = LEAN_DIR / f"{name}_T{k}.lean"
        pp.write_text(emit_part(name, k, act_id, ops, idx, final, dirty), encoding="utf-8")
        sec_, mb, r = measured_run(["lake", "env", "lean", str(pp), "-o", str(olean_dir / f"{name}_T{k}.olean"),
                                    "-i", str(olean_dir / f"{name}_T{k}.ilean")], env)
        if r.returncode != 0:
            sys.stderr.write(r.stdout[-4000:] + r.stderr[-4000:])
            raise SystemExit(f"lean failed for {pp}")
        return {"module": f"BillLint.Replay.{name}_T{k}", "seconds": sec_, "peak_rss_mb": mb,
                "text_chars": sum(len(ops[i]["text"]) for i in idx)}

    def compile_parts(final: bool, dirty: set[int]) -> list[dict]:
        # Parts are independent modules; each is measured in its own child process.
        with ThreadPoolExecutor(max_workers=jobs) as ex:
            return list(ex.map(lambda kv: compile_part(kv[0], kv[1], final, dirty), enumerate(parts)))

    bins = make_bins(ops, refs)
    t0 = time.time()
    compile_parts(False, set())
    lean_path.write_text(emit_module(name, act_id, title, notes, secs, refs, ops, None, parts=parts, bins=bins),
                         encoding="utf-8")
    res = subprocess.run(["lake", "env", "lean", str(lean_path)], cwd=ROOT, capture_output=True, text=True, env=env)
    if res.returncode != 0:
        sys.stderr.write(res.stdout[-4000:] + res.stderr[-4000:])
        raise SystemExit(f"lean eval failed for {lean_path}")
    bin_faults: list[list[dict]] = [[] for _ in bins]
    dirty: set[int] = set()
    n_strip = 0
    for line in res.stdout.splitlines():
        if line.startswith("@@S"):
            if line.strip() == "@@Strue" and ops[n_strip]["k"] == "replaceText":  # unchanged: text has slips
                dirty.add(n_strip)
            n_strip += 1
        elif line.startswith("@@"):
            b, kind, site, target, detail = line[2:].split("\t", 4)
            bin_faults[int(b)].append({"kind": kind, "site": site, "target": target, "detail": detail})
    eval_seconds = round(time.time() - t0, 1)
    part_stats = compile_parts(True, dirty)
    faults = [f for bf in bin_faults for f in bf]
    lean_path.write_text(emit_module(name, act_id, title, notes, secs, refs, ops, bin_faults, dirty, parts, bins),
                         encoding="utf-8")
    seconds, peak_mb, res = measured_run(["lake", "env", "lean", str(lean_path)], env)
    if res.returncode != 0:
        sys.stderr.write(res.stdout[-4000:] + res.stderr[-4000:])
        raise SystemExit(f"kernel proof failed for {lean_path}")
    measure["lean_module"] = f"BillLint.Replay.{name}"
    measure["bins"] = len(bins)
    measure["lean_eval_seconds"] = eval_seconds
    measure["lean_check_seconds"] = seconds
    measure["lean_check_peak_rss_mb"] = peak_mb
    measure["lean_modules"] = [{"module": f"BillLint.Replay.{name}", "seconds": seconds, "peak_rss_mb": peak_mb}] + part_stats
    measure["ops"] = len(ops)
    measure["refs"] = len(refs)
    measure["secs"] = len(secs)
    measure["faults"] = faults
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    (OUT_DIR / f"{name}.json").write_text(json.dumps(measure, ensure_ascii=False, indent=1), encoding="utf-8")
    return measure


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("act_id")
    ap.add_argument("--name", required=True, help="Lean module name under BillLint.Replay")
    ap.add_argument("--laws", default="", help="comma-separated corpus BOE ids to replay (default: all amended)")
    ap.add_argument("--jobs", type=int, default=1, help="text-part modules compiled in parallel (default 1)")
    args = ap.parse_args()
    m = run(args.act_id, args.name, [x for x in args.laws.split(",") if x] or None, args.jobs)
    print(f"{m['act']}: {m['act_instructions_corpus_parsed']}/{m['act_instructions_corpus']} corpus instructions parsed "
          f"(act total {m['act_instructions_total']}); replayed laws: {', '.join(v['code'] for v in m['laws'].values())}")
    for lid, v in m["laws"].items():
        print(f"  {v['code']}: cutoff {v['cutoff']}, BOE-changed {v['boe_changed_provisions']}, parsed targets "
              f"{v['parsed_targets']}, found {v['found']}, missed {v['missed'][:12]}, extra {v['extra'][:12]}")
    print(f"  ops {m['ops']}, refs {m['refs']}, secs {m['secs']}, cites {m['cites']}, kernel check {m['lean_check_seconds']}s, peak {m['lean_check_peak_rss_mb']} MB")
    for st in m["lean_modules"]:
        print(f"  module {st['module']}: {st['seconds']}s, peak {st['peak_rss_mb']} MB"
              + (f", {st['text_chars']} text chars" if "text_chars" in st else ""))
    print(f"  faults: {len(m['faults'])}")
    for f in m["faults"]:
        print(f"    [{f['kind']}] {f['site']} ({f['target']}): {f['detail'][:200]}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
