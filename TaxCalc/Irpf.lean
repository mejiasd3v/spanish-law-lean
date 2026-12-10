import TaxCalc.Money

/-!
# TaxCalc.Irpf — Executable Spanish IRPF Calculator (Ley 35/2006)

Faithful formalization of the **Impuesto sobre la Renta de las Personas Físicas (IRPF)**
grounded verbatim in the consolidated BOE XML of **Ley 35/2006, de 28 de noviembre**
(`BOE-A-2006-20764`, live 2026 text):

- **Art. 19** (`BOE-A-2014-12327`): Deductible work expenses (Social Security + €2,000 base
  general expense + active disabled worker supplements of €3,500 / €7,750, capped at net work
  income after prior deductions).
- **Art. 20** (`BOE-A-2024-12944`, RDL 4/2024): Work income reduction (*reducción por obtención
  de rendimientos del trabajo*) with exact 2024–2026 breakpoints (`14.852 €`, `17.673,52 €`,
  `19.747,50 €`) and taper slopes (`1.75` and `1.14`), for taxpayers with non-work income
  `≤ 6.500 €`.
- **Arts. 56–60** (`BOE-A-2014-12327`): Personal and family minimum (*mínimo personal y
  familiar*) — taxpayer (€5,550; +€1,150 if ≥65; +€1,400 if ≥75), descendants (€2,400 /
  €2,700 / €4,000 / €4,500+ and +€2,800 under age 3), ascendants (€1,150 if ≥65; +€1,400
  if ≥75), and disability (€3,000 / €6,000 / €12,000), allocated to general base first and
  savings base for any unused remainder per Art. 56.2.
- **Art. 63** (`BOE-A-2020-17339`, Ley 11/2020): State general scale (6 brackets, 9.50%–24.50%).
- **Art. 74** (`BOE-A-2010-19703`): the regional general scale is the one each Comunidad
  Autónoma approves under Ley 22/2009. Those scales are not in the corpus. The default
  `autonomousScale` is the **Art. 65** scale (`BOE-A-2014-12327`), which the statute applies
  to residents abroad (Art. 8.2, Art. 10.1). It is a stand-in, not the taxpayer's own regional
  scale; with Art. 63 it gives the combined 19%/24%/30%/37%/45%/47% schedule.
- **Arts. 66 & 76** (`BOE-A-2024-26694`, Ley 7/2024 DF 7, eff. 2025-01-01): State & autonomous
  savings scales (5 brackets each, 9.50%–15.00% -> 19%/21%/23%/27%/30% combined).
- **Art. 96** (`BOE-A-2025-1136`, repealing RDL 9/2024): Filing obligation thresholds
  (€22,000 for 1 payer or 2nd+ payers ≤ €1,500; €15,876 for 2+ payers > €1,500; €1,600
  savings; €1,000 other general / total exemption floor).

`computeIrpf` stops at the *cuota íntegra*. The 2026 DA 61.ª deduction is applied on top by
`TaxCalc.Liquidacion.computeLiquidacion`. `tools/taxcalc_ground.py` checks every figure in
this file against the cached BOE text in force for tax year 2026.

**Scope.** Individual filing (*tributación individual*) of a resident in the common territory.
Inputs are already-net amounts for non-work income. Not modelled: joint filing (Arts. 82–84),
regional scales and deductions, Arts. 51–55 base reductions, Art. 68 and Arts. 81/81 bis
deductions, Art. 61 sharing of the descendant minimum between parents, descendant and ascendant
disability minimums (Art. 60.2), the 8.000 € income tests of Arts. 58–59, the Art. 19.2.d–e
expenses and the mobility increase of Art. 19.2.f, Art. 64/75 child-support annuities,
Art. 96.3.b–d and 96.4 filing cases, foral regimes, and withholdings.

**Interpretation choices.**
- Art. 57.2 "edad superior a 65 años" is read as *65 or older at devengo* (`age ≥ 65`), the
  administrative reading; the literal text could be read as `age > 65`. Same for 75.
- Slopes (`1,75`, `1,14`, `0,2`) are applied in cents and floored before subtraction, which
  rounds each reduction up by less than one cent. The statute does not fix a rounding rule.
- `mustFileReturn` treats `savingsIncome` as subject to withholding (Art. 96.2.b) and
  `otherGeneralIncome` as income of the Art. 96.2.c kind.
-/

namespace TaxCalc

/-! ## Statutory Scales (Live 2026 BOE XML `BOE-A-2006-20764`) -/

