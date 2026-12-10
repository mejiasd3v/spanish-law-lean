import TaxCalc.Irpf
import TaxCalc.Theorems
import TaxCalc.Liquidacion

/-!
# TaxMandate.Kernel — Statutory Model of Spanish Tax Obligations

Pure Lean 4 formalization of the legal mandate to pay taxes under Spanish positive law
(*Constitución Española*, *Código Civil*, *Ley 58/2003 General Tributaria*, *Ley 35/2006
del IRPF*, *RD 439/2007 RIRPF*, *Ley 37/1992 del IVA*, and *LO 10/1995 Código Penal*).

This module defines the normative preconditions without assuming the conclusion:
- `LegalOrder`: whether each required tier of the Spanish normative hierarchy is currently
  in force (instantiated in `TaxMandate.Corpus` directly from BOE-generated `EsLaw.Loc.inForce`);
- `StatutoryBasis`: enforces the constitutional *reserva de ley* (Arts. 31.3 & 133.1 CE;
  Art. 8 LGT), distinguishing formal statutes from invalid non-statutory demands;
- `Territory`: captures Spain's real fiscal geography (common Península/Baleares, Canarias,
  Ceuta/Melilla, foral País Vasco/Navarra under CE DA 1.ª, and abroad);
- `SubjectClaims`: captures sovereign-citizen / private opt-out / ignorance-of-law claims,
  tested against CE Art. 9.1, CC Arts. 6.1–6.2, LGT Arts. 17.5 & 18, and LIVA Art. 88.Uno;
- `Person`: natural person's nationality, residence, income (`TaxCalc.Taxpayer`), withholding,
  and consumption profile;
- `HasDirectIrpfPaymentMandate`, `HasIrpfFilingAndPaymentMandate`, `HasIndirectIvaMandate`,
  and `HasBindingTaxMandate`: constructive witnesses requiring constitutional authority,
  formal statutory enactment, concrete strictly positive tax liability, coercive enforcement,
  and constitutional non-confiscatoriness (Art. 31.1 CE).

## What "mandate" means in this model

A "mandate" is a defined `Prop`, not a deontic operator: it is the conjunction of (a) Boolean
in-force flags computed from the BOE corpus, (b) statutory tests written by hand in Lean
(residence under Art. 9 LIRPF, territory, filing thresholds), and (c) a strictly positive
quota computed by `TaxCalc`. The model has no obligation/permission/prohibition operators, no
notion of violation, and no culpability. It covers only IRPF (common regime) and IVA; IRNR,
foral IRPF, IGIC, IPSI, and other taxes are outside it, so "no mandate" below always means
"no IRPF or IVA mandate in this model". The `Norm` items in `TaxMandate.Corpus` carry deontic
labels and verbatim quotes as documentation; Lean does not read their text.
-/

namespace TaxMandate

open TaxCalc

/-! ## Normative Hierarchy & Reserva de Ley -/

/-- Formal legal basis of a purported tax demand under Arts. 31.3 & 133.1 CE and Art. 8 LGT. -/
inductive StatutoryBasis where
  /-- Enacted as a formal *Ley* by the Cortes Generales (Arts. 66.2, 91, 133.1 CE) and
      published in the BOE (Art. 2.1 CC). -/
  | formalLaw
  /-- Administrative regulation or executive order lacking enabling formal statute. -/
  | administrativeActWithoutLaw
  /-- Unilateral or non-legal demand with no normative basis. -/
  | none
  deriving DecidableEq, Repr, Inhabited

/-- Constitutional *reserva de ley* check (Arts. 31.3 & 133.1 CE; Art. 8 LGT):
    only a formal statute (`formalLaw`) may establish a valid public pecuniary prestation
    or define the essential elements of a tax. -/
def satisfiesReservaDeLey : StatutoryBasis → Bool
  | .formalLaw => true
  | .administrativeActWithoutLaw => false
  | .none => false

/-- Status of each normative layer required for a valid, coercively enforceable Spanish tax
    mandate. In `TaxMandate.Corpus`, `spain2026Order` populates every field directly by
    evaluating `EsLaw.Loc.inForce` on the official 2026 BOE-generated `Sec` structures. -/
