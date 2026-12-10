#!/usr/bin/env python3
"""Phase 2 mechanical semantic and wording fault detectors across parsed Spanish laws.

Reads all in-scope parsed statutes from `build/parsed/*.json` (and optionally `build/faults.json`
to avoid duplicating already-proved article citations to repealed statutes) and writes high-precision
candidate findings to `build/semantic_faults.json` using the exact JSON fault schema of `build/faults.json`.

Detectors:
  - figureSlip (wording): written-out Spanish numeral disagreeing with adjacent parenthesized digit
  - staleName (outdated): live substantive provisions citing defunct institutions/currency/repealed laws
  - expired (outdated): live non-transitional provisions with past hard deadlines worded as live obligations
  - circular / conflictingDefinition (logic): circular or materially divergent statutory definitions
  - designationGap (numbering): unambiguous skipped top-level numbered apartados verified absent from raw text
"""

from __future__ import annotations

import hashlib
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

from check import SOURCE_BY_KIND, clip_words
from corpus import load_parsed_laws

ROOT = Path(__file__).resolve().parent.parent
PARSED_DIR = ROOT / "build" / "parsed"
BUILD_DIR = ROOT / "build"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

AMENDING_QUOTE_RE = re.compile(r"«[^»]*»")


def stable_id(*parts: str) -> str:
    return hashlib.sha256("|".join(parts).encode("utf-8")).hexdigest()[:12]


def strip_guillemets(text: str) -> str:
    return AMENDING_QUOTE_RE.sub(" «...» ", text)


def is_amending_disposition(key: str, prov: dict) -> bool:
    if key.startswith(("df", "dd")):
        return True
    if key.startswith("da") and (
        any(p.strip().startswith("«") for p in prov["paragraphs"])
        or any(re.search(r"\bqueda\s+modificad[oa]\b|\bqueda\s+redactad[oa]\b|\bse\s+modifica\b", p, re.I) for p in prov["paragraphs"])
    ):
        return True
    return False


def clip_excerpt(text: str, start: int, end: int, pad_before: int = 45, pad_after: int = 75, max_len: int = 240) -> str:
    return clip_words(text, start - pad_before, end + pad_after, max_len)


# ---------------------------------------------------------------------------
# 1. figureSlip: Spanish numeral word(s) disagreeing with adjacent (digit)
# ---------------------------------------------------------------------------

SPANISH_NUM_WORDS: dict[str, int] = {
    "cero": 0, "un": 1, "uno": 1, "una": 1,
    "dos": 2, "tres": 3, "cuatro": 4, "cinco": 5,
    "seis": 6, "siete": 7, "ocho": 8, "nueve": 9, "diez": 10,
    "once": 11, "doce": 12, "trece": 13, "catorce": 14, "quince": 15,
    "dieciséis": 16, "dieciseis": 16, "diecisiete": 17, "dieciocho": 18, "diecinueve": 19,
    "veinte": 20, "veintiuno": 21, "veintiún": 21, "veintiun": 21, "veintiuna": 21,
    "veintidós": 22, "veintidos": 22, "veintitrés": 23, "veintitres": 23,
    "veinticuatro": 24, "veinticinco": 25, "veintiséis": 26, "veintiseis": 26,
    "veintisiete": 27, "veintiocho": 28, "veintinueve": 29,
    "treinta": 30, "cuarenta": 40, "cincuenta": 50, "sesenta": 60,
    "setenta": 70, "ochenta": 80, "noventa": 90,
    "cien": 100, "ciento": 100,
    "doscientos": 200, "doscientas": 200,
    "trescientos": 300, "trescientas": 300,
    "cuatrocientos": 400, "cuatrocientas": 400,
    "quinientos": 500, "quinientas": 500,
    "seiscientos": 600, "seiscientas": 600,
    "setecientos": 700, "setecientas": 700,
    "ochocientos": 800, "ochocientas": 800,
    "novecientos": 900, "novecientas": 900,
    "mil": 1000,
}

WORD_PAREN_DIGIT_RE = re.compile(
    r"\b([a-záéíóúñ]+(?:\s+(?:y\s+)?[a-záéíóúñ]+){0,4})\s*\(\s*(\d[\d\.,]*)\s*(?:%|por\s+ciento|euros?|d[íi]as?|meses|a[ñn]os?)?\s*\)",
    re.IGNORECASE,
)

