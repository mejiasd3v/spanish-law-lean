#!/usr/bin/env python3
"""Parse Spanish amendment instructions into BillLint operations.

Input: the official text of an amending act (BOE `diario_boe/xml.php` XML) or of a bill.
Output: for each amending disposition, its instructions ("Uno. Se modifica el apartado 2 del
artículo 5, que queda redactado como sigue:"), the quoted new text that follows each instruction,
and the operations parsed from the instruction sentence.

The parser is deliberately narrow. Each instruction is either parsed into operations or recorded
as unhandled with a reason, so that coverage can be measured. Handled forms:

* modify:   "Se modifica(n) el/los artículo(s) | apartado(s) | letra(s) | párrafo(s) | número(s) |
             ordinal(es) ... del artículo N", "Se da nueva redacción al ...", "El artículo N queda
             redactado ..."
* add:      "Se añade/introduce/incorpora/adiciona un (nuevo) artículo N bis | apartado N | letra x)
             al/en el ..."
* suppress: "Se suprime(n) ...", "Queda(n) derogado(s) ...", "quedan sin contenido los artículos
             ...", "Se suprimen las secciones ..., integradas por los artículos N a M"
* renumber: "volviéndose a enumerar la actual letra f) como letra e)", "pasando el actual apartado
             N a numerarse como M", "que pasa a ser apartado M"
* rewrite of a structural unit: "La sección 3.ª ..., integrada por los artículos 86 a 93, queda
             redactada ..." (each article heading in the quoted text becomes a modify or add).

Several clauses in one sentence ("Se modifica la letra m) y se añade una nueva letra n) en el
apartado 1 del artículo 10") share the provision named in any of them.

Usage:
    python3 tools/bill_parse.py build/bill_acts/BOE-A-2023-4513.xml
"""

from __future__ import annotations

import json
import re
import sys
import xml.etree.ElementTree as ET
from dataclasses import dataclass, field
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from boe_parse import (  # noqa: E402
    LATIN_ORDER,
    canonical_keys_for_bloque,
    normalize_latin_suffix,
    parse_spanish_cardinal,
    parse_spanish_ordinal,
)
from corpus import PHASE1_LAWS  # noqa: E402

LATIN = (
    r"(?:quinquiesdecies|sexiesdecies|septiesdecies|octiesdecies|noniesdecies|terdecies|quaterdecies|"
    r"undecies|duodecies|quinquies|septies|vicies|sexies|octies|nonies|decies|quater|quáter|bis|ter)"
)
NUMWORD = (
    r"(?:uno|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|once|doce|trece|catorce|quince|"
    r"dieciséis|diecisiete|dieciocho|diecinueve|veinte|veinti\w+|treinta|cuarenta|cincuenta|"
    r"sesenta|setenta|ochenta|noventa|cien|ciento|\w+cientos)"
)
ARTNUM = rf"(?:\d+(?:\s+{LATIN})?|{NUMWORD}(?:\s+(?:y\s+)?{NUMWORD})*(?:\s+{LATIN})?)"
ORDWORD = (
    r"(?:única|único|primera|primero|segunda|segundo|tercera|tercero|cuarta|cuarto|quinta|quinto|"
    r"sexta|sexto|séptima|séptimo|octava|octavo|novena|noveno|décima|décimo|undécima|duodécima|primer|tercer|último|última|"
    r"decimo\w+|décimo\s+\w+|vigésima(?:\s+\w+)?|vigésimo(?:\s+\w+)?|trigésima(?:\s+\w+)?|\d+\.?[ªº]?)"
)
DISP_KIND = {"adicional": "da", "transitoria": "dt", "derogatoria": "dd", "final": "df"}

VERB_MODIFY = r"(?:se\s+modifica[n]?|se\s+da\s+nueva\s+redacci[óo]n|se\s+sustituye[n]?|quedan?\s+redactad[oa]s?|queda\s+modificad[oa])"
VERB_ADD = r"(?:se\s+(?:añade|añaden|introduce|introducen|incorpora|incorporan|adiciona|adicionan|inserta|insertan|crea|crean|incluye|incluyen))"
VERB_SUPPRESS = r"(?:se\s+suprime[n]?|se\s+deroga[n]?|quedan?\s+derogad[oa]s?|quedan?\s+suprimid[oa]s?|quedan?\s+sin\s+contenido|se\s+deja[n]?\s+sin\s+contenido)"
VERB_RENUMBER = r"(?:se\s+renumera[n]?)"
VERB_ANY = rf"(?:{VERB_MODIFY}|{VERB_ADD}|{VERB_SUPPRESS}|{VERB_RENUMBER})"

