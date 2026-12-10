#!/usr/bin/env python3
"""Extract cross-references and detect provable structural, reference, numbering, wording,
and constitutional faults across parsed Spanish laws.

Writes:
  build/refs.json    - verified valid cross-references (src -> dst, both live)
  build/faults.json  - all detected faults (proved and recorded) with exact official quotes
"""

from __future__ import annotations

import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

from corpus import BY_BOE_ID, PHASE1_LAWS, load_parsed_laws

ROOT = Path(__file__).resolve().parent.parent
PARSED_DIR = ROOT / "build" / "parsed"
BUILD_DIR = ROOT / "build"

LATIN_RE = (
    r"(?:quinquiesdecies|sexiesdecies|septiesdecies|octiesdecies|noniesdecies|"
    r"septendecies|quaterdecies|terdecies|quindecies|sexdecies|octodecies|novodecies|"
    r"quatervicies|novovicies|octovicies|duotricies|septvicies|tervicies|duovicies|"
    r"quinvicies|sexvicies|sexvivies|unvicies|untricies|tricies|"
    r"undecies|duodecies|quinquies|septies|vicies|sexies|octies|"
    r"nonies|decies|quater|quáter|cuarter|quinque|quinto|sexto|bis\s+ter|bis|ter)"
)

WORD_SUB_MAP: dict[str, str] = {
    "uno": "1", "dos": "2", "tres": "3", "cuatro": "4", "cinco": "5",
    "seis": "6", "siete": "7", "ocho": "8", "nueve": "9", "diez": "10",
}

# Match explicit citations like:
#   "artículo 149.1.18.ª de la Constitución"
#   "artículo 35.1.a) de la Ley 39/2015"
#   "artículo 20.Uno.1.º de esta Ley"
#   "artículo 14 bis de esta Ley"
#   "artículo 48" (only treated as intra-law if followed by self-reference OR neutral punctuation/verb, NOT external law)
CITE_RE = re.compile(
    rf"\bart[íi]culo\s+(?P<num>\d\.\d{{3}}|\d+)(?:\s+(?P<latin>{LATIN_RE})(?:\s+(?:(?P<bislet_p>[a-zñ])\)|(?P<bislet>(?![you]\b)[a-zñ])\b))?)?"
    rf"(?:\.(?P<sub1>\d{{1,2}}|uno|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez)(?:\.(?P<sub2>(?:[a-zñ](?=\)|\b))|\d+\.?[ºª°])\)?)?)?"
    # The tail is a lookahead so finditer still sees citations inside it ("artículo 46 y el artículo 47, ... artículo 48")
    rf"(?=(?P<tail>(?:[^;\n]|\.(?!\s+[A-ZÁÉÍÓÚÑ])){{0,185}}))",
    re.IGNORECASE,
)

# Parent Ley for each implementing Reglamento (so "de la Ley del Impuesto" resolves to the parent Ley)
PARENT_LAW_BY_REGLAMENTO: dict[str, str] = {
    "BOE-A-1992-28925": "BOE-A-1992-28740",  # RIVA -> IVA
    "BOE-A-2007-6820":  "BOE-A-2006-20764",  # RIRPF -> IRPF
    "BOE-A-2015-7771":  "BOE-A-2014-12328",  # RIS -> IS
}

REGLAMENTO_BOE_IDS: set[str] = {
    "BOE-A-1992-28925",  # RIVA
    "BOE-A-2007-6820",   # RIRPF
    "BOE-A-2015-7771",   # RIS
    "BOE-A-2007-15984",  # RGAT
    "BOE-A-2005-14803",  # RGR
    "BOE-A-2004-18398",  # RGRST
    "BOE-A-2005-8662",   # RGRVA
}

# Phrases that prove a citation is SELF (intra-law)
SELF_LAW_RE = re.compile(
    r"^\s*(?:de\s+(?:esta|la\s+presente)\s+(?:Ley(?:\s+Orgánica)?|Constitución|norma)|"
    r"del?\s+(?:presente|este)\s+(?:Código|Real\s+Decreto(?:\s+Legislativo)?|Texto\s+Refundido|Estatuto|Reglamento|Título|Capítulo|Libro))",
    re.IGNORECASE,
)

# Sub-citation qualifiers that can sit between "artículo X" and "de la Ley ..." / "del Reglamento ..."
SUBCITE_PREFIX_RE = (
    r"(?:"
    r"\s*\.\s*(?:\d+\.?[ºª°]?|[a-zñA-ZÑ]\)|[a-zñ]\b|uno|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez)"
    r"|\.?\s*[ºª°]"
    r"|\s*\)"
    r"|,\s*(?:apartados?|n[úu]meros?|p[áa]rrafos?|letras?|incisos?|reglas?|guiones?|gui[óo]n|primer|segundo|tercer|cuarto|quinto|sexto|[a-zñ]\)|\d+\.?[ºª°]?)[^,;]{0,45}"
    r"|\s+(?:y|o|e|u)\s+(?:en\s+)?(?:el\s+art[íi]culo|la\s+disposici[óo]n|el\s+anexo|la\s+Secci[óo]n|\d+\.?[ºª°]?|[a-zñ]\)|uno|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|(?:segundo|tercer|cuarto)\s+(?:p[áa]rrafo|guiones?|gui[óo]n))[^,;]{0,55}"
    r"|,\s*salvo\s+el\s+art[íi]culo[^,;]{0,45}"
    r"|\s+(?:bis|ter|quater|quarter|qu[áa]ter|quinquies|sexies|septies|octies|nonies|decies|respectivamente)"
    r"|,\s*"
    r")*"
)

# Self-reference after a sub-designation: "artículo 20.7.º de este Código", "artículo 5, apartado 2, de esta Ley"
SELF_AFTER_SUBCITE_RE = re.compile(
    rf"^\s*{SUBCITE_PREFIX_RE}\s*(?:de\s+(?:esta|la\s+presente)\s+(?:Ley(?:\s+Orgánica)?|Constitución|norma)\b|"
    r"del?\s+(?:presente|este)\s+(?:Código|Real\s+Decreto(?:\s+Legislativo)?|Texto\s+Refundido|Estatuto|Reglamento)\b)",
    re.IGNORECASE,
)

