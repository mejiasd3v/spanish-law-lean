#!/usr/bin/env python3
"""Parse cached BOE XML files into structured JSON under build/parsed/.

Handles real BOE consolidated legislation quirks:
- Uses the latest <version> of each <bloque tipo="precepto">
- Expands collapsed repealed article ranges ("Artículos 48 - 50" -> a48..a50 as repealed)
- Normalizes canonical provision IDs from titles (a1, a14bis, da1, dt1, dd, df1, ...)
- Extracts Spanish subdivision trees (apartado `1.`, letra `a)`, ordinal `1.º`/`1.ª`)
- Captures amendment provenance (`id_norma`, `fecha_vigencia`) and Tribunal Constitucional notes
"""

from __future__ import annotations

import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

from corpus import BY_BOE_ID, PHASE1_LAWS

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "data" / "boe"
BUILD_DIR = ROOT / "build" / "parsed"

# Spanish ordinal words (1..60) for Disposiciones (adicionales, transitorias, derogatorias, finales)
ORDINAL_WORDS: dict[str, int] = {
    "unica": 0, "única": 0, "unico": 0, "único": 0,
    "primera": 1, "primero": 1, "uno": 1,
    "segunda": 2, "segundo": 2, "dos": 2,
    "tercera": 3, "tercero": 3, "tres": 3,
    "cuarta": 4, "cuarto": 4, "cuatro": 4,
    "quinta": 5, "quinto": 5, "cinco": 5,
    "sexta": 6, "sexto": 6, "seis": 6,
    "septima": 7, "séptima": 7, "septimo": 7, "séptimo": 7, "siete": 7,
    "octava": 8, "octavo": 8, "ocho": 8,
    "novena": 9, "noveno": 9, "nueve": 9,
    "decima": 10, "décima": 10, "decimo": 10, "décimo": 10, "diez": 10,
    "undecima": 11, "undécima": 11, "decimoprimera": 11, "décimo primera": 11, "decima primera": 11,
    "duodecima": 12, "duodécima": 12, "decimosegunda": 12, "décimo segunda": 12,
    "decimotercera": 13, "décimo tercera": 13, "decimotercero": 13,
    "decimocuarta": 14, "décimo cuarta": 14,
    "decimoquinta": 15, "décimo quinta": 15,
    "decimosexta": 16, "décimo sexta": 16,
    "decimoseptima": 17, "decimoséptima": 17, "décimo séptima": 17,
    "decimoctava": 18, "décimo octava": 18,
    "decimonovena": 19, "décimo novena": 19,
    "vigesima": 20, "vigésima": 20,
    "trigesima": 30, "trigésima": 30,
    "cuadragesima": 40, "cuadragésima": 40,
    "quincuagesima": 50, "quincuagésima": 50,
}

LATIN_SUFFIX_RE = (
    r"(?:quinquiesdecies|sexiesdecies|septiesdecies|octiesdecies|noniesdecies|"
    r"septendecies|quaterdecies|terdecies|quindecies|sexdecies|octodecies|novodecies|"
    r"quatervicies|novovicies|octovicies|duotricies|septvicies|tervicies|duovicies|"
    r"quinvicies|sexvicies|sexvivies|unvicies|untricies|tricies|"
    r"undecies|duodecies|quinquies|septies|vicies|sexies|octies|"
    r"nonies|decies|quater|quáter|cuarter|quinque|quinto|sexto|bis|ter)"
    r"(?:\s*(?:\d+|[a-zñ]\)?))?"
)

LATIN_ORDER = [
    "bis", "ter", "quater", "quinquies", "sexies", "septies", "octies", "nonies", "decies",
    "undecies", "duodecies", "terdecies", "quaterdecies", "quinquiesdecies", "sexiesdecies",
    "septiesdecies", "octiesdecies", "noniesdecies", "vicies",
]

ART_SINGLE_RE = re.compile(
    rf"^(?:Art[íi]culos?|Art\.?)\s+(\d+|único|unico)(?:\s+({LATIN_SUFFIX_RE}))?(?:\b|\))",
    re.IGNORECASE,
)
ART_WORD_RE = re.compile(
    rf"^(?:(?:Art[íi]culos?|Art\.?)\s+)+([a-záéíóúñ\s]+?)(?:\s+({LATIN_SUFFIX_RE}))?(?:[\.\s]*)$",
    re.IGNORECASE,
)
ART_RANGE_RE = re.compile(
    r"^(?:Art[íi]culos?|Art\.?)\s+(\d+)\s*(?:-|a|y)\s*(\d+)\b",
    re.IGNORECASE,
)
ART_LATIN_RANGE_RE = re.compile(
    rf"^(?:Art[íi]culos?|Art\.?)\s+(\d+)\s+({LATIN_SUFFIX_RE})\s*(?:-|a|y)\s*\1\s+({LATIN_SUFFIX_RE})\b",
    re.IGNORECASE,
)

