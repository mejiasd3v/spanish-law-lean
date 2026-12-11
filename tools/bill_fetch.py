#!/usr/bin/env python3
"""Fetch active Spanish *Proyectos de Ley* metadata for `BillLint/`.

Primary source:
  Congreso de los Diputados Open Data (`https://www.congreso.es/es/opendata/iniciativas`),
  auto-discovering JSON/XML/CSV links for *Proyectos de Ley*.

Automatic fallback:
  If `congreso.es` blocks automated requests (e.g. Akamai EdgeSuite HTTP 403) or is
  unavailable, falls back to the official Cortes Generales / Senado Open Data XML feed
  (`https://www.senado.es/web/ficopendataservlet?tipoFich=9&legis=15`, indexed on
  `datos.gob.es`), downloading XV Legislatura *Proyectos de Ley* (`tipoExpediente=621`)
  and enriching them with per-expediente metadata XML (`tipoFich=3`).

Offline/manual mode:
  Pass `--from-file path/to/ProyectosDeLey.{json,xml,csv}` to parse a locally downloaded
  Congreso Open Data export directly.

Usage:
    python3 tools/bill_fetch.py
    python3 tools/bill_fetch.py --include-proposiciones
    python3 tools/bill_fetch.py --from-file ~/Downloads/ProyectosDeLey.json
    python3 tools/bill_fetch.py --out build/congreso_bills.json
"""

from __future__ import annotations

import argparse
import csv
import io
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

CONGRESO_OPENDATA_URL = "https://www.congreso.es/es/opendata/iniciativas"
SENADO_BASE_URL = "https://www.senado.es"
SENADO_OPENDATA_URL = (
    "https://www.senado.es/web/ficopendataservlet?tipoFich=9&legis={legis}"
)
DEFAULT_OUT = Path(__file__).resolve().parent.parent / "build" / "congreso_bills.json"

HTTP_HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
        "(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"
    ),
    "Accept": "application/json, application/xml, text/xml, text/html, */*;q=0.8",
    "Accept-Language": "es-ES,es;q=0.9,en;q=0.8",
}

CLOSED_STATUS_RE = re.compile(
    r"\b(aprobado|aprobada|rechazado|rechazada|retirado|retirada|"
    r"caducado|caducada|deca[ií]do|deca[ií]da|concluido|concluida|"
    r"publicado|publicada|cerrado|cerrada|sancionado|vetado|veto|"
    r"tramitado|tramitada)\b",
    re.IGNORECASE,
)

SENADO_TIPO_LABELS = {
    "621": "Proyecto de Ley",
    "622": "Proposición de Ley (Congreso)",
    "624": "Proposición de Ley Orgánica",
    "620": "Proposición de Ley (Senado)",
    "625": "Proposición de Ley de CC.AA.",
    "600": "Reforma Constitucional",
}


def http_get(url: str, timeout: int = 25) -> bytes:
    req = urllib.request.Request(url, headers=HTTP_HEADERS)
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read()


def is_active_status(status: str) -> bool:
    if not status:
        return True
    return CLOSED_STATUS_RE.search(status) is None


def clean_text(text: str | None) -> str:
    if not text:
        return ""
    return re.sub(r"\s+", " ", text).strip()


# ---------------------------------------------------------------------------
# Congreso de los Diputados Open Data discovery & parsers (JSON / XML / CSV)
# ---------------------------------------------------------------------------


def discover_congreso_feeds(html: str, base_url: str) -> list[tuple[str, str]]:
    """Extract (format, absolute_url) candidates for Proyectos de Ley from Congreso HTML."""
    hrefs = re.findall(r"""href\s*=\s*["']([^"']+)["']""", html, re.IGNORECASE)
    ranked: list[tuple[int, str, str]] = []
    seen: set[str] = set()
    for href in hrefs:
        abs_url = urllib.parse.urljoin(base_url, href)
        if abs_url in seen:
            continue
        low = abs_url.lower()
        fmt = ""
        if low.endswith(".json") or ".json?" in low:
            fmt = "json"
        elif low.endswith(".xml") or ".xml?" in low:
            fmt = "xml"
        elif low.endswith(".csv") or ".csv?" in low:
            fmt = "csv"
        if not fmt:
            continue
        seen.add(abs_url)
        # Prefer ProyectosDeLey feeds and JSON > XML > CSV
        score = 0
        if "proyecto" in low:
            score += 100
        elif "iniciativa" in low:
            score += 30
        if fmt == "json":
            score += 3
        elif fmt == "xml":
            score += 2
        else:
            score += 1
        ranked.append((score, fmt, abs_url))
    ranked.sort(key=lambda t: t[0], reverse=True)
    return [(fmt, u) for _, fmt, u in ranked]


