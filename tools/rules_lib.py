"""Law-agnostic machinery for the `EsLaw.Rules.*` layer (Python stdlib only).

Shared by `tools/rules_gen.py` (generator) and `tools/rules_check.py` (offline verifier):

- load parsed BOE laws from `build/parsed/<BOE-ID>.json` and find them by code (`CE`, `LGob`, ...);
- split each provision into items (provision intro text + one item per subdivision) and the
  verbatim paragraphs each item owns;
- resolve curated rule data (`rules/<CODE>.json`) into norms whose `quote` is verbatim BOE text;
- emit `Loc` terms into the generated structure modules (`EsLaw.Const.CE`, `EsLaw.Laws.*`) for
  intra-law and inter-law references, so Lean's kernel checks that every cited place exists;
- emit the Lean module with per-provision coverage theorems and law-wide aggregates.

Per-law curation lives in `rules/<CODE>.json`; the deterministic classifier used for uncurated
CE text lives in `tools/rules_auto.py`.
"""

from __future__ import annotations

import json
import re
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PARSED = ROOT / "build" / "parsed"
RULES_DIR = ROOT / "rules"
OUT_DIR = ROOT / "EsLaw" / "Rules"

NORM_FIELDS = ("kind", "who", "what", "cond", "exc", "when", "amt", "scope", "refs")
KINDS = {
    "duty", "prohibition", "permission", "power", "right", "exemption", "definition", "penalty",
    "effect", "establishment", "competence", "procedure", "purpose", "other",
}


# ---------------------------------------------------------------------------
# Loading
# ---------------------------------------------------------------------------

_LAWS: dict[str, dict] | None = None


def laws_by_code() -> dict[str, dict]:
    """All parsed laws keyed by their short code (`CE`, `LGob`, `LOTC`, ...)."""
    global _LAWS
    if _LAWS is None:
        _LAWS = {}
        for f in sorted(PARSED.glob("BOE-*.json")):
            d = json.loads(f.read_text(encoding="utf-8"))
            _LAWS[d["code"]] = d
    return _LAWS


def load_law(code: str) -> dict:
    laws = laws_by_code()
    if code not in laws:
        raise SystemExit(f"unknown law code {code!r}; parsed codes: {', '.join(sorted(laws))}")
    return laws[code]


def load_rules(code: str) -> dict:
    return json.loads((RULES_DIR / f"{code}.json").read_text(encoding="utf-8"))


# ---------------------------------------------------------------------------
# Lean text helpers
# ---------------------------------------------------------------------------

def lean_str(s: str) -> str:
    out = (
        s.replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\n", "\\n")
        .replace("\r", "")
        .replace("\t", " ")
    )
    return f'"{out}"'


def lean_list_str(xs: list[str]) -> str:
    if not xs:
        return "[]"
    return "[" + ", ".join(lean_str(x) for x in xs) + "]"


def lean_ident(key: str) -> str:
    return f"«{key}»"


def sub_index_map(prov: dict) -> dict[str, int]:
    """First index of each subdivision path (duplicate designations keep the first)."""
    idx: dict[str, int] = {}
    for i, s in enumerate(prov["subs"]):
        if s["path"] not in idx:
            idx[s["path"]] = i
    return idx


# ---------------------------------------------------------------------------
# References: "a87/1" (same law) or "CE:a161/1/a" (another parsed law)
# ---------------------------------------------------------------------------

@dataclass(frozen=True)
class Target:
    code: str
    key: str
    path: str


def parse_ref(ref: str, home: str) -> Target:
    code, _, rest = ref.rpartition(":")
    code = code or home
    key, _, path = rest.partition("/")
    return Target(code, key, path)


class LocEmitter:
    """Builds `Loc` terms for the law being generated (`home`) and any law it cites."""

    def __init__(self, home: str):
        self.home = home
        self.used: set[str] = {home}

    def sec_term(self, code: str, key: str) -> str:
        law = load_law(code)
        if key not in law["provisions"]:
            raise ValueError(f"{code} has no provision {key}")
        self.used.add(code)
        if code == "CE":
            return f"CE.{lean_ident(key)}"
        return f"EsLaw.{law['module']}.{lean_ident(key)}"

    def loc(self, t: Target) -> str:
        sec = self.sec_term(t.code, t.key)
        if t.path == "":
            return f"⟨{sec}, \"\", none⟩"
        smap = sub_index_map(load_law(t.code)["provisions"][t.key])
        if t.path not in smap:
            raise ValueError(f"Invalid subdivision path {t.code}:{t.key}/{t.path}")
        return f"⟨{sec}, {lean_str(t.path)}, some {smap[t.path]}⟩"

    def imports(self) -> list[str]:
        return [f"import EsLaw.{load_law(c)['module']}" for c in sorted(self.used, key=lambda c: (c != "CE", c))]