# Phrases indicating the citation belongs to an EXTERNAL statute (even if not in Phase 1 corpus)
EXTERNAL_LAW_HINT_RE = re.compile(
    rf"^\s*{SUBCITE_PREFIX_RE}\s*"
    r"(?:de\s+la\s+|del\s+|de\s+los\s+|de\s+las\s+|de\s+esa\s+|de\s+dicha\s+|de\s+dicho\s+|de\s+este\s+|la\s+(?=Ley\s+\d+/\d{4}))"
    r"(?:Ley|Real\s+Decreto|Decreto|Reglamento|Orden|Directiva|Tratado|"
    r"Convenio|Concierto|Estatuto|Carta|C[óo]digo|Constituci[óo]n|Texto\s+Refundido|Norma|Resoluci[óo]n|Acuerdo|"
    r"citad[oa]\s+(?:Ley|Reglamento|Directiva|Norma|Decreto|Texto)|"
    r"referid[oa]\s+(?:Ley|Reglamento|Directiva)|mencionad[oa]\s+(?:Ley|Reglamento)|"
    r"anterior\s+Ley|dich[oa]\s+(?:Ley|Reglamento)|mism[oa]\s+(?:Ley|Reglamento)|"
    r"esa\s+(?:Ley|Reglamento)|reglamento\s+citado|su\s+Reglamento|los\s+Estatutos|este\s+Reglamento)",
    re.IGNORECASE,
)

# Explicit statute number (e.g. "Ley 230/1963", "Real Decreto Legislativo 4/2004", "Real Decreto 2028/1985")
EXPLICIT_STATUTE_NUM_RE = re.compile(
    r"\b(?:Ley(?:\s+Org[áa]nica)?|Real\s+Decreto(?:\s+Legislativo)?)\s+\d+/\d{4}\b",
    re.IGNORECASE,
)

# Phrases in a paragraph indicating it is amending/quoting another statute (e.g., Disposición final modificativa)
AMENDING_QUOTE_RE = re.compile(r"«[^»]*»")

# Detect inline enumerations like "a)", "a’)", "a'')", "a’’)", "aa)", "1)", "1.º)", "1.°)", "2.ª)", "ii)", "3.ºg)"
# Spelled-out article numbers (LOTC, CC: "artículo ciento sesenta y uno, dos, de la Constitución") and plural
# lists ("artículos 42 y 45", "artículos cuarenta y dos y cuarenta y cinco") are rewritten into the singular digit
# form CITE_RE reads, keeping a map back to the original text for verbatim quotes.
from boe_parse import CARDINAL_UNITS  # noqa: E402

_NUM_WORD = "|".join(sorted(CARDINAL_UNITS, key=len, reverse=True))
WORD_ARTICLE_RE = re.compile(
    rf"\b(?P<art>art[íi]culo)\s+(?P<words>(?:{_NUM_WORD})(?:(?:\s+y\s+|\s+)(?:{_NUM_WORD}))*)\b"
    r"(?P<sub>,\s+(?:uno|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez),)?",
    re.IGNORECASE,
)
WORD_ARTICLES_RE = re.compile(
    rf"\b(?P<art>art[íi]culos)\s+(?P<words>(?:{_NUM_WORD})(?:(?:\s+y\s+|\s*,\s*|\s+)(?:{_NUM_WORD}))*)\b",
    re.IGNORECASE,
)
_LIST_ITEM = rf"\d+(?:\s+(?:bis|ter|qu[áa]ter|quinquies|sexies|septies|octies))?(?:\.\d+(?:\.?[ºª])?)*(?:\.?\s?[a-zñ]\))?"
PLURAL_ARTICLES_RE = re.compile(
    rf"\bart[íi]culos\s+(?P<list>{_LIST_ITEM}(?:(?:\s*,\s*|\s+(?:y|e|o|u|a|al)\s+){_LIST_ITEM})+)",
    re.IGNORECASE,
)
_ITEM_SPLIT_RE = re.compile(rf"({_LIST_ITEM})", re.IGNORECASE)
SUB_WORDS = {"uno": 1, "dos": 2, "tres": 3, "cuatro": 4, "cinco": 5, "seis": 6, "siete": 7, "ocho": 8, "nueve": 9, "diez": 10}


def split_cardinals(words: str) -> list[int]:
    """'cuarenta y dos y cuarenta y cinco' -> [42, 45]; 'ciento sesenta y uno' -> [161]; 'dos y tres' -> [2, 3]."""
    nums: list[list[int]] = []
    pending_y = False
    for tok in re.findall(r"[a-záéíóúñ]+|,", words.lower()):
        if tok == ",":
            nums.append([])
            continue
        if tok == "y":
            pending_y = True
            continue
        v = CARDINAL_UNITS[tok]
        cur = nums[-1] if nums else None
        if cur and pending_y and cur[-1] >= 20 and cur[-1] % 10 == 0 and 1 <= v <= 9:
            cur.append(v)  # "cuarenta y cinco"
        elif cur and not pending_y and v < cur[-1] and cur[-1] >= 100:
            cur.append(v)  # "ciento sesenta"
        else:
            nums.append([v])
        pending_y = False
    return [sum(n) for n in nums if n]


def _rewrite(rx: re.Pattern, fn, text: str, idx: list[int]) -> tuple[str, list[int]]:
    out: list[str] = []
    out_idx: list[int] = []
    pos = 0
    for m in rx.finditer(text):
        rep = fn(m)
        if rep is None:
            continue
        out.append(text[pos : m.start()])
        out_idx.extend(idx[pos : m.start()])
        if isinstance(rep, str):
            rep = [(rep, m.start(), m.end())]
        # Each piece maps to its source span: chars to the span start, the last char to the span end
        for piece, src_start, src_end in rep:
            out.append(piece)
            out_idx.extend([idx[src_start]] * (len(piece) - 1) + [idx[src_end - 1]])
        pos = m.end()
    out.append(text[pos:])
    out_idx.extend(idx[pos:])
    return "".join(out), out_idx


def normalize_citations(text: str) -> tuple[str, list[int]]:
    """Rewrite spelled-out and plural article citations; returns (text, index map into the original)."""

    def words(m: re.Match) -> str | None:
        nums = split_cardinals(m.group("words"))
        if len(nums) != 1:
            return None
        sub = m.groupdict().get("sub")
        return f"{m.group('art')} {nums[0]}" + (f".{SUB_WORDS[sub.strip(', ').lower()]} " if sub else "")

    def words_list(m: re.Match) -> str | None:
        nums = split_cardinals(m.group("words"))
        return f"{m.group('art')} " + " y ".join(map(str, nums)) if nums else None

    def plural(m: re.Match) -> list[tuple[str, int, int]]:
        items = [(it.group(0), m.start("list") + it.start(), m.start("list") + it.end()) for it in _ITEM_SPLIT_RE.finditer(m.group("list"))]
        pieces = [("artículo ", m.start(), m.start("list"))]
        for i, (item, a, b) in enumerate(items):
            if i:
                pieces.append((" y el artículo ", a, a + 1))
            pieces.append((item, a, b))
        return pieces

    text, idx = _rewrite(WORD_ARTICLE_RE, words, text, list(range(len(text))))
    text, idx = _rewrite(WORD_ARTICLES_RE, words_list, text, idx)
    return _rewrite(PLURAL_ARTICLES_RE, plural, text, idx)


