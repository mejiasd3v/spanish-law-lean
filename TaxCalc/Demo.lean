import TaxCalc.Irpf
import TaxCalc.Theorems
import TaxCalc.Liquidacion

/-!
# TaxCalc.Demo — Interactive Scenarios & CLI for Verified Spanish IRPF (Ley 35/2006)

Demonstrates 5 realistic Spanish taxpayer profiles under the live 2026 BOE text of
**Ley 35/2006** and exposes an executable CLI (`main`) supporting both the built-in worked
scenarios and custom `--salary`, `--savings`, `--children`, `--age`, `--ss`, `--other`,
`--under3`, `--asc65`, `--asc75`, `--disability`, `--payers`, and `--second-payer` flags.
`--json` prints one machine-readable JSON object (all amounts in cents, rates in basis points);
`tools/taxcalc_golden.py` uses it to build the Go conformance vectors.
-/

namespace TaxCalc

/-! ## Pretty-Printed Tax Report -/

def formatReport (label : String) (tp : Taxpayer) : String :=
  let l := computeLiquidacion tp
  let r := l.integra
  let lines : List String :=
    [ s!"=== {label} ==="
    , s!"  Gross Work Income      : {formatEuros tp.grossWorkIncome}"
    , s!"  Other General Income   : {formatEuros tp.otherGeneralIncome}"
    , s!"  Savings Income         : {formatEuros tp.savingsIncome}"
    , s!"  Social Security        : {formatEuros tp.socialSecurity}"
    , s!"  Art. 19 Deductible Exp : {formatEuros r.deductibleWorkExpenses}"
    , s!"  Art. 20 Work Reduction : {formatEuros r.art20Reduction}"
    , s!"  Base Liquidable General: {formatEuros r.baseGeneral}"
    , s!"  Base Liquidable Ahorro : {formatEuros r.baseSavings}"
    , s!"  Mínimo Personal/Fam.   : {formatEuros r.minimoPersonalFamiliar} (gen: {formatEuros r.minimoAppliedGeneral}, sav: {formatEuros r.minimoAppliedSavings})"
    , s!"  Cuota General Estatal  : {formatEuros r.stateGeneralTax}"
    , s!"  Cuota General Auton.   : {formatEuros r.regionalGeneralTax}"
    , s!"  Cuota Ahorro (Est+Aut) : {formatEuros r.savingsTaxTotal} ({formatEuros r.stateSavingsTax} + {formatEuros r.regionalSavingsTax})"
    , s!"  TOTAL CUOTA ÍNTEGRA    : {formatEuros r.totalTax}"
    , s!"  DA 61.ª Deduction 2026 : {formatEuros l.da61Deduction} (amount: {formatEuros l.da61Amount}, limit: {formatEuros l.da61Limit})"
    , s!"  CUOTA TRAS DA 61.ª     : {formatEuros l.cuotaResultante}"
    , s!"  Effective Rate (Gross) : {formatRateBps r.effectiveRateGrossBps}"
    , s!"  Effective Rate (Bases) : {formatRateBps r.effectiveRateBaseBps}"
    , s!"  Must File Return (A96) : {if r.mustFileReturn then "YES" else "NO"}"
    ]
  String.intercalate "\n" lines

/-! ## Machine-Readable Output (`--json`) -/

def jsonBool (b : Bool) : String := if b then "true" else "false"

def disabilityCode : DisabilityLevel → String
  | .none                   => "none"
  | .moderate               => "moderate"
  | .moderateWithAssistance => "assistance"
  | .severe                 => "severe"

def parseDisability? : String → Option DisabilityLevel
  | "none"       => some .none
  | "moderate"   => some .moderate
  | "assistance" => some .moderateWithAssistance
  | "severe"     => some .severe
  | _            => none