DIGIT_PAREN_WORD_RE = re.compile(
    r"\b(\d[\d\.,]*)\s*\(\s*([a-záéíóúñ]+(?:\s+(?:y\s+)?[a-záéíóúñ]+){0,4})\s*\)",
    re.IGNORECASE,
)

NON_QUANTITY_PREFIX_RE = re.compile(
    r"\b(?:art[íi]culo|apartado|n[úu]mero|p[áa]rrafo|secci[óo]n|cap[íi]tulo|t[íi]tulo|anexo|disposici[óo]n|ley|reglamento|directiva)\s*$",
    re.IGNORECASE,
)

QUANTITY_UNIT_RE = re.compile(
    r"^\s*(?:d[íi]as?|meses|a[ñn]os?|horas?|minutos?|euros?|pesetas?|por\s+ciento|%|mill[óo]n|millones|tercios?|cuartos?|grados?|plazos?|veces|miembros?|vocales?|magistrados?)",
    re.IGNORECASE,
)


def parse_spanish_number_phrase(phrase: str) -> int | None:
    toks = [t.lower() for t in phrase.split() if t.lower() != "y"]
    if not toks or not all(t in SPANISH_NUM_WORDS for t in toks):
        return None
    total = 0
    current = 0
    for t in toks:
        v = SPANISH_NUM_WORDS[t]
        if v == 1000:
            current = (current or 1) * 1000
            total += current
            current = 0
        else:
            current += v
    return total + current


def parse_spanish_digit(raw: str) -> float | None:
    # Handle Spanish thousand separator `.` and decimal `,` (e.g., "1.500", "2,5")
    s = raw.strip()
    if re.fullmatch(r"\d{1,3}(?:\.\d{3})+", s):
        s = s.replace(".", "")
    elif "," in s and "." in s:
        s = s.replace(".", "").replace(",", ".")
    elif "," in s:
        s = s.replace(",", ".")
    try:
        return float(s)
    except ValueError:
        return None


def detect_figure_slips(law: dict, key: str, prov: dict) -> list[dict]:
    out: list[dict] = []
    if is_amending_disposition(key, prov):
        return out
    boe_id = law["boe_id"]
    code = law["code"]

    for p_idx, para in enumerate(prov["paragraphs"]):
        clean = strip_guillemets(para)
        # Pattern A: written-out Spanish numeral followed by (digit)
        for m in WORD_PAREN_DIGIT_RE.finditer(clean):
            words = m.group(1).strip().split()
            for i in range(len(words)):
                sub = " ".join(words[i:])
                val = parse_spanish_number_phrase(sub)
                if val is None:
                    continue
                pre_start = m.start() + len(" ".join(words[:i]))
                pre_ctx = clean[max(0, pre_start - 30) : pre_start]
                if NON_QUANTITY_PREFIX_RE.search(pre_ctx):
                    break
                # Guard against indefinite article "un"/"una" before parenthesized note number
                if sub.lower() in ("un", "una") and not QUANTITY_UNIT_RE.match(clean[m.end() : m.end() + 25]):
                    break
                dval = parse_spanish_digit(m.group(2))
                if dval is not None and dval != float(val):
                    excerpt = clip_excerpt(clean, m.start(), m.end())
                    fid = stable_id("figureSlip", boe_id, key, str(p_idx), sub.lower(), m.group(2))
                    out.append({
                        "id": fid,
                        "kind": "figureSlip",
                        "family": "wording",
                        "proved": False,
                        "site_boe": boe_id,
                        "site_code": code,
                        "site_key": key,
                        "site_path": "",
                        "site_idx": None,
                        "words": excerpt,
                        "evidence": {
                            "type": "reading",
                            "quote": excerpt,
                            "why": f"Written numeral '{sub}' ({val}) disagrees with parenthesized figure ({m.group(2)})",
                        },
                        "note": f"{code} {prov['title']} writes '{sub}' ({val}) alongside parenthesized '({m.group(2)})'",
                        "introduced_by": prov["introduced_by"],
                    })
                break

        # Pattern B: digit followed by (written-out Spanish numeral)
        for m in DIGIT_PAREN_WORD_RE.finditer(clean):
            val = parse_spanish_number_phrase(m.group(2).strip())
            if val is None:
                continue
            pre_ctx = clean[max(0, m.start() - 30) : m.start()]
            if NON_QUANTITY_PREFIX_RE.search(pre_ctx):
                continue
            dval = parse_spanish_digit(m.group(1))
            if dval is not None and dval != float(val):
                excerpt = clip_excerpt(clean, m.start(), m.end())
                fid = stable_id("figureSlip_rev", boe_id, key, str(p_idx), m.group(1), m.group(2).lower())
                out.append({
                    "id": fid,
                    "kind": "figureSlip",
                    "family": "wording",
                    "proved": False,
                    "site_boe": boe_id,
                    "site_code": code,
                    "site_key": key,
                    "site_path": "",
                    "site_idx": None,
                    "words": excerpt,
                    "evidence": {
                        "type": "reading",
                        "quote": excerpt,
                        "why": f"Digit '{m.group(1)}' disagrees with parenthesized numeral '({m.group(2)})' ({val})",
                    },
                    "note": f"{code} {prov['title']} writes '{m.group(1)}' alongside parenthesized '({m.group(2)})' ({val})",
                    "introduced_by": prov["introduced_by"],
                })

    return out