LABEL_RE = re.compile(
    r"^(?P<label>(?:Uno|Dos|Tres|Cuatro|Cinco|Seis|Siete|Ocho|Nueve|Diez|Once|Doce|Trece|Catorce|"
    r"Quince|Dieciséis|Diecisiete|Dieciocho|Diecinueve|Veinte|Veinti\w+|Treinta|Cuarenta|Cincuenta|"
    r"Sesenta|Setenta|Ochenta|Noventa|Cien|Ciento|\w+cientos)(?:\s+(?:y\s+)?[a-záéíóú]+)*|\d+)\.\s+(?P<rest>.*)$"
)


@dataclass
class Instruction:
    site: str
    text: str
    quoted: list[str] = field(default_factory=list)
    law: str | None = None
    ops: list[dict] = field(default_factory=list)
    unhandled: str | None = None


@dataclass
class Disposition:
    heading: str
    site: str
    law: str | None
    intro: list[str] = field(default_factory=list)
    instructions: list[Instruction] = field(default_factory=list)


# ---------------------------------------------------------------- law resolution

_LAW_PATTERNS = [(law.boe_id, re.compile(p, re.IGNORECASE)) for law in PHASE1_LAWS for p in law.cite_patterns]
_NUM_PATTERNS = [(b, p) for b, p in _LAW_PATTERNS if re.search(r"\d+/\d{4}", p.pattern)]
EXPLICIT_NUM_RE = re.compile(
    r"\b(?:Ley(?:\s+Org[áa]nica)?|Real\s+Decreto(?:[\s-]+(?:Legislativo|ley))?)\s+\d+/\d{4}\b", re.IGNORECASE
)


def resolve_law(text: str) -> tuple[str | None, bool]:
    """Return (corpus BOE id, named) for the first statute named in `text`.

    `named` is True when the text names a statute at all; (None, True) means it names a statute
    outside the corpus. Explicit numbers ("Ley 29/1998") take precedence over names.
    """
    m = EXPLICIT_NUM_RE.search(text)
    if m:
        window = text[m.start(): m.end() + 1]
        for bid, p in _NUM_PATTERNS:
            if p.search(window):
                return bid, True
        return None, True
    hits = sorted((p.search(text).start(), bid) for bid, p in _LAW_PATTERNS if p.search(text))
    if hits:
        return hits[0][1], True
    return None, False


# ---------------------------------------------------------------- designations

def art_key(raw: str) -> str | None:
    """'10' -> 'a10', '87 bis' -> 'a87bis', 'ciento diez' -> 'a110', '163 quáter' -> 'a163quater'."""
    raw = re.sub(r"\s+", " ", raw.strip().lower())
    m = re.match(rf"^(\d+)(?:\s+({LATIN}))?$", raw)
    if m:
        return f"a{m.group(1)}{normalize_latin_suffix(m.group(2) or '')}"
    m = re.match(rf"^(.*?)(?:\s+({LATIN}))?$", raw)
    if m:
        n = parse_spanish_cardinal(m.group(1))
        if n is not None:
            return f"a{n}{normalize_latin_suffix(m.group(2) or '')}"
    return None


def disp_key(kind: str, ordinal: str) -> str | None:
    keys = canonical_keys_for_bloque("", f"Disposición {kind.lower()} {ordinal}", "inForce")
    k = keys[0][0] if keys else None
    return k if k and k.startswith(DISP_KIND[kind.lower()]) else None


def expand_art_list(raw: str) -> list[str] | None:
    """'94 y 95' / '96 a 101' / '29 bis y 31 bis' / '4, 5 y 7' -> canonical keys."""
    raw = re.sub(r"\s+", " ", raw.strip())
    m = re.fullmatch(r"(\d+) a (\d+)", raw)
    if m:
        a, b = int(m.group(1)), int(m.group(2))
        return [f"a{n}" for n in range(a, b + 1)] if 0 < a <= b and b - a <= 200 else None
    m = re.fullmatch(rf"(\d+) ({LATIN}) a (?:\1 )?({LATIN})", raw)
    if m:
        s1, s2 = normalize_latin_suffix(m.group(2)), normalize_latin_suffix(m.group(3))
        if s1 in LATIN_ORDER and s2 in LATIN_ORDER and LATIN_ORDER.index(s1) <= LATIN_ORDER.index(s2):
            return [f"a{m.group(1)}{s}" for s in LATIN_ORDER[LATIN_ORDER.index(s1): LATIN_ORDER.index(s2) + 1]]
        return None
    items = [x.strip() for x in re.split(r",\s*|\s+y\s+|\s+e\s+", raw) if x.strip()]
    out = []
    last_num = None
    for it in items:
        if re.fullmatch(LATIN, it, re.IGNORECASE) and last_num:  # "29 bis, ter y quater"
            it = f"{last_num} {it}"
        k = art_key(it)
        if k is None:
            return None
        last_num = re.match(r"a(\d+)", k).group(1) if re.match(r"a\d+", k) else last_num
        out.append(k)
    return out