/-- One flat JSON object: inputs as given, every `IrpfResult` field, and the DA 61.ª layer. -/
def formatJson (tp : Taxpayer) : String :=
  let l := computeLiquidacion tp
  let r := l.integra
  let nat (k : String) (v : Nat) : String := s!"\"{k}\":{v}"
  let fields : List String :=
    [ nat "grossWorkCents" tp.grossWorkIncome
    , nat "otherGeneralCents" tp.otherGeneralIncome
    , nat "savingsCents" tp.savingsIncome
    , nat "socialSecurityCents" tp.socialSecurity
    , nat "age" tp.age
    , nat "children" tp.numChildren
    , nat "under3" tp.childrenUnder3
    , nat "asc65" tp.ascendantsOver65
    , nat "asc75" tp.ascendantsOver75
    , s!"\"disability\":\"{disabilityCode tp.disabilityLevel}\""
    , nat "payers" tp.numPayers
    , nat "secondPayerCents" tp.secondPayerIncome
    , nat "grossTotalCents" r.grossTotalIncome
    , nat "art19ExpensesCents" r.deductibleWorkExpenses
    , nat "netWorkPreArt20Cents" r.netWorkIncomePreArt20
    , nat "art20ReductionCents" r.art20Reduction
    , nat "netWorkCents" r.netWorkIncome
    , nat "baseGeneralCents" r.baseGeneral
    , nat "baseSavingsCents" r.baseSavings
    , nat "minimoTotalCents" r.minimoPersonalFamiliar
    , nat "minimoGeneralCents" r.minimoAppliedGeneral
    , nat "minimoSavingsCents" r.minimoAppliedSavings
    , nat "stateGeneralTaxCents" r.stateGeneralTax
    , nat "regionalGeneralTaxCents" r.regionalGeneralTax
    , nat "stateSavingsTaxCents" r.stateSavingsTax
    , nat "regionalSavingsTaxCents" r.regionalSavingsTax
    , nat "totalTaxCents" r.totalTax
    , nat "effectiveRateGrossBps" r.effectiveRateGrossBps
    , nat "effectiveRateBasesBps" r.effectiveRateBaseBps
    , s!"\"mustFile\":{jsonBool r.mustFileReturn}"
    , nat "da61AmountCents" l.da61Amount
    , nat "da61LimitCents" l.da61Limit
    , nat "da61DeductionCents" l.da61Deduction
    , nat "cuotaResultanteCents" l.cuotaResultante
    , nat "effectiveRateResultanteBps" l.effectiveRateGrossBps
    ]
  "{" ++ String.intercalate "," fields ++ "}"

/-! ## 5 Realistic Spanish Taxpayer Scenarios (Live 2026 BOE Ley 35/2006) -/

/-- Scenario 1: SMI reference worker (`15.876 €` gross, `1.024 €` SS) — exact €0 IRPF. -/
def scenario1_smi : Taxpayer := smiWorker

/-- Scenario 2: Art. 20 taper-zone worker (`18.400 €` gross, `1.000 €` SS) — marginal rate spike. -/
def scenario2_taper : Taxpayer := taperWorker18400

/-- Scenario 3: Single worker earning `35.000 €` gross (`2.258 €` SS). -/
def scenario3_single35k : Taxpayer :=
  { grossWorkIncome := euros 35000
  , socialSecurity  := euros 2258
  }

/-- Scenario 4: Parent earning `60.000 €` gross (`3.600 €` SS) with 2 children (1 under age 3)
    and `10.000 €` capital gains / savings income. -/
def scenario4_family60k : Taxpayer :=
  { grossWorkIncome := euros 60000
  , savingsIncome   := euros 10000
  , socialSecurity  := euros 3600
  , numChildren     := 2
  , childrenUnder3  := 1
  }

/-- Scenario 5: High earner (`350.000 €` gross, `3.800 €` SS capped base) + `80.000 €` capital
    gains (hitting 47% top general bracket and 23% savings bracket). -/
def scenario5_highEarner350k : Taxpayer :=
  { grossWorkIncome := euros 350000
  , savingsIncome   := euros 80000
  , socialSecurity  := euros 3800
  }

