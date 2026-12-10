#!/usr/bin/env python3
"""Offline grounding check for TaxCalc (Ley 35/2006, IRPF).

Every statutory figure used by TaxCalc/Irpf.lean and TaxCalc/Liquidacion.lean is listed
below with:
  * the BOE block (article) that states it,
  * a verbatim quote that must appear in the version of that block in force for the target
    tax year (default 2026, taken from the cached consolidated XML in data/boe/), and
  * the Lean literal that encodes it, which must still appear in the Lean source.

The check fails when a quote is missing (the law changed or the figure was never there) or
when the Lean literal is missing (the code drifted from the table). It also lists blocks that
have a newer version effective after the target year, so a coming change is visible.

Usage:
  python3 tools/taxcalc_ground.py            # check tax year 2026
  python3 tools/taxcalc_ground.py --year 2027
  python3 tools/taxcalc_ground.py --table    # print the grounding table as Markdown
"""

from __future__ import annotations

import argparse
import html
import re
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LAW = "BOE-A-2006-20764"
XML = ROOT / "data" / "boe" / LAW / "texto.xml"
LEAN = {
    "Irpf": ROOT / "TaxCalc" / "Irpf.lean",
    "Liquidacion": ROOT / "TaxCalc" / "Liquidacion.lean",
}


@dataclass(frozen=True)
class Ground:
    name: str  # constant or rule in the model
    block: str  # BOE block id in texto.xml
    quote: str  # verbatim text (whitespace-normalized) in the in-force version
    lean_file: str  # key in LEAN
    lean: tuple[str, ...]  # literals that must appear in the Lean source


