#!/usr/bin/env bash
# Regenerate every derived file from the pinned BOE snapshot, offline.
#
#   tools/pipeline.sh           regenerate in place (repacks the snapshot if data/boe/ was refreshed)
#   tools/pipeline.sh --check   fail if data/boe/ differs from the pinned snapshot, or if any
#                               committed generated file differs from its regenerated version
#
# Inputs: data/boe/<BOE-ID>/{metadatos,analisis,texto}.xml for each law in tools/corpus.py, unpacked
# from data/boe-snapshot.tar.xz when data/boe/ is absent; optionally build/congreso_bills.json.
# This script makes no network requests. It does not run lake build; run that separately.
set -euo pipefail

cd "$(dirname "$0")/.."

check=0
case "${1:-}" in
  --check) check=1 ;;
  "") ;;
  *) echo "usage: tools/pipeline.sh [--check]" >&2; exit 2 ;;
esac

# Every file or directory the pipeline writes that is committed to git.
GENERATED=(
  EsLaw.lean EsLaw/Const EsLaw/Laws EsLaw/Refs EsLaw/Refs.lean EsLaw/Faults.lean EsLaw/Rules
  REPORT.md results data/boe-snapshot.tar.xz data/boe-snapshot.manifest.json
  web/data/summary.json web/data/faults.jsonl web/data/corpus.json web/data/bills.json
)

# Pin interpreter behavior that could otherwise vary between machines.
export PYTHONHASHSEED=0 LC_ALL=C.UTF-8 TZ=UTC PYTHONDONTWRITEBYTECODE=1

if [[ $check -eq 1 ]]; then
  if [[ -n "$(git status --porcelain -- "${GENERATED[@]}")" ]]; then
    echo "pipeline --check: generated files already have local changes; commit or discard them first:" >&2
    git status --short -- "${GENERATED[@]}" >&2
    exit 2
  fi
fi

run() { echo "==> $*"; "$@"; }
if [[ ! -d data/boe ]]; then
  run python3 tools/snapshot.py unpack
elif [[ $check -eq 1 ]]; then
  run python3 tools/snapshot.py verify
elif ! python3 tools/snapshot.py verify >/dev/null 2>&1; then
  echo "data/boe/ differs from the pinned snapshot; repacking it (commit data/boe-snapshot.*)."
  run python3 tools/snapshot.py pack
fi
run python3 tools/boe_parse.py
run python3 tools/check.py
run python3 tools/semantic_check.py
# Rules generator and check owned by the rules lane (rules_ce.py is the older CE-only entry point).
if [[ -f tools/rules_gen.py ]]; then run python3 tools/rules_gen.py; elif [[ -f tools/rules_ce.py ]]; then run python3 tools/rules_ce.py; fi
if [[ -f tools/rules_check.py ]]; then run python3 tools/rules_check.py; fi
run python3 tools/gen_lean.py
run python3 tools/export_results.py
run python3 tools/build_explorer.py
run python3 tools/sync_web_data.py

if [[ $check -eq 1 ]]; then
  changes="$(git status --porcelain -- "${GENERATED[@]}")"
  if [[ -n "$changes" ]]; then
    echo "pipeline --check: regenerated files differ from the committed ones:" >&2
    echo "$changes" >&2
    git --no-pager diff --stat -- "${GENERATED[@]}" >&2
    exit 1
  fi
  echo "pipeline --check: all generated files match the committed ones."
fi
