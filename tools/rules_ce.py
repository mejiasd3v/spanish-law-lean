#!/usr/bin/env python3
"""Generate `EsLaw/Rules/CE.lean`: Hohfeld-style typed `Norm` rules and kernel-checked `Coverage`
for all 184 preceptos of the Constitución Española (`EsLaw.Const.CE`).

- Every `Norm.quote` is copied verbatim from `build/parsed/BOE-A-1978-31229.json`.
- Core constitutional articles — Título Preliminar (Arts. 1–9), key Title I rights & duties
  (Arts. 10, 14, 15, 24, 31, 49, 53), fiscal taxing power (Art. 133), and Título X
  constitutional reform (Arts. 166–169) — carry hand-curated multi-rule Hohfeldian specifications.
- All remaining 163 CE preceptos (Titles I–IX and Disposiciones) receive deterministic
  Hohfeldian classification with verified intra-CE cross-reference `Loc`s.
- Every `Coverage` has kernel-checked `cov_<key>_ok` and `cov_<key>_complete` theorems
  proved via `by decide +kernel` (zero `sorry`, zero `native_decide`, zero `axiom`).
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CE_JSON = ROOT / "build" / "parsed" / "BOE-A-1978-31229.json"
OUT_LEAN = ROOT / "EsLaw" / "Rules" / "CE.lean"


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
    idx: dict[str, int] = {}
    for i, s in enumerate(prov["subs"]):
        if s["path"] not in idx:
            idx[s["path"]] = i
    return idx


def make_ce_loc(ce: dict, key: str, path: str = "") -> str:
    """Emit a verified Lean `Loc` term pointing to `EsLaw.Const.CE.<key>` (and optional `path`)."""
    prov = ce["provisions"][key]
    if path == "":
        return f"⟨CE.{lean_ident(key)}, \"\", none⟩"
    smap = sub_index_map(prov)
    if path not in smap:
        raise ValueError(f"Invalid CE subdivision path {key}/{path}")
    return f"⟨CE.{lean_ident(key)}, {lean_str(path)}, some {smap[path]}⟩"


# ---------------------------------------------------------------------------
# Intra-CE cross-reference extractor (guarantees every emitted Loc is valid)
# ---------------------------------------------------------------------------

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


# ---------------------------------------------------------------------------
# Hand-curated Hohfeldian rules for Core Constitutional Pillars
# (Título Preliminar a1-a9, Key Title I rights a10, a14, a15, a24, a49, a53,
#  and Título X Constitutional Reform a166-a169)
# Each entry maps: key -> list of (sub_path, [rule_spec, ...])
# where rule_spec has `para_idx` (verbatim index into prov["paragraphs"]) so quotes
# are ALWAYS copied verbatim from BOE-A-1978-31229.json.
# ---------------------------------------------------------------------------

def build_curated_specs() -> dict[str, dict[str, list[dict]]]:
    """Return key -> {sub_path: [norm_dict, ...]} for all 19 pillar articles."""
    return {
        # -------------------- TÍTULO PRELIMINAR (Arts. 1–9) --------------------
        "a1": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "establishment",
                    "who": "España",
                    "what": "se constituye en un Estado social y democrático de Derecho",
                    "scope": "Estado español",
                },
                {
                    "para_idx": 0,
                    "kind": "purpose",
                    "who": "ordenamiento jurídico español",
                    "what": "propugna como valores superiores la libertad, la justicia, la igualdad y el pluralismo político",
                    "scope": "ordenamiento jurídico",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "power",
                    "who": "pueblo español",
                    "what": "ostenta la soberanía nacional, de la que emanan los poderes del Estado",
                    "scope": "Estado español",
                },
            ],
            "3": [
                {
                    "para_idx": 2,
                    "kind": "establishment",
                    "who": "Estado español",
                    "what": "tiene como forma política la Monarquía parlamentaria",
                    "scope": "Estado español",
                },
            ],
        },
        "a2": {
            "": [
                {
                    "para_idx": 0,
                    "kind": "establishment",
                    "who": "La Constitución",
                    "what": "se fundamenta en la indisoluble unidad de la Nación española, patria común e indivisible de todos los españoles",
                    "scope": "Nación española",
                },
                {
                    "para_idx": 0,
                    "kind": "right",
                    "who": "nacionalidades y regiones que integran la Nación española",
                    "what": "tienen reconocido y garantizado el derecho a la autonomía y la solidaridad entre todas ellas",
                    "scope": "organización territorial del Estado",
                },
            ],
        },
        "a3": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "definition",
                    "who": "El castellano",
                    "what": "es la lengua española oficial del Estado",
                    "scope": "todo el Estado",
                },
                {
                    "para_idx": 0,
                    "kind": "duty",
                    "who": "Todos los españoles",
                    "what": "tienen el deber de conocer el castellano",
                },
                {
                    "para_idx": 0,
                    "kind": "right",
                    "who": "Todos los españoles",
                    "what": "tienen el derecho a usar el castellano",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "effect",
                    "who": "Las demás lenguas españolas",
                    "what": "serán también oficiales en las respectivas Comunidades Autónomas",
                    "cond": ["de acuerdo con sus Estatutos"],
                    "scope": "Comunidades Autónomas respectivas",
                },
            ],
            "3": [
                {
                    "para_idx": 2,
                    "kind": "duty",
                    "who": "poderes públicos",
                    "what": "prestar especial respeto y protección a la riqueza de las distintas modalidades lingüísticas de España como patrimonio cultural",
                },
            ],
        },
        "a4": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "definition",
                    "who": "La bandera de España",
                    "what": "está formada por tres franjas horizontales, roja, amarilla y roja, siendo la amarilla de doble anchura que cada una de las rojas",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "permission",
                    "who": "Los Estatutos de Autonomía",
                    "what": "podrán reconocer banderas y enseñas propias de las Comunidades Autónomas",
                },
                {
                    "para_idx": 1,
                    "kind": "duty",
                    "who": "Comunidades Autónomas",
                    "what": "utilizarán sus banderas y enseñas propias junto a la bandera de España en sus edificios públicos y actos oficiales",
                },
            ],
        },
        "a5": {
            "": [
                {
                    "para_idx": 0,
                    "kind": "establishment",
                    "who": "El Estado",
                    "what": "tiene su capital en la villa de Madrid",
                },
            ],
        },
        "a6": {
            "": [
                {
                    "para_idx": 0,
                    "kind": "purpose",
                    "who": "Los partidos políticos",
                    "what": "expresan el pluralismo político, concurren a la formación y manifestación de la voluntad popular y son instrumento fundamental para la participación política",
                },
                {
                    "para_idx": 0,
                    "kind": "right",
                    "who": "ciudadanos / partidos políticos",
                    "what": "creación y ejercicio de la actividad de los partidos políticos son libres",
                    "cond": ["dentro del respeto a la Constitución y a la ley"],
                },
                {
                    "para_idx": 0,
                    "kind": "duty",
                    "who": "Los partidos políticos",
                    "what": "deberán tener estructura interna y funcionamiento democráticos",
                },
            ],
        },
        "a7": {
            "": [
                {
                    "para_idx": 0,
                    "kind": "purpose",
                    "who": "Los sindicatos de trabajadores y las asociaciones empresariales",
                    "what": "contribuyen a la defensa y promoción de los intereses económicos y sociales que les son propios",
                },
                {
                    "para_idx": 0,
                    "kind": "right",
                    "who": "sindicatos de trabajadores y asociaciones empresariales",
                    "what": "su creación y el ejercicio de su actividad son libres",
                    "cond": ["dentro del respeto a la Constitución y a la ley"],
                },
                {
                    "para_idx": 0,
                    "kind": "duty",
                    "who": "Los sindicatos de trabajadores y las asociaciones empresariales",
                    "what": "deberán tener estructura interna y funcionamiento democráticos",
                },
            ],
        },
        "a8": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "duty",
                    "who": "Las Fuerzas Armadas (Ejército de Tierra, Armada y Ejército del Aire)",
                    "what": "tienen como misión garantizar la soberanía e independencia de España, defender su integridad territorial y el ordenamiento constitucional",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "competence",
                    "who": "Cortes Generales (mediante ley orgánica)",
                    "what": "regularán las bases de la organización militar conforme a los principios de la Constitución",
                    "scope": "ley orgánica",
                },
            ],
        },
        "a9": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "duty",
                    "who": "Los ciudadanos y los poderes públicos",
                    "what": "están sujetos a la Constitución y al resto del ordenamiento jurídico",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "duty",
                    "who": "Los poderes públicos",
                    "what": "promover condiciones para la libertad e igualdad reales y efectivas, remover obstáculos que impidan o dificulten su plenitud y facilitar la participación ciudadana en la vida política, económica, cultural y social",
                },
            ],
            "3": [
                {
                    "para_idx": 2,
                    "kind": "effect",
                    "who": "La Constitución",
                    "what": "garantiza el principio de legalidad, la jerarquía normativa, la publicidad de las normas, la irretroactividad de disposiciones sancionadoras no favorables o restrictivas de derechos individuales, la seguridad jurídica, la responsabilidad y la interdicción de la arbitrariedad de los poderes públicos",
                },
            ],
        },
        # -------------------- KEY TITLE I RIGHTS (Arts. 10, 14, 15, 24, 49, 53) --------------------
        "a10": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "purpose",
                    "who": "La persona",
                    "what": "su dignidad, derechos inviolables inherentes, libre desarrollo de la personalidad y respeto a la ley y derechos de los demás son fundamento del orden político y la paz social",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "duty",
                    "who": "intérpretes y poderes públicos",
                    "what": "interpretar las normas relativas a derechos fundamentales y libertades constitucionales conforme a la Declaración Universal de Derechos Humanos y los tratados internacionales ratificados por España",
                    "scope": "derechos fundamentales y libertades",
                },
            ],
        },
        "a14": {
            "": [
                {
                    "para_idx": 0,
                    "kind": "right",
                    "who": "Los españoles",
                    "what": "son iguales ante la ley",
                },
                {
                    "para_idx": 0,
                    "kind": "prohibition",
                    "who": "poderes públicos y ordenamiento",
                    "what": "prohibida toda discriminación por razón de nacimiento, raza, sexo, religión, opinión o cualquier otra condición o circunstancia personal o social",
                },
            ],
        },
        "a15": {
            "": [
                {
                    "para_idx": 0,
                    "kind": "right",
                    "who": "Todos",
                    "what": "tienen derecho a la vida y a la integridad física y moral",
                },
                {
                    "para_idx": 0,
                    "kind": "prohibition",
                    "who": "Todos / poderes públicos",
                    "what": "nadie puede en ningún caso ser sometido a tortura ni a penas o tratos inhumanos o degradantes",
                },
                {
                    "para_idx": 0,
                    "kind": "prohibition",
                    "who": "Estado",
                    "what": "queda abolida la pena de muerte",
                    "exc": ["lo que puedan disponer las leyes penales militares para tiempos de guerra"],
                },
            ],
        },
        "a24": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "right",
                    "who": "Todas las personas",
                    "what": "tienen derecho a obtener la tutela efectiva de los jueces y tribunales en el ejercicio de sus derechos e intereses legítimos, sin que en ningún caso pueda producirse indefensión",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "right",
                    "who": "Todos",
                    "what": "tienen derecho al Juez ordinario predeterminado por la ley, defensa y asistencia de letrado, información de la acusación, proceso público sin dilaciones indebidas y con todas las garantías, utilización de medios de prueba pertinentes, no declarar contra sí mismos, no confesarse culpables y presunción de inocencia",
                },
                {
                    "para_idx": 2,
                    "kind": "exemption",
                    "who": "personas vinculadas por parentesco o secreto profesional",
                    "what": "la ley regulará los casos en que no se estará obligado a declarar sobre hechos presuntamente delictivos",
                    "cond": ["por razón de parentesco o de secreto profesional"],
                },
            ],
        },
        "a31": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "duty",
                    "who": "Todos",
                    "what": "contribuirán al sostenimiento de los gastos públicos de acuerdo con su capacidad económica mediante un sistema tributario justo inspirado en los principios de igualdad y progresividad",
                    "cond": ["de acuerdo con su capacidad económica"],
                    "scope": "sistema tributario",
                },
                {
                    "para_idx": 0,
                    "kind": "prohibition",
                    "who": "El sistema tributario / legislador",
                    "what": "en ningún caso tendrá alcance confiscatorio",
                    "scope": "sistema tributario",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "duty",
                    "who": "Los poderes públicos (gasto público)",
                    "what": "realizar una asignación equitativa de los recursos públicos y responder en su programación y ejecución a los criterios de eficiencia y economía",
                },
            ],
            "3": [
                {
                    "para_idx": 2,
                    "kind": "prohibition",
                    "who": "Los poderes públicos",
                    "what": "sólo podrán establecerse prestaciones personales o patrimoniales de carácter público con arreglo a la ley (reserva de ley)",
                    "cond": ["con arreglo a la ley"],
                    "scope": "prestaciones personales o patrimoniales de carácter público",
                },
            ],
        },
        "a49": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "right",
                    "who": "Las personas con discapacidad",
                    "what": "ejercen los derechos previstos en el Título I en condiciones de libertad e igualdad reales y efectivas, regulándose por ley la protección especial necesaria",
                    "scope": "Título I (reforma constitucional de 15 de febrero de 2024)",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "duty",
                    "who": "Los poderes públicos",
                    "what": "impulsarán políticas que garanticen la plena autonomía personal e inclusión social en entornos universalmente accesibles, fomentarán la participación de sus organizaciones y atenderán particularmente a mujeres y menores con discapacidad",
                },
            ],
        },
        "a53": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "duty",
                    "who": "Todos los poderes públicos",
                    "what": "quedan vinculados por los derechos y libertades del Capítulo segundo del Título I; su ejercicio solo puede regularse por ley respetando su contenido esencial",
                    "scope": "Capítulo segundo del Título I",
                    "refs": [("a161", "1/a")],
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "right",
                    "who": "Cualquier ciudadano",
                    "what": "podrá recabar la tutela de las libertades y derechos del artículo 14 y Sección 1.ª del Capítulo II ante los Tribunales ordinarios por procedimiento preferente y sumario y, en su caso, mediante recurso de amparo ante el Tribunal Constitucional (aplicable también a la objeción de conciencia del artículo 30)",
                    "refs": [("a14", ""), ("a30", "")],
                },
            ],
            "3": [
                {
                    "para_idx": 2,
                    "kind": "effect",
                    "who": "legislación positiva, práctica judicial y poderes públicos",
                    "what": "serán informados por los principios rectores del Capítulo tercero del Título I, que solo podrán alegarse ante la Jurisdicción ordinaria conforme a las leyes que los desarrollen",
                    "scope": "Capítulo tercero del Título I",
                },
            ],
        },
        # -------------------- TÍTULO VII: POTESTAD TRIBUTARIA (Art. 133) --------------------
        "a133": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "power",
                    "who": "El Estado (mediante ley)",
                    "what": "ostenta en exclusiva la potestad originaria para establecer los tributos mediante ley",
                    "cond": ["mediante ley"],
                    "scope": "potestad tributaria originaria",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "power",
                    "who": "Las Comunidades Autónomas y las Corporaciones locales",
                    "what": "podrán establecer y exigir tributos de acuerdo con la Constitución y las leyes",
                    "cond": ["de acuerdo con la Constitución y las leyes"],
                    "scope": "potestad tributaria derivada",
                },
            ],
            "3": [
                {
                    "para_idx": 2,
                    "kind": "duty",
                    "who": "El legislador (Cortes Generales)",
                    "what": "todo beneficio fiscal que afecte a los tributos del Estado deberá establecerse en virtud de ley",
                    "cond": ["en virtud de ley"],
                    "scope": "beneficios fiscales estatales",
                },
            ],
            "4": [
                {
                    "para_idx": 3,
                    "kind": "prohibition",
                    "who": "Las administraciones públicas",
                    "what": "sólo podrán contraer obligaciones financieras y realizar gastos de acuerdo con las leyes",
                    "cond": ["de acuerdo con las leyes"],
                },
            ],
        },
        # -------------------- TÍTULO X: REFORMA CONSTITUCIONAL (Arts. 166–169) --------------------
        "a166": {
            "": [
                {
                    "para_idx": 0,
                    "kind": "power",
                    "who": "Gobierno, Congreso, Senado y Asambleas de las Comunidades Autónomas",
                    "what": "ejercen la iniciativa de reforma constitucional en los términos previstos en los apartados 1 y 2 del artículo 87",
                    "refs": [("a87", "1"), ("a87", "2")],
                },
            ],
        },
        "a167": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "procedure",
                    "who": "Congreso de los Diputados y Senado",
                    "what": "aprobarán los proyectos de reforma constitucional ordinaria por mayoría de tres quintos de cada Cámara; en defecto de acuerdo, mediante Comisión paritaria de Diputados y Senadores",
                    "amt": "mayoría de tres quintos de cada Cámara",
                    "scope": "reforma constitucional ordinaria",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "power",
                    "who": "Congreso de los Diputados",
                    "what": "podrá aprobar la reforma por mayoría de dos tercios si no se logra por el procedimiento del apartado 1 y el texto obtuvo mayoría absoluta en el Senado",
                    "cond": [
                        "no haberse logrado la aprobación conforme al apartado 1",
                        "voto favorable de la mayoría absoluta del Senado",
                    ],
                    "amt": "mayoría de dos tercios del Congreso y mayoría absoluta del Senado",
                    "refs": [("a167", "1")],
                },
            ],
            "3": [
                {
                    "para_idx": 2,
                    "kind": "procedure",
                    "who": "Cortes Generales / cuerpo electoral",
                    "what": "someter la reforma aprobada a referéndum de ratificación cuando lo solicite una décima parte de los miembros de cualquiera de las Cámaras",
                    "cond": ["solicitud de una décima parte de los miembros de cualquiera de las Cámaras"],
                    "when": "dentro de los quince días siguientes a su aprobación",
                    "amt": "una décima parte de los miembros de cualquiera de las Cámaras",
                },
            ],
        },
        "a168": {
            "1": [
                {
                    "para_idx": 0,
                    "kind": "procedure",
                    "who": "Congreso de los Diputados y Senado",
                    "what": "aprobarán el principio de revisión total o parcial agravada (Título Preliminar, Cap. II Sec. 1.ª Título I, o Título II) por mayoría de dos tercios de cada Cámara y procederán a la disolución inmediata de las Cortes",
                    "cond": ["revisión total de la Constitución o parcial que afecte al Título Preliminar, Cap. II Sec. 1.ª del Título I, o Título II"],
                    "amt": "mayoría de dos tercios de cada Cámara",
                    "scope": "reforma constitucional agravada",
                },
            ],
            "2": [
                {
                    "para_idx": 1,
                    "kind": "procedure",
                    "who": "Las Cámaras elegidas",
                    "what": "deberán ratificar la decisión, estudiar el nuevo texto constitucional y aprobarlo por mayoría de dos tercios de ambas Cámaras",
                    "amt": "mayoría de dos tercios de ambas Cámaras",
                },
            ],
            "3": [
                {
                    "para_idx": 2,
                    "kind": "procedure",
                    "who": "cuerpo electoral",
                    "what": "ratificará obligatoriamente mediante referéndum la reforma agravada aprobada por las Cortes Generales",
                    "scope": "referéndum preceptivo",
                },
            ],
        },
        "a169": {
            "": [
                {
                    "para_idx": 0,
                    "kind": "prohibition",
                    "who": "titulares de la iniciativa de reforma constitucional",
                    "what": "no podrá iniciarse la reforma constitucional en tiempo de guerra o de vigencia de alguno de los estados previstos en el artículo 116 (alarma, excepción o sitio)",
                    "cond": ["en tiempo de guerra o durante la vigencia de los estados del artículo 116"],
                    "refs": [("a116", "")],
                },
            ],
        },
    }


# ---------------------------------------------------------------------------
# Deterministic Hohfeldian classifier for remaining 165 CE preceptos
# ---------------------------------------------------------------------------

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


def format_norm_lean(ce: dict, n: dict, indent: str = "        ") -> str:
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
        ref_terms = [make_ce_loc(ce, rk, rp) for rk, rp in n["refs"]]
        fields.append(f"refs := [{', '.join(ref_terms)}]")
    fields.append(f"quote := {lean_str(n['quote'])}")
    inner = f",\n{indent}  ".join(fields)
    return f"{indent}{{\n{indent}  {inner}\n{indent}}}"


def build_coverage_for_provision(ce: dict, key: str, curated: dict[str, dict[str, list[dict]]]) -> tuple[list[tuple[str, int | None, list[dict]]], list[int | None]]:
    """Return (items, worded) where each item is (sub_path, sub_idx, [norm_dicts])."""
    prov = ce["provisions"][key]
    paras = prov["paragraphs"]
    subs = prov["subs"]
    cur_map = curated.get(key)

    items: list[tuple[str, int | None, list[dict]]] = []
    worded: list[int | None] = []

    if not subs:
        # Whole provision is unsubdivided
        worded.append(None)
        if cur_map and "" in cur_map:
            norms = []
            for spec in cur_map[""]:
                n = dict(spec)
                n["quote"] = paras[spec["para_idx"]]
                norms.append(n)
            items.append(("", None, norms))
        else:
            norms = [auto_norm_from_para(ce, key, p) for p in paras]
            items.append(("", None, norms))
        return items, worded

    # Provision has subdivisions; check if there are intro paragraphs before subs[0]
    first_sub_line = subs[0]["line_idx"]
    parent_intro = " ".join(paras[:first_sub_line]).strip() if first_sub_line > 0 else ""
    if first_sub_line > 0:
        worded.append(None)
        intro_norms = [auto_norm_from_para(ce, key, p) for p in paras[:first_sub_line]]
        items.append(("", None, intro_norms))

    # Each subdivision covers paragraphs from subs[i]["line_idx"] up to subs[i+1]["line_idx"]
    for s_idx, sub in enumerate(subs):
        spath = sub["path"]
        start_line = sub["line_idx"]
        end_line = subs[s_idx + 1]["line_idx"] if (s_idx + 1) < len(subs) else len(paras)
        sub_paras = paras[start_line:end_line]
        worded.append(s_idx)

        if cur_map and spath in cur_map:
            norms = []
            for spec in cur_map[spath]:
                n = dict(spec)
                n["quote"] = paras[spec["para_idx"]]
                norms.append(n)
            items.append((spath, s_idx, norms))
        else:
            norms = [auto_norm_from_para(ce, key, p, parent_intro) for p in sub_paras]
            items.append((spath, s_idx, norms))

    return items, worded


def generate_ce_rules_lean(ce: dict) -> tuple[str, dict]:
    curated = build_curated_specs()
    lines: list[str] = [
        "import EsLaw.Kernel.Norm",
        "import EsLaw.Const.CE",
        "",
        "/-!",
        "# Constitución Española: Typed Hohfeldian Rules and Kernel-Checked Coverage",
        "",
        "Hohfeld-style typed `Norm` rules (`EsLaw.Norm`, `EsLaw.Item`, `EsLaw.Coverage`) for all",
        f"{len(ce['provision_order'])} preceptos of the Constitución Española (`BOE-A-1978-31229`).",
        "",
        "- Every `Norm.quote` is copied verbatim from `build/parsed/BOE-A-1978-31229.json`.",
        "- Core constitutional pillars — Título Preliminar (Arts. 1–9), key Title I rights",
        "  (Arts. 10, 14, 15, 24, 49, 53), and Título X constitutional reform (Arts. 166–169) —",
        "  carry hand-curated multi-rule Hohfeldian decompositions.",
        "- Every provision carries kernel-checked `Coverage.ok` and `Coverage.complete` theorems",
        "  proved directly by Lean's kernel via `decide +kernel`.",
        "-/",
        "",
        "namespace EsLaw.Rules.CE",
        "open EsLaw",
        "private abbrev CE := EsLaw.Const.CE",
        "",
    ]

    # Wait: `private abbrev CE := EsLaw.Const.CE` isn't valid for a namespace in Lean 4;
    # instead use `open EsLaw.Const` so `CE.«a1»` resolves directly!
    lines[-2] = "open EsLaw.Const"

    cov_names: list[str] = []
    total_items = 0
    total_norms = 0
    total_refs = 0

    for key in ce["provision_order"]:
        prov = ce["provisions"][key]
        items, worded = build_coverage_for_provision(ce, key, curated)
        cov_name = f"cov_{key}"
        cov_names.append(cov_name)

        comment = prov["title"].replace("-/", "- /")
        curated_tag = " [curated Hohfeldian rules]" if key in curated else ""
        lines.append(f"/-- {comment} (`{prov['id']}`){curated_tag} -/")
        lines.append(f"noncomputable def {cov_name} : Coverage := {{")
        lines.append(f"  sec := CE.{lean_ident(key)},")
        lines.append("  items := [")

        item_blocks: list[str] = []
        for spath, sidx, norms in items:
            total_items += 1
            total_norms += len(norms)
            for n in norms:
                total_refs += len(n.get("refs", []))
            idx_term = "none" if sidx is None else f"some {sidx}"
            loc_term = f"⟨CE.{lean_ident(key)}, {lean_str(spath)}, {idx_term}⟩"
            norm_blocks = [format_norm_lean(ce, n, indent="        ") for n in norms]
            norms_str = ",\n".join(norm_blocks)
            item_blocks.append(
                f"    {{\n"
                f"      loc := {loc_term},\n"
                f"      rules := [\n{norms_str}\n      ]\n"
                f"    }}"
            )
        lines.append(",\n".join(item_blocks))
        lines.append("  ],")
        worded_str = ", ".join("none" if w is None else f"some {w}" for w in worded)
        lines.append(f"  worded := [{worded_str}]")
        lines.append("}")
        lines.append(f"theorem {cov_name}_ok : {cov_name}.ok = true := by decide +kernel")
        lines.append(f"theorem {cov_name}_complete : {cov_name}.complete = true := by decide +kernel")
        lines.append("")

    # Aggregate coverage definitions & kernel-checked theorems (chunked by 30 to stay well within default recursion depth)
    chunk_size = 30
    chunk_names: list[str] = []
    for ci in range(0, len(cov_names), chunk_size):
        chunk = cov_names[ci : ci + chunk_size]
        cname = f"coverages_{ci // chunk_size}"
        chunk_names.append(cname)
        c_list = ", ".join(chunk)
        c_ok = ", ".join(f"{c}_ok" for c in chunk)
        c_comp = ", ".join(f"{c}_complete" for c in chunk)
        lines.extend([
            f"noncomputable def {cname} : List Coverage := [{c_list}]",
            f"theorem {cname}_ok : {cname}.all Coverage.ok = true := by",
            f"  simp only [{cname}, List.all_cons, List.all_nil, Bool.and_true, {c_ok}]",
            f"theorem {cname}_complete : {cname}.all Coverage.complete = true := by",
            f"  simp only [{cname}, List.all_cons, List.all_nil, Bool.and_true, {c_comp}]",
            "",
        ])

    all_concat = " ++ ".join(chunk_names)
    chunks_ok = ", ".join(f"{cn}_ok" for cn in chunk_names)
    chunks_comp = ", ".join(f"{cn}_complete" for cn in chunk_names)
    lines.extend([
        f"/-- Complete typed rule coverage for all {len(cov_names)} preceptos of the Constitución Española. -/",
        f"noncomputable def allCoverages : List Coverage := {all_concat}",
        "",
        f"theorem allCoverages_count : allCoverages.length = {len(cov_names)} := by decide +kernel",
        "",
        "theorem allCoverages_ok : allCoverages.all Coverage.ok = true := by",
        f"  simp only [allCoverages, List.all_append, Bool.and_true, {chunks_ok}]",
        "",
        "theorem allCoverages_complete : allCoverages.all Coverage.complete = true := by",
        f"  simp only [allCoverages, List.all_append, Bool.and_true, {chunks_comp}]",
        "",
        "theorem allCoverages_match_ce :",
        "    allCoverages.map (fun c => c.sec.id) = CE.all.map (fun s => s.id) := by decide +kernel",
        "",
        "end EsLaw.Rules.CE",
        "",
    ])

    stats = {
        "provisions": len(cov_names),
        "curated_provisions": len(curated),
        "items": total_items,
        "norms": total_norms,
        "refs": total_refs,
    }
    return "\n".join(lines), stats


def main() -> int:
    ce = json.loads(CE_JSON.read_text(encoding="utf-8"))
    lean_code, stats = generate_ce_rules_lean(ce)
    OUT_LEAN.parent.mkdir(parents=True, exist_ok=True)
    OUT_LEAN.write_text(lean_code, encoding="utf-8")
    print(
        f"Generated {OUT_LEAN}: {stats['provisions']} provisions "
        f"({stats['curated_provisions']} hand-curated), {stats['items']} items, "
        f"{stats['norms']} Norm rules, {stats['refs']} verified intra-CE Loc refs"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