# ---------------------------------------------------------------------------
# 2. staleName: defunct currency, ministries, organs, and repealed pillar laws
# ---------------------------------------------------------------------------

STALE_NAME_RULES: list[tuple[str, re.Pattern, str, str | None]] = [
    (
        "pesetas",
        re.compile(r"\bpesetas?\b", re.IGNORECASE),
        "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
        None,
    ),
    (
        "Ministerio de Administraciones Públicas",
        re.compile(r"\bMinisterio\s+de\s+Administraciones\s+P[úu]blicas\b", re.IGNORECASE),
        "Defunct ministry 'Ministerio de Administraciones Públicas' (abolished in 2009)",
        None,
    ),
    (
        "Ministerio de Economía y Hacienda",
        re.compile(r"\bMinisterio\s+de\s+Econom[íi]a\s+y\s+Hacienda\b", re.IGNORECASE),
        "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
        None,
    ),
    (
        "Ministerio de Hacienda y Administraciones Públicas",
        re.compile(r"\bMinisterio\s+de\s+Hacienda\s+y\s+Administraciones\s+P[úu]blicas\b", re.IGNORECASE),
        "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
        None,
    ),
    (
        "Ministerio de Justicia e Interior",
        re.compile(r"\bMinisterio\s+de\s+Justicia\s+e\s+Interior\b", re.IGNORECASE),
        "Defunct ministry 'Ministerio de Justicia e Interior' (existed only 1994–1996; split by RD 758/1996)",
        None,
    ),
    (
        "Tribunal de Defensa de la Competencia",
        re.compile(r"\bTribunal\s+de\s+Defensa\s+de\s+la\s+Competencia\b", re.IGNORECASE),
        "Defunct body 'Tribunal de Defensa de la Competencia' (abolished by Ley 15/2007; functions now in CNMC)",
        None,
    ),
    (
        "Comisión Nacional de la Competencia",
        re.compile(r"\bComisi[óo]n\s+Nacional\s+de\s+la\s+Competencia\b", re.IGNORECASE),
        "Defunct body 'Comisión Nacional de la Competencia' (merged into CNMC by Ley 3/2013)",
        None,
    ),
    (
        "Dirección General de los Registros y del Notariado",
        re.compile(r"\bDirecci[óo]n\s+General\s+de\s+los\s+Registros\s+y\s+del\s+Notariado\b", re.IGNORECASE),
        "Defunct organ name 'Dirección General de los Registros y del Notariado' (renamed Dirección General de Seguridad Jurídica y Fe Pública by RD 139/2020)",
        None,
    ),
    (
        "Gobernador civil",
        re.compile(r"\bGobernador(?:es)?\s+civil(?:es)?\b", re.IGNORECASE),
        "Abolished office 'Gobernador civil' (suppressed by Ley 6/1997, LOFAGE)",
        None,
    ),
    (
        "Juez municipal",
        re.compile(r"\bJuez(?:es)?\s+municipal(?:es)?\b", re.IGNORECASE),
        "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
        None,
    ),
    (
        "Ley 30/1992",
        re.compile(r"\bLey\s+30/1992\b", re.IGNORECASE),
        "Repealed pillar statute 'Ley 30/1992' (LRJPAC, repealed by Ley 39/2015, LPACAP)",
        "LRJPAC1992",
    ),
    (
        "Ley Orgánica 15/1999",
        re.compile(r"\bLey\s+Org[áa]nica\s+15/1999\b", re.IGNORECASE),
        "Repealed pillar statute 'Ley Orgánica 15/1999' (LOPD, repealed by LO 3/2018, LOPDGDD)",
        "LOPD1999",
    ),
    (
        "Real Decreto Legislativo 3/2011",
        re.compile(r"\bReal\s+Decreto\s+Legislativo\s+3/2011\b", re.IGNORECASE),
        "Repealed statute 'Real Decreto Legislativo 3/2011' (TRLCSP, repealed by Ley 9/2017, LCSP)",
        None,
    ),
    (
        "Real Decreto Legislativo 4/2004",
        re.compile(r"\bReal\s+Decreto\s+Legislativo\s+4/2004\b", re.IGNORECASE),
        "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
        None,
    ),
    (
        "Real Decreto Legislativo 3/2004",
        re.compile(r"\bReal\s+Decreto\s+Legislativo\s+3/2004\b", re.IGNORECASE),
        "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
        None,
    ),
    (
        "Ley 22/2003",
        re.compile(r"\bLey\s+22/2003\b", re.IGNORECASE),
        "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
        None,
    ),
]