def sub_tags(unit: str, raw: str) -> list[str] | None:
    """Subdivision designations for one unit mention: ('apartados', '2 y 3') -> ['2', '3']."""
    unit = unit.lower()
    raw = raw.strip()
    parts = [x.strip() for x in re.split(r",\s*|\s+y\s+|\s+e\s+", raw) if x.strip()]
    out = []
    for p in parts:
        p = p.rstrip(",")
        if unit.startswith("letra"):
            m = re.fullmatch(rf"([a-zñ])(?:\s*({LATIN}))?\)?", p, re.IGNORECASE)
            if not m:
                return None
            out.append(m.group(1) + normalize_latin_suffix(m.group(2) or ""))
        elif unit.startswith(("apartado", "número", "numero")):
            m = re.fullmatch(r"(\d+)\.?\s*([ºª°])", p)
            if m:
                out.append(f"{m.group(1)}{'º' if m.group(2) in 'º°' else 'ª'}")
                continue
            m = re.fullmatch(rf"([a-zñ])(?:\s*({LATIN}))?\)", p, re.IGNORECASE)
            if m:
                out.append(m.group(1) + normalize_latin_suffix(m.group(2) or ""))
                continue
            m = re.fullmatch(rf"(\d+)(?:\s*({LATIN}))?", p, re.IGNORECASE)
            if m:
                out.append(m.group(1) + normalize_latin_suffix(m.group(2) or ""))
                continue
            m = re.fullmatch(rf"([A-Za-záéíóú]+)(?:\s+({LATIN}))?", p)
            n = parse_spanish_cardinal(m.group(1)) if m else None
            if n is None:
                return None
            out.append(f"{n}{normalize_latin_suffix(m.group(2) or '')}")
        elif unit.startswith(("ordinal", "numeral", "regla", "circunstancia", "párrafo", "parrafo")):
            m = re.fullmatch(r"(\d+)\.?\s*([ºª°])", p)
            if m:
                out.append(f"{m.group(1)}{'º' if m.group(2) in 'º°' else 'ª'}")
                continue
            n = {"primer": 1, "tercer": 3, "último": 99, "última": 99}.get(p.lower())
            if n is None:
                n, _ = parse_spanish_ordinal(p)
            if not n:
                return None
            out.append(f"#{n}")  # positional paragraph, not an addressable designation
        else:
            return None
    return out


