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


# Subject patterns. `extract_who` picks the match that starts earliest in the text, so the
# grammatical subject ("Todos los españoles tienen derecho ...") wins over later mentions.
_I = re.IGNORECASE
WHO_PATTERNS: list[tuple[re.Pattern, str]] = [
    (re.compile(r"\b(?:el|al)\s+Rey\b", _I), "El Rey"),
    (re.compile(r"\bla\s+Corona\b", _I), "La Corona"),
    (re.compile(r"\b(?:la\s+)?Regencia\b|\bel\s+Regente\b", _I), "La Regencia"),
    (re.compile(r"\bel\s+Pr[íi]ncipe\s+heredero\b", _I), "El Príncipe heredero"),
    (re.compile(r"\blas\s+Cortes\s+Generales\b", _I), "Las Cortes Generales"),
    (re.compile(r"\bel\s+Congreso(?:\s+de\s+los\s+Diputados)?\b", _I), "El Congreso de los Diputados"),
    (re.compile(r"\bel\s+Senado\b", _I), "El Senado"),
    (re.compile(r"\blos\s+Diputados\s+y\s+Senadores\b|\blos\s+miembros\s+de\s+las\s+Cortes\s+Generales\b", _I), "Los Diputados y Senadores"),
    (re.compile(r"\b(?:las|ambas|cada(?:\s+una\s+de\s+las)?)\s+C[áa]maras?\b", _I), "Las Cámaras"),
    (re.compile(r"\blas\s+Diputaciones\s+Permanentes\b|\bla\s+Diputaci[óo]n\s+Permanente\b", _I), "La Diputación Permanente"),
    (re.compile(r"\bel\s+Presidente\s+del\s+Gobierno\b", _I), "El Presidente del Gobierno"),
    (re.compile(r"\bel\s+Gobierno\b", _I), "El Gobierno"),
    (re.compile(r"\blos\s+(?:dem[áa]s\s+)?miembros\s+del\s+Gobierno\b", _I), "Los miembros del Gobierno"),
    (re.compile(r"\bel\s+Consejo\s+de\s+Ministros\b", _I), "El Consejo de Ministros"),
    (re.compile(r"\bel\s+Tribunal\s+Constitucional\b", _I), "El Tribunal Constitucional"),
    (re.compile(r"\blos\s+miembros\s+del\s+Tribunal\s+Constitucional\b", _I), "Los miembros del Tribunal Constitucional"),
    (re.compile(r"\bel\s+Tribunal\s+Supremo\b|\bla\s+Sala\s+de\s+lo\s+Penal\s+del\s+Tribunal\s+Supremo\b", _I), "El Tribunal Supremo"),
    (re.compile(r"\bel\s+Tribunal\s+de\s+Cuentas\b", _I), "El Tribunal de Cuentas"),
    (re.compile(r"\bel\s+Consejo\s+General\s+del\s+Poder\s+Judicial\b", _I), "El Consejo General del Poder Judicial"),
    (re.compile(r"\bel\s+Ministerio\s+Fiscal\b", _I), "El Ministerio Fiscal"),
    (re.compile(r"\bel\s+Fiscal\s+General\s+del\s+Estado\b", _I), "El Fiscal General del Estado"),
    (re.compile(r"\bel\s+Defensor\s+del\s+Pueblo\b", _I), "El Defensor del Pueblo"),
    (re.compile(r"\bel\s+Consejo\s+de\s+Estado\b", _I), "El Consejo de Estado"),
    (re.compile(r"\blos\s+(?:Juzgados\s+y\s+)?Tribunales\b|\blos\s+Jueces\s+y\s+Magistrados\b|\blos\s+Jueces\b", _I), "Los Jueces y Tribunales"),
    (re.compile(r"\bla\s+jurisdicci[óo]n\s+contencioso-administrativa\b", _I), "La jurisdicción contencioso-administrativa"),
    (re.compile(r"\bun\s+Delegado\s+nombrado\s+por\s+el\s+Gobierno\b", _I), "El Delegado del Gobierno"),
    (re.compile(r"\blas\s+Comunidades\s+Aut[óo]nomas\b", _I), "Las Comunidades Autónomas"),
    (re.compile(r"\blos\s+Estatutos(?:\s+de\s+Autonom[íi]a)?\b", _I), "Los Estatutos de Autonomía"),
    (re.compile(r"\blos\s+poderes\s+p[úu]blicos\b", _I), "Los poderes públicos"),
    (re.compile(r"\bninguna\s+autoridad\b", _I), "Toda autoridad"),
    (re.compile(r"\b(?:todas\s+)?las\s+Administraciones\s+P[úu]blicas\b|\bla\s+Administraci[óo]n(?:\s+P[úu]blica)?\b", _I), "La Administración Pública"),
    (re.compile(r"\blas\s+Fuerzas\s+y\s+Cuerpos\s+de\s+seguridad\b", _I), "Las Fuerzas y Cuerpos de seguridad"),
    (re.compile(r"\btodos\s+los\s+espa[ñn]oles\b|\blos\s+espa[ñn]oles\b", _I), "Los españoles"),
    (re.compile(r"\blos\s+ciudadanos\b", _I), "Los ciudadanos"),
    (re.compile(r"\blos\s+extranjeros\b", _I), "Los extranjeros"),
    (re.compile(r"\btodas\s+las\s+personas\b|\btoda\s+persona\b|\bnadie\b|\btodos\b(?!\s+los|\s+las)", _I), "Todas las personas"),
    (re.compile(r"\blos\s+padres\b", _I), "Los padres"),
    (re.compile(r"\blos\s+particulares\b", _I), "Los particulares"),
    (re.compile(r"\blos\s+municipios\b", _I), "Los municipios"),
    (re.compile(r"\bel\s+Estado\b", _I), "El Estado"),
    (re.compile(r"\b(?:una|la)\s+ley\s+org[áa]nica\b", _I), "Cortes Generales (ley orgánica)"),
    (re.compile(r"\bla\s+ley\b|\bpor\s+ley\b|\blas\s+leyes\b|\blos\s+Reglamentos\s+de\s+las\s+C[áa]maras\b", _I), "El legislador (la ley)"),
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


# Ordered (kind, pattern) rules. The first matching rule wins.
_KIND_RULES: list[tuple[str, re.Pattern]] = [
    ("right", re.compile(
        r"\b(?:tienen?\s+(?:el\s+)?derecho|tendr[áa]n?\s+(?:el\s+)?derecho|dar[áa]n?\s+derecho|"
        r"se\s+reconoce(?:n)?\b|es\s+inviolable|se\s+garantiza(?:n)?\s+(?:el|la|los)\b|"
        r"garantizan\s+el\s+derecho|son\s+libres|gozar[áa]n?\b|son\s+electores|"
        r"ampara\s+y\s+respeta|est[áa]n\s+legitimados|tienen\s+los\s+mismos\s+derechos)", _I)),
    ("prohibition", re.compile(
        r"\b(?:quedan?\s+prohibid[oa]s?|se\s+proh[íi]ben?|no\s+(?:se\s+)?(?:podr[áa]n?|puede[n]?)\s|"
        r"en\s+ning[úu]n\s+caso\s+(?:se\s+)?(?:podr[áa]|admitir[áa])|nadie\s+(?:podr[áa]|puede)|"
        r"ninguna\s+autoridad\s+podr[áa]|queda\s+abolid[oa]|no\s+proceder[áa]|son\s+ilegales|"
        r"no\s+ejercer[áa]n\s+m[áa]s\s+funciones|no\s+estar[áa]n\s+ligados)", _I)),
    ("exemption", re.compile(
        r"\b(?:est[áa]n?\s+exent[oa]s?|inviolabilidad|son\s+inviolables|inmunidad|inamovibles?|"
        r"no\s+estar[áa]\s+obligad[oa]|no\s+ser[áa]\s+aplicable|independencia\s+e\s+inamovilidad)", _I)),
    ("competence", re.compile(
        r"\b(?:competencia\s+exclusiva|podr[áa]n\s+asumir\s+competencias|corresponde\s+al\s+estado|"
        r"corresponde\s+a\s+las\s+cortes|ser[áa]\s+competente|compete\s+a|"
        r"(?:la|una)\s+ley(?:\s+org[áa]nica|\s+electoral)?(?:\s+del\s+poder\s+judicial)?\s+"
        r"(?:regular[áa]|determinar[áa]|establecer[áa]|fijar[áa]|limitar[áa]|desarrollar[áa]|reconocer[áa])|"
        r"por\s+ley\s+se\s+regular[áa]n?|se\s+regular[áa]\s+por\s+los\s+Reglamentos|el\s+control\s+de\s+.{0,80}se\s+ejercer[áa])", _I)),
    ("power", re.compile(
        r"\b(?:corresponde(?:r[áa])?\b|ejercen?\s+la\s+potestad|ejercer[áa]n?\s+sus\s+funciones|"
        r"es\s+competente\s+para\s+conocer|podr[áa]\s+(?:disolver|plantear|dictar)|"
        r"sancionar\s+y\s+promulgar|ser[áa]n?\s+(?:nombrad|designad|convocad|declarad)[oa]s?\s|"
        r"nombra\s+y\s+releva|controlan\b|acredita\s+a|dirige\b|ejercen\s+en\s+nombre|puede[n]?\s+(?:exigir|requerir|reclamar|recibir)|"
        r"autorizar|facultar)", _I)),
    ("duty", re.compile(
        r"\b(?:deber[áa]n?|debe[n]?\b|habr[áa]n?\s+de|est[áa]n?\s+obligad[oa]s?|tienen\s+el\s+deber|"
        r"es\s+obligado|ser[áa]\s+obligatori[oa]|es\s+obligatoria|"
        r"garantizar[áa]n?|garantiza[n]?\b|velar[áa]n?|proteger[áa]n?|promover[áa]n?|mantendr[áa]n?|"
        r"asegura[n]?\b|asegurar[áa]n?|fomentar[áa]n?|atender[áa]n?|adecuar[áa]n|ayudar[áa]n|"
        r"inspeccionar[áa]n|prestar[áa]n?|presentar[áa]|remitir[áa]|rendir[áa]n|"
        r"est[áa]n?\s+sometid[oa]s?|est[áa]n?\s+sujet[oa]s?|estar[áa]\s+sometida|"
        r"tendr[áa]n?\s+como\s+misi[óo]n|tiene\s+por\s+misi[óo]n|sirve\s+con\s+objetividad|"
        r"responde\s+solidariamente|dar[áa]\s+cuenta|elaborar[áa]|ser[áa]n\s+siempre\s+motivadas|"
        r"ser[áa]n?\s+(?:inmediatamente\s+)?informad[oa]s|proveer[áa]n|requerir[áa]|exigir[áa]|"
        r"intervendr[áa]n|presentar[áa]\s+su\s+dimisi[óo]n|continuar[áa]\s+en\s+funciones)", _I)),
    ("permission", re.compile(r"\b(?:podr[áa]n?\s|puede[n]?\s|se\s+autoriza)", _I)),
    ("establishment", re.compile(
        r"\b(?:se\s+compon(?:e|dr[áa])|se\s+constituye|se\s+crea|es\s+el\s+(?:supremo\s+)?[óo]rgano|"
        r"es\s+la\s+C[áa]mara|es\s+el\s+Jefe|integran|forman\s+parte|est[áa]n\s+formadas|"
        r"estar[áa]\s+integrado|es\s+hereditaria|se\s+organiza|habr[áa]\s+una|"
        r"estar[áa]n\s+encomendados|tendr[áa]n\s+adem[áa]s\s+su\s+administraci[óo]n|"
        r"funcionar[áa]n\s+en\s+Pleno|es\s+la\s+provincia|es\s+la\s+base)", _I)),
    ("definition", re.compile(
        r"\b(?:se\s+entender[áa]|se\s+entiende|son\s+leyes\s+org[áa]nicas|tendr[áa]n?\s+el\s+car[áa]cter\s+de|"
        r"estar[áa]n\s+constituidos|recibir[áa]n\s+el\s+t[íi]tulo|son\s+mayores\s+de\s+edad|"
        r"son\s+bienes|ser[áa]n\s+la\s+norma|es\s+personal\s+e\s+indelegable|es\s+preciso|"
        r"es\s+incompatible|es\s+tambi[ée]n\s+incompatible|tendr[áa]n\s+car[áa]cter)", _I)),
    ("procedure", re.compile(
        r"\b(?:procedimiento|tr[áa]mite|tramitaci[óo]n|se\s+tramitar[áa]n|sometid[oa]\s+a\s+refer[ée]ndum|"
        r"elecci[óo]n|votaci[óo]n|deliberaci[óo]n|convocar|sesiones?|plazo|"
        r"se\s+reunir[áa]n|expondr[áa]|previa\s+revisi[óo]n|informe\s+previo|se\s+elegir[áa]n|elegir[áa]n)", _I)),
    ("effect", re.compile(
        r"\b(?:quedan?\s+derogad[oa]s?|derogada|entrar[áa]\s+en\s+vigor|tendr[áa]n?\s+plenos\s+efectos|"
        r"valor\s+de\s+cosa\s+juzgada|formar[áa]n\s+parte\s+del\s+ordenamiento|no\s+perjudica|"
        r"se\s+considerar[áa]n?|se\s+adquiere|producir[áa]|cesa\b|subsistir[áa]|quedar[áa]n\s+exclu[íi]d|"
        r"quedan\s+exceptuados|regir[áa]|ser[áa]\s+exigible|tienen\s+su\s+l[íi]mite|delimitar[áa]|"
        r"emana\s+del\s+pueblo|est[áa]\s+subordinada|depende\s+de|se\s+prorrogar[áa]n|ser[áa]\s+gratuita)", _I)),
]

# A list item (`a)`, `1.ª`, `2.º`) is read as part of the sentence its parent opens.
LIST_ITEM_RE = re.compile(r"^(?:[a-zñ]\)|\d+\.[ºª])\s", _I)
INHERIT = {"power", "competence", "right", "definition", "effect", "exemption", "prohibition", "procedure", "duty"}


def _own_kind(key: str, text: str) -> str:
    if key in ("dd", "df"):
        return "effect"
    for kind, rx in _KIND_RULES:
        if rx.search(text):
            return kind
    return "other"


def classify_nkind(key: str, text: str, parent: str = "") -> str:
    """Kind of one paragraph. A list item takes its parent's kind ("Corresponde al Rey: a) ...")."""
    if parent and LIST_ITEM_RE.match(text):
        pk = _own_kind(key, parent)
        if pk in INHERIT:
            return pk
    if key in ("a148", "a149") and LIST_ITEM_RE.match(text):
        return "competence"
    return _own_kind(key, text)


def extract_who(key: str, text: str, parent_intro: str = "") -> str:
    """Earliest-named actor in the text, else in its parent; "" when the text names nobody."""
    def first(t: str) -> str:
        best = None
        for rx, label in WHO_PATTERNS:
            m = rx.search(t)
            if m and (best is None or m.start() < best[0]):
                best = (m.start(), label)
        return best[1] if best else ""
    if parent_intro and LIST_ITEM_RE.match(text):
        who = first(parent_intro)
        if who:
            return who
    return first(text) or first(parent_intro)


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
        "kind": classify_nkind(key, para, parent_intro),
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
