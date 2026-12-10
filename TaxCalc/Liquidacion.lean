import TaxCalc.Irpf
import TaxCalc.Theorems

/-!
# TaxCalc.Liquidacion — Cuota after the DA 61.ª work-income deduction (tax year 2026)

`computeIrpf` stops at the *cuota íntegra* (Arts. 63, 66, 74, 76). For tax year 2026 the
statute also grants low-wage employees a deduction that is subtracted from the *cuota líquida
total*: **Disposición adicional sexagésima primera** Ley 35/2006, in the wording of
**Art. 28 Real Decreto-ley 5/2026** (`BOE-A-2026-3810`, effective from 1 January 2026):

> 1. Los contribuyentes con rendimientos íntegros del trabajo, derivados de la prestación
> efectiva de servicios correspondientes a una relación laboral o estatutaria, inferiores a
> 20.048,45 euros anuales, siempre que no tengan rentas, excluidas las exentas, distintas de
> las del trabajo antes referidas, superiores a 6.500 euros, se deducirán la siguiente cuantía:
> a) cuando los rendimientos íntegros del trabajo [...] sean iguales o inferiores a 17.094
> euros anuales: 590,89 euros anuales.
> b) cuando [...] estén comprendidos entre 17.094 euros anuales y 20.048,45 euros anuales:
> 590,89 euros menos el resultado de multiplicar por 0,2 la diferencia entre los rendimientos
> íntegros del trabajo y 17.094 euros anuales.
> El importe de la deducción no podrá exceder de la parte de la suma de las cuotas íntegras
> estatal y autonómica que proporcionalmente corresponda a los rendimientos netos del trabajo
> [...] computados para la determinación de las bases liquidables.

Modelling choices (stated, not hidden):
- `grossWorkIncome` is assumed to come from an employment or civil-service relationship
  (pensions and unemployment benefits do not qualify; the model cannot tell them apart).
- The model has no Art. 68 deductions and no Art. 80 double-taxation deduction, so the
  *cuota líquida total* equals the *cuota íntegra* (`totalTax`).
- The proportional limit is `totalTax × netWorkIncome / (baseGeneral + baseSavings)`,
  floored to the cent. `0,2 × diferencia` is floored to the cent before subtraction, the same
  convention `art20RawReduction` uses for its slopes.
- The version effective from 1 January 2027 (RDL 38/2026, `BOE-A-2026-24120`) is **not** used:
  the model targets tax year 2026. `tools/taxcalc_ground.py` fails if that changes.
-/

namespace TaxCalc

/-- Raw DA 61.ª amount (tax year 2026) as a function of gross employment income:
    - `≤ 17.094,00 €` → `590,89 €`
    - `17.094,00 € < x < 20.048,45 €` → `590,89 € − 0,2 × (x − 17.094,00 €)`
    - `≥ 20.048,45 €` → `0,00 €` -/
def da61RawDeduction (grossWork : Cents) : Cents :=
  if grossWork ≤ euros 17094 then
    eurosCents 590 89
  else if grossWork < eurosCents 20048 45 then
    eurosCents 590 89 - (grossWork - euros 17094) / 5
  else
    0

/-- DA 61.ª amount before the cuota limit: `0` when non-work income exceeds `6.500 €`
    (the same eligibility test as Art. 20). -/
def da61Amount (tp : Taxpayer) : Cents :=
  if tp.otherGeneralIncome + tp.savingsIncome > euros 6500 then 0
  else da61RawDeduction tp.grossWorkIncome

/-- DA 61.ª limit: the share of the cuota íntegra (state + regional, general + savings) that
    corresponds proportionally to net work income. Lean `Nat` division by `0` is `0`. -/
def da61Limit (r : IrpfResult) : Cents :=
  (r.totalTax * r.netWorkIncome) / (r.baseGeneral + r.baseSavings)

/-- Effective DA 61.ª deduction: the amount, capped by the proportional limit. -/
def da61Deduction (tp : Taxpayer) : Cents :=
  min (da61Amount tp) (da61Limit (computeIrpf tp))

/-- Settlement after the DA 61.ª deduction. `integra` is the unchanged `computeIrpf` result. -/
structure IrpfLiquidacion where
  integra               : IrpfResult
  da61Amount            : Cents
  da61Limit             : Cents
  da61Deduction         : Cents
  /-- `integra.totalTax − da61Deduction`: tax before withholdings and before any deduction
      the model omits (Art. 68, regional deductions, Art. 81 / 81 bis). -/
  cuotaResultante       : Cents
  effectiveRateGrossBps : RateBps
  deriving Repr, DecidableEq

