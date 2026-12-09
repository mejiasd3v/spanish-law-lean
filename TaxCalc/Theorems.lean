import TaxCalc.Irpf

/-!
# TaxCalc.Theorems — Machine-Checked Fiscal Properties of Spanish IRPF (Ley 35/2006)

All theorems in this file are proved in pure Lean 4 core (no Mathlib) and verified by
`tools/audit.sh`:

1. `applyScale_monotone` — Progressive bracket schedules have no bracket-jump inversions.
2. `applyScale_le_base` — No progressive schedule with rates ≤ 100% can ever exceed its base.
3. `cuotaGeneral_zero_below_minimo` — Tax quota is identically `0` whenever `base ≤ minimo`.
4. `boe_scales_valid` & `boe_tables_exact_milestones` — Kernel-checked validity of all four
   live 2026 BOE scales (Arts. 63, 65/74, 66, 76) and exact cent-for-cent agreement with the
   cumulative quota tables published in the BOE.
5. `totalTax_le_taxableBases` — For *every* `Taxpayer`, total IRPF quota never exceeds
   `baseGeneral + baseSavings` (constitutional non-confiscatoriness, Art. 31.1 CE).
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
    (`effective rate ≤ 100%`). -/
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

end TaxCalc
