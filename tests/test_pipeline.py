"""Regression tests for the BOE -> Lean pipeline (stdlib unittest; run: python3 -m unittest discover tests).

Each case is a real shape from the cached BOE snapshot that the pipeline once got wrong.
"""

from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))

import boe_parse  # noqa: E402
import check  # noqa: E402
import export_results  # noqa: E402
import semantic_check  # noqa: E402

LAW_MATCHERS, NUM_MATCHERS = check.compile_law_matchers()
LGT, RGR, CE, IS_ = "BOE-A-2003-23186", "BOE-A-2005-14803", "BOE-A-1978-31229", "BOE-A-2014-12328"


def paths(paragraphs: list[str]) -> list[str]:
    return [s["path"] for s in boe_parse.parse_subdivisions(paragraphs, "inForce")[0]]


class SubdivisionParserTest(unittest.TestCase):
    def test_degree_sign_ordinals(self):
        # Código Civil art. 14 writes "1.°" (degree sign) instead of "1.º"
        self.assertEqual(
            paths(["5. La opción caducará:", "1.° Por residencia continuada.", "2.° Por matrimonio."]),
            ["5", "5/1º", "5/2º"],
        )

    def test_numbered_list_inside_letter_nests(self):
        # LRJSP art. 84.1.a): "se clasifican en: 1. ... 2. ..." then b) and a new apartado 2
        self.assertEqual(
            paths([
                "1. Integran el sector público institucional estatal las siguientes entidades:",
                "a) Los organismos públicos, los cuales se clasifican en:",
                "1. Organismos autónomos.",
                "2. Entidades públicas empresariales.",
                "b) Las autoridades administrativas independientes.",
                "2. La Administración General del Estado no podrá crear entidades.",
            ]),
            ["1", "1/a", "1/a/1", "1/a/2", "1/b", "2"],
        )

    def test_unnumbered_lead_in_after_apartado_does_not_nest(self):
        # LECrim art. 175: a second list after "La cédula del emplazamiento contendrá ...:" restarts at top level
        self.assertEqual(
            paths([
                "La cédula de citación contendrá:",
                "1. El Juez que la dicte.",
                "2. El nombre del citado.",
                "La cédula del emplazamiento contendrá además:",
                "1. El término para comparecer.",
            ]),
            ["1", "2", "1"],
        )

    def test_ordinal_glued_to_upper_letter_and_consecutive_sibling(self):
        # IVA art. 20.Uno: "22.ºA) ..." has no space, and 23.º must follow 22.º, not 22.º.B).2.º
        self.assertEqual(
            paths(["Uno. Estarán exentas:", "21.º (Suprimida)", "22.ºA) Las segundas entregas.", "B) Son obras:",
                   "1.º Que su objeto sea.", "2.º Que el coste exceda.", "23.º Los arrendamientos."]),
            ["1", "1/21º", "1/22º", "1/22º/A", "1/22º/B", "1/22º/B/1º", "1/22º/B/2º", "1/23º"],
        )

    def test_roman_i_is_not_letter_i(self):
        # LCSP art. 336.1.b): "i) ... ii) ..." must not create a second "i" letter
        self.assertEqual(
            paths(["1. El informe incluirá:", "a) El nombre.", "b) Los resultados:", "i) Los seleccionados,",
                   "ii) Los excluidos;", "c) Los motivos."]),
            ["1", "1/a", "1/b", "1/c"],
        )


class ProvisionKeyTest(unittest.TestCase):
    def test_bare_ordinal_under_disposiciones_heading(self):
        # Código Civil: precepto titled "Décimotercera" after an encabezado "DISPOSICIONES TRANSITORIAS"
        keys = boe_parse.canonical_keys_for_bloque("decimotercera", "Décimotercera", "inForce", "DISPOSICIONES TRANSITORIAS")
        self.assertEqual(keys[0][0], "dt13")
        self.assertEqual(boe_parse.canonical_keys_for_bloque("primera", "Primera", "inForce")[0][0], "primera")

    def test_parse_law_records_snapshot_metadata(self):
        texto = """<response><data><texto>
          <bloque id="dt" tipo="encabezado" titulo="DISPOSICIONES TRANSITORIAS"/>
          <bloque id="primera" tipo="precepto" titulo="Primera">
            <version id_norma="BOE-A-1889-4763" fecha_vigencia="18890727"><p>Texto.</p></version>
          </bloque>
          <bloque id="a2" tipo="precepto" titulo="Artículo 2"/>
        </texto></data></response>"""
        meta = """<response><data><metadatos><titulo>Ley de prueba</titulo>
          <fecha_actualizacion>20261104T091715Z</fecha_actualizacion></metadatos></data></response>"""
        analisis = """<response><data><analisis><referencias>
          <anteriores><anterior><id_norma>BOE-A-2003-13813</id_norma><texto>Ley 22/2003, de 9 de julio</texto></anterior></anteriores>
        </referencias></analisis></data></response>"""
        with tempfile.TemporaryDirectory() as tmp:
            law_dir = Path(tmp) / "BOE-A-0000-1"
            law_dir.mkdir()
            for name, body in (("texto", texto), ("metadatos", meta), ("analisis", analisis)):
                (law_dir / f"{name}.xml").write_text(body, encoding="utf-8")
            old = boe_parse.DATA_DIR
            boe_parse.DATA_DIR = Path(tmp)
            try:
                law = boe_parse.parse_law("BOE-A-0000-1")
            finally:
                boe_parse.DATA_DIR = old
        self.assertEqual(law["fecha_actualizacion"], "20261104T091715Z")
        self.assertEqual(law["provision_order"], ["dt1"])
        self.assertEqual(law["parse_stats"]["blocks_without_version"], 1)
        self.assertEqual(law["related_norms"][0]["id_norma"], "BOE-A-2003-13813")