/-- Full 2026 computation: cuota íntegra, then the DA 61.ª deduction. -/
def computeLiquidacion (tp : Taxpayer) : IrpfLiquidacion :=
  let r := computeIrpf tp
  let ded := da61Deduction tp
  { integra               := r
  , da61Amount            := da61Amount tp
  , da61Limit             := da61Limit r
  , da61Deduction         := ded
  , cuotaResultante       := r.totalTax - ded
  , effectiveRateGrossBps := effectiveRateBps (r.totalTax - ded) r.grossTotalIncome
  }

/-! ## Structural facts -/

theorem computeIrpf_baseGeneral_eq (tp : Taxpayer) :
    (computeIrpf tp).baseGeneral = (computeIrpf tp).netWorkIncome + tp.otherGeneralIncome := rfl

theorem netWorkIncome_le_bases (tp : Taxpayer) :
    (computeIrpf tp).netWorkIncome ≤ (computeIrpf tp).baseGeneral + (computeIrpf tp).baseSavings := by
  rw [computeIrpf_baseGeneral_eq]
  exact Nat.le_trans (Nat.le_add_right _ _) (Nat.le_add_right _ _)

/-- The proportional limit never exceeds the cuota íntegra. -/
theorem da61Limit_le_totalTax (tp : Taxpayer) :
    da61Limit (computeIrpf tp) ≤ (computeIrpf tp).totalTax := by
  unfold da61Limit
  have h := netWorkIncome_le_bases tp
  generalize (computeIrpf tp).totalTax = c at *
  generalize (computeIrpf tp).netWorkIncome = n at *
  generalize (computeIrpf tp).baseGeneral + (computeIrpf tp).baseSavings = d at *
  by_cases hd : d = 0
  · subst hd; simp
  · exact Nat.div_le_of_le_mul (by
      rw [Nat.mul_comm d c]; exact Nat.mul_le_mul_left c h)

/-- **`da61Deduction_le_totalTax`**: the DA 61.ª deduction never exceeds the cuota íntegra,
    so `cuotaResultante` is an exact subtraction (no clamping at `0`). -/
theorem da61Deduction_le_totalTax (tp : Taxpayer) :
    da61Deduction tp ≤ (computeIrpf tp).totalTax :=
  Nat.le_trans (Nat.min_le_right _ _) (da61Limit_le_totalTax tp)

theorem cuotaResultante_add_deduction (tp : Taxpayer) :
    (computeLiquidacion tp).cuotaResultante + (computeLiquidacion tp).da61Deduction =
      (computeLiquidacion tp).integra.totalTax := by
  show (computeIrpf tp).totalTax - da61Deduction tp + da61Deduction tp = (computeIrpf tp).totalTax
  exact Nat.sub_add_cancel (da61Deduction_le_totalTax tp)

theorem cuotaResultante_le_totalTax (tp : Taxpayer) :
    (computeLiquidacion tp).cuotaResultante ≤ (computeLiquidacion tp).integra.totalTax :=
  Nat.sub_le _ _

/-- **`cuotaResultante_le_taxableBases`**: `totalTax_le_taxableBases` still holds after the
    DA 61.ª deduction (effective rate on taxable bases never above 100%). -/
theorem cuotaResultante_le_taxableBases (tp : Taxpayer) :
    (computeLiquidacion tp).cuotaResultante ≤
      (computeIrpf tp).baseGeneral + (computeIrpf tp).baseSavings :=
  Nat.le_trans (cuotaResultante_le_totalTax tp) (totalTax_le_taxableBases tp)

/-! ## DA 61.ª taper shape -/

/-- The raw DA 61.ª amount is non-increasing in gross work income. -/
theorem da61RawDeduction_antitone {g₁ g₂ : Cents} (h : g₁ ≤ g₂) :
    da61RawDeduction g₂ ≤ da61RawDeduction g₁ := by
  unfold da61RawDeduction
  by_cases a₂ : g₂ ≤ euros 17094
  · have a₁ : g₁ ≤ euros 17094 := Nat.le_trans h a₂
    simp only [a₂, a₁, ↓reduceIte, Nat.le_refl]
  · simp only [a₂, ↓reduceIte]
    by_cases b₂ : g₂ < eurosCents 20048 45
    · simp only [b₂, ↓reduceIte]
      by_cases a₁ : g₁ ≤ euros 17094
      · simp only [a₁, ↓reduceIte]
        dsimp only [Cents, euros, eurosCents] at *; omega
      · have b₁ : g₁ < eurosCents 20048 45 := Nat.lt_of_le_of_lt h b₂
        simp only [a₁, b₁, ↓reduceIte]
        dsimp only [Cents, euros, eurosCents] at *; omega
    · simp only [b₂, ↓reduceIte, Nat.zero_le]

