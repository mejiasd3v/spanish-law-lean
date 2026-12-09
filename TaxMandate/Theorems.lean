import TaxMandate.Kernel
import TaxMandate.Corpus

/-!
# TaxMandate.Theorems — Formal Proof & Boundary Analysis of Spain's Legal Tax Mandate

Machine-checked Lean 4 theorems formally answering:
**"Does a binding legal mandate exist requiring the typical Spanish person to pay taxes?"**

All proofs are checked directly by Lean 4's kernel in pure Lean 4 core with no custom axioms
and zero unverified gaps (`tools/audit.sh`).

## Summary of Proved Results

### Positive Existence Proofs (Live 2026 BOE Order `spain2026Order`)
1. `universal_positive_irpf_above_minimo`: For **every** `Taxpayer` (any Autonomous Community
   regional scale, any age/family profile), whenever `baseGeneral ≥ minimoPersonalFamiliar + 1 €`,
   State IRPF quota (`escalaEstatalGeneral`, Art. 63 LIRPF) and total IRPF are strictly positive.
2. `universal_typical_wage_earner_mandate`: For **every** common-regime resident wage earner
   above the Art. 96 filing threshold with base exceeding their personal/family minimum by ≥ €1,
   a complete, non-confiscatory, coercively enforceable IRPF filing-and-payment mandate holds.
3. `single_adult_above_22k_has_mandate`: Concrete universal income corollary — **every** single
   adult resident `< 65` in common-regime Spain earning `> 22.000 €` gross with standard employee
   Social Security (`≤ 10%` of gross) has a binding direct IRPF payment mandate.
4. `typical_median_spaniard_mandate`: Concrete witness for `typicalMedianSpaniard` (44yo Spanish
   resident, 365 days/year in Península/Baleares, €23,350 INE median gross wage, €1,506 SS,
   €10,000 VAT-taxable consumption) — proves exact IRPF quota (**3.085,56 €**), exact IVA borne
   (**2.100,00 €**), Art. 96–97 filing/payment mandate, and LGT Arts. 161/167/191 enforceability.
5. `universal_iva_consumer_mandate`: For **every** Península/Baleares resident (common regime
   or foral País Vasco/Navarra) making non-exempt retail purchases (`≥ 1 €` at 4%/10%/21% VAT),
   Art. 88.Uno LIVA & Art. 35.2.g LGT impose a binding indirect tax mandate — even at €0 income.

### Formal Disproofs & Sharp Legal Boundaries (Non-Vacuity)
6. `spanish_nationality_alone_not_sufficient` & `foreign_resident_has_tax_mandate`: Disproves
   US-style citizenship taxation — a Spanish citizen residing abroad (`emigrantSpaniard`) owes
   **no** Spanish IRPF/IVA mandate, whereas a non-Spanish habitual resident **does**.
7. `smi_resident_no_direct_irpf_mandate` & `zero_income_zero_consumption_no_mandate`: Proves the
   Art. 31.1 CE economic-capacity floor — the 2024–2026 SMI worker (`€15,876` gross) has **€0.00
   IRPF** and no direct IRPF payment mandate (yet still bears IVA on retail consumption!).
8. `below_22k_exempt_from_filing_but_owes_irpf`: Formally disproves the pervasive myth *"under
   €22,000 you don't pay IRPF"* — `taperWorker18400` (`€18,400` gross, 1 payer) is exempt from
   filing under Art. 96.2.a (`mustFileReturn = false`) YET still bears a **1.336,68 €** IRPF
   mandate via mandatory source withholding (Art. 99 LIRPF, LGT Arts. 23 & 35.2.h).
9. `sovereign_citizen_defenses_ineffective`: Proves invariance under ignorance of law (CC Art. 6.1),
   unilateral opt-out (CE Art. 9.1, CC Art. 6.2, LGT Art. 18), and private contracts excluding tax
   (LGT Art. 17.5, LIVA Art. 88.Uno).
10. `no_tax_without_formal_law` & `no_mandate_without_statutory_chain`: Proves the constitutional
    *reserva de ley* boundary (Arts. 31.3 & 133.1 CE; Art. 8 LGT).
11. `foral_resident_common_irpf_carveout_but_iva` & `canarias_irpf_yes_iva_no`: Proves Spain's
    exact territorial carve-outs (País Vasco/Navarra foral IRPF under DA 1.ª CE / Art. 4.2 LIRPF;
    Canarias/Ceuta/Melilla exclusion from IVA under Art. 3.Dos LIVA).
12. `spanish_tax_mandate_main_theorem`: Flagship theorem uniting the BOE-verified existence proof
    with all sharp constitutional and statutory boundaries.
-/

namespace TaxMandate

open TaxCalc
open TaxMandate.Corpus

/-! ## Part I: General Progressive-Scale Strict Positivity Lemmas -/

/-- Every bracket rate in `scale` is at least `minBps` basis points. -/
def AllRatesGe (minBps : RateBps) : List Bracket → Prop
  | [] => True
  | b :: rest => minBps ≤ b.rateBps ∧ AllRatesGe minBps rest

/-- `scale` ends with an open-ended top bracket (`upTo = none`). -/
def HasOpenTop : List Bracket → Prop
  | [] => False
  | b :: rest =>
    match b.upTo with
    | none => True
    | some _ => HasOpenTop rest

instance decAllRatesGe (minBps : RateBps) : (s : List Bracket) → Decidable (AllRatesGe minBps s)
  | [] => isTrue trivial
  | b :: rest =>
    let _ := decAllRatesGe minBps rest
    show Decidable (minBps ≤ b.rateBps ∧ AllRatesGe minBps rest) from inferInstance

instance decHasOpenTop : (s : List Bracket) → Decidable (HasOpenTop s)
  | [] => isFalse (by intro h; exact h)
  | ⟨none, _⟩ :: _ => isTrue trivial
  | ⟨some _, _⟩ :: rest => decHasOpenTop rest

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

/-- **Theorem 1 (`universal_positive_irpf_above_minimo`)**:
    For **EVERY** `Taxpayer` — regardless of Autonomous Community regional scale, age, family
    status, or disability — whenever `baseGeneral ≥ minimoPersonalFamiliar + 1,00 €`, the
    State general IRPF quota (Art. 63 LIRPF) and therefore total IRPF quota are strictly positive! -/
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

/-! ## Part II: Universal Existence Theorems for the Typical Spanish Wage Earner -/