class ReferenceResolverTest(unittest.TestCase):
    def resolve(self, src: str, tail: str, pre: str = "") -> tuple:
        return check.resolve_target_law(src, pre, tail, LAW_MATCHERS, NUM_MATCHERS)

    def test_first_named_statute_decides(self):
        # RGR DA 2: "artículo 10 de la Ley 47/2003, ..., y con los límites del artículo 95 de la Ley 58/2003"
        tail = " de la Ley 47/2003, de 26 de noviembre, General Presupuestaria, y con los límites del artículo 95 de la Ley 58/2003"
        self.assertEqual(self.resolve(RGR, tail), (None, True, "external_number"))
        self.assertEqual(self.resolve(RGR, " de la Ley 58/2003, de 17 de diciembre")[0], LGT)

    def test_predecessor_text_refundido_is_external(self):
        # The old TRLIS shares the IS name but is a different, repealed statute
        tail = " del texto refundido de la Ley del Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004"
        self.assertEqual(self.resolve(IS_, tail)[0], None)

    def test_constitution_by_short_name(self):
        self.assertEqual(self.resolve(LGT, ".1.1.ª de la Constitución, y en el Estatuto")[:2], (CE, True))

    def test_bare_and_anaphoric(self):
        self.assertEqual(self.resolve(LGT, " establece que"), (LGT, False, "bare"))
        self.assertEqual(self.resolve(LGT, " de dicha Ley")[2], "anaphoric")

    def test_self_reference_after_sub_designation(self):
        # CP art. 616 bis: "artículo 20.7.º de este Código"
        CP = "BOE-A-1995-25444"
        self.assertEqual(self.resolve(CP, ".º de este Código en ningún caso")[:2], (CP, False))
        # RGRST art. 13 says "artículos 191, 192 y 193 de esta ley" about the LGT: a reglamento's "esta ley" is not itself
        self.assertEqual(self.resolve("BOE-A-2004-18398", " y el artículo 192 y el artículo 193 de esta ley")[0], None)

    def test_spelled_out_and_plural_citations(self):
        def nums(text: str) -> list[str]:
            norm, _ = check.normalize_citations(text)
            return [m.group("num") + ("." + m.group("sub1") if m.group("sub1") else "") for m in check.CITE_RE.finditer(norm)]

        # LOTC art. 46.1.a): the case that hid a citation to repealed art. 45
        self.assertEqual(nums("En los casos de los artículos cuarenta y dos y cuarenta y cinco, la persona"), ["42", "45"])
        self.assertEqual(nums("lo previsto en el artículo ciento sesenta y uno, dos, de la Constitución"), ["161.2"])
        self.assertEqual(nums("los artículos 12, 13 bis y 14.2 de esta Ley"), ["12", "13", "14.2"])
        # A citation inside the previous one's look-ahead window is still found (CC art. 73)
        self.assertEqual(nums("los artículos 46 y 47, salvo los casos de dispensa conforme al artículo 48."), ["46", "47", "48"])
        self.assertEqual(check.split_cardinals("ciento sesenta y uno"), [161])

    def test_quotes_map_back_to_original_text(self):
        text = "establecidos en los artículos 142 y 143 de esta ley."
        norm, to_orig = check.normalize_citations(text)
        spans = [text[to_orig[m.start()] : to_orig[m.end() - 1] + 1] for m in check.CITE_RE.finditer(norm)]
        self.assertEqual(spans, ["artículos 142", "143"])

    def test_external_label(self):
        self.assertEqual(check.external_citation_label(" del Real  Decreto-ley 4/2024, de 26 de junio"), "Real Decreto-ley 4/2024")
        self.assertEqual(check.external_citation_label(" de la Ley de Arrendamientos Urbanos se produzca"), "Ley de Arrendamientos Urbanos")


