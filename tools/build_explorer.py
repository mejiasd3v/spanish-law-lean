#!/usr/bin/env python3
"""Generate a self-contained, zero-dependency interactive HTML fault explorer at results/index.html.

Reads:
  - results/summary.json
  - results/faults.jsonl
  - tools/corpus.py (optional, for human-readable law names)

Writes:
  - results/index.html
"""

from __future__ import annotations

import argparse
import html
import json
import re
import sys
from datetime import datetime
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
RESULTS_DIR = ROOT / "results"
SUMMARY_PATH = RESULTS_DIR / "summary.json"
FAULTS_PATH = RESULTS_DIR / "faults.jsonl"
OUTPUT_PATH = RESULTS_DIR / "index.html"

# Ensure tools/ is importable for optional law display names
sys.path.insert(0, str(Path(__file__).resolve().parent))
try:
    from corpus import PHASE1_LAWS  # type: ignore

    LAW_NAMES: dict[str, str] = {law.code: law.name for law in PHASE1_LAWS}
    LAW_NAMES_BY_BOE: dict[str, str] = {law.boe_id: law.name for law in PHASE1_LAWS}
except Exception:
    LAW_NAMES = {}
    LAW_NAMES_BY_BOE = {}

ALL_FAMILIES = ("reference", "numbering", "wording", "logic", "outdated")


def safe_json_for_script(obj: Any) -> str:
    """Serialize JSON safely for embedding inside an HTML <script> tag."""
    return (
        json.dumps(obj, ensure_ascii=False, separators=(",", ":"))
        .replace("</", "<\\/")
        .replace("<!--", "<\\!--")
        .replace("\u2028", "\\u2028")
        .replace("\u2029", "\\u2029")
    )


def load_data(summary_path: Path, faults_path: Path) -> tuple[dict[str, Any], list[dict[str, Any]]]:
    if not summary_path.exists():
        raise FileNotFoundError(f"Summary file not found: {summary_path}")
    if not faults_path.exists():
        raise FileNotFoundError(f"Faults file not found: {faults_path}")

    summary = json.loads(summary_path.read_text(encoding="utf-8"))
    faults: list[dict[str, Any]] = []
    with faults_path.open("r", encoding="utf-8") as fh:
        for line_no, raw in enumerate(fh, 1):
            line = raw.strip()
            if not line:
                continue
            try:
                faults.append(json.loads(line))
            except json.JSONDecodeError as exc:
                raise ValueError(f"Invalid JSON on line {line_no} of {faults_path}: {exc}") from exc
    return summary, faults


def snapshot_utc() -> str:
    """Latest BOE `fecha_actualizacion` across the cached registry laws.

    The page shows the age of the BOE data it was built from, not the wall-clock build time,
    so regenerating from the same snapshot is byte-identical.
    """
    stamps: list[str] = []
    for boe_id in sorted(LAW_NAMES_BY_BOE):
        meta = ROOT / "data" / "boe" / boe_id / "metadatos.xml"
        if meta.exists():
            m = re.search(r"<fecha_actualizacion>(\d{8}T\d{6})Z</fecha_actualizacion>", meta.read_text(encoding="utf-8"))
            if m:
                stamps.append(m.group(1))
    if not stamps:
        return "unknown"
    return datetime.strptime(max(stamps), "%Y%m%dT%H%M%S").strftime("%Y-%m-%d %H:%M UTC")


def render_html(summary: dict[str, Any], faults: list[dict[str, Any]]) -> str:
    generated_utc = snapshot_utc()

    # Build law metadata map covering all laws appearing in faults/summary
    law_meta: dict[str, dict[str, str]] = {}
    for code, name in LAW_NAMES.items():
        law_meta[code] = {"code": code, "name": name}
    for f in faults:
        code = str(f.get("site_code", "")).strip()
        boe = str(f.get("site_boe", "")).strip()
        if code and code not in law_meta:
            law_meta[code] = {"code": code, "name": LAW_NAMES_BY_BOE.get(boe, code)}

    payload = {
        "summary": summary,
        "faults": faults,
        "law_meta": law_meta,
        "families": list(ALL_FAMILIES),
        "generated_utc": generated_utc,
    }
    embedded_json = safe_json_for_script(payload)

    laws_modelled = int(summary.get("laws_modelled", 0))
    laws_in_scope = int(summary.get("laws_in_scope", 0))
    laws_targets = max(0, laws_modelled - laws_in_scope)
    provs_total = int(summary.get("provisions_total", 0))
    provs_live = int(summary.get("provisions_in_force", 0))
    provs_inactive = max(0, provs_total - provs_live)
    subs_total = int(summary.get("subdivisions_total", 0))
    refs_proved = int(summary.get("valid_refs_proved", 0))
    faults_total = int(summary.get("faults_total", len(faults)))
    faults_proved = int(summary.get("faults_proved_in_lean", sum(1 for f in faults if f.get("proved"))))
    faults_recorded = int(summary.get("faults_recorded", max(0, faults_total - faults_proved)))
    proved_pct = (100.0 * faults_proved / faults_total) if faults_total else 0.0
    laws_with_faults = len({f.get("site_code", "") for f in faults if f.get("site_code")})

    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>EsLaw — Spanish Legislation Formal Verification Explorer</title>
