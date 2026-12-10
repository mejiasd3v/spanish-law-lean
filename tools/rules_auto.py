"""Deterministic keyword classifier for uncurated provisions (`"uncurated": "auto"` in
`rules/<CODE>.json`). Tuned on the Constitución Española. Its output is labelled
`basis := .auto` in Lean: it is a heuristic reading, not a legal analysis.
"""

from __future__ import annotations

import re

from rules_lib import sub_index_map

CE_ART_REF_RE = re.compile(
    r"\bart[íi]culos?\s+(\d{1,3})"
    r"(?:(?:,\s*apartados?\s+(\d{1,2})(?:\s+y\s+(\d{1,2}))?)|(?:\s*,\s*(\d{1,2})\s*,\s*([a-z])\))|(?:\.(\d{1,2})(?:\.([a-z]))?))?",
    re.IGNORECASE,
)

CE_APARTADO_ART_RE = re.compile(
    r"\bapartados?\s+(\d{1,2})(?:\s+y\s+(\d{1,2}))?\s+del\s+art[íi]culo\s+(\d{1,3})\b",
    re.IGNORECASE,
)

CE_ART_PAIR_RE = re.compile(
    r"\bart[íi]culos\s+(\d{1,3})\s+y\s+(\d{1,3})\b",
    re.IGNORECASE,
)


def extract_ce_refs(ce: dict, self_key: str, text: str) -> list[tuple[str, str]]:
    """Extract verified intra-CE (key, sub_path) references from a CE paragraph."""
    provs = ce["provisions"]
    found: list[tuple[str, str]] = []
    seen: set[tuple[str, str]] = set()

    def add(k: str, p: str = "") -> None:
        if k not in provs or (k == self_key and p == ""):
            return
        if p and p not in sub_index_map(provs[k]):
            p = ""
        pair = (k, p)
        if pair not in seen:
            seen.add(pair)
            found.append(pair)

    for m in CE_APARTADO_ART_RE.finditer(text):
        ak = f"a{m.group(3)}"
        add(ak, m.group(1))
        if m.group(2):
            add(ak, m.group(2))

    for m in CE_ART_PAIR_RE.finditer(text):
        add(f"a{m.group(1)}", "")
        add(f"a{m.group(2)}", "")

    for m in CE_ART_REF_RE.finditer(text):
        ak = f"a{m.group(1)}"
        if m.group(4) and m.group(5):
            add(ak, f"{m.group(4)}/{m.group(5).lower()}")
        elif m.group(6) and m.group(7):
            add(ak, f"{m.group(6)}/{m.group(7).lower()}")
        elif m.group(2):
            add(ak, m.group(2))
            if m.group(3):
                add(ak, m.group(3))
        elif m.group(6):
            add(ak, m.group(6))
        else:
            # Skip if already added with specific subdivision for this article
            if not any(k == ak for k, _ in found):
                add(ak, "")

    return found