META_REMISSION_RE = re.compile(
    r"\b(?:las\s+referencias\s+(?:normativas\s+)?(?:hechas|efectuadas)|se\s+entender[áa]n?\s+(?:hechas|realizadas|referidas)|"
    r"siguen\s+vigentes|seguir[áa]n\s+vigentes|continuar[áa]n\s+vigentes|"
    r"queda\s+derogad[oa]|quedan\s+derogad[oa]s)\b",
    re.IGNORECASE,
)

EURO_CONVERSION_RE = re.compile(
    r"\b(?:plena\s+implantaci[óo]n\s+de\s+la\s+moneda\s+europea|convertir[áa]\s+a\s+dicha\s+moneda\s+las\s+cuant[íi]as\s+establecidas\s+en\s+pesetas)\b",
    re.IGNORECASE,
)


def detect_stale_names(
    law: dict,
    key: str,
    prov: dict,
    existing_ref_to_inactive: set[tuple[str, str, str]],
) -> list[dict]:
    out: list[dict] = []
    # Exclude transitional/repealing dispositions and amending disposiciones finales/adicionales
    if key.startswith(("dt", "dd")) or is_amending_disposition(key, prov):
        return out

    boe_id = law["boe_id"]
    code = law["code"]
    seen_labels: set[str] = set()

    for para in prov["paragraphs"]:
        clean = strip_guillemets(para)
        if META_REMISSION_RE.search(clean):
            continue
        for label, rx, why, dedup_code in STALE_NAME_RULES:
            if label in seen_labels:
                continue
            if dedup_code and (boe_id, key, dedup_code) in existing_ref_to_inactive:
                continue
            m = rx.search(clean)
            if not m:
                continue
            if label == "pesetas" and EURO_CONVERSION_RE.search(clean):
                continue
            seen_labels.add(label)
            excerpt = clip_excerpt(clean, m.start(), m.end())
            fid = stable_id("staleName", boe_id, key, label)
            out.append({
                "id": fid,
                "kind": "staleName",
                "family": "outdated",
                "proved": False,
                "site_boe": boe_id,
                "site_code": code,
                "site_key": key,
                "site_path": "",
                "site_idx": None,
                "words": excerpt,
                "evidence": {
                    "type": "reading",
                    "quote": excerpt,
                    "why": why,
                },
                "note": f"{code} {prov['title']} refers to defunct '{label}'",
                "introduced_by": prov["introduced_by"],
            })

    return out


# ---------------------------------------------------------------------------
# 3. expired: live non-transitional provisions with past hard deadlines
# ---------------------------------------------------------------------------

EXPIRED_DEADLINE_RE = re.compile(
    r"\b(?:antes\s+del?|no\s+m[áa]s\s+tarde\s+del?|con\s+anterioridad\s+al?|"
    r"como\s+m[áa]ximo\s+el|a\s+m[áa]s\s+tardar\s+el|antes\s+de\s+finalizar)\s+"
    r"(?:\d{1,2}\s+de\s+[a-záéíóúñ]+\s+de\s+|el\s+a[ñn]o\s+)?(199\d|20[01]\d|202[0-4])\b",
    re.IGNORECASE,
)

