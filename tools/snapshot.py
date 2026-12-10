#!/usr/bin/env python3
"""Pack, unpack, and verify the pinned BOE XML snapshot that the generated files are built from.

`data/boe/` is a gitignored 52 MB cache, and the BOE API serves only the latest consolidated text,
so a fresh `boe_fetch.py` can return different XML than the committed Lean files were generated from.
The snapshot is therefore committed as:

  data/boe-snapshot.tar.xz         deterministic archive of data/boe/<BOE-ID>/{metadatos,analisis,texto}.xml
                                   for every registry law (sorted entries, mtime 0, uid/gid 0)
  data/boe-snapshot.manifest.json  per law: BOE `fecha_actualizacion` and the SHA-256 of each XML file

Usage:
    python3 tools/snapshot.py pack     # data/boe/ -> archive + manifest
    python3 tools/snapshot.py unpack   # archive -> data/boe/ (refuses to overwrite differing files)
    python3 tools/snapshot.py verify   # exit 1 if data/boe/ differs from the manifest (offline)
    python3 tools/snapshot.py remote   # warn, exit 0, for laws the BOE has updated since the snapshot

`verify` fails: generated files must come from the pinned snapshot. `remote` only warns: a snapshot
older than the BOE's current text is expected until someone deliberately refreshes it.
"""

from __future__ import annotations

import argparse
import hashlib
import io
import json
import re
import sys
import tarfile
import time
from pathlib import Path

from corpus import PHASE1_LAWS

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "data" / "boe"
ARCHIVE = ROOT / "data" / "boe-snapshot.tar.xz"
MANIFEST = ROOT / "data" / "boe-snapshot.manifest.json"
ENDPOINTS = ("metadatos", "analisis", "texto")


def snapshot_files() -> list[str]:
    """Archive member names (relative to data/), in a fixed order."""
    return [f"boe/{law.boe_id}/{ep}.xml" for law in sorted(PHASE1_LAWS, key=lambda l: l.boe_id) for ep in ENDPOINTS]


def fecha_actualizacion(metadatos: bytes) -> str:
    m = re.search(rb"<fecha_actualizacion>([^<]*)</fecha_actualizacion>", metadatos)
    return m.group(1).decode() if m else ""


def build_manifest(read) -> dict:
    """`read(name) -> bytes | None` for each archive member name."""
    laws: list[dict] = []
    for law in sorted(PHASE1_LAWS, key=lambda l: l.boe_id):
        entry: dict = {"boe_id": law.boe_id, "code": law.code}
        meta = read(f"boe/{law.boe_id}/metadatos.xml")
        entry["fecha_actualizacion"] = fecha_actualizacion(meta) if meta is not None else ""
        for ep in ENDPOINTS:
            data = read(f"boe/{law.boe_id}/{ep}.xml")
            entry[f"{ep}_sha256"] = hashlib.sha256(data).hexdigest() if data is not None else None
        laws.append(entry)
    return {"laws": laws}


def read_cache(name: str) -> bytes | None:
    path = ROOT / "data" / name
    return path.read_bytes() if path.exists() else None


def pack() -> int:
    missing = [n for n in snapshot_files() if read_cache(n) is None]
    if missing:
        print(f"Missing {len(missing)} cached files, e.g. data/{missing[0]}", file=sys.stderr)
        return 1
    raw = io.BytesIO()
    with tarfile.open(fileobj=raw, mode="w", format=tarfile.USTAR_FORMAT) as tar:
        for name in snapshot_files():
            data = read_cache(name)
            info = tarfile.TarInfo(name)
            info.size, info.mtime, info.mode = len(data), 0, 0o644
            info.uid = info.gid = 0
            info.uname = info.gname = ""
            tar.addfile(info, io.BytesIO(data))
    import lzma

    ARCHIVE.write_bytes(lzma.compress(raw.getvalue(), format=lzma.FORMAT_XZ, preset=6))
    MANIFEST.write_text(json.dumps(build_manifest(read_cache), ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {ARCHIVE.relative_to(ROOT)} ({ARCHIVE.stat().st_size:,} bytes) and {MANIFEST.relative_to(ROOT)}")
    return 0


def unpack() -> int:
    with tarfile.open(ARCHIVE, mode="r:xz") as tar:
        members = {m.name: m for m in tar.getmembers()}
        expected = set(snapshot_files())
        if set(members) != expected or any(not m.isfile() for m in members.values()):
            print(f"{ARCHIVE.relative_to(ROOT)} does not match the registry in tools/corpus.py", file=sys.stderr)
            return 1
        written = 0
        for name in snapshot_files():
            data = tar.extractfile(members[name]).read()
            dest = ROOT / "data" / name
            if dest.exists():
                if dest.read_bytes() != data:
                    print(f"Refusing to overwrite data/{name}: it differs from the snapshot", file=sys.stderr)
                    return 1
                continue
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(data)
            written += 1
    print(f"Unpacked {written} files from {ARCHIVE.relative_to(ROOT)} into data/boe/")
    return verify()


def verify() -> int:
    if not MANIFEST.exists():
        print(f"No manifest at {MANIFEST.relative_to(ROOT)}; run `tools/snapshot.py pack` first.", file=sys.stderr)
        return 1
    pinned = {e["boe_id"]: e for e in json.loads(MANIFEST.read_text(encoding="utf-8"))["laws"]}
    current = {e["boe_id"]: e for e in build_manifest(read_cache)["laws"]}
    drift = sorted(bid for bid in set(pinned) | set(current) if pinned.get(bid) != current.get(bid))
    if drift:
        print(f"data/boe/ differs from {MANIFEST.relative_to(ROOT)} for {len(drift)} law(s):", file=sys.stderr)
        for bid in drift:
            old, new = pinned.get(bid) or {}, current.get(bid) or {}
            files = [ep for ep in ENDPOINTS if old.get(f"{ep}_sha256") != new.get(f"{ep}_sha256")]
            print(
                f"  {bid}: {', '.join(f'{ep}.xml' for ep in files) or 'registry entry'} differ "
                f"(pinned update {old.get('fecha_actualizacion', 'absent')}, cached {new.get('fecha_actualizacion', 'absent')})",
                file=sys.stderr,
            )
        return 1
    print(f"data/boe/ matches {MANIFEST.relative_to(ROOT)} ({len(current)} laws)")
    return 0


def remote() -> int:
    from boe_fetch import BOE_API_BASE, fetch_xml

    pinned = json.loads(MANIFEST.read_text(encoding="utf-8"))["laws"]
    stale = 0
    for e in pinned:
        try:
            current = fecha_actualizacion(fetch_xml(f"{BOE_API_BASE}/{e['boe_id']}/metadatos"))
        except OSError as exc:
            print(f"WARNING: could not reach the BOE for {e['boe_id']}: {exc}", file=sys.stderr)
            continue
        if current and current > e["fecha_actualizacion"]:
            stale += 1
            print(f"WARNING: snapshot older than BOE: {e['code']} ({e['boe_id']}) pinned {e['fecha_actualizacion']}, BOE {current}")
        time.sleep(0.15)  # gentle rate-limiting, as in boe_fetch.py
    print(f"{stale} of {len(pinned)} pinned laws are older than the BOE's current consolidated text (warning only).")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("command", choices=("pack", "unpack", "verify", "remote"))
    return {"pack": pack, "unpack": unpack, "verify": verify, "remote": remote}[parser.parse_args().command]()


if __name__ == "__main__":
    sys.exit(main())