structure LegalOrder where
  /-- Constitutional supremacy & fiscal duty/power (CE Arts. 9.1, 9.3, 31.1, 31.3, 66.2, 91,
      133.1–2, 149.1.14.ª, DA 1.ª). -/
  constitutionInForce : Bool
  /-- Civil meta-rules on sources, BOE entry into force, non-excuse of ignorance, public
      order, and statutory obligations (CC Arts. 1.1, 2.1, 6.1–2, 1089, 1090). -/
  civilRulesInForce   : Bool
  /-- General Tax Act: *Ley 58/2003, General Tributaria* (Arts. 1–2, 4, 7–8, 17–21, 23,
      29, 35–36, 58, 60–62). -/
  lgtInForce          : Bool
  /-- Direct personal income tax: *Ley 35/2006 (LIRPF)* & *RD 439/2007 (RIRPF)*. -/
  irpfInForce         : Bool
  /-- Indirect consumption tax: *Ley 37/1992 (LIVA)*. -/
  ivaInForce          : Bool
  /-- Coercive enforcement & sanctions: LGT Arts. 160–161, 167 (*apremio/embargo*),
      Arts. 183, 191 (proportional fines), and CP Art. 305 (*delito fiscal*). -/
  enforcementInForce  : Bool
  /-- Formal statutory basis of the tax statutes (Arts. 31.3 & 133.1 CE; Art. 8 LGT). -/
  statutoryBasis      : StatutoryBasis := .formalLaw
  deriving DecidableEq, Repr, Inhabited

/-- All six statutory layers of the legal order are live and satisfy *reserva de ley*. -/
def LegalOrder.isComplete (ord : LegalOrder) : Bool :=
  ord.constitutionInForce &&
  ord.civilRulesInForce &&
  ord.lgtInForce &&
  ord.irpfInForce &&
  ord.ivaInForce &&
  ord.enforcementInForce &&
  satisfiesReservaDeLey ord.statutoryBasis

/-- Common foundational validity required by every tax mandate track: Constitution, Civil
    Code meta-rules, LGT general tax framework, coercive enforcement, and *reserva de ley*. -/
def LegalOrder.hasFoundation (ord : LegalOrder) : Prop :=
  ord.constitutionInForce = true ∧
  ord.civilRulesInForce = true ∧
  ord.lgtInForce = true ∧
  ord.enforcementInForce = true ∧
  satisfiesReservaDeLey ord.statutoryBasis = true

/-! ## Spanish Fiscal Geography (Art. 4 LIRPF, Art. 3 LIVA, Art. 1.1 LGT, DA 1.ª CE) -/

/-- Territorial fiscal jurisdiction relevant to Spanish State taxes. -/
inductive Territory where
  /-- Common-regime Península & Islas Baleares: State IRPF (Ley 35/2006) + State IVA (Ley 37/1992). -/
  | commonPeninsulaBaleares
  /-- Canary Islands: State IRPF (Ley 35/2006, Art. 4.3) + IGIC (excluded from IVA by Art. 3.Dos.1.º.b LIVA). -/
  | commonCanarias
  /-- Ceuta & Melilla: State IRPF (Ley 35/2006, Art. 4.3) + IPSI (excluded from IVA by Art. 3.Dos.1.º.a LIVA). -/
  | commonCeutaMelilla
  /-- Territorios Históricos del País Vasco & Comunidad Foral de Navarra: Foral IRPF under
      Concierto/Convenio (CE DA 1.ª, LGT Art. 1.1, LIRPF Art. 4.2) + State IVA (Ley 37/1992). -/
  | foralPaisVascoNavarra
  /-- Outside Spanish territory. -/
  | abroad
  deriving DecidableEq, Repr, Inhabited

/-- Whether State IVA (Ley 37/1992) applies in territory `t` (Art. 3 LIVA: Península and
    Baleares, excluding Canarias, Ceuta, and Melilla). -/
def ivaAppliesInTerritory : Territory → Bool
  | .commonPeninsulaBaleares => true
  | .foralPaisVascoNavarra   => true
  | .commonCanarias          => false
  | .commonCeutaMelilla      => false
  | .abroad                  => false

/-- Whether territory `t` belongs to common-regime Spain under Ley 35/2006 (Art. 4.1–3 LIRPF),
    excluding foral País Vasco/Navarra (Art. 4.2) and foreign territory. -/
def commonIrpfAppliesInTerritory : Territory → Bool
  | .commonPeninsulaBaleares => true
  | .commonCanarias          => true
  | .commonCeutaMelilla      => true
  | .foralPaisVascoNavarra   => false
  | .abroad                  => false

/-! ## Natural Person Profile & Anti-Opt-Out Defenses -/