GROUNDS: list[Ground] = [
    # Art. 19.2 deductible work expenses
    Ground("Art. 19.2.a Social Security deductible", "a19",
           "a) Las cotizaciones a la Seguridad Social o a mutualidades generales obligatorias de funcionarios.",
           "Irpf", ("tp.grossWorkIncome - tp.socialSecurity",)),
    Ground("Art. 19.2.f other expenses 2.000 €", "a19",
           "f) En concepto de otros gastos distintos de los anteriores, 2.000 euros anuales.",
           "Irpf", ("euros 2000",)),
    Ground("Art. 19.2.f disabled active worker +3.500 €", "a19",
           "se incrementará dicha cuantía en 3.500 euros anuales", "Irpf", ("euros 3500",)),
    Ground("Art. 19.2.f assistance or ≥65 % +7.750 €", "a19",
           "Dicho incremento será de 7.750 euros anuales", "Irpf", ("euros 7750",)),
    Ground("Art. 19.2.f cap at gross minus other expenses", "a19",
           "tendrán como límite el rendimiento íntegro del trabajo una vez minorado por el resto de gastos deducibles",
           "Irpf", ("min raw (rendimientoNetoTrabajoPrevio tp)",)),
    # Art. 20 work income reduction (RDL 4/2024)
    Ground("Art. 20 cut-off 19.747,50 €", "a20",
           "rendimientos netos del trabajo inferiores a 19.747,5 euros", "Irpf", ("eurosCents 19747 50",)),
    Ground("Art. 20 non-work income ≤ 6.500 €", "a20",
           "distintas de las del trabajo superiores a 6.500 euros", "Irpf", ("euros 6500",)),
    Ground("Art. 20.a 7.302 € up to 14.852 €", "a20",
           "iguales o inferiores a 14.852 euros: 7.302 euros anuales.", "Irpf", ("euros 14852", "euros 7302")),
    Ground("Art. 20.b slope 1,75 up to 17.673,52 €", "a20",
           "iguales o inferiores a 17.673,52 euros: 7.302 euros menos el resultado de multiplicar por 1,75",
           "Irpf", ("eurosCents 17673 52", "* 175) / 100")),
    Ground("Art. 20.c 2.364,34 € slope 1,14", "a20",
           "2.364,34 euros menos el resultado de multiplicar por 1,14", "Irpf",
           ("eurosCents 2364 34", "* 114) / 100")),
    Ground("Art. 20 input = gross minus Art. 19.2.a-e", "a20",
           "minorar el rendimiento íntegro en los gastos previstos en las letras a), b), c), d) y e) del artículo 19.2",
           "Irpf", ("art20RawReduction (rendimientoNetoTrabajoPrevio tp)",)),
    Ground("Art. 20 result not negative", "a20",
           "el saldo resultante no podrá ser negativo", "Irpf", ("min (rendimientoNetoTrabajoPreArt20 tp)",)),
    # Arts. 56-60 personal and family minimum
    Ground("Art. 56.2 minimum to general base first, rest to savings", "a56",
           "éste formará parte de la base liquidable general por el importe de esta última y de la base liquidable del ahorro por el resto",
           "Irpf", ("min baseSav (mpf - baseGen)",)),
    Ground("Art. 57.1 taxpayer minimum 5.550 €", "a57",
           "con carácter general, de 5.550 euros anuales", "Irpf", ("euros 5550",)),
    Ground("Art. 57.2 age >65 +1.150 €, >75 +1.400 €", "a57",
           "edad superior a 65 años, el mínimo se aumentará en 1.150 euros anuales. Si la edad es superior a 75 años, el mínimo se aumentará adicionalmente en 1.400 euros anuales.",
           "Irpf", ("euros 1150", "euros 1400")),
    Ground("Art. 58.1 descendants 2.400/2.700/4.000/4.500 €", "a58",
           "2.400 euros anuales por el primero. 2.700 euros anuales por el segundo. 4.000 euros anuales por el tercero. 4.500 euros anuales por el cuarto y siguientes.",
           "Irpf", ("euros 2400", "euros 2700", "euros 4000", "euros 4500")),
    Ground("Art. 58.2 under 3 +2.800 €", "a58",
           "menor de tres años, el mínimo a que se refiere el apartado 1 anterior se aumentará en 2.800 euros anuales",
           "Irpf", ("euros 2800",)),
    Ground("Art. 59 ascendants 1.150 € (>65), +1.400 € (>75)", "a59",
           "El mínimo por ascendientes será de 1.150 euros anuales", "Irpf", ("over65 * euros 1150",)),
    Ground("Art. 59.2 ascendant >75 +1.400 €", "a59",
           "Cuando el ascendiente sea mayor de 75 años, el mínimo a que se refiere el apartado 1 anterior se aumentará en 1.400 euros anuales.",
           "Irpf", ("min over75 over65 * euros 1400",)),
    Ground("Art. 60.1 taxpayer disability 3.000 € / 9.000 €", "a60",
           "será de 3.000 euros anuales cuando sea una persona con discapacidad y 9.000 euros anuales",
           "Irpf", ("euros 3000", "euros 12000")),
    Ground("Art. 60.1 assistance +3.000 €", "a60",
           "Dicho mínimo se aumentará, en concepto de gastos de asistencia, en 3.000 euros anuales cuando acredite",
           "Irpf", ("euros 6000",)),
    # Scales: every row of the BOE tables
    Ground("Art. 63.1 state general scale (6 rows)", "a63",
           "0,00 0,00 12.450,00 9,50 12.450,00 1.182,75 7.750,00 12,00 20.200,00 2.112,75 15.000,00 15,00 "
           "35.200,00 4.362,75 24.800,00 18,50 60.000,00 8.950,75 240.000,00 22,50 300.000,00 62.950,75 En adelante 24,50",
           "Irpf", ("euros 12450),  rateBps := 950", "euros 300000), rateBps := 2250", "upTo := none,                rateBps := 2450")),
    Ground("Art. 65 scale (residents abroad) used as regional proxy", "a65",
           "las escalas aplicables serán la establecida en el apartado 1 del artículo 63 y la siguiente: "
           "Base liquidable – Hasta euros Cuota íntegra – Euros Resto base liquidable – Hasta euros Tipo aplicable – Porcentaje "
           "0,00 0,00 12.450,00 9,50 12.450,00 1.182,75 7.750,00 12,00 20.200,00 2.112,75 15.000,00 15,00 "
           "35.200,00 4.362,75 24.800,00 18,50 60.000,00 8.950,75 En adelante 22,50",
           "Irpf", ("upTo := none,               rateBps := 2250",)),
    Ground("Art. 74.1 regional scale is approved by each Comunidad Autónoma", "a74",
           "se le aplicarán los tipos de la escala autonómica del Impuesto que, conforme a lo previsto en la Ley 22/2009",
           "Irpf", ("autonomousScale    : RegionalScale",)),
    Ground("Art. 66.1 state savings scale (5 rows)", "a66",
           "0 0 6.000 9,5 6.000,00 570 44.000 10,5 50.000,00 5.190 150.000 11,5 200.000,00 22.440 100.000 13,5 300.000,00 35.940 En adelante 15",
           "Irpf", ("euros 6000),   rateBps := 950", "euros 300000), rateBps := 1350")),
    Ground("Art. 76 regional savings scale (5 rows)", "a76",
           "0 0 6.000 9,5 6.000,00 570 44.000 10,5 50.000,00 5.190 150.000 11,5 200.000,00 22.440 100.000 13,5 300.000,00 35.940 En adelante 15",
           "Irpf", ("escalaAutonomicaAhorro : List Bracket",)),
    # Art. 96 filing obligation
    Ground("Art. 96.2.a work income limit 22.000 €", "a96",
           "a) Rendimientos íntegros del trabajo, con el límite de 22.000 euros anuales.", "Irpf", ("euros 22000",)),
    Ground("Art. 96.2.b savings with withholding 1.600 €", "a96",
           "sometidos a retención o ingreso a cuenta, con el límite conjunto de 1.600 euros anuales", "Irpf", ("euros 1600",)),
    Ground("Art. 96.2.c imputed rents etc. 1.000 €", "a96",
           "demás ganancias patrimoniales derivadas de ayudas públicas, con el límite conjunto de 1.000 euros anuales",
           "Irpf", ("tp.otherGeneralIncome > euros 1000",)),
    Ground("Art. 96.2 never file below 1.000 € total", "a96",
           "así como ganancias patrimoniales, con el límite conjunto de 1.000 euros anuales y pérdidas patrimoniales de cuantía inferior a 500 euros",
           "Irpf", ("totalGross ≤ euros 1000",)),
    Ground("Art. 96.3 limit 15.876 € with more than one payer", "a96",
           "será de 15.876 euros para los contribuyentes que perciban rendimientos íntegros del trabajo en los siguientes supuestos: a) Cuando procedan de más de un pagador.",
           "Irpf", ("euros 15876",)),
    Ground("Art. 96.3.a.1.º second and later payers ≤ 1.500 €", "a96",
           "no supera en su conjunto la cantidad de 1.500 euros anuales", "Irpf", ("euros 1500",)),
    # DA 61.ª deduction (RDL 5/2026 wording, effective 2026)
    Ground("DA 61.ª cut-off 20.048,45 € and 6.500 € non-work income", "da-15",
           "inferiores a 20.048,45 euros anuales, siempre que no tengan rentas, excluidas las exentas, distintas de las del trabajo antes referidas, superiores a 6.500 euros",
           "Liquidacion", ("eurosCents 20048 45", "euros 6500")),
    Ground("DA 61.ª.a 590,89 € up to 17.094 €", "da-15",
           "iguales o inferiores a 17.094 euros anuales: 590,89 euros anuales.", "Liquidacion",
           ("euros 17094", "eurosCents 590 89")),
    Ground("DA 61.ª.b slope 0,2", "da-15",
           "590,89 euros menos el resultado de multiplicar por 0,2 la diferencia", "Liquidacion",
           ("(grossWork - euros 17094) / 5",)),
    Ground("DA 61.ª limit: proportional share of cuota íntegra", "da-15",
           "no podrá exceder de la parte de la suma de las cuotas íntegras estatal y autonómica que proporcionalmente corresponda a los rendimientos netos del trabajo",
           "Liquidacion", ("(r.totalTax * r.netWorkIncome) / (r.baseGeneral + r.baseSavings)",)),
]

