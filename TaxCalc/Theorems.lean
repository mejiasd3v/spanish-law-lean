import TaxCalc.Irpf

/-!
# TaxCalc.Theorems — Machine-Checked Fiscal Properties of Spanish IRPF (Ley 35/2006)

All theorems in this file are proved in pure Lean 4 core (no Mathlib) and verified by
`tools/audit.sh`:

1. `applyScale_monotone` — Progressive bracket schedules have no bracket-jump inversions.
2. `applyScale_le_base` — No progressive schedule with rates ≤ 100% can ever exceed its base.
3. `cuotaGeneral_zero_below_minimo` — Tax quota is identically `0` whenever `base ≤ minimo`.
4. `boe_scales_valid` & `boe_tables_exact_milestones` — Kernel-checked validity of the four
   scales used (Arts. 63, 65, 66, 76) and cent-for-cent agreement with the cumulative quota
   column of the BOE tables (`tools/taxcalc_ground.py` checks those columns in the BOE text).
5. `totalTax_le_taxableBases` — For *every* `Taxpayer`, total cuota íntegra never exceeds
   `baseGeneral + baseSavings` (effective rate on the bases ≤ 100%). Theorem 10 gives the
   tighter statutory bound.
6. `minimo_monotone_in_children`, `generalTax_antitone_in_children`,
   `totalTax_antitone_in_children` — Adding a qualifying dependent child never decreases
   `minimoPersonalFamiliar` and never increases general or total IRPF tax.
7. `art20_taper_elevated_marginal_rate` — Constructive proof of Spain's *salto del tipo
   marginal* (Art. 20 RDL 4/2024 clawback): an extra €100 of gross salary inside the Art. 20
   taper zone triggers up to **€66.00** in additional IRPF (**66.00%** effective marginal
   rate in the **24.00%** statutory bracket — exceeding even the **47.00%** top rate on
   €300,000+ incomes!).
8. `smi_worker_zero_tax` — Verifies the RDL 4/2024 statutory design equation for the €15,876
   SMI reference worker (`baseGeneral = €5,550 = minimoPersonalFamiliar`, `totalTax = €0`).
9. `applyScaleFrom_lower_bound` & `universal_positive_irpf_above_minimo` (alias
   `universal_positive_cuota_integra_above_minimo`) — Universal strict-positivity complement
   to Theorem 3: for *every* `Taxpayer`, whenever `baseGeneral ≥ minimoPersonalFamiliar + 1 €`,
   the State general cuota (Art. 63) and the total cuota íntegra are strictly positive. This is
   about the cuota íntegra: the 2026 DA 61.ª deduction can bring the final cuota to 0 above the
   minimum (`TaxCalc.da61_zero_tax_above_minimo`).
10. `totalTax_le_rate_bound` & `totalTax_le_47_30_reference` — the cuota íntegra is at most
   (24,50 % + top regional rate) of the general base plus 30 % of the savings base; 47 % / 30 %
   with the default Art. 65 scale.
-/

namespace TaxCalc

/-! ## Elementary Rate Lemmas -/

theorem applyRate_monotone {a b : Cents} (h : a ≤ b) (bps : RateBps) :
    applyRate a bps ≤ applyRate b bps :=
  Nat.div_le_div_right (Nat.mul_le_mul_right bps h)

theorem applyRate_le_self (a : Cents) {bps : RateBps} (h : bps ≤ 10000) :
    applyRate a bps ≤ a := by
  unfold applyRate
  calc (a * bps) / 10000
      ≤ (a * 10000) / 10000 := Nat.div_le_div_right (Nat.mul_le_mul_left a h)
    _ = a := Nat.mul_div_cancel a (by decide)

theorem applyRate_le_half (a : Cents) {bps : RateBps} (h : bps ≤ 5000) :
    applyRate a bps ≤ a / 2 := by
  unfold applyRate
  have h1 : (a * bps) / 10000 ≤ (a * 5000) / 10000 :=
    Nat.div_le_div_right (Nat.mul_le_mul_left a h)
  have h2 : (a * 5000) / 10000 = a / 2 := by
    have : a * 5000 / 10000 = a * 5000 / (2 * 5000) := rfl
    rw [this, Nat.mul_div_mul_right a 2 (by decide)]
  exact Nat.le_trans h1 (Nat.le_of_eq h2)

/-! ## Theorem 1: Monotonicity of Progressive Bracket Schedules -/

theorem applyScaleFrom_monotone :
    ∀ (scale : List Bracket) (lower b₁ b₂ : Cents),
      ValidScaleFrom lower scale → b₁ ≤ b₂ →
      applyScaleFrom lower scale b₁ ≤ applyScaleFrom lower scale b₂
  | [], _, _, _, _, _ => Nat.le_refl 0
  | b :: rest, lower, b₁, b₂, hValid, hle => by
    unfold applyScaleFrom
    by_cases h1 : b₁ ≤ lower
    · simp [h1]
    · have h2 : ¬ (b₂ ≤ lower) := by
        dsimp only [Cents] at *; omega
      simp only [h1, h2, ↓reduceIte]
      cases hUp : b.upTo with
      | none =>
        simp only
        exact applyRate_monotone (by dsimp only [Cents] at *; omega) b.rateBps
      | some upper =>
        simp only [ValidScaleFrom, hUp] at hValid
        obtain ⟨hLt, hRest⟩ := hValid
        have hNotLe : ¬ (upper ≤ lower) := by
          dsimp only [Cents] at *; omega
        simp only [hNotLe, ↓reduceIte]
        have hSlice : min b₁ upper - lower ≤ min b₂ upper - lower := by
          dsimp only [Cents] at *; omega
        have hHead := applyRate_monotone hSlice b.rateBps
        have hTail := applyScaleFrom_monotone rest upper b₁ b₂ hRest hle
        exact Nat.add_le_add hHead hTail