def taperSpikeSummary : String :=
  let r1 := computeIrpf taperWorker18400
  let r2 := computeIrpf taperWorker18500
  let l1 := computeLiquidacion taperWorker18400
  let l2 := computeLiquidacion taperWorker18500
  let delta := r2.totalTax - r1.totalTax
  let marginalBps := effectiveRateBps delta (euros 100)
  String.intercalate "\n"
    [ "=== Art. 20 Taper Marginal-Rate Spike (Salto del Tipo Marginal) ==="
    , s!"  Worker A (18.400 € gross, 1.000 € SS): Base = {formatEuros r1.baseGeneral}, Tax = {formatEuros r1.totalTax}"
    , s!"  Worker B (18.500 € gross, 1.000 € SS): Base = {formatEuros r2.baseGeneral}, Tax = {formatEuros r2.totalTax}"
    , s!"  Extra +100,00 € gross salary -> +{formatEuros delta} IRPF = {formatRateBps marginalBps} effective marginal rate!"
    , "  (Statutory bracket rate on 12.450 € to 20.200 € is 24,00%; top statutory rate >300k € is 47,00%.)"
    , s!"  2026, after DA 61.ª: {formatEuros l1.cuotaResultante} -> {formatEuros l2.cuotaResultante} = +{formatEuros (l2.cuotaResultante - l1.cuotaResultante)} per +100,00 € gross."
    ]

def allDemoReports : String :=
  String.intercalate "\n\n"
    [ formatReport "1. SMI Reference Worker (15.876 € gross, 1.024 € SS)" scenario1_smi
    , formatReport "2. Art. 20 Taper-Zone Worker (18.400 € gross, 1.000 € SS)" scenario2_taper
    , taperSpikeSummary
    , formatReport "3. Single Worker (35.000 € gross, 2.258 € SS)" scenario3_single35k
    , formatReport "4. Parent + 2 Kids (1 < 3y) + 10k Savings (60.000 € gross)" scenario4_family60k
    , formatReport "5. High Earner + 80k Capital Gains (350.000 € gross)" scenario5_highEarner350k
    ]

#eval IO.println allDemoReports

/-! ## CLI Argument Parser -/

structure CliConfig where
  showDemo         : Bool := true
  showHelp         : Bool := false
  salaryEuros      : Nat  := 0
  otherEuros       : Nat  := 0
  savingsEuros     : Nat  := 0
  ssEuros          : Nat  := 0
  children         : Nat  := 0
  under3           : Nat  := 0
  age              : Nat  := 35
  payers           : Nat  := 1
  secondPayerEuros : Nat  := 0
  asc65            : Nat  := 0
  asc75            : Nat  := 0
  disability       : DisabilityLevel := .none
  json             : Bool := false
  deriving Repr

def parseNatArg (flag val : String) : Except String Nat :=
  match val.toNat? with
  | some n => .ok n
  | none   => .error s!"Invalid integer for {flag}: '{val}'"