_TAG = re.compile(r"<[^>]+>")
_WS = re.compile(r"\s+")
_VERSION = re.compile(r'<version\b([^>]*)>')
_ATTR = re.compile(r'(\w+)="([^"]*)"')
# Editorial matter that is not statutory text: amendment footnotes and "Redacción anterior"
# quotations of superseded wording (which would otherwise let a stale quote pass).
_NOTES = re.compile(r'<blockquote\b.*?</blockquote>|<p class="nota_pie[^"]*">.*?</p>', re.S)


def normalize(text: str) -> str:
    return _WS.sub(" ", html.unescape(_TAG.sub(" ", text))).strip()


def load_blocks(xml: str) -> dict[str, list[tuple[str, str, str]]]:
    """Map block id -> [(fecha_vigencia, id_norma, normalized text)] in document order."""
    blocks: dict[str, list[tuple[str, str, str]]] = {}
    for m in re.finditer(r'<bloque id="([^"]+)"[^>]*>(.*?)</bloque>', xml, re.S):
        bid, body = m.group(1), m.group(2)
        parts = _VERSION.split(body)
        # parts = [prefix, attrs1, body1, attrs2, body2, ...]
        versions = []
        for i in range(1, len(parts), 2):
            attrs = dict(_ATTR.findall(parts[i]))
            versions.append((attrs.get("fecha_vigencia", ""), attrs.get("id_norma", ""),
                             normalize(_NOTES.sub(" ", parts[i + 1]))))
        blocks[bid] = versions
    return blocks