WHO_PATTERNS: list[tuple[re.Pattern, str]] = [
    (re.compile(r"\bEl\s+Rey\b"), "El Rey"),
    (re.compile(r"\bLa\s+Corona\b"), "La Corona"),
    (re.compile(r"\bLas\s+Cortes\s+Generales\b"), "Las Cortes Generales"),
    (re.compile(r"\bEl\s+Congreso(?:\s+de\s+los\s+Diputados)?\b"), "El Congreso de los Diputados"),
    (re.compile(r"\bEl\s+Senado\b"), "El Senado"),
    (re.compile(r"\bLas\s+C[áa]maras\b"), "Las Cámaras"),
    (re.compile(r"\bEl\s+Gobierno\b"), "El Gobierno"),
    (re.compile(r"\bEl\s+Presidente\s+del\s+Gobierno\b"), "El Presidente del Gobierno"),
    (re.compile(r"\bEl\s+Tribunal\s+Constitucional\b"), "El Tribunal Constitucional"),
    (re.compile(r"\bEl\s+Tribunal\s+Supremo\b"), "El Tribunal Supremo"),
    (re.compile(r"\bEl\s+Tribunal\s+de\s+Cuentas\b"), "El Tribunal de Cuentas"),
    (re.compile(r"\bEl\s+Consejo\s+General\s+del\s+Poder\s+Judicial\b"), "El Consejo General del Poder Judicial"),
    (re.compile(r"\bEl\s+Ministerio\s+Fiscal\b"), "El Ministerio Fiscal"),
    (re.compile(r"\bEl\s+Defensor\s+del\s+Pueblo\b"), "El Defensor del Pueblo"),
    (re.compile(r"\bEl\s+Consejo\s+de\s+Estado\b"), "El Consejo de Estado"),
    (re.compile(r"\bLas\s+Comunidades\s+Aut[óo]nomas\b"), "Las Comunidades Autónomas"),
    (re.compile(r"\bLos\s+Estatutos(?:\s+de\s+Autonom[íi]a)?\b"), "Los Estatutos de Autonomía"),
    (re.compile(r"\bLos\s+poderes\s+p[úu]blicos\b", re.I), "Los poderes públicos"),
    (re.compile(r"\bLa\s+Administraci[óo]n(?:\s+P[úu]blica)?\b"), "La Administración Pública"),
    (re.compile(r"\bLos\s+Jueces\s+y\s+Magistrados\b", re.I), "Los Jueces y Magistrados"),
    (re.compile(r"\bTodos\s+los\s+espa[ñn]oles\b", re.I), "Todos los españoles"),
    (re.compile(r"\bLos\s+ciudadanos\b", re.I), "Los ciudadanos"),
    (re.compile(r"\bLos\s+extranjeros\b", re.I), "Los extranjeros"),
    (re.compile(r"\bTodas\s+las\s+personas\b|\bToda\s+persona\b", re.I), "Todas las personas"),
    (re.compile(r"\bEl\s+Estado\b"), "El Estado"),
    (re.compile(r"\bUna\s+ley\s+org[áa]nica\b|\bLa\s+ley\s+org[áa]nica\b", re.I), "Cortes Generales (ley orgánica)"),
    (re.compile(r"\bLa\s+ley\b|\bPor\s+ley\b", re.I), "El legislador (la ley)"),
]

WHEN_RE = re.compile(
    r"\b((?:en\s+el\s+plazo(?:\s+m[áa]ximo)?\s+de|dentro\s+de\s+los?|durante\s+un\s+plazo\s+de|"
    r"cada|m[áa]ximo\s+de|al\s+menos\s+con)\s+[^,\.;:]{3,45}?(?:horas?|d[íi]as?|meses|a[ñn]os?))\b",
    re.IGNORECASE,
)

AMT_RE = re.compile(
    r"\b((?:mayor[íi]a\s+(?:absoluta|simple|de\s+tres\s+quintos|de\s+dos\s+tercios))|"
    r"(?:tres\s+quintos|dos\s+tercios|una\s+d[ée]cima\s+parte|un\s+mínimo\s+de\s+\d+\s+y\s+un\s+m[áa]ximo\s+de\s+\d+\s+\w+)|"
    r"(?:cuatro\s+Senadores|doce\s+miembros|veinte\s+miembros))\b",
    re.IGNORECASE,
)

EXC_RE = re.compile(r"\b((?:salvo|excepto|sin\s+perjuicio\s+de)\s+[^;\.]{4,90})", re.IGNORECASE)
COND_RE = re.compile(r"\b((?:cuando|siempre\s+que|en\s+caso\s+de|previa\s+autorizaci[óo]n)\s+[^,\.;]{4,80})", re.IGNORECASE)