LIVE_OBLIGATION_VERB_RE = re.compile(
    r"\b(?:deber[áa]n?|habr[áa]n?\s+de|pondr[áa]n?|remitir[áa]n?|aprobar[áa]n?|modificar[áa]n?|"
    r"adaptar[áa]n?|elaborar[áa]n?|presentar[áa]n?|implantar[áa]n?|establecer[áa]n?|dictar[áa]n?|"
    r"regular[áa]n?|publicar[áa]n?|habilitar[áa]n?|comunicar[áa]n?|se\s+proceder[áa])\b",
    re.IGNORECASE,
)

HISTORICAL_RECITAL_RE = re.compile(
    r"\b(?:aprobad[oa]s?\s+antes|publicad[oa]s?\s+antes|dictad[oa]s?\s+antes|celebrad[oa]s?\s+antes|"
    r"antes\s+de\s+la\s+entrada\s+en\s+vigor|con\s+anterioridad\s+a\s+la\s+entrada\s+en\s+vigor|"
    r"hubiesen\s+entrado\s+en\s+vigor|tuvieran\s+reconocidos|"
    r"nacidos?\s+antes|con\s+efectos\s+desde|anteriores?\s+al?)\b",
    re.IGNORECASE,
)


def detect_expired_deadlines(law: dict, key: str, prov: dict) -> list[dict]:
    out: list[dict] = []
    if key.startswith(("dt", "dd")) or is_amending_disposition(key, prov):
        return out

    boe_id = law["boe_id"]
    code = law["code"]

    for p_idx, para in enumerate(prov["paragraphs"]):
        clean = strip_guillemets(para)
        if not LIVE_OBLIGATION_VERB_RE.search(clean):
            continue
        for m in EXPIRED_DEADLINE_RE.finditer(clean):
            ctx_window = clean[max(0, m.start() - 70) : min(len(clean), m.end() + 70)]
            if HISTORICAL_RECITAL_RE.search(ctx_window):
                continue
            excerpt = clip_excerpt(clean, m.start(), m.end(), pad_before=60, pad_after=90)
            fid = stable_id("expired", boe_id, key, str(p_idx), m.group(0).lower())
            out.append({
                "id": fid,
                "kind": "expired",
                "family": "outdated",
                "proved": False,
                "site_boe": boe_id,
                "site_code": code,
                "site_key": key,
                "site_path": "",
                "site_idx": None,
                "words": excerpt,
                "evidence": {
                    "type": "reading",
                    "quote": excerpt,
                    "why": f"Live non-transitional obligation carries an already-elapsed hard deadline ('{m.group(0)}')",
                },
                "note": f"{code} {prov['title']} imposes a live obligation with expired deadline '{m.group(0)}'",
                "introduced_by": prov["introduced_by"],
            })

    return out


# ---------------------------------------------------------------------------
# 4. circular / conflictingDefinition: statutory definitions across corpus
# ---------------------------------------------------------------------------

# Explicit Spanish statutory definition intros:
# (a) "Se entiende por <TERM> ..." / "Se entenderá por <TERM> ..."
# (b) Sentence/clause-initial "Tienen la consideración de <TERM> ..." / "Tendrán la consideración de <TERM> ..."
DEF_SENT_PATS = [
    re.compile(
        r"\b(?:se\s+entender[áa]|se\s+entiende)\s+(?:a\s+estos\s+efectos\s+)?por\s+"
        r"[«\"“]?([a-záéíóúñ][a-záéíóúñ\s]{3,45}?)[»\"”]?\s*(?:[:,]|(?:\s+(?<!\bde\s)(?:el|la|los|las|todo|toda|aquel|aquella|aquellos|aquellas|cualquier)\b))(.*)",
        re.IGNORECASE,
    ),
    re.compile(
        r"(?:^|(?:^\d+\.\s+|,\s+y\s+a\s+los\s+efectos\s+de\s+est[ae]\s+ley,\s+|a\s+los\s+efectos\s+de\s+est[ae]\s+ley,\s+))"
        r"(?:tienen|tendr[áa]n?)\s+la\s+consideraci[óo]n\s+de\s+"
        r"[«\"“]?([a-záéíóúñ][a-záéíóúñ\s]{3,45}?)[»\"”]?\s*(?:[:,]|(?:\s+(?<!\bde\s)(?:la|el|los|las|las\s+siguientes|aquel|aquella|aquellos|aquellas|todo|toda)\b))(.*)",
        re.IGNORECASE,
    ),
]