# One subdivision unit mention: "la letra m)", "los apartados 2 y 3", "un nuevo apartado 3",
# "el párrafo segundo", "el ordinal 2.º", "el número 3", "su apartado 2".
UNIT_RE = re.compile(
    rf"\b(?P<unit>apartados?|letras?|párrafos?|parrafos?|números?|numeros?|numeral(?:es)?|ordinal(?:es)?|reglas?|circunstancias?)(?:\s+|(?=\d))"
    rf"(?P<val>(?:(?:\d+(?:\.?\s*[ºª°])?|[a-zñ]\)|[a-zñ]\s+{LATIN}\)|{ORDWORD}|{NUMWORD})(?:\s+{LATIN})?"
    rf"(?:\s*(?:,|\by\b|\be\b)\s*(?:\d+(?:\.?\s*[ºª°])?|[a-zñ]\)|[a-zñ]\s+{LATIN}\)|{ORDWORD}|{NUMWORD})(?:\s+{LATIN})?)*))",
    re.IGNORECASE,
)
ART_ANCHOR_RE = re.compile(
    rf"\bart[íi]culos?\s+(?P<list>{ARTNUM}(?:\s*(?:,|\by\b|\be\b|\ba\b)\s*(?:{ARTNUM}|{LATIN}))*)",
    re.IGNORECASE,
)
DISP_ANCHOR_RE = re.compile(
    rf"\bdisposici[óo]n(?:es)?\s+(?P<kind>adicional|transitoria|final|derogatoria)(?:es)?\s+(?P<ord>{ORDWORD}(?:\s+{LATIN})?)",
    re.IGNORECASE,
)
INTEGRADA_RE = re.compile(
    rf"integrad[oa]s?\s+por\s+(?:los\s+)?art[íi]culos\s+(?P<list>{ARTNUM}(?:\s*(?:,|\by\b|\ba\b)\s*{ARTNUM})*)",
    re.IGNORECASE,
)
STRUCT_RE = re.compile(r"\b(?:la\s+|las\s+|el\s+|los\s+)?(?:secci[óo]n|secciones|cap[íi]tulos?|t[íi]tulos?|libros?)\b", re.IGNORECASE)
CLAUSE_SPLIT_RE = re.compile(
    rf"(?:,\s*|;\s*|\s+)(?:y\s+)?(?=(?:se\s+(?:modific|añad|introduc|incorpor|suprim|derog|da\s+nueva|adicion|renumer|sustituy|incluy|crea|insert)|quedan?\s+sin\s+contenido))",
    re.IGNORECASE,
)
_SEC_TAIL = rf"(?:\s+del\s+art[íi]culo\s+{ARTNUM})?"
RENUM_RES = [
    re.compile(r"volvi[ée]ndose\s+a\s+(?:enumerar|numerar)\s+la\s+actual\s+(?P<unit>letra|apartado)\s+(?P<old>[^\s,]+?)\)?\s+como\s+(?:letra|apartado)\s+(?P<new>[^\s,.:]+?)\)?(?=[,\s.:]|$)", re.IGNORECASE),
    re.compile(r"pasando\s+(?:el|la)\s+actual\s+(?P<unit>letra|apartado)\s+(?P<old>[^\s,]+?)\)?\s+a\s+(?:numerarse|ser)\s+(?:como\s+)?(?:(?:la\s+)?letra\s+|(?:el\s+)?apartado\s+)?(?P<new>[^\s,.:]+?)\)?(?=[,\s.:]|$)", re.IGNORECASE),
    re.compile(rf"(?:el|la)\s+(?:actual\s+)?(?P<unit>letra|apartado)\s+(?P<old>[^\s,]+?)\)?{_SEC_TAIL}\s*,?\s+(?:que\s+)?pasa\s+a\s+(?:ser|numerarse\s+como)\s+(?:su\s+|el\s+|la\s+)?(?:(?:letra|apartado)\s+)?(?P<new>[^\s,.:]+?)\)?(?=[,\s.:]|$)", re.IGNORECASE),
]
RENUM_RES.append(re.compile(
    r"pasando\s+a\s+denominarse\s+con\s+la\s+(?P<unit>letra|apartado)\s+(?P<new>[^\s,]+?)\)?\s+la\s+actual\s+(?:letra|apartado)\s+(?P<old>[^\s,.:]+?)\)?(?=[,\s.:]|$)",
    re.IGNORECASE))
NUMERA_RE = re.compile(rf"se\s+numera\s+(?:el\s+)?(?:actual\s+)?(?:contenido|texto)\s+del\s+art[íi]culo\s+(?P<art>{ARTNUM})\s+como\s+apartado\s+(?P<new>\d+)", re.IGNORECASE)
RUBRICA_RE = re.compile(r"\br[úu]brica\b|\bse\s+modifica\s+la\s+numeraci[óo]n\s+de\s+la\s+r[úu]brica", re.IGNORECASE)
NEW_ARTS_RE = re.compile(
    rf"(?:nuevos?\s+art[íi]culos?|(?:incluye|comprende|integrad[oa]\s+por)\s+(?:los\s+|el\s+)?(?:nuevos?\s+)?art[íi]culos?)\s+(?P<list>{ARTNUM}(?:\s*(?:,|\by\b|\ba\b)\s*{ARTNUM})*)",
    re.IGNORECASE,
)


def clause_kind(clause: str) -> str | None:
    c = clause.lower()
    if re.search(VERB_RENUMBER, c):
        return "renumber"
    if re.search(VERB_SUPPRESS, c):
        return "suppress"
    if re.search(VERB_ADD, c):
        return "add"
    if re.search(VERB_MODIFY, c):
        return "modify"
    return None