def normalize_congreso_record(raw: dict[str, Any]) -> dict[str, Any]:
    """Normalize a Congreso Open Data JSON/XML/CSV row into the common schema."""
    ci = {k.upper(): v for k, v in raw.items()}

    def pick(*keys: str) -> str:
        for k in keys:
            val = ci.get(k)
            if val is not None and str(val).strip():
                return clean_text(str(val))
        return ""

    expediente = pick("NUMEXPEDIENTE", "EXPEDIENTE", "NUMERO", "ID")
    titulo = pick("OBJETO", "TITULO", "DESCRIPCION")
    situacion = pick("SITUACIONACTUAL", "SITUACION", "ESTADO", "TRAMITACION")
    fecha = pick("FECHAPRESENTACION", "FECHA", "FECHACALIFICACION")
    comision = pick("COMISIONCOMPETENTE", "COMISION", "ORGANOCOMPETENTE")
    tipo = pick("TIPO", "TIPOINICIATIVA") or "Proyecto de Ley"
    legislatura = pick("LEGISLATURA") or "15"
    url = pick("URL", "ENLACE", "ENLACESBOCG", "URLPAGINA")
    return {
        "expediente": expediente,
        "tipo": tipo,
        "titulo": titulo,
        "situacion": situacion or "En tramitación",
        "active": is_active_status(situacion),
        "fecha_presentacion": fecha,
        "comision": comision,
        "legislatura": legislatura,
        "url": url,
        "xml_url": "",
        "enmiendas_xml_url": "",
        "chamber": "Congreso de los Diputados",
    }


def parse_congreso_bytes(data: bytes, fmt: str) -> list[dict[str, Any]]:
    text = data.decode("utf-8-sig", errors="replace")
    fmt = fmt.lower()
    if fmt == "json":
        payload = json.loads(text)
        if isinstance(payload, list):
            rows = payload
        elif isinstance(payload, dict):
            rows = next((v for v in payload.values() if isinstance(v, list)), [])
        else:
            rows = []
        return [normalize_congreso_record(r) for r in rows if isinstance(r, dict)]

    if fmt == "csv":
        sample = text[:2048]
        dialect = csv.Sniffer().sniff(sample, delimiters=";,\t") if sample else csv.excel
        reader = csv.DictReader(io.StringIO(text), dialect=dialect)
        return [normalize_congreso_record(dict(row)) for row in reader if row]

    if fmt == "xml":
        root = ET.fromstring(data)
        bills: list[dict[str, Any]] = []
        for elem in root:
            row = {child.tag: clean_text(child.text) for child in elem}
            if row:
                bills.append(normalize_congreso_record(row))
        return bills

    raise ValueError(f"Unsupported format: {fmt}")


def try_fetch_congreso() -> tuple[list[dict[str, Any]], str] | tuple[None, str]:
    """Attempt to discover and download active Proyectos de Ley from congreso.es."""
    try:
        html_bytes = http_get(CONGRESO_OPENDATA_URL, timeout=20)
    except urllib.error.HTTPError as exc:
        return None, f"HTTP {exc.code} ({exc.reason}) from {CONGRESO_OPENDATA_URL}"
    except (urllib.error.URLError, TimeoutError, OSError) as exc:
        return None, f"Network error from {CONGRESO_OPENDATA_URL}: {exc}"

    html = html_bytes.decode("utf-8", errors="replace")
    candidates = discover_congreso_feeds(html, CONGRESO_OPENDATA_URL)
    if not candidates:
        return None, f"No JSON/XML/CSV feed links found at {CONGRESO_OPENDATA_URL}"

    last_err = ""
    for fmt, feed_url in candidates[:6]:
        try:
            payload = http_get(feed_url, timeout=30)
            bills = parse_congreso_bytes(payload, fmt)
            if bills:
                return bills, feed_url
        except Exception as exc:  # noqa: BLE001
            last_err = f"{feed_url}: {exc}"
    return None, f"Failed to parse Congreso feeds ({last_err})"


# ---------------------------------------------------------------------------
# Cortes Generales / Senado Open Data XML fallback (datos.gob.es)
# ---------------------------------------------------------------------------