# Spanish cardinal & ordinal words (1..999) used in LOPJ / LOTC ("Artículo cuarto", "Artículo cuatrocientos sesenta y ocho")
CARDINAL_UNITS = {
    "uno": 1, "un": 1, "primero": 1, "primera": 1,
    "dos": 2, "segundo": 2, "segunda": 2,
    "tres": 3, "tercero": 3, "tercera": 3,
    "cuatro": 4, "cuarto": 4, "cuarta": 4,
    "cinco": 5, "quinto": 5, "quinta": 5,
    "seis": 6, "sexto": 6, "sexta": 6,
    "siete": 7, "septimo": 7, "séptimo": 7, "septima": 7, "séptima": 7,
    "ocho": 8, "octavo": 8, "octava": 8,
    "nueve": 9, "noveno": 9, "novena": 9,
    "diez": 10, "decimo": 10, "décimo": 10,
    "once": 11, "doce": 12, "trece": 13, "catorce": 14, "quince": 15,
    "dieciseis": 16, "dieciséis": 16, "diecisiete": 17, "dieciocho": 18, "diecinueve": 19,
    "veinte": 20, "veintiuno": 21, "veintiun": 21, "veintiún": 21, "veintidos": 22, "veintidós": 22,
    "veintitres": 23, "veintitrés": 23, "veinticuatro": 24, "veinticinco": 25,
    "veintiseis": 26, "veintiséis": 26, "veintisiete": 27, "veintiocho": 28, "veintinueve": 29,
    "treinta": 30, "cuarenta": 40, "cincuenta": 50, "sesenta": 60,
    "setenta": 70, "ochenta": 80, "noventa": 90,
    "cien": 100, "ciento": 100, "doscientos": 200, "trescientos": 300,
    "cuatrocientos": 400, "quinientos": 500, "seiscientos": 600,
    "setecientos": 700, "ochocientos": 800, "novecientos": 900,
}


def parse_spanish_cardinal(text: str) -> int | None:
    """Parse Spanish cardinal words (1..999) like 'cuatrocientos sesenta y ocho' -> 468."""
    words = [w for w in text.strip().lower().split() if w != "y"]
    if not words:
        return None
    total = 0
    for w in words:
        if w not in CARDINAL_UNITS:
            return None
        total += CARDINAL_UNITS[w]
    return total if total > 0 else None
DISP_HEADING_RE = re.compile(
    r"^Disposiciones\s+(adicional|transitoria|derogatoria|final)(?:es|s)?\b", re.IGNORECASE
)
DISP_RE = re.compile(
    r"^Disposici[óo]n\s+(adicional|transitoria|derogatoria|final)(?:\s+(.*))?$",
    re.IGNORECASE,
)

# Subdivision line prefixes inside Spanish statutory text
APARTADO_RE = re.compile(r"^(\d+(?:\s*(?:bis|ter|quater|quinquies))?)\.\s+(.*)", re.IGNORECASE)
APARTADO_ONLY_RE = re.compile(r"^(\d+(?:\s*(?:bis|ter|quater|quinquies))?)\.\s*$", re.IGNORECASE)
COMPOUND_AP_ORD_RE = re.compile(
    r"^(\d+(?:\s*(?:bis|ter|quater|quinquies))?)\.\s*(\d+)\.?([ºª°])\.?(?:\s*(bis|ter|quater)\.?)?\s+(.*)",
    re.IGNORECASE,
)
WORD_APARTADO_MAP: dict[str, int] = {
    "Uno": 1, "Dos": 2, "Tres": 3, "Cuatro": 4, "Cinco": 5,
    "Seis": 6, "Siete": 7, "Ocho": 8, "Nueve": 9, "Diez": 10,
    "Once": 11, "Doce": 12, "Trece": 13, "Catorce": 14, "Quince": 15,
    "Dieciséis": 16, "Dieciseis": 16, "Diecisiete": 17, "Dieciocho": 18, "Diecinueve": 19,
    "Veinte": 20, "Veintiuno": 21, "Veintidós": 22, "Veintidos": 22,
    "Veintitrés": 23, "Veintitres": 23, "Veinticuatro": 24, "Veinticinco": 25,
}
WORD_APARTADO_RE = re.compile(
    r"^(" + "|".join(WORD_APARTADO_MAP.keys()) + r")(?:\s+(bis|ter|quater|quáter|quinquies))?\.(?:\s+(.*)|\s*$)"
)
COMPOUND_WORD_AP_NUM_RE = re.compile(
    r"^(" + "|".join(WORD_APARTADO_MAP.keys()) + r")\.(\d+)\.\s+(.*)"
)
UPPER_SEC_RE = re.compile(r"^([A-ZÑ])\)\s+(.*)")
LETRA_RE = re.compile(r"^([a-zñ])(?:\s*(bis|ter|quater))?\)\s+(?:(bis|ter|quater)\.?\s+)?(.*)", re.IGNORECASE)
# The BOE sometimes writes the masculine ordinal with a degree sign (`1.°`, Código Civil); treat it as `º`.
# "22.ºA) Las segundas ..." (IVA art. 20.Uno): an inline "A)" may follow the ordinal without a space.
ORDINAL_RE = re.compile(r"^(\d+)\.?([ºª°])\.?(?:\s*(bis|ter|quater)\.?)?(?:\s+|(?=[A-ZÑ]\)))(.*)", re.IGNORECASE)