/-- **Art. 63.1 Ley 35/2006** (*Escala general estatal*, BOE-A-2020-17339):
    - `0 – 12.450 €`: `9,50%`
    - `12.450 – 20.200 €`: `12,00%`
    - `20.200 – 35.200 €`: `15,00%`
    - `35.200 – 60.000 €`: `18,50%`
    - `60.000 – 300.000 €`: `22,50%`
    - `> 300.000 €`: `24,50%` -/
def escalaEstatalGeneral : List Bracket :=
  [ { upTo := some (euros 12450),  rateBps := 950  }
  , { upTo := some (euros 20200),  rateBps := 1200 }
  , { upTo := some (euros 35200),  rateBps := 1500 }
  , { upTo := some (euros 60000),  rateBps := 1850 }
  , { upTo := some (euros 300000), rateBps := 2250 }
  , { upTo := none,                rateBps := 2450 }
  ]

/-- **Art. 65 Ley 35/2006** (*Escala aplicable a los residentes en el extranjero*,
    BOE-A-2014-12327), 5 brackets 9.50%–22.50%. The statute applies it to residents abroad;
    this model uses it as a stand-in for the regional scale that each Comunidad Autónoma
    approves under Art. 74 (not in the corpus). Combined with `escalaEstatalGeneral` it gives
    19%, 24%, 30%, 37%, 45%, 47%. The name is kept for compatibility. -/
def escalaAutonomicaGeneral : List Bracket :=
  [ { upTo := some (euros 12450), rateBps := 950  }
  , { upTo := some (euros 20200), rateBps := 1200 }
  , { upTo := some (euros 35200), rateBps := 1500 }
  , { upTo := some (euros 60000), rateBps := 1850 }
  , { upTo := none,               rateBps := 2250 }
  ]

/-- **Art. 66.1 Ley 35/2006** (*Escala estatal del ahorro*, Ley 7/2024 DF 7,
    BOE-A-2024-26694, in force since 2025-01-01):
    - `0 – 6.000 €`: `9,50%`
    - `6.000 – 50.000 €`: `10,50%`
    - `50.000 – 200.000 €`: `11,50%`
    - `200.000 – 300.000 €`: `13,50%`
    - `> 300.000 €`: `15,00%` -/
def escalaEstatalAhorro : List Bracket :=
  [ { upTo := some (euros 6000),   rateBps := 950  }
  , { upTo := some (euros 50000),  rateBps := 1050 }
  , { upTo := some (euros 200000), rateBps := 1150 }
  , { upTo := some (euros 300000), rateBps := 1350 }
  , { upTo := none,                rateBps := 1500 }
  ]

/-- **Art. 76 Ley 35/2006** (*Escala autonómica del ahorro*, Ley 7/2024 DF 7,
    BOE-A-2024-26694, in force since 2025-01-01): identical to Art. 66.1 (combined 19%, 21%,
    23%, 27%, 30%). -/
def escalaAutonomicaAhorro : List Bracket :=
  [ { upTo := some (euros 6000),   rateBps := 950  }
  , { upTo := some (euros 50000),  rateBps := 1050 }
  , { upTo := some (euros 200000), rateBps := 1150 }
  , { upTo := some (euros 300000), rateBps := 1350 }
  , { upTo := none,                rateBps := 1500 }
  ]

/-- A certified autonomous general scale (*escala autonómica*, Art. 74 Ley 35/2006 & Ley 22/2009),
    carrying kernel-checked proofs of bracket monotonicity (`valid`) and of marginal rates
    `≤ 50.00%` (`nonConfiscatory`). With the state scale (max `24.50%`) this keeps total general
    tax below the taxable base (`totalTax_le_taxableBases`). The 50% cap is a modelling bound;
    Art. 31.1 CE does not fix a numeric limit. -/
structure RegionalScale where
  name            : String
  brackets        : List Bracket
  valid           : ValidScale brackets
  nonConfiscatory : AllRatesLe 5000 brackets

instance : Repr RegionalScale where
  reprPrec s _ := s!"RegionalScale({repr s.name})"

/-- Default regional scale: the Art. 65 scale used as a stand-in (see `escalaAutonomicaGeneral`). -/
def escalaAutonomicaReferencia : RegionalScale where
  name            := "Art. 65 (residentes en el extranjero), usada como referencia"
  brackets        := escalaAutonomicaGeneral
  valid           := by decide +kernel
  nonConfiscatory := by decide +kernel