/-- **Theorem 1 (`applyScale_monotone`)**: Every valid progressive bracket schedule is
    monotone non-decreasing — moving into a higher bracket never lowers gross schedule tax
    and never causes a discontinuous downward jump. -/
theorem applyScale_monotone (scale : List Bracket) (b₁ b₂ : Cents)
    (hValid : ValidScale scale) (hle : b₁ ≤ b₂) :
    applyScale scale b₁ ≤ applyScale scale b₂ :=
  applyScaleFrom_monotone scale 0 b₁ b₂ hValid hle

/-! ## Theorem 2: Progressive Tax Never Exceeds the Base -/

theorem applyScaleFrom_le_sub :
    ∀ (scale : List Bracket) (lower base : Cents),
      ValidScaleFrom lower scale → AllRatesLe100 scale →
      applyScaleFrom lower scale base ≤ base - lower
  | [], _, _, _, _ => Nat.zero_le _
  | b :: rest, lower, base, hValid, hRates => by
    unfold applyScaleFrom
    by_cases h1 : base ≤ lower
    · simp [h1]
    · simp only [h1, ↓reduceIte]
      obtain ⟨hRate, hRatesRest⟩ := hRates
      cases hUp : b.upTo with
      | none =>
        simp only
        exact applyRate_le_self (base - lower) hRate
      | some upper =>
        simp only [ValidScaleFrom, hUp] at hValid
        obtain ⟨hLt, hRest⟩ := hValid
        have hNotLe : ¬ (upper ≤ lower) := by
          dsimp only [Cents] at *; omega
        simp only [hNotLe, ↓reduceIte]
        have hHead := applyRate_le_self (min base upper - lower) hRate
        have hTail := applyScaleFrom_le_sub rest upper base hRest hRatesRest
        dsimp only [Cents] at *
        omega

/-- **Theorem 2 (`applyScale_le_base`)**: For any valid progressive schedule whose marginal
    rates do not exceed `100.00%`, the tax computed by `applyScale` never exceeds the base. -/
theorem applyScale_le_base (scale : List Bracket) (b : Cents)
    (hValid : ValidScale scale) (hRates : AllRatesLe100 scale) :
    applyScale scale b ≤ b := by
  have h := applyScaleFrom_le_sub scale 0 b hValid hRates
  simpa [applyScale] using h

theorem applyScaleFrom_le_half_sub :
    ∀ (scale : List Bracket) (lower base : Cents),
      ValidScaleFrom lower scale → AllRatesLe 5000 scale →
      applyScaleFrom lower scale base ≤ (base - lower) / 2
  | [], _, _, _, _ => Nat.zero_le _
  | b :: rest, lower, base, hValid, hRates => by
    unfold applyScaleFrom
    by_cases h1 : base ≤ lower
    · simp [h1]
    · simp only [h1, ↓reduceIte]
      obtain ⟨hRate, hRatesRest⟩ := hRates
      cases hUp : b.upTo with
      | none =>
        simp only
        exact applyRate_le_half (base - lower) hRate
      | some upper =>
        simp only [ValidScaleFrom, hUp] at hValid
        obtain ⟨hLt, hRest⟩ := hValid
        have hNotLe : ¬ (upper ≤ lower) := by
          dsimp only [Cents] at *; omega
        simp only [hNotLe, ↓reduceIte]
        have hHead := applyRate_le_half (min base upper - lower) hRate
        have hTail := applyScaleFrom_le_half_sub rest upper base hRest hRatesRest
        dsimp only [Cents] at *
        omega

/-- Any valid half-schedule (state or autonomous) with all marginal rates `≤ 50.00%`
    charges at most half the taxable base (`b / 2`). -/
theorem applyScale_le_half (scale : List Bracket) (b : Cents)
    (hValid : ValidScale scale) (hRates : AllRatesLe 5000 scale) :
    applyScale scale b ≤ b / 2 := by
  have h := applyScaleFrom_le_half_sub scale 0 b hValid hRates
  simpa [applyScale] using h

/-! ## Theorem 3: Zero Quota Below Personal & Family Minimum -/

/-- **Theorem 3 (`cuotaGeneral_zero_below_minimo`)**: Whenever a taxpayer's taxable base does
    not exceed their personal and family minimum (`base ≤ minimo`), the resulting quota under
    any valid progressive scale is identically `0`. -/
theorem cuotaGeneral_zero_below_minimo (scale : List Bracket) (base minimo : Cents)
    (hValid : ValidScale scale) (hle : base ≤ minimo) :
    cuotaFromScale scale base minimo = 0 :=
  Nat.sub_eq_zero_of_le (applyScale_monotone scale base minimo hValid hle)

/-- Increasing the personal/family minimum never increases the quota under any valid scale. -/
theorem cuotaFromScale_antitone_minimo (scale : List Bracket) (base m₁ m₂ : Cents)
    (hValid : ValidScale scale) (hm : m₁ ≤ m₂) :
    cuotaFromScale scale base m₂ ≤ cuotaFromScale scale base m₁ :=
  Nat.sub_le_sub_left (applyScale_monotone scale m₁ m₂ hValid hm) _

/-! ## Theorem 4: Kernel-Checked Validity & BOE Table Agreement of All Statutory Scales -/

/-- **Theorem 4 (`boe_scales_valid`)**: Kernel-checked proof (`by decide +kernel`) that all
    four statutory 2026 BOE schedules (`escalaEstatalGeneral`, `escalaAutonomicaGeneral`,
    `escalaEstatalAhorro`, `escalaAutonomicaAhorro`) are strictly well-formed (`ValidScale`),
    bounded by 100% (`AllRatesLe100`), and bounded by 50% per half (`AllRatesLe 5000`). -/
