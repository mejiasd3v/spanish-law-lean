#!/usr/bin/env python3
"""Record or verify the cached BOE XML snapshot that the generated files were built from.

`data/boe/` is a gitignored cache. The BOE API serves only the latest consolidated text, so a
fresh `boe_fetch.py` can return different XML than the committed Lean files were generated from.
`results/boe_snapshot.json` pins the snapshot: per registry law, the BOE `fecha_actualizacion`
and the SHA-256 of each cached XML file.

Usage:
    python3 tools/boe_snapshot.py            # write results/boe_snapshot.json from data/boe/
    python3 tools/boe_snapshot.py --verify   # exit 1 if data/boe/ differs from the manifest
    python3 tools/boe_snapshot.py --remote   # warn (exit 0) for laws the BOE has updated since the cache

--verify is offline and fails: generated files must match the cached snapshot.
--remote makes one read-only metadatos request per law and only warns: a cache older than the
BOE's current consolidated text is expected until someone deliberately refreshes the snapshot.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
import time
from pathlib import Path

from corpus import PHASE1_LAWS

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "data" / "boe"
MANIFEST = ROOT / "results" / "boe_snapshot.json"
ENDPOINTS = ("metadatos", "analisis", "texto")


def snapshot_entries(data_dir: Path = DATA_DIR) -> tuple[list[dict], list[str]]:
    entries: list[dict] = []
    missing: list[str] = []
    for law in sorted(PHASE1_LAWS, key=lambda l: l.boe_id):
        entry: dict = {"boe_id": law.boe_id, "code": law.code}
        meta = data_dir / law.boe_id / "metadatos.xml"
        if meta.exists():
            m = re.search(r"<fecha_actualizacion>([^<]*)</fecha_actualizacion>", meta.read_text(encoding="utf-8"))
            entry["fecha_actualizacion"] = m.group(1) if m else ""
        for ep in ENDPOINTS:
            path = data_dir / law.boe_id / f"{ep}.xml"
            if not path.exists():
                missing.append(f"{law.boe_id}/{ep}.xml")
                continue
            entry[f"{ep}_sha256"] = hashlib.sha256(path.read_bytes()).hexdigest()
        entries.append(entry)
    return entries, missing


def remote_staleness(entries: list[dict]) -> int:
    from boe_fetch import BOE_API_BASE, fetch_xml

    stale = 0
    for e in entries:
        try:
            xml = fetch_xml(f"{BOE_API_BASE}/{e['boe_id']}/metadatos").decode("utf-8")
        except OSError as exc:
            print(f"WARNING: could not reach the BOE for {e['boe_id']}: {exc}", file=sys.stderr)
            continue
        m = re.search(r"<fecha_actualizacion>([^<]*)</fecha_actualizacion>", xml)
        remote = m.group(1) if m else ""
        if remote and remote > e.get("fecha_actualizacion", ""):
            stale += 1
            print(f"WARNING: cache older than BOE: {e['code']} ({e['boe_id']}) cached {e.get('fecha_actualizacion')}, BOE {remote}")
        time.sleep(0.15)  # gentle rate-limiting, as in boe_fetch.py
    print(f"{stale} of {len(entries)} cached laws are older than the BOE's current consolidated text (warning only).")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--verify", action="store_true", help="Compare data/boe/ against the committed manifest")
    parser.add_argument("--remote", action="store_true", help="Warn about laws the BOE has updated since the cache")
    args = parser.parse_args()

    entries, missing = snapshot_entries()
    if missing:
        print(f"Missing cached BOE XML ({len(missing)} files), e.g. {missing[0]}.", file=sys.stderr)
        print("Fetch the snapshot with tools/boe_fetch.py (note: the BOE serves only the latest text).", file=sys.stderr)
        return 1

    if args.remote:
        return remote_staleness(entries)

    if not args.verify:
        MANIFEST.write_text(json.dumps(entries, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"Wrote {MANIFEST.relative_to(ROOT)} ({len(entries)} laws)")
        return 0

    if not MANIFEST.exists():
        print(f"No manifest at {MANIFEST.relative_to(ROOT)}; run without --verify first.", file=sys.stderr)
        return 1
    pinned = {e["boe_id"]: e for e in json.loads(MANIFEST.read_text(encoding="utf-8"))}
    current = {e["boe_id"]: e for e in entries}
    drift = sorted(
        bid for bid in set(pinned) | set(current) if pinned.get(bid) != current.get(bid)
    )
    if drift:
        print(f"BOE snapshot differs from {MANIFEST.relative_to(ROOT)} for {len(drift)} law(s):", file=sys.stderr)
        for bid in drift:
            old = (pinned.get(bid) or {}).get("fecha_actualizacion", "absent")
            new = (current.get(bid) or {}).get("fecha_actualizacion", "absent")
            print(f"  {bid}: pinned {old}, cached {new}", file=sys.stderr)
        return 1
    print(f"BOE snapshot matches {MANIFEST.relative_to(ROOT)} ({len(entries)} laws)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