STOP_TAIL_WORDS = {"a", "de", "del", "en", "para", "con", "por", "sobre", "respecto", "los", "las", "el", "la"}
NEG_DEF_RE = re.compile(r"\bno\s+(?:se\s+entender[áa]|se\s+entiende|tendr[áa]n?\s+la\s+consideraci[óo]n)", re.IGNORECASE)
REGIONAL_SPECIAL_RE = re.compile(r"\bEn\s+la\s+Comunidad\s+Aut[óo]noma\s+del\s+Pa[íi]s\s+Vasco\b", re.IGNORECASE)


def normalize_defined_term(raw: str) -> str:
    t = re.sub(r"\s+", " ", raw).strip(" ,.;:()«»\"“”").lower()
    parts = t.split()
    while parts and parts[-1] in STOP_TAIL_WORDS:
        parts.pop()
    return " ".join(parts)


def token_jaccard(a: str, b: str) -> float:
    ta = set(re.findall(r"[a-záéíóúñ]{3,}", a.lower()))
    tb = set(re.findall(r"[a-záéíóúñ]{3,}", b.lower()))
    if not ta or not tb:
        return 0.0
    return len(ta & tb) / len(ta | tb)


def extract_definition_block(paragraphs: list[str], start_idx: int) -> str:
    """Capture the defining paragraph plus immediate list items if it introduces a list with ':'."""
    base = paragraphs[start_idx].strip()
    if not base.endswith(":"):
        return base
    collected = [base]
    for nxt in paragraphs[start_idx + 1 : start_idx + 10]:
        s = nxt.strip()
        if re.match(r"^(?:[a-zñ]\)|\d+\.?[ºª])", s, re.IGNORECASE):
            collected.append(s)
        else:
            break
    return " ".join(collected)