INACTIVE_EXACT_RE = re.compile(
    r"^[\(\[\s]*(?:derogad[oa]s?|suprimid[oa]s?|sin\s+contenido|anulad[oa]s?|"
    r"dejad[oa]s?\s+sin\s+contenido|declarad[oa]s?\s+inconstitucional(?:es)?(?:\s+y\s+nul[oa]s?)?)"
    r"[\)\]\.\s]*$",
    re.IGNORECASE,
)


def parse_spanish_ordinal(text: str) -> tuple[int | None, str]:
    """Parse Spanish ordinal wording like 'vigésima cuarta bis' -> (24, 'bis')."""
    s = text.strip().lower().replace("décimo", "decimo")
    # Extract trailing latin suffix if any
    suffix = ""
    m_suf = re.search(rf"\b({LATIN_SUFFIX_RE})\b\s*$", s)
    if m_suf:
        suffix = re.sub(r"\s+", "", m_suf.group(1)).replace("á", "a")
        s = s[: m_suf.start()].strip()
    # Strip trailing punctuation or subtitles after period/colon/dash
    s = re.split(r"[\.:\-–—]", s)[0].strip()
    if not s:
        return 0, suffix
    if s.isdigit():
        return int(s), suffix
    m_num = re.match(r"^(\d+)\.?[ªº]?$", s)
    if m_num:
        return int(m_num.group(1)), suffix
    if s in ORDINAL_WORDS:
        return ORDINAL_WORDS[s], suffix
    # Compound ordinals: "vigésima primera", "trigésimo segunda", "quincuagésima sexta"
    parts = s.split()
    if len(parts) == 2 and parts[0] in ORDINAL_WORDS and parts[1] in ORDINAL_WORDS:
        tens, ones = ORDINAL_WORDS[parts[0]], ORDINAL_WORDS[parts[1]]
        if tens in (10, 20, 30, 40, 50) and 1 <= ones <= 9:
            return tens + ones, suffix
    # Single-word compounds like "vigesimoprimera"
    for tens_word, tens_val in [
        ("vigesimo", 20), ("vigésimo", 20), ("vigesima", 20), ("vigésima", 20),
        ("trigesimo", 30), ("trigésimo", 30), ("trigesima", 30), ("trigésima", 30),
        ("cuadragesimo", 40), ("cuadragésimo", 40),
        ("quincuagesimo", 50), ("quincuagésimo", 50),
    ]:
        if s.startswith(tens_word):
            rest = s[len(tens_word):].strip()
            if rest in ORDINAL_WORDS:
                return tens_val + ORDINAL_WORDS[rest], suffix
    return None, suffix


def classify_inactive_text(body: str) -> str | None:
    """Return inactive status if the provision's entire body is an inactive stub."""
    b = re.sub(r"\s+", " ", body).strip()
    if not b:
        return None
    if INACTIVE_EXACT_RE.match(b):
        low = b.lower()
        if "inconstitucional" in low or "anulad" in low:
            return "annulledTC"
        if "suprimid" in low or "sin contenido" in low:
            return "suppressed"
        return "repealed"
    return None


