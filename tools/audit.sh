#!/usr/bin/env bash
# Audit the trust base of every Lean library in spanish-law-lean
# (EsLaw, BillLint, TitleX, TaxCalc, TaxMandate). Exits non-zero on any violation.
#
#   1. Source scan (tools/audit_source.py): no sorry/admit, native_decide/decide +native,
#      axiom, implemented_by/extern, unsafe, partial/opaque, or kernel-check bypass options
#      in code (comments and strings excluded).
#   2. Axiom closure (tools/audit_axioms.lean): imports every module and checks that EVERY
#      project declaration (including generated and auxiliary ones) depends only on
#      propext, Classical.choice, and Quot.sound.
#   3. Grounding (tools/audit_grounding.py): verbatim quotes, restated thresholds, and reform
#      records in TitleX/TaxMandate match the parsed BOE text. Needs build/parsed/; skipped
#      when absent unless AUDIT_REQUIRE_GROUNDING=1.
#   4. Optional (--leanchecker or AUDIT_LEANCHECKER=1): replay every .olean through the kernel
#      with `leanchecker` to detect environment hacking (about 75 s for the whole project).
#
# Usage: tools/audit.sh [--leanchecker]   (run `lake build` first)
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

if [[ -d build/parsed ]]; then
  python3 -I tools/audit_grounding.py
elif [[ "${AUDIT_REQUIRE_GROUNDING:-0}" == 1 ]]; then
  echo "FAIL: build/parsed/ missing and AUDIT_REQUIRE_GROUNDING=1"; exit 1
else
  echo "SKIP: grounding check (build/parsed/ missing; run tools/boe_parse.py)"
fi

if [[ "$leanchecker" == 1 ]]; then
  lake env leanchecker "${libs[@]}"
  echo "OK: leanchecker replayed every project .olean through the kernel"
fi

echo "OK: trust-base audit passed"