# Citation forms CITE_RE never attempts (counted, not resolved): plural "artículos 12 y 13", abbreviated
# "art. 12", and disposiciones ("disposición adicional tercera").
UNATTEMPTED_FORMS = {
    "plural_articulos": re.compile(r"\bart[íi]culos\s+\d", re.IGNORECASE),
    "abbreviated_art": re.compile(r"\barts?\.\s*\d", re.IGNORECASE),
    "disposicion": re.compile(
        r"\bdisposici[óo]n(?:es)?\s+(?:adicional|transitoria|derogatoria|final)(?:es)?\s+(?!de\b)\w", re.IGNORECASE
    ),
}

LIST_PAREN_RE = re.compile(
    r"(?:(?:^|[\s,;:\.])(?:[ivxlcdm]+|[a-zñ]\s*(?:bis|ter|quater|[´'’]{1,2})|\d+\.?[ºª°]|[a-zñ]{1,2}|\d{1,2})|[ºª°][a-zñA-ZÑ])\)",
    re.IGNORECASE,
)


# Court rulings in BOE <analisis>: which provisions of THIS law the operative part annuls.
RULING_NEGATIVE_RE = re.compile(r"\bno\s+(?:es|son)\s+inconstitucional", re.IGNORECASE)
# A ";" segment that starts another kind of finding ends the list of annulled provisions
RULING_OTHER_FINDING_RE = re.compile(
    r"^\s*(?:y\s+)?(?:contrari|no\s+conforme|conforme|la\s+constitucionalidad|que\s+no|desestim)", re.IGNORECASE
)
# After the first provision mentioned, these phrases end the operative list (amending norm, effects, the ruling)
RULING_CUT_RE = re.compile(
    r"\by\s+la\s+constitucionalidad\b|,?\s*en\s+(?:la|su)\s+redacci[óo]n\b|\bpor\s+Sentencia\b|"
    r",?\s*con\s+(?:los|el)\s+(?:efectos|alcance)\b|\bsegún\b|\binterpretad",
    re.IGNORECASE,
)
_SUF = r"(?:\s*\.?\s*(bis|ter|qu[áa]ter|quinquies|sexies))?"
RULING_ART_RE = re.compile(rf"\barts?\.\s*(\d+){_SUF}", re.IGNORECASE)
# Further list items: ", 11.1 i)", " y 34.2", " y del inciso del 122 quater". A bare "y 7" is an apartado, not an article.
RULING_ART_ITEM_RE = re.compile(
    r"(?:,\s*|\s+y\s+(?:del?\s+)?(?:(?:inciso|p[áa]rrafo)\s+(?:indicado\s+)?del?\s+)?)"
    r"(\d+)(?:(?=\.\d)|\s+(bis|ter|qu[áa]ter|quinquies|sexies))",
    re.IGNORECASE,
)
RULING_SUBDESIG_RE = re.compile(r"(?:\.\s*\d+|\.?\s?[a-zñ]\)|\.\s*p[áa]rrafo\s+\d+)*", re.IGNORECASE)
RULING_DISP_RE = re.compile(
    r"\bdisposici[óo]n(es)?\s+(adicional|transitoria|final|derogatoria)(?:es|s)?\s+(\d+)"
    r"((?:\.\d+)*(?:\s*(?:,|y)\s*(?:(?:adicional|transitoria|final|derogatoria)(?:es|s)?\s+)?\d+(?:\.\d+)*)*)",
    re.IGNORECASE,
)
DISP_PREFIX = {"adicional": "da", "transitoria": "dt", "final": "df", "derogatoria": "dd"}
EXTERNAL_AFTER_RE = re.compile(
    r"^[\s\.\d\)a-zñ]{0,12}?\s*(?:de\s+la\s+Ley|del\s+Real\s+Decreto|de\s+la\s+Ley\s+Org)", re.IGNORECASE
)


def _ruling_segment_targets(seg: str, continues_art_list: bool) -> list[tuple[int, str]]:
    if continues_art_list and re.match(r"^\s*\d", seg):
        seg = "arts. " + seg.lstrip()  # "arts. 439.6.c) y 7; 655 bis.1 y 2": the list goes on after ";"
    firsts = [m.start() for m in (RULING_ART_RE.search(seg), RULING_DISP_RE.search(seg)) if m]
    if not firsts:
        return []
    cut = RULING_CUT_RE.search(seg, min(firsts))
    op = seg[: cut.start()] if cut else seg
    found: list[tuple[int, str]] = []

    def add(pos: int, end: int, key: str) -> None:
        if not EXTERNAL_AFTER_RE.match(op[end:]):
            found.append((pos, key))

    def suffix(raw: str | None) -> str:
        return (raw or "").lower().replace("á", "a")

    for m in RULING_ART_RE.finditer(op):
        add(m.start(), m.end(), f"a{m.group(1)}{suffix(m.group(2))}")
        pos = m.end()
        while True:
            pos += RULING_SUBDESIG_RE.match(op, pos).end() - pos
            it = RULING_ART_ITEM_RE.match(op, pos)
            if not it:
                break
            add(it.start(1), it.end(), f"a{it.group(1)}{suffix(it.group(2))}")
            pos = it.end()
    for m in RULING_DISP_RE.finditer(op):
        plural, kind = bool(m.group(1)), m.group(2).lower()
        add(m.start(), m.end(3), f"{DISP_PREFIX[kind]}{m.group(3)}")
        for it in re.finditer(r"(?:,|y)\s*(?:(adicional|transitoria|final|derogatoria)(?:es|s)?\s+)?(\d+)", m.group(4), re.IGNORECASE):
            # "disposición transitoria 7.3 y 4" (singular) continues with apartado 4, not a new disposición
            if it.group(1) or plural:
                kind = (it.group(1) or kind).lower()
                add(m.start(4) + it.start(2), m.start(4) + it.end(2), f"{DISP_PREFIX[kind]}{it.group(2)}")
    return found