def enrich_senado_bill(bill: dict[str, Any]) -> None:
    """Fetch per-expediente XML (`tipoFich=3`) to populate situacion, fecha, and comision."""
    xml_url = bill.get("xml_url")
    if not xml_url:
        return
    try:
        raw = http_get(xml_url, timeout=15)
        root = ET.fromstring(raw)
        cab = root.find("datosCabecera")
        if cab is None:
            return
        situacion = clean_text(cab.findtext("situacion"))
        fecha = clean_text(cab.findtext("fechaPresentacion"))
        tipo = clean_text(cab.findtext("tipo"))
        procedimiento = clean_text(cab.findtext("procedimiento"))
        comisiones = [
            clean_text(el.text)
            for el in cab.findall("./organosCompetentes/organoCompetente")
            if clean_text(el.text)
        ]
        if situacion:
            bill["situacion"] = situacion
            bill["active"] = is_active_status(situacion)
        if fecha:
            bill["fecha_presentacion"] = fecha
        if tipo:
            bill["tipo"] = tipo.rstrip(".")
        if procedimiento:
            bill["procedimiento"] = procedimiento
        if comisiones:
            bill["comision"] = "; ".join(comisiones)
    except Exception:  # noqa: BLE001
        # Leave base metadata intact if an individual detail XML request fails
        pass


def fetch_senado_bills(
    legis: int = 15,
    include_proposiciones: bool = False,
    fetch_details: bool = True,
    max_details: int = 25,
) -> tuple[list[dict[str, Any]], str]:
    url = SENADO_OPENDATA_URL.format(legis=legis)
    raw = http_get(url, timeout=30)
    root = ET.fromstring(raw)

    allowed_tipos = {"621"}
    if include_proposiciones:
        allowed_tipos.update({"622", "624", "620", "625", "600"})

    bills: list[dict[str, Any]] = []
    for elem in root.findall("iniciativa"):
        tipo_code = clean_text(elem.findtext("tipoExpediente"))
        if tipo_code not in allowed_tipos:
            continue
        num_exp = clean_text(elem.findtext("numeroExpediente"))
        expediente = f"{tipo_code}/{num_exp}"
        titulo = clean_text(elem.findtext("titulo"))
        # Strip trailing "(621/000001)" duplicate tag from title
        titulo = re.sub(r"\s*\(\d+/\d+\)\s*$", "", titulo)
        rel_page = clean_text(elem.findtext("urlPagina"))
        page_url = urllib.parse.urljoin(SENADO_BASE_URL, rel_page) if rel_page else ""

        fich_url = clean_text(elem.findtext("./fichero/fichUrl"))
        xml_url = urllib.parse.urljoin(SENADO_BASE_URL, fich_url) if fich_url else ""

        enm_url = clean_text(
            elem.findtext("./listaEnmiendas/fichGenEnmiendas/fichUrlEnmiendas")
        )
        enm_abs = urllib.parse.urljoin(SENADO_BASE_URL, enm_url) if enm_url else ""

        bills.append(
            {
                "expediente": expediente,
                "tipo": SENADO_TIPO_LABELS.get(tipo_code, f"Iniciativa {tipo_code}"),
                "titulo": titulo,
                "situacion": "En tramitación (pendiente de detalle)",
                "active": True,
                "fecha_presentacion": "",
                "comision": "",
                "legislatura": str(legis),
                "url": page_url,
                "xml_url": xml_url,
                "enmiendas_xml_url": enm_abs,
                "chamber": "Cortes Generales (Senado Open Data)",
            }
        )

    if fetch_details and bills:
        # Enrich the newest bills first (highest numeroExpediente are most recent)
        targets = bills[-max_details:]
        for bill in targets:
            enrich_senado_bill(bill)
            time.sleep(0.05)

    return bills, url


# ---------------------------------------------------------------------------
# CLI & summary output
# ---------------------------------------------------------------------------


def truncate(text: str, width: int) -> str:
    if len(text) <= width:
        return text
    return text[: width - 1].rstrip() + "…"