/-- Defenses commonly raised to deny a tax obligation, explicitly barred by Spanish law:
    - `claimsIgnoranceOfLaw`: barred by Art. 6.1 CC (*"La ignorancia de las leyes no excusa de su cumplimiento"*);
    - `declaredUnilateralOptOut`: barred by Art. 9.1 CE, Art. 6.2 CC, Art. 17.5 & Art. 18 LGT;
    - `privateContractExcludingTax`: barred by Art. 17.5 LGT & Art. 88.Uno LIVA. -/
structure SubjectClaims where
  claimsIgnoranceOfLaw        : Bool := false
  declaredUnilateralOptOut    : Bool := false
  privateContractExcludingTax : Bool := false
  deriving DecidableEq, Repr, Inhabited

/-- Legal and economic profile of a natural person (*persona física*) evaluated under Spanish
    tax law (Ley 35/2006 IRPF, Ley 37/1992 IVA, Ley 58/2003 LGT). -/
structure Person where
  /-- Holds Spanish nationality (*nacionalidad española*). Note: NOT sufficient by itself for IRPF! -/
  isSpanishNational             : Bool := true
  /-- Fiscal territory of residence / consumption. -/
  territory                     : Territory := .commonPeninsulaBaleares
  /-- Calendar days spent in Spanish territory during the tax year (Art. 9.1.a LIRPF: `> 183`). -/
  daysInSpain                   : Nat := 365
  /-- Main center or base of economic activities/interests is in Spain (Art. 9.1.b LIRPF). -/
  economicCenterInSpain         : Bool := true
  /-- Non-separated spouse and dependent minor children reside habitually in Spain (Art. 9.1 LIRPF presumption). -/
  spouseAndMinorChildrenInSpain : Bool := false
  /-- Proof rebutting the family residence presumption of Art. 9.1 LIRPF. -/
  rebuttedFamilyPresumption     : Bool := false
  /-- Art. 8.2 LIRPF anti-tax-haven quarantine (Spanish national moving to a tax haven: current + 4 years). -/
  movedToTaxHavenWithin4Years   : Bool := false
  /-- Art. 8.1.b & Art. 10.1 LIRPF: Spanish diplomatic/consular official or civil servant posted abroad. -/
  spanishDiplomatAbroad         : Bool := false
  /-- Art. 9.2 LIRPF: foreign diplomatic/consular personnel exempt on reciprocity. -/
  foreignDiplomatReciprocal     : Bool := false
  /-- Economic and family taxpayer profile for exact Ley 35/2006 IRPF calculation (`TaxCalc`). -/
  taxpayer                      : Taxpayer
  /-- Whether wages are paid by an entity/employer obliged to withhold under Art. 99.2 LIRPF & Art. 76 RIRPF. -/
  hasEmployerWithholding        : Bool := true
  /-- Annual net taxable retail consumption (in euro cents) of non-exempt goods/services
      acquired from VAT-registered businesses in `territory` (Arts. 4, 84, 88.Uno LIVA). -/
  annualTaxableConsumptionCents : Cents := 0
  /-- Applicable IVA rate in basis points (Art. 90.Uno: `2100` = 21%; Art. 91: `1000` = 10% or `400` = 4%). -/
  vatRateBps                    : RateBps := 2100
  /-- Subject's attempted ignorance, unilateral opt-out, or private-contract defenses. -/
  claims                        : SubjectClaims := {}
  deriving Repr

/-! ## Statutory Predicates (Arts. 6, 8–9, 96–99 LIRPF; Arts. 3–4, 88, 90 LIVA; Arts. 19–20, 35–36 LGT) -/

/-- **Art. 9.1 Ley 35/2006 (LIRPF)**: Habitual residence in Spanish territory holds if ANY of:
    - (a) `daysInSpain > 183` in the calendar year;
    - (b) main center or base of economic activities or interests is in Spain;
    - (presumption) non-separated spouse & dependent minor children reside habitually in Spain
      without rebuttal. -/
def isHabitualResidentInSpain (p : Person) : Bool :=
  p.daysInSpain > 183 ||
  p.economicCenterInSpain ||
  (p.spouseAndMinorChildrenInSpain && !p.rebuttedFamilyPresumption)