def parse_anchor(clause: str) -> tuple[str, list[str], int] | None:
    """Return (kind, provision keys, start offset) of the provision a clause names."""
    best = None
    for m in ART_ANCHOR_RE.finditer(clause):
        keys = expand_art_list(m.group("list"))
        if keys:
            # "artículo 216 bis.3" / "artículo 10.5": a dotted subdivision after the number,
            # recorded as "a216bis@3" and resolved against the corpus by the caller.
            dot = re.match(r"\.(\d+)\b", clause[m.end():])
            if dot and len(keys) == 1:
                keys = [f"{keys[0]}@{dot.group(1)}"]
            best = ("art", keys, m.start())
            break
    for m in DISP_ANCHOR_RE.finditer(clause):
        k = disp_key(m.group("kind"), m.group("ord"))
        if k and (best is None or m.start() < best[2]):
            best = ("disp", [k], m.start())
        break
    return best


_ORD_BEFORE_PARRAFO = re.compile(r"\b(primer|segundo|tercer|cuarto|quinto|sexto|último)\s+(p[áa]rrafo)\b", re.IGNORECASE)


def parse_units(text: str) -> list[tuple[str, list[str]]] | None:
    """Unit mentions in `text`, innermost first: [('letra', ['m']), ('apartado', ['1'])]."""
    text = _ORD_BEFORE_PARRAFO.sub(lambda m: f"{m.group(2)} {m.group(1)}", text)
    out = []
    for m in UNIT_RE.finditer(text):
        tags = sub_tags(m.group("unit"), m.group("val"))
        if tags is None:
            return None
        out.append((m.group("unit").lower(), tags))
    return out


def units_to_paths(units: list[tuple[str, list[str]]]) -> tuple[list[str], bool] | None:
    """[('letra', ['m','n']), ('apartado', ['1'])] -> (['1/m', '1/n'], text_only=False).

    A positional paragraph (`párrafo segundo`) is not an addressable designation: the operation is
    a text change of the enclosing subdivision (`text_only=True`).
    """
    if not units:
        return [""], False
    inner_tags = units[0][1]
    containers = units[1:]
    prefix_parts = []
    for _, tags in reversed(containers):
        if len(tags) != 1:
            return None
        if tags[0].startswith("#"):
            continue
        prefix_parts.append(tags[0])
    prefix = "/".join(prefix_parts)
    if any(t.startswith("#") for t in inner_tags):
        return [prefix], True
    return [f"{prefix}/{t}" if prefix else t for t in inner_tags], False


def parse_clause(clause: str) -> dict:
    """Parse one clause into {'kind', 'anchor', 'paths', 'text_only', ...} or {'error'}."""
    kind = clause_kind(clause)
    if kind is None:
        return {"error": "no amendment verb"}
    anchor = parse_anchor(clause)
    struct = STRUCT_RE.search(clause)
    if struct and (anchor is None or struct.start() < anchor[2]) and not UNIT_RE.search(clause[: struct.start()]):
        integ = INTEGRADA_RE.search(clause)
        new_arts = NEW_ARTS_RE.search(clause)
        if kind == "suppress" and integ:
            keys = expand_art_list(integ.group("list"))
            if keys:
                return {"kind": kind, "anchor": ("art", keys, integ.start()), "paths": [""], "text_only": False}
        if kind == "suppress" and re.search(r"sin\s+contenido", clause, re.I) and anchor:
            return {"kind": kind, "anchor": anchor, "paths": [""], "text_only": False}
        if kind in ("modify", "add") and (integ or new_arts):
            return {"kind": kind, "structural": True, "anchor": None, "paths": [""], "text_only": False}
        if RUBRICA_RE.search(clause):
            return {"error": "heading (rúbrica) of a structural unit only"}
        return {"error": "structural unit (sección/capítulo/título/libro) without article list"}
    head = clause[: anchor[2]] if anchor else clause
    if re.search(r"\b(?:apartado|número)\s+[A-Za-z0-9]+\.\d", head, re.IGNORECASE):
        return {"error": "compound dotted designation (apartado Dos.1.1.º)"}
    units = parse_units(head)
    if units is None:
        return {"error": "unrecognised subdivision designation"}
    if anchor and anchor[0] == "art" and len(anchor[1]) > 1 and units:
        return {"error": "subdivisions of several articles"}
    paths = units_to_paths(units)
    if paths is None:
        return {"error": "ambiguous subdivision container"}
    new_art = kind == "add" and not units and anchor is not None
    kinds = [re.sub(r"(?:es|s)$", "", u) for u, _ in units]
    return {"kind": kind, "anchor": anchor, "paths": paths[0], "text_only": paths[1],
            "new_art": new_art, "has_units": bool(units),
            "inner_unit": kinds[0] if kinds else None, "container_units": kinds[1:],
            "su": bool(re.search(r"\bsu\s+(?:apartado|letra|párrafo)", clause, re.I))}