/-! ## Taxpayer Input Model -/

/-- Taxpayer disability level under **Art. 60.3** and **Art. 19.2.f** Ley 35/2006. -/
inductive DisabilityLevel where
  /-- Less than 33% accredited disability. -/
  | none
  /-- 33% ≤ degree < 65% without third-party assistance or reduced mobility. -/
  | moderate
  /-- 33% ≤ degree < 65% with third-party assistance or reduced mobility. -/
  | moderateWithAssistance
  /-- Degree ≥ 65% (automatically includes assistance supplement per Art. 60.1). -/
  | severe
  deriving Repr, DecidableEq, Inhabited

/-- Individual Spanish IRPF taxpayer profile (individual taxation, *tributación individual*). -/
structure Taxpayer where
  grossWorkIncome    : Cents
  otherGeneralIncome : Cents           := 0
  savingsIncome      : Cents           := 0
  socialSecurity     : Cents           := 0
  age                : Nat             := 35
  numChildren        : Nat             := 0
  childrenUnder3     : Nat             := 0
  ascendantsOver65   : Nat             := 0
  ascendantsOver75   : Nat             := 0
  disabilityLevel    : DisabilityLevel := .none
  numPayers          : Nat             := 1
  secondPayerIncome  : Cents           := 0
  autonomousScale    : RegionalScale   := escalaAutonomicaReferencia
  deriving Repr

/-! ## Art. 19 — Deductible Work Expenses (*Gastos deducibles*) -/

/-- Active disabled worker supplement under **Art. 19.2.f** Ley 35/2006:
    `+3.500 €` for 33%–64%, `+7.750 €` for reduced mobility / assistance or ≥65%. -/
def activeDisabilityExpenseArt19f : DisabilityLevel → Cents
  | .none                   => 0
  | .moderate               => euros 3500
  | .moderateWithAssistance => euros 7750
  | .severe                 => euros 7750

/-- Preliminary net work income after Art. 19.2.a–e deductions (Social Security), used as the
    input to **Art. 20** per its penultimate paragraph. -/
def rendimientoNetoTrabajoPrevio (tp : Taxpayer) : Cents :=
  tp.grossWorkIncome - tp.socialSecurity

/-- Art. 19.2.f general work expense (`2.000 €` + active disability supplement), capped at
    `rendimientoNetoTrabajoPrevio tp` per Art. 19.2.f last paragraph. -/
def otherWorkExpensesArt19f (tp : Taxpayer) : Cents :=
  let raw := euros 2000 + activeDisabilityExpenseArt19f tp.disabilityLevel
  min raw (rendimientoNetoTrabajoPrevio tp)

/-- Total deductible work expenses under **Art. 19.2** Ley 35/2006 (Social Security + letter f),
    capped at `grossWorkIncome`. -/
def deductibleWorkExpenses (tp : Taxpayer) : Cents :=
  min tp.grossWorkIncome tp.socialSecurity + otherWorkExpensesArt19f tp

/-- Net work income after Art. 19 expenses, prior to the Art. 20 reduction. -/
def rendimientoNetoTrabajoPreArt20 (tp : Taxpayer) : Cents :=
  rendimientoNetoTrabajoPrevio tp - otherWorkExpensesArt19f tp

/-! ## Art. 20 — Work Income Reduction (*Reducción por obtención de rendimientos del trabajo*) -/

/-- Raw **Art. 20** Ley 35/2006 (`BOE-A-2024-12944`, RDL 4/2024) piecewise linear reduction as
    a function of `rntPrevio` (gross work income minus Art. 19.2.a–e expenses):
    - `≤ 14.852,00 €` → `7.302,00 €`
    - `14.852,00 € < x ≤ 17.673,52 €` → `7.302,00 € − 1,75 × (x − 14.852,00 €)`
    - `17.673,52 € < x < 19.747,50 €` → `2.364,34 € − 1,14 × (x − 17.673,52 €)`
    - `≥ 19.747,50 €` → `0,00 €` -/
def art20RawReduction (rntPrevio : Cents) : Cents :=
  if rntPrevio ≤ euros 14852 then
    euros 7302
  else if rntPrevio ≤ eurosCents 17673 52 then
    euros 7302 - ((rntPrevio - euros 14852) * 175) / 100
  else if rntPrevio < eurosCents 19747 50 then
    eurosCents 2364 34 - ((rntPrevio - eurosCents 17673 52) * 114) / 100
  else
    0

