"""Registry of Spanish laws for EsLaw Phase 1 (Constitución + Core Codes + key repealed targets).

The pipeline also supports arbitrary BOE IDs (and full BOE Estatal corpus ingestion in Phase 3).
"""

from dataclasses import dataclass, field


@dataclass(frozen=True)
class LawSpec:
    code: str          # Short Lean module identifier, e.g. "CE", "CC", "CP"
    boe_id: str        # Official BOE identifier, e.g. "BOE-A-1978-31229"
    name: str          # Human-readable name
    module: str        # Lean module path under EsLaw, e.g. "Const.CE" or "Laws.CC"
    in_scope: bool = True  # False for already-repealed statutes kept as citation targets
    # Patterns (case-insensitive) used by ref_parse.py to resolve inter-law citations
    cite_patterns: tuple[str, ...] = field(default_factory=tuple)


PHASE1_LAWS: list[LawSpec] = [
    LawSpec(
        code="CE",
        boe_id="BOE-A-1978-31229",
        name="Constitución Española",
        module="Const.CE",
        cite_patterns=(
            r"\bConstitución\s+Española\b",
            r"\bla\s+Constitución\b",
            # "artículo 149.1 de la Constitución": the qualifier text starts after "de la"
            r"^Constituci[óo]n\b",
        ),
    ),
    LawSpec(
        code="CC",
        boe_id="BOE-A-1889-4763",
        name="Código Civil",
        module="Laws.CC",
        cite_patterns=(
            r"\bCódigo\s+Civil\b",
        ),
    ),
    LawSpec(
        code="CP",
        boe_id="BOE-A-1995-25444",
        name="Código Penal (LO 10/1995)",
        module="Laws.CP",
        cite_patterns=(
            r"\bCódigo\s+Penal\b",
            r"\bLey\s+Orgánica\s+10/1995\b",
        ),
    ),
    LawSpec(
        code="LEC",
        boe_id="BOE-A-2000-323",
        name="Ley de Enjuiciamiento Civil (Ley 1/2000)",
        module="Laws.LEC",
        cite_patterns=(
            r"\bLey\s+de\s+Enjuiciamiento\s+Civil\b",
            r"\bLey\s+1/2000\b",
        ),
    ),
    LawSpec(
        code="LECrim",
        boe_id="BOE-A-1882-6036",
        name="Ley de Enjuiciamiento Criminal",
        module="Laws.LECrim",
        cite_patterns=(
            r"\bLey\s+de\s+Enjuiciamiento\s+Criminal\b",
        ),
    ),
    LawSpec(
        code="LPACAP",
        boe_id="BOE-A-2015-10565",
        name="Ley 39/2015, del Procedimiento Administrativo Común (LPACAP)",
        module="Laws.LPACAP",
        cite_patterns=(
            r"\bLey\s+39/2015\b",
            r"\bLey\s+del\s+Procedimiento\s+Administrativo\s+Com[úu]n\s+de\s+las\s+Administraciones\s+P[úu]blicas\b",
        ),
    ),
    LawSpec(
        code="LRJSP",
        boe_id="BOE-A-2015-10566",
        name="Ley 40/2015, de Régimen Jurídico del Sector Público (LRJSP)",
        module="Laws.LRJSP",
        cite_patterns=(
            r"\bLey\s+40/2015\b",
            r"\bLey\s+de\s+R[ée]gimen\s+Jur[íi]dico\s+del\s+Sector\s+P[úu]blico\b",
        ),
    ),
    LawSpec(
        code="ET",
        boe_id="BOE-A-2015-11430",
        name="Estatuto de los Trabajadores (RDL 2/2015)",
        module="Laws.ET",
        cite_patterns=(
            r"\bEstatuto\s+de\s+los\s+Trabajadores\b",
            r"\bReal\s+Decreto\s+Legislativo\s+2/2015\b",
        ),
    ),
    LawSpec(
        code="LGT",
        boe_id="BOE-A-2003-23186",
        name="Ley 58/2003, General Tributaria (LGT)",
        module="Laws.LGT",
        cite_patterns=(
            r"\bLey\s+General\s+Tributaria\b",
            r"\bLey\s+58/2003\b",
        ),
    ),
    LawSpec(
        code="LCSP",
        boe_id="BOE-A-2017-12902",
        name="Ley 9/2017, de Contratos del Sector Público (LCSP)",
        module="Laws.LCSP",
        cite_patterns=(
            r"\bLey\s+de\s+Contratos\s+del\s+Sector\s+Público\b",
            r"\bLey\s+9/2017\b",
        ),
    ),
    LawSpec(
        code="LOPDGDD",
        boe_id="BOE-A-2018-16673",
        name="LO 3/2018, de Protección de Datos Personales y Garantía de los Derechos Digitales",
        module="Laws.LOPDGDD",
        cite_patterns=(
            r"\bLey\s+Orgánica\s+3/2018\b",
        ),
    ),
    LawSpec(
        code="LJCA",
        boe_id="BOE-A-1998-16718",
        name="Ley 29/1998, reguladora de la Jurisdicción Contencioso-Administrativa",
        module="Laws.LJCA",
        cite_patterns=(
            r"\bLey\s+29/1998\b",
        ),
    ),
    LawSpec(
        code="LOPJ",
        boe_id="BOE-A-1985-12666",
        name="LO 6/1985, del Poder Judicial (LOPJ)",
        module="Laws.LOPJ",
        cite_patterns=(
            r"\bLey\s+Orgánica\s+del\s+Poder\s+Judicial\b",
            r"\bLey\s+Orgánica\s+6/1985\b",
        ),
    ),
    LawSpec(
        code="LOTC",
        boe_id="BOE-A-1979-23709",
        name="LO 2/1979, del Tribunal Constitucional (LOTC)",
        module="Laws.LOTC",
        cite_patterns=(
            r"\bLey\s+Orgánica\s+del\s+Tribunal\s+Constitucional\b",
            r"\bLey\s+Orgánica\s+2/1979\b",
        ),
    ),
    LawSpec(
        code="LGob",
        boe_id="BOE-A-1997-25336",
        name="Ley 50/1997, del Gobierno",
        module="Laws.LGob",
        cite_patterns=(
            r"\bLey\s+50/1997\b",
        ),
    ),
    # Spanish Tax Pack (15 consolidated tax statutes & implementing regulations, alongside LGT above)
    LawSpec(
        code="IRPF",
        boe_id="BOE-A-2006-20764",
        name="Ley 35/2006, del Impuesto sobre la Renta de las Personas Físicas (IRPF)",
        module="Laws.IRPF",
        cite_patterns=(
            r"\bLey\s+35/2006\b",
            r"\bLey\s+del\s+Impuesto\s+sobre\s+la\s+Renta\s+de\s+las\s+Personas\s+F[íi]sicas\b",
            r"\bLIRPF\b",
        ),
    ),
    LawSpec(
        code="RIRPF",
        boe_id="BOE-A-2007-6820",
        name="RD 439/2007, Reglamento del Impuesto sobre la Renta de las Personas Físicas (RIRPF)",
        module="Laws.RIRPF",
        cite_patterns=(
            r"\bReal\s+Decreto\s+439/2007\b",
            r"\bReglamento\s+del\s+Impuesto\s+sobre\s+la\s+Renta\s+de\s+las\s+Personas\s+F[íi]sicas\b",
        ),
    ),
    LawSpec(
        code="IVA",
        boe_id="BOE-A-1992-28740",
        name="Ley 37/1992, del Impuesto sobre el Valor Añadido (IVA)",
        module="Laws.IVA",
        cite_patterns=(
            r"\bLey\s+37/1992\b",
            r"\bLey\s+del\s+Impuesto\s+sobre\s+el\s+Valor\s+A[ñn]adido\b",
        ),
    ),
    LawSpec(
        code="RIVA",
        boe_id="BOE-A-1992-28925",
        name="RD 1624/1992, Reglamento del Impuesto sobre el Valor Añadido (RIVA)",
        module="Laws.RIVA",
        cite_patterns=(
            r"\bReal\s+Decreto\s+1624/1992\b",
            r"\bReglamento\s+del\s+Impuesto\s+sobre\s+el\s+Valor\s+A[ñn]adido\b",
        ),
    ),
    LawSpec(
        code="IS",
        boe_id="BOE-A-2014-12328",
        name="Ley 27/2014, del Impuesto sobre Sociedades (IS)",
        module="Laws.IS",
        cite_patterns=(
            r"\bLey\s+27/2014\b",
            r"\bLey\s+del\s+Impuesto\s+sobre\s+Sociedades\b",
        ),
    ),
    LawSpec(
        code="RIS",
        boe_id="BOE-A-2015-7771",
        name="RD 634/2015, Reglamento del Impuesto sobre Sociedades (RIS)",
        module="Laws.RIS",
        cite_patterns=(
            r"\bReal\s+Decreto\s+634/2015\b",
            r"\bReglamento\s+del\s+Impuesto\s+sobre\s+Sociedades\b",
        ),
    ),
    LawSpec(
        code="IP",
        boe_id="BOE-A-1991-14392",
        name="Ley 19/1991, del Impuesto sobre el Patrimonio (IP)",
        module="Laws.IP",
        cite_patterns=(
            r"\bLey\s+19/1991\b",
            r"\bLey\s+del\s+Impuesto\s+sobre\s+el\s+Patrimonio\b",
        ),
    ),
    LawSpec(
        code="ISD",
        boe_id="BOE-A-1987-28141",
        name="Ley 29/1987, del Impuesto sobre Sucesiones y Donaciones (ISD)",
        module="Laws.ISD",
        cite_patterns=(
            r"\bLey\s+29/1987\b",
            r"\bLey\s+del\s+Impuesto\s+sobre\s+Sucesiones\s+y\s+Donaciones\b",
        ),
    ),
    LawSpec(
        code="ITPAJD",
        boe_id="BOE-A-1993-25359",
        name="RDL 1/1993, Texto Refundido del ITP y AJD",
        module="Laws.ITPAJD",
        cite_patterns=(
            r"\bReal\s+Decreto\s+Legislativo\s+1/1993\b",
            r"\bImpuesto\s+sobre\s+Transmisiones\s+Patrimoniales\s+y\s+Actos\s+Jur[íi]dicos\s+Documentados\b",
        ),
    ),
    LawSpec(
        code="IRNR",
        boe_id="BOE-A-2004-4527",
        name="RDL 5/2004, Texto Refundido del IRNR",
        module="Laws.IRNR",
        cite_patterns=(
            r"\bReal\s+Decreto\s+Legislativo\s+5/2004\b",
            r"\bLey\s+del\s+Impuesto\s+sobre\s+la\s+Renta\s+de\s+no\s+Residentes\b",
        ),
    ),
    LawSpec(
        code="IIEE",
        boe_id="BOE-A-1992-28741",
        name="Ley 38/1992, de Impuestos Especiales (IIEE)",
        module="Laws.IIEE",
        cite_patterns=(
            r"\bLey\s+38/1992\b",
            r"\bLey\s+de\s+Impuestos\s+Especiales\b",
        ),
    ),
    LawSpec(
        code="RGAT",
        boe_id="BOE-A-2007-15984",
        name="RD 1065/2007, Reglamento General de las actuaciones y procedimientos de gestión e inspección tributaria (RGAT)",
        module="Laws.RGAT",
        cite_patterns=(
            r"\bReal\s+Decreto\s+1065/2007\b",
            r"\bReglamento\s+General\s+de\s+las\s+actuaciones\s+y\s+(?:los\s+)?procedimientos?\s+de\s+gesti[óo]n\s+e\s+inspecci[óo]n\s+tributaria",
        ),
    ),
    LawSpec(
        code="RGR",
        boe_id="BOE-A-2005-14803",
        name="RD 939/2005, Reglamento General de Recaudación (RGR)",
        module="Laws.RGR",
        cite_patterns=(
            r"\bReal\s+Decreto\s+939/2005\b",
            r"\bReglamento\s+General\s+de\s+Recaudaci[óo]n\b",
        ),
    ),
    LawSpec(
        code="RGRST",
        boe_id="BOE-A-2004-18398",
        name="RD 2063/2004, Reglamento General del Régimen Sancionador Tributario (RGRST)",
        module="Laws.RGRST",
        cite_patterns=(
            r"\bReal\s+Decreto\s+2063/2004\b",
        ),
    ),
    LawSpec(
        code="RGRVA",
        boe_id="BOE-A-2005-8662",
        name="RD 520/2005, Reglamento General de revisión en vía administrativa (RGRVA)",
        module="Laws.RGRVA",
        cite_patterns=(
            r"\bReal\s+Decreto\s+520/2005\b",
        ),
    ),
    # Repealed pillar statutes kept as inactive target nodes so active laws citing them are proved stale
    LawSpec(
        code="LRJPAC1992",
        boe_id="BOE-A-1992-26318",
        name="Ley 30/1992, LRJPAC (DEROGADA por Ley 39/2015)",
        module="Laws.LRJPAC1992",
        in_scope=False,
        cite_patterns=(
            r"\bLey\s+30/1992\b",
        ),
    ),
    LawSpec(
        code="LOPD1999",
        boe_id="BOE-A-1999-23750",
        name="LO 15/1999, LOPD (parcialmente derogada por LO 3/2018)",
        module="Laws.LOPD1999",
        in_scope=False,
        cite_patterns=(
            r"\bLey\s+Orgánica\s+15/1999\b",
        ),
    ),
]