def detect_definition_faults(laws: dict[str, dict]) -> list[dict]:
    out: list[dict] = []
    defs_by_term: dict[str, list[dict]] = defaultdict(list)

    for boe_id, law in sorted(laws.items()):
        if not law["in_scope"]:
            continue
        code = law["code"]
        for key in law["provision_order"]:
            if key.startswith(("dt", "dd", "df", "rd_")):
                continue
            prov = law["provisions"][key]
            if prov["status"] != "inForce" or is_amending_disposition(key, prov):
                continue

            for p_idx, para in enumerate(prov["paragraphs"]):
                if para.strip().startswith("«"):
                    continue
                if NEG_DEF_RE.search(para) or REGIONAL_SPECIAL_RE.search(para):
                    continue
                for rx in DEF_SENT_PATS:
                    m = rx.search(para)
                    if not m:
                        continue
                    term = normalize_defined_term(m.group(1))
                    if len(term) < 5 or len(term.split()) > 5:
                        break
                    body = m.group(2).strip()
                    # Restrict circularity check to the defining sentence itself
                    def_sent = re.split(r"\.(?:\s+|$)", body, maxsplit=1)[0].strip()
                    full_block = extract_definition_block(prov["paragraphs"], p_idx)

                    # Circularity check: bare self-definition reusing the exact term in its own defining sentence
                    # (ignoring enumerative hyponyms like "sociedad mercantil", "papel moneda", "permiso de ...", or "normativa sobre ...")
                    if len(term) >= 6 and re.search(rf"\b{re.escape(term)}\b", def_sent.lower()):
                        is_non_circular = bool(
                            re.search(
                                rf"\b(?:art[íi]culo|apartado|salvo|excepto|distint[oa]|"
                                rf"normativa\s+sobre\s+{re.escape(term)}|"
                                rf"permiso\s+de\s+{re.escape(term)}|"
                                rf"papel\s+{re.escape(term)}|"
                                rf"{re.escape(term)}\s+(?:mercantil|de\s+curso\s+legal|de\s+fabricaci[óo]n))\b",
                                def_sent.lower(),
                            )
                        )
                        if not is_non_circular:
                            excerpt = re.sub(r"\s+", " ", para).strip()[:240]
                            fid = stable_id("circular", boe_id, key, term)
                            out.append({
                                "id": fid,
                                "kind": "circular",
                                "family": "logic",
                                "proved": False,
                                "site_boe": boe_id,
                                "site_code": code,
                                "site_key": key,
                                "site_path": "",
                                "site_idx": None,
                                "words": excerpt,
                                "evidence": {
                                    "type": "reading",
                                    "quote": excerpt,
                                    "why": f"Definition of '{term}' reuses the defined term in its own definiens",
                                },
                                "note": f"{code} {prov['title']} defines '{term}' circularly",
                                "introduced_by": prov["introduced_by"],
                            })

                    defs_by_term[term].append({
                        "boe_id": boe_id,
                        "code": code,
                        "key": key,
                        "title": prov["title"],
                        "introduced_by": prov["introduced_by"],
                        "para": re.sub(r"\s+", " ", para).strip(),
                        "full_block": re.sub(r"\s+", " ", full_block).strip(),
                    })
                    break

    # Conflicting definitions: cluster near-identical definitions (e.g. LPACAP a2 == LRJSP a2),
    # then compare distinct definitions across different laws (or different articles in the same law).
    for term, entries in sorted(defs_by_term.items()):
        # Deduplicate multiple paragraphs in same provision
        uniq_entries: list[dict] = []
        seen_sites: set[tuple[str, str]] = set()
        for e in entries:
            sk = (e["boe_id"], e["key"])
            if sk not in seen_sites:
                seen_sites.add(sk)
                uniq_entries.append(e)
        if len(uniq_entries) < 2:
            continue

        # Drop pairs the law itself coordinates: one provision cites the other in the same law
        # (IS art. 17 defines "valor de mercado" by reference to art. 18.4; RGAT DA 6 disapplies art. 34.2.c)).
        def cites(x: dict, y: dict) -> bool:
            num = re.match(r"^a(\d+)", y["key"])
            return bool(
                x["boe_id"] == y["boe_id"] and num
                and re.search(rf"\bart[íi]culos?\s+{num.group(1)}\b", x["full_block"] + " " + x["para"], re.IGNORECASE)
            )

        # Collapse near-identical definitions into clusters (pick first as canonical representative)
        clusters: list[list[dict]] = []
        for e in uniq_entries:
            placed = False
            for cl in clusters:
                if token_jaccard(e["full_block"], cl[0]["full_block"]) >= 0.80:
                    cl.append(e)
                    placed = True
                    break
            if not placed:
                clusters.append([e])

        if len(clusters) < 2:
            continue

        # Emit high-signal pairwise conflicts between distinct definition clusters
        for i in range(len(clusters)):
            for j in range(i + 1, len(clusters)):
                a = clusters[i][0]
                b = clusters[j][0]
                if cites(a, b) or cites(b, a):
                    continue
                a_peers = ", ".join(f"{x['code']} {x['title']}" for x in clusters[i])
                b_peers = ", ".join(f"{x['code']} {x['title']}" for x in clusters[j])
                sim = token_jaccard(a["full_block"], b["full_block"])
                excerpt = a["full_block"][:240]
                fid = stable_id("conflictingDefinition", term, a["boe_id"], a["key"], b["boe_id"], b["key"])
                out.append({
                    "id": fid,
                    "kind": "conflictingDefinition",
                    "family": "logic",
                    "proved": False,
                    "site_boe": a["boe_id"],
                    "site_code": a["code"],
                    "site_key": a["key"],
                    "site_path": "",
                    "site_idx": None,
                    "words": excerpt,
                    "evidence": {
                        "type": "overlap",
                        "other_boe": b["boe_id"],
                        "other_code": b["code"],
                        "other_key": b["key"],
                        "other_path": "",
                        "other_idx": None,
                        "term": term,
                        "why": (
                            f"Materially divergent statutory definitions of '{term}' "
                            f"({a_peers} vs {b_peers}; lexical overlap {sim:.0%})"
                        ),
                    },
                    "note": (
                        f"Divergent definitions of '{term}': {a_peers} vs {b_peers}"
                    ),
                    "introduced_by": a["introduced_by"],
                })

    return out


# ---------------------------------------------------------------------------
# 5. designationGap: unambiguous skipped top-level numbered apartados
# ---------------------------------------------------------------------------

INACTIVE_EXPLANATION_RE = re.compile(
    r"\b(?:derogad[oa]s?|suprimid[oa]s?|sin\s+contenido|anulad[oa]s?|inconstitucional)\b",
    re.IGNORECASE,
)