def parse_subdivisions(paragraphs: list[str], whole_status: str) -> tuple[list[dict], list[dict]]:
    """Extract Spanish subdivisions from body paragraphs of a single provision.

    Uses a nesting stack across word-apartados (`Uno.`), top-level uppercase (`A)`),
    apartados (`1.`), nested uppercase (`A)`), ordinals (`1.º`), and letras (`a)`),
    handling interleaved Spanish statutory trees like `Uno. -> 2.º -> a)..d) -> 3.º`
    (IVA art. 20) and `6. -> b) -> 2.º -> a)` (LGT art. 203).
    """
    subs: list[dict] = []
    cleaned = [re.sub(r"\s+", " ", raw).strip() for raw in paragraphs]

    # Detect whether this provision mixes capitalized word-apartados (`Uno.`, `Dos.`)
    # with numbered apartados (`1.`, `2.`); if so, word-apartados act as outer sections
    # (`Uno/1`, `Dos/1`) rather than colliding with `1`, `2`.
    has_word_ap = any(WORD_APARTADO_RE.match(ln) or COMPOUND_WORD_AP_NUM_RE.match(ln) for ln in cleaned if ln)
    has_num_ap = any(
        (APARTADO_RE.match(ln) or APARTADO_ONLY_RE.match(ln) or COMPOUND_AP_ORD_RE.match(ln))
        and not ORDINAL_RE.match(ln)
        for ln in cleaned if ln
    )
    mixed_word_and_num = has_word_ap and has_num_ap

    # Stack entries: (kind, full_path, order_key)
    # kind in {"word_upper", "upper", "apartado", "sub_upper", "ordinal", "letra"}
    stack: list[tuple[str, str, int | str]] = []

    def parent_prefix() -> str:
        return stack[-1][1] if stack else ""

    def emit(kind: str, tag: str, order_key: int | str, line: str, rest: str, idx: int) -> None:
        pfx = parent_prefix()
        path = f"{pfx}/{tag}" if pfx else tag
        stack.append((kind, path, order_key))
        st = classify_inactive_text(rest) or whole_status
        subs.append({"path": path, "status": st, "text": line, "line_idx": idx})

    prev_line = last_line = ""  # previous non-empty paragraph, to detect list lead-ins ending with ":"
    prev_idx = last_idx = -1

    def push_apartado(raw_num: str, num_val: int, line: str, rest: str, idx: int) -> None:
        # A numbered list introduced by a ":" lead-in inside a letter or apartado is nested under it
        # (LRJSP art. 84.1.a) "se clasifican en: 1. ... 2. ... 3. ..."; RIVA art. 13.4 "los siguientes extremos: 1. ...").
        # It continues while the numbers are consecutive.
        if stack and stack[-1][0] == "nested_ap" and num_val == int(stack[-1][2]) + 1:
            stack.pop()
            emit("nested_ap", raw_num, num_val, line, rest, idx)
            return
        while stack and stack[-1][0] == "nested_ap":
            stack.pop()
        # Lead-in is the current item's own line ("a) ... se clasifican en:"), or an unnumbered continuation
        # paragraph of a letter/ordinal. An unnumbered lead-in after an apartado usually starts a new list
        # at the same level (LECrim art. 175 "La cédula del emplazamiento contendrá ...:"), so it does not nest.
        own_line = bool(subs) and subs[-1]["line_idx"] == prev_idx
        if (
            num_val == 1
            and prev_line.rstrip().endswith(":")
            and stack
            and stack[0][0] != "letra"
            and (
                (own_line and stack[-1][0] in ("letra", "apartado", "ordinal", "sub_upper"))
                or stack[-1][0] in ("letra", "ordinal", "sub_upper")
            )
        ):
            emit("nested_ap", raw_num, num_val, line, rest, idx)
            return
        # If a top-level lettered heading (`a) Se consideran faltas muy graves:`) preceded any apartado,
        # nest numbered items underneath that letter (`a/1`, `a/2`, like LOPJ art. 536).
        if stack and stack[0][0] == "letra":
            while len(stack) > 1:
                stack.pop()
            emit("apartado", raw_num, num_val, line, rest, idx)
            return
        while stack and stack[-1][0] not in ("word_upper", "upper"):
            stack.pop()
        emit("apartado", raw_num, num_val, line, rest, idx)

    def push_sub_upper(ch: str, line: str, rest: str, idx: int) -> None:
        if any(k in ("apartado", "ordinal") for k, _, _ in stack) and not any(k == "upper" for k, _, _ in stack):
            # Look for a peer sub_upper on the stack with smaller letter (e.g. A < B)
            match_i = None
            for i in range(len(stack) - 1, -1, -1):
                if stack[i][0] == "sub_upper" and str(stack[i][2]) < ch:
                    match_i = i
                    break
            if match_i is not None:
                del stack[match_i:]
            elif stack and stack[-1][0] == "sub_upper":
                stack.pop()
            elif ch == "A":
                while stack and stack[-1][0] == "letra":
                    stack.pop()
            emit("sub_upper", ch, ch, line, rest, idx)
        else:
            stack.clear()
            emit("upper", ch, ch, line, rest, idx)

    def push_ordinal(num_val: int, tag: str, line: str, rest: str, idx: int) -> None:
        # Prefer the consecutive predecessor (22.º for 23.º) over a nearer, deeper ordinal list
        # (IVA art. 20.Uno.22.º.B) has its own 1.º, 2.º before 23.º follows).
        for i in range(len(stack) - 1, -1, -1):
            if stack[i][0] == "ordinal" and int(stack[i][2]) == num_val - 1:
                del stack[i:]
                emit("ordinal", tag, num_val, line, rest, idx)
                return
        match_i = None
        for i in range(len(stack) - 1, -1, -1):
            if stack[i][0] == "ordinal" and (
                int(stack[i][2]) < num_val or (int(stack[i][2]) == num_val and stack[i][1].split("/")[-1] != tag)
            ):
                match_i = i
                break
        if match_i is not None:
            del stack[match_i:]
        elif stack and stack[-1][0] == "ordinal":
            stack.pop()
        elif num_val > 1:
            # Look for any ordinal on the stack (even >= num_val) to stay at ordinal level
            for i in range(len(stack) - 1, -1, -1):
                if stack[i][0] == "ordinal":
                    del stack[i:]
                    break
        emit("ordinal", tag, num_val, line, rest, idx)

    def push_letra(ch: str, tag: str, line: str, rest: str, idx: int) -> None:
        if ch == "a" and stack and stack[-1][0] != "letra":
            # Starting a new lettered list under an apartado / ordinal / sub_upper
            emit("letra", tag, ch, line, rest, idx)
            return
        match_i = None
        for i in range(len(stack) - 1, -1, -1):
            if stack[i][0] == "letra" and (
                str(stack[i][2]) < ch or (str(stack[i][2]) == ch and stack[i][1].split("/")[-1] != tag)
            ):
                match_i = i
                break
        if match_i is not None:
            del stack[match_i:]
        elif stack and stack[-1][0] == "letra":
            stack.pop()
        emit("letra", tag, ch, line, rest, idx)

    for idx, line in enumerate(cleaned):
        if not line:
            continue
        prev_line, last_line = last_line, line
        prev_idx, last_idx = last_idx, idx

        # 0. Compound word-apartado + numeric (`Dos.1. ...`)
        m_cwn = COMPOUND_WORD_AP_NUM_RE.match(line)
        if m_cwn:
            word, sub_num, rest = m_cwn.group(1), m_cwn.group(2), m_cwn.group(3)
            w_val = WORD_APARTADO_MAP[word]
            stack.clear()
            emit("word_upper", word, w_val, line, rest, idx)
            push_apartado(sub_num, int(sub_num), line, rest, idx)
            continue

        # 0b. Compound numeric apartado + ordinal (`2. 1.º ...`, `4.1.º ...`)
        m_cao = COMPOUND_AP_ORD_RE.match(line)
        if m_cao:
            raw_ap = re.sub(r"\s+", "", m_cao.group(1)).lower()
            lead_ap = re.match(r"^(\d+)", raw_ap)
            if lead_ap and int(lead_ap.group(1)) <= 100:
                ord_num, ord_sym, ord_suf, rest = (
                    int(m_cao.group(2)), m_cao.group(3).replace("°", "º"), (m_cao.group(4) or "").lower(), m_cao.group(5)
                )
                push_apartado(raw_ap, int(lead_ap.group(1)), line, rest, idx)
                push_ordinal(ord_num, f"{ord_num}{ord_sym}{ord_suf}", line, rest, idx)
                m_up_inline = UPPER_SEC_RE.match(rest)
                if m_up_inline:
                    push_sub_upper(m_up_inline.group(1), line, m_up_inline.group(2), idx)
                continue

        # 1. Uppercase section letter (`A) ...`, `B) ...`)
        m_up = UPPER_SEC_RE.match(line)
        if m_up:
            push_sub_upper(m_up.group(1), line, m_up.group(2), idx)
            continue

        # 2. Ordinal (`1.º`, `1.ª`, `5.º bis.`), possibly followed inline by `A) ...` (e.g. IVA art. 70: `5.º A)`)
        m_ord = ORDINAL_RE.match(line)
        if m_ord:
            num, sym, suf, rest = m_ord.group(1), m_ord.group(2).replace("°", "º"), (m_ord.group(3) or "").lower(), m_ord.group(4)
            push_ordinal(int(num), f"{num}{sym}{suf}", line, rest, idx)
            m_up_inline = UPPER_SEC_RE.match(rest)
            if m_up_inline:
                push_sub_upper(m_up_inline.group(1), line, m_up_inline.group(2), idx)
            continue

        # 3. Capitalized Spanish word-apartado (`Uno. ...`, `Dos. ...`)
        m_wap = WORD_APARTADO_RE.match(line)
        if m_wap:
            word = m_wap.group(1)
            w_num = WORD_APARTADO_MAP[word]
            w_suf = (m_wap.group(2) or "").lower().replace("á", "a")
            rest = m_wap.group(3) or ""
            if mixed_word_and_num:
                stack.clear()
                tag = f"{word}{w_suf}"
                emit("word_upper", tag, w_num, line, rest, idx)
            else:
                push_apartado(f"{w_num}{w_suf}", w_num, line, rest, idx)
            continue

        # 4. Numbered apartado (`1. ...`, `2 bis. ...`)
        m_ap = APARTADO_RE.match(line) or APARTADO_ONLY_RE.match(line)
        if m_ap:
            raw_num = re.sub(r"\s+", "", m_ap.group(1)).lower()
            rest = m_ap.group(2) if m_ap.lastindex and m_ap.lastindex >= 2 else ""
            leading_digits = re.match(r"^(\d+)", raw_num)
            if leading_digits and int(leading_digits.group(1)) <= 100:
                push_apartado(raw_num, int(leading_digits.group(1)), line, rest, idx)
                continue

        # 5. Lettered subdivision (`a) ...`, `b) bis ...`, `b bis) ...`)
        m_let = LETRA_RE.match(line)
        if m_let:
            ch = m_let.group(1)
            nxt = next((ln for ln in cleaned[idx + 1 :] if ln), "")
            if ch.lower() == "i" and not m_let.group(2) and re.match(r"^ii\)", nxt, re.IGNORECASE):
                continue  # roman list "i) ... ii) ..." (LCSP art. 336.1.b), not the letter i)
            suf = (m_let.group(2) or m_let.group(3) or "").lower()
            rest = m_let.group(4)
            push_letra(ch, f"{ch}{suf}", line, rest, idx)
            continue

    return subs, []