def in_force(versions: list[tuple[str, str, str]], year: int) -> tuple[str, str, str] | None:
    """Latest version whose fecha_vigencia is on or before 31 December of `year`."""
    cutoff = f"{year}1231"
    candidates = [v for v in versions if v[0] and v[0] <= cutoff]
    return max(candidates, key=lambda v: v[0]) if candidates else None


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--year", type=int, default=2026, help="tax year whose statutory text is checked")
    ap.add_argument("--table", action="store_true", help="print the grounding table as Markdown")
    args = ap.parse_args()

    if not XML.exists():
        print(f"missing {XML.relative_to(ROOT)}; run tools/boe_fetch.py first", file=sys.stderr)
        return 2
    blocks = load_blocks(XML.read_text(encoding="utf-8"))
    lean_src = {k: p.read_text(encoding="utf-8") for k, p in LEAN.items()}

    failures: list[str] = []
    upcoming: set[str] = set()
    rows: list[tuple[str, str, str, str]] = []
    for g in GROUNDS:
        versions = blocks.get(g.block)
        if not versions:
            failures.append(f"{g.name}: block {g.block} not found")
            continue
        current = in_force(versions, args.year)
        if current is None:
            failures.append(f"{g.name}: block {g.block} has no version in force in {args.year}")
            continue
        status = "ok"
        if normalize(g.quote) not in current[2]:
            status = "QUOTE MISSING"
            failures.append(f"{g.name}: quote not in {g.block} ({current[1]}, vigencia {current[0]}): {g.quote!r}")
        missing = [lit for lit in g.lean if lit not in lean_src[g.lean_file]]
        if missing:
            status = "LEAN MISSING" if status == "ok" else status + " + LEAN MISSING"
            failures.append(f"{g.name}: Lean literal(s) not in TaxCalc/{g.lean_file}.lean: {missing}")
        later = [v for v in versions if v[0] > f"{args.year}1231"]
        if later:
            upcoming.add(f"{g.block}: new version {later[-1][1]} effective {later[-1][0]}")
        rows.append((g.name, g.block, f"{current[1]} ({current[0]})", status))

    if args.table:
        print("| Constant or rule | BOE block | Version in force | Status |")
        print("|---|---|---|---|")
        for r in rows:
            print(f"| {r[0]} | `{r[1]}` | {r[2]} | {r[3]} |")
    for note in sorted(upcoming):
        print(f"note: {note} (tax year {args.year} still uses the earlier text)")
    if failures:
        for f in failures:
            print(f"FAIL {f}", file=sys.stderr)
        print(f"{len(failures)} grounding failure(s) for tax year {args.year}", file=sys.stderr)
        return 1
    print(f"ok: {len(GROUNDS)} statutory figures grounded in {LAW} for tax year {args.year}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