<style>
  :root {{
    --bg: #f7f6f2;
    --surface: #ffffff;
    --surface-subtle: #f3f1eb;
    --surface-hover: #fbfaf7;
    --border: #e5e2d9;
    --border-strong: #cfc9bc;
    --ink: #18181b;
    --ink-secondary: #4a4a52;
    --ink-muted: #6e6e78;
    --accent: #1e3a5f;
    --accent-soft: #edf2f8;
    --proved-bg: #ecfdf5;
    --proved-ink: #065f46;
    --proved-border: #a7f3d0;
    --recorded-bg: #f4f4f5;
    --recorded-ink: #3f3f46;
    --recorded-border: #d4d4d8;

    --fam-reference: #2563eb;
    --fam-reference-bg: #eff6ff;
    --fam-reference-border: #bfdbfe;

    --fam-numbering: #b45309;
    --fam-numbering-bg: #fffbeb;
    --fam-numbering-border: #fde68a;

    --fam-wording: #7c3aed;
    --fam-wording-bg: #f5f3ff;
    --fam-wording-border: #ddd6fe;

    --fam-logic: #be123c;
    --fam-logic-bg: #fff1f2;
    --fam-logic-border: #fecdd3;

    --fam-outdated: #c2410c;
    --fam-outdated-bg: #fff7ed;
    --fam-outdated-border: #fed7aa;

    --font-serif: "Iowan Old Style", "Palatino Linotype", "Book Antiqua", Palatino, Georgia, serif;
    --font-sans: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
    --font-mono: ui-monospace, SFMono-Regular, "SF Mono", Menlo, Consolas, "Liberation Mono", monospace;
    --radius: 10px;
    --radius-sm: 6px;
    --shadow-sm: 0 1px 2px rgba(24, 24, 27, 0.04), 0 1px 1px rgba(24, 24, 27, 0.02);
    --shadow-md: 0 4px 12px rgba(24, 24, 27, 0.06);
  }}

  *, *::before, *::after {{
    box-sizing: border-box;
  }}

  html {{
    -webkit-font-smoothing: antialiased;
    -moz-osx-font-smoothing: grayscale;
  }}

  body {{
    margin: 0;
    background: var(--bg);
    color: var(--ink);
    font-family: var(--font-sans);
    font-size: 15px;
    line-height: 1.55;
  }}

  a {{
    color: var(--accent);
    text-decoration: none;
  }}
  a:hover {{
    text-decoration: underline;
  }}

  .container {{
    max-width: 1220px;
    margin: 0 auto;
    padding: 0 20px;
  }}

  /* Header */
  .site-header {{
    background: var(--surface);
    border-bottom: 1px solid var(--border);
    padding: 28px 0 24px;
  }}

  .header-inner {{
    display: flex;
    flex-wrap: wrap;
    align-items: flex-end;
    justify-content: space-between;
    gap: 16px;
  }}

  .eyebrow {{
    display: inline-flex;
    align-items: center;
    gap: 8px;
    font-size: 12px;
    font-weight: 600;
    letter-spacing: 0.06em;
    text-transform: uppercase;
    color: var(--accent);
    background: var(--accent-soft);
    border: 1px solid #d4e0ef;
    padding: 3px 10px;
    border-radius: 999px;
    margin-bottom: 10px;
  }}

  .eyebrow-dot {{
    width: 7px;
    height: 7px;
    border-radius: 50%;
    background: #059669;
    display: inline-block;
  }}

  h1 {{
    margin: 0;
    font-family: var(--font-serif);
    font-size: clamp(1.65rem, 3vw, 2.25rem);
    font-weight: 600;
    letter-spacing: -0.02em;
    line-height: 1.15;
    color: var(--ink);
  }}

  .subtitle {{
    margin: 8px 0 0;
    max-width: 68ch;
    color: var(--ink-secondary);
    font-size: 14.5px;
  }}

  .header-meta {{
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    gap: 6px;
    font-size: 12.5px;
    color: var(--ink-muted);
  }}

  .header-meta code {{
    font-family: var(--font-mono);
    font-size: 12px;
    background: var(--surface-subtle);
    padding: 2px 6px;
    border-radius: 4px;
    color: var(--ink-secondary);
  }}

  /* Main sections */
  main {{
    padding: 24px 0 56px;
  }}

  section {{
    margin-bottom: 24px;
  }}

  /* KPI Grid */
  .kpi-grid {{
    display: grid;
    grid-template-columns: repeat(6, minmax(0, 1fr));
    gap: 12px;
  }}

  @media (max-width: 1080px) {{
    .kpi-grid {{ grid-template-columns: repeat(3, minmax(0, 1fr)); }}
  }}
  @media (max-width: 600px) {{
    .kpi-grid {{ grid-template-columns: repeat(2, minmax(0, 1fr)); }}
  }}

  .kpi-card {{
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: var(--radius);
    padding: 16px 16px 14px;
    box-shadow: var(--shadow-sm);
    display: flex;
    flex-direction: column;
    justify-content: space-between;
  }}

  .kpi-card.kpi-highlight {{
    border-color: var(--proved-border);
    background: linear-gradient(180deg, #ffffff 0%, #f5fdf9 100%);
  }}

  .kpi-label {{
    font-size: 11.5px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.05em;
    color: var(--ink-muted);
    margin-bottom: 6px;
  }}

  .kpi-value {{
    font-family: var(--font-serif);
    font-size: 1.85rem;
    font-weight: 600;
    line-height: 1.1;
    color: var(--ink);
    font-variant-numeric: tabular-nums;
  }}

  .kpi-card.kpi-highlight .kpi-value {{
    color: var(--proved-ink);
  }}

  .kpi-sub {{
    margin-top: 6px;
    font-size: 12px;
    color: var(--ink-muted);
    line-height: 1.3;
  }}

  /* Charts Grid */
  .charts-grid {{
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 16px;
  }}

  @media (max-width: 960px) {{
    .charts-grid {{ grid-template-columns: 1fr; }}
  }}

  .panel {{
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: var(--radius);
    padding: 18px 20px;
    box-shadow: var(--shadow-sm);
  }}

  .panel-head {{
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: 8px;
    margin-bottom: 14px;
    padding-bottom: 10px;
    border-bottom: 1px solid var(--surface-subtle);
  }}

  .panel-title {{
    margin: 0;
    font-size: 13.5px;
    font-weight: 600;
    letter-spacing: 0.01em;
    color: var(--ink);
  }}

  .panel-hint {{
    font-size: 11.5px;
    color: var(--ink-muted);
  }}

  .bar-list {{
    display: flex;
    flex-direction: column;
    gap: 8px;
  }}

  .bar-row {{
    display: grid;
    grid-template-columns: minmax(90px, 1.15fr) 1.4fr 38px;
    align-items: center;
    gap: 10px;
    padding: 4px 6px;
    margin: 0 -6px;
    border-radius: var(--radius-sm);
    border: 1px solid transparent;
    background: transparent;
    cursor: pointer;
    text-align: left;
    font-family: inherit;
    font-size: 13px;
    color: var(--ink);
    transition: background-color 0.12s ease, border-color 0.12s ease;
  }}

  .bar-row:hover {{
    background: var(--surface-hover);
    border-color: var(--border);
  }}

  .bar-row.is-active {{
    background: var(--accent-soft);
    border-color: #b7cde8;
  }}

  .bar-row.is-zero {{
    opacity: 0.52;
  }}

  .bar-label {{
    display: flex;
    align-items: center;
    gap: 7px;
    min-width: 0;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
    font-weight: 500;
  }}

  .bar-label code {{
    font-family: var(--font-mono);
    font-size: 12px;
    overflow: hidden;
    text-overflow: ellipsis;
  }}

  .color-dot {{
    width: 8px;
    height: 8px;
    border-radius: 50%;
    flex-shrink: 0;
  }}

  .bar-track {{
    height: 9px;
    border-radius: 999px;
    background: var(--surface-subtle);
    overflow: hidden;
  }}

  .bar-fill {{
    height: 100%;
    border-radius: 999px;
    transition: width 0.25s ease;
    min-width: 2px;
  }}

  .bar-fill.is-zero {{
    min-width: 0;
  }}

  .bar-count {{
    text-align: right;
    font-family: var(--font-mono);
    font-size: 12px;
    font-weight: 600;
    color: var(--ink-secondary);
    font-variant-numeric: tabular-nums;
  }}

  /* Controls / Filter Bar */
  .controls-panel {{
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: var(--radius);
    padding: 18px 20px;
    box-shadow: var(--shadow-sm);
    margin-bottom: 16px;
  }}

  .search-row {{
    display: flex;
    flex-wrap: wrap;
    gap: 10px;
    align-items: center;
    margin-bottom: 14px;
  }}

  .search-wrap {{
    position: relative;
    flex: 1 1 320px;
  }}

  .search-icon {{
    position: absolute;
    left: 12px;
    top: 50%;
    transform: translateY(-50%);
    width: 16px;
    height: 16px;
    color: var(--ink-muted);
    pointer-events: none;
  }}

  .search-input {{
    width: 100%;
    height: 40px;
    padding: 0 72px 0 38px;
    border: 1px solid var(--border-strong);
    border-radius: var(--radius-sm);
    background: var(--surface);
    color: var(--ink);
    font-family: inherit;
    font-size: 14px;
    transition: border-color 0.15s ease, box-shadow 0.15s ease;
  }}

  .search-input:focus {{
    outline: none;
    border-color: var(--accent);
    box-shadow: 0 0 0 3px rgba(30, 58, 95, 0.12);
  }}

  .search-kbd {{
    position: absolute;
    right: 10px;
    top: 50%;
    transform: translateY(-50%);
    font-family: var(--font-mono);
    font-size: 11px;
    color: var(--ink-muted);
    background: var(--surface-subtle);
    border: 1px solid var(--border);
    border-radius: 4px;
    padding: 1px 6px;
    pointer-events: none;
  }}

  .search-clear {{
    position: absolute;
    right: 8px;
    top: 50%;
    transform: translateY(-50%);
    border: none;
    background: var(--surface-subtle);
    color: var(--ink-secondary);
    width: 24px;
    height: 24px;
    border-radius: 50%;
    cursor: pointer;
    display: none;
    align-items: center;
    justify-content: center;
    font-size: 15px;
    line-height: 1;
  }}
  .search-clear.visible {{ display: inline-flex; }}
  .search-clear:hover {{ background: var(--border); }}

  .select-group {{
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
    align-items: center;
  }}

  .filter-select {{
    height: 40px;
    padding: 0 28px 0 11px;
    border: 1px solid var(--border-strong);
    border-radius: var(--radius-sm);
    background-color: var(--surface);
    color: var(--ink);
    font-family: inherit;
    font-size: 13.5px;
    cursor: pointer;
  }}

  .filter-select:focus {{
    outline: none;
    border-color: var(--accent);
    box-shadow: 0 0 0 3px rgba(30, 58, 95, 0.12);
  }}

  .pill-rows {{
    display: flex;
    flex-wrap: wrap;
    gap: 14px 24px;
    align-items: center;
    padding-top: 12px;
    border-top: 1px solid var(--surface-subtle);
  }}

  .pill-group {{
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 6px;
  }}

  .pill-group-label {{
    font-size: 12px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.04em;
    color: var(--ink-muted);
    margin-right: 4px;
  }}

  .pill {{
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 5px 11px;
    border-radius: 999px;
    border: 1px solid var(--border);
    background: var(--surface);
    color: var(--ink-secondary);
    font-family: inherit;
    font-size: 12.5px;
    font-weight: 500;
    cursor: pointer;
    transition: all 0.12s ease;
  }}

  .pill:hover {{
    border-color: var(--border-strong);
    background: var(--surface-subtle);
    color: var(--ink);
  }}

  .pill.active {{
    background: var(--accent);
    border-color: var(--accent);
    color: #ffffff;
  }}

  .pill-count {{
    font-family: var(--font-mono);
    font-size: 11px;
    opacity: 0.8;
  }}

  /* Status bar above results */
  .results-bar {{
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    margin: 0 0 12px;
    padding: 0 2px;
  }}

  .results-count {{
    font-size: 13.5px;
    color: var(--ink-secondary);
  }}

  .results-count strong {{
    color: var(--ink);
    font-variant-numeric: tabular-nums;
  }}

  .btn-reset {{
    border: 1px solid var(--border-strong);
    background: var(--surface);
    color: var(--ink-secondary);
    padding: 5px 12px;
    border-radius: var(--radius-sm);
    font-family: inherit;
    font-size: 12.5px;
    font-weight: 500;
    cursor: pointer;
    display: none;
  }}

  .btn-reset.visible {{
    display: inline-flex;
    align-items: center;
    gap: 6px;
  }}

  .btn-reset:hover {{
    background: var(--surface-subtle);
    color: var(--ink);
  }}

  /* Fault Cards */
  .fault-list {{
    display: flex;
    flex-direction: column;
    gap: 12px;
  }}

  .fault-card {{
    background: var(--surface);
    border: 1px solid var(--border);
    border-left: 4px solid var(--border-strong);
    border-radius: var(--radius);
    padding: 16px 20px;
    box-shadow: var(--shadow-sm);
    transition: border-color 0.15s ease, box-shadow 0.15s ease;
  }}

  .fault-card:hover {{
    box-shadow: var(--shadow-md);
  }}

  .fault-card[data-family="reference"] {{ border-left-color: var(--fam-reference); }}
  .fault-card[data-family="numbering"] {{ border-left-color: var(--fam-numbering); }}
  .fault-card[data-family="wording"]   {{ border-left-color: var(--fam-wording); }}
  .fault-card[data-family="logic"]     {{ border-left-color: var(--fam-logic); }}
  .fault-card[data-family="outdated"]  {{ border-left-color: var(--fam-outdated); }}

  .fault-top {{
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: space-between;
    gap: 8px 12px;
    margin-bottom: 10px;
  }}

  .fault-loc-group {{
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 8px;
  }}

  .law-badge {{
    display: inline-flex;
    align-items: center;
    gap: 6px;
    font-weight: 700;
    font-size: 13.5px;
    color: var(--ink);
    background: var(--surface-subtle);
    border: 1px solid var(--border);
    padding: 3px 9px;
    border-radius: var(--radius-sm);
  }}

  .law-badge:hover {{
    background: var(--accent-soft);
    border-color: #b7cde8;
    color: var(--accent);
    text-decoration: none;
  }}

  .prov-key {{
    font-family: var(--font-mono);
    font-size: 12.5px;
    font-weight: 600;
    color: var(--accent);
  }}

  .badge {{
    display: inline-flex;
    align-items: center;
    gap: 5px;
    padding: 2px 9px;
    border-radius: 999px;
    font-size: 11.5px;
    font-weight: 600;
    letter-spacing: 0.01em;
    border: 1px solid transparent;
  }}

  .badge-fam-reference {{ color: var(--fam-reference); background: var(--fam-reference-bg); border-color: var(--fam-reference-border); }}
  .badge-fam-numbering {{ color: var(--fam-numbering); background: var(--fam-numbering-bg); border-color: var(--fam-numbering-border); }}
  .badge-fam-wording   {{ color: var(--fam-wording);   background: var(--fam-wording-bg);   border-color: var(--fam-wording-border); }}
  .badge-fam-logic     {{ color: var(--fam-logic);     background: var(--fam-logic-bg);     border-color: var(--fam-logic-border); }}
  .badge-fam-outdated  {{ color: var(--fam-outdated);  background: var(--fam-outdated-bg);  border-color: var(--fam-outdated-border); }}

  .badge-kind {{
    font-family: var(--font-mono);
    font-size: 11.5px;
    font-weight: 500;
    color: var(--ink-secondary);
    background: var(--surface-subtle);
    border-color: var(--border);
  }}

  .badge-proved {{
    color: var(--proved-ink);
    background: var(--proved-bg);
    border-color: var(--proved-border);
  }}

  .badge-recorded {{
    color: var(--recorded-ink);
    background: var(--recorded-bg);
    border-color: var(--recorded-border);
  }}

  .fault-note {{
    margin: 0 0 10px;
    font-size: 15px;
    font-weight: 500;
    color: var(--ink);
    line-height: 1.5;
  }}

  .fault-quote {{
    margin: 0 0 12px;
    padding: 10px 14px;
    background: #faf9f5;
    border-left: 3px solid var(--border-strong);
    border-radius: 0 var(--radius-sm) var(--radius-sm) 0;
    font-family: var(--font-serif);
    font-size: 14.5px;
    color: var(--ink-secondary);
    line-height: 1.55;
    overflow-wrap: anywhere;
  }}

  .fault-footer {{
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    justify-content: space-between;
    gap: 8px 16px;
    padding-top: 10px;
    border-top: 1px solid var(--surface-subtle);
    font-size: 12.5px;
    color: var(--ink-muted);
  }}

  .meta-links {{
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: 8px 16px;
  }}

  .meta-item {{
    display: inline-flex;
    align-items: center;
    gap: 5px;
  }}

  .meta-item a {{
    font-family: var(--font-mono);
    font-size: 12px;
    font-weight: 500;
    display: inline-flex;
    align-items: center;
    gap: 3px;
  }}

  .ext-icon {{
    width: 11px;
    height: 11px;
    opacity: 0.7;
    flex-shrink: 0;
  }}

  .fault-id {{
    font-family: var(--font-mono);
    font-size: 11.5px;
    color: var(--ink-muted);
  }}

  mark {{
    background: #fef08a;
    color: var(--ink);
    padding: 0 2px;
    border-radius: 2px;
  }}

  .empty-state {{
    background: var(--surface);
    border: 1px dashed var(--border-strong);
    border-radius: var(--radius);
    padding: 48px 24px;
    text-align: center;
    color: var(--ink-secondary);
  }}

  .empty-state h3 {{
    margin: 0 0 6px;
    font-family: var(--font-serif);
    font-size: 1.2rem;
    color: var(--ink);
  }}

  .empty-state p {{
    margin: 0 0 16px;
    font-size: 14px;
    color: var(--ink-muted);
  }}

  .btn-primary {{
    border: 1px solid var(--accent);
    background: var(--accent);
    color: #ffffff;
    padding: 8px 16px;
    border-radius: var(--radius-sm);
    font-family: inherit;
    font-size: 13.5px;
    font-weight: 500;
    cursor: pointer;
  }}

  .btn-primary:hover {{
    background: #152b47;
  }}

  /* Footer */
  .site-footer {{
    border-top: 1px solid var(--border);
    padding: 20px 0 36px;
    color: var(--ink-muted);
    font-size: 12.5px;
  }}

  .footer-inner {{
    display: flex;
    flex-wrap: wrap;
    justify-content: space-between;
    gap: 8px 16px;
  }}

  @media (max-width: 640px) {{
    .header-meta {{ align-items: flex-start; }}
    .fault-card {{ padding: 14px 14px; }}
  }}
</style>
</head>
<body>
  <header class="site-header">
    <div class="container header-inner">
      <div>
        <div class="eyebrow">
          <span class="eyebrow-dot" aria-hidden="true"></span>
          EsLaw · Lean 4 Formal Verification
        </div>
        <h1>Spanish Legislation Fault Explorer</h1>
        <p class="subtitle">
          Structural, cross-reference, numbering, wording, and constitutional audit of Spanish consolidated statutes
          from official <strong>BOE Open Data</strong> XML, verified by Lean 4's kernel (<code>decide +kernel</code>).
        </p>
      </div>
      <div class="header-meta">
        <span>BOE snapshot {html.escape(generated_utc)}</span>
        <span>Source: <a href="https://www.boe.es/datosabiertos/" target="_blank" rel="noopener noreferrer">BOE Open Data API</a></span>
      </div>
    </div>
  </header>

  <main class="container">
    <!-- Top KPI Cards -->
    <section aria-label="Corpus verification summary">
      <div class="kpi-grid">
        <div class="kpi-card">
          <div class="kpi-label">Laws Modelled</div>
          <div class="kpi-value">{laws_modelled:,}</div>
          <div class="kpi-sub">{laws_in_scope:,} active · {laws_targets:,} repealed target{"s" if laws_targets != 1 else ""}</div>
        </div>
        <div class="kpi-card">
          <div class="kpi-label">Provisions (Sec)</div>
          <div class="kpi-value">{provs_total:,}</div>
          <div class="kpi-sub">{provs_live:,} in force · {provs_inactive:,} inactive</div>
        </div>
        <div class="kpi-card">
          <div class="kpi-label">Subdivisions</div>
          <div class="kpi-value">{subs_total:,}</div>
          <div class="kpi-sub">Apartados, letras &amp; ordinales</div>
        </div>
        <div class="kpi-card">
          <div class="kpi-label">Live Refs Proved</div>
          <div class="kpi-value">{refs_proved:,}</div>
          <div class="kpi-sub">Checked live in Lean kernel</div>
        </div>
        <div class="kpi-card">
          <div class="kpi-label">Total Faults</div>
          <div class="kpi-value">{faults_total:,}</div>
          <div class="kpi-sub">Across {laws_with_faults:,} statute{"s" if laws_with_faults != 1 else ""}</div>
        </div>
        <div class="kpi-card kpi-highlight">
          <div class="kpi-label">Kernel-Proved Faults</div>
          <div class="kpi-value">{faults_proved:,}</div>
          <div class="kpi-sub">{proved_pct:.1f}% proved · {faults_recorded:,} recorded</div>
        </div>
      </div>
    </section>

    <!-- Breakdown Bar Charts -->
    <section aria-label="Fault breakdown charts">
      <div class="charts-grid">
        <div class="panel">
          <div class="panel-head">
            <h2 class="panel-title">By Fault Family</h2>
            <span class="panel-hint">Click bar to filter</span>
          </div>
          <div class="bar-list" id="chart-family"></div>
        </div>
        <div class="panel">
          <div class="panel-head">
            <h2 class="panel-title">By Fault Kind</h2>
            <span class="panel-hint">Click bar to filter</span>
          </div>
          <div class="bar-list" id="chart-kind"></div>
        </div>
        <div class="panel">
          <div class="panel-head">
            <h2 class="panel-title">By Law</h2>
            <span class="panel-hint">Click bar to filter</span>
          </div>
          <div class="bar-list" id="chart-law"></div>
        </div>
      </div>
    </section>

    <!-- Search & Filters -->
    <section aria-label="Search and filter faults">
      <div class="controls-panel">
        <div class="search-row">
          <div class="search-wrap">
            <svg class="search-icon" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
              <circle cx="9" cy="9" r="6"></circle>
              <path d="M13.5 13.5L18 18" stroke-linecap="round"></path>
            </svg>
            <input
              type="search"
              id="search-input"
              class="search-input"
              placeholder="Search law code, article (e.g. a80, Art. 110), note, quote, BOE ID, introduced_by..."
              aria-label="Search faults"
              autocomplete="off"
              spellcheck="false"
            >
            <span class="search-kbd" id="search-kbd" aria-hidden="true">/</span>
            <button type="button" class="search-clear" id="search-clear" aria-label="Clear search">&times;</button>
          </div>
          <div class="select-group">
            <select id="kind-select" class="filter-select" aria-label="Filter by fault kind"></select>
            <select id="law-select" class="filter-select" aria-label="Filter by law"></select>
            <select id="sort-select" class="filter-select" aria-label="Sort faults">
              <option value="default">Sort: Default order</option>
              <option value="proved">Sort: Proved in Lean first</option>
              <option value="law">Sort: Law (A–Z)</option>
              <option value="kind">Sort: Kind (A–Z)</option>
              <option value="introduced">Sort: Latest amendment</option>
            </select>
          </div>
        </div>

        <div class="pill-rows">
          <div class="pill-group" id="family-pills" role="group" aria-label="Filter by fault family"></div>
          <div class="pill-group" id="basis-pills" role="group" aria-label="Filter by verification basis"></div>
        </div>
      </div>

      <div class="results-bar">
        <div class="results-count" id="results-count"></div>
        <button type="button" class="btn-reset" id="btn-reset">Reset filters</button>
      </div>

      <div class="fault-list" id="fault-list" aria-live="polite"></div>
    </section>
  </main>

  <footer class="site-footer">
    <div class="container footer-inner">
      <span>EsLaw — Formal Verification of Spanish Legislation in Lean 4 (zero <code>sorry</code>, zero <code>native_decide</code>, zero custom axioms).</span>
      <span>Data embedded from <code>results/summary.json</code> &amp; <code>results/faults.jsonl</code>.</span>
    </div>
  </footer>

<script>
(function () {{
  "use strict";

  const DATA = {embedded_json};
  const FAULTS = DATA.faults || [];
  const LAW_META = DATA.law_meta || {{}};
  const FAMILIES = DATA.families || ["reference", "numbering", "wording", "logic", "outdated"];

  const FAMILY_COLORS = {{
    reference: "#2563eb",
    numbering: "#b45309",
    wording:   "#7c3aed",
    logic:     "#be123c",
    outdated:  "#c2410c",
  }};

  const KIND_FAMILY = {{}};
  for (const f of FAULTS) {{
    if (f.kind && !KIND_FAMILY[f.kind]) KIND_FAMILY[f.kind] = f.family || "reference";
  }}

  const state = {{
    query: "",
    family: "all",
    kind: "all",
    law: "all",
    basis: "all", // "all" | "proved" | "recorded"
    sort: "default",
  }};

  // DOM references
  const searchInput = document.getElementById("search-input");
  const searchClear = document.getElementById("search-clear");
  const searchKbd   = document.getElementById("search-kbd");
  const kindSelect  = document.getElementById("kind-select");
  const lawSelect   = document.getElementById("law-select");
  const sortSelect  = document.getElementById("sort-select");
  const familyPills = document.getElementById("family-pills");
  const basisPills  = document.getElementById("basis-pills");
  const resultsCount = document.getElementById("results-count");
  const btnReset    = document.getElementById("btn-reset");
  const faultList   = document.getElementById("fault-list");
  const chartFamily = document.getElementById("chart-family");
  const chartKind   = document.getElementById("chart-kind");
  const chartLaw    = document.getElementById("chart-law");

  const EXT_SVG = '<svg class="ext-icon" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><path d="M4.5 2H2.5A1.5 1.5 0 0 0 1 3.5v6A1.5 1.5 0 0 0 2.5 11h6A1.5 1.5 0 0 0 10 9.5v-2M7 1h4v4M10.5 1.5L5.5 6.5" stroke-linecap="round" stroke-linejoin="round"/></svg>';

  function escHtml(str) {{
    return String(str == null ? "" : str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }}

  function escRegex(str) {{
    return str.replace(/[.*+?^${{}}()|[\\]\\\\]/g, "\\\\$&");
  }}

  function highlight(text, query) {{
    const raw = String(text == null ? "" : text);
    if (!query) return escHtml(raw);
    const terms = query.trim().split(/\\s+/).filter(Boolean);
    if (!terms.length) return escHtml(raw);
    const re = new RegExp("(" + terms.map(escRegex).join("|") + ")", "gi");
    return raw.split(re).map((part, idx) =>
      idx % 2 === 1 ? "<mark>" + escHtml(part) + "</mark>" : escHtml(part)
    ).join("");
  }}

  function formatProvisionKey(key) {{
    if (!key) return "";
    let m;
    if ((m = /^a(\\d+)([a-z]*)$/i.exec(key))) {{
      return "Art. " + m[1] + (m[2] ? " " + m[2] : "");
    }}
    if (key === "aunico") return "Art. único";
    if ((m = /^(da|dt|dd|df)(\\d*)([a-z]*)$/i.exec(key))) {{
      const labels = {{ da: "DA", dt: "DT", dd: "DD", df: "DF" }};
      return labels[m[1].toLowerCase()] + (m[2] ? " " + m[2] : " única") + (m[3] ? " " + m[3] : "");
    }}
    return key;
  }}

  function boeActUrl(boeId, anchor) {{
    const base = "https://www.boe.es/buscar/act.php?id=" + encodeURIComponent(boeId);
    return anchor ? base + "#" + encodeURIComponent(anchor) : base;
  }}

  function boeDocUrl(boeId) {{
    if (/^BOE-T-/i.test(boeId)) {{
      return "https://www.boe.es/buscar/doc.php?id=" + encodeURIComponent(boeId);
    }}
    return "https://www.boe.es/buscar/act.php?id=" + encodeURIComponent(boeId);
  }}

  // Precompute searchable haystack per fault
  const INDEXED_FAULTS = FAULTS.map((f, idx) => {{
    const lawName = (LAW_META[f.site_code] && LAW_META[f.site_code].name) || f.site_code || "";
    const ev = f.evidence || {{}};
    const parts = [
      f.id, f.site_code, lawName, f.site_boe, f.site_key, formatProvisionKey(f.site_key),
      f.family, f.kind, f.note, f.words, f.introduced_by,
      ev.type, ev.stc, ev.target_boe, ev.target_code, ev.num,
      ev.sec_boe, ev.sec_code, ev.sec_key, ev.path, ev.why,
    ];
    return {{
      fault: f,
      origIdx: idx,
      lawName: lawName,
      haystack: parts.filter(Boolean).join(" ").toLowerCase(),
    }};
  }});

  function countBy(list, fn) {{
    const map = Object.create(null);
    for (const item of list) {{
      const k = fn(item);
      if (k != null && k !== "") map[k] = (map[k] || 0) + 1;
    }}
    return map;
  }}

  const totalByFamily = countBy(FAULTS, f => f.family);
  const totalByKind   = countBy(FAULTS, f => f.kind);
  const totalByLaw    = countBy(FAULTS, f => f.site_code);
  const totalProved   = FAULTS.filter(f => f.proved).length;
  const totalRecorded = FAULTS.length - totalProved;

  function initDropdowns() {{
    const kinds = Object.keys(totalByKind).sort((a, b) => totalByKind[b] - totalByKind[a] || a.localeCompare(b));
    kindSelect.innerHTML =
      '<option value="all">All kinds (' + FAULTS.length + ')</option>' +
      kinds.map(k => '<option value="' + escHtml(k) + '">' + escHtml(k) + ' (' + totalByKind[k] + ')</option>').join("");

    const laws = Object.keys(totalByLaw).sort((a, b) => totalByLaw[b] - totalByLaw[a] || a.localeCompare(b));
    lawSelect.innerHTML =
      '<option value="all">All laws (' + laws.length + ')</option>' +
      laws.map(code => {{
        const title = (LAW_META[code] && LAW_META[code].name) || code;
        const shortTitle = title.length > 44 ? title.slice(0, 41) + "..." : title;
        const label = shortTitle !== code ? code + " — " + shortTitle : code;
        return '<option value="' + escHtml(code) + '">' + escHtml(label) + ' (' + totalByLaw[code] + ')</option>';
      }}).join("");
  }}

  function renderPills() {{
    const famItems = [
      {{ id: "all", label: "All", count: FAULTS.length }},
      ...FAMILIES.map(fam => ({{ id: fam, label: fam, count: totalByFamily[fam] || 0 }})),
    ];
    familyPills.innerHTML =
      '<span class="pill-group-label">Family</span>' +
      famItems.map(item => {{
        const active = state.family === item.id ? " active" : "";
        const dot = item.id !== "all"
          ? '<span class="color-dot" style="background:' + (state.family === item.id ? "#ffffff" : (FAMILY_COLORS[item.id] || "#64748b")) + '"></span>'
          : "";
        return '<button type="button" class="pill' + active + '" data-family="' + escHtml(item.id) + '">' +
          dot + escHtml(item.label) + ' <span class="pill-count">' + item.count + '</span></button>';
      }}).join("");

    const basisItems = [
      {{ id: "all", label: "All", count: FAULTS.length }},
      {{ id: "proved", label: "Proved in Lean", count: totalProved }},
      {{ id: "recorded", label: "Recorded", count: totalRecorded }},
    ];
    basisPills.innerHTML =
      '<span class="pill-group-label">Basis</span>' +
      basisItems.map(item => {{
        const active = state.basis === item.id ? " active" : "";
        return '<button type="button" class="pill' + active + '" data-basis="' + escHtml(item.id) + '">' +
          escHtml(item.label) + ' <span class="pill-count">' + item.count + '</span></button>';
      }}).join("");
  }}

  function renderBarChart(container, rows, activeValue, onSelect) {{
    const maxVal = Math.max(1, ...rows.map(r => r.count));
    container.innerHTML = rows.map(row => {{
      const pct = row.count === 0 ? 0 : Math.max(3, Math.round((row.count / maxVal) * 100));
      const isActive = activeValue === row.key;
      const cls = "bar-row" + (isActive ? " is-active" : "") + (row.count === 0 ? " is-zero" : "");
      const dotHtml = row.color ? '<span class="color-dot" style="background:' + row.color + '"></span>' : "";
      const labelInner = row.mono ? "<code>" + escHtml(row.label) + "</code>" : escHtml(row.label);
      return '<button type="button" class="' + cls + '" data-key="' + escHtml(row.key) + '" title="' + escHtml(row.tooltip || row.label) + '">' +
        '<span class="bar-label">' + dotHtml + labelInner + '</span>' +
        '<span class="bar-track"><span class="bar-fill' + (row.count === 0 ? " is-zero" : "") + '" style="width:' + pct + '%;background:' + (row.color || "#1e3a5f") + '"></span></span>' +
        '<span class="bar-count">' + row.count + '</span>' +
      '</button>';
    }}).join("");

    container.querySelectorAll(".bar-row").forEach(btn => {{
      btn.addEventListener("click", () => {{
        const key = btn.getAttribute("data-key");
        onSelect(key);
      }});
    }});
  }}

  function renderCharts() {{
    const famRows = FAMILIES.map(fam => ({{
      key: fam,
      label: fam,
      count: totalByFamily[fam] || 0,
      color: FAMILY_COLORS[fam] || "#1e3a5f",
      mono: false,
      tooltip: "Filter by family: " + fam,
    }}));
    renderBarChart(chartFamily, famRows, state.family, key => {{
      state.family = state.family === key ? "all" : key;
      update();
    }});

    const kindRows = Object.keys(totalByKind)
      .sort((a, b) => totalByKind[b] - totalByKind[a] || a.localeCompare(b))
      .map(k => ({{
        key: k,
        label: k,
        count: totalByKind[k],
        color: FAMILY_COLORS[KIND_FAMILY[k]] || "#1e3a5f",
        mono: true,
        tooltip: "Filter by kind: " + k,
      }}));
    renderBarChart(chartKind, kindRows, state.kind, key => {{
      state.kind = state.kind === key ? "all" : key;
      kindSelect.value = state.kind;
      update();
    }});

    const lawRows = Object.keys(totalByLaw)
      .sort((a, b) => totalByLaw[b] - totalByLaw[a] || a.localeCompare(b))
      .map(code => ({{
        key: code,
        label: code,
        count: totalByLaw[code],
        color: "#1e3a5f",
        mono: true,
        tooltip: (LAW_META[code] && LAW_META[code].name) || code,
      }}));
    renderBarChart(chartLaw, lawRows, state.law, key => {{
      state.law = state.law === key ? "all" : key;
      lawSelect.value = state.law;
      update();
    }});
  }}

  function renderEvidenceMeta(fault) {{
    const ev = fault.evidence || {{}};
    const pieces = [];

    if (ev.type === "notAmong" && ev.target_boe) {{
      pieces.push(
        '<span class="meta-item">Target: <a href="' + boeActUrl(ev.target_boe) +
        '" target="_blank" rel="noopener noreferrer">' + escHtml(ev.target_code || ev.target_boe) +
        " (" + escHtml(ev.num || "") + " missing)" + EXT_SVG + "</a></span>"
      );
    }} else if ((ev.type === "inactive" || ev.type === "missing") && ev.sec_boe) {{
      const anchor = ev.sec_key || "";
      const targetLabel = (ev.sec_code || ev.sec_boe) + " " + formatProvisionKey(ev.sec_key) + (ev.path ? " [" + ev.path + "]" : "");
      pieces.push(
        '<span class="meta-item">Target: <a href="' + boeActUrl(ev.sec_boe, anchor) +
        '" target="_blank" rel="noopener noreferrer">' + escHtml(targetLabel) + EXT_SVG + "</a></span>"
      );
    }} else if (ev.type === "duplicate" && ev.path) {{
      pieces.push(
        '<span class="meta-item">Duplicate path: <code>' + escHtml(ev.path) + "</code></span>"
      );
    }} else if (ev.type === "annulledByTC" && ev.stc) {{
      pieces.push(
        '<span class="meta-item">TC ruling: <a href="' + boeDocUrl(ev.stc) +
        '" target="_blank" rel="noopener noreferrer">' + escHtml(ev.stc) + EXT_SVG + "</a></span>"
      );
    }} else if (ev.type === "reading" && ev.why) {{
      pieces.push('<span class="meta-item">Check: ' + escHtml(ev.why) + "</span>");
    }}

    return pieces.join("");
  }}

  function renderFaultCard(item, query) {{
    const f = item.fault;
    const fam = f.family || "reference";
    const provLabel = formatProvisionKey(f.site_key);
    const actUrl = boeActUrl(f.site_boe);
    const provUrl = boeActUrl(f.site_boe, f.site_key);
    const basisHtml = f.proved
      ? '<span class="badge badge-proved" title="Checked directly by Lean 4 kernel">✓ Proved in Lean</span>'
      : '<span class="badge badge-recorded" title="Recorded from official BOE metadata or reading">○ Recorded</span>';

    let introHtml = "";
    if (f.introduced_by) {{
      const introBoe = String(f.introduced_by);
      if (/^BOE-/i.test(introBoe)) {{
        introHtml =
          '<span class="meta-item">Introduced by: <a href="' + boeActUrl(introBoe) +
          '" target="_blank" rel="noopener noreferrer">' + highlight(introBoe, query) + EXT_SVG + "</a></span>";
      }} else {{
        introHtml = '<span class="meta-item">Introduced by: <code>' + highlight(introBoe, query) + "</code></span>";
      }}
    }}

    const quoteHtml = f.words
      ? '<blockquote class="fault-quote">“' + highlight(f.words, query) + '”</blockquote>'
      : "";

    return (
      '<article class="fault-card" data-family="' + escHtml(fam) + '">' +
        '<div class="fault-top">' +
          '<div class="fault-loc-group">' +
            '<a class="law-badge" href="' + provUrl + '" target="_blank" rel="noopener noreferrer" title="' + escHtml(item.lawName) + ' — open provision in BOE">' +
              '<span>' + highlight(f.site_code, query) + '</span>' +
              '<span class="prov-key">' + highlight(provLabel || f.site_key, query) + '</span>' +
              EXT_SVG +
            '</a>' +
            '<span class="badge badge-fam-' + escHtml(fam) + '">' + escHtml(fam) + '</span>' +
            '<span class="badge badge-kind">' + highlight(f.kind, query) + '</span>' +
          '</div>' +
          basisHtml +
        '</div>' +
        '<p class="fault-note">' + highlight(f.note, query) + '</p>' +
        quoteHtml +
        '<div class="fault-footer">' +
          '<div class="meta-links">' +
            '<span class="meta-item">BOE: <a href="' + actUrl + '" target="_blank" rel="noopener noreferrer">' +
              highlight(f.site_boe, query) + EXT_SVG + '</a></span>' +
            introHtml +
            renderEvidenceMeta(f) +
          '</div>' +
          '<span class="fault-id" title="Stable fault ID">#' + highlight(f.id, query) + '</span>' +
        '</div>' +
      '</article>'
    );
  }}

  function getFiltered() {{
    const terms = state.query.trim().toLowerCase().split(/\\s+/).filter(Boolean);
    const out = INDEXED_FAULTS.filter(item => {{
      const f = item.fault;
      if (state.family !== "all" && f.family !== state.family) return false;
      if (state.kind !== "all" && f.kind !== state.kind) return false;
      if (state.law !== "all" && f.site_code !== state.law) return false;
      if (state.basis === "proved" && !f.proved) return false;
      if (state.basis === "recorded" && f.proved) return false;
      if (terms.length) {{
        for (const t of terms) {{
          if (!item.haystack.includes(t)) return false;
        }}
      }}
      return true;
    }});

    if (state.sort === "proved") {{
      out.sort((a, b) => (b.fault.proved ? 1 : 0) - (a.fault.proved ? 1 : 0) || a.origIdx - b.origIdx);
    }} else if (state.sort === "law") {{
      out.sort((a, b) => (a.fault.site_code || "").localeCompare(b.fault.site_code || "") || (a.fault.site_key || "").localeCompare(b.fault.site_key || ""));
    }} else if (state.sort === "kind") {{
      out.sort((a, b) => (a.fault.kind || "").localeCompare(b.fault.kind || "") || a.origIdx - b.origIdx);
    }} else if (state.sort === "introduced") {{
      out.sort((a, b) => (b.fault.introduced_by || "").localeCompare(a.fault.introduced_by || "") || a.origIdx - b.origIdx);
    }} else {{
      out.sort((a, b) => a.origIdx - b.origIdx);
    }}
    return out;
  }}

  function hasActiveFilters() {{
    return Boolean(
      state.query.trim() ||
      state.family !== "all" ||
      state.kind !== "all" ||
      state.law !== "all" ||
      state.basis !== "all"
    );
  }}

  function resetFilters() {{
    state.query = "";
    state.family = "all";
    state.kind = "all";
    state.law = "all";
    state.basis = "all";
    searchInput.value = "";
    kindSelect.value = "all";
    lawSelect.value = "all";
    update();
  }}

  function update() {{
    const filtered = getFiltered();
    const provedShown = filtered.filter(i => i.fault.proved).length;
    const active = hasActiveFilters();

    searchClear.classList.toggle("visible", state.query.length > 0);
    searchKbd.style.display = state.query.length > 0 ? "none" : "";
    btnReset.classList.toggle("visible", active);

    resultsCount.innerHTML =
      "Showing <strong>" + filtered.length + "</strong> of <strong>" + FAULTS.length + "</strong> faults" +
      " (" + provedShown + " proved in Lean, " + (filtered.length - provedShown) + " recorded)";

    renderPills();
    renderCharts();

    if (filtered.length === 0) {{
      faultList.innerHTML =
        '<div class="empty-state">' +
          '<h3>No matching faults</h3>' +
          '<p>Try broadening your search query or clearing one of the active filters.</p>' +
          '<button type="button" class="btn-primary" id="empty-reset">Reset all filters</button>' +
        '</div>';
      const emptyBtn = document.getElementById("empty-reset");
      if (emptyBtn) emptyBtn.addEventListener("click", resetFilters);
      return;
    }}

    faultList.innerHTML = filtered.map(item => renderFaultCard(item, state.query)).join("");
  }}

  // Event listeners
  searchInput.addEventListener("input", e => {{
    state.query = e.target.value;
    update();
  }});

  searchClear.addEventListener("click", () => {{
    state.query = "";
    searchInput.value = "";
    searchInput.focus();
    update();
  }});

  kindSelect.addEventListener("change", e => {{
    state.kind = e.target.value;
    update();
  }});

  lawSelect.addEventListener("change", e => {{
    state.law = e.target.value;
    update();
  }});

  sortSelect.addEventListener("change", e => {{
    state.sort = e.target.value;
    update();
  }});

  familyPills.addEventListener("click", e => {{
    const btn = e.target.closest("button[data-family]");
    if (!btn) return;
    state.family = btn.getAttribute("data-family");
    update();
  }});

  basisPills.addEventListener("click", e => {{
    const btn = e.target.closest("button[data-basis]");
    if (!btn) return;
    state.basis = btn.getAttribute("data-basis");
    update();
  }});

  btnReset.addEventListener("click", resetFilters);

  document.addEventListener("keydown", e => {{
    if (e.key === "/" && document.activeElement !== searchInput &&
        !["INPUT", "TEXTAREA", "SELECT"].includes(document.activeElement.tagName)) {{
      e.preventDefault();
      searchInput.focus();
    }} else if (e.key === "Escape" && document.activeElement === searchInput && state.query) {{
      state.query = "";
      searchInput.value = "";
      update();
    }}
  }});

  // Initial render
  initDropdowns();
  update();
}})();
</script>
</body>
</html>
"""


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Build the self-contained static HTML fault explorer at results/index.html."
    )
    parser.add_argument("--summary", type=Path, default=SUMMARY_PATH, help=f"Path to summary.json (default: {SUMMARY_PATH})")
    parser.add_argument("--faults", type=Path, default=FAULTS_PATH, help=f"Path to faults.jsonl (default: {FAULTS_PATH})")
    parser.add_argument("--output", type=Path, default=OUTPUT_PATH, help=f"Output HTML path (default: {OUTPUT_PATH})")
    args = parser.parse_args()

    summary, faults = load_data(args.summary, args.faults)
    html_out = render_html(summary, faults)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(html_out, encoding="utf-8")

    size_kb = args.output.stat().st_size / 1024.0
    print(
        f"Built {args.output} ({size_kb:.1f} KiB) embedding {len(faults)} faults "
        f"({summary.get('faults_proved_in_lean', 0)} proved in Lean, {summary.get('faults_recorded', 0)} recorded)."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