/-- **Art. 4.2 & Arts. 8–9 Ley 35/2006 (LIRPF)**: Whether `p` has the statutory status of
    *contribuyente* under the common-regime IRPF statute (Ley 35/2006):
    - In País Vasco / Navarra (`foralPaisVascoNavarra`), common Ley 35/2006 defers to foral
      Concierto/Convenio IRPF laws (Art. 4.2 LIRPF, Art. 1.1 LGT, DA 1.ª CE).
    - Otherwise, `p` is a Ley 35/2006 *contribuyente* iff:
      1. Habitual resident in common-regime Spain (`Art. 8.1.a`) and not a reciprocally exempt
         foreign diplomat (`Art. 9.2`); OR
      2. Spanish national within the 4-year tax-haven quarantine (`Art. 8.2`); OR
      3. Spanish diplomatic/consular/civil official posted abroad (`Art. 8.1.b` & `Art. 10.1`). -/
def isIrpfContribuyente (p : Person) : Bool :=
  if p.territory == .foralPaisVascoNavarra then
    false
  else
    let ordinaryResident :=
      commonIrpfAppliesInTerritory p.territory &&
      isHabitualResidentInSpain p &&
      !(!p.isSpanishNational && p.foreignDiplomatReciprocal)
    let taxHavenQuarantine := p.isSpanishNational && p.movedToTaxHavenWithin4Years
    ordinaryResident || taxHavenQuarantine || p.spanishDiplomatAbroad

/-- **Art. 6.1 Ley 35/2006 & Art. 20.1 LGT**: Whether the IRPF *hecho imponible* (obtaining
    income) occurred during the calendar tax period (Art. 12 LIRPF). -/
def irpfTaxableEventOccurred (p : Person) : Bool :=
  p.taxpayer.grossWorkIncome + p.taxpayer.otherGeneralIncome + p.taxpayer.savingsIncome > 0

/-- IRPF amount due for tax year 2026, in euro cents: the *cuota íntegra* (state + autonomous,
    general + savings; Ley 35/2006 Arts. 19, 20, 56–60, 62–63, 66, 73–74, 76) minus the
    DA 61.ª work-income deduction (RDL 5/2026), as computed by `TaxCalc.computeLiquidacion`.
    Before this audit it was the cuota íntegra alone, which overstated the amount due for
    work income below 20.048,45 €. Deductions that `TaxCalc` omits (Art. 68, regional
    deductions, Arts. 81 and 81 bis) could lower it further. -/
def irpfQuotaDue (p : Person) : Cents :=
  (computeLiquidacion p.taxpayer).cuotaResultante

/-- **Arts. 96 & 97.1 Ley 35/2006**: Direct statutory obligation to file an IRPF return
    (*declaración*) and self-assess/pay (*autoliquidar e ingresar*) the resulting tax debt. -/
def irpfMustFileAndPay (p : Person) : Bool :=
  isIrpfContribuyente p && mustFileReturn p.taxpayer

/-- **Art. 99 Ley 35/2006, Arts. 74–76 RIRPF, Arts. 23 & 35.2.h LGT**: Obligation to bear
    mandatory employer withholding (*retenciones a cuenta*) on wages whenever a positive
    IRPF quota accrues — binding even when the worker is exempt from filing under Art. 96.2.a! -/
def irpfMustBearWithholding (p : Person) : Bool :=
  isIrpfContribuyente p &&
  p.taxpayer.grossWorkIncome > 0 &&
  p.hasEmployerWithholding &&
  irpfQuotaDue p > 0

/-- **Arts. 3, 4, 84, 88.Uno, 90–91 Ley 37/1992 (LIVA)**: VAT amount legally passed on
    (*repercutido*) by suppliers that the consumer is statutorily obliged to bear (*soportar*)
    under Art. 88.Uno LIVA and Art. 35.2.g LGT. -/
def ivaQuotaToBear (p : Person) : Cents :=
  if ivaAppliesInTerritory p.territory then
    applyRate p.annualTaxableConsumptionCents p.vatRateBps
  else
    0

/-- Whether `p` bears a strictly positive statutory IVA obligation under Art. 88.Uno LIVA
    and Art. 35.2.g LGT. -/
def mustBearIva (p : Person) : Bool :=
  ivaAppliesInTerritory p.territory && ivaQuotaToBear p > 0

/-! ## Coercive Enforcement & Sanctions (Arts. 160–161, 167, 183, 191 LGT; Art. 305 CP) -/

/-- Statutory severity band of an administrative tax infringement under **Art. 191 LGT**
    (failing to pay tax debt resulting from a self-assessment). -/
