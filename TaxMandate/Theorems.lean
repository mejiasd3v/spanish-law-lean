import TaxMandate.Kernel
import TaxMandate.Corpus

/-!
# TaxMandate.Theorems — Formal Proof & Boundary Analysis of Spain's Legal Tax Mandate

Machine-checked Lean 4 theorems formally answering:
**"Does a binding legal mandate exist requiring the typical Spanish person to pay taxes?"**

All proofs are checked directly by Lean 4's kernel in pure Lean 4 core with no custom axioms
(`tools/audit.sh`). Read every result through the model in `TaxMandate.Kernel` ("What
'mandate' means in this model"): a mandate is a defined predicate over in-force flags,
hand-written statutory tests, and a `TaxCalc` quota, limited to IRPF and IVA.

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
7. `smi_resident_no_direct_irpf_but_iva_mandate` & `zero_income_zero_consumption_no_mandate`: Proves the
   Art. 31.1 CE economic-capacity floor — the 2024–2026 SMI worker (`€15,876` gross) has **€0.00
   IRPF** and no direct IRPF payment mandate (yet still bears IVA on retail consumption!).
8. `below_22k_exempt_from_filing_but_owes_irpf`: Formally disproves the pervasive myth *"under
   €22,000 you don't pay IRPF"* — `taperWorker18400` (`€18,400` gross, 1 payer) is exempt from
   filing under Art. 96.2.a (`mustFileReturn = false`) YET still bears a **1.006,99 €** IRPF
   mandate via mandatory source withholding (Art. 99 LIRPF, LGT Arts. 23 & 35.2.h).
9. `mandate_independent_of_subject_claims` (formerly `sovereign_citizen_defenses_ineffective`):
   the model's mandate does not depend on claimed ignorance of law, unilateral opt-out, or
   private contracts excluding tax. True by construction (no predicate reads `Person.claims`);
   it records the modeling decision based on CC Art. 6.1, LGT Arts. 17.5 & 18, LIVA Art. 88.Uno.
10. `no_tax_without_formal_law` & `no_mandate_without_statutory_chain`: the *reserva de ley*
    boundary (Arts. 31.3 & 133.1 CE; Art. 8 LGT) and the dependency on the statutory chain.
    Both follow directly from the definition of `LegalOrder.hasFoundation`.
11. `foral_resident_common_irpf_carveout_but_iva` & `canarias_irpf_yes_iva_no`: Proves Spain's
    exact territorial carve-outs (País Vasco/Navarra foral IRPF under DA 1.ª CE / Art. 4.2 LIRPF;
    Canarias/Ceuta/Melilla exclusion from IVA under Art. 3.Dos LIVA).
12. `spanish_tax_mandate_main_theorem`: Flagship theorem uniting the BOE-verified existence proof
    with all sharp constitutional and statutory boundaries.
-/

namespace TaxMandate

open TaxCalc
open TaxMandate.Corpus

/-! ## Part I: Universal Existence Theorems for the Typical Spanish Wage Earner

Uses `TaxCalc.universal_positive_irpf_above_minimo` (proved in `TaxCalc/Theorems.lean` via
`TaxCalc.applyScaleFrom_lower_bound`) to guarantee strictly positive State general IRPF quota
whenever `baseGeneral ≥ minimoPersonalFamiliar + 1,00 €`, independent of regional scale. -/

/-- General legal & economic characterization of a **typical Spanish working resident** in
    common-regime Spain (governed directly by Ley 35/2006). Note that the last clause is the
    condition under which `TaxCalc` yields a positive quota, so "typical" here includes
    "has a general base above the personal and family minimum"; a witness is
    `isTypicalSpanishWageEarner_typicalMedianSpaniard`:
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
  -- Wages above 22.000 € are outside the DA 61.ª population (< 20.048,45 €), so the amount due
  -- after DA 61.ª equals the cuota íntegra and is strictly positive.
  have hPos : 0 < irpfQuotaDue p :=
    universal_positive_cuotaResultante_above_minimo p.taxpayer hAboveMin
      (Or.inl (by dsimp only [Cents, euros, eurosCents] at *; omega))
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
    cuotaResultante_le_taxableBases p.taxpayer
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

/-- The `euros 22000` in `IsTypicalSpanishWageEarner` is the Art. 96.2.a limit and the largest
    value of `TaxCalc.workFilingThreshold`, so every typical wage earner is above the filing
    threshold that `TaxCalc` applies to them (one payer or several). -/
theorem IsTypicalSpanishWageEarner.above_workFilingThreshold {p : Person}
    (h : IsTypicalSpanishWageEarner p) :
    p.taxpayer.grossWorkIncome > workFilingThreshold p.taxpayer := by
  have h22 := h.2.2.2.1
  unfold workFilingThreshold
  split <;> (dsimp only [Cents, euros] at *; omega)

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
    Constructive, kernel-verified proof that `typicalMedianSpaniard` bears **BOTH** (the
    autonomous half uses `TaxCalc`'s reference regional scale, which copies the State scale;
    actual regional scales differ by Autonomous Community, so the 3.085,56 € figure is exact
    only for that reference scale; the INE wage and median age inputs were not verified):
    1. A direct IRPF filing-and-payment mandate with exact *cuota íntegra* **`3.085,56 €`**
       (equal to the 2026 amount due: 23.350 € is above the DA 61.ª range)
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

/-- Non-vacuity of `IsTypicalSpanishWageEarner`: the median profile satisfies it, so
    `universal_typical_wage_earner_mandate` is not vacuously true. -/
theorem isTypicalSpanishWageEarner_typicalMedianSpaniard :
    IsTypicalSpanishWageEarner typicalMedianSpaniard :=
  ⟨rfl, by decide, Or.inl rfl, by decide, by decide +kernel⟩

/-! ## Part IV: Universal Indirect-Tax Mandate (IVA — Art. 88.Uno LIVA & Art. 35.2.g LGT) -/

/-- **Theorem 5 (`universal_iva_consumer_mandate`)**:
    For **EVERY** person whose `territory` is in the IVA zone (Península/Baleares, common or
    foral) with `annualTaxableConsumptionCents ≥ 1,00 €` and `vatRateBps ≥ 400` (any rate from
    4%, not only the legal 4%/10%/21% of Arts. 90–91 LIVA), the model's indirect IVA mandate
    holds, regardless of income. The proof is arithmetic positivity of
    `consumption × rate`; the legal content is the encoding of Art. 88.Uno LIVA (the recipient
    must bear VAT that the supplier charges). -/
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
    €100,000/year abroad who is **NOT** an IRPF *contribuyente* (Arts. 8–9 LIRPF) and bears no
    IRPF or IVA mandate in this model. (IRNR on Spanish-source income and other taxes are not
    modeled, so this is not a claim that such a person can owe no Spanish tax at all.) -/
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
  have hZero : irpfQuotaDue smiResident = 0 := by decide +kernel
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
    - YET the 2026 IRPF amount due computed by `TaxCalc` (reference regional scale) is
      **`1.006,99 € > 0`** (cuota íntegra `1.336,68 €` minus the DA 61.ª deduction
      `329,69 €`), so `HasDirectIrpfPaymentMandate` STILL holds via the model's
      withholding track (Art. 99 LIRPF, Arts. 74–76 RIRPF, LGT Arts. 23 & 35.2.h).
    The model does not compute the RIRPF withholding amount or later deductions; it treats a
    positive cuota íntegra plus a withholding employer as a duty to bear withholding. -/
theorem below_22k_exempt_from_filing_but_owes_irpf :
    mustFileReturn worker18400.taxpayer = false ∧
    ¬ HasIrpfFilingAndPaymentMandate spain2026Order worker18400 ∧
    irpfQuotaDue worker18400 = eurosCents 1006 99 ∧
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
  have hQuota : irpfQuotaDue worker18400 = eurosCents 1006 99 := by decide +kernel
  have hWith : irpfMustBearWithholding worker18400 = true := by decide +kernel
  have hPos : 0 < irpfQuotaDue worker18400 := by rw [hQuota]; decide
  have hTrackB : HasDirectIrpfPaymentMandate spain2026Order worker18400 :=
    { foundation      := spain2026Order_hasFoundation
    , irpfLive        := spain2026Order_irpf_inForce
    , isContribuyente := by decide
    , hechoImponible  := by decide
    , positiveQuota   := hPos
    , collectionDuty  := Or.inr hWith
    , nonConfiscatory := cuotaResultante_le_taxableBases worker18400.taxpayer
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
    irpfQuotaDue w2 = eurosCents 1006 99 ∧
    HasIrpfFilingAndPaymentMandate spain2026Order w2 := by
  intro w2
  have hFile : mustFileReturn w2.taxpayer = true := by decide +kernel
  have hQuota : irpfQuotaDue w2 = eurosCents 1006 99 := by decide +kernel
  have hPos : 0 < irpfQuotaDue w2 := by rw [hQuota]; decide
  refine ⟨hFile, hQuota, ?_⟩
  exact
    { foundation      := spain2026Order_hasFoundation
    , irpfLive        := spain2026Order_irpf_inForce
    , isContribuyente := by decide
    , hechoImponible  := by decide
    , positiveQuota   := hPos
    , mustFilePay     := by unfold irpfMustFileAndPay; simp [hFile]; decide
    , nonConfiscatory := cuotaResultante_le_taxableBases w2.taxpayer
    , enforceable     := ⟨spain2026Order_enforcement_inForce, hPos⟩
    }

/-- **Theorem 9 (`mandate_independent_of_subject_claims`)**:
    For **EVERY** `ord : LegalOrder`, `p : Person`, and `c : SubjectClaims`, replacing `p.claims`
    does not change whether the model's binding tax mandate holds.
    True by construction: no predicate in `TaxMandate.Kernel` reads `Person.claims`. The theorem
    records a modeling decision based on CE Art. 9.1, CC Arts. 6.1–6.2, LGT Arts. 17.5 & 18,
    and LIVA Art. 88.Uno; it does not derive those rules from the corpus. -/
theorem mandate_independent_of_subject_claims (ord : LegalOrder) (p : Person) (c : SubjectClaims) :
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
  (mandate_independent_of_subject_claims spain2026Order typicalMedianSpaniard _).2
    typical_median_spaniard_mandate.2.2.2.2.2.2.2.2.2.2

/-- Deprecated name of `mandate_independent_of_subject_claims`: the old name claimed a legal
    disproof, but the result holds by construction of the model. -/
@[deprecated mandate_independent_of_subject_claims (since := "2026-12-10")]
theorem sovereign_citizen_defenses_ineffective (ord : LegalOrder) (p : Person) (c : SubjectClaims) :
    HasBindingTaxMandate ord { p with claims := c } ↔ HasBindingTaxMandate ord p :=
  mandate_independent_of_subject_claims ord p c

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

/-- **Theorem 12 (`unpaid_quota_meets_enforcement_thresholds`)**:
    For every strictly positive amount under `spain2026Order`: the model's apremio predicate
    holds (enforcement provisions in force and amount `> 0`), `classifyLgtArt191` assigns a
    non-`none` severity band, and amounts above `120.000 €` meet the Art. 305.1 CP amount
    threshold. These are amount thresholds only. The theorem does NOT show that a sanction or a
    crime follows from non-payment: Art. 191.1 LGT excludes regularization under Art. 27 LGT and
    Art. 161.1.b LGT, Art. 183.1 LGT requires dolo or culpa, and Art. 305.1 CP requires
    *defraudación*, not mere non-payment. -/
theorem unpaid_quota_meets_enforcement_thresholds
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

/-- Deprecated name of `unpaid_quota_meets_enforcement_thresholds`: the old name said that
    every unpaid debt "triggers" a sanction, which Arts. 191.1 and 183.1 LGT contradict. -/
@[deprecated unpaid_quota_meets_enforcement_thresholds (since := "2026-12-10")]
theorem unpaid_tax_triggers_apremio_and_sanction
    (unpaid : Cents) (hPos : 0 < unpaid) (conceal fraud : Bool) :
    triggersApremioAndEmbargo spain2026Order unpaid ∧
    classifyLgtArt191 unpaid conceal fraud ≠ .none ∧
    (unpaid > euros 120000 → triggersCriminalTaxFraud spain2026Order unpaid) :=
  unpaid_quota_meets_enforcement_thresholds unpaid hPos conceal fraud

/-! ## Part VIII: Master Flagship Theorem -/

/-- **Master Theorem (`spanish_tax_mandate_main_theorem`)**:
    Machine-checked formal resolution of *"Does a legal mandate exist requiring the typical
    Spanish person to pay taxes?"* grounded directly in 110 live 2026 BOE provisions (`EsLaw`)
    and exact euro-cent IRPF computation (`TaxCalc`):

    1. **BOE Corpus Integrity**: All 110 provisions across CE, CC, LGT, LIRPF, RIRPF, LIVA, and CP
       are live (`.inForce`), and both ends of all 27 author-asserted links along the chain
       exist and are in force (`Ref.ok`; the links are not parsed citations).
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
       (Art. 96.2.a) YET still bears a `1.006,99 €` direct IRPF mandate via withholding (Art. 99).
    8. **Opt-Out Claims Are Irrelevant in the Model**: ignorance, unilateral opt-out, and private
       contracts do not change the model's mandate (by construction; CE Art. 9.1, CC Art. 6,
       LGT Arts. 17.5 & 18).
    9. **Constitutional Ceilings**: No mandate exists without formal statute (*reserva de ley*,
       Arts. 31.3 & 133.1 CE; by definition of `hasFoundation`), and computed IRPF never exceeds
       the taxable bases (a weak, necessary-only reading of non-confiscatoriness, Art. 31.1 CE).
    The universal clauses (3) and (4) are non-vacuous: (2) and `smiResident` instantiate them. -/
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
    exact mandate_independent_of_subject_claims spain2026Order p c
  · intro ord p hNoLaw
    exact no_tax_without_formal_law ord p hNoLaw
  · exact totalTax_le_taxableBases

end TaxMandate