/-- Effective **Art. 20** work income reduction:
    - Requires non-work income (`otherGeneralIncome + savingsIncome`) `≤ 6.500 €`.
    - Capped at `rendimientoNetoTrabajoPreArt20 tp` so net work income cannot become negative
      (Art. 20 final paragraph). -/
def art20WorkReduction (tp : Taxpayer) : Cents :=
  let nonWorkIncome := tp.otherGeneralIncome + tp.savingsIncome
  if nonWorkIncome > euros 6500 then
    0
  else
    min (rendimientoNetoTrabajoPreArt20 tp) (art20RawReduction (rendimientoNetoTrabajoPrevio tp))

/-! ## Arts. 56–60 — Personal & Family Minimum (*Mínimo personal y familiar*) -/

/-- **Art. 57** Ley 35/2006 (*Mínimo del contribuyente*):
    `5.550 €` base; `+1.150 €` if age `≥ 65`; `+1.400 €` additional if age `≥ 75`.
    The statute says "superior a 65/75 años"; `≥` follows the administrative reading (age
    reached by devengo, Art. 61.3.ª). -/
def minimoContribuyente (age : Nat) : Cents :=
  euros 5550
    + (if age ≥ 65 then euros 1150 else 0)
    + (if age ≥ 75 then euros 1400 else 0)

/-- Marginal allowance for the `k`-th qualifying descendant under **Art. 58.1** Ley 35/2006. -/
def childAllowance : Nat → Cents
  | 0 => 0
  | 1 => euros 2400
  | 2 => euros 2700
  | 3 => euros 4000
  | _ => euros 4500

/-- Cumulative base descendant minimum for `n` children (**Art. 58.1**):
    1st: `2.400 €`, 2nd: `2.700 €`, 3rd: `4.000 €`, 4th+: `4.500 €` each. -/
def minimoDescendientesBase : Nat → Cents
  | 0     => 0
  | n + 1 => minimoDescendientesBase n + childAllowance (n + 1)

/-- Full **Art. 58** descendant minimum including `+2.800 €` per child under age 3
    (clamped to `numChildren` so malformed counts cannot inflate the minimum). -/
def minimoDescendientes (numChildren childrenUnder3 : Nat) : Cents :=
  minimoDescendientesBase numChildren + min childrenUnder3 numChildren * euros 2800

/-- **Art. 59** Ley 35/2006 (*Mínimo por ascendientes*):
    `1.150 €` per qualifying ascendant `≥ 65` + `1.400 €` additional per ascendant `≥ 75`. -/
def minimoAscendientes (over65 over75 : Nat) : Cents :=
  over65 * euros 1150 + min over75 over65 * euros 1400

/-- **Art. 60.1** Ley 35/2006 (*Mínimo por discapacidad del contribuyente*):
    `3.000 €` (33%–64%), `6.000 €` (33%–64% with assistance/mobility), `12.000 €` (≥65%:
    `9.000 €` base + `3.000 €` assistance). -/
def minimoDiscapacidad : DisabilityLevel → Cents
  | .none                   => 0
  | .moderate               => euros 3000
  | .moderateWithAssistance => euros 6000
  | .severe                 => euros 12000

/-- Total personal and family minimum (*mínimo personal y familiar*, **Art. 56.3**). -/
def minimoPersonalFamiliar (tp : Taxpayer) : Cents :=
  minimoContribuyente tp.age
    + minimoDescendientes tp.numChildren tp.childrenUnder3
    + minimoAscendientes tp.ascendantsOver65 tp.ascendantsOver75
    + minimoDiscapacidad tp.disabilityLevel

/-! ## Tax Quotas (*Cuota íntegra general y del ahorro*) & Filing Obligation (Art. 96) -/

/-- State and autonomous general quotas under **Art. 63** and **Art. 74**. -/
def cuotaIntegraGeneral (tp : Taxpayer) (baseGeneral minimoGeneral : Cents) : Cents × Cents :=
  ( cuotaFromScale escalaEstatalGeneral baseGeneral minimoGeneral
  , cuotaFromScale tp.autonomousScale.brackets baseGeneral minimoGeneral
  )

/-- State and autonomous savings quotas under **Art. 66** and **Art. 76**. -/
def cuotaIntegraAhorro (baseSavings minimoAhorro : Cents) : Cents × Cents :=
  ( cuotaFromScale escalaEstatalAhorro baseSavings minimoAhorro
  , cuotaFromScale escalaAutonomicaAhorro baseSavings minimoAhorro
  )