/-- General legal & economic characterization of a **typical Spanish working resident** in
    common-regime Spain (approx. 93% of Spain's population, governed directly by Ley 35/2006):
    - Habitually resides in common-regime Spanish territory (`daysInSpain > 183`, Art. 9.1.a);
    - Not a reciprocally exempt foreign diplomat (`Art. 9.2`);
    - Gross work income exceeds the Art. 96.2.a filing threshold (`> 22.000 €`);
    - General taxable base exceeds the personal & family minimum by at least `1,00 €`. -/
def IsTypicalSpanishWageEarner (p : Person) : Prop :=
  commonIrpfAppliesInTerritory p.territory = true ∧
  p.daysInSpain > 183 ∧
  (p.isSpanishNational = true ∨ p.foreignDiplomatReciprocal = false) ∧
  p.taxpayer.grossWorkIncome > euros 22000 ∧
  (computeIrpf p.taxpayer).minimoPersonalFamiliar + euros 1 ≤ (computeIrpf p.taxpayer).baseGeneral

/-- **Theorem 2 (`universal_typical_wage_earner_mandate`)**:
    In the live 2026 Spanish legal order (`spain2026Order`, grounded in 110 kernel-verified
    `.inForce` BOE provisions), **EVERY** typical Spanish wage earner satisfying
    `IsTypicalSpanishWageEarner p` is subject to a complete, non-confiscatory, coercively
    enforceable legal mandate to file an IRPF return and pay a strictly positive tax quota. -/
theorem universal_typical_wage_earner_mandate (p : Person)
    (hTyp : IsTypicalSpanishWageEarner p) :
    HasIrpfFilingAndPaymentMandate spain2026Order p ∧
    HasDirectIrpfPaymentMandate spain2026Order p ∧
    HasBindingTaxMandate spain2026Order p := by
  obtain ⟨hTerr, hDays, hNotDip, hGross22k, hAboveMin⟩ := hTyp
  have hNotForal : (p.territory == .foralPaisVascoNavarra) = false := by
    cases h : p.territory <;> simp [h, commonIrpfAppliesInTerritory] at hTerr ⊢
  have hRes : isHabitualResidentInSpain p = true := by
    unfold isHabitualResidentInSpain
    simp [hDays]
  have hContrib : isIrpfContribuyente p = true := by
    unfold isIrpfContribuyente
    simp [hNotForal, hTerr, hRes, hNotDip]
  have hEvent : irpfTaxableEventOccurred p = true := by
    unfold irpfTaxableEventOccurred
    simp only [decide_eq_true_eq]
    dsimp only [Cents, euros] at *
    omega
  have hPos : 0 < irpfQuotaDue p :=
    (universal_positive_irpf_above_minimo p.taxpayer hAboveMin).2
  have hFile : mustFileReturn p.taxpayer = true := by
    unfold mustFileReturn workFilingThreshold
    have hGt1000 : ¬ (p.taxpayer.grossWorkIncome + p.taxpayer.otherGeneralIncome +
        p.taxpayer.savingsIncome ≤ euros 1000) := by
      dsimp only [Cents, euros] at *; omega
    simp only [hGt1000, ↓reduceIte]
    by_cases hMulti : p.taxpayer.numPayers > 1 && p.taxpayer.secondPayerIncome > euros 1500
    · simp only [hMulti, ↓reduceIte]
      have hGt15876 : p.taxpayer.grossWorkIncome > euros 15876 := by
        dsimp only [Cents, euros] at *; omega
      simp [hGt15876]
    · simp only [hMulti, Bool.false_eq_true, ↓reduceIte]
      simp [hGross22k]
  have hMustFilePay : irpfMustFileAndPay p = true := by
    unfold irpfMustFileAndPay
    simp [hContrib, hFile]
  have hNonConf : irpfQuotaDue p ≤
      (computeIrpf p.taxpayer).baseGeneral + (computeIrpf p.taxpayer).baseSavings :=
    totalTax_le_taxableBases p.taxpayer
  have hEnf : triggersApremioAndEmbargo spain2026Order (irpfQuotaDue p) :=
    ⟨spain2026Order_enforcement_inForce, hPos⟩
  have hTrackA : HasIrpfFilingAndPaymentMandate spain2026Order p :=
    { foundation      := spain2026Order_hasFoundation
    , irpfLive        := spain2026Order_irpf_inForce
    , isContribuyente := hContrib
    , hechoImponible  := hEvent
    , positiveQuota   := hPos
    , mustFilePay     := hMustFilePay
    , nonConfiscatory := hNonConf
    , enforceable     := hEnf
    }
  exact ⟨hTrackA, hTrackA.toDirect, hTrackA.toDirect.toBinding⟩

/-- **Theorem 3 (`single_adult_above_22k_has_mandate`)**:
    Pure-income universal corollary requiring no manual tax calculation: **EVERY** single adult
    Spanish resident `< 65` without dependents or accredited disability in common-regime Spain
    earning `grossWorkIncome > 22.000 €` with ordinary employee Social Security (`≤ 10%` of gross)
    and any regional scale automatically satisfies `IsTypicalSpanishWageEarner p` and therefore
    has a binding, coercively enforceable IRPF filing-and-payment mandate! -/
theorem single_adult_above_22k_has_mandate (p : Person)
    (hTerr : commonIrpfAppliesInTerritory p.territory = true)
    (hDays : p.daysInSpain > 183)
    (hNat  : p.isSpanishNational = true)
    (hAge  : p.taxpayer.age < 65)
    (hKids : p.taxpayer.numChildren = 0)
    (hAsc  : p.taxpayer.ascendantsOver65 = 0)
    (hDis  : p.taxpayer.disabilityLevel = .none)
    (hWage : p.taxpayer.grossWorkIncome > euros 22000)
    (hSS   : p.taxpayer.socialSecurity * 10 ≤ p.taxpayer.grossWorkIncome) :
    HasIrpfFilingAndPaymentMandate spain2026Order p ∧
    HasBindingTaxMandate spain2026Order p := by
  have hRntPrev : eurosCents 19747 50 ≤ rendimientoNetoTrabajoPrevio p.taxpayer := by
    unfold rendimientoNetoTrabajoPrevio
    dsimp only [Cents, euros, eurosCents] at *
    omega
  have hRedZero : art20WorkReduction p.taxpayer = 0 := by
    unfold art20WorkReduction art20RawReduction
    by_cases hNW : p.taxpayer.otherGeneralIncome + p.taxpayer.savingsIncome > euros 6500
    · simp [hNW]
    · simp only [hNW, ↓reduceIte]
      have h1 : ¬ (rendimientoNetoTrabajoPrevio p.taxpayer ≤ euros 14852) := by
        dsimp only [Cents, euros, eurosCents] at *; omega
      have h2 : ¬ (rendimientoNetoTrabajoPrevio p.taxpayer ≤ eurosCents 17673 52) := by
        dsimp only [Cents, euros, eurosCents] at *; omega
      have h3 : ¬ (rendimientoNetoTrabajoPrevio p.taxpayer < eurosCents 19747 50) := by
        dsimp only [Cents, euros, eurosCents] at *; omega
      simp [h1, h2, h3]
  have hExp19f : otherWorkExpensesArt19f p.taxpayer = euros 2000 := by
    unfold otherWorkExpensesArt19f activeDisabilityExpenseArt19f
    rw [hDis]
    dsimp only [Cents, euros, eurosCents] at *
    omega
  have hMpf : minimoPersonalFamiliar p.taxpayer = euros 5550 := by
    unfold minimoPersonalFamiliar minimoContribuyente minimoDescendientes
      minimoDescendientesBase minimoAscendientes minimoDiscapacidad
    rw [hKids, hAsc, hDis]
    have hNot65 : ¬ (p.taxpayer.age ≥ 65) := by omega
    have hNot75 : ¬ (p.taxpayer.age ≥ 75) := by omega
    simp [hNot65, hNot75]
  have hAboveMin : (computeIrpf p.taxpayer).minimoPersonalFamiliar + euros 1 ≤
      (computeIrpf p.taxpayer).baseGeneral := by
    simp only [computeIrpf, hMpf, hRedZero, Nat.sub_zero,
      rendimientoNetoTrabajoPreArt20, hExp19f]
    dsimp only [Cents, euros, eurosCents] at *
    omega
  have hTyp : IsTypicalSpanishWageEarner p :=
    ⟨hTerr, hDays, Or.inl hNat, hWage, hAboveMin⟩
  have ⟨hA, _, hB⟩ := universal_typical_wage_earner_mandate p hTyp
  exact ⟨hA, hB⟩

/-! ## Part III: Concrete Typical Median Spaniard Witness (INE Median Wage Profile) -/

/-- Concrete representative of the **typical Spanish resident worker**:
    - Spanish national, age 44 (Spain's median age), residing 365 days/year in Península/Baleares;
    - Gross annual salary `23.350 €` (INE *Encuesta de Estructura Salarial* median full-time wage);
    - Employee Social Security `1.506 €` (`≈ 6.45%`); single employer;
    - Ordinary annual retail consumption of `10.000 €` subject to 21% IVA (Art. 90.Uno LIVA). -/
def typicalMedianSpaniard : Person :=
  { isSpanishNational             := true
  , territory                     := .commonPeninsulaBaleares
  , daysInSpain                   := 365
  , economicCenterInSpain         := true
  , taxpayer                      :=
      { grossWorkIncome := euros 23350
      , socialSecurity  := euros 1506
      , age             := 44
      , numPayers       := 1
      }
  , hasEmployerWithholding        := true
  , annualTaxableConsumptionCents := euros 10000
  , vatRateBps                    := 2100
  }

/-- **Theorem 4 (`typical_median_spaniard_mandate`)**:
    Constructive, kernel-verified proof that `typicalMedianSpaniard` bears **BOTH**:
    1. A direct IRPF filing-and-payment mandate with exact *cuota íntegra* **`3.085,56 €`**
       (`1.542,78 €` state + `1.542,78 €` autonomous, effective gross rate `13,21%`, `mustFileReturn = true`);
    2. An indirect IVA statutory mandate to bear **`2.100,00 €`** on taxable consumption
       (Art. 88.Uno LIVA & Art. 35.2.g LGT);
    3. Coercive administrative enforcement (*apremio* + *embargo*, LGT Arts. 161 & 167) and
       proportional tax fines (Art. 191 LGT) upon non-payment! -/
theorem typical_median_spaniard_mandate :
    let r := computeIrpf typicalMedianSpaniard.taxpayer
    r.baseGeneral = euros 19844 ∧
    r.minimoPersonalFamiliar = euros 5550 ∧
    r.stateGeneralTax = eurosCents 1542 78 ∧
    r.regionalGeneralTax = eurosCents 1542 78 ∧
    r.totalTax = eurosCents 3085 56 ∧
    r.effectiveRateGrossBps = 1321 ∧
    r.mustFileReturn = true ∧
    ivaQuotaToBear typicalMedianSpaniard = euros 2100 ∧
    HasIrpfFilingAndPaymentMandate spain2026Order typicalMedianSpaniard ∧
    HasIndirectIvaMandate spain2026Order typicalMedianSpaniard ∧
    HasBindingTaxMandate spain2026Order typicalMedianSpaniard := by
  have hCalc :
      let r := computeIrpf typicalMedianSpaniard.taxpayer
      r.baseGeneral = euros 19844 ∧
      r.minimoPersonalFamiliar = euros 5550 ∧
      r.stateGeneralTax = eurosCents 1542 78 ∧
      r.regionalGeneralTax = eurosCents 1542 78 ∧
      r.totalTax = eurosCents 3085 56 ∧
      r.effectiveRateGrossBps = 1321 ∧
      r.mustFileReturn = true ∧
      ivaQuotaToBear typicalMedianSpaniard = euros 2100 := by
    decide +kernel
  have hMand := single_adult_above_22k_has_mandate typicalMedianSpaniard
    rfl (by decide) rfl (by decide) rfl rfl rfl (by decide) (by decide)
  have hIva : HasIndirectIvaMandate spain2026Order typicalMedianSpaniard :=
    { foundation  := spain2026Order_hasFoundation
    , ivaLive     := spain2026Order_iva_inForce
    , inIvaZone   := rfl
    , positiveIva := by rw [hCalc.2.2.2.2.2.2.2]; decide
    , enforceable := ⟨spain2026Order_iva_inForce, spain2026Order_enforcement_inForce,
                      by rw [hCalc.2.2.2.2.2.2.2]; decide⟩
    }
  exact ⟨hCalc.1, hCalc.2.1, hCalc.2.2.1, hCalc.2.2.2.1, hCalc.2.2.2.2.1,
         hCalc.2.2.2.2.2.1, hCalc.2.2.2.2.2.2.1, hCalc.2.2.2.2.2.2.2,
         hMand.1, hIva, hMand.2⟩

/-! ## Part IV: Universal Indirect-Tax Mandate (IVA — Art. 88.Uno LIVA & Art. 35.2.g LGT) -/

/-- **Theorem 5 (`universal_iva_consumer_mandate`)**:
    For **EVERY** person acquiring non-exempt retail goods/services in Península or Baleares
    (both common-regime AND foral País Vasco/Navarra — >95% of Spain's population), at any
    statutory VAT rate `≥ 4.00%` (super-reduced 4%, reduced 10%, or general 21%, Arts. 90–91
    LIVA) and annual taxable spend `≥ 1,00 €`, Art. 88.Uno LIVA & Art. 35.2.g LGT impose a
    binding indirect tax mandate — **regardless of income (even at €0 income!)**. -/
theorem universal_iva_consumer_mandate (p : Person)
    (hZone : ivaAppliesInTerritory p.territory = true)
    (hRate : 400 ≤ p.vatRateBps)
    (hSpend : euros 1 ≤ p.annualTaxableConsumptionCents) :
    HasIndirectIvaMandate spain2026Order p ∧
    HasBindingTaxMandate spain2026Order p := by
  have hPos : 0 < ivaQuotaToBear p := by
    unfold ivaQuotaToBear applyRate
    simp only [hZone, ↓reduceIte]
    have hMul : 100 * 400 ≤ p.annualTaxableConsumptionCents * p.vatRateBps :=
      Nat.mul_le_mul hSpend hRate
    dsimp only [Cents, euros] at *
    omega
  have hIva : HasIndirectIvaMandate spain2026Order p :=
    { foundation  := spain2026Order_hasFoundation
    , ivaLive     := spain2026Order_iva_inForce
    , inIvaZone   := hZone
    , positiveIva := hPos
    , enforceable := ⟨spain2026Order_iva_inForce, spain2026Order_enforcement_inForce, hPos⟩
    }
  exact ⟨hIva, hIva.toBinding⟩

/-! ## Part V: Formal Disproofs & Sharp Constitutional / Statutory Boundaries -/

/-- **Disproof 1 — Spanish Emigrant Abroad (`emigrantSpaniard`)**:
    A Spanish national residing permanently abroad (`30` days/year in Spain, economic center
    abroad, non-tax-haven, non-diplomat) earning `100.000 €` abroad with no Spanish VAT consumption. -/
def emigrantSpaniard : Person :=
  { isSpanishNational             := true
  , territory                     := .abroad
  , daysInSpain                   := 30
  , economicCenterInSpain         := false
  , spouseAndMinorChildrenInSpain := false
  , movedToTaxHavenWithin4Years   := false
  , spanishDiplomatAbroad         := false
  , taxpayer                      := { grossWorkIncome := euros 100000 }
  , annualTaxableConsumptionCents := 0
  }

/-- **Theorem 6a (`spanish_nationality_alone_not_sufficient`)**:
    Disproves the claim *"Spanish citizenship alone requires paying Spanish taxes"*:
    unlike US citizenship-based taxation, `emigrantSpaniard` is a Spanish citizen earning
    €100,000/year who is **NOT** an IRPF *contribuyente* (Arts. 8–9 LIRPF) and bears **NO**
    Spanish tax mandate! -/
theorem spanish_nationality_alone_not_sufficient :
    emigrantSpaniard.isSpanishNational = true ∧
    isIrpfContribuyente emigrantSpaniard = false ∧
    ¬ HasDirectIrpfPaymentMandate spain2026Order emigrantSpaniard ∧
    ¬ HasIndirectIvaMandate spain2026Order emigrantSpaniard ∧
    ¬ HasBindingTaxMandate spain2026Order emigrantSpaniard := by
  have hNotContrib : isIrpfContribuyente emigrantSpaniard = false := by decide
  have hNoIrpf : ¬ HasDirectIrpfPaymentMandate spain2026Order emigrantSpaniard := by
    intro h
    have hc := h.isContribuyente
    rw [hNotContrib] at hc
    cases hc
  have hNoIva : ¬ HasIndirectIvaMandate spain2026Order emigrantSpaniard := by
    intro h
    have hz := h.inIvaZone
    cases hz
  have hNoBind : ¬ HasBindingTaxMandate spain2026Order emigrantSpaniard := by
    intro h
    cases h with
    | directIrpf hd => exact hNoIrpf hd
    | indirectIva hi => exact hNoIva hi
  exact ⟨rfl, hNotContrib, hNoIrpf, hNoIva, hNoBind⟩

/-- Non-Spanish national habitually residing in Spain (`300` days/year, non-diplomat) earning `25.000 €`. -/
def foreignResidentInSpain : Person :=
  { isSpanishNational             := false
  , territory                     := .commonPeninsulaBaleares
  , daysInSpain                   := 300
  , economicCenterInSpain         := true
  , foreignDiplomatReciprocal     := false
  , taxpayer                      :=
      { grossWorkIncome := euros 25000
      , socialSecurity  := euros 1600
      , age             := 35
      }
  , annualTaxableConsumptionCents := euros 8000
  }

/-- **Theorem 6b (`foreign_resident_has_tax_mandate`)**:
    Converse proof confirming Art. 31.1 CE (*"Todos"*) and Art. 8.1.a LIRPF: a non-Spanish
    citizen habitually residing in Spain IS subject to Spain's binding IRPF & IVA tax mandate. -/
theorem foreign_resident_has_tax_mandate :
    foreignResidentInSpain.isSpanishNational = false ∧
    isIrpfContribuyente foreignResidentInSpain = true ∧
    HasIrpfFilingAndPaymentMandate spain2026Order foreignResidentInSpain ∧
    HasBindingTaxMandate spain2026Order foreignResidentInSpain := by
  have hTyp : IsTypicalSpanishWageEarner foreignResidentInSpain :=
    ⟨rfl, by decide, Or.inr rfl, by decide, by decide +kernel⟩
  have ⟨hA, _, hB⟩ := universal_typical_wage_earner_mandate foreignResidentInSpain hTyp
  exact ⟨rfl, by decide, hA, hB⟩

/-- **Disproof 2 — Economic-Capacity Floor (SMI Worker & Zero-Capacity Resident)**:
    2024–2026 SMI resident worker (`15.876 €` gross, `1.024 €` SS, from `TaxCalc.smiWorker`)
    residing in Península/Baleares with `6.000 €` annual VAT-taxable consumption. -/
def smiResident : Person :=
  { isSpanishNational             := true
  , territory                     := .commonPeninsulaBaleares
  , daysInSpain                   := 365
  , economicCenterInSpain         := true
  , taxpayer                      := smiWorker
  , annualTaxableConsumptionCents := euros 6000
  , vatRateBps                    := 1000
  }

/-- **Theorem 7a (`smi_resident_no_direct_irpf_but_iva_mandate`)**:
    Sharp boundary proof for Spain's SMI worker:
    - They ARE an IRPF *contribuyente* (`isIrpfContribuyente = true`),
    - YET under RDL 4/2024 (Art. 20 & Art. 57 LIRPF), their IRPF quota is **`0,00 €`** and they
      have **NO** direct IRPF payment mandate (`¬ HasDirectIrpfPaymentMandate`),
    - **HOWEVER**, on ordinary VAT-taxable retail consumption (`6.000 €` at 10% reduced VAT),
      they STILL bear a **`600,00 €`** indirect IVA mandate (`HasIndirectIvaMandate`)! -/
theorem smi_resident_no_direct_irpf_but_iva_mandate :
    isIrpfContribuyente smiResident = true ∧
    irpfQuotaDue smiResident = 0 ∧
    ¬ HasDirectIrpfPaymentMandate spain2026Order smiResident ∧
    ivaQuotaToBear smiResident = euros 600 ∧
    HasIndirectIvaMandate spain2026Order smiResident ∧
    HasBindingTaxMandate spain2026Order smiResident := by
  have hZero : irpfQuotaDue smiResident = 0 := smi_worker_zero_tax.2.2.2.2.1
  have hNoIrpf : ¬ HasDirectIrpfPaymentMandate spain2026Order smiResident := by
    intro h
    have hPos := h.positiveQuota
    rw [hZero] at hPos
    exact Nat.lt_irrefl 0 hPos
  have ⟨hIva, hBind⟩ := universal_iva_consumer_mandate smiResident rfl (by decide) (by decide)
  exact ⟨by decide, hZero, hNoIrpf, by decide, hIva, hBind⟩

/-- Dependent / infant resident with €0 income and €0 VAT-taxable consumption. -/
def zeroCapacityResident : Person :=
  { isSpanishNational             := true
  , territory                     := .commonPeninsulaBaleares
  , daysInSpain                   := 365
  , economicCenterInSpain         := false
  , taxpayer                      := { grossWorkIncome := 0 }
  , annualTaxableConsumptionCents := 0
  }

/-- **Theorem 7b (`zero_income_zero_consumption_no_mandate`)**:
    Proves that Spanish tax law imposes NO unconditional poll/head tax: a Spanish national
    residing 365 days/year in Spain with €0 income and €0 taxable consumption has
    `¬ HasBindingTaxMandate spain2026Order zeroCapacityResident`. -/
theorem zero_income_zero_consumption_no_mandate :
    zeroCapacityResident.isSpanishNational = true ∧
    isHabitualResidentInSpain zeroCapacityResident = true ∧
    ¬ HasBindingTaxMandate spain2026Order zeroCapacityResident := by
  have hNoIrpf : ¬ HasDirectIrpfPaymentMandate spain2026Order zeroCapacityResident := by
    intro h
    have he := h.hechoImponible
    cases he
  have hNoIva : ¬ HasIndirectIvaMandate spain2026Order zeroCapacityResident := by
    intro h
    have hp := h.positiveIva
    have hz : ivaQuotaToBear zeroCapacityResident = 0 := rfl
    rw [hz] at hp
    exact Nat.lt_irrefl 0 hp
  refine ⟨rfl, by decide, ?_⟩
  intro h
  cases h with
  | directIrpf hd => exact hNoIrpf hd
  | indirectIva hi => exact hNoIva hi

/-- **Disproof 3 — Filing Exemption ≠ Tax Exemption (`worker18400`)**:
    Single-employer resident earning `18.400 €` gross (`1.000 €` SS, `TaxCalc.taperWorker18400`). -/
def worker18400 : Person :=
  { isSpanishNational             := true
  , territory                     := .commonPeninsulaBaleares
  , daysInSpain                   := 365
  , economicCenterInSpain         := true
  , taxpayer                      := taperWorker18400
  , hasEmployerWithholding        := true
  , annualTaxableConsumptionCents := euros 8000
  }

/-- **Theorem 8 (`below_22k_exempt_from_filing_but_owes_irpf`)**:
    Formally refutes the widespread Spanish misconception *"I earn under €22,000 from one
    employer so I don't have to pay IRPF"*:
    - Under Art. 96.2.a LIRPF, `mustFileReturn = false` (`¬ HasIrpfFilingAndPaymentMandate`);
    - YET exact IRPF quota is **`1.336,68 € > 0`**, so `HasDirectIrpfPaymentMandate` STILL holds
      via mandatory employer withholding (Art. 99 LIRPF, Arts. 74–76 RIRPF, LGT Arts. 23 & 35.2.h)! -/
theorem below_22k_exempt_from_filing_but_owes_irpf :
    mustFileReturn worker18400.taxpayer = false ∧
    ¬ HasIrpfFilingAndPaymentMandate spain2026Order worker18400 ∧
    irpfQuotaDue worker18400 = eurosCents 1336 68 ∧
    irpfMustBearWithholding worker18400 = true ∧
    HasDirectIrpfPaymentMandate spain2026Order worker18400 ∧
    HasBindingTaxMandate spain2026Order worker18400 := by
  have hNoFile : mustFileReturn worker18400.taxpayer = false := by decide +kernel
  have hNoTrackA : ¬ HasIrpfFilingAndPaymentMandate spain2026Order worker18400 := by
    intro h
    have hf := h.mustFilePay
    unfold irpfMustFileAndPay at hf
    rw [hNoFile] at hf
    simp at hf
  have hQuota : irpfQuotaDue worker18400 = eurosCents 1336 68 := by decide +kernel
  have hWith : irpfMustBearWithholding worker18400 = true := by decide +kernel
  have hPos : 0 < irpfQuotaDue worker18400 := by rw [hQuota]; decide
  have hTrackB : HasDirectIrpfPaymentMandate spain2026Order worker18400 :=
    { foundation      := spain2026Order_hasFoundation
    , irpfLive        := spain2026Order_irpf_inForce
    , isContribuyente := by decide
    , hechoImponible  := by decide
    , positiveQuota   := hPos
    , collectionDuty  := Or.inr hWith
    , nonConfiscatory := totalTax_le_taxableBases worker18400.taxpayer
    , enforceable     := ⟨spain2026Order_enforcement_inForce, hPos⟩
    }
  exact ⟨hNoFile, hNoTrackA, hQuota, hWith, hTrackB, hTrackB.toBinding⟩

/-- **Corollary (`two_payer_18400_must_file_and_pay`)**:
    Under **Art. 96.3.a LIRPF**, the exact same `18.400 €` salary split across 2 employers
    (with `secondPayerIncome = 5.000 € > 1.500 €`) lowers the filing threshold from `22.000 €`
    to `15.876 €`, triggering the full Track A filing-and-payment mandate (`mustFileReturn = true`). -/
theorem two_payer_18400_must_file_and_pay :
    let w2 : Person :=
      { worker18400 with
        taxpayer := { worker18400.taxpayer with numPayers := 2, secondPayerIncome := euros 5000 } }
    mustFileReturn w2.taxpayer = true ∧
    irpfQuotaDue w2 = eurosCents 1336 68 ∧
    HasIrpfFilingAndPaymentMandate spain2026Order w2 := by
  intro w2
  have hFile : mustFileReturn w2.taxpayer = true := by decide +kernel
  have hQuota : irpfQuotaDue w2 = eurosCents 1336 68 := by decide +kernel
  have hPos : 0 < irpfQuotaDue w2 := by rw [hQuota]; decide
  refine ⟨hFile, hQuota, ?_⟩
  exact
    { foundation      := spain2026Order_hasFoundation
    , irpfLive        := spain2026Order_irpf_inForce
    , isContribuyente := by decide
    , hechoImponible  := by decide
    , positiveQuota   := hPos
    , mustFilePay     := by unfold irpfMustFileAndPay; simp [hFile]; decide
    , nonConfiscatory := totalTax_le_taxableBases w2.taxpayer
    , enforceable     := ⟨spain2026Order_enforcement_inForce, hPos⟩
    }

/-- **Theorem 9 (`sovereign_citizen_defenses_ineffective`)**:
    Formally disproves ignorance-of-law, unilateral opt-out, and private-contract tax-exclusion
    defenses (CE Art. 9.1, CC Arts. 6.1–6.2, LGT Arts. 17.5 & 18, LIVA Art. 88.Uno):
    for **EVERY** `ord : LegalOrder`, `p : Person`, and `c : SubjectClaims`, modifying `p.claims`
    has **zero legal effect** on whether a binding tax mandate holds. -/
theorem sovereign_citizen_defenses_ineffective (ord : LegalOrder) (p : Person) (c : SubjectClaims) :
    HasBindingTaxMandate ord { p with claims := c } ↔ HasBindingTaxMandate ord p := by
  constructor
  · intro h
    cases h with
    | directIrpf hd =>
      exact .directIrpf
        { foundation      := hd.foundation
        , irpfLive        := hd.irpfLive
        , isContribuyente := hd.isContribuyente
        , hechoImponible  := hd.hechoImponible
        , positiveQuota   := hd.positiveQuota
        , collectionDuty  := hd.collectionDuty
        , nonConfiscatory := hd.nonConfiscatory
        , enforceable     := hd.enforceable }
    | indirectIva hi =>
      exact .indirectIva
        { foundation  := hi.foundation
        , ivaLive     := hi.ivaLive
        , inIvaZone   := hi.inIvaZone
        , positiveIva := hi.positiveIva
        , enforceable := hi.enforceable }
  · intro h
    cases h with
    | directIrpf hd =>
      exact .directIrpf
        { foundation      := hd.foundation
        , irpfLive        := hd.irpfLive
        , isContribuyente := hd.isContribuyente
        , hechoImponible  := hd.hechoImponible
        , positiveQuota   := hd.positiveQuota
        , collectionDuty  := hd.collectionDuty
        , nonConfiscatory := hd.nonConfiscatory
        , enforceable     := hd.enforceable }
    | indirectIva hi =>
      exact .indirectIva
        { foundation  := hi.foundation
        , ivaLive     := hi.ivaLive
        , inIvaZone   := hi.inIvaZone
        , positiveIva := hi.positiveIva
        , enforceable := hi.enforceable }

/-- Concrete instantiation: `typicalMedianSpaniard` claiming ignorance of law, unilateral
    sovereign-citizen opt-out, and a private contract excluding tax STILL bears the mandate! -/
theorem typical_spaniard_opt_out_fails :
    let optOutClaims : SubjectClaims :=
      { claimsIgnoranceOfLaw        := true
      , declaredUnilateralOptOut    := true
      , privateContractExcludingTax := true }
    HasBindingTaxMandate spain2026Order { typicalMedianSpaniard with claims := optOutClaims } :=
  (sovereign_citizen_defenses_ineffective spain2026Order typicalMedianSpaniard _).2
    typical_median_spaniard_mandate.2.2.2.2.2.2.2.2.2.2

/-- **Theorem 10a (`no_tax_without_formal_law`)**:
    Constitutional *reserva de ley* guard (Arts. 31.3 & 133.1 CE; Art. 8 LGT):
    if a purported tax order lacks a formal statute (`statutoryBasis ≠ .formalLaw`),
    then **NO** person bears a valid binding tax mandate under it. -/
theorem no_tax_without_formal_law (ord : LegalOrder) (p : Person)
    (hNoLaw : ord.statutoryBasis ≠ .formalLaw) :
    ¬ HasBindingTaxMandate ord p := by
  intro h
  have hRes : satisfiesReservaDeLey ord.statutoryBasis = true := by
    cases h with
    | directIrpf hd => exact hd.foundation.2.2.2.2
    | indirectIva hi => exact hi.foundation.2.2.2.2
  cases hb : ord.statutoryBasis with
  | formalLaw => exact hNoLaw hb
  | administrativeActWithoutLaw => rw [hb] at hRes; cases hRes
  | none => rw [hb] at hRes; cases hRes

/-- **Theorem 10b (`no_mandate_without_statutory_chain`)**:
    Non-vacuity of the legal hierarchy: repealing the constitutional foundation, LGT, or
    coercive enforcement extinguishes `HasBindingTaxMandate` for every person. -/
theorem no_mandate_without_statutory_chain (ord : LegalOrder) (p : Person)
    (hBroken : ord.constitutionInForce = false ∨ ord.lgtInForce = false ∨ ord.enforcementInForce = false) :
    ¬ HasBindingTaxMandate ord p := by
  intro h
  have hF : ord.hasFoundation := by
    cases h with
    | directIrpf hd => exact hd.foundation
    | indirectIva hi => exact hi.foundation
  unfold LegalOrder.hasFoundation at hF
  rcases hBroken with hc | hl | he
  · rw [hc] at hF; exact Bool.false_ne_true hF.1
  · rw [hl] at hF; exact Bool.false_ne_true hF.2.2.1
  · rw [he] at hF; exact Bool.false_ne_true hF.2.2.2.1

/-! ## Part VI: Territorial Special Regimes (País Vasco/Navarra & Canarias) -/

/-- Resident of País Vasco / Navarra (Foral Concierto/Convenio under CE DA 1.ª & Art. 4.2 LIRPF). -/
def foralResident : Person :=
  { isSpanishNational             := true
  , territory                     := .foralPaisVascoNavarra
  , daysInSpain                   := 365
  , economicCenterInSpain         := true
  , taxpayer                      := { grossWorkIncome := euros 30000, socialSecurity := euros 1900 }
  , annualTaxableConsumptionCents := euros 10000
  , vatRateBps                    := 2100
  }

/-- **Theorem 11a (`foral_resident_common_irpf_carveout_but_iva`)**:
    Under Art. 4.2 LIRPF & Art. 1.1 LGT (implementing CE DA 1.ª), common-regime Ley 35/2006
    defers to the provincial/foral IRPF laws of País Vasco and Navarra (`isIrpfContribuyente = false`
    under Ley 35/2006), YET State IVA (Ley 37/1992) still applies (`HasIndirectIvaMandate`). -/
theorem foral_resident_common_irpf_carveout_but_iva :
    isIrpfContribuyente foralResident = false ∧
    ¬ HasDirectIrpfPaymentMandate spain2026Order foralResident ∧
    HasIndirectIvaMandate spain2026Order foralResident ∧
    HasBindingTaxMandate spain2026Order foralResident := by
  have hNotCommon : isIrpfContribuyente foralResident = false := rfl
  have hNoCommon : ¬ HasDirectIrpfPaymentMandate spain2026Order foralResident := by
    intro h
    have hc := h.isContribuyente
    rw [hNotCommon] at hc
    cases hc
  have ⟨hIva, hBind⟩ := universal_iva_consumer_mandate foralResident rfl (by decide) (by decide)
  exact ⟨hNotCommon, hNoCommon, hIva, hBind⟩

/-- Resident of the Canary Islands (State IRPF applies per Art. 4.3 LIRPF; IVA excluded per Art. 3.Dos.1.º.b LIVA, where IGIC applies). -/
def canariasResident : Person :=
  { isSpanishNational             := true
  , territory                     := .commonCanarias
  , daysInSpain                   := 365
  , economicCenterInSpain         := true
  , taxpayer                      := { grossWorkIncome := euros 28000, socialSecurity := euros 1800, age := 40 }
  , annualTaxableConsumptionCents := euros 10000
  , vatRateBps                    := 2100
  }

/-- **Theorem 11b (`canarias_irpf_yes_iva_no`)**:
    In the Canary Islands, State IRPF (Ley 35/2006) imposes a binding direct mandate
    (`HasIrpfFilingAndPaymentMandate`), while State IVA (Ley 37/1992) does not apply
    (Art. 3.Dos.1.º.b LIVA; IGIC applies instead). -/
theorem canarias_irpf_yes_iva_no :
    HasIrpfFilingAndPaymentMandate spain2026Order canariasResident ∧
    ¬ HasIndirectIvaMandate spain2026Order canariasResident ∧
    HasBindingTaxMandate spain2026Order canariasResident := by
  have ⟨hA, hB⟩ := single_adult_above_22k_has_mandate canariasResident
    rfl (by decide) rfl (by decide) rfl rfl rfl (by decide) (by decide)
  have hNoIva : ¬ HasIndirectIvaMandate spain2026Order canariasResident := by
    intro h
    have hz := h.inIvaZone
    cases hz
  exact ⟨hA, hNoIva, hB⟩

/-! ## Part VII: Coercive Enforcement & Criminal Sanctions (Arts. 161, 167, 191 LGT; Art. 305 CP) -/

/-- **Theorem 12 (`unpaid_tax_triggers_apremio_and_sanction`)**:
    For every strictly positive unpaid tax debt under `spain2026Order`, coercive administrative
    enforcement (*período ejecutivo*, *providencia de apremio*, *embargo* — Arts. 161 & 167 LGT)
    AND a non-trivial Art. 191 LGT proportional sanction (50%–150%) trigger; and whenever evaded
    tax exceeds `120.000 €` in a tax period, criminal tax fraud (Art. 305.1 CP: 1–5 years prison
    + 1×–6× fine) also triggers. -/
theorem unpaid_tax_triggers_apremio_and_sanction
    (unpaid : Cents) (hPos : 0 < unpaid) (conceal fraud : Bool) :
    triggersApremioAndEmbargo spain2026Order unpaid ∧
    classifyLgtArt191 unpaid conceal fraud ≠ .none ∧
    (unpaid > euros 120000 → triggersCriminalTaxFraud spain2026Order unpaid) := by
  refine ⟨⟨spain2026Order_enforcement_inForce, hPos⟩, ?_, ?_⟩
  · unfold classifyLgtArt191
    have hNe : (unpaid == 0) = false := by
      simp only [beq_eq_false_iff_ne]
      exact Nat.ne_of_gt hPos
    rw [hNe]
    simp only [Bool.false_eq_true, ↓reduceIte]
    cases fraud with
    | true => simp
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte]
      split <;> simp
  · intro hCrim
    exact ⟨spain2026Order_enforcement_inForce, hCrim⟩

/-! ## Part VIII: Master Flagship Theorem -/

/-- **Master Theorem (`spanish_tax_mandate_main_theorem`)**:
    Machine-checked formal resolution of *"Does a legal mandate exist requiring the typical
    Spanish person to pay taxes?"* grounded directly in 110 live 2026 BOE provisions (`EsLaw`)
    and exact euro-cent IRPF computation (`TaxCalc`):

    1. **BOE Corpus Integrity**: All 110 provisions across CE, CC, LGT, LIRPF, RIRPF, LIVA, and CP
       are live (`.inForce`) and all 27 statutory cross-references along the chain are sound.
    2. **Positive Existence (Concrete Median Spaniard)**: `typicalMedianSpaniard` owes exact IRPF
       (`3.085,56 €`) + IVA (`2.100,00 €`) under a coercively enforceable legal mandate.
    3. **Positive Existence (Universal Class)**: **Every** typical common-regime Spanish working
       resident (`IsTypicalSpanishWageEarner p`) has a binding IRPF filing-and-payment mandate.
    4. **Positive Existence (Universal Consumption)**: **Every** Península/Baleares consumer
       making VAT-taxable purchases (`≥ 1 €`, rate `≥ 4%`) bears a binding indirect IVA mandate.
    5. **Disproof of Citizenship-Alone Taxation**: There exists a Spanish citizen (`emigrantSpaniard`)
       with NO Spanish tax mandate (Spanish taxation is residence/territorial, not citizenship-based).
    6. **Disproof of Unconditional / Poll Taxation**: There exists a Spanish habitual resident
       (`smiResident`) with NO direct IRPF payment mandate (`0,00 €` IRPF), and a zero-capacity
       resident with NO tax mandate at all (Art. 31.1 CE economic-capacity principle).
    7. **Disproof of the "Under €22,000 = No IRPF" Myth**: `worker18400` is exempt from filing
       (Art. 96.2.a) YET still bears a `1.336,68 €` direct IRPF mandate via withholding (Art. 99).
    8. **Disproof of Sovereign-Citizen / Opt-Out Defenses**: Ignorance, unilateral opt-out, and
       private contracts cannot defeat the tax mandate (CE Art. 9.1, CC Art. 6, LGT Arts. 17.5 & 18).
    9. **Constitutional Ceilings**: No mandate exists without formal statute (*reserva de ley*,
       Arts. 31.3 & 133.1 CE), and IRPF never exceeds taxable bases (non-confiscatoriness, Art. 31.1 CE). -/
theorem spanish_tax_mandate_main_theorem :
    -- (1) BOE Corpus & cross-reference integrity
    (allMandateLocs.all EsLaw.Loc.inForce = true ∧
     mandateRefs.all EsLaw.Ref.ok = true ∧
     spain2026Order.isComplete = true) ∧
    -- (2) Concrete typical median Spanish worker bears both IRPF & IVA mandates
    (HasIrpfFilingAndPaymentMandate spain2026Order typicalMedianSpaniard ∧
     HasIndirectIvaMandate spain2026Order typicalMedianSpaniard ∧
     HasBindingTaxMandate spain2026Order typicalMedianSpaniard) ∧
    -- (3) Universal direct IRPF mandate for all typical common-regime Spanish wage earners
    (∀ p : Person, IsTypicalSpanishWageEarner p →
      HasIrpfFilingAndPaymentMandate spain2026Order p ∧ HasBindingTaxMandate spain2026Order p) ∧
    -- (4) Universal indirect IVA mandate for all Península/Baleares taxable consumers
    (∀ p : Person, ivaAppliesInTerritory p.territory = true →
      400 ≤ p.vatRateBps → euros 1 ≤ p.annualTaxableConsumptionCents →
      HasIndirectIvaMandate spain2026Order p ∧ HasBindingTaxMandate spain2026Order p) ∧
    -- (5) Boundary disproof: Spanish nationality alone is NOT sufficient
    (∃ p : Person, p.isSpanishNational = true ∧ ¬ HasBindingTaxMandate spain2026Order p) ∧
    -- (6) Boundary disproof: economic-capacity floor (SMI has €0 IRPF; zero-capacity has no mandate)
    (∃ p : Person, isHabitualResidentInSpain p = true ∧ ¬ HasDirectIrpfPaymentMandate spain2026Order p) ∧
    -- (7) Boundary disproof: filing exemption (≤ 22k) ≠ IRPF exemption (withholding still binds)
    (∃ p : Person, mustFileReturn p.taxpayer = false ∧ HasDirectIrpfPaymentMandate spain2026Order p) ∧
    -- (8) Sovereign-citizen / opt-out / ignorance defenses cannot extinguish the mandate
    (∀ p : Person, ∀ c : SubjectClaims,
      HasBindingTaxMandate spain2026Order { p with claims := c } ↔
      HasBindingTaxMandate spain2026Order p) ∧
    -- (9) Constitutional bounds: reserva de ley & universal non-confiscatoriness
    (∀ ord : LegalOrder, ∀ p : Person, ord.statutoryBasis ≠ .formalLaw →
      ¬ HasBindingTaxMandate ord p) ∧
    (∀ tp : Taxpayer, (computeIrpf tp).totalTax ≤
      (computeIrpf tp).baseGeneral + (computeIrpf tp).baseSavings) := by
  refine ⟨⟨allMandateLocs_inForce, mandateRefs_ok, spain2026Order_isComplete⟩,
          ⟨typical_median_spaniard_mandate.2.2.2.2.2.2.2.2.1,
           typical_median_spaniard_mandate.2.2.2.2.2.2.2.2.2.1,
           typical_median_spaniard_mandate.2.2.2.2.2.2.2.2.2.2⟩,
          ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro p hTyp
    have ⟨hA, _, hB⟩ := universal_typical_wage_earner_mandate p hTyp
    exact ⟨hA, hB⟩
  · intro p hZone hRate hSpend
    exact universal_iva_consumer_mandate p hZone hRate hSpend
  · exact ⟨emigrantSpaniard, rfl, spanish_nationality_alone_not_sufficient.2.2.2.2⟩
  · exact ⟨smiResident, by decide, smi_resident_no_direct_irpf_but_iva_mandate.2.2.1⟩
  · exact ⟨worker18400, below_22k_exempt_from_filing_but_owes_irpf.1,
           below_22k_exempt_from_filing_but_owes_irpf.2.2.2.2.1⟩
  · intro p c
    exact sovereign_citizen_defenses_ineffective spain2026Order p c
  · intro ord p hNoLaw
    exact no_tax_without_formal_law ord p hNoLaw
  · exact totalTax_le_taxableBases

end TaxMandate
