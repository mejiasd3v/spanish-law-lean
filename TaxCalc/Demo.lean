import TaxCalc.Irpf
import TaxCalc.Theorems

/-!
# TaxCalc.Demo — Interactive Scenarios & CLI for Verified Spanish IRPF (Ley 35/2006)

Demonstrates 5 realistic Spanish taxpayer profiles under the live 2026 BOE text of
**Ley 35/2006** and exposes an executable CLI (`main`) supporting both the built-in worked
scenarios and custom `--salary`, `--savings`, `--children`, `--age`, `--ss`, `--other`,
`--under3`, `--payers`, and `--second-payer` flags.
-/

namespace TaxCalc

/-! ## Pretty-Printed Tax Report -/

def formatReport (label : String) (tp : Taxpayer) : String :=
  let r := computeIrpf tp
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
    , s!"  Effective Rate (Gross) : {formatRateBps r.effectiveRateGrossBps}"
    , s!"  Effective Rate (Bases) : {formatRateBps r.effectiveRateBaseBps}"
    , s!"  Must File Return (A96) : {if r.mustFileReturn then "YES" else "NO"}"
    ]
  String.intercalate "\n" lines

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
  let delta := r2.totalTax - r1.totalTax
  let marginalBps := effectiveRateBps delta (euros 100)
  String.intercalate "\n"
    [ "=== Art. 20 Taper Marginal-Rate Spike (Salto del Tipo Marginal) ==="
    , s!"  Worker A (18.400 € gross, 1.000 € SS): Base = {formatEuros r1.baseGeneral}, Tax = {formatEuros r1.totalTax}"
    , s!"  Worker B (18.500 € gross, 1.000 € SS): Base = {formatEuros r2.baseGeneral}, Tax = {formatEuros r2.totalTax}"
    , s!"  Extra +100,00 € gross salary -> +{formatEuros delta} IRPF = {formatRateBps marginalBps} effective marginal rate!"
    , "  (Statutory bracket rate on 12.450 €–20.200 € is 24,00%; top statutory rate >300k € is 47,00%.)"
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
    [ "TaxCalc — Formally Verified Spanish IRPF Calculator (Ley 35/2006, 2026 BOE)"
    , ""
    , "Usage:"
    , "  taxcalc [--demo]"
    , "  taxcalc --salary <euros> [--ss <euros>] [--other <euros>] [--savings <euros>]"
    , "          [--children <n>] [--under3 <n>] [--age <n>]"
    , "          [--payers <n>] [--second-payer <euros>]"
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
        }
      IO.println (TaxCalc.formatReport "Custom Spanish IRPF Calculation (Ley 35/2006)" tp)