/-- Statutory gross work-income threshold for filing obligation under **Art. 96.2.a & 96.3.a**
    (`BOE-A-2025-1136`): `15.876 €` when `numPayers > 1` and `secondPayerIncome > 1.500 €`,
    otherwise `22.000 €`. -/
def workFilingThreshold (tp : Taxpayer) : Cents :=
  if tp.numPayers > 1 && tp.secondPayerIncome > euros 1500 then
    euros 15876
  else
    euros 22000

/-- Filing obligation under **Art. 96** Ley 35/2006 (`BOE-A-2025-1136`):
    - Exempt if combined gross income `≤ 1.000 €` (Art. 96.2 final paragraph).
    - Otherwise required if `grossWorkIncome > workFilingThreshold tp`, or
      `savingsIncome > 1.600 €` (Art. 96.2.b), or `otherGeneralIncome > 1.000 €` (Art. 96.2.c). -/
def mustFileReturn (tp : Taxpayer) : Bool :=
  let totalGross := tp.grossWorkIncome + tp.otherGeneralIncome + tp.savingsIncome
  if totalGross ≤ euros 1000 then
    false
  else
    tp.grossWorkIncome > workFilingThreshold tp
      || tp.savingsIncome > euros 1600
      || tp.otherGeneralIncome > euros 1000

/-! ## Full IRPF Settlement Result -/

/-- Complete itemized IRPF settlement (*cuota íntegra*) for a `Taxpayer`. -/
structure IrpfResult where
  grossTotalIncome       : Cents
  deductibleWorkExpenses : Cents
  netWorkIncomePreArt20  : Cents
  art20Reduction         : Cents
  netWorkIncome          : Cents
  baseGeneral            : Cents
  baseSavings            : Cents
  minimoPersonalFamiliar : Cents
  minimoAppliedGeneral   : Cents
  minimoAppliedSavings   : Cents
  stateGeneralTax        : Cents
  regionalGeneralTax     : Cents
  cuotaGeneralTotal      : Cents
  stateSavingsTax        : Cents
  regionalSavingsTax     : Cents
  savingsTaxTotal        : Cents
  totalTax               : Cents
  effectiveRateGrossBps  : RateBps
  effectiveRateBaseBps   : RateBps
  mustFileReturn         : Bool
  deriving Repr, DecidableEq

/-- Compute the full Spanish IRPF settlement under **Ley 35/2006** (live 2026 BOE text). -/
def computeIrpf (tp : Taxpayer) : IrpfResult :=
  let grossTotal := tp.grossWorkIncome + tp.otherGeneralIncome + tp.savingsIncome
  let dedExp     := deductibleWorkExpenses tp
  let netPre20   := rendimientoNetoTrabajoPreArt20 tp
  let red20      := art20WorkReduction tp
  let netWork    := netPre20 - red20
  let baseGen    := netWork + tp.otherGeneralIncome
  let baseSav    := tp.savingsIncome
  let mpf        := minimoPersonalFamiliar tp
  -- Art. 56.2 allocation: general base first, unused remainder to savings base
  let minGen     := min baseGen mpf
  let minSav     := min baseSav (mpf - baseGen)
  let (stGen, regGen) := cuotaIntegraGeneral tp baseGen minGen
  let (stSav, regSav) := cuotaIntegraAhorro baseSav minSav
  let genTot     := stGen + regGen
  let savTot     := stSav + regSav
  let total      := genTot + savTot
  { grossTotalIncome       := grossTotal
  , deductibleWorkExpenses := dedExp
  , netWorkIncomePreArt20  := netPre20
  , art20Reduction         := red20
  , netWorkIncome          := netWork
  , baseGeneral            := baseGen
  , baseSavings            := baseSav
  , minimoPersonalFamiliar := mpf
  , minimoAppliedGeneral   := minGen
  , minimoAppliedSavings   := minSav
  , stateGeneralTax        := stGen
  , regionalGeneralTax     := regGen
  , cuotaGeneralTotal      := genTot
  , stateSavingsTax        := stSav
  , regionalSavingsTax     := regSav
  , savingsTaxTotal        := savTot
  , totalTax               := total
  , effectiveRateGrossBps  := effectiveRateBps total grossTotal
  , effectiveRateBaseBps   := effectiveRateBps total (baseGen + baseSav)
  , mustFileReturn         := mustFileReturn tp
  }

end TaxCalc