# ---------------------------------------------------------------------------
# Items: the text each subdivision owns
# ---------------------------------------------------------------------------

@dataclass
class ItemText:
    path: str
    idx: int | None
    paras: list[str]          # verbatim paragraphs owned by this item
    first_para: int           # index of paras[0] in prov["paragraphs"]
    parent_intro: str = ""


def provision_items(prov: dict) -> list[ItemText]:
    """Split a provision into its intro item (`""`, if it has own words) and one item per sub."""
    paras = prov["paragraphs"]
    subs = prov["subs"]
    if not subs:
        return [ItemText("", None, list(paras), 0)]
    out: list[ItemText] = []
    first = subs[0]["line_idx"]
    intro = " ".join(paras[:first]).strip() if first > 0 else ""
    if first > 0:
        out.append(ItemText("", None, paras[:first], 0))
    own: dict[str, str] = {}
    for i, s in enumerate(subs):
        end = subs[i + 1]["line_idx"] if i + 1 < len(subs) else len(paras)
        mine = paras[s["line_idx"]:end]
        own.setdefault(s["path"], " ".join(mine))
        # Parent text: the enclosing subdivision ("1" for "1/a"), else the provision's intro.
        parent = own.get(s["path"].rpartition("/")[0], intro) if "/" in s["path"] else intro
        out.append(ItemText(s["path"], i, mine, s["line_idx"], parent))
    return out


# ---------------------------------------------------------------------------
# Curated norms
# ---------------------------------------------------------------------------

def curated_norm(code: str, key: str, prov: dict, it: ItemText, spec: dict) -> dict:
    """Resolve one curated spec into a norm dict with a verbatim `quote`."""
    bad = set(spec) - set(NORM_FIELDS) - {"para", "quote", "note"}
    if bad:
        raise ValueError(f"{code}:{key}/{it.path}: unknown fields {sorted(bad)}")
    if spec.get("kind") not in KINDS:
        raise ValueError(f"{code}:{key}/{it.path}: bad kind {spec.get('kind')!r}")
    n = {f: spec[f] for f in NORM_FIELDS if f in spec}
    if "para" in spec:
        n["quote"] = prov["paragraphs"][spec["para"]]
    elif "quote" in spec:
        n["quote"] = spec["quote"]
    else:
        raise ValueError(f"{code}:{key}/{it.path}: norm needs `para` or `quote`")
    own = "\n".join(it.paras)
    if n["quote"] not in own:
        raise ValueError(f"{code}:{key}/{it.path}: quote is not verbatim text of this item: {n['quote'][:80]!r}")
    n["refs"] = [parse_ref(r, code) for r in spec.get("refs", [])]
    return n


# ---------------------------------------------------------------------------
# Lean emission
# ---------------------------------------------------------------------------

def format_norm_lean(locs: LocEmitter, n: dict, indent: str = "        ") -> str:
    fields = [
        f"kind := .{n['kind']}",
        f"who := {lean_str(n['who'])}",
        f"what := {lean_str(n['what'])}",
    ]
    if n.get("cond"):
        fields.append(f"cond := {lean_list_str(n['cond'])}")
    if n.get("exc"):
        fields.append(f"exc := {lean_list_str(n['exc'])}")
    if n.get("when"):
        fields.append(f"when := {lean_str(n['when'])}")
    if n.get("amt"):
        fields.append(f"amt := {lean_str(n['amt'])}")
    if n.get("scope"):
        fields.append(f"scope := {lean_str(n['scope'])}")
    if n.get("refs"):
        fields.append(f"refs := [{', '.join(locs.loc(t) for t in n['refs'])}]")
    fields.append(f"quote := {lean_str(n['quote'])}")
    inner = f",\n{indent}  ".join(fields)
    return f"{indent}{{\n{indent}  {inner}\n{indent}}}"


@dataclass
class Built:
    """One generated item, ready to emit."""
    path: str
    idx: int | None
    norms: list[dict]
    basis: str  # "curated" | "auto" | "unread"


@dataclass
class Stats:
    provisions: int = 0
    curated_provisions: int = 0
    items: int = 0
    norms: int = 0
    refs: int = 0
    by_basis: dict = field(default_factory=lambda: {"curated": 0, "auto": 0, "unread": 0})
    kinds: dict = field(default_factory=dict)