def classify_nkind(key: str, text: str) -> str:
    low = text.lower()
    if key == "dd":
        return "effect"
    if key == "df":
        return "effect"
    if re.search(r"\b(?:quedan?\s+prohibid[oa]s?|se\s+proh[íi]ben?|no\s+podr[áa]n?\s+|en\s+ning[úu]n\s+caso\s+podr[áa]|nadie\s+podr[áa]|queda\s+abolid[oa])\b", low):
        return "prohibition"
    if re.search(r"\b(?:tienen?\s+derecho|se\s+reconoce(?:n)?\s+(?:el\s+derecho|y\s+protegen?\s+los\s+derechos|la\s+libertad)|es\s+inviolable|se\s+garantiza\s+el\s+derecho|se\s+garantiza\s+la\s+libertad|son\s+libres)\b", low):
        return "right"
    if re.search(r"\b(?:competencia\s+exclusiva|podr[áa]n\s+asumir\s+competencias|corresponde\s+al\s+estado|corresponde\s+a\s+las\s+cortes)\b", low):
        return "competence"
    if re.search(r"\b(?:est[áa]n?\s+exent[oa]s?|inviolabilidad|inmunidad|no\s+estar[áa]\s+obligad[oa])\b", low):
        return "exemption"
    if re.search(r"\b(?:corresponde\s+al\s+rey|corresponde\s+al\s+gobierno|corresponde\s+a\s+la|ejerce\s+la\s+potestad|es\s+competente\s+para\s+conocer|podr[áa]\s+disolver|podr[áa]\s+plantear|podr[áa]\s+dictar|sancionar\s+y\s+promulgar)\b", low):
        return "power"
    if re.search(r"\b(?:deber[áa]n?|habr[áa]n?\s+de|est[áa]n?\s+obligad[oa]s?|tienen\s+el\s+deber|garantizar[áa]n?|velar[áa]n?|proteger[áa]n?|promover[áa]n?|mantendr[áa]n?|asegurar[áa]n?|fomentar[áa]n?)\b", low):
        return "duty"
    if re.search(r"\b(?:podr[áa]n?\s+|se\s+autoriza)\b", low):
        return "permission"
    if re.search(r"\b(?:se\s+compon(?:e|dr[áa])|se\s+constituye|se\s+crea|es\s+el\s+[óo]rgano|integran|forman\s+parte)\b", low):
        return "establishment"
    if re.search(r"\b(?:se\s+entender[áa]|se\s+entiende|son\s+leyes\s+org[áa]nicas|tendr[áa]n?\s+el\s+car[áa]cter\s+de)\b", low):
        return "definition"
    if re.search(r"\b(?:procedimiento|tr[áa]mite|sometid[oa]\s+a\s+refer[ée]ndum|elecci[óo]n|votaci[óo]n|deliberaci[óo]n|convocar|sesiones|plazo)\b", low):
        return "procedure"
    if re.search(r"\b(?:quedan?\s+derogad[oa]s?|entrar[áa]\s+en\s+vigor|tendr[áa]n?\s+plenos\s+efectos|valor\s+de\s+cosa\s+juzgada|formar[áa]n\s+parte\s+del\s+ordenamiento)\b", low):
        return "effect"
    if key in ("a148", "a149"):
        return "competence"
    if key == "a62":
        return "power"
    return "other"


def extract_who(key: str, text: str, parent_intro: str = "") -> str:
    for rx, label in WHO_PATTERNS:
        if rx.search(text):
            return label
    if parent_intro:
        for rx, label in WHO_PATTERNS:
            if rx.search(parent_intro):
                return label
    if key == "a148":
        return "Las Comunidades Autónomas"
    if key == "a149":
        return "El Estado"
    if key == "a62":
        return "El Rey"
    return "Constitución Española"


def strip_leading_desig(text: str) -> str:
    return re.sub(r"^(?:\d+(?:\.\s*|(?:\.?[ºª]\.?\s*))|[a-zñ]\)\s*)", "", text, flags=re.IGNORECASE).strip()


def auto_norm_from_para(ce: dict, key: str, para: str, parent_intro: str = "") -> dict:
    clean_body = strip_leading_desig(para)
    what = clean_body if len(clean_body) <= 180 else clean_body[:177].rstrip() + "..."
    m_when = WHEN_RE.search(para)
    m_amt = AMT_RE.search(para)
    conds = [m.group(1).strip() for m in COND_RE.finditer(para)][:2]
    excs = [m.group(1).strip() for m in EXC_RE.finditer(para)][:2]
    refs = extract_ce_refs(ce, key, para)
    return {
        "kind": classify_nkind(key, para),
        "who": extract_who(key, para, parent_intro),
        "what": what,
        "cond": conds,
        "exc": excs,
        "when": m_when.group(1).strip() if m_when else "",
        "amt": m_amt.group(1).strip() if m_amt else "",
        "scope": "",
        "refs": refs,
        "quote": para,  # Exact verbatim BOE paragraph
    }