REDACTION_TAIL_RE = re.compile(
    r",?\s+(?:y\s+)?(?:que\s+(?:queda|quedan|quedando|tendr[áa]n?|pasa[n]?\s+a\s+(?:tener|denominarse|decir))\s+(?:redactad|con\s+la|la\s+siguiente|el\s+siguiente|del\s+siguiente|de\s+la\s+siguiente|en\s+los\s+siguientes|así|como)|quedando\s+redactad|con\s+(?:la|el)\s+siguientes?\s+(?:redacci|contenido|texto|tenor))",
    re.IGNORECASE,
)


def split_clauses(sentence: str) -> list[tuple[int, str]]:
    """Cut the redaction tail ("..., que queda redactado como sigue:") and split at each verb."""
    m = REDACTION_TAIL_RE.search(sentence)
    s = sentence[: m.start()] if m else sentence
    out = []
    pos = 0
    for part in CLAUSE_SPLIT_RE.split(s):
        i = s.find(part, pos)
        pos = i + len(part)
        t = part.strip(" ,;:.")
        if t:
            out.append((i, t))
    return out


def has_redaction(sentence: str) -> bool:
    return bool(REDACTION_TAIL_RE.search(sentence)) or sentence.rstrip().endswith(":")


def parse_sentence(sentence: str) -> tuple[list[dict], str | None]:
    """Parse an instruction sentence into abstract operations, or return an unhandled reason.

    Operations keep sentence order. Abstract operations: replace, add_sub, add_sec, suppress_sec,
    delete_sub, renumber_sub, renumber_sec, structural_text (article headings in the quoted text).
    """
    m = re.search(rf"\bse\s+renumera\s+el\s+art[íi]culo\s+(?P<old>{ARTNUM}),?\s+que\s+pasa\s+a\s+ser\s+(?:el\s+)?art[íi]culo\s+(?P<new>{ARTNUM})", sentence, re.I)
    if m:
        old, new = art_key(m.group("old")), art_key(m.group("new"))
        if old and new:
            return [{"op": "renumber_sec", "prov": old, "new": new}], None
    if re.search(r"\bse\s+renumera[n]?\s+(?:el|los)\s+art[íi]culo", sentence, re.I):
        return [], "article renumbering (unrecognised form)"
    if re.search(r"\bse\s+sustituye[n]?\s+(?:la|las)\s+(?:referencia|expresi|palabra|menci)|sustituci[óo]n\s+de\s+t[ée]rminos|todas\s+las\s+referencias", sentence, re.I):
        return [], "term substitution across the law"

    events: list[tuple[int, list[dict]]] = []
    work = sentence
    # Renumberings ("volviéndose a enumerar la actual letra f) como letra e)").
    renums = []
    for rx in RENUM_RES:
        for m in rx.finditer(work):
            renums.append((m.start(), m.group("unit").lower(), m.group("old").rstrip(")").lower(), m.group("new").rstrip(")").lower()))
            work = work[: m.start()] + " " * (m.end() - m.start()) + work[m.end():]
    # "Se numera el actual contenido del artículo 134 como apartado 1".
    numera = NUMERA_RE.search(work)
    if numera:
        work = work[: numera.start()] + " " * (numera.end() - numera.start()) + work[numera.end():]

    clauses = [(i, parse_clause(c)) for i, c in split_clauses(work)]
    clauses = [(i, c) for i, c in clauses if c.get("error") != "no amendment verb"]
    if renums:
        # A renumbering phrase can absorb the units of its clause ("se modifica el apartado 3 ...
        # que pasa a ser apartado 2"); the remaining "se modifica el" names nothing by itself.
        clauses = [(i, c) for i, c in clauses
                   if "error" in c or c.get("structural") or c.get("has_units") or c["anchor"] is not None]
    errs = [c["error"] for _, c in clauses if "error" in c]
    if errs:
        return [], errs[0]
    if not clauses and not renums and not numera:
        return [], "no amendment verb"
    sentence_anchor = parse_anchor(sentence)
    # Share the provision anchor across clauses ("Se modifica la letra m) y se añade ... del artículo 10").
    for k, (i, c) in enumerate(clauses):
        if c.get("structural") or c["anchor"] is not None:
            continue
        order = (list(range(k - 1, -1, -1)) + list(range(k + 1, len(clauses)))) if c.get("su") else \
            (list(range(k + 1, len(clauses))) + list(range(k - 1, -1, -1)))
        for j in order:
            other = clauses[j][1]
            if other.get("anchor") is not None:
                c["anchor"] = other["anchor"]
                if (c.get("has_units") and other.get("has_units") and other["paths"] and "/" in other["paths"][0]
                        and c.get("inner_unit") not in other.get("container_units", [])):
                    prefix = other["paths"][0].rsplit("/", 1)[0]
                    if all("/" not in p for p in c["paths"]):
                        c["paths"] = [f"{prefix}/{p}" if p else prefix for p in c["paths"]]
                break
        if c["anchor"] is None:
            c["anchor"] = sentence_anchor
        if c["anchor"] is None:
            return [], "no provision named"

    for i, c in clauses:
        ops: list[dict] = []
        if c.get("structural"):
            ops.append({"op": "structural_text", "kind": c["kind"]})
            events.append((i, ops))
            continue
        _, keys, _ = c["anchor"]
        for key in keys:
            alt = None
            dot = None
            if "@" in key:
                key, dot = key.split("@", 1)
                if not key[-1].isdigit():
                    alt = f"{key}{dot}"  # LOPJ-style article "216 bis.3"
            first = len(ops)
            for path in c["paths"]:
                if dot is not None:
                    path = f"{dot}/{path}" if path else dot
                if c["kind"] == "modify":
                    ops.append({"op": "replace", "prov": key, "path": path, "text_only": c["text_only"]})
                elif c["kind"] == "add":
                    if c.get("new_art"):
                        ops.append({"op": "add_sec", "prov": key})
                    elif c["text_only"]:
                        ops.append({"op": "replace", "prov": key, "path": path, "text_only": True})
                    else:
                        ops.append({"op": "add_sub", "prov": key, "path": path})
                elif c["kind"] == "suppress":
                    if path == "":
                        ops.append({"op": "suppress_sec", "prov": key})
                    elif c["text_only"]:
                        ops.append({"op": "replace", "prov": key, "path": path, "text_only": True})
                    else:
                        ops.append({"op": "delete_sub", "prov": key, "path": path})
                else:
                    return [], "renumbering clause (unrecognised form)"
            if alt:
                for o in ops[first:]:
                    o["alt_prov"], o["alt_strip"] = alt, dot
        events.append((i, ops))

    anchor_key = None
    if sentence_anchor and sentence_anchor[0] in ("art", "disp") and len(sentence_anchor[1]) == 1:
        anchor_key = sentence_anchor[1][0].split("@", 1)[0]
    if numera:
        k = art_key(numera.group("art"))
        if not k:
            return [], "no provision named"
        events.append((numera.start(), [{"op": "add_sub", "prov": k, "path": numera.group("new")}]))
    for pos, unit, old, new in renums:
        if anchor_key is None:
            return [], "renumbering without a single provision"
        base = ""
        ctx = [c for _, c in clauses if c.get("paths") and c["paths"][0] and "/" in c["paths"][0]]
        if unit == "letra" and ctx:
            base = ctx[0]["paths"][0].rsplit("/", 1)[0]
        old_p = f"{base}/{old}" if base else old
        new_p = f"{base}/{new}" if base else new
        ops = [{"op": "renumber_sub", "prov": anchor_key, "old": old_p, "new": new_p}]
        # "volviéndose a enumerar la actual letra f) como letra e), que queda redactada ..."
        if has_redaction(sentence) and pos > max((i for i, _ in clauses), default=-1):
            ops.append({"op": "replace", "prov": anchor_key, "path": new_p, "text_only": False})
        events.append((pos, ops))
    events.sort(key=lambda e: e[0])
    out = [op for _, ops in events for op in ops]
    # A renumbering frees its old designation before a new unit takes it ("se añade una nueva
    # letra r) ..., pasando a denominarse con la letra s) la actual letra r)").
    for k, op in enumerate(list(out)):
        if op["op"] != "renumber_sub":
            continue
        j = next((j for j in range(k) if out[j]["op"] == "add_sub" and out[j]["path"] == op["old"]), None)
        if j is not None:
            out.insert(j, out.pop(k))
    return out, None