/-- The raw DA 61.ª amount is at most `590,89 €` and is `0` from `20.048,45 €`. -/
theorem da61RawDeduction_bounds (g : Cents) :
    da61RawDeduction g ≤ eurosCents 590 89 ∧
    (eurosCents 20048 45 ≤ g → da61RawDeduction g = 0) := by
  unfold da61RawDeduction
  constructor
  · by_cases a : g ≤ euros 17094
    · simp only [a, ↓reduceIte, Nat.le_refl]
    · simp only [a, ↓reduceIte]
      by_cases b : g < eurosCents 20048 45
      · simp only [b, ↓reduceIte]; exact Nat.sub_le _ _
      · simp only [b, ↓reduceIte, Nat.zero_le]
  · intro hg
    have a : ¬ g ≤ euros 17094 := by dsimp only [Cents, euros, eurosCents] at *; omega
    have b : ¬ g < eurosCents 20048 45 := by dsimp only [Cents, euros, eurosCents] at *; omega
    simp only [a, b, ↓reduceIte]

/-- The DA 61.ª taper is continuous up to cent rounding: one cent below the `20.048,45 €`
    cut-off the raw amount is `0,01 €`, so the cut-off is a one-cent step, not a cliff. -/
theorem da61_taper_continuous :
    da61RawDeduction (eurosCents 20048 44) = 1 ∧
    da61RawDeduction (euros 17094) = eurosCents 590 89 ∧
    da61RawDeduction (euros 17094 + 5) = eurosCents 590 88 := by
  decide +kernel

/-- Outside the DA 61.ª population the deduction is `0` and `cuotaResultante = totalTax`. -/
theorem cuotaResultante_eq_totalTax_of_ineligible (tp : Taxpayer)
    (h : eurosCents 20048 45 ≤ tp.grossWorkIncome ∨ euros 6500 < tp.otherGeneralIncome + tp.savingsIncome) :
    (computeLiquidacion tp).cuotaResultante = (computeIrpf tp).totalTax := by
  have hAmt : da61Amount tp = 0 := by
    unfold da61Amount
    rcases h with hg | hn
    · split
      · rfl
      · exact (da61RawDeduction_bounds _).2 hg
    · simp [hn]
  show (computeIrpf tp).totalTax - da61Deduction tp = (computeIrpf tp).totalTax
  simp [da61Deduction, hAmt]

/-! ## Children: the extended model keeps `totalTax_antitone_in_children` -/

/-- `c ↦ c − min D ⌊c·n/d⌋` is monotone when `n ≤ d`: a larger cuota never produces a smaller
    cuota after a proportionally capped deduction. -/
theorem sub_min_prop_monotone (D n d : Nat) {c₁ c₂ : Nat} (hc : c₁ ≤ c₂) (hnd : n ≤ d) :
    c₁ - min D (c₁ * n / d) ≤ c₂ - min D (c₂ * n / d) := by
  by_cases hd : d = 0
  · subst hd; simp; omega
  have hdpos : 0 < d := Nat.pos_of_ne_zero hd
  have hA1 : c₁ * n / d ≤ c₁ :=
    Nat.div_le_of_le_mul (by rw [Nat.mul_comm d c₁]; exact Nat.mul_le_mul_left c₁ hnd)
  have hMono : c₁ * n / d ≤ c₂ * n / d :=
    Nat.div_le_div_right (Nat.mul_le_mul_right n hc)
  have hStep : c₂ * n / d ≤ c₁ * n / d + (c₂ - c₁) := by
    have hEq : c₂ * n = c₁ * n + (c₂ - c₁) * n := by
      rw [← Nat.add_mul, Nat.add_sub_of_le hc]
    have hLe : c₂ * n ≤ c₁ * n + (c₂ - c₁) * d := by
      rw [hEq]; exact Nat.add_le_add_left (Nat.mul_le_mul_left _ hnd) _
    calc c₂ * n / d ≤ (c₁ * n + (c₂ - c₁) * d) / d := Nat.div_le_div_right hLe
      _ = c₁ * n / d + (c₂ - c₁) := Nat.add_mul_div_right _ _ hdpos
  generalize c₁ * n / d = a₁ at *
  generalize c₂ * n / d = a₂ at *
  omega

/-- **`cuotaResultante_antitone_in_children`**: adding a qualifying child never increases the
    2026 cuota after the DA 61.ª deduction. -/
