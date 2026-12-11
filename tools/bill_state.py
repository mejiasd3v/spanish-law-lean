#!/usr/bin/env python3
"""Rebuild the corpus as it stood before a given date, for BillLint retrospective replay.

The BOE consolidated XML in `data/boe/<id>/texto.xml` keeps every historical version of each
block (`<version id_norma=... fecha_vigencia=...>`). This tool keeps, for each block, only the
versions in force before the cut-off date, then runs the unchanged corpus pipeline on that view:

* `boe_parse.parse_law` parses provisions and subdivisions;
* `check.main` extracts the live cross-references (`refs.json`).

So the pre-amendment state uses the same parser and the same reference extractor as the live
corpus. Output goes to `build/bill_state/<YYYYMMDD>/` (`parsed/*.json`, `refs.json`).

Limits: the law-level status comes from the current metadata unless the derogation date is on or
after the cut-off; blocks that the BOE later removed from the consolidated XML entirely cannot be
recovered.

Usage:
    python3 tools/bill_state.py 20160722
"""

from __future__ import annotations

import contextlib
import io
import json
import shutil
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import boe_parse  # noqa: E402
import check  # noqa: E402
from corpus import PHASE1_LAWS  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "data" / "boe"
STATE_DIR = ROOT / "build" / "bill_state"


def filter_texto(src: Path, dst: Path, cutoff: str) -> None:
    """Write `src` to `dst` keeping, per block, only versions with `fecha_vigencia < cutoff`."""
    tree = ET.parse(src)
    root = tree.getroot()
    for parent in list(root.iter()):
        for b in list(parent):
            if b.tag != "bloque":
                continue
            vers = b.findall("version")
            keep = [v for v in vers if (v.get("fecha_vigencia") or "00000000") < cutoff]
            if not keep:
                parent.remove(b)
                continue
            for v in vers:
                if v not in keep:
                    b.remove(v)
            cad = b.get("fecha_caducidad", "")
            if cad and cad >= cutoff:  # still in force the day before the cut-off
                del b.attrib["fecha_caducidad"]
    tree.write(dst, encoding="utf-8", xml_declaration=True)


def filter_metadatos(src: Path, dst: Path, cutoff: str) -> None:
    """Mark a law in force when its derogation or exhaustion took effect on or after `cutoff`."""
    tree = ET.parse(src)
    m = tree.getroot().find(".//metadatos")
    if m is not None:
        derog = (m.findtext("fecha_derogacion") or "").strip()
        if derog and derog >= cutoff:
            for tag in ("estatus_derogacion", "vigencia_agotada"):
                el = m.find(tag)
                if el is not None:
                    el.text = "N"
    tree.write(dst, encoding="utf-8", xml_declaration=True)


def build_state(cutoff: str, force: bool = False) -> Path:
    """Build the corpus state in force on the day before `cutoff` (YYYYMMDD). Returns its dir."""
    out = STATE_DIR / cutoff
    if (out / "refs.json").exists() and not force:
        return out
    if out.exists():
        shutil.rmtree(out)
    raw = out / "raw"
    parsed = out / "parsed"
    parsed.mkdir(parents=True)
    for law in PHASE1_LAWS:
        src = DATA_DIR / law.boe_id
        dst = raw / law.boe_id
        dst.mkdir(parents=True)
        filter_texto(src / "texto.xml", dst / "texto.xml", cutoff)
        filter_metadatos(src / "metadatos.xml", dst / "metadatos.xml", cutoff)
        shutil.copy2(src / "analisis.xml", dst / "analisis.xml")

    saved = (boe_parse.DATA_DIR, check.PARSED_DIR, check.BUILD_DIR)
    try:
        boe_parse.DATA_DIR = raw
        for law in PHASE1_LAWS:
            d = boe_parse.parse_law(law.boe_id)
            (parsed / f"{law.boe_id}.json").write_text(json.dumps(d, ensure_ascii=False), encoding="utf-8")
        check.PARSED_DIR = parsed
        check.BUILD_DIR = out
        with contextlib.redirect_stdout(io.StringIO()):
            check.main()
    finally:
        boe_parse.DATA_DIR, check.PARSED_DIR, check.BUILD_DIR = saved
    shutil.rmtree(raw)
    return out


def main() -> int:
    if len(sys.argv) != 2 or not (len(sys.argv[1]) == 8 and sys.argv[1].isdigit()):
        print(__doc__)
        return 2
    out = build_state(sys.argv[1], force=True)
    refs = json.loads((out / "refs.json").read_text(encoding="utf-8"))
    print(f"State before {sys.argv[1]}: {len(refs)} live cross-references -> {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