# ---------------------------------------------------------------- act segmentation

def _text(p: ET.Element) -> str:
    return re.sub(r"\s+", " ", "".join(p.itertext())).strip()


def short_site(heading: str) -> str:
    h = heading.split(".")[0].strip()
    m = re.match(r"Disposici[óo]n\s+(adicional|transitoria|derogatoria|final)\s+(.*)$", h, re.I)
    if m:
        n, suf = parse_spanish_ordinal(m.group(2))
        tag = {"adicional": "DA", "transitoria": "DT", "derogatoria": "DD", "final": "DF"}[m.group(1).lower()]
        return f"{tag} {'única' if n == 0 else n}{(' ' + suf) if suf else ''}"
    m = re.match(r"Art[íi]culo\s+(.*)$", h, re.I)
    if m:
        return f"Art. {m.group(1)}"
    return h


INSTR_START_RE = re.compile(rf"^(?:{VERB_ANY}|(?:El|La|Los|Las)\s+(?:art[íi]culo|apartado|letra|disposici|p[áa]rrafo|secci|cap[íi]tulo|t[íi]tulo))", re.I)


def split_act(root: ET.Element) -> list[Disposition]:
    """Split an act into its articles and dispositions, attaching quoted text to instructions."""
    texto = root.find("texto") if root.tag != "texto" else root
    disps: list[Disposition] = []
    cur: Disposition | None = None
    instr: Instruction | None = None
    depth = 0
    for p in texto.iter("p"):
        cls = p.get("class") or ""
        x = _text(p)
        if not x:
            continue
        if depth > 0:
            if instr is not None:
                instr.quoted.append(x)
            depth = max(0, depth + x.count("«") - x.count("»"))
            continue
        if x.startswith("«"):
            if instr is not None:
                instr.quoted.append(x)
            depth = max(0, x.count("«") - x.count("»"))
            continue
        if cls == "articulo" or re.match(r"^(?:Art[íi]culo\s+(?:\d+|[a-zúé]+)|Disposici[óo]n\s+(?:adicional|transitoria|derogatoria|final)\s+[a-zúé]+)\.", x) and cls.startswith("articulo"):
            law, _ = resolve_law(x)
            cur = Disposition(heading=x, site=short_site(x), law=law)
            disps.append(cur)
            instr = None
            continue
        if cur is None:
            continue
        m = LABEL_RE.match(x)
        body = m.group("rest") if m else x
        label = m.group("label") if m else None
        is_intro = not m and x.rstrip().endswith(":") and not ART_ANCHOR_RE.search(x) and re.search(
            r"t[ée]rminos\s+siguientes|siguientes\s+t[ée]rminos|siguientes\s+modificaciones|queda\s+modificad[oa]", x, re.I)
        if not is_intro and (m or INSTR_START_RE.match(body)):
            site = f"{cur.site}.{label}" if label else cur.site
            instr = Instruction(site=site, text=body)
            cur.instructions.append(instr)
        else:
            if not cur.instructions:
                cur.intro.append(x)
                if cur.law is None:
                    cur.law, _ = resolve_law(x)
            instr = None
        depth = max(0, x.count("«") - x.count("»"))
    return disps