theorem boe_scales_valid :
    (ValidScale escalaEstatalGeneral    ∧ AllRatesLe100 escalaEstatalGeneral    ∧ AllRatesLe 5000 escalaEstatalGeneral) ∧
    (ValidScale escalaAutonomicaGeneral ∧ AllRatesLe100 escalaAutonomicaGeneral ∧ AllRatesLe 5000 escalaAutonomicaGeneral) ∧
    (ValidScale escalaEstatalAhorro     ∧ AllRatesLe100 escalaEstatalAhorro     ∧ AllRatesLe 5000 escalaEstatalAhorro) ∧
    (ValidScale escalaAutonomicaAhorro  ∧ AllRatesLe100 escalaAutonomicaAhorro  ∧ AllRatesLe 5000 escalaAutonomicaAhorro) := by
  decide +kernel

/-- Exact cent-for-cent agreement of `applyScale` with every cumulative quota milestone
    printed in the official BOE XML tables of Arts. 63, 65, 66, and 76 Ley 35/2006. -/
theorem boe_tables_exact_milestones :
    -- Art. 63 estatal general milestones
    (applyScale escalaEstatalGeneral (euros 12450)  = eurosCents 1182 75 ∧
     applyScale escalaEstatalGeneral (euros 20200)  = eurosCents 2112 75 ∧
     applyScale escalaEstatalGeneral (euros 35200)  = eurosCents 4362 75 ∧
     applyScale escalaEstatalGeneral (euros 60000)  = eurosCents 8950 75 ∧
     applyScale escalaEstatalGeneral (euros 300000) = eurosCents 62950 75) ∧
    -- Art. 65 / Art. 74 autonómica general milestones
    (applyScale escalaAutonomicaGeneral (euros 12450) = eurosCents 1182 75 ∧
     applyScale escalaAutonomicaGeneral (euros 20200) = eurosCents 2112 75 ∧
     applyScale escalaAutonomicaGeneral (euros 35200) = eurosCents 4362 75 ∧
     applyScale escalaAutonomicaGeneral (euros 60000) = eurosCents 8950 75) ∧
    -- Art. 66 estatal ahorro & Art. 76 autonómica ahorro milestones (Ley 7/2024)
    (applyScale escalaEstatalAhorro (euros 6000)   = euros 570 ∧
     applyScale escalaEstatalAhorro (euros 50000)  = euros 5190 ∧
     applyScale escalaEstatalAhorro (euros 200000) = euros 22440 ∧
     applyScale escalaEstatalAhorro (euros 300000) = euros 35940) ∧
    (applyScale escalaAutonomicaAhorro (euros 6000)   = euros 570 ∧
     applyScale escalaAutonomicaAhorro (euros 50000)  = euros 5190 ∧
     applyScale escalaAutonomicaAhorro (euros 200000) = euros 22440 ∧
     applyScale escalaAutonomicaAhorro (euros 300000) = euros 35940) := by
  decide +kernel

/-! ## Theorem 5: Effective Tax Never Exceeds Taxable Bases (Art. 31.1 CE Non-Confiscatoriness) -/

/-- **Theorem 5 (`totalTax_le_taxableBases`)**: For *every* `Taxpayer`, the total IRPF
    *cuota íntegra* never exceeds the sum of the general and savings taxable bases
    (`effective rate ≤ 100%`). This is a sanity bound, not a test of Art. 31.1 CE, which sets
    no numeric threshold; see `totalTax_le_rate_bound` for the tight bound. -/
theorem totalTax_le_taxableBases (tp : Taxpayer) :
    (computeIrpf tp).totalTax ≤ (computeIrpf tp).baseGeneral + (computeIrpf tp).baseSavings := by
  have ⟨⟨hEGv, _, hEG50⟩, _, ⟨hEAv, _, hEA50⟩, ⟨hAAv, _, hAA50⟩⟩ := boe_scales_valid
  simp only [computeIrpf, cuotaIntegraGeneral, cuotaIntegraAhorro]
  let baseGen : Nat := rendimientoNetoTrabajoPreArt20 tp - art20WorkReduction tp + tp.otherGeneralIncome
  let baseSav : Nat := tp.savingsIncome
  have h1 : cuotaFromScale escalaEstatalGeneral baseGen (min baseGen (minimoPersonalFamiliar tp)) ≤ baseGen / 2 :=
    Nat.le_trans (Nat.sub_le _ _) (applyScale_le_half escalaEstatalGeneral baseGen hEGv hEG50)
  have h2 : cuotaFromScale tp.autonomousScale.brackets baseGen (min baseGen (minimoPersonalFamiliar tp)) ≤ baseGen / 2 :=
    Nat.le_trans (Nat.sub_le _ _)
      (applyScale_le_half tp.autonomousScale.brackets baseGen tp.autonomousScale.valid tp.autonomousScale.nonConfiscatory)
  have h3 : cuotaFromScale escalaEstatalAhorro baseSav (min baseSav (minimoPersonalFamiliar tp - baseGen)) ≤ baseSav / 2 :=
    Nat.le_trans (Nat.sub_le _ _) (applyScale_le_half escalaEstatalAhorro baseSav hEAv hEA50)
  have h4 : cuotaFromScale escalaAutonomicaAhorro baseSav (min baseSav (minimoPersonalFamiliar tp - baseGen)) ≤ baseSav / 2 :=
    Nat.le_trans (Nat.sub_le _ _) (applyScale_le_half escalaAutonomicaAhorro baseSav hAAv hAA50)
  change cuotaFromScale escalaEstatalGeneral baseGen (min baseGen (minimoPersonalFamiliar tp)) +
      cuotaFromScale tp.autonomousScale.brackets baseGen (min baseGen (minimoPersonalFamiliar tp)) +
      (cuotaFromScale escalaEstatalAhorro baseSav (min baseSav (minimoPersonalFamiliar tp - baseGen)) +
        cuotaFromScale escalaAutonomicaAhorro baseSav (min baseSav (minimoPersonalFamiliar tp - baseGen))) ≤
    baseGen + baseSav
  dsimp only [Cents] at *
  omega