def normalize_latin_suffix(suf: str) -> str:
    s = re.sub(r"[\s\)]+", "", suf).lower().replace("á", "a")
    if s == "sexvivies":
        return "sexvicies"
    return s


def canonical_keys_for_bloque(
    boe_bloque_id: str, titulo: str, whole_status: str, heading: str = ""
) -> list[tuple[str, str]]:
    """Map a BOE <bloque> to one or more (canonical_key, display_title) pairs.

    Expands repealed article ranges like 'Artículos 48 - 50' into [('a48', 'Artículo 48'), ...].
    `heading` is the title of the closest preceding `encabezado` block. Under a heading like
    'DISPOSICIONES TRANSITORIAS', a bare ordinal title ('Primera') becomes 'Disposición transitoria Primera'.
    """
    t = re.sub(r"\s+", " ", titulo).strip()
    m_head = DISP_HEADING_RE.match(heading.strip())
    if m_head and t and not re.match(r"^(?:Art|Disposici)", t, re.IGNORECASE) and parse_spanish_ordinal(t)[0]:
        t = f"Disposición {m_head.group(1).lower()} {t}"

    # Check Latin-suffix range first ("Artículos 163 bis a 163 quáter")
    m_lrng = ART_LATIN_RANGE_RE.match(t)
    if m_lrng:
        num = m_lrng.group(1)
        s1 = normalize_latin_suffix(m_lrng.group(2))
        s2 = normalize_latin_suffix(m_lrng.group(3))
        if s1 in LATIN_ORDER and s2 in LATIN_ORDER:
            i1, i2 = LATIN_ORDER.index(s1), LATIN_ORDER.index(s2)
            if i1 <= i2:
                return [(f"a{num}{s}", f"Artículo {num} {s}") for s in LATIN_ORDER[i1 : i2 + 1]]

    # Check numeric range ("Artículos 48 - 50")
    m_rng = ART_RANGE_RE.match(t)
    if m_rng:
        start, end = int(m_rng.group(1)), int(m_rng.group(2))
        if 0 < start <= end and (end - start) <= 200:
            return [(f"a{n}", f"Artículo {n}") for n in range(start, end + 1)]

    # Single article ("Artículo 14 bis", "Art 20", "Artículos 801", "Artículo 283 bis a)", "Artículo 163 duotricies")
    m_art = ART_SINGLE_RE.match(t)
    if m_art:
        num = m_art.group(1).lower()
        suf = normalize_latin_suffix(m_art.group(2) or "")
        if num in ("único", "unico"):
            return [("aunico", t)]
        return [(f"a{num}{suf}", t)]

    # Single article with written-out Spanish number ("Artículo cuatrocientos sesenta y ocho", "Artículo sesenta y uno bis")
    m_aw = ART_WORD_RE.match(t)
    if m_aw:
        words_part = m_aw.group(1).strip()
        suf = m_aw.group(2) or ""
        # Check if last word of words_part is a latin suffix when m_aw.group(2) didn't catch it
        if not suf:
            m_tail = re.search(rf"\s+({LATIN_SUFFIX_RE})$", words_part, re.IGNORECASE)
            if m_tail:
                suf = m_tail.group(1)
                words_part = words_part[: m_tail.start()].strip()
        val = parse_spanish_cardinal(words_part)
        if val is not None:
            suf = normalize_latin_suffix(suf)
            return [(f"a{val}{suf}", t)]

    # Disposición adicional / transitoria / derogatoria / final
    m_disp = DISP_RE.match(t)
    if m_disp:
        kind = m_disp.group(1).lower()
        rest = (m_disp.group(2) or "").strip()
        prefix = {
            "adicional": "da",
            "transitoria": "dt",
            "derogatoria": "dd",
            "final": "df",
        }[kind]
        ord_num, suf = parse_spanish_ordinal(rest)
        if ord_num == 0:
            return [(f"{prefix}unica{suf}" if suf else prefix, t)]
        if ord_num is not None:
            return [(f"{prefix}{ord_num}{suf}", t)]

    # Fallback: clean BOE block id
    clean = re.sub(r"[^a-zA-Z0-9_]", "_", boe_bloque_id.strip().lower())
    return [(clean or "unknown", t or boe_bloque_id)]