def ruling_targets(texto: str) -> list[str]:
    """Provision keys annulled by a court ruling text from BOE <analisis>, in order of mention.

    'la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater' -> [a10, a11, a122quater]
    'de las disposiciones adicional 15 y transitoria 16.3' -> [da15, dt16]
    Mentions qualified by another statute ('la disposición adicional 4 de la Ley 8/1989') are skipped.
    """
    if RULING_NEGATIVE_RE.search(texto):
        return []
    keys: list[str] = []
    continues = False
    for i, seg in enumerate(texto.split(";")):
        if i > 0 and RULING_OTHER_FINDING_RE.match(seg):
            break
        found = _ruling_segment_targets(seg, continues)
        continues = bool(found) and found[-1][1].startswith("a")
        for _, k in sorted(found):
            if k not in keys:
                keys.append(k)
    return keys


def clip_words(text: str, start: int, end: int, max_len: int) -> str:
    """text[start:end] widened/narrowed to whole words, whitespace-collapsed, at most max_len chars."""
    start, end = max(0, start), min(len(text), end)
    if start > 0 and text[start - 1].isalnum() and start < len(text) and text[start].isalnum():
        nxt = re.search(r"\s", text[start:end])
        start = start + nxt.end() if nxt else start
    if end < len(text) and text[end - 1].isalnum() and text[end].isalnum():
        prev = text.rfind(" ", start, end)
        end = prev if prev > start else end
    out = re.sub(r"\s+", " ", text[start:end]).strip()
    if len(out) > max_len:
        cut = out.rfind(" ", 0, max_len)
        out = out[: cut if cut > 0 else max_len].rstrip(" ,;:")
    return out


# Where each fault kind's evidence comes from (additive "source" field in faults.jsonl)
SOURCE_BY_KIND = {
    "danglingRef": "reference_resolution",
    "refToInactive": "reference_resolution",
    "duplicateDesignation": "structure_check",
    "designationGap": "structure_check",
    "punctuation": "text_pattern",
    "extraWord": "text_pattern",
    "figureSlip": "text_pattern",
    "staleName": "text_pattern",
    "expired": "text_pattern",
    "conflictingDefinition": "definition_comparison",
    "circular": "definition_comparison",
}


def stable_id(*parts: str) -> str:
    h = hashlib.sha256("|".join(parts).encode("utf-8")).hexdigest()
    return h[:12]


def strip_guillemet_quotes(text: str) -> str:
    """Replace «...» quoted text (e.g., amendments to other laws) with spaces so intra-law
    citation scanning doesn't attribute amended text from another law to the amending law."""
    return AMENDING_QUOTE_RE.sub(" «...» ", text)


def parens_unbalanced_py(s: str) -> bool:
    """Exact mirror of EsLaw.parensUnbalanced in Fault.lean."""
    quote_end: str | None = None
    depth = 0
    for ch in s:
        if quote_end is not None:
            if ch == quote_end:
                quote_end = None
            continue
        if ch == "«":
            quote_end = "»"
        elif ch == "“":
            quote_end = "”"
        elif ch == '"':
            quote_end = '"'
        elif ch == "(":
            depth += 1
        elif ch == ")":
            if depth == 0:
                return True
            depth -= 1
    return depth != 0


def compile_law_matchers() -> tuple[list[tuple[str, re.Pattern]], dict[str, list[re.Pattern]]]:
    matchers = []
    num_matchers: dict[str, list[re.Pattern]] = {}
    for law in PHASE1_LAWS:
        for pat in law.cite_patterns:
            rx = re.compile(pat, re.IGNORECASE)
            matchers.append((law.boe_id, rx))
            if re.search(r"\d+/\d{4}", pat):
                num_matchers.setdefault(law.boe_id, []).append(rx)
    return matchers, num_matchers


ANAPHORIC_PRE_RE = re.compile(
    r"\b(?:su|referid[oa]|citad[oa]|mencionad[oa]|dich[oa]|mism[oa])\s+$",
    re.IGNORECASE,
)

# "de dicha Ley", "del citado Reglamento", "de la misma Ley": the target law is named earlier in the text
ANAPHORIC_TAIL_RE = re.compile(
    rf"^\s*{SUBCITE_PREFIX_RE}\s*(?:de\s+la\s+|del\s+|de\s+los\s+|de\s+las\s+|de\s+)"
    r"(?:esa|dicha|dicho|citad[oa]|referid[oa]|mencionad[oa]|anterior|mism[oa]|su|este\s+Reglamento|reglamento\s+citado)\b",
    re.IGNORECASE,
)

# Statute designations used to rank out-of-corpus citations (broader than EXPLICIT_STATUTE_NUM_RE on purpose;
# it does not affect resolution).
DESIGNATION_RE = re.compile(
    r"\b(?P<rango>Ley\s+Org[áa]nica|Real\s+Decreto\s+Legislativo|Real\s+Decreto[\s-]+[Ll]ey|Real\s+Decreto|"
    r"Decreto\s+Legislativo|Decreto[\s-]+[Ll]ey|Decreto|Ley|Orden|"
    r"(?:Reglamento|Directiva)(?:\s*\((?:UE|CE|CEE|Euratom)\))?(?:\s+n\.?\s*[º°o]\.?)?)"
    r"\s+(?P<num>(?:[A-Z]{2,4}/)?\d+/\d{2,4}(?:/(?:CE|UE|CEE))?)",
)
CANON_RANGO = {
    "ley orgánica": "Ley Orgánica", "ley organica": "Ley Orgánica",
    "real decreto legislativo": "Real Decreto Legislativo", "real decreto-ley": "Real Decreto-ley",
    "real decreto ley": "Real Decreto-ley", "real decreto": "Real Decreto", "decreto legislativo": "Decreto Legislativo",
    "decreto-ley": "Decreto-ley", "decreto ley": "Decreto-ley", "decreto": "Decreto", "ley": "Ley", "orden": "Orden",
}


def normalize_designation(rango: str, num: str) -> str:
    """'Real  Decreto Legislativo', '4/2004' -> 'Real Decreto Legislativo 4/2004'; EU acts keep their prefix."""
    r = re.sub(r"\s+", " ", rango).strip()
    canon = CANON_RANGO.get(r.lower().replace(" - ", "-"))
    if canon is None:  # Reglamento (UE) n.º / Directiva
        r = re.sub(r"\s+n\.?\s*[º°o]\.?$", "", r)
        canon = re.sub(r"\s*\(", " (", r)
    return f"{canon} {num}"