/-! ## Theorem 6: Adding a Qualifying Dependent Child Never Decreases Minimum or Increases Tax -/

theorem minimoDescendientes_mono_children (n u3 : Nat) :
    minimoDescendientes n u3 ≤ minimoDescendientes (n + 1) u3 := by
  unfold minimoDescendientes
  have hBase : minimoDescendientesBase n ≤ minimoDescendientesBase (n + 1) :=
    Nat.le_add_right _ _
  have hMin : min u3 n ≤ min u3 (n + 1) := by omega
  have hMul : min u3 n * euros 2800 ≤ min u3 (n + 1) * euros 2800 :=
    Nat.mul_le_mul_right (euros 2800) hMin
  exact Nat.add_le_add hBase hMul

/-- **Theorem 6a (`minimo_monotone_in_children`)**: Adding a qualifying dependent child never
    decreases `minimoPersonalFamiliar`. -/
theorem minimo_monotone_in_children (tp : Taxpayer) :
    minimoPersonalFamiliar tp ≤
      minimoPersonalFamiliar { tp with numChildren := tp.numChildren + 1 } := by
  unfold minimoPersonalFamiliar
  have h := minimoDescendientes_mono_children tp.numChildren tp.childrenUnder3
  dsimp only [Cents] at *
  omega

/-- **Theorem 6b (`generalTax_antitone_in_children`)**: Adding a qualifying dependent child
    never increases general IRPF tax (`cuotaGeneralTotal`). -/