def parse_law(boe_id: str) -> dict:
    law_dir = DATA_DIR / boe_id
    meta_root = ET.parse(law_dir / "metadatos.xml").getroot()
    anal_root = ET.parse(law_dir / "analisis.xml").getroot()
    text_root = ET.parse(law_dir / "texto.xml").getroot()

    m = meta_root.find(".//metadatos")
    title = m.findtext("titulo", "").strip()
    rango = m.findtext("rango", "").strip()
    fecha_pub = m.findtext("fecha_publicacion", "").strip()
    fecha_vig = m.findtext("fecha_vigencia", "").strip()
    derog_flag = m.findtext("estatus_derogacion", "N").strip()
    anul_flag = m.findtext("estatus_anulacion", "N").strip()
    vig_agot = m.findtext("vigencia_agotada", "N").strip()
    url_eli = m.findtext("url_eli", "").strip()
    fecha_act = m.findtext("fecha_actualizacion", "").strip()

    law_status = "inForce"
    if derog_flag == "S":
        law_status = "repealed"
    elif anul_flag == "S":
        law_status = "annulledTC"
    elif vig_agot == "S":
        law_status = "expired"

    # Extract TC rulings & official posterior notes from analisis.xml
    tc_rulings: list[dict] = []
    posteriores: list[dict] = []
    # Norms the BOE records as related to this law: `anterior` = earlier norms it cites or changes,
    # `posterior` = later norms that change it. Used to give out-of-corpus citations a BOE id
    # in results/external_citations.json.
    related_norms = sorted(
        {
            (direction, (a.findtext("id_norma") or "").strip(), re.sub(r"\s+", " ", a.findtext("texto") or "").strip())
            for direction in ("anterior", "posterior")
            for a in anal_root.findall(f".//{direction}")
            if (a.findtext("id_norma") or "").strip()
        }
    )
    for post in anal_root.findall(".//posterior"):
        rel = (post.findtext("relacion") or "").strip()
        ref_id = (post.findtext("id_norma") or "").strip()
        txt = (post.findtext("texto") or "").strip()
        posteriores.append({"id_norma": ref_id, "relacion": rel, "texto": txt})
        if rel == "SE DECLARA" and ("inconstitucional" in txt.lower() or "nulo" in txt.lower() or "nulidad" in txt.lower()):
            if "desestimación" not in txt.lower() and "inadmisión" not in txt.lower():
                tc_rulings.append({"id_norma": ref_id, "texto": txt})

    # Parse every <bloque tipo="precepto">
    # Detect whether this XML is a Real Decreto / RDL promulgating a Code, Texto Refundido, or Reglamento
    # (where early blocks like `Artículo único` + RD disposiciones, or an earlier `Artículo 1`..`Artículo 6`,
    # precede the main statute's `Artículo 1`).
    all_preceptos: list[ET.Element] = []
    heading_of: dict[int, str] = {}
    last_heading = ""
    for b in text_root.findall(".//bloque"):
        tipo = b.attrib.get("tipo", "").lower()
        if tipo in ("encabezado", "cabecera"):
            last_heading = b.attrib.get("titulo", "")
        elif tipo == "precepto":
            heading_of[len(all_preceptos)] = last_heading
            all_preceptos.append(b)
    exact_a1_positions = [
        idx for idx, b in enumerate(all_preceptos[:25])
        if re.match(r"^Art[íi]culo\s+1(?:\s*\.?\s*)$", b.attrib.get("titulo", "").strip(), re.IGNORECASE)
        and not b.attrib.get("fecha_caducidad")
    ]
    starts_with_aunico = bool(
        all_preceptos
        and re.match(r"^Art[íi]culo\s+[úu]nico(?:\s*\.?\s*)$", all_preceptos[0].attrib.get("titulo", "").strip(), re.IGNORECASE)
    )
    if starts_with_aunico and exact_a1_positions and exact_a1_positions[0] > 0:
        main_code_start = exact_a1_positions[0]
    elif len(exact_a1_positions) >= 2:
        main_code_start = exact_a1_positions[1]
    else:
        main_code_start = 0

    provisions: dict[str, dict] = {}
    provision_order: list[str] = []
    duplicate_block_keys: list[dict] = []
    # Blocks the parser drops without a trace in the generated Lean (reported in results/summary.json)
    parse_stats = {
        "precepto_blocks": len(all_preceptos),
        "blocks_without_version": 0,
        "superseded_blocks_skipped": 0,
        "inactive_duplicate_blocks_skipped": 0,
    }

    for b_idx, b in enumerate(all_preceptos):
        bid = b.attrib.get("id", "")
        btit = b.attrib.get("titulo", "")
        caducidad = b.attrib.get("fecha_caducidad", "").strip()
        vers = b.findall("version")
        if not vers:
            parse_stats["blocks_without_version"] += 1
            continue
        latest = vers[-1]
        intro_norm = latest.attrib.get("id_norma", boe_id)
        intro_vig = latest.attrib.get("fecha_vigencia", "")

        # Collect non-footnote paragraphs (direct <p> children of <version>, skipping <blockquote> notes)
        all_ps: list[tuple[str, str]] = []
        for child in latest:
            if child.tag == "p":
                pcls = child.attrib.get("class", "")
                ptxt = re.sub(r"\s+", " ", "".join(child.itertext())).strip()
                if ptxt:
                    all_ps.append((pcls, ptxt))

        # Heading vs body paragraphs
        body_ps: list[str] = []
        heading = btit
        for pcls, ptxt in all_ps:
            if pcls == "articulo" and not body_ps:
                heading = ptxt
                continue
            body_ps.append(ptxt)

        # Footnotes inside <blockquote>
        notes = [
            re.sub(r"\s+", " ", "".join(p.itertext())).strip()
            for p in latest.findall(".//blockquote//p")
            if "".join(p.itertext()).strip()
        ]

        body_joined = " ".join(body_ps).strip()
        inact = classify_inactive_text(body_joined)
        if law_status != "inForce":
            prov_status = law_status
        elif caducidad:
            prov_status = "repealed"
        elif inact is not None:
            prov_status = inact
        else:
            prov_status = "inForce"

        subs, _ = parse_subdivisions(body_ps, prov_status)

        keys = canonical_keys_for_bloque(bid, btit or heading, prov_status, heading_of.get(b_idx, ""))
        if b_idx < main_code_start:
            keys = [(f"rd_{k}", f"[RD aprobatorio] {t}") for k, t in keys]

        for key, disp_title in keys:
            # Skip historical superseded blocks (`fecha_caducidad`) if the current block is already recorded
            if caducidad and key in provisions:
                parse_stats["superseded_blocks_skipped"] += 1
                continue
            final_key = key
            if final_key in provisions:
                prev = provisions[final_key]
                # If a live single article re-enacts an article previously covered by an expanded repealed range, overwrite it
                if len(keys) == 1 and prov_status == "inForce" and prev.get("from_range") and prev["status"] != "inForce":
                    provisions[final_key] = {
                        "key": final_key,
                        "id": f"{boe_id}/{final_key}",
                        "boe_bloque_id": bid,
                        "title": disp_title,
                        "heading": heading,
                        "status": prov_status,
                        "introduced_by": intro_norm,
                        "fecha_vigencia": intro_vig,
                        "paragraphs": body_ps,
                        "subs": subs,
                        "notes": notes,
                        "from_range": False,
                    }
                    continue
                if prev["status"] != "inForce" and prov_status != "inForce":
                    parse_stats["inactive_duplicate_blocks_skipped"] += 1
                    continue
                duplicate_block_keys.append({
                    "key": key,
                    "first_bloque": prev["boe_bloque_id"],
                    "second_bloque": bid,
                    "title": disp_title,
                })
                n = 2
                while f"{key}_dup{n}" in provisions:
                    n += 1
                final_key = f"{key}_dup{n}"

            provisions[final_key] = {
                "key": final_key,
                "id": f"{boe_id}/{final_key}",
                "boe_bloque_id": bid,
                "title": disp_title,
                "heading": heading,
                "status": prov_status,
                "introduced_by": intro_norm,
                "fecha_vigencia": intro_vig,
                "paragraphs": body_ps if len(keys) == 1 else [body_joined],
                "subs": subs if len(keys) == 1 else [],
                "notes": notes,
                "from_range": len(keys) > 1,
            }
            provision_order.append(final_key)

    spec = BY_BOE_ID.get(boe_id)
    return {
        "boe_id": boe_id,
        "code": spec.code if spec else boe_id.replace("-", "_"),
        "module": spec.module if spec else f"Laws.{boe_id.replace('-', '_')}",
        "in_scope": spec.in_scope if spec else (law_status == "inForce"),
        "title": title,
        "rango": rango,
        "fecha_publicacion": fecha_pub,
        "fecha_vigencia": fecha_vig,
        "url_eli": url_eli,
        "fecha_actualizacion": fecha_act,
        "status": law_status,
        "tc_rulings": tc_rulings,
        "related_norms": [{"direction": d, "id_norma": i, "texto": t} for d, i, t in related_norms],
        "duplicate_block_keys": duplicate_block_keys,
        "parse_stats": parse_stats,
        "provision_order": provision_order,
        "provisions": provisions,
    }


def main() -> int:
    BUILD_DIR.mkdir(parents=True, exist_ok=True)
    ids = sys.argv[1:] if len(sys.argv) > 1 else [law.boe_id for law in PHASE1_LAWS]
    total_provs = 0
    total_subs = 0
    for bid in ids:
        parsed = parse_law(bid)
        out = BUILD_DIR / f"{bid}.json"
        out.write_text(json.dumps(parsed, ensure_ascii=False, indent=2), encoding="utf-8")
        n_prov = len(parsed["provisions"])
        n_live = sum(1 for p in parsed["provisions"].values() if p["status"] == "inForce")
        n_subs = sum(len(p["subs"]) for p in parsed["provisions"].values())
        total_provs += n_prov
        total_subs += n_subs
        print(
            f"{parsed['code']:11s} ({bid}): {n_prov:4d} provisions ({n_live:4d} live, "
            f"{n_prov - n_live:3d} inactive), {n_subs:5d} subs, {len(parsed['tc_rulings']):2d} TC nullings, "
            f"{len(parsed['duplicate_block_keys'])} dup-keys"
        )
    print(f"\nTotal: {total_provs} provisions, {total_subs} subdivisions parsed into {BUILD_DIR}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