LABEL_CONNECTORS = {"de", "del", "la", "las", "los", "el", "y", "e", "a", "sobre", "para"}


def external_citation_label(tail: str) -> str:
    """Best-effort name of the out-of-corpus statute a citation tail points at."""
    m_prep = PREP_QUAL_RE.match(tail[:180])
    after = m_prep.group(1) if m_prep else tail
    m = DESIGNATION_RE.search(after[:165])
    if m:
        return normalize_designation(m.group("rango"), m.group("num"))
    # Keep the title-like prefix: capitalized words joined by connectors ("Ley de Arrendamientos Urbanos se ...")
    words = re.split(r"[,;.(«:]", after.strip(), maxsplit=1)[0].split()
    kept: list[str] = []
    for i, w in enumerate(words[:14]):
        if i == 0 or w[:1].isupper() or w.lower() in LABEL_CONNECTORS or (i == 1 and kept[0].lower() == "texto"):
            kept.append(w)
        else:
            break
    while len(kept) > 1 and kept[-1].lower() in LABEL_CONNECTORS:
        kept.pop()
    return " ".join(kept)[:80]


PARENT_LEY_DEL_IMPUESTO_RE = re.compile(
    rf"^\s*{SUBCITE_PREFIX_RE}\s*de\s+la\s+Ley\s+del\s+Impuesto\b",
    re.IGNORECASE,
)

PREP_QUAL_RE = re.compile(
    rf"^\s*{SUBCITE_PREFIX_RE}\s*(?:de\s+la\s+|del\s+|de\s+esta\s+|de\s+este\s+)(.*)",
    re.IGNORECASE,
)


def resolve_target_law(
    src_boe_id: str,
    pre_ctx: str,
    tail: str,
    law_matchers: list[tuple[str, re.Pattern]],
    num_matchers: dict[str, list[re.Pattern]],
) -> tuple[str | None, bool, str]:
    """Return (target_boe_id, is_explicit_external, reason).

    Returns (None, True, reason) when the citation names a law outside the corpus or cannot be attributed.
    `reason` records which rule decided, for the gap metrics in results/summary.json.
    """
    # 1. Explicit self-reference ("de esta Ley", "de este Código", "de este Reglamento")
    m_self = SELF_LAW_RE.match(tail) or SELF_AFTER_SUBCITE_RE.match(tail)
    if m_self:
        # Guard: if a Reglamento says "de esta Ley", that's unusual/external unless truly self; keep self only if matching kind
        if src_boe_id in REGLAMENTO_BOE_IDS and re.search(r"\bde\s+(?:esta|la\s+presente)\s+Ley\b", m_self.group(0), re.I):
            parent = PARENT_LAW_BY_REGLAMENTO.get(src_boe_id)
            return (parent, True, "reglamento_parent") if parent else (None, True, "ambiguous_self")
        return src_boe_id, False, "self"

    # 2. Check if tail names one of our known corpus laws
    qual_window = tail[:180]
    m_prep = PREP_QUAL_RE.match(qual_window)
    if m_prep:
        after_prep = m_prep.group(1)
        # In a Reglamento (RIVA/RIRPF/RIS), an immediate "de la Ley del Impuesto" (not qualified by
        # ", aprobado por Real Decreto ...") resolves directly to its parent Ley!
        if (
            src_boe_id in PARENT_LAW_BY_REGLAMENTO
            and PARENT_LEY_DEL_IMPUESTO_RE.match(qual_window)
            and not re.match(r"^Ley\s+del\s+Impuesto\b[^;]{0,30}aprobado\s+por", after_prep, re.I)
        ):
            return PARENT_LAW_BY_REGLAMENTO[src_boe_id], True, "reglamento_parent"

        # Check if an explicit statute number (e.g. "Real Decreto Legislativo 4/2004", "Real Decreto 2028/1985",
        # "Ley 230/1963") appears in the qualifier BEFORE any finite verb clause. If so, ONLY allow a corpus law
        # whose number pattern matches it!
        window = after_prep[:165]
        m_exnum = EXPLICIT_STATUTE_NUM_RE.search(window)
        if m_exnum:
            # The corpus number must be the FIRST statute named: in "artículo 2 de la Ley 47/2003, ...,
            # y del artículo 95 de la Ley 58/2003" the first citation is to Ley 47/2003, not the LGT.
            for bid, pats in num_matchers.items():
                if any(p.match(window, m_exnum.start()) for p in pats):
                    return bid, (bid != src_boe_id), "corpus_number"
            # Named an explicit statute number NOT in our corpus (e.g. RDL 4/2004, RDL 3/2004, RD 2028/1985, Ley 230/1963)
            return None, True, "external_number"

        for bid, pat in law_matchers:
            m = pat.search(after_prep[:95])
            if m and m.start() <= 55:
                return bid, (bid != src_boe_id), "corpus_name"

    # 3. If tail clearly references some OTHER external law (or anaphoric "de dicha Ley" / "de esa ley"), skip it
    if EXTERNAL_LAW_HINT_RE.match(tail):
        if ANAPHORIC_TAIL_RE.match(tail):
            return None, True, "anaphoric"
        return None, True, "external_name"

    # 3b. "de la misma", "del citado texto": the law was named earlier; do not assume the citing law
    if ANAPHORIC_TAIL_RE.match(tail):
        return None, True, "anaphoric"

    # 4. Preceded by anaphoric qualifier ("su artículo 168", "del referido artículo 60 bis") -> skip bare assumption
    if ANAPHORIC_PRE_RE.search(pre_ctx):
        return None, True, "anaphoric"

    # 5. Bare citation ("artículo 149", "artículo 35.1") with no external law qualifier -> intra-law
    return src_boe_id, False, "bare"


def build_sub_index(prov: dict) -> dict[str, int]:
    """Map subdivision path -> first index in prov['subs']."""
    idx: dict[str, int] = {}
    for i, sub in enumerate(prov["subs"]):
        if sub["path"] not in idx:
            idx[sub["path"]] = i
    return idx