theorem generalTax_antitone_in_children (tp : Taxpayer) :
    (computeIrpf { tp with numChildren := tp.numChildren + 1 }).cuotaGeneralTotal ≤
      (computeIrpf tp).cuotaGeneralTotal := by
  have hEGv := boe_scales_valid.1.1
  let tp' : Taxpayer := { tp with numChildren := tp.numChildren + 1 }
  have hMin : minimoPersonalFamiliar tp ≤ minimoPersonalFamiliar tp' :=
    minimo_monotone_in_children tp
  let baseGen : Nat := rendimientoNetoTrabajoPreArt20 tp - art20WorkReduction tp + tp.otherGeneralIncome
  have hMinGen : min baseGen (minimoPersonalFamiliar tp) ≤ min baseGen (minimoPersonalFamiliar tp') := by
    dsimp only [Cents] at *; omega
  have hSt := cuotaFromScale_antitone_minimo escalaEstatalGeneral baseGen _ _ hEGv hMinGen
  have hReg := cuotaFromScale_antitone_minimo tp.autonomousScale.brackets baseGen _ _ tp.autonomousScale.valid hMinGen
  exact Nat.add_le_add hSt hReg

/-- **Theorem 6c (`totalTax_antitone_in_children`)**: Adding a qualifying dependent child
    never increases total IRPF tax (general + savings combined). -/
theorem totalTax_antitone_in_children (tp : Taxpayer) :
    (computeIrpf { tp with numChildren := tp.numChildren + 1 }).totalTax ≤
      (computeIrpf tp).totalTax := by
  have hGen := generalTax_antitone_in_children tp
  have hEAv := boe_scales_valid.2.2.1.1
  have hAAv := boe_scales_valid.2.2.2.1
  let tp' : Taxpayer := { tp with numChildren := tp.numChildren + 1 }
  have hMin : minimoPersonalFamiliar tp ≤ minimoPersonalFamiliar tp' :=
    minimo_monotone_in_children tp
  let baseGen : Nat := rendimientoNetoTrabajoPreArt20 tp - art20WorkReduction tp + tp.otherGeneralIncome
  let baseSav : Nat := tp.savingsIncome
  have hMinSav :
      min baseSav (minimoPersonalFamiliar tp - baseGen) ≤
      min baseSav (minimoPersonalFamiliar tp' - baseGen) := by
    dsimp only [Cents] at *; omega
  have hStSav := cuotaFromScale_antitone_minimo escalaEstatalAhorro baseSav _ _ hEAv hMinSav
  have hRegSav := cuotaFromScale_antitone_minimo escalaAutonomicaAhorro baseSav _ _ hAAv hMinSav
  exact Nat.add_le_add hGen (Nat.add_le_add hStSav hRegSav)

/-! ## Theorem 7: Spanish Fiscal Policy Phenomenon — Art. 20 Taper Marginal-Rate Spike -/

/-- Spanish worker earning €18,400 gross (€1,000 SS), strictly inside Art. 20(b) taper band
    and inside the 24% statutory general bracket (`12.450 € – 20.200 €`). -/
def taperWorker18400 : Taxpayer :=
  { grossWorkIncome := euros 18400, socialSecurity := euros 1000 }

/-- Same worker with an additional `+100 €` of gross annual salary (€18,500 gross). -/
def taperWorker18500 : Taxpayer :=
  { grossWorkIncome := euros 18500, socialSecurity := euros 1000 }

/-- Spanish worker earning €16,500 gross (€1,000 SS), inside Art. 20(b) taper band and inside
    the 19% statutory general bracket (`0 € – 12.450 €`). -/
def taperWorker16500 : Taxpayer :=
  { grossWorkIncome := euros 16500, socialSecurity := euros 1000 }

/-- Same worker with `+100 €` gross salary (€16,600 gross). -/
def taperWorker16600 : Taxpayer :=
  { grossWorkIncome := euros 16600, socialSecurity := euros 1000 }

/-- Spanish worker earning €19,500 gross (€1,000 SS), inside Art. 20(c) taper band and inside
    the 24% statutory general bracket (`12.450 € – 20.200 €`). -/
def taperWorker19500 : Taxpayer :=
  { grossWorkIncome := euros 19500, socialSecurity := euros 1000 }

/-- Same worker with `+100 €` gross salary (€19,600 gross). -/
def taperWorker19600 : Taxpayer :=
  { grossWorkIncome := euros 19600, socialSecurity := euros 1000 }

/-- **Theorem 7 (`art20_taper_elevated_marginal_rate`)**: Constructive, kernel-verified proof
    of Spain's famous *salto del tipo marginal* caused by the Art. 20 (RDL 4/2024) work-income
    reduction clawback:
    - At **€18,400 → €18,500** gross (both taxable bases inside the **24.00%** statutory
      bracket `12.450 € – 20.200 €`), an extra **€100.00** of gross salary increases total IRPF
      by **€66.00** (**66.00%** effective marginal rate = `2.75 × 24%`), strictly exceeding
      both the **24.00%** bracket rate AND Spain's **47.00%** top statutory rate on €300,000+!
    - At **€16,500 → €16,600** gross (both taxable bases inside the **19.00%** statutory
      bracket `0 € – 12.450 €`), an extra **€100.00** increases total IRPF by **€52.24**
      (**52.24%** effective marginal rate vs **19.00%** statutory).
    - At **€19,500 → €19,600** gross (Art. 20(c) band, slope `1.14`, inside the **24.00%**
      statutory bracket), an extra **€100.00** increases total IRPF by **€51.36**
      (**51.36%** effective marginal rate vs **24.00%** statutory). -/
theorem art20_taper_elevated_marginal_rate :
    -- Band (b), 24% statutory bracket: +€100 gross → +€66.00 tax (66.00% > 24.00% AND > 47.00%!)
    (euros 12450 < (computeIrpf taperWorker18400).baseGeneral ∧
     (computeIrpf taperWorker18500).baseGeneral ≤ euros 20200 ∧
     (computeIrpf taperWorker18500).totalTax - (computeIrpf taperWorker18400).totalTax = euros 66 ∧
     (computeIrpf taperWorker18500).totalTax - (computeIrpf taperWorker18400).totalTax > euros 24 ∧
     (computeIrpf taperWorker18500).totalTax - (computeIrpf taperWorker18400).totalTax > euros 47) ∧
    -- Band (b), 19% statutory bracket: +€100 gross → +€52.24 tax (52.24% > 19.00%!)
    ((computeIrpf taperWorker16600).baseGeneral ≤ euros 12450 ∧
     (computeIrpf taperWorker16600).totalTax - (computeIrpf taperWorker16500).totalTax = eurosCents 52 24 ∧
     (computeIrpf taperWorker16600).totalTax - (computeIrpf taperWorker16500).totalTax > euros 19) ∧
    -- Band (c), 24% statutory bracket: +€100 gross → +€51.36 tax (51.36% > 24.00%!)
    (euros 12450 < (computeIrpf taperWorker19500).baseGeneral ∧
     (computeIrpf taperWorker19600).baseGeneral ≤ euros 20200 ∧
     (computeIrpf taperWorker19600).totalTax - (computeIrpf taperWorker19500).totalTax = eurosCents 51 36 ∧
     (computeIrpf taperWorker19600).totalTax - (computeIrpf taperWorker19500).totalTax > euros 24) := by
  decide +kernel

/-! ## Theorem 8: RDL 4/2024 SMI Reference Worker Design Equation -/

/-- 2024 SMI reference worker (`15.876 €` gross, `1.024 €` SS = `6.45%`), showing the exact
    statutory calibration of RDL 4/2024 (`15.876 − 1.024 − 2.000 − 7.302 = 5.550 €`). -/
def smiWorker : Taxpayer :=
  { grossWorkIncome := euros 15876, socialSecurity := euros 1024 }

/-- **Theorem 8 (`smi_worker_zero_tax`)**: Under RDL 4/2024 (Art. 20 & Art. 96), a worker at
    `15.876 €` gross with `1.024 €` Social Security hits the exact Art. 20(a) breakpoint
    (`14.852 €`), has `baseGeneral = 5.550 € = minimoPersonalFamiliar`, pays **0,00 €** IRPF,
    and is exempt from filing under Art. 96 (even with 2+ payers!). -/
theorem smi_worker_zero_tax :
    let r := computeIrpf smiWorker
    rendimientoNetoTrabajoPrevio smiWorker = euros 14852 ∧
    r.art20Reduction = euros 7302 ∧
    r.baseGeneral = euros 5550 ∧
    r.baseGeneral = r.minimoPersonalFamiliar ∧
    r.totalTax = 0 ∧
    r.mustFileReturn = false ∧
    mustFileReturn { smiWorker with numPayers := 2, secondPayerIncome := euros 5000 } = false := by
  decide +kernel

/-! ## Theorem 9: Universal Strict Positivity Above Personal & Family Minimum -/

theorem applyScaleFrom_eq_zero_of_le (scale : List Bracket) {lower base : Cents}
    (h : base ≤ lower) : applyScaleFrom lower scale base = 0 := by
  cases scale with
  | nil => rfl
  | cons b rest =>
    unfold applyScaleFrom
    simp [h]

theorem applyRate_sub_lower_bound (m b r minBps : Nat) (hle : m ≤ b) (hr : minBps ≤ r) :
    ((b - m) * minBps) / 10000 ≤ applyRate b r - applyRate m r := by
  unfold applyRate
  have h1 : (b - m) * minBps ≤ (b - m) * r := Nat.mul_le_mul_left (b - m) hr
  have h2 : ((b - m) * minBps) / 10000 ≤ ((b - m) * r) / 10000 := Nat.div_le_div_right h1
  have hEq : m * r + (b - m) * r = b * r := by
    rw [← Nat.add_mul, Nat.add_sub_of_le hle]
  have hDivAdd : (m * r) / 10000 + ((b - m) * r) / 10000 ≤ (b * r) / 10000 := by
    rw [← hEq]
    omega
  omega

/-- General lower bound for progressive bracket differences across `scale.length` brackets:
    for any valid schedule with open top bracket and all marginal rates `≥ minBps`,
    `applyScaleFrom lower scale b - applyScaleFrom lower scale m` is within `scale.length` cents
    of `((max b lower - max m lower) * minBps) / 10000`. -/
theorem applyScaleFrom_lower_bound :
    ∀ (scale : List Bracket) (lower m b : Cents) (minBps : RateBps),
      ValidScaleFrom lower scale →
      AllRatesGe minBps scale →
      HasOpenTop scale →
      m ≤ b →
      ((max b lower - max m lower) * minBps) / 10000 ≤
        (applyScaleFrom lower scale b - applyScaleFrom lower scale m) + scale.length
  | [], _, _, _, _, _, _, hOpen, _ => False.elim hOpen
  | hd :: rest, lower, m, b, minBps, hValid, hRates, hOpen, hle => by
    by_cases hb : b ≤ lower
    · have hMaxEq : max b lower - max m lower = 0 := by
        dsimp only [Cents] at *; omega
      simp [hMaxEq]
    · obtain ⟨hRate, hRatesRest⟩ := hRates
      cases hUp : hd.upTo with
      | none =>
        unfold applyScaleFrom
        simp only [hb, ↓reduceIte, hUp]
        by_cases hm : m ≤ lower
        · simp only [hm, ↓reduceIte, Nat.sub_zero]
          have hDiff : max b lower - max m lower = b - lower := by
            dsimp only [Cents] at *; omega
          rw [hDiff]
          have h1 : ((b - lower) * minBps) / 10000 ≤ applyRate (b - lower) hd.rateBps := by
            unfold applyRate
            exact Nat.div_le_div_right (Nat.mul_le_mul_left _ hRate)
          dsimp only [Cents] at *; omega
        · simp only [hm, ↓reduceIte]
          have hDiff : max b lower - max m lower = (b - lower) - (m - lower) := by
            dsimp only [Cents] at *; omega
          rw [hDiff]
          have hSub := applyRate_sub_lower_bound (m - lower) (b - lower) hd.rateBps minBps
            (by dsimp only [Cents] at *; omega) hRate
          dsimp only [Cents] at *; omega
      | some upper =>
        simp only [ValidScaleFrom, hUp] at hValid
        obtain ⟨hLt, hRestValid⟩ := hValid
        simp only [HasOpenTop, hUp] at hOpen
        have hNotLe : ¬ (upper ≤ lower) := by dsimp only [Cents] at *; omega
        have hIH := applyScaleFrom_lower_bound rest upper m b minBps hRestValid hRatesRest hOpen hle
        unfold applyScaleFrom
        simp only [hb, ↓reduceIte, hUp, hNotLe]
        by_cases hm : m ≤ lower
        · simp only [hm, ↓reduceIte, Nat.sub_zero]
          have hTailMZero : applyScaleFrom upper rest m = 0 :=
            applyScaleFrom_eq_zero_of_le rest (by dsimp only [Cents] at *; omega)
          rw [hTailMZero, Nat.sub_zero] at hIH
          have hSplit : (max b lower - max m lower) =
              (min b upper - lower) + (max b upper - max m upper) := by
            dsimp only [Cents] at *; omega
          have hHead : ((min b upper - lower) * minBps) / 10000 ≤
              applyRate (min b upper - lower) hd.rateBps := by
            unfold applyRate
            exact Nat.div_le_div_right (Nat.mul_le_mul_left _ hRate)
          have hMulSplit : (max b lower - max m lower) * minBps =
              (min b upper - lower) * minBps + (max b upper - max m upper) * minBps := by
            rw [hSplit, Nat.add_mul]
          rw [hMulSplit]
          simp only [List.length_cons]
          dsimp only [Cents] at *
          omega
        · simp only [hm, ↓reduceIte]
          have hHeadLe : applyRate (min m upper - lower) hd.rateBps ≤
              applyRate (min b upper - lower) hd.rateBps :=
            applyRate_monotone (by dsimp only [Cents] at *; omega) hd.rateBps
          have hTailLe : applyScaleFrom upper rest m ≤ applyScaleFrom upper rest b :=
            applyScaleFrom_monotone rest upper m b hRestValid hle
          have hHeadDiff := applyRate_sub_lower_bound
            (min m upper - lower) (min b upper - lower) hd.rateBps minBps
            (by dsimp only [Cents] at *; omega) hRate
          have hSplit : (max b lower - max m lower) =
              ((min b upper - lower) - (min m upper - lower)) + (max b upper - max m upper) := by
            dsimp only [Cents] at *; omega
          have hMulSplit : (max b lower - max m lower) * minBps =
              ((min b upper - lower) - (min m upper - lower)) * minBps +
              (max b upper - max m upper) * minBps := by
            rw [hSplit, Nat.add_mul]
          rw [hMulSplit]
          simp only [List.length_cons]
          dsimp only [Cents] at *
          omega

/-- Kernel-checked properties of the State general IRPF scale (Art. 63 Ley 35/2006):
    all marginal rates are `≥ 9.50%` (`950` bps) and it has an open-ended top bracket. -/
theorem escalaEstatalGeneral_rates_and_top :
    ValidScale escalaEstatalGeneral ∧
    AllRatesGe 950 escalaEstatalGeneral ∧
    HasOpenTop escalaEstatalGeneral := by
  decide +kernel

/-- Whenever taxable base `b` exceeds minimum `m` by at least `1,00 €` (`100` cents), the
    State general IRPF scale (`escalaEstatalGeneral`, Art. 63 Ley 35/2006) produces a strictly
    positive quota (`cuotaFromScale escalaEstatalGeneral b m > 0`). -/
theorem escalaEstatalGeneral_strict_pos_above (m b : Cents) (h : m + euros 1 ≤ b) :
    0 < cuotaFromScale escalaEstatalGeneral b m := by
  obtain ⟨hVal, hGe, hOpen⟩ := escalaEstatalGeneral_rates_and_top
  have hBound := applyScaleFrom_lower_bound escalaEstatalGeneral 0 m b 950 hVal hGe hOpen
    (by dsimp only [Cents, euros] at *; omega)
  have hLen : escalaEstatalGeneral.length = 6 := rfl
  rw [hLen] at hBound
  have hMax : max b 0 - max m 0 = b - m := by dsimp only [Cents] at *; omega
  rw [hMax] at hBound
  have hMinDiff : 9 ≤ ((b - m) * 950) / 10000 := by
    dsimp only [Cents, euros] at *; omega
  unfold cuotaFromScale applyScale
  dsimp only [Cents] at *
  omega

/-- **Theorem 9 (`universal_positive_irpf_above_minimo`)**:
    For **EVERY** `Taxpayer` — regardless of Autonomous Community regional scale, age, family
    status, or disability — whenever `baseGeneral ≥ minimoPersonalFamiliar + 1,00 €`, the
    State general IRPF quota (Art. 63 LIRPF) and therefore the total **cuota íntegra** are
    strictly positive. It says nothing about the cuota after deductions; see
    `universal_positive_cuota_integra_above_minimo` (same statement, accurate name). -/
theorem universal_positive_irpf_above_minimo (tp : Taxpayer)
    (hAbove : (computeIrpf tp).minimoPersonalFamiliar + euros 1 ≤ (computeIrpf tp).baseGeneral) :
    0 < (computeIrpf tp).stateGeneralTax ∧ 0 < (computeIrpf tp).totalTax := by
  simp only [computeIrpf, cuotaIntegraGeneral] at hAbove ⊢
  let baseGen : Cents := rendimientoNetoTrabajoPreArt20 tp - art20WorkReduction tp + tp.otherGeneralIncome
  let mpf : Cents := minimoPersonalFamiliar tp
  have hMinEq : min baseGen mpf = mpf := by
    dsimp only [Cents, euros] at *; omega
  have hPos : 0 < cuotaFromScale escalaEstatalGeneral baseGen (min baseGen mpf) := by
    rw [hMinEq]
    exact escalaEstatalGeneral_strict_pos_above mpf baseGen hAbove
  constructor
  · exact hPos
  · exact Nat.lt_of_lt_of_le hPos
      (Nat.le_trans (Nat.le_add_right _ _) (Nat.le_add_right _ _))

end TaxCalc

/-! ## Theorem 10: Rate Bound (tighter than Theorem 5)

`totalTax_le_taxableBases` only bounds the effective rate by 100 %. The statute gives a much
tighter bound: the cuota íntegra never exceeds the top marginal rates applied to the whole
bases. Art. 31.1 CE sets no numeric non-confiscation threshold, so these theorems are rate
bounds, not a constitutional test. -/

namespace TaxCalc

theorem div_add_div_le (x y c : Nat) : x / c + y / c ≤ (x + y) / c := by
  by_cases hc : c = 0
  · subst hc; simp
  · have hcpos : 0 < c := Nat.pos_of_ne_zero hc
    apply (Nat.le_div_iff_mul_le hcpos).mpr
    rw [Nat.add_mul]
    exact Nat.add_le_add (Nat.div_mul_le_self x c) (Nat.div_mul_le_self y c)

theorem applyScaleFrom_le_rate_sub :
    ∀ (scale : List Bracket) (lower base : Cents) (r : RateBps),
      ValidScaleFrom lower scale → AllRatesLe r scale →
      applyScaleFrom lower scale base ≤ ((base - lower) * r) / 10000
  | [], _, _, _, _, _ => Nat.zero_le _
  | b :: rest, lower, base, r, hValid, hRates => by
    unfold applyScaleFrom
    by_cases h1 : base ≤ lower
    · simp [h1]
    · simp only [h1, ↓reduceIte]
      obtain ⟨hRate, hRatesRest⟩ := hRates
      cases hUp : b.upTo with
      | none =>
        simp only
        exact Nat.div_le_div_right (Nat.mul_le_mul_left _ hRate)
      | some upper =>
        simp only [ValidScaleFrom, hUp] at hValid
        obtain ⟨hLt, hRest⟩ := hValid
        have hNotLe : ¬ (upper ≤ lower) := by
          dsimp only [Cents] at *; omega
        simp only [hNotLe, ↓reduceIte]
        have hHead : applyRate (min base upper - lower) b.rateBps ≤
            ((min base upper - lower) * r) / 10000 :=
          Nat.div_le_div_right (Nat.mul_le_mul_left _ hRate)
        have hTail := applyScaleFrom_le_rate_sub rest upper base r hRest hRatesRest
        have hSum : (min base upper - lower) + (base - upper) = base - lower := by
          dsimp only [Cents] at *; omega
        have hAdd := div_add_div_le ((min base upper - lower) * r) ((base - upper) * r) 10000
        rw [← Nat.add_mul, hSum] at hAdd
        exact Nat.le_trans (Nat.add_le_add hHead hTail) hAdd

/-- A valid schedule whose marginal rates are all `≤ r` charges at most `base × r`. -/
theorem applyScale_le_rate (scale : List Bracket) (b : Cents) (r : RateBps)
    (hValid : ValidScale scale) (hRates : AllRatesLe r scale) :
    applyScale scale b ≤ (b * r) / 10000 := by
  have h := applyScaleFrom_le_rate_sub scale 0 b r hValid hRates
  simpa [applyScale] using h

/-- Top marginal rates of the statutory scales: 24,50 % (Art. 63), 22,50 % (Art. 65),
    15,00 % (Arts. 66 and 76). -/
theorem boe_scales_top_rates :
    AllRatesLe 2450 escalaEstatalGeneral ∧ AllRatesLe 2250 escalaAutonomicaGeneral ∧
    AllRatesLe 1500 escalaEstatalAhorro ∧ AllRatesLe 1500 escalaAutonomicaAhorro := by
  decide +kernel

/-- **Theorem 10 (`totalTax_le_rate_bound`)**: for every taxpayer whose regional scale has
    marginal rates `≤ rmax`, the cuota íntegra is at most `(24,50 % + rmax)` of the general base
    plus `30,00 %` of the savings base. -/
theorem totalTax_le_rate_bound (tp : Taxpayer) (rmax : RateBps)
    (hReg : AllRatesLe rmax tp.autonomousScale.brackets) :
    (computeIrpf tp).totalTax ≤
      ((computeIrpf tp).baseGeneral * (2450 + rmax)) / 10000 +
        ((computeIrpf tp).baseSavings * 3000) / 10000 := by
  have ⟨⟨hEGv, _, _⟩, _, ⟨hEAv, _, _⟩, ⟨hAAv, _, _⟩⟩ := boe_scales_valid
  have ⟨hEG, _, hEA, hAA⟩ := boe_scales_top_rates
  simp only [computeIrpf, cuotaIntegraGeneral, cuotaIntegraAhorro]
  generalize rendimientoNetoTrabajoPreArt20 tp - art20WorkReduction tp + tp.otherGeneralIncome = g
  generalize tp.savingsIncome = s
  generalize hmG : min g (minimoPersonalFamiliar tp) = mG
  generalize hmS : min s (minimoPersonalFamiliar tp - g) = mS
  have h1 : cuotaFromScale escalaEstatalGeneral g mG ≤ (g * 2450) / 10000 :=
    Nat.le_trans (Nat.sub_le _ _) (applyScale_le_rate _ g 2450 hEGv hEG)
  have h2 : cuotaFromScale tp.autonomousScale.brackets g mG ≤ (g * rmax) / 10000 :=
    Nat.le_trans (Nat.sub_le _ _) (applyScale_le_rate _ g rmax tp.autonomousScale.valid hReg)
  have h3 : cuotaFromScale escalaEstatalAhorro s mS ≤ (s * 1500) / 10000 :=
    Nat.le_trans (Nat.sub_le _ _) (applyScale_le_rate _ s 1500 hEAv hEA)
  have h4 : cuotaFromScale escalaAutonomicaAhorro s mS ≤ (s * 1500) / 10000 :=
    Nat.le_trans (Nat.sub_le _ _) (applyScale_le_rate _ s 1500 hAAv hAA)
  have hG := div_add_div_le (g * 2450) (g * rmax) 10000
  rw [← Nat.mul_add] at hG
  have hS := div_add_div_le (s * 1500) (s * 1500) 10000
  rw [← Nat.mul_add] at hS
  exact Nat.add_le_add (Nat.le_trans (Nat.add_le_add h1 h2) hG) (Nat.le_trans (Nat.add_le_add h3 h4) hS)

/-- With the default regional scale (Art. 65) the combined top rates are 47 % on the general
    base and 30 % on the savings base. -/
theorem totalTax_le_47_30_reference (tp : Taxpayer)
    (h : tp.autonomousScale = escalaAutonomicaReferencia) :
    (computeIrpf tp).totalTax ≤
      ((computeIrpf tp).baseGeneral * 4700) / 10000 + ((computeIrpf tp).baseSavings * 3000) / 10000 := by
  have hReg : AllRatesLe 2250 tp.autonomousScale.brackets := by
    rw [h]; exact boe_scales_top_rates.2.1
  exact totalTax_le_rate_bound tp 2250 hReg

/-! ## Accurate alias (Theorem 9 speaks about the cuota íntegra) -/

/-- Alias of `universal_positive_irpf_above_minimo` whose name states its scope: the
    **cuota íntegra** is positive above the minimum. After the 2026 DA 61.ª deduction this can
    fail (`TaxCalc.da61_zero_tax_above_minimo`); see
    `TaxCalc.universal_positive_cuotaResultante_above_minimo` for the version that survives. -/
theorem universal_positive_cuota_integra_above_minimo (tp : Taxpayer)
    (hAbove : (computeIrpf tp).minimoPersonalFamiliar + euros 1 ≤ (computeIrpf tp).baseGeneral) :
    0 < (computeIrpf tp).stateGeneralTax ∧ 0 < (computeIrpf tp).totalTax :=
  universal_positive_irpf_above_minimo tp hAbove

end TaxCalc