inductive LgtSanctionBand where
  /-- No unpaid tax debt -> no Art. 191 infringement. -/
  | none
  /-- Art. 191.2 LGT: *infracción leve* (`≤ 3.000 €` or no concealment) -> 50% proportional fine. -/
  | leve50Pct
  /-- Art. 191.3 LGT: *infracción grave* (`> 3.000 €` with concealment) -> 50%–100% proportional fine. -/
  | grave50To100Pct
  /-- Art. 191.4 LGT: *infracción muy grave* (fraudulent means) -> 100%–150% proportional fine. -/
  | muyGrave100To150Pct
  deriving DecidableEq, Repr, Inhabited

/-- Severity band that Art. 191 LGT would assign to an unpaid self-assessed quota, by amount,
    concealment, and fraud only. Not modeled: the Art. 191.1 exceptions (regularization under
    Art. 27 LGT, Art. 161.1.b LGT), the culpability requirement of Art. 183.1 LGT, the
    Art. 179.2 exclusions, and the cases that are never `leve` (false invoices, unpaid
    withholdings, Art. 191.2–3 letters a–c). So `≠ .none` does not mean a sanction is due. -/
def classifyLgtArt191 (unpaidCents : Cents) (withConcealment withFraud : Bool) : LgtSanctionBand :=
  if unpaidCents == 0 then
    .none
  else if withFraud then
    .muyGrave100To150Pct
  else if unpaidCents > euros 3000 && withConcealment then
    .grave50To100Pct
  else
    .leve50Pct

/-- **Arts. 160.2.b, 161.1 & 161.3–4, 167.1–2 & 167.4 LGT**: Administrative enforcement
    (*período ejecutivo*, surcharges, *providencia de apremio* with the force of a judicial
    judgment, and asset seizure *embargo*) triggers whenever `ord.enforcementInForce = true`
    and a strictly positive tax debt remains unpaid past the voluntary deadline. -/
def triggersApremioAndEmbargo (ord : LegalOrder) (unpaidCents : Cents) : Prop :=
  ord.enforcementInForce = true ∧ unpaidCents > 0

/-- **Art. 305.1 Código Penal (LO 10/1995)**: amount threshold of criminal tax fraud
    (*delito contra la Hacienda Pública*: 1–5 years imprisonment + fine of 1×–6×): the
    defrauded quota per tax and period exceeds **120.000,00 €**. Only the amount is modeled.
    The offence also needs *defraudación* (deceit or concealment, not mere non-payment of a
    declared debt) and lapses on regularization under Art. 305.4 CP; callers must pass a
    defrauded amount, not an unpaid one. -/
def triggersCriminalTaxFraud (ord : LegalOrder) (defraudedCents : Cents) : Prop :=
  ord.enforcementInForce = true ∧ defraudedCents > euros 120000

/-! ## Formal Definition of a Binding Legal Mandate to Pay Taxes -/

/-- **Track A (`HasIrpfFilingAndPaymentMandate`)**: Direct statutory obligation under
    CE Art. 31.1 & 133.1, LGT Arts. 19–20 & 36, and LIRPF Arts. 6, 8–9, 63, 74, 96, 97.1
    to file an IRPF return and pay a strictly positive, non-confiscatory IRPF quota,
    backed by coercive enforcement (LGT Arts. 161, 167, 191). -/
structure HasIrpfFilingAndPaymentMandate (ord : LegalOrder) (p : Person) : Prop where
  foundation      : ord.hasFoundation
  irpfLive        : ord.irpfInForce = true
  isContribuyente : isIrpfContribuyente p = true
  hechoImponible  : irpfTaxableEventOccurred p = true
  positiveQuota   : irpfQuotaDue p > 0
  mustFilePay     : irpfMustFileAndPay p = true
  nonConfiscatory : irpfQuotaDue p ≤ (computeIrpf p.taxpayer).baseGeneral + (computeIrpf p.taxpayer).baseSavings
  enforceable     : triggersApremioAndEmbargo ord (irpfQuotaDue p)

/-- **Track B (`HasDirectIrpfPaymentMandate`)**: Direct IRPF pecuniary tax mandate — holds
    whenever a Ley 35/2006 *contribuyente* accrues a strictly positive, non-confiscatory
    IRPF quota collected either by direct self-assessment & payment (Art. 96–97 LIRPF) OR
    by mandatory source withholding (Art. 99 LIRPF, Arts. 74–76 RIRPF, Arts. 23 & 35.2.h LGT). -/
