import EsLaw.Kernel.Basic

/-!
# Rules (Norms) and Coverage

A `Norm` encodes one legal rule stated by a Spanish provision or subdivision in Hohfeld-style
categories (`NKind`): who bears it, what it mandates/permits/defines, conditions, exceptions,
deadlines, amounts, scope, referenced provisions (`refs`), and exact official BOE quote (`quote`).

`Coverage` tracks that every worded subdivision of a provision has an `Item`, and every `Loc` cited
by any rule exists in the official structure.
-/

namespace EsLaw

inductive NKind where
  | duty | prohibition | permission | power | right | exemption
  | definition | penalty | effect | establishment | competence
  | procedure | purpose | other
  deriving DecidableEq, Repr, Inhabited

structure Norm where
  kind : NKind
  who : String
  what : String
  cond : List String := []
  exc : List String := []
  when : String := ""
  amt : String := ""
  scope : String := ""
  refs : List Loc := []
  quote : String
  deriving Repr, Inhabited

/-- One subdivision and the rules it states (`read = false` means not yet read). -/
structure Item where
  loc : Loc
  rules : List Norm
  read : Bool := true
  deriving Repr, Inhabited

/-- `xs` occurs as a subsequence of `ys`. -/
def subseq : List (Option Nat) → List (Option Nat) → Bool
  | [], _ => true
  | _ :: _, [] => false
  | a :: as, b :: bs => if a == b then subseq as bs else subseq (a :: as) bs

structure Coverage where
  sec : Sec
  items : List Item
  /-- Indices of subdivisions with words of their own (`none` for the provision's own text). -/
  worded : List (Option Nat)
  deriving Repr, Inhabited

/-- Every item sits on an existing subdivision of `sec` and every cited `Loc` exists. -/
def Coverage.ok (c : Coverage) : Bool :=
  c.items.all (fun it =>
    it.loc.sec.id == c.sec.id && it.loc.valid && it.rules.all (fun n => n.refs.all Loc.valid))

/-- Every worded subdivision has its `Item`, in order. -/
def Coverage.complete (c : Coverage) : Bool :=
  subseq c.worded (c.items.map (fun it => it.loc.idx))

end EsLaw