theorem cuotaResultante_antitone_in_children (tp : Taxpayer) :
    (computeLiquidacion { tp with numChildren := tp.numChildren + 1 }).cuotaResultante ≤
      (computeLiquidacion tp).cuotaResultante := by
  let tp' : Taxpayer := { tp with numChildren := tp.numChildren + 1 }
  have hTax : (computeIrpf tp').totalTax ≤ (computeIrpf tp).totalTax :=
    totalTax_antitone_in_children tp
  have hN : (computeIrpf tp').netWorkIncome = (computeIrpf tp).netWorkIncome := rfl
  have hB : (computeIrpf tp').baseGeneral + (computeIrpf tp').baseSavings =
      (computeIrpf tp).baseGeneral + (computeIrpf tp).baseSavings := rfl
  have hA : da61Amount tp' = da61Amount tp := rfl
  show (computeIrpf tp').totalTax - min (da61Amount tp') (da61Limit (computeIrpf tp')) ≤
      (computeIrpf tp).totalTax - min (da61Amount tp) (da61Limit (computeIrpf tp))
  unfold da61Limit
  rw [hN, hB, hA]
  exact sub_min_prop_monotone _ _ _ hTax (netWorkIncome_le_bases tp)

/-! ## Positivity: which part of `universal_positive_irpf_above_minimo` survives DA 61.ª -/

/-- **`universal_positive_cuotaResultante_above_minimo`**: for every taxpayer outside the
    DA 61.ª population (gross work income `≥ 20.048,45 €` or non-work income `> 6.500 €`),
    a general base at least `1 €` above the personal and family minimum gives a strictly
    positive 2026 cuota after deductions. `da61_zero_tax_above_minimo` shows the extra
    hypothesis is necessary. -/
theorem universal_positive_cuotaResultante_above_minimo (tp : Taxpayer)
    (hAbove : (computeIrpf tp).minimoPersonalFamiliar + euros 1 ≤ (computeIrpf tp).baseGeneral)
    (hOut : eurosCents 20048 45 ≤ tp.grossWorkIncome ∨ euros 6500 < tp.otherGeneralIncome + tp.savingsIncome) :
    0 < (computeLiquidacion tp).cuotaResultante := by
  rw [cuotaResultante_eq_totalTax_of_ineligible tp hOut]
  exact (universal_positive_irpf_above_minimo tp hAbove).2

/-- Employee at the DA 61.ª full-deduction threshold: `17.094 €` gross, `1.111,11 €` Social
    Security (an input chosen as 6,50 % of gross; contribution rates are not in the corpus). -/
def da61ThresholdWorker : Taxpayer :=
  { grossWorkIncome := euros 17094, socialSecurity := eurosCents 1111 11 }

/-- **`da61_zero_tax_above_minimo`** (2026 calibration): the DA 61.ª threshold worker has a
    general base `3.109,94 €` above the minimum and a positive cuota íntegra of `590,88 €`, yet
    the DA 61.ª deduction (`590,89 €`, capped at the cuota) brings the 2026 cuota to `0,00 €`.
    So `universal_positive_irpf_above_minimo` is a statement about the cuota íntegra only. -/
theorem da61_zero_tax_above_minimo :
    let l := computeLiquidacion da61ThresholdWorker
    l.integra.minimoPersonalFamiliar + euros 1 ≤ l.integra.baseGeneral ∧
    l.integra.baseGeneral = eurosCents 8659 94 ∧
    l.integra.totalTax = eurosCents 590 88 ∧
    l.da61Amount = eurosCents 590 89 ∧
    l.da61Deduction = eurosCents 590 88 ∧
    l.cuotaResultante = 0 := by
  decide +kernel

/-- **`art20_da61_combined_marginal_rate`**: in 2026 the Art. 20 and DA 61.ª tapers overlap.
    For the `18.400 € → 18.500 €` worker of `art20_taper_elevated_marginal_rate`, `+100 €` of
    gross salary raises the cuota íntegra by `66,00 €` and cuts the DA 61.ª deduction by
    `20,00 €`, so the 2026 cuota after deductions rises by `86,00 €` (86 % marginal rate). -/
theorem art20_da61_combined_marginal_rate :
    let a := computeLiquidacion taperWorker18400
    let b := computeLiquidacion taperWorker18500
    b.integra.totalTax - a.integra.totalTax = euros 66 ∧
    a.da61Deduction - b.da61Deduction = euros 20 ∧
    b.cuotaResultante - a.cuotaResultante = euros 86 ∧
    0 < a.cuotaResultante := by
  decide +kernel

end TaxCalc