structure HasDirectIrpfPaymentMandate (ord : LegalOrder) (p : Person) : Prop where
  foundation      : ord.hasFoundation
  irpfLive        : ord.irpfInForce = true
  isContribuyente : isIrpfContribuyente p = true
  hechoImponible  : irpfTaxableEventOccurred p = true
  positiveQuota   : irpfQuotaDue p > 0
  collectionDuty  : irpfMustFileAndPay p = true ∨ irpfMustBearWithholding p = true
  nonConfiscatory : irpfQuotaDue p ≤ (computeIrpf p.taxpayer).baseGeneral + (computeIrpf p.taxpayer).baseSavings
  enforceable     : triggersApremioAndEmbargo ord (irpfQuotaDue p)

/-- **Arts. 84.Uno.1.º, 88.Uno, 88.Seis LIVA & Arts. 35.2.g, 161, 167, 191 LGT**:
    Indirect VAT enforcement combines two statutory mechanisms:
    1. Mandatory pass-on (*repercusión*) that the consumer is legally obliged to bear
       regardless of private stipulations (Art. 88.Uno LIVA), with disputes classified as
       tax-nature claims in *vía económico-administrativa* (Art. 88.Seis LIVA); and
    2. Coercive AEAT collection (*apremio*, *embargo*, Art. 191 fines) compelling the
       supplier (*sujeto pasivo*, Art. 84.Uno.1.º LIVA) to charge and remit the quota. -/
def enforcesIvaRepercusion (ord : LegalOrder) (ivaCents : Cents) : Prop :=
  ord.ivaInForce = true ∧ ord.enforcementInForce = true ∧ ivaCents > 0

/-- **Track C (`HasIndirectIvaMandate`)**: Statutory indirect-tax mandate under CE Art. 31.1,
    LGT Art. 35.2.g, and LIVA Arts. 3, 4, 84, 88.Uno, 88.Seis, 90–91 requiring the consumer in
    Península/Baleares to bear (*soportar*) VAT legally passed on by suppliers. -/
structure HasIndirectIvaMandate (ord : LegalOrder) (p : Person) : Prop where
  foundation  : ord.hasFoundation
  ivaLive     : ord.ivaInForce = true
  inIvaZone   : ivaAppliesInTerritory p.territory = true
  positiveIva : ivaQuotaToBear p > 0
  enforceable : enforcesIvaRepercusion ord (ivaQuotaToBear p)

/-- **Binding Legal Mandate to Pay Taxes (`HasBindingTaxMandate`)**:
    A constructive witness that legal order `ord` imposes a valid, coercively enforceable,
    statutorily enacted legal mandate requiring person `p` to pay (or statutorily bear)
    a strictly positive Spanish tax (either direct IRPF or indirect IVA). -/
inductive HasBindingTaxMandate (ord : LegalOrder) (p : Person) : Prop where
  | directIrpf (h : HasDirectIrpfPaymentMandate ord p) : HasBindingTaxMandate ord p
  | indirectIva (h : HasIndirectIvaMandate ord p) : HasBindingTaxMandate ord p

/-- Every Art. 96–97 IRPF filing-and-payment mandate is a fortiori a direct IRPF payment mandate. -/
theorem HasIrpfFilingAndPaymentMandate.toDirect
    {ord : LegalOrder} {p : Person}
    (h : HasIrpfFilingAndPaymentMandate ord p) :
    HasDirectIrpfPaymentMandate ord p :=
  { foundation      := h.foundation
  , irpfLive        := h.irpfLive
  , isContribuyente := h.isContribuyente
  , hechoImponible  := h.hechoImponible
  , positiveQuota   := h.positiveQuota
  , collectionDuty  := Or.inl h.mustFilePay
  , nonConfiscatory := h.nonConfiscatory
  , enforceable     := h.enforceable
  }

/-- Every direct IRPF payment mandate establishes a binding tax mandate. -/
theorem HasDirectIrpfPaymentMandate.toBinding
    {ord : LegalOrder} {p : Person}
    (h : HasDirectIrpfPaymentMandate ord p) :
    HasBindingTaxMandate ord p :=
  .directIrpf h

/-- Every indirect IVA mandate establishes a binding tax mandate. -/
theorem HasIndirectIvaMandate.toBinding
    {ord : LegalOrder} {p : Person}
    (h : HasIndirectIvaMandate ord p) :
    HasBindingTaxMandate ord p :=
  .indirectIva h

end TaxMandate
