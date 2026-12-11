"""Tests for the BillLint amendment-instruction parser (`tools/bill_parse.py`).

Instruction sentences are quoted from official BOE texts (LO 7/2015, BOE-A-2015-8167; Ley 2/2023,
BOE-A-2023-4513; LO 1/2015, BOE-A-2015-3439; LO 1/2025, BOE-A-2025-76; RD 1512/2018,
BOE-A-2018-17995) unless marked as a constructed variant.

Run: python3 -m unittest discover -s tests/bill
"""

from __future__ import annotations

import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))

import bill_parse as bp  # noqa: E402
from bill_state import filter_texto  # noqa: E402

LJCA = "BOE-A-1998-16718"


def ops(sentence: str) -> list[tuple]:
    parsed, err = bp.parse_sentence(sentence)
    if err:
        raise AssertionError(f"unhandled: {err}")
    out = []
    for o in parsed:
        if o["op"] == "renumber_sub":
            out.append((o["op"], o["prov"], o["old"], o["new"]))
        elif o["op"] == "renumber_sec":
            out.append((o["op"], o["prov"], o["new"]))
        elif o["op"] == "structural_text":
            out.append((o["op"],))
        elif "path" in o:
            out.append((o["op"], o["prov"], o["path"]) + (("text",) if o.get("text_only") else ()))
        else:
            out.append((o["op"], o["prov"]))
    return out


class ModifyTests(unittest.TestCase):
    def test_whole_article(self):
        self.assertEqual(ops("Se modifica el artículo 102, que queda redactado como sigue:"),
                         [("replace", "a102", "")])

    def test_apartado_of_disposicion_adicional(self):
        self.assertEqual(ops("Se modifica el apartado 5 de la disposición adicional cuarta, que queda redactado como sigue:"),
                         [("replace", "da4", "5")])

    def test_several_apartados(self):
        self.assertEqual(ops("Se modifican los apartados 2 y 3 del artículo 5, que quedan redactados como sigue:"),
                         [("replace", "a5", "2"), ("replace", "a5", "3")])

    def test_ordinal_inside_apartado(self):
        self.assertEqual(ops("Se modifica el número 2.º del apartado 2 del artículo 82, que queda redactado como sigue:"),
                         [("replace", "a82", "2/2º")])

    def test_positional_paragraph_is_text_only(self):
        self.assertEqual(ops("Se modifica el tercer párrafo del apartado b) del artículo 475, que queda redactado como sigue:"),
                         [("replace", "a475", "b", "text")])
        self.assertEqual(ops("Se modifica el párrafo primero del artículo 33, que queda redactado como sigue:"),
                         [("replace", "a33", "", "text")])

    def test_word_numbers(self):
        self.assertEqual(ops("Se suprime la letra l) del apartado cuatro del artículo catorce."),
                         [("delete_sub", "a14", "4/l")])


class AddTests(unittest.TestCase):
    def test_modify_and_add_share_container(self):
        self.assertEqual(
            ops("Se modifica la letra m) y se añade una nueva letra n) en el apartado 1 del artículo 10, con la siguiente redacción:"),
            [("replace", "a10", "1/m"), ("add_sub", "a10", "1/n")])

    def test_new_apartado(self):
        self.assertEqual(ops("Se introduce un nuevo apartado 3 en el artículo 108, con la siguiente redacción:"),
                         [("add_sub", "a108", "3")])

    def test_new_article(self):
        self.assertEqual(ops("Se añade un nuevo artículo 87 bis, que queda redactado como sigue:"),
                         [("add_sec", "a87bis")])

    def test_number_existing_content(self):
        self.assertEqual(
            ops("Se numera el actual contenido del artículo 134 como apartado 1 y se añade un apartado 2, con la siguiente redacción:"),
            [("add_sub", "a134", "1"), ("add_sub", "a134", "2")])


class SuppressAndRenumberTests(unittest.TestCase):
    def test_sections_with_article_range(self):
        self.assertEqual(
            ops("Se suprimen las secciones 4.ª y 5.ª del capítulo III del título IV, integradas por los artículos 96 a 101."),
            [("suppress_sec", f"a{n}") for n in range(96, 102)])

    def test_structural_rewrite_and_suppression(self):
        self.assertEqual(
            ops("La sección 3.ª del capítulo III del título IV, integrada por los artículos 86 a 93, queda redactada "
                "de la siguiente forma, y se suprimen los artículos 94 y 95:"),
            [("structural_text",), ("suppress_sec", "a94"), ("suppress_sec", "a95")])

    def test_suppress_one_and_modify_other(self):
        self.assertEqual(
            ops("Se suprime el apartado 4 y se modifica el apartado 2 del artículo 9, que queda redactado de la siguiente forma:"),
            [("delete_sub", "a9", "4"), ("replace", "a9", "2")])

    def test_sin_contenido(self):
        self.assertEqual(
            ops("Se suprimen los artículos 29 bis y 31 bis y quedan sin contenido los artículos 40, 41, 42 y 43."),
            [("suppress_sec", k) for k in ("a29bis", "a31bis", "a40", "a41", "a42", "a43")])

    def test_suppress_letter_and_renumber_next(self):
        self.assertEqual(
            ops("Se suprime la letra e) del artículo 5, volviéndose a enumerar la actual letra f) como letra e), "
                "que queda redactada de la siguiente forma:"),
            [("delete_sub", "a5", "e"), ("renumber_sub", "a5", "f", "e"), ("replace", "a5", "e")])

    def test_renumber_then_add(self):
        self.assertEqual(
            ops("El apartado 2 del artículo 203 pasa a ser su apartado 3, y se introduce un nuevo apartado 2 con la siguiente redacción:"),
            [("renumber_sub", "a203", "2", "3"), ("add_sub", "a203", "2")])

    def test_article_renumbering(self):
        self.assertEqual(ops("Se renumera el artículo 786 bis, que pasa a ser artículo 787 bis sin alterar su contenido."),
                         [("renumber_sec", "a786bis", "a787bis")])