def print_summary(payload: dict[str, Any], out_path: Path, show_all: bool = False) -> None:
    bills: list[dict[str, Any]] = payload["bills"]
    active = [b for b in bills if b.get("active", True)]
    shown = bills if show_all else (active if active else bills[-10:])

    print(f"Source      : {payload['source']}")
    print(f"Feed URL    : {payload['source_url']}")
    if payload.get("congreso_note"):
        print(f"Congreso    : {payload['congreso_note']}")
    print(f"Legislatura : {payload['legislatura']}")
    print(f"Bills total : {len(bills)} (active in progress: {len(active)})")
    print(f"Saved JSON  : {out_path}")
    print()

    if not shown:
        print("No bills found.")
        return

    header = "Active Proyectos de Ley ready for BillLint" if (active and not show_all) else "Recent Proyectos de Ley (XV Legislatura)"
    print(f"=== {header} ({len(shown)} shown) ===")
    print(f"{'Expediente':<12}  {'Fecha':<12}  {'Estado':<28}  Título")
    print("-" * 105)
    for b in shown:
        exp = b.get("expediente", "-")
        fecha = b.get("fecha_presentacion", "-") or "-"
        estado = truncate(b.get("situacion", "-") or "-", 28)
        titulo = truncate(b.get("titulo", ""), 65)
        print(f"{exp:<12}  {fecha:<12}  {estado:<28}  {titulo}")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Discover and download Spanish Proyectos de Ley metadata for BillLint."
    )
    parser.add_argument(
        "--out",
        type=Path,
        default=DEFAULT_OUT,
        help=f"Output JSON file (default: {DEFAULT_OUT})",
    )
    parser.add_argument(
        "--from-file",
        type=Path,
        default=None,
        help="Parse a locally downloaded Congreso Open Data JSON/XML/CSV file instead of fetching.",
    )
    parser.add_argument(
        "--legis",
        type=int,
        default=15,
        help="Legislatura number for Senado Open Data fallback (default: 15).",
    )
    parser.add_argument(
        "--include-proposiciones",
        action="store_true",
        help="Also include Proposiciones de Ley (types 620/622/624/625) in Senado fallback.",
    )
    parser.add_argument(
        "--no-details",
        action="store_true",
        help="Skip per-expediente detail XML enrichment when using Senado fallback.",
    )
    parser.add_argument(
        "--all",
        action="store_true",
        help="Print all fetched bills in the summary table, not only active ones.",
    )
    args = parser.parse_args()

    congreso_note = ""
    if args.from_file is not None:
        if not args.from_file.exists():
            print(f"Error: file not found: {args.from_file}", file=sys.stderr)
            return 1
        ext = args.from_file.suffix.lstrip(".").lower()
        if ext not in {"json", "xml", "csv"}:
            print(f"Error: unsupported file extension '.{ext}' (expected json/xml/csv)", file=sys.stderr)
            return 1
        bills = parse_congreso_bytes(args.from_file.read_bytes(), ext)
        source = "Congreso de los Diputados Open Data (local file)"
        source_url = str(args.from_file.resolve())
    else:
        bills_or_none, info = try_fetch_congreso()
        if bills_or_none is not None:
            bills = bills_or_none
            source = "Congreso de los Diputados Open Data"
            source_url = info
        else:
            congreso_note = (
                f"Direct fetch blocked/unavailable ({info}); "
                "using official Cortes Generales / Senado Open Data fallback."
            )
            try:
                bills, source_url = fetch_senado_bills(
                    legis=args.legis,
                    include_proposiciones=args.include_proposiciones,
                    fetch_details=not args.no_details,
                )
                source = "Cortes Generales / Senado Open Data (datos.gob.es)"
            except Exception as exc:  # noqa: BLE001
                print(
                    f"Warning: both Congreso ({info}) and Senado fallback ({exc}) failed.",
                    file=sys.stderr,
                )
                bills = []
                source = "offline (no feed reachable)"
                source_url = CONGRESO_OPENDATA_URL

    active_count = sum(1 for b in bills if b.get("active", True))
    payload: dict[str, Any] = {
        "fetched_at": datetime.now(timezone.utc).isoformat(),
        "source": source,
        "source_url": source_url,
        "congreso_endpoint": CONGRESO_OPENDATA_URL,
        "congreso_note": congreso_note,
        "legislatura": str(args.legis),
        "total_bills": len(bills),
        "active_bills": active_count,
        "bills": bills,
    }

    # Keep the BillLint replay summary written by `tools/bill_review.py`.
    if args.out.exists():
        try:
            previous = json.loads(args.out.read_text(encoding="utf-8"))
            if isinstance(previous, dict) and "replays" in previous:
                payload["replays"] = previous["replays"]
        except json.JSONDecodeError:
            pass

    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print_summary(payload, args.out, show_all=args.all)
    return 0


if __name__ == "__main__":
    sys.exit(main())