class CourtRulingTest(unittest.TestCase):
    def test_article_lists_and_continuations(self):
        self.assertEqual(
            check.ruling_targets("la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la Ley 3/2020"),
            ["a10", "a11", "a122quater"],
        )
        # ";" continues the list; "y 7" is apartado 439.7, not article 7
        self.assertEqual(
            check.ruling_targets("la nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, por Sentencia 26/2025"),
            ["a439", "a655bis", "a685"],
        )
        self.assertEqual(check.ruling_targets("la nulidad del último párrafo del art. 238.bis, en la redacción dada"), ["a238bis"])

    def test_disposiciones(self):
        self.assertEqual(check.ruling_targets("la nulidad de las disposiciones transitorias 4 y 5, en la redacción dada"), ["dt4", "dt5"])
        # singular: "7.3 y 4" are apartados of the same disposición
        self.assertEqual(check.ruling_targets("nulidad del art. 70 y la disposición transitoria 7.3 y 4, en la redacción"), ["a70", "dt7"])
        self.assertEqual(
            check.ruling_targets("inconstitucional y nula la disposición adicional 4 de la Ley 8/1989, y su reproducción en el art. 14.7"),
            ["a14"],
        )

    def test_cut_phrase_before_article_and_negative_rulings(self):
        self.assertEqual(check.ruling_targets("inconstitucional y nulo, en la redacción original, el art. 335, por Sentencia 101/2012"), ["a335"])
        self.assertEqual(check.ruling_targets("que los arts. 231.4, 455 no son inconstitucionales interpretados"), [])


class QuoteTest(unittest.TestCase):
    def test_clip_words_never_cuts_inside_a_word(self):
        text = "se ajustará a lo dispuesto en el artículo 786 bis de esta Ley."
        start = text.index("ará")
        self.assertEqual(check.clip_words(text, start, len(text), 180), "a lo dispuesto en el artículo 786 bis de esta Ley.")
        self.assertEqual(check.clip_words(text, 0, len(text), 20), "se ajustará a lo")


class DefinitionConflictTest(unittest.TestCase):
    def law(self, provisions: dict[str, str]) -> dict:
        return {
            "boe_id": IS_, "code": "IS", "in_scope": True,
            "provision_order": list(provisions),
            "provisions": {
                k: {"status": "inForce", "title": k, "introduced_by": "x", "paragraphs": [t], "subs": []}
                for k, t in provisions.items()
            },
        }

    def conflicts(self, provisions: dict[str, str]) -> list[dict]:
        found = semantic_check.detect_definition_faults({IS_: self.law(provisions)})
        return [f for f in found if f["kind"] == "conflictingDefinition"]

    def test_coordinated_definitions_are_not_conflicts(self):
        # IS art. 17 defines "valor de mercado" by reference to art. 18
        a17 = "Se entenderá por valor de mercado el que hubiera sido acordado entre partes independientes, según el artículo 18.4 de esta Ley."
        a18 = "Se entenderá por valor de mercado aquel que se habría acordado en condiciones de libre competencia por personas vinculadas o no."
        a20 = "Se entenderá por valor de mercado el precio medio publicado por el Ministerio para bienes muebles usados."
        self.assertEqual(self.conflicts({"a17": a17, "a18": a18}), [])
        self.assertEqual(len(self.conflicts({"a18": a18, "a20": a20})), 1)


class ExternalCitationIdTest(unittest.TestCase):
    def test_boe_id_by_relation_direction(self):
        laws = [{
            "code": "LEC", "title": "Ley 1/2000, de 7 de enero, de Enjuiciamiento Civil.",
            "related_norms": [
                {"direction": "anterior", "id_norma": "BOE-A-2003-13813", "texto": "art. 568 de la Ley 22/2003, de 9 de julio"},
                # posterior: the changing norm follows the last "por"; the earlier designation is the changed text
                {"direction": "posterior", "id_norma": "BOE-A-2023-12203", "texto": "los arts. 150 y 439, según la Ley 1/2000, por Ley 12/2023, de 24 de mayo"},
                {"direction": "posterior", "id_norma": "BOE-A-2025-4079", "texto": "la nulidad, en la redacción dada por la Ley 12/2023, por Sentencia 26/2025"},
            ],
        }]
        gaps = {"external": [
            {"citation": "Ley 12/2023", "kind": "numbered", "citations": 4, "citing_provisions": 3, "by_law": {"LEC": 4}},
            {"citation": "Ley 22/2003", "kind": "numbered", "citations": 2, "citing_provisions": 2, "by_law": {"LEC": 2}},
            {"citation": "Ley 1/2000", "kind": "numbered", "citations": 1, "citing_provisions": 1, "by_law": {"LEC": 1}},
        ]}
        rows = {r["citation"]: r for r in export_results.external_citations(laws, gaps)}
        self.assertEqual(rows["Ley 12/2023"]["boe_id"], "BOE-A-2023-12203")
        self.assertEqual(rows["Ley 12/2023"]["boe_id_candidates"], [])
        self.assertEqual(rows["Ley 22/2003"]["boe_id"], "BOE-A-2003-13813")
        self.assertEqual(rows["Ley 1/2000"]["in_corpus_as"], "LEC")


if __name__ == "__main__":
    unittest.main()