BY_CODE = {law.code: law for law in PHASE1_LAWS}
BY_BOE_ID = {law.boe_id: law for law in PHASE1_LAWS}


def boe_date(fecha_actualizacion: str) -> str:
    """BOE `fecha_actualizacion` (`20261104T091715Z`) -> `2026-11-04`; empty if absent."""
    s = (fecha_actualizacion or "").strip()
    return f"{s[0:4]}-{s[4:6]}-{s[6:8]}" if len(s) >= 8 and s[:8].isdigit() else ""


def load_parsed_laws(parsed_dir) -> dict[str, dict]:
    """Load build/parsed/<BOE-ID>.json for every registry law, keyed and ordered by BOE id.

    Generated outputs must depend only on the registry and the cached BOE snapshot, so stray
    files left in build/parsed/ (for example from parsing an unregistered BOE id) are ignored.
    """
    import json
    import sys
    from pathlib import Path

    parsed_dir = Path(parsed_dir)
    laws: dict[str, dict] = {}
    missing: list[str] = []
    for boe_id in sorted(BY_BOE_ID):
        path = parsed_dir / f"{boe_id}.json"
        if not path.exists():
            missing.append(boe_id)
            continue
        laws[boe_id] = json.loads(path.read_text(encoding="utf-8"))
    if missing:
        raise FileNotFoundError(
            f"Missing parsed laws in {parsed_dir}: {', '.join(missing)}. Run tools/boe_parse.py first."
        )
    stray = sorted(p.stem for p in parsed_dir.glob("*.json") if p.stem not in BY_BOE_ID)
    if stray:
        print(f"Ignoring {len(stray)} unregistered parsed file(s): {', '.join(stray)}", file=sys.stderr)
    return laws