def parseArgs : List String → CliConfig → Except String CliConfig
  | [], cfg => .ok cfg
  | "--help" :: _, cfg => .ok { cfg with showHelp := true }
  | "-h" :: _, cfg => .ok { cfg with showHelp := true }
  | "--demo" :: rest, cfg => parseArgs rest { cfg with showDemo := true }
  | "--json" :: rest, cfg => parseArgs rest { cfg with showDemo := false, json := true }
  | "--asc65" :: v :: rest, cfg => do
      let n ← parseNatArg "--asc65" v
      parseArgs rest { cfg with showDemo := false, asc65 := n }
  | "--asc75" :: v :: rest, cfg => do
      let n ← parseNatArg "--asc75" v
      parseArgs rest { cfg with showDemo := false, asc75 := n }
  | "--disability" :: v :: rest, cfg =>
      match parseDisability? v with
      | some d => parseArgs rest { cfg with showDemo := false, disability := d }
      | none   => .error s!"Invalid value for --disability: '{v}' (none|moderate|assistance|severe)"
  | "--salary" :: v :: rest, cfg => do
      let n ← parseNatArg "--salary" v
      parseArgs rest { cfg with showDemo := false, salaryEuros := n }
  | "--other" :: v :: rest, cfg => do
      let n ← parseNatArg "--other" v
      parseArgs rest { cfg with showDemo := false, otherEuros := n }
  | "--savings" :: v :: rest, cfg => do
      let n ← parseNatArg "--savings" v
      parseArgs rest { cfg with showDemo := false, savingsEuros := n }
  | "--ss" :: v :: rest, cfg => do
      let n ← parseNatArg "--ss" v
      parseArgs rest { cfg with showDemo := false, ssEuros := n }
  | "--children" :: v :: rest, cfg => do
      let n ← parseNatArg "--children" v
      parseArgs rest { cfg with showDemo := false, children := n }
  | "--under3" :: v :: rest, cfg => do
      let n ← parseNatArg "--under3" v
      parseArgs rest { cfg with showDemo := false, under3 := n }
  | "--age" :: v :: rest, cfg => do
      let n ← parseNatArg "--age" v
      parseArgs rest { cfg with showDemo := false, age := n }
  | "--payers" :: v :: rest, cfg => do
      let n ← parseNatArg "--payers" v
      parseArgs rest { cfg with showDemo := false, payers := n }
  | "--second-payer" :: v :: rest, cfg => do
      let n ← parseNatArg "--second-payer" v
      parseArgs rest { cfg with showDemo := false, secondPayerEuros := n }
  | flag :: _, _ =>
      .error s!"Unknown or incomplete option: '{flag}'. Use --help for usage."

def usageText : String :=
  String.intercalate "\n"
    [ "TaxCalc: verified Spanish IRPF calculator (Ley 35/2006, tax year 2026, individual filing)"
    , ""
    , "Usage:"
    , "  taxcalc [--demo]"
    , "  taxcalc --salary <euros> [--ss <euros>] [--other <euros>] [--savings <euros>]"
    , "          [--children <n>] [--under3 <n>] [--age <n>]"
    , "          [--asc65 <n>] [--asc75 <n>] [--disability none|moderate|assistance|severe]"
    , "          [--payers <n>] [--second-payer <euros>] [--json]"
    , ""
    , "Examples:"
    , "  taxcalc"
    , "  taxcalc --salary 45000 --ss 2900 --savings 5000 --children 2 --age 40"
    ]

end TaxCalc

/-- CLI entry point for `lake exe taxcalc`. -/
def main (args : List String) : IO Unit := do
  match TaxCalc.parseArgs args {} with
  | .error err =>
    IO.eprintln s!"Error: {err}"
    IO.eprintln TaxCalc.usageText
    IO.Process.exit 1
  | .ok cfg =>
    if cfg.showHelp then
      IO.println TaxCalc.usageText
    else if cfg.showDemo then
      IO.println TaxCalc.allDemoReports
    else
      let tp : TaxCalc.Taxpayer :=
        { grossWorkIncome    := TaxCalc.euros cfg.salaryEuros
        , otherGeneralIncome := TaxCalc.euros cfg.otherEuros
        , savingsIncome      := TaxCalc.euros cfg.savingsEuros
        , socialSecurity     := TaxCalc.euros cfg.ssEuros
        , age                := cfg.age
        , numChildren        := cfg.children
        , childrenUnder3     := cfg.under3
        , numPayers          := cfg.payers
        , secondPayerIncome  := TaxCalc.euros cfg.secondPayerEuros
        , ascendantsOver65   := cfg.asc65
        , ascendantsOver75   := cfg.asc75
        , disabilityLevel    := cfg.disability
        }
      if cfg.json then
        IO.println (TaxCalc.formatJson tp)
      else
        IO.println (TaxCalc.formatReport "Custom Spanish IRPF Calculation (Ley 35/2006)" tp)
