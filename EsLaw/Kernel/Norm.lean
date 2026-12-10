import EsLaw.Kernel.Basic

/-!
# Rules (Norms) and Coverage

A `Norm` encodes one legal rule stated by a Spanish provision or subdivision in Hohfeld-style
categories (`NKind`): who bears it, what it mandates/permits/defines, conditions, exceptions,
deadlines, amounts, scope, referenced provisions (`refs`), and exact official BOE quote (`quote`).

`Coverage` tracks that every worded subdivision of a provision has an `Item`, and every `Loc` cited
by any rule exists in the official structure.

## Trust boundary

Lean's kernel checks only what these definitions state about the generated values:

- `Coverage.ok`: every item sits on an existing subdivision of its own provision, and every
  `Loc` in `refs` exists (`Loc.valid`) in the generated structure modules.
- `Coverage.complete`: every index in `worded` has an item, in order.
- `Coverage.spans`: the items are exactly the provision itself (optionally) plus every
  subdivision of the official `Sec`, in order. Unlike `complete`, this does not trust the
  generator's `worded` list, so it cannot hold vacuously.
- `Coverage.honest`: an item has rules if and only if it is marked `read`.

The kernel does **not** check that a `quote` is BOE text (a `Sec` carries no text), that the
`kind`, `who`, `what`, `cond`, `exc`, `when`, `amt`, or `scope` fields are a correct reading of
the law, or that the BOE XML was parsed correctly. `tools/rules_check.py` checks, offline, that
every `quote` is a verbatim substring of its own subdivision's text in `build/parsed/`. The
reading itself is human curation (`basis := .curated`) or a keyword heuristic
(`basis := .auto`) and is not verified by any tool.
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

/-- How an item's rules were produced. -/
inductive Basis where
  /-- A person read the text and wrote the rules (`rules/<CODE>.json`). -/
  | curated
  /-- A deterministic keyword classifier produced the rules (`tools/rules_auto.py`). -/
  | auto
  deriving DecidableEq, Repr, Inhabited

/-- One subdivision and the rules it states (`read = false` means not yet read). -/
structure Item where
  loc : Loc
  rules : List Norm
  read : Bool := true
  basis : Basis := .curated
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

/-- The items are exactly the provision's own text (optional, first) followed by every
subdivision of `sec`, in order. Checked against the official `Sec`, not against `worded`. -/
def Coverage.spans (c : Coverage) : Bool :=
  let subs := (List.range c.sec.subs.length).map some
  let ix := c.items.map (fun it => it.loc.idx)
  ix == none :: subs || (!subs.isEmpty && ix == subs)

/-- An item carries rules if and only if it is marked `read`: no filler rules on unread text, and
no read item without rules. -/
def Coverage.honest (c : Coverage) : Bool :=
  c.items.all (fun it => it.read == !it.rules.isEmpty)

/-- Every rule in a coverage list, with the basis of its item. -/
def Coverage.norms (cs : List Coverage) : List (Basis × Norm) :=
  cs.flatMap (fun c => c.items.flatMap (fun it => it.rules.map (fun n => (it.basis, n))))

/-- Items of a coverage list that are read and have the given basis. -/
def Coverage.countItems (cs : List Coverage) (b : Basis) : Nat :=
  (cs.flatMap (fun c => c.items.filter (fun it => it.read && it.basis == b))).length

/-- Items of a coverage list that nobody has read yet. -/
def Coverage.countUnread (cs : List Coverage) : Nat :=
  (cs.flatMap (fun c => c.items.filter (fun it => !it.read))).length

theorem Coverage.spans_nonempty {c : Coverage} (h : c.spans = true) : c.items ≠ [] := by
  intro hnil
  simp [Coverage.spans, hnil] at h

end EsLaw
