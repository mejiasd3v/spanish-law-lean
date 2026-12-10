#!/usr/bin/env bash
# Audit the trust base of every Lean library in spanish-law-lean
# (EsLaw, BillLint, TitleX, TaxCalc, TaxMandate). Needs only a built project (`lake build`).
# Exits non-zero on any violation.
#
#   1. Source scan (tools/audit_source.py): no sorry/admit, native_decide/decide +native,
#      axiom, implemented_by/extern, unsafe, partial/opaque, or kernel-check bypass options
#      in code (comments and strings excluded). Files are found by globbing the library dirs.
#   2. Axiom closure (tools/audit_axioms.lean): imports the library roots plus every module
#      found on disk, then checks that EVERY declaration defined in those libraries (including
#      generated and auxiliary ones) depends only on propext, Classical.choice, and Quot.sound.
#   3. Optional (--leanchecker or AUDIT_LEANCHECKER=1): replay every module's .olean through the
#      kernel with `leanchecker`, one process per module (about 5 min of CPU; parallel by
#      AUDIT_JOBS, default 4). One process per module avoids a leanchecker crash (exit 139)
#      seen when one process replays several Lean-importing modules in parallel.
#
# Data-dependent checks that need the BOE snapshot (build/parsed/) run as separate CI steps:
# tools/audit_grounding.py, tools/rules_check.py, tools/taxcalc_ground.py.
#
# Usage: tools/audit.sh [--leanchecker]
set -euo pipefail
export PATH="$HOME/.elan/bin:$PATH"
cd "$(dirname "$0")/.."

libs=(EsLaw BillLint TitleX TaxCalc TaxMandate)
leanchecker="${AUDIT_LEANCHECKER:-0}"
for arg in "$@"; do
  case "$arg" in
    --leanchecker) leanchecker=1 ;;
    *) echo "usage: tools/audit.sh [--leanchecker]" >&2; exit 2 ;;
  esac
done

python3 -I tools/audit_source.py

mapfile -t mods < <(find "${libs[@]}" -name '*.lean' | sed 's/\.lean$//; s#/#.#g' | sort)
lake env lean --run tools/audit_axioms.lean "${libs[@]}" "${mods[@]}"

if [[ "$leanchecker" == 1 ]]; then
  # leanchecker treats an argument as a module-name prefix; an import-only module that is a
  # prefix of others (EsLaw.Kernel) would replay all its children in one process, so only
  # modules with declarations are passed. Their children are checked individually.
  checks=()
  for m in "${mods[@]}"; do
    f="${m//.//}.lean"
    if grep -qvE '^\s*(import\s|--|$)' "$f"; then checks+=("$m"); fi
  done
  printf '%s\n' "${checks[@]}" |
    xargs -P "${AUDIT_JOBS:-4}" -I{} sh -c 'lake env leanchecker "$1" >/dev/null 2>&1 || { echo "FAIL: leanchecker rejected $1 (exit $?)"; exit 255; }' _ {}
  echo "OK: leanchecker replayed ${#checks[@]} modules through the kernel"
fi

echo "OK: trust-base audit passed"
