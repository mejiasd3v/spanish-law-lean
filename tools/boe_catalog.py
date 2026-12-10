#!/usr/bin/env python3
"""BOE Open Data Consolidated Legislation Catalog, Alias Index, and Batch Fetcher.

Queries the official BOE Open Data API (`https://www.boe.es/datosabiertos/api/legislacion-consolidada`)
to build:
  - build/boe_catalog.json : cached consolidated legislation catalog (Estatal & Autonómico)
  - build/alias_index.json : canonical Spanish statutory citation -> BOE metadata map
  - data/boe/<BOE-ID>/     : batch-downloaded /metadatos, /analisis, /texto XML files

Usage:
    python3 tools/boe_catalog.py --fetch-catalog [--max-items N] [--stats]

The API orders the catalog by `fecha_actualizacion` descending, so an item updated during a
long paged fetch can jump ahead of the current offset and be skipped. A full fetch therefore ends
with a catch-up pass (`from=<start day>`) that merges every item updated since the fetch began.
`build/boe_catalog.json` records `complete: true` only for an uncapped fetch.
    python3 tools/boe_catalog.py --stats
    python3 tools/boe_catalog.py --batch-fetch --tier organic [--limit 20]
    python3 tools/boe_catalog.py --batch-fetch --tier estatal [--limit 50]
    python3 tools/boe_catalog.py --batch-fetch --tier autonomico [--limit 20]
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
BUILD_DIR = ROOT / "build"
DATA_DIR = ROOT / "data" / "boe"
CATALOG_PATH = BUILD_DIR / "boe_catalog.json"
ALIAS_INDEX_PATH = BUILD_DIR / "alias_index.json"

CATALOG_API_URL = "https://www.boe.es/datosabiertos/api/legislacion-consolidada"
LAW_API_BASE = "https://www.boe.es/datosabiertos/api/legislacion-consolidada/id"
LAW_ENDPOINTS = ("metadatos", "analisis", "texto")
USER_AGENT = "spanish-law-lean/0.1 (formal verification research; BOE Open Data)"

DEFAULT_CHUNK_SIZE = 1000
CATALOG_DELAY_SECS = 0.2
XML_DELAY_SECS = 0.15

# Priority rank for resolving ambiguous unqualified statutory citations (lower is higher priority)
AMBITO_PRIORITY = {
    "Estatal": 0,
    "Autonómico": 1,
    "Europeo": 2,
}

RANGO_PRIORITY = {
    "Constitución": 0,
    "Ley Orgánica": 1,
    "Ley": 2,
    "Real Decreto Legislativo": 3,
    "Real Decreto-ley": 4,
    "Real Decreto": 5,
    "Ley Foral": 6,
    "Decreto Legislativo": 7,
    "Decreto-ley": 8,
    "Decreto": 9,
    "Orden": 10,
}

# Match canonical Spanish citation prefix at the start of a title when numero_oficial is absent
TITLE_CITATION_RE = re.compile(
    r"^(Ley\s+Orgánica|Real\s+Decreto\s+Legislativo|Real\s+Decreto-ley|"
    r"Real\s+Decreto|Decreto\s+Legislativo|Decreto-ley(?:\s+Foral)?|"
    r"Ley\s+Foral|Ley|Decreto|Orden)\s+([A-Z0-9]+/\d{4}|\d+/\d{4})\b",
    re.IGNORECASE,
)

# Landmark codifications that are frequently cited by canonical name without a numero_oficial
WELL_KNOWN_TITLE_ALIASES: list[tuple[str, str]] = [
    ("BOE-A-1978-31229", "Constitución Española"),
    ("BOE-A-1889-4763", "Código Civil"),
    ("BOE-A-1885-6627", "Código de Comercio"),
    ("BOE-A-1882-6036", "Ley de Enjuiciamiento Criminal"),
    ("BOE-A-1995-25444", "Código Penal"),
    ("BOE-A-2000-323", "Ley de Enjuiciamiento Civil"),
    ("BOE-A-2015-11430", "Estatuto de los Trabajadores"),
    ("BOE-A-2003-23186", "Ley General Tributaria"),
    ("BOE-A-1985-12666", "Ley Orgánica del Poder Judicial"),
    ("BOE-A-1979-23709", "Ley Orgánica del Tribunal Constitucional"),
]


def _field_text(value: Any) -> str:
    """Extract human-readable text from a BOE field that may be a dict or plain string."""
    if isinstance(value, dict):
        return str(value.get("texto", "")).strip()
    if value is None:
        return ""
    return str(value).strip()


def _is_expired(item: dict[str, Any]) -> bool:
    """Return True if a BOE catalog item has vigencia_agotada set."""
    v = item.get("vigencia_agotada", "N")
    if isinstance(v, bool):
        return v
    return str(v).strip().upper() == "S"


def _http_get(url: str, accept: str, timeout: int = 60, retries: int = 3) -> bytes:
    """Perform a polite HTTP GET with retry/backoff on transient network or 5xx errors."""
    req = urllib.request.Request(
        url,
        headers={
            "Accept": accept,
            "User-Agent": USER_AGENT,
        },
    )
    last_err: Exception | None = None
    for attempt in range(1, retries + 1):
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                return resp.read()
        except (urllib.error.HTTPError, urllib.error.URLError, TimeoutError) as exc:
            last_err = exc
            # Do not retry permanent 4xx errors other than 429
            if isinstance(exc, urllib.error.HTTPError) and 400 <= exc.code < 500 and exc.code != 429:
                raise
            if attempt < retries:
                backoff = 0.8 * attempt
                print(f"  [retry {attempt}/{retries}] {url} ({exc}); sleeping {backoff:.1f}s...", file=sys.stderr, flush=True)
                time.sleep(backoff)
    assert last_err is not None
    raise last_err


def fetch_catalog(
    max_items: int | None = None,
    chunk_size: int = DEFAULT_CHUNK_SIZE,
    delay: float = CATALOG_DELAY_SECS,
) -> list[dict[str, Any]]:
    """Fetch consolidated legislation metadata from the BOE Open Data API with pagination."""
    items: list[dict[str, Any]] = []
    seen_ids: set[str] = set()
    offset = 0
    page = 0
    started_day = datetime.now(timezone.utc).strftime("%Y%m%d")

    while True:
        remaining = None if max_items is None else (max_items - len(items))
        if remaining is not None and remaining <= 0:
            break
        limit = chunk_size if remaining is None else min(chunk_size, remaining)
        page += 1

        query = urllib.parse.urlencode({"offset": offset, "limit": limit})
        url = f"{CATALOG_API_URL}?{query}"
        print(f"[page {page}] GET offset={offset} limit={limit} ...", flush=True)

        raw = _http_get(url, accept="application/json", timeout=60)
        payload = json.loads(raw.decode("utf-8"))

        status = payload.get("status", {})
        if str(status.get("code", "200")) != "200":
            raise RuntimeError(f"BOE API returned error status: {status}")

        batch = payload.get("data") or []
        if not isinstance(batch, list) or not batch:
            break

        added = 0
        for entry in batch:
            if not isinstance(entry, dict):
                continue
            boe_id = str(entry.get("identificador", "")).strip()
            if not boe_id or boe_id in seen_ids:
                continue
            seen_ids.add(boe_id)
            items.append(entry)
            added += 1

        print(f"         received {len(batch)} items ({added} new, total={len(items)})", flush=True)

        if len(batch) < limit:
            break
        offset += len(batch)
        if max_items is not None and len(items) >= max_items:
            break
        if delay > 0:
            time.sleep(delay)

    if max_items is None:
        _catch_up(items, seen_ids, started_day, chunk_size, delay)
    return items


def _catch_up(
    items: list[dict[str, Any]],
    seen_ids: set[str],
    since_day: str,
    chunk_size: int,
    delay: float,
) -> None:
    """Merge items updated since `since_day` (YYYYMMDD), replacing stale copies in place."""
    pos = {str(it.get("identificador", "")).strip(): i for i, it in enumerate(items)}
    offset = 0
    replaced = added = 0
    while True:
        query = urllib.parse.urlencode({"from": since_day, "offset": offset, "limit": chunk_size})
        print(f"[catch-up] GET from={since_day} offset={offset} ...", flush=True)
        payload = json.loads(_http_get(f"{CATALOG_API_URL}?{query}", accept="application/json").decode("utf-8"))
        batch = payload.get("data") or []
        if not isinstance(batch, list) or not batch:
            break
        for entry in batch:
            if not isinstance(entry, dict):
                continue
            boe_id = str(entry.get("identificador", "")).strip()
            if not boe_id:
                continue
            if boe_id in pos:
                items[pos[boe_id]] = entry
                replaced += 1
            else:
                pos[boe_id] = len(items)
                seen_ids.add(boe_id)
                items.append(entry)
                added += 1
        if len(batch) < chunk_size:
            break
        offset += len(batch)
        if delay > 0:
            time.sleep(delay)
    print(f"[catch-up] {added} new, {replaced} refreshed (total={len(items)})", flush=True)


def _alias_rank(item: dict[str, Any]) -> tuple[int, int, int, str]:
    """Ranking key for resolving alias collisions (smaller tuple wins)."""
    ambito = _field_text(item.get("ambito"))
    rango = _field_text(item.get("rango"))
    expired = 1 if _is_expired(item) else 0
    # Prefer Estatal > Autonómico, active > expired, higher rango, then newer fecha_disposicion
    fecha = str(item.get("fecha_disposicion", "") or "")
    # Invert date digits so newer dates sort first in ascending tuple comparison
    inv_fecha = "".join(str(9 - int(ch)) if ch.isdigit() else ch for ch in fecha) if fecha else "99999999"
    return (
        AMBITO_PRIORITY.get(ambito, 9),
        expired,
        RANGO_PRIORITY.get(rango, 50),
        inv_fecha,
    )


def _to_alias_record(item: dict[str, Any]) -> dict[str, Any]:
    return {
        "boe_id": str(item.get("identificador", "")).strip(),
        "titulo": str(item.get("titulo", "")).strip(),
        "rango": _field_text(item.get("rango")),
        "ambito": _field_text(item.get("ambito")),
        "vigencia_agotada": _is_expired(item),
        "url_eli": str(item.get("url_eli", "") or "").strip(),
    }


def _extract_canonical_citations(item: dict[str, Any]) -> list[str]:
    """Generate canonical Spanish statutory citation keys for a BOE catalog item."""
    rango = _field_text(item.get("rango"))
    num = re.sub(r"\s+", " ", str(item.get("numero_oficial", "") or "")).strip()
    titulo = re.sub(r"\s+", " ", str(item.get("titulo", "") or "")).strip()

    keys: list[str] = []
    if rango and num:
        # Guard against numero_oficial already repeating the rango prefix
        if num.lower().startswith(rango.lower() + " "):
            keys.append(num)
        else:
            keys.append(f"{rango} {num}")

    # Fallback / supplement from the title prefix (e.g. when numero_oficial is empty)
    if not keys and titulo:
        m = TITLE_CITATION_RE.match(titulo)
        if m:
            keys.append(f"{m.group(1)} {m.group(2)}")

    # Add landmark codification alias if BOE ID matches
    boe_id = str(item.get("identificador", "")).strip()
    for known_id, canonical_name in WELL_KNOWN_TITLE_ALIASES:
        if boe_id == known_id:
            keys.append(canonical_name)

    # Deduplicate preserving order
    seen: set[str] = set()
    uniq: list[str] = []
    for k in keys:
        k_norm = re.sub(r"\s+", " ", k).strip()
        if k_norm and k_norm not in seen:
            seen.add(k_norm)
            uniq.append(k_norm)
    return uniq


def build_alias_index(items: list[dict[str, Any]]) -> dict[str, dict[str, Any]]:
    """Build canonical citation -> metadata index with deterministic collision resolution.

    When multiple statutes share the same unqualified citation (e.g. Estatal vs Autonómico
    "Ley 1/2002"), the highest-priority statute (Estatal, active) claims the bare key,
    while regional/secondary statutes are additionally indexed with their department suffix
    such as "Ley 1/2002 (Comunidad Autónoma de Extremadura)".
    """
    candidates: dict[str, list[dict[str, Any]]] = {}
    for item in items:
        for cite in _extract_canonical_citations(item):
            candidates.setdefault(cite, []).append(item)

    index: dict[str, dict[str, Any]] = {}
    for cite in sorted(candidates.keys()):
        group = sorted(candidates[cite], key=_alias_rank)
        winner = group[0]
        index[cite] = _to_alias_record(winner)

        # Also preserve disambiguated regional/colliding entries
        if len(group) > 1:
            for other in group[1:]:
                dept = _field_text(other.get("departamento"))
                if dept:
                    disambig = f"{cite} ({dept})"
                    if disambig not in index:
                        index[disambig] = _to_alias_record(other)

    return index


def save_catalog_and_index(items: list[dict[str, Any]], complete: bool = True) -> dict[str, dict[str, Any]]:
    """Write build/boe_catalog.json and build/alias_index.json."""
    BUILD_DIR.mkdir(parents=True, exist_ok=True)
    catalog_doc = {
        "fetched_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "source": CATALOG_API_URL,
        "complete": complete,
        "count": len(items),
        "items": items,
    }
    CATALOG_PATH.write_text(
        json.dumps(catalog_doc, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    alias_index = build_alias_index(items)
    ALIAS_INDEX_PATH.write_text(
        json.dumps(alias_index, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"Saved {len(items):,} catalog items to {CATALOG_PATH}")
    print(f"Saved {len(alias_index):,} canonical citations to {ALIAS_INDEX_PATH}")
    return alias_index


def load_catalog() -> list[dict[str, Any]]:
    """Load cached catalog items from build/boe_catalog.json."""
    if not CATALOG_PATH.exists():
        raise FileNotFoundError(
            f"Catalog cache not found at {CATALOG_PATH}. Run with --fetch-catalog first."
        )
    raw = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    if isinstance(raw, list):
        return raw
    if isinstance(raw, dict) and isinstance(raw.get("items"), list):
        return raw["items"]
    raise ValueError(f"Unexpected catalog format in {CATALOG_PATH}")


def select_tier(items: list[dict[str, Any]], tier: str, include_expired: bool = False) -> list[dict[str, Any]]:
    """Filter catalog items for a given ingestion tier, ordered by statutory importance."""
    filtered: list[dict[str, Any]] = []
    for item in items:
        if not include_expired and _is_expired(item):
            continue
        ambito = _field_text(item.get("ambito"))
        rango = _field_text(item.get("rango"))
        if tier == "organic":
            if ambito == "Estatal" and rango == "Ley Orgánica":
                filtered.append(item)
        elif tier == "estatal":
            if ambito == "Estatal":
                filtered.append(item)
        elif tier == "autonomico":
            if ambito == "Autonómico":
                filtered.append(item)
        else:
            raise ValueError(f"Unknown tier: {tier}")

    filtered.sort(key=_alias_rank)
    return filtered


def print_stats(items: list[dict[str, Any]]) -> None:
    """Print breakdown of the cached BOE catalog by ambito, rango, and vigencia_agotada."""
    total = len(items)
    by_ambito = Counter(_field_text(it.get("ambito")) or "(desconocido)" for it in items)
    by_rango = Counter(_field_text(it.get("rango")) or "(desconocido)" for it in items)
    by_vig = Counter("Agotada (S)" if _is_expired(it) else "Vigente (N)" for it in items)
    estatal_active = sum(
        1 for it in items if _field_text(it.get("ambito")) == "Estatal" and not _is_expired(it)
    )
    organic_active = sum(
        1
        for it in items
        if _field_text(it.get("ambito")) == "Estatal"
        and _field_text(it.get("rango")) == "Ley Orgánica"
        and not _is_expired(it)
    )
    auton_active = sum(
        1 for it in items if _field_text(it.get("ambito")) == "Autonómico" and not _is_expired(it)
    )

    print(f"\n=== BOE Consolidated Legislation Catalog Stats ({total:,} items) ===")

    print("\nBy ambito:")
    for key, cnt in by_ambito.most_common():
        pct = (100.0 * cnt / total) if total else 0.0
        print(f"  {key:<24s} {cnt:>7,d}  ({pct:5.1f}%)")

    print("\nBy vigencia_agotada:")
    for key, cnt in by_vig.most_common():
        pct = (100.0 * cnt / total) if total else 0.0
        print(f"  {key:<24s} {cnt:>7,d}  ({pct:5.1f}%)")

    print("\nBy rango (top 20):")
    for key, cnt in by_rango.most_common(20):
        pct = (100.0 * cnt / total) if total else 0.0
        print(f"  {key:<32s} {cnt:>7,d}  ({pct:5.1f}%)")
    if len(by_rango) > 20:
        other_cnt = sum(cnt for _, cnt in by_rango.most_common()[20:])
        print(f"  {'(other ' + str(len(by_rango) - 20) + ' rangos)':<32s} {other_cnt:>7,d}")

    print("\nActive batch-fetch tier sizes:")
    print(f"  organic    (Estatal Ley Orgánica, active) : {organic_active:>6,d}")
    print(f"  estatal    (Estatal, active)              : {estatal_active:>6,d}")
    print(f"  autonomico (Autonómico, active)           : {auton_active:>6,d}")

    if ALIAS_INDEX_PATH.exists():
        alias_data = json.loads(ALIAS_INDEX_PATH.read_text(encoding="utf-8"))
        print(f"\nAlias index ({ALIAS_INDEX_PATH.name}): {len(alias_data):,} canonical citations")


def batch_fetch(
    items: list[dict[str, Any]],
    tier: str,
    limit: int | None = None,
    delay: float = XML_DELAY_SECS,
    force: bool = False,
    include_expired: bool = False,
) -> int:
    """Batch-download /metadatos, /analisis, /texto XML into data/boe/<BOE-ID>/ with resume."""
    selected = select_tier(items, tier=tier, include_expired=include_expired)
    if limit is not None:
        selected = selected[:limit]

    total = len(selected)
    print(
        f"Batch fetch tier='{tier}' (include_expired={include_expired}): "
        f"{total:,} laws selected -> {DATA_DIR}",
        flush=True,
    )

    downloaded_laws = 0
    skipped_laws = 0
    failed_laws = 0

    for idx, item in enumerate(selected, 1):
        boe_id = str(item.get("identificador", "")).strip()
        if not boe_id:
            continue
        out_dir = DATA_DIR / boe_id
        out_dir.mkdir(parents=True, exist_ok=True)

        missing = [
            ep
            for ep in LAW_ENDPOINTS
            if force or not (out_dir / f"{ep}.xml").exists() or (out_dir / f"{ep}.xml").stat().st_size == 0
        ]
        if not missing:
            skipped_laws += 1
            continue

        print(f"[{idx}/{total}] Fetching {boe_id} ({', '.join(missing)})...", flush=True)
        law_ok = True
        for ep in missing:
            url = f"{LAW_API_BASE}/{boe_id}/{ep}"
            dest = out_dir / f"{ep}.xml"
            try:
                xml_bytes = _http_get(url, accept="application/xml", timeout=60)
                dest.write_bytes(xml_bytes)
            except Exception as exc:
                print(f"  [error] {boe_id}/{ep}: {exc}", file=sys.stderr, flush=True)
                law_ok = False
                break
            if delay > 0:
                time.sleep(delay)

        if law_ok:
            downloaded_laws += 1
        else:
            failed_laws += 1

    print(
        f"Batch fetch complete: {downloaded_laws} downloaded, "
        f"{skipped_laws} skipped (already cached), {failed_laws} failed."
    )
    return 0 if failed_laws == 0 else 1


def main() -> int:
    parser = argparse.ArgumentParser(
        description="BOE Open Data consolidated legislation catalog, alias index, and batch XML fetcher."
    )
    parser.add_argument(
        "--fetch-catalog",
        action="store_true",
        help="Fetch consolidated legislation catalog from the BOE API and build build/boe_catalog.json + build/alias_index.json.",
    )
    parser.add_argument(
        "--max-items",
        type=int,
        default=None,
        help="Optional maximum number of catalog items to fetch (default: fetch all).",
    )
    parser.add_argument(
        "--chunk-size",
        type=int,
        default=DEFAULT_CHUNK_SIZE,
        help=f"Pagination chunk size for BOE API requests (default: {DEFAULT_CHUNK_SIZE}).",
    )
    parser.add_argument(
        "--rebuild-index",
        action="store_true",
        help="Rebuild build/alias_index.json from existing build/boe_catalog.json without querying the API.",
    )
    parser.add_argument(
        "--stats",
        action="store_true",
        help="Print corpus breakdown by ambito, rango, and vigencia_agotada.",
    )
    parser.add_argument(
        "--batch-fetch",
        action="store_true",
        help="Batch-download /metadatos, /analisis, /texto XML into data/boe/<BOE-ID>/ with resume.",
    )
    parser.add_argument(
        "--tier",
        choices=("organic", "estatal", "autonomico"),
        default=None,
        help="Legislation tier for --batch-fetch (required when --batch-fetch is set).",
    )
    parser.add_argument(
        "--limit",
        type=int,
        default=None,
        help="Optional max number of laws to download during --batch-fetch.",
    )
    parser.add_argument(
        "--delay",
        type=float,
        default=XML_DELAY_SECS,
        help=f"Polite delay in seconds between XML endpoint requests (default: {XML_DELAY_SECS}).",
    )
    parser.add_argument(
        "--include-expired",
        action="store_true",
        help="Include vigencia_agotada='S' norms during --batch-fetch (default: active only).",
    )
    parser.add_argument(
        "--force",
        action="store_true",
        help="Re-download XML files even if already cached during --batch-fetch.",
    )

    args = parser.parse_args()

    if not any([args.fetch_catalog, args.rebuild_index, args.stats, args.batch_fetch]):
        parser.print_help()
        return 0

    if args.batch_fetch and not args.tier:
        parser.error("--batch-fetch requires --tier <organic|estatal|autonomico>")

    items: list[dict[str, Any]] | None = None

    if args.fetch_catalog:
        items = fetch_catalog(max_items=args.max_items, chunk_size=args.chunk_size)
        save_catalog_and_index(items, complete=args.max_items is None)
    elif args.rebuild_index:
        items = load_catalog()
        alias_index = build_alias_index(items)
        BUILD_DIR.mkdir(parents=True, exist_ok=True)
        ALIAS_INDEX_PATH.write_text(
            json.dumps(alias_index, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        print(f"Rebuilt {ALIAS_INDEX_PATH} ({len(alias_index):,} canonical citations)")

    if args.stats:
        if items is None:
            items = load_catalog()
        print_stats(items)

    if args.batch_fetch:
        if items is None:
            items = load_catalog()
        return batch_fetch(
            items=items,
            tier=args.tier,
            limit=args.limit,
            delay=args.delay,
            force=args.force,
            include_expired=args.include_expired,
        )

    return 0


if __name__ == "__main__":
    sys.exit(main())
