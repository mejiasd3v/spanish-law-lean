#!/usr/bin/env python3
"""Fetch official consolidated legislation XML from the BOE Open Data API.

Usage:
    python3 tools/boe_fetch.py               # fetch all Phase 1 laws
    python3 tools/boe_fetch.py BOE-A-1978-31229 ...
    python3 tools/boe_fetch.py --force       # re-download even if cached
"""

from __future__ import annotations

import argparse
import sys
import time
import urllib.request
from pathlib import Path

from corpus import PHASE1_LAWS

BOE_API_BASE = "https://www.boe.es/datosabiertos/api/legislacion-consolidada/id"
ENDPOINTS = ("metadatos", "analisis", "texto")
DATA_DIR = Path(__file__).resolve().parent.parent / "data" / "boe"


def fetch_xml(url: str) -> bytes:
    req = urllib.request.Request(
        url,
        headers={
            "Accept": "application/xml",
            "User-Agent": "spanish-law-lean/0.1 (formal verification research; BOE Open Data)",
        },
    )
    with urllib.request.urlopen(req, timeout=60) as resp:
        return resp.read()


def fetch_law(boe_id: str, force: bool = False) -> None:
    out_dir = DATA_DIR / boe_id
    out_dir.mkdir(parents=True, exist_ok=True)
    for ep in ENDPOINTS:
        dest = out_dir / f"{ep}.xml"
        if dest.exists() and not force:
            continue
        url = f"{BOE_API_BASE}/{boe_id}/{ep}"
        data = fetch_xml(url)
        dest.write_bytes(data)
        time.sleep(0.15)  # gentle rate-limiting


def main() -> int:
    parser = argparse.ArgumentParser(description="Fetch BOE consolidated legislation XML.")
    parser.add_argument("boe_ids", nargs="*", help="Optional BOE IDs (default: all Phase 1 laws)")
    parser.add_argument("--force", action="store_true", help="Re-download cached XML files")
    args = parser.parse_args()

    ids = args.boe_ids if args.boe_ids else [law.boe_id for law in PHASE1_LAWS]
    for i, bid in enumerate(ids, 1):
        print(f"[{i}/{len(ids)}] Fetching {bid}...", flush=True)
        fetch_law(bid, force=args.force)
    print(f"Done. Cached {len(ids)} laws in {DATA_DIR}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