class ReplayRegressionTests(unittest.TestCase):
    """Forms that produced false positives when LO 7/2015 (BOE-A-2015-8167) was replayed."""

    def test_dotted_article_number(self):
        parsed, err = bp.parse_sentence("Se añade un apartado 4 al artículo 216 bis.3, con la siguiente redacción:")
        self.assertIsNone(err)
        self.assertEqual(parsed, [{"op": "add_sub", "prov": "a216bis", "path": "3/4",
                                   "alt_prov": "a216bis3", "alt_strip": "3"}])

    def test_renumber_absorbs_modified_unit(self):
        self.assertEqual(
            ops("Se suprime el apartado 2 y se modifica el apartado 3 del artículo 469 que pasa a ser apartado 2 "
                "y queda redactado como sigue:"),
            [("delete_sub", "a469", "2"), ("renumber_sub", "a469", "3", "2"), ("replace", "a469", "2")])

    def test_uppercase_letter_kept(self):
        self.assertEqual(ops("Se modifica la letra A) del apartado 3 del artículo 521, que queda redactada como sigue:"),
                         [("replace", "a521", "3/A")])

    def test_se_incluye_splits_clauses(self):
        self.assertEqual(
            ops("Se modifican los apartados 2 y 3 del artículo 561 y se incluye un nuevo apartado 4, con la siguiente redacción:"),
            [("replace", "a561", "2"), ("replace", "a561", "3"), ("add_sub", "a561", "4")])

    def test_dotted_apartado(self):
        self.assertEqual(ops("Se modifica el artículo 10.5, que queda redactado como sigue:"),  # constructed variant
                         [("replace", "a10", "5")])


class ReplayRegressionTests2018(unittest.TestCase):
    """Forms that produced false positives when RD 1512/2018 (BOE-A-2018-17995) was replayed."""

    def test_renumber_before_add(self):
        self.assertEqual(
            ops("Se modifica la letra h) y se añade una nueva letra r) al apartado 2 del artículo 10, pasando a "
                "denominarse con la letra s) la actual letra r), que quedan redactadas de la siguiente forma:"),
            [("replace", "a10", "2/h"), ("renumber_sub", "a10", "2/r", "2/s"), ("add_sub", "a10", "2/r"),
             ("replace", "a10", "2/s")])

    def test_compound_dotted_designation_unhandled(self):
        _, err = bp.parse_sentence(
            "Se modifica el primer párrafo del apartado Uno y el tercer párrafo del apartado Dos.1.1.º, del artículo "
            "26 bis, que quedan redactados de la siguiente forma:")
        self.assertEqual(err, "compound dotted designation (apartado Dos.1.1.º)")


class ReplayRegressionTests2015CP(unittest.TestCase):
    """Forms that produced false positives when LO 1/2015 (BOE-A-2015-3439) was replayed."""

    def test_numeral_unit_and_no_cross_inheritance(self):
        self.assertEqual(
            ops("Se modifica el apartado 1 y se añade un nuevo numeral 6.º en el apartado 2 del artículo 263, "
                "con la siguiente redacción:"),
            [("replace", "a263", "1"), ("add_sub", "a263", "2/6º")])

    def test_numerales(self):
        self.assertEqual(
            ops("Se modifican los numerales 3.º y 5.º del apartado 1 del artículo 130, que quedan redactados como sigue:"),
            [("replace", "a130", "1/3º"), ("replace", "a130", "1/5º")])


class ReplayRegressionTests2025(unittest.TestCase):
    """Forms that produced false positives when LO 1/2025 (BOE-A-2025-76) was replayed."""

    def test_renumber_without_unit_word(self):
        self.assertEqual(
            ops("Se añade un nuevo apartado 5 al artículo 439, de forma que el actual apartado 5 pasa a ser el 8, "
                "con la siguiente redacción:"),
            [("renumber_sub", "a439", "5", "8"), ("add_sub", "a439", "5"), ("replace", "a439", "8")])


