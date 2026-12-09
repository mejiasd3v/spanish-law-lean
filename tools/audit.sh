#!/usr/bin/env bash
# Audit trust base across all Lean 4 libraries in spanish-law-lean (EsLaw, BillLint, TitleX, TaxCalc, TaxMandate):
# Fails if any Lean file uses `sorry`, `native_decide`, `axiom`, `implemented_by`, or `@[extern]`,
# then prints the axioms behind sample theorems from every layer.
set -euo pipefail
export PATH="$HOME/.elan/bin:$PATH"
cd "$(dirname "$0")/.."

if grep -rnE '\bsorry\b|native_decide|^\s*axiom\s|implemented_by|@\[extern' --include='*.lean' \
    EsLaw EsLaw.lean BillLint BillLint.lean TitleX TitleX.lean TaxCalc TaxCalc.lean TaxMandate TaxMandate.lean; then
  echo "FAIL: forbidden construct found"
  exit 1
fi

count=$(find EsLaw BillLint TitleX TaxCalc TaxMandate -name '*.lean' | wc -l)
echo "OK: no sorry, native_decide, axiom, implemented_by, or extern in $((count + 5)) Lean files"

out=$(mktemp --suffix=.lean)
trap 'rm -f "$out"' EXIT
cat > "$out" <<'EOF'
import EsLaw.Const.CE
import EsLaw.Rules.CE
import EsLaw.Refs.CE
import EsLaw.Faults
import BillLint.DemoOriginal
import BillLint.DemoRevised
import TitleX.Theorems
import TaxCalc.Theorems
import TaxMandate.Theorems

#print axioms EsLaw.Const.CE.size
#print axioms EsLaw.Rules.CE.allCoverages_ok
#print axioms EsLaw.Rules.CE.allCoverages_complete
#print axioms EsLaw.Refs.CE.refs_0_sound
#print axioms EsLaw.Faults.proved_are_proved
#print axioms BillLint.DemoOriginal.original_has_faults
#print axioms BillLint.DemoRevised.revised_passes
#print axioms TitleX.literal_reading_two_step_loophole
#print axioms TitleX.entrenched_reading_blocks_loophole
#print axioms TitleX.art169_emergency_lock
#print axioms TaxCalc.totalTax_le_taxableBases
#print axioms TaxCalc.art20_taper_elevated_marginal_rate
#print axioms TaxCalc.smi_worker_zero_tax
#print axioms TaxCalc.boe_scales_valid
#print axioms TaxCalc.universal_positive_irpf_above_minimo
#print axioms TaxMandate.Corpus.allMandateLocs_inForce
#print axioms TaxMandate.Corpus.mandateRefs_sound
#print axioms TaxMandate.universal_typical_wage_earner_mandate
#print axioms TaxMandate.typical_median_spaniard_mandate
#print axioms TaxMandate.spanish_nationality_alone_not_sufficient
#print axioms TaxMandate.below_22k_exempt_from_filing_but_owes_irpf
#print axioms TaxMandate.spanish_tax_mandate_main_theorem
EOF

lake env lean "$out"