def main() -> int:
    laws = load_parsed_laws(PARSED_DIR)

    law_matchers, num_matchers = compile_law_matchers()
    valid_refs: list[dict] = []
    faults: list[dict] = []
    seen_fault_ids: set[str] = set()
    # Gap metrics: what happened to every citation CITE_RE detected (see results/summary.json "gaps")
    outcomes: Counter = Counter()
    unattempted: Counter = Counter()
    unscanned_citations = 0
    ts_annulments: list[dict] = []
    external: dict[str, dict] = {}

    def note_external(label: str, src_code: str, site: str, reason: str) -> None:
        e = external.setdefault(label.casefold(), {"citation": label, "reason": reason, "count": 0, "sites": set(), "by_law": Counter()})
        e["count"] += 1
        e["sites"].add(site)
        e["by_law"][src_code] += 1

    def add_fault(f: dict) -> None:
        if f["id"] not in seen_fault_ids:
            seen_fault_ids.add(f["id"])
            faults.append(f)

    for boe_id, law in sorted(laws.items()):
        if not law["in_scope"]:
            continue
        code = law["code"]
        provs = law["provisions"]

        # 1. Record Tribunal Constitucional unconstitutionality rulings from BOE <analisis>
        for tc in law.get("tc_rulings", []):
            if re.search(r"Sentencia\s+del\s+TS\b", tc["texto"]):
                # A Tribunal Supremo annulment of a regulation is a finding of illegality, not of
                # unconstitutionality, and EsLaw.FaultKind has no kind for it: report it, do not fault it.
                for ak in ruling_targets(tc["texto"]):
                    if ak in provs:
                        ts_annulments.append({"site_code": code, "site_key": ak, "ruling": tc["id_norma"], "texto": tc["texto"].strip(" ,")})
                continue
            for ak in ruling_targets(tc["texto"]):
                if ak in provs:
                    fid = stable_id("heldUnconstitutional", boe_id, ak, tc["id_norma"])
                    add_fault({
                        "id": fid,
                        "kind": "heldUnconstitutional",
                        "family": "outdated",
                        "proved": False,
                        "site_boe": boe_id,
                        "site_code": code,
                        "site_key": ak,
                        "site_path": "",
                        "site_idx": None,
                        "words": tc["texto"].strip(" ,"),
                        "evidence": {"type": "annulledByTC", "stc": tc["id_norma"], "holding": tc["texto"].strip(" ,")},
                        "source": "tc_ruling",
                        "note": f"Tribunal Constitucional ruling ({tc['id_norma']}) in BOE análisis: {tc['texto'].strip(' ,')}",
                        "introduced_by": provs[ak]["introduced_by"],
                    })

        for key in law["provision_order"]:
            prov = provs[key]
            if prov["status"] != "inForce":
                continue
            # Skip RD promulgating preamble articles and amending/repealing disposiciones when scanning intra-law refs
            if key.startswith("rd_"):
                continue
            is_transitional_or_repealing = key.startswith(("dd", "dt"))
            is_amending_disp = key.startswith(("df", "dd")) or (
                key.startswith("da")
                and (
                    any("«" in para for para in prov["paragraphs"])
                    or any(re.search(r"\bmodifica\b|\bderogad|\bredacci[óo]n\b", para, re.I) for para in prov["paragraphs"])
                )
            )

            # 1b. Check repeated word in official heading (e.g. "Artículo Artículo seiscientos veinte bis")
            m_rep_head = re.search(r"\b([A-Za-zÁÉÍÓÚÑáéíóúñ]{3,})\s+\1\b", prov["title"], re.IGNORECASE)
            if m_rep_head:
                fid = stable_id("extraWord_head", boe_id, key, prov["title"])
                add_fault({
                    "id": fid,
                    "kind": "extraWord",
                    "family": "wording",
                    "proved": False,
                    "site_boe": boe_id,
                    "site_code": code,
                    "site_key": key,
                    "site_path": "",
                    "site_idx": None,
                    "words": prov["title"],
                    "evidence": {
                        "type": "reading",
                        "quote": prov["title"],
                        "why": f"Repeated word '{m_rep_head.group(1)}' in official BOE heading",
                    },
                    "note": f"Repeated word '{m_rep_head.group(1)}' in {code} heading: '{prov['title']}'",
                    "introduced_by": prov["introduced_by"],
                })

            # 2. Check duplicate subdivision designations inside this provision
            # Skip provisions quoting external statutes inside «...», and require that no unnumbered
            # colon lead-in paragraph ("...:") separates the two occurrences (which starts a new list in Spanish drafting).
            if not is_amending_disp and not any("«" in para for para in prov["paragraphs"]):
                path_positions: dict[str, list[dict]] = {}
                for sub in prov["subs"]:
                    path_positions.setdefault(sub["path"], []).append(sub)
                for spath, occs in path_positions.items():
                    if len(occs) >= 2:
                        first_idx = occs[0]["line_idx"]
                        second_idx = occs[1]["line_idx"]
                        between = prov["paragraphs"][first_idx + 1 : second_idx]
                        has_leadin = any(
                            p.rstrip().endswith(":")
                            and not re.match(r"^(?:\d+\.|[a-zñ]\)|\d+\.?[ºª])", p.strip(), re.I)
                            for p in between
                        )
                        if has_leadin:
                            continue
                        excerpt = clip_words(" | ".join(clip_words(s["text"], 0, 100, 100) for s in occs), 0, 260, 260)
                        fid = stable_id("duplicateDesignation", boe_id, key, spath)
                        add_fault({
                            "id": fid,
                            "kind": "duplicateDesignation",
                            "family": "numbering",
                            "proved": True,
                            "site_boe": boe_id,
                            "site_code": code,
                            "site_key": key,
                            "site_path": "",
                            "site_idx": None,
                            "words": excerpt,
                            "evidence": {"type": "duplicate", "sec_boe": boe_id, "sec_key": key, "path": spath},
                            "note": f"{code} {prov['title']} contains {len(occs)} subdivisions with designation '{spath}'",
                            "introduced_by": prov["introduced_by"],
                        })

            # 3. Check unbalanced parentheses on each individual official paragraph (kernel-proved via Evidence.parens)
            for p_idx, para in enumerate(prov["paragraphs"]):
                # Skip paragraphs that contain Spanish list labels like "a)" or "1)" outside parens
                # and skip paragraphs containing open/close guillemets split across multiple paragraphs
                if "«" in para or "»" in para:
                    continue
                if LIST_PAREN_RE.search(para):
                    continue
                if parens_unbalanced_py(para):
                    fid = stable_id("punctuation", boe_id, key, str(p_idx), para[:80])
                    add_fault({
                        "id": fid,
                        "kind": "punctuation",
                        "family": "wording",
                        "proved": True,
                        "site_boe": boe_id,
                        "site_code": code,
                        "site_key": key,
                        "site_path": "",
                        "site_idx": None,
                        "words": para,
                        "evidence": {"type": "parens"},
                        "note": f"Unbalanced parentheses in {code} {prov['title']} (paragraph {p_idx + 1})",
                        "introduced_by": prov["introduced_by"],
                    })

            # 4. Scan cross-references in paragraphs (stripping «...» quotes)
            if is_amending_disp:
                unscanned_citations += sum(len(CITE_RE.findall(strip_guillemet_quotes(p))) for p in prov["paragraphs"])
                continue
            for para in prov["paragraphs"]:
                norm_para, _ = normalize_citations(strip_guillemet_quotes(para))
                for form, rx in UNATTEMPTED_FORMS.items():
                    unattempted[form] += len(rx.findall(norm_para))
            # Track article numbers explicitly introduced in external citations in this provision
            # (e.g., RGRST a8: "artículos 192 y 193 de la Ley 58/2003", RIVA a38: "artículo 123.uno.A) de la Ley del Impuesto")
            ext_mentioned_nums: set[str] = set()
            for para in prov["paragraphs"]:
                clean_para = strip_guillemet_quotes(para)
                for mpl in re.finditer(
                    r"\bart[íi]culos?\s+([\d,\sy\.a-zñA-ZÑ\)]{1,35}?)\s+(?:de\s+la\s+|del\s+)(?:Ley|Real\s+Decreto|Reglamento|Directiva|C[óo]digo|Texto\s+Refundido)",
                    clean_para,
                    re.IGNORECASE,
                ):
                    for n_tok in re.findall(r"\b\d+\b", mpl.group(1)):
                        ext_mentioned_nums.add(n_tok)

            for para in prov["paragraphs"]:
                clean_para = strip_guillemet_quotes(para)
                norm_para, to_orig = normalize_citations(clean_para)
                for m in CITE_RE.finditer(norm_para):
                    num = m.group("num").replace(".", "")
                    latin = re.sub(r"\s+", "", (m.group("latin") or "")).lower().replace("á", "a")
                    if latin == "sexvivies":
                        latin = "sexvicies"
                    bislet = (m.group("bislet_p") or m.group("bislet") or "").lower()
                    raw_sub1 = m.group("sub1")
                    sub1 = WORD_SUB_MAP.get(raw_sub1.lower(), raw_sub1) if raw_sub1 else None
                    sub2 = m.group("sub2")
                    if sub2:
                        sub2 = sub2.replace("°", "º")  # the parser normalizes `1.°` to `1º`
                    tail = m.group("tail") or ""
                    pre_ctx = norm_para[max(0, m.start() - 35) : m.start()]

                    target_boe, is_ext, reason = resolve_target_law(boe_id, pre_ctx, tail, law_matchers, num_matchers)
                    if target_boe is None or target_boe not in laws:
                        outcomes[f"unresolved_{reason}"] += 1
                        if reason in ("external_number", "external_name"):
                            note_external(external_citation_label(tail), code, f"{boe_id}/{key}", reason)
                        continue
                    outcomes[f"resolved_{reason}"] += 1
                    # Skip bare anaphoric citations to an article number just introduced for an external statute
                    if not is_ext and target_boe == boe_id and not SELF_LAW_RE.match(tail) and num in ext_mentioned_nums:
                        if f"a{num}{latin}" not in laws[boe_id]["provisions"]:
                            outcomes["dropped_number_of_external_list"] += 1
                            continue
                    target_law = laws[target_boe]
                    # Disambiguate Spanish conjunctions after latin suffix (e.g., "artículo 384 bis u otros",
                    # "artículo 544 bis o la orden", "artículo 588 ter a.")
                    cand_with_let = f"a{num}{latin}{bislet}" if (latin and bislet) else ""
                    cand_no_let = f"a{num}{latin}"
                    if cand_with_let and cand_with_let in target_law["provisions"]:
                        target_key = cand_with_let
                    elif bislet in ("o", "u", "y", "e", "a") and cand_no_let in target_law["provisions"]:
                        target_key = cand_no_let
                    elif bislet and cand_no_let in target_law["provisions"] and f"{bislet})" not in m.group(0):
                        target_key = cand_no_let
                    else:
                        target_key = cand_with_let or cand_no_let
                    orig_start, orig_end = to_orig[m.start()], to_orig[m.end() - 1] + 1
                    quote_span = clip_words(clean_para, orig_start - 25, orig_end + 10, 180)

                    # Case A: Target article does not exist in target law!
                    if target_key not in target_law["provisions"]:
                        if reason == "bare":
                            # A bare number with no law named may point at a parent law (RGRST "artículos 191 a 197"
                            # are LGT articles); without a named law, a missing article is not a provable fault.
                            outcomes["unresolved_bare_missing_article"] += 1
                            continue
                        outcomes["fault_dangling_article"] += 1
                        # Guard: ignore if target is a known repealed/partial statute or ambiguous bare number in a range/date
                        # Check that the match isn't inside "del artículo N a M" or similar valid prose
                        fid = stable_id("danglingRef_art", boe_id, key, target_boe, target_key)
                        add_fault({
                            "id": fid,
                            "kind": "danglingRef",
                            "family": "reference",
                            "proved": True,
                            "site_boe": boe_id,
                            "site_code": code,
                            "site_key": key,
                            "site_path": "",
                            "site_idx": None,
                            "words": quote_span,
                            "evidence": {
                                "type": "notAmong",
                                "target_boe": target_boe,
                                "target_code": target_law["code"],
                                "num": target_key,
                            },
                            "note": f"{code} {prov['title']} cites {target_law['code']} '{target_key}', which does not exist",
                            "introduced_by": prov["introduced_by"],
                        })
                        continue

                    target_prov = target_law["provisions"][target_key]

                    # Case B: Target article exists, but is NOT in force (repealed / suppressed / annulled)!
                    if target_prov["status"] != "inForce":
                        # Skip dispositions that are literally repealing/transitioning the cited law
                        if is_transitional_or_repealing:
                            outcomes["skipped_inactive_target_in_dt_dd"] += 1
                            continue
                        outcomes["fault_inactive_article"] += 1
                        fid = stable_id("refToInactive_art", boe_id, key, target_boe, target_key)
                        add_fault({
                            "id": fid,
                            "kind": "refToInactive",
                            "family": "reference",
                            "proved": True,
                            "site_boe": boe_id,
                            "site_code": code,
                            "site_key": key,
                            "site_path": "",
                            "site_idx": None,
                            "words": quote_span,
                            "evidence": {
                                "type": "inactive",
                                "sec_boe": target_boe,
                                "sec_code": target_law["code"],
                                "sec_key": target_key,
                                "path": "",
                            },
                            "note": (
                                f"{code} {prov['title']} cites {target_law['code']} {target_prov['title']} "
                                f"(status: {target_prov['status']})"
                            ),
                            "introduced_by": prov["introduced_by"],
                        })
                        continue

                    # Case C: Target article is live; check optional subdivision (e.g., art. 35.1 or art. 35.1.a)
                    sub_idx_map = build_sub_index(target_prov)
                    dst_path = ""
                    dst_idx: int | None = None
                    if sub1 is not None:
                        cand_path = f"{sub1}/{sub2.replace('.', '')}" if sub2 else sub1
                        if cand_path in sub_idx_map:
                            dst_path = cand_path
                            dst_idx = sub_idx_map[cand_path]
                            sub_status = target_prov["subs"][dst_idx]["status"]
                            if sub_status != "inForce":
                                outcomes["fault_inactive_subdivision" if not is_transitional_or_repealing else "skipped_inactive_target_in_dt_dd"] += 1
                                if not is_transitional_or_repealing:
                                    fid = stable_id("refToInactive_sub", boe_id, key, target_boe, target_key, dst_path)
                                    add_fault({
                                        "id": fid,
                                        "kind": "refToInactive",
                                        "family": "reference",
                                        "proved": True,
                                        "site_boe": boe_id,
                                        "site_code": code,
                                        "site_key": key,
                                        "site_path": "",
                                        "site_idx": None,
                                        "words": quote_span,
                                        "evidence": {
                                            "type": "inactive",
                                            "sec_boe": target_boe,
                                            "sec_code": target_law["code"],
                                            "sec_key": target_key,
                                            "path": dst_path,
                                        },
                                        "note": (
                                            f"{code} {prov['title']} cites {target_law['code']} {target_prov['title']} "
                                            f"subdivision '{dst_path}' (status: {sub_status})"
                                        ),
                                        "introduced_by": prov["introduced_by"],
                                    })
                                continue
                        elif sub1 in sub_idx_map and sub2 is None:
                            dst_path = sub1
                            dst_idx = sub_idx_map[sub1]
                        else:
                            # If target article has parsed numbered apartados and `sub1` is missing,
                            # double-check that `sub1.` doesn't occur anywhere in raw paragraphs before flagging
                            has_any_numbered_subs = any(
                                re.match(r"^\d+$", s["path"]) for s in target_prov["subs"]
                            )
                            if has_any_numbered_subs and sub1 not in sub_idx_map:
                                raw_joined = "\n".join(target_prov["paragraphs"])
                                if not re.search(rf"(?:^|\n)\s*{re.escape(sub1)}\.", raw_joined):
                                    outcomes["fault_dangling_subdivision"] += 1
                                    fid = stable_id("danglingRef_sub", boe_id, key, target_boe, target_key, sub1)
                                    add_fault({
                                        "id": fid,
                                        "kind": "danglingRef",
                                        "family": "reference",
                                        "proved": True,
                                        "site_boe": boe_id,
                                        "site_code": code,
                                        "site_key": key,
                                        "site_path": "",
                                        "site_idx": None,
                                        "words": quote_span,
                                        "evidence": {
                                            "type": "missing",
                                            "sec_boe": target_boe,
                                            "sec_code": target_law["code"],
                                            "sec_key": target_key,
                                            "path": sub1,
                                        },
                                        "note": (
                                            f"{code} {prov['title']} cites apartado '{sub1}' of "
                                            f"{target_law['code']} {target_prov['title']}, which does not exist"
                                        ),
                                        "introduced_by": prov["introduced_by"],
                                    })
                                    continue

                    # Valid live reference!
                    if sub1 is not None and not dst_path:
                        # The citation named a subdivision the parser did not find; the proved ref is article-level only
                        outcomes["valid_subdivision_coarsened_to_article"] += 1
                    else:
                        outcomes["valid"] += 1
                    valid_refs.append({
                        "src_boe": boe_id,
                        "src_code": code,
                        "src_key": key,
                        "src_path": "",
                        "src_idx": None,
                        "dst_boe": target_boe,
                        "dst_code": target_law["code"],
                        "dst_key": target_key,
                        "dst_path": dst_path,
                        "dst_idx": dst_idx,
                    })

    # Deduplicate valid refs
    uniq_refs = list({
        (r["src_boe"], r["src_key"], r["dst_boe"], r["dst_key"], r["dst_path"]): r
        for r in valid_refs
    }.values())

    (BUILD_DIR / "refs.json").write_text(json.dumps(uniq_refs, ensure_ascii=False, indent=2), encoding="utf-8")
    for f in faults:
        f.setdefault("source", SOURCE_BY_KIND.get(f["kind"], "text_pattern"))
    (BUILD_DIR / "faults.json").write_text(json.dumps(faults, ensure_ascii=False, indent=2), encoding="utf-8")

    # Out-of-corpus statutes, ranked by how often the corpus cites them
    ext_rows = sorted(
        (
            {
                "citation": e["citation"],
                "kind": "numbered" if e["reason"] == "external_number" or DESIGNATION_RE.fullmatch(e["citation"]) else "named",
                "citations": e["count"],
                "citing_provisions": len(e["sites"]),
                "by_law": dict(sorted(e["by_law"].items(), key=lambda kv: (-kv[1], kv[0]))),
            }
            for e in external.values()
        ),
        key=lambda r: (-r["citations"], r["citation"]),
    )
    gaps = {
        "citations_detected": sum(outcomes.values()),
        "citation_outcomes": dict(sorted(outcomes.items())),
        "citation_forms_not_attempted": dict(sorted(unattempted.items())),
        "citations_in_unscanned_amending_provisions": unscanned_citations,
        "external": ext_rows,
        "ts_annulments": ts_annulments,
    }
    (BUILD_DIR / "citation_gaps.json").write_text(json.dumps(gaps, ensure_ascii=False, indent=2), encoding="utf-8")

    # Print summary
    print(f"Valid live cross-references proved-ready: {len(uniq_refs)}")
    print(f"Total faults detected: {len(faults)}")
    print("  By kind:", dict(Counter(f["kind"] for f in faults)))
    print("  By proved:", dict(Counter(f["proved"] for f in faults)))
    print("  By law:", dict(Counter(f["site_code"] for f in faults).most_common()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