def detect_designation_gaps(law: dict, key: str, prov: dict) -> list[dict]:
    out: list[dict] = []
    if is_amending_disposition(key, prov):
        return out

    boe_id = law["boe_id"]
    code = law["code"]

    # Top-level purely numeric apartados in order of appearance
    nums = [
        (int(s["path"]), s["line_idx"])
        for s in prov["subs"]
        if re.fullmatch(r"\d+", s["path"])
    ]
    if len(nums) < 2:
        return out

    seen_nums = {n for n, _ in nums}
    raw_joined = "\n".join(prov["paragraphs"])
    notes_joined = " ".join(prov.get("notes", []))

    for idx in range(len(nums) - 1):
        a, la = nums[idx]
        b, lb = nums[idx + 1]
        # Only inspect clean ascending skips (ignore out-of-order ordinal typos like 5 -> 10 -> 6)
        if b <= a + 1 or (b - a) > 5:
            continue
        if idx + 2 < len(nums) and nums[idx + 2][0] == a + 1:
            continue

        for miss in range(a + 1, b):
            if miss in seen_nums:
                continue
            # Verify missing number does NOT appear anywhere at start of a raw paragraph
            # (even with missing space like `4.Las` or stray quote like `'2.`)
            if re.search(rf"(?:^|\n)\s*['\"«]?\s*{miss}\s*\.", raw_joined):
                continue
            # Verify no (Derogado)/(Suprimido)/(Sin contenido) note explains the skipped number
            between = "\n".join(prov["paragraphs"][la : lb + 1])
            if INACTIVE_EXPLANATION_RE.search(between) or INACTIVE_EXPLANATION_RE.search(notes_joined):
                continue

            excerpt = re.sub(
                r"\s+",
                " ",
                f"{prov['paragraphs'][la][:110]} [...] {prov['paragraphs'][lb][:110]}",
            ).strip()[:240]
            fid = stable_id("designationGap", boe_id, key, str(a), str(miss), str(b))
            out.append({
                "id": fid,
                "kind": "designationGap",
                "family": "numbering",
                "proved": True,
                "site_boe": boe_id,
                "site_code": code,
                "site_key": key,
                "site_path": "",
                "site_idx": None,
                "words": excerpt,
                "evidence": {
                    "type": "gap",
                    "sec_boe": boe_id,
                    "sec_code": code,
                    "sec_key": key,
                    "before": str(a),
                    "skipped": str(miss),
                    "after": str(b),
                },
                "note": (
                    f"{code} {prov['title']} jumps from apartado {a} to apartado {b} "
                    f"with apartado {miss} absent from official text and no repeal note"
                ),
                "introduced_by": prov["introduced_by"],
            })

    return out


# ---------------------------------------------------------------------------
# Main runner
# ---------------------------------------------------------------------------

def load_existing_ref_to_inactive() -> set[tuple[str, str, str]]:
    """Load (site_boe, site_key, sec_code) already caught as refToInactive in build/faults.json."""
    faults_path = BUILD_DIR / "faults.json"
    if not faults_path.exists():
        return set()
    existing = json.loads(faults_path.read_text(encoding="utf-8"))
    caught: set[tuple[str, str, str]] = set()
    for f in existing:
        if f.get("kind") == "refToInactive":
            sec_code = f.get("evidence", {}).get("sec_code", "")
            if sec_code:
                caught.add((f["site_boe"], f["site_key"], sec_code))
    return caught


def main() -> int:
    laws = load_parsed_laws(PARSED_DIR)

    existing_ref_to_inactive = load_existing_ref_to_inactive()
    faults: list[dict] = []
    seen_ids: set[str] = set()

    def add_all(items: list[dict]) -> None:
        for f in items:
            if f["id"] not in seen_ids:
                seen_ids.add(f["id"])
                faults.append(f)

    for boe_id, law in sorted(laws.items()):
        if not law["in_scope"]:
            continue
        for key in law["provision_order"]:
            if key.startswith("rd_"):
                continue
            prov = law["provisions"][key]
            if prov["status"] != "inForce":
                continue
            add_all(detect_figure_slips(law, key, prov))
            add_all(detect_stale_names(law, key, prov, existing_ref_to_inactive))
            add_all(detect_expired_deadlines(law, key, prov))
            add_all(detect_designation_gaps(law, key, prov))

    add_all(detect_definition_faults(laws))

    for f in faults:
        f.setdefault("source", SOURCE_BY_KIND.get(f["kind"], "text_pattern"))
    out_path = BUILD_DIR / "semantic_faults.json"
    out_path.write_text(json.dumps(faults, ensure_ascii=False, indent=2), encoding="utf-8")

    print(f"Total semantic/wording findings written to {out_path}: {len(faults)}")
    print("  By kind:", dict(Counter(f["kind"] for f in faults)))
    print("  By family:", dict(Counter(f["family"] for f in faults)))
    print("  By proved:", dict(Counter(f["proved"] for f in faults)))
    print("  By law:", dict(Counter(f["site_code"] for f in faults).most_common()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