class MissingSpaceTests(unittest.TestCase):
    def test_unit_glued_to_number(self):
        # LO 1/2025, art. 20.Quince, prints "del apartado1".
        self.assertEqual(
            ops("Se añaden dos nuevas letras i) y j) a la circunstancia 2.ª del apartado1 del artículo 795, "
                "que quedan redactadas como sigue:"),
            [("add_sub", "a795", "1/2ª/i"), ("add_sub", "a795", "1/2ª/j")])


class UnhandledTests(unittest.TestCase):
    def test_heading_only(self):
        _, err = bp.parse_sentence("Se modifica la rúbrica del Libro I, que pasa a denominarse:")
        self.assertIn("rúbrica", err)

    def test_term_substitution(self):
        _, err = bp.parse_sentence(
            "Todas las referencias contenidas en la Ley Orgánica 10/1995, de 23 de noviembre, del Código Penal, "
            "al término «minusvalía» se sustituyen por el término «discapacidad.»")
        self.assertEqual(err, "term substitution across the law")

    def test_structural_unit_without_articles(self):
        _, err = bp.parse_sentence("Queda derogado el Libro III de la Ley Orgánica 10/1995, de 23 de noviembre, del Código Penal.")
        self.assertIsNotNone(err)


class LawResolutionTests(unittest.TestCase):
    def test_corpus_law_by_number(self):
        self.assertEqual(bp.resolve_law("Modificación de la Ley 29/1998, de 13 de julio, reguladora de la "
                                        "Jurisdicción Contencioso-administrativa."), (LJCA, True))

    def test_law_outside_corpus(self):
        self.assertEqual(bp.resolve_law("Modificación de la Ley 15/2007, de 3 de julio, de Defensa de la Competencia."),
                         (None, True))

    def test_no_law(self):
        self.assertEqual(bp.resolve_law("Entrada en vigor."), (None, False))


class SegmentationTests(unittest.TestCase):
    """Constructed XML in the shape of a BOE `diario_boe` act (not linted as real text)."""

    XML = """<documento><texto>
<p class="articulo">Disposición final segunda. Modificación de la Ley 29/1998, de 13 de julio.</p>
<p class="parrafo">La Ley 29/1998, de 13 de julio, queda modificada en los siguientes términos:</p>
<p class="parrafo_2">Uno. Se modifica el artículo 102, que queda redactado como sigue:</p>
<p class="parrafo_2">«Artículo 102.</p>
<p class="parrafo">1. Texto (con paréntesis) del apartado.</p>
<p class="parrafo">2. Otro texto.»</p>
<p class="parrafo_2">Dos. Se suprime el artículo 103.</p>
<p class="articulo">Disposición final tercera. Entrada en vigor.</p>
<p class="parrafo">Esta ley entrará en vigor el día siguiente.</p>
</texto></documento>"""

    def test_accented_compound_label(self):
        m = bp.LABEL_RE.match("Ciento veintidós. Se modifica el artículo 235, que queda redactado como sigue:")
        self.assertEqual(m.group("label"), "Ciento veintidós")

    def test_instructions_and_quotes(self):
        disps = bp.parse_act(ET.fromstring(self.XML))
        self.assertEqual([d.site for d in disps], ["DF 2"])
        ins = disps[0].instructions
        self.assertEqual([i.site for i in ins], ["DF 2.Uno", "DF 2.Dos"])
        self.assertEqual(ins[0].law, LJCA)
        self.assertEqual(len(ins[0].quoted), 3)
        self.assertEqual(ins[1].ops, [{"op": "suppress_sec", "prov": "a103"}])


class StateFilterTests(unittest.TestCase):
    def test_keeps_versions_before_cutoff(self):
        xml = """<response><data><texto>
<bloque id="a1" tipo="precepto" titulo="Artículo 1">
  <version id_norma="X" fecha_vigencia="20000101"><p>old</p></version>
  <version id_norma="Y" fecha_vigencia="20200101"><p>new</p></version>
</bloque>
<bloque id="a2" tipo="precepto" titulo="Artículo 2">
  <version id_norma="Y" fecha_vigencia="20200101"><p>added later</p></version>
</bloque>
<bloque id="a3" tipo="precepto" titulo="Artículo 3" fecha_caducidad="20180101">
  <version id_norma="X" fecha_vigencia="20000101"><p>lapsed later</p></version>
</bloque>
</texto></data></response>"""
        with tempfile.TemporaryDirectory() as d:
            src, dst = Path(d) / "in.xml", Path(d) / "out.xml"
            src.write_text(xml, encoding="utf-8")
            filter_texto(src, dst, "20150101")
            root = ET.parse(dst).getroot()
            blocks = {b.get("id"): b for b in root.iter("bloque")}
            self.assertEqual(sorted(blocks), ["a1", "a3"])
            self.assertEqual([v.get("id_norma") for v in blocks["a1"].findall("version")], ["X"])
            self.assertIsNone(blocks["a3"].get("fecha_caducidad"))


if __name__ == "__main__":
    unittest.main()
