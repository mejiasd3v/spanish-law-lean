/-!
# TaxCalc.Money — Exact Euro-Cent Arithmetic & Progressive Bracket Engine

All monetary amounts are represented as exact non-negative integers in **euro cents**
(`Cents := Nat`) and tax rates in **basis points** (`RateBps := Nat`, where `10000` = `100.00%`,
`950` = `9.50%`, `1900` = `19.00%`). Avoiding IEEE-754 floating point eliminates rounding
drift and enables kernel-checked formal verification of fiscal invariants in pure Lean 4.
-/

namespace TaxCalc

/-- Monetary amount in exact euro cents (`100` = `1,00 €`). -/
abbrev Cents := Nat

/-- Tax rate in basis points (`10000` = `100.00%`, `950` = `9.50%`). -/
abbrev RateBps := Nat

/-- Construct a `Cents` value from whole euros. -/
@[inline] def euros (n : Nat) : Cents := n * 100

/-- Construct a `Cents` value from whole euros and cents. -/
@[inline] def eurosCents (e c : Nat) : Cents := e * 100 + c

/-- Apply a basis-point rate to an amount in cents (exact integer floor division by `10000`). -/
@[inline] def applyRate (amount : Cents) (bps : RateBps) : Cents :=
  (amount * bps) / 10000

/-- Effective rate in basis points (`tax / base * 10000`), returning `0` when `base = 0`. -/
def effectiveRateBps (tax base : Cents) : RateBps :=
  if base = 0 then 0 else (tax * 10000) / base

/-- Insert `.` thousands separators into a decimal digit string (Spanish convention). -/
def insertThousandsSep (s : String) : String :=
  let rev := s.toList.reverse
  let rec go : List Char → Nat → List Char
    | [], _ => []
    | c :: cs, k =>
      if k > 0 && k % 3 == 0 then
        '.' :: c :: go cs (k + 1)
      else
        c :: go cs (k + 1)
  String.ofList (go rev 0).reverse

/-- Format a `Cents` amount in Spanish euro notation, e.g. `1234567` → `"12.345,67 €"`. -/
def formatEuros (c : Cents) : String :=
  let whole := c / 100
  let frac := c % 100
  let fracStr := if frac < 10 then s!"0{frac}" else s!"{frac}"
  s!"{insertThousandsSep (toString whole)},{fracStr} €"

/-- Format a `RateBps` rate in Spanish percentage notation, e.g. `1950` → `"19,50%"`. -/
def formatRateBps (bps : RateBps) : String :=
  let whole := bps / 100
  let frac := bps % 100
  let fracStr := if frac < 10 then s!"0{frac}" else s!"{frac}"
  s!"{whole},{fracStr}%"

/-- A single progressive tax bracket.
    - `upTo = some u`: applies `rateBps` to the slice of base up to cumulative ceiling `u`.
    - `upTo = none`: top open-ended bracket applying `rateBps` to all remaining base. -/
structure Bracket where
  upTo    : Option Cents
  rateBps : RateBps
  deriving Repr, DecidableEq

/-- Evaluate a progressive bracket schedule starting from cumulative threshold `lower`. -/
def applyScaleFrom (lower : Cents) (scale : List Bracket) (base : Cents) : Cents :=
  match scale with
  | [] => 0
  | b :: rest =>
    if base ≤ lower then
      0
    else
      match b.upTo with
      | none => applyRate (base - lower) b.rateBps
      | some upper =>
        if upper ≤ lower then
          applyScaleFrom lower rest base
        else
          let slice := min base upper - lower
          applyRate slice b.rateBps + applyScaleFrom upper rest base

/-- Evaluate a progressive bracket schedule starting from `0`. -/
def applyScale (scale : List Bracket) (base : Cents) : Cents :=
  applyScaleFrom 0 scale base

/-- Compute the tax quota (*cuota íntegra*) for a given `base` and personal/family minimum
    `minimo` under a progressive `scale` (Arts. 63, 66, 74, 76 Ley 35/2006):
    `applyScale scale base - applyScale scale minimo`, clamped at `0` by `Nat` subtraction. -/
def cuotaFromScale (scale : List Bracket) (base minimo : Cents) : Cents :=
  applyScale scale base - applyScale scale minimo

/-- Structural well-formedness of a progressive bracket schedule starting above `lower`:
    - Every bounded bracket strictly increases the cumulative ceiling (`lower < upper`).
    - An open-ended top bracket (`upTo = none`), if present, must be the final bracket. -/
def ValidScaleFrom (lower : Cents) : List Bracket → Prop
  | [] => True
  | b :: rest =>
    match b.upTo with
    | none => rest = []
    | some upper => lower < upper ∧ ValidScaleFrom upper rest

/-- A progressive schedule is valid when its thresholds strictly ascend from `0` and any
    open-ended bracket is final. -/
def ValidScale (scale : List Bracket) : Prop :=
  ValidScaleFrom 0 scale

/-- Every bracket rate in `scale` is at most `maxBps`. -/
def AllRatesLe (maxBps : RateBps) : List Bracket → Prop
  | [] => True
  | b :: rest => b.rateBps ≤ maxBps ∧ AllRatesLe maxBps rest

/-- Every bracket rate in `scale` is at most `100.00%` (`10000` bps). -/
def AllRatesLe100 (scale : List Bracket) : Prop :=
  AllRatesLe 10000 scale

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

instance decValidScaleFrom (lower : Cents) : (s : List Bracket) → Decidable (ValidScaleFrom lower s)
  | [] => isTrue trivial
  | ⟨none, _⟩ :: rest =>
    show Decidable (rest = []) from inferInstance
  | ⟨some upper, _⟩ :: rest =>
    let _ := decValidScaleFrom upper rest
    show Decidable (lower < upper ∧ ValidScaleFrom upper rest) from inferInstance

instance decValidScale (s : List Bracket) : Decidable (ValidScale s) :=
  decValidScaleFrom 0 s

instance decAllRatesLe (maxBps : RateBps) : (s : List Bracket) → Decidable (AllRatesLe maxBps s)
  | [] => isTrue trivial
  | b :: rest =>
    let _ := decAllRatesLe maxBps rest
    show Decidable (b.rateBps ≤ maxBps ∧ AllRatesLe maxBps rest) from inferInstance

instance decAllRatesLe100 (s : List Bracket) : Decidable (AllRatesLe100 s) :=
  decAllRatesLe 10000 s

instance decAllRatesGe (minBps : RateBps) : (s : List Bracket) → Decidable (AllRatesGe minBps s)
  | [] => isTrue trivial
  | b :: rest =>
    let _ := decAllRatesGe minBps rest
    show Decidable (minBps ≤ b.rateBps ∧ AllRatesGe minBps rest) from inferInstance

instance decHasOpenTop : (s : List Bracket) → Decidable (HasOpenTop s)
  | [] => isFalse (by intro h; exact h)
  | ⟨none, _⟩ :: _ => isTrue trivial
  | ⟨some _, _⟩ :: rest => decHasOpenTop rest

end TaxCalc
