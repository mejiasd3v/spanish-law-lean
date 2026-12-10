#!/usr/bin/env python3
"""Coverage of the EsLaw corpus against the full BOE consolidated-legislation catalog.

Inputs (all local caches, gitignored):
  build/boe_catalog.json   full catalog from `tools/boe_catalog.py --fetch-catalog`
  build/alias_index.json   canonical citation -> BOE id map (same command)
  build/parsed/*.json      parsed corpus laws from `tools/boe_parse.py`
  EsLaw/, TaxCalc/, ...    generated and hand-written Lean sources

Output:
  results/coverage.json    compact aggregates (no raw catalog), committed to git

Usage:
    python3 tools/coverage.py                 # use cached catalog
    python3 tools/coverage.py --fetch         # refresh the full catalog first (about 13 API pages)
    python3 tools/coverage.py --allow-partial # accept a catalog fetched with --max-items
    python3 tools/coverage.py --sample 120    # also size a seeded random sample of vigente norms
                                              # (one /texto request each, cached in build/coverage_sample/)

Depth levels (see ROADMAP.md for the full definition of done):
  L0 catalogued      law is in the BOE consolidated catalog
  L1 structure       Lean module with kernel-checked `Index` (`by decide +kernel`)
  L2 refs closed     L1, and every statute citation in its in-force text resolves to a law
                     that is itself at L1 (so the reference pass can prove or fault it)
  L3 norms           L2-ready law with an `EsLaw/Rules/<code>.lean` module whose every
                     provision has `Coverage.ok` and `Coverage.complete` theorems
  L4 executable      computable semantics whose library imports the law's L1 module
  L5 cross-statute   kernel-checked theorems in a library importing >= 2 law modules
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import time
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

sys.path.insert(0, str(Path(__file__).resolve().parent))

import boe_catalog  # noqa: E402
from corpus import PHASE1_LAWS  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
PARSED_DIR = ROOT / "build" / "parsed"
OUT_PATH = ROOT / "results" / "coverage.json"
SAMPLE_OUT_PATH = ROOT / "results" / "coverage_sample.json"
SAMPLE_DIR = ROOT / "build" / "coverage_sample"

# Libraries outside EsLaw that carry semantics. `executable` marks a library with
# computable rules for the laws it models (L4 candidates). Linkage to L1 modules is
# detected from `import EsLaw.Laws.*` / `import EsLaw.Const.*` lines, not declared here.
# `cross_statute` marks theorems about statutes themselves (BillLint imports several laws,
# but its theorems are about a demo bill, so it does not count for L5).
SEMANTIC_LIBS: dict[str, dict[str, Any]] = {
    "TaxCalc": {"executable": True, "models": ["IRPF"], "cross_statute": False},
    "TaxMandate": {"executable": False, "models": [], "cross_statute": True},
    "TitleX": {"executable": False, "models": ["CE"], "cross_statute": False},
    "BillLint": {"executable": False, "models": [], "cross_statute": False},
}

# Statute citations in running text. Longest rango first so "Real Decreto Legislativo"
# wins over "Real Decreto". Orders use the departmental "HAC/1234/2019" numbering.
CITE_RE = re.compile(
    r"\b(Ley\s+Orgánica|Real\s+Decreto\s+Legislativo|Real\s+Decreto-ley|Real\s+Decreto|"
    r"Decreto\s+Legislativo|Decreto-ley|Ley\s+Foral|Ley|Orden)\s+"
    r"((?:[A-Z]{2,6}/)?\d{1,5}/\d{4})\b"
)
EU_RE = re.compile(
    r"\b(Reglamento|Directiva|Decisión)\s+(?:de\s+Ejecución\s+|Delegad[oa]\s+)?"
    r"(?:\((?:UE|CE|CEE|Euratom)\)\s+)?(?:n\.?\s*º\s*|número\s+)?(\d{1,4}/\d{1,4})"
)


def _norm_space(s: str) -> str:
    return re.sub(r"\s+", " ", s).strip()


def _decade(fecha: str) -> str:
    return f"{fecha[:3]}0s" if len(fecha) >= 4 and fecha[:4].isdigit() else "(unknown)"


def load_catalog_doc(allow_partial: bool) -> dict[str, Any]:
    if not boe_catalog.CATALOG_PATH.exists():
        raise SystemExit("build/boe_catalog.json missing. Run: python3 tools/coverage.py --fetch")
    doc = json.loads(boe_catalog.CATALOG_PATH.read_text(encoding="utf-8"))
    if not doc.get("complete") and not allow_partial:
        raise SystemExit(
            f"build/boe_catalog.json is not marked complete ({doc.get('count')} items). "
            "Run with --fetch, or pass --allow-partial."
        )
    return doc


def universe_stats(items: list[dict[str, Any]]) -> dict[str, Any]:
    ft = boe_catalog._field_text
    by_ambito: Counter[str] = Counter()
    by_ambito_vig: dict[str, Counter[str]] = defaultdict(Counter)
    by_estado: Counter[str] = Counter()
    by_decade: dict[str, Counter[str]] = defaultdict(Counter)
    by_ccaa: dict[str, Counter[str]] = defaultdict(Counter)
    by_rango: dict[str, Counter[str]] = defaultdict(Counter)
    for it in items:
        amb = ft(it.get("ambito")) or "(unknown)"
        vig = "agotada" if boe_catalog._is_expired(it) else "vigente"
        rango = ft(it.get("rango")) or "(unknown)"
        by_ambito[amb] += 1
        by_ambito_vig[amb][vig] += 1
        by_estado[ft(it.get("estado_consolidacion")) or "(unknown)"] += 1
        by_decade[_decade(str(it.get("fecha_disposicion") or ""))][amb] += 1
        if amb == "Autonómico":
            by_ccaa[ft(it.get("departamento")) or "(unknown)"][vig] += 1
        r = by_rango[rango]
        r["total"] += 1
        r[amb.lower().replace("ó", "o")] += 1
        r[vig] += 1
        if amb == "Estatal" and vig == "vigente":
            r["estatal_vigente"] += 1
    return {
        "total": len(items),
        "by_ambito": {k: {"total": by_ambito[k], **dict(by_ambito_vig[k])} for k in sorted(by_ambito)},
        "by_vigencia": dict(Counter(("agotada" if boe_catalog._is_expired(i) else "vigente") for i in items)),
        "by_estado_consolidacion": dict(by_estado.most_common()),
        "by_decade": {k: dict(by_decade[k]) for k in sorted(by_decade)},
        "by_rango": {k: dict(by_rango[k]) for k in sorted(by_rango, key=lambda k: -by_rango[k]["total"])},
        "autonomico_by_departamento": {
            k: dict(by_ccaa[k]) for k in sorted(by_ccaa, key=lambda k: -sum(by_ccaa[k].values()))
        },
    }


def lean_imports(lib: str) -> set[str]:
    """Law codes whose L1 module (`EsLaw.Laws.X` / `EsLaw.Const.X`) a library imports."""
    codes: set[str] = set()
    for f in (ROOT / lib).rglob("*.lean"):
        for m in re.finditer(r"^import\s+EsLaw\.(?:Laws|Const)\.(\w+)", f.read_text(encoding="utf-8"), re.M):
            codes.add(m.group(1))
    return codes


def has_theorems(lib: str) -> bool:
    return any(
        re.search(r"^theorem\s", f.read_text(encoding="utf-8"), re.M) for f in (ROOT / lib).rglob("*.lean")
    )


def scan_citations(alias: dict[str, dict[str, Any]], corpus_ids: set[str]) -> tuple[dict, dict, dict]:
    """Count statute and EU citations in the in-force text of in-scope corpus laws."""
    per_target: dict[str, dict[str, Any]] = {}
    per_law: dict[str, Counter[str]] = defaultdict(Counter)
    unresolved: Counter[str] = Counter()
    eu: Counter[str] = Counter()
    for law in PHASE1_LAWS:
        if not law.in_scope:
            continue
        path = PARSED_DIR / f"{law.boe_id}.json"
        if not path.exists():
            continue
        provisions = json.loads(path.read_text(encoding="utf-8"))["provisions"]
        for prov in provisions.values():
            if prov.get("status") != "inForce":
                continue
            text = _norm_space(" ".join(prov.get("paragraphs") or []))
            seen_here: set[str] = set()
            for m in CITE_RE.finditer(text):
                key = f"{_norm_space(m.group(1))} {m.group(2)}"
                rec = alias.get(key)
                if rec is not None and rec["ambito"] != "Estatal":
                    # Corpus laws are estatal: a bare "Ley 21/2001" means the estatal law. When
                    # the only catalog match is autonómico, the estatal target is not consolidated.
                    rec = None
                    key = key + " [only autonómico match]"
                if rec is None:
                    unresolved[key] += 1
                    per_law[law.code]["unresolved"] += 1
                    continue
                tid = rec["boe_id"]
                if tid == law.boe_id:
                    continue
                kind = "in_corpus" if tid in corpus_ids else "external"
                per_law[law.code][kind] += 1
                t = per_target.setdefault(
                    tid,
                    {
                        "boe_id": tid,
                        "cite": key,
                        "titulo": rec["titulo"][:160],
                        "rango": rec["rango"],
                        "ambito": rec["ambito"],
                        "vigente": not rec["vigencia_agotada"],
                        "in_corpus": tid in corpus_ids,
                        "mentions": 0,
                        "provisions": 0,
                        "citing_laws": set(),
                    },
                )
                t["mentions"] += 1
                if tid not in seen_here:
                    t["provisions"] += 1
                    seen_here.add(tid)
                t["citing_laws"].add(law.code)
            for m in EU_RE.finditer(text):
                eu[f"{m.group(1)} {m.group(2)}"] += 1
    for t in per_target.values():
        t["citing_laws"] = sorted(t["citing_laws"])
    return per_target, {k: dict(v) for k, v in per_law.items()}, {"unresolved": unresolved, "eu": eu}


def corpus_levels(catalog_by_id: dict[str, dict[str, Any]], per_law_cites: dict, per_target: dict) -> list[dict]:
    lib_imports = {lib: lean_imports(lib) for lib in SEMANTIC_LIBS}
    lib_theorems = {lib: has_theorems(lib) for lib in SEMANTIC_LIBS}
    corpus_ids = {law.boe_id for law in PHASE1_LAWS}
    rows = []
    for law in PHASE1_LAWS:
        item = catalog_by_id.get(law.boe_id)
        l1_file = ROOT / "EsLaw" / (law.module.replace(".", "/") + ".lean")
        l1 = l1_file.exists() and "by decide +kernel" in l1_file.read_text(encoding="utf-8")
        ext_targets = sorted(
            tid for tid, t in per_target.items() if law.code in t["citing_laws"] and tid not in corpus_ids
        )
        cites = per_law_cites.get(law.code, {})
        l2 = l1 and law.in_scope and not ext_targets and not cites.get("unresolved")
        rules = ROOT / "EsLaw" / "Rules" / f"{law.code}.lean"
        rules_text = rules.read_text(encoding="utf-8") if rules.exists() else ""
        has_rules = "Coverage" in rules_text
        # Items the rules module marks as not yet read, and items classified by heuristic.
        unread_items = rules_text.count("read := false")
        auto_items = rules_text.count("basis := .auto")
        l4 = [lib for lib, c in SEMANTIC_LIBS.items() if c["executable"] and law.code in c["models"]]
        l4_linked = [lib for lib in l4 if law.code in lib_imports[lib]]
        l5 = [lib for lib, c in SEMANTIC_LIBS.items() if c["cross_statute"] and law.code in lib_imports[lib]
              and len(lib_imports[lib]) >= 2 and lib_theorems[lib]]
        rows.append(
            {
                "code": law.code,
                "boe_id": law.boe_id,
                "in_scope": law.in_scope,
                "rango": boe_catalog._field_text(item.get("rango")) if item else None,
                "vigente": (not boe_catalog._is_expired(item)) if item else None,
                "L0": item is not None,
                "L1": l1,
                "L2": l2,
                "L3": has_rules and unread_items == 0,
                "L3_partial": has_rules and unread_items > 0,
                "L3_unread_items": unread_items,
                "L3_auto_items": auto_items,
                "L4_partial_unlinked": [lib for lib in l4 if lib not in l4_linked],
                "L4": bool(l4_linked),
                "L5": l5,
                "cites_in_corpus": cites.get("in_corpus", 0),
                "cites_external": cites.get("external", 0),
                "cites_unresolved": cites.get("unresolved", 0),
                "external_targets": len(ext_targets),
            }
        )
    return rows


def _size_text(xml: str) -> dict[str, int]:
    """Size one consolidated text: precepto blocks, versions, and paragraph bytes."""
    return {
        "preceptos": xml.count('tipo="precepto"'),
        "versions": xml.count("<version "),
        "bytes": len(xml.encode("utf-8")),
    }


def _stats(values: list[int]) -> dict[str, float]:
    n = len(values)
    if not n:
        return {"n": 0}
    xs = sorted(values)
    mean = sum(xs) / n
    var = sum((x - mean) ** 2 for x in xs) / (n - 1) if n > 1 else 0.0
    se = (var / n) ** 0.5
    return {
        "n": n,
        "mean": round(mean, 2),
        "median": xs[n // 2],
        "p90": xs[min(n - 1, int(0.9 * n))],
        "max": xs[-1],
        "stderr": round(se, 2),
        "ci95_low": round(mean - 1.96 * se, 2),
        "ci95_high": round(mean + 1.96 * se, 2),
    }


def sample_sizes(items: list[dict[str, Any]], n: int, seed: int, delay: float) -> dict[str, Any]:
    """Seeded random sample of vigente norms per ámbito, sized from their /texto XML."""
    import random

    ft = boe_catalog._field_text
    corpus_ids = {law.boe_id for law in PHASE1_LAWS}
    SAMPLE_DIR.mkdir(parents=True, exist_ok=True)
    out: dict[str, Any] = {"seed": seed, "per_ambito": n, "strata": {}}
    for amb in ("Estatal", "Autonómico"):
        pool = sorted(
            (i["identificador"] for i in items
             if ft(i.get("ambito")) == amb and not boe_catalog._is_expired(i) and i["identificador"] not in corpus_ids)
        )
        picked = random.Random(f"{seed}:{amb}").sample(pool, min(n, len(pool)))
        rows = []
        for boe_id in picked:
            cache = SAMPLE_DIR / f"{boe_id}.xml"
            if not cache.exists() or cache.stat().st_size == 0:
                try:
                    cache.write_bytes(boe_catalog._http_get(
                        f"{boe_catalog.LAW_API_BASE}/{boe_id}/texto", accept="application/xml"))
                except Exception as exc:  # recorded, not fatal
                    rows.append({"boe_id": boe_id, "error": str(exc)[:120]})
                    continue
                if delay > 0:
                    time.sleep(delay)
            rows.append({"boe_id": boe_id, **_size_text(cache.read_text(encoding="utf-8", errors="replace"))})
        ok = [r for r in rows if "error" not in r]
        out["strata"][amb] = {
            "pool": len(pool),
            "fetched": len(ok),
            "errors": len(rows) - len(ok),
            "preceptos": _stats([r["preceptos"] for r in ok]),
            "versions": _stats([r["versions"] for r in ok]),
            "bytes": _stats([r["bytes"] for r in ok]),
            "zero_precepto_texts": sum(1 for r in ok if r["preceptos"] == 0),
            "rows": rows,
        }
    corpus_rows = []
    for law in PHASE1_LAWS:
        f = ROOT / "data" / "boe" / law.boe_id / "texto.xml"
        if f.exists():
            corpus_rows.append(_size_text(f.read_text(encoding="utf-8")))
    out["corpus"] = {
        "laws": len(corpus_rows),
        "preceptos": sum(r["preceptos"] for r in corpus_rows),
        "versions": sum(r["versions"] for r in corpus_rows),
        "bytes": sum(r["bytes"] for r in corpus_rows),
    }
    return out


def drift_and_churn(items: list[dict[str, Any]], fetched_at: str) -> dict[str, Any]:
    """Compare cached corpus XML against the catalog, and count catalog updates per window."""
    from datetime import timedelta

    by_id = {str(i.get("identificador")): i for i in items}
    stale = []
    for law in PHASE1_LAWS:
        meta = ROOT / "data" / "boe" / law.boe_id / "metadatos.xml"
        m = re.search(r"<fecha_actualizacion>(\w+)</fecha_actualizacion>",
                      meta.read_text(encoding="utf-8")) if meta.exists() else None
        cached = m.group(1) if m else None
        upstream = str((by_id.get(law.boe_id) or {}).get("fecha_actualizacion") or "") or None
        if cached != upstream:
            stale.append({"code": law.code, "boe_id": law.boe_id, "cached": cached, "upstream": upstream})
    ref = datetime.strptime(fetched_at[:10], "%Y-%m-%d")
    stamps = [str(i.get("fecha_actualizacion") or "")[:8] for i in items]
    churn = {}
    for days in (1, 7, 30, 365):
        since = (ref - timedelta(days=days)).strftime("%Y%m%d")
        churn[f"updated_last_{days}d"] = sum(1 for st in stamps if st > since)
    corpus_ids = {law.boe_id for law in PHASE1_LAWS}
    since30 = (ref - timedelta(days=30)).strftime("%Y%m%d")
    churn["corpus_updated_last_30d"] = sum(
        1 for i in items if i["identificador"] in corpus_ids and str(i.get("fecha_actualizacion"))[:8] > since30)
    return {"corpus_cached_vs_upstream_mismatch": len(stale), "stale": stale, "catalog_churn": churn}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--fetch", action="store_true", help="refresh the full BOE catalog first")
    ap.add_argument("--allow-partial", action="store_true", help="accept a capped catalog")
    ap.add_argument("--top", type=int, default=60, help="external citation targets to keep (default 60)")
    ap.add_argument("--sample", type=int, default=0, help="vigente norms to sample per ámbito (0 = skip)")
    ap.add_argument("--seed", type=int, default=1, help="sample seed (default 1)")
    args = ap.parse_args()

    if args.fetch:
        items = boe_catalog.fetch_catalog()
        boe_catalog.save_catalog_and_index(items, complete=True)
    doc = load_catalog_doc(args.allow_partial)
    items = doc["items"]
    alias = json.loads(boe_catalog.ALIAS_INDEX_PATH.read_text(encoding="utf-8"))
    by_id = {str(i.get("identificador")): i for i in items}
    corpus_ids = {law.boe_id for law in PHASE1_LAWS}

    universe = universe_stats(items)
    per_target, per_law_cites, misc = scan_citations(alias, corpus_ids)
    levels = corpus_levels(by_id, per_law_cites, per_target)

    ft = boe_catalog._field_text
    estatal_vig = [i for i in items if ft(i.get("ambito")) == "Estatal" and not boe_catalog._is_expired(i)]
    in_corpus_estatal_vig = [i for i in estatal_vig if i["identificador"] in corpus_ids]
    by_rango_cov: dict[str, dict[str, int]] = {}
    for i in estatal_vig:
        r = by_rango_cov.setdefault(ft(i.get("rango")), {"estatal_vigente": 0, "in_corpus": 0})
        r["estatal_vigente"] += 1
        r["in_corpus"] += i["identificador"] in corpus_ids

    external = sorted(
        (t for t in per_target.values() if not t["in_corpus"]),
        key=lambda t: (-len(t["citing_laws"]), -t["provisions"], -t["mentions"], t["boe_id"]),
    )
    total_cites = sum(t["mentions"] for t in per_target.values())
    ext_cites = sum(t["mentions"] for t in external)
    unresolved_total = sum(misc["unresolved"].values())

    level_counts = {
        "L0": sum(r["L0"] for r in levels),
        "L1": sum(r["L1"] for r in levels),
        "L2": sum(r["L2"] for r in levels),
        "L3": sum(r["L3"] for r in levels),
        "L3_partial": sum(r["L3_partial"] for r in levels),
        "L3_all_curated": sum(r["L3"] and r["L3_auto_items"] == 0 for r in levels),
        "L4": sum(r["L4"] for r in levels),
        "L4_partial_unlinked": sum(bool(r["L4_partial_unlinked"]) for r in levels),
        "L5": sum(bool(r["L5"]) for r in levels),
    }

    out = {
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "generator": "tools/coverage.py",
        "catalog": {
            "source": doc.get("source"),
            "fetched_at": doc.get("fetched_at"),
            "complete": bool(doc.get("complete")),
            "count": len(items),
            "max_fecha_actualizacion": max(str(i.get("fecha_actualizacion") or "") for i in items),
        },
        "universe": universe,
        "corpus": {
            "laws": len(PHASE1_LAWS),
            "in_scope": sum(law.in_scope for law in PHASE1_LAWS),
            "in_catalog": sum(r["L0"] for r in levels),
            "estatal_vigente_universe": len(estatal_vig),
            "estatal_vigente_in_corpus": len(in_corpus_estatal_vig),
            "estatal_vigente_pct": round(100.0 * len(in_corpus_estatal_vig) / len(estatal_vig), 3),
            "catalog_pct": round(100.0 * sum(r["L0"] for r in levels) / len(items), 3),
            "estatal_vigente_by_rango": dict(
                sorted(by_rango_cov.items(), key=lambda kv: -kv[1]["estatal_vigente"])
            ),
        },
        "levels": {"counts": level_counts, "laws": levels},
        "drift": drift_and_churn(items, str(doc.get("fetched_at") or "")),
        "citation_demand": {
            "method": "regex over in-force paragraphs of in-scope corpus laws, resolved via build/alias_index.json",
            "statute_mentions_resolved": total_cites,
            "statute_mentions_to_corpus": total_cites - ext_cites,
            "statute_mentions_external": ext_cites,
            "statute_mentions_unresolved": unresolved_total,
            "distinct_external_targets": len(external),
            "distinct_unresolved_keys": len(misc["unresolved"]),
            "top_unresolved": dict(misc["unresolved"].most_common(15)),
            "eu_mentions": sum(misc["eu"].values()),
            "eu_distinct": len(misc["eu"]),
            "top_eu": dict(misc["eu"].most_common(15)),
            "top_external": external[: args.top],
        },
    }
    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    OUT_PATH.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")

    c = out["corpus"]
    d = out["citation_demand"]
    print(f"Catalog: {len(items):,} norms (complete={out['catalog']['complete']})")
    for amb, v in universe["by_ambito"].items():
        print(f"  {amb:<12s} {v['total']:>6,d}  vigente {v.get('vigente', 0):>6,d}")
    print(f"Corpus: {c['laws']} laws; estatal vigente {c['estatal_vigente_in_corpus']}/{c['estatal_vigente_universe']}"
          f" ({c['estatal_vigente_pct']}%)")
    print("Levels:", level_counts)
    print("Drift:", out["drift"]["corpus_cached_vs_upstream_mismatch"], "corpus laws differ from upstream;",
          out["drift"]["catalog_churn"])
    print(f"Citations: {total_cites} resolved ({ext_cites} external to {len(external)} laws), "
          f"{unresolved_total} unresolved, {d['eu_mentions']} EU")
    for t in external[:15]:
        print(f"  {t['boe_id']:<18s} {len(t['citing_laws']):>2d} laws {t['provisions']:>4d} provs  {t['cite']}")
    print(f"Wrote {OUT_PATH.relative_to(ROOT)}")

    if args.sample:
        smp = sample_sizes(items, args.sample, args.seed, boe_catalog.XML_DELAY_SECS)
        smp["generated_at"] = out["generated_at"]
        smp["catalog_fetched_at"] = doc.get("fetched_at")
        SAMPLE_OUT_PATH.write_text(json.dumps(smp, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        for amb, st in smp["strata"].items():
            p = st["preceptos"]
            print(f"Sample {amb}: {st['fetched']}/{st['pool']} fetched, preceptos mean {p.get('mean')} "
                  f"(95% CI {p.get('ci95_low')}..{p.get('ci95_high')}), median {p.get('median')}")
        print(f"Wrote {SAMPLE_OUT_PATH.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