def is_amending(d: Disposition) -> bool:
    h = d.heading.lower()
    return bool(re.search(r"modificaci[óo]n|se\s+modifica|derogaci[óo]n|disposici[óo]n\s+derogatoria", h)) or any(
        re.search(r"queda\s+modificad|se\s+modifica\s+en\s+los\s+siguientes", t, re.I) for t in d.intro
    )


def parse_act(root: ET.Element) -> list[Disposition]:
    """Segment an act and parse every instruction of every amending disposition."""
    disps = [d for d in split_act(root) if is_amending(d)]
    for d in disps:
        for ins in d.instructions:
            named_law, named = resolve_law(re.split(r",\s*que\s+queda|:\s*$", ins.text)[0])
            ins.law = named_law if named else d.law
            if ins.law is None:
                ins.unhandled = "target statute outside the corpus" if (named or d.law is None) else "no target statute"
                continue
            ops, err = parse_sentence(ins.text)
            if err:
                ins.unhandled = err
            else:
                ins.ops = ops
    return disps


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    root = ET.parse(sys.argv[1]).getroot()
    out = []
    for d in parse_act(root):
        out.append({
            "site": d.site, "heading": d.heading[:160], "law": d.law,
            "instructions": [
                {"site": i.site, "law": i.law, "text": i.text[:240], "ops": i.ops, "unhandled": i.unhandled,
                 "quoted_paragraphs": len(i.quoted)}
                for i in d.instructions
            ],
        })
    print(json.dumps(out, ensure_ascii=False, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
