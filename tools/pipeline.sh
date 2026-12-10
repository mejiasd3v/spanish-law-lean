#!/usr/bin/env bash
# Regenerate every derived file from the cached BOE snapshot in data/boe/, offline.
#
#   tools/pipeline.sh           regenerate in place
#   tools/pipeline.sh --check   regenerate, then fail if any committed generated file changed
#
# Inputs: data/boe/<BOE-ID>/{metadatos,analisis,texto}.xml for each law in tools/corpus.py
# (pinned by results/boe_snapshot.json), and optionally build/congreso_bills.json.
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
  EsLaw.lean EsLaw/Const EsLaw/Laws EsLaw/Refs EsLaw/Refs.lean EsLaw/Faults.lean EsLaw/Rules/CE.lean
  REPORT.md results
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
  python3 tools/boe_snapshot.py --verify
fi

run() { echo "==> $*"; "$@"; }
run python3 tools/boe_parse.py
run python3 tools/check.py
run python3 tools/semantic_check.py
run python3 tools/rules_ce.py
run python3 tools/gen_lean.py
run python3 tools/export_results.py
run python3 tools/boe_snapshot.py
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
