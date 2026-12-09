import EsLaw.Kernel.Basic
import EsLaw.Kernel.Index
import EsLaw.Kernel.Words

/-!
# Faults, by logical type and epistemic basis

Every fault found in Spanish law has a `FaultKind` belonging to one of five families:

* **reference**: cites a provision that does not exist (`danglingRef`), cites law that is repealed,
  suppressed, or annulled (`refToInactive`), or cites an existing provision that cannot be the one
  meant — wrong level word (`"párrafo"` vs `"apartado"`) or self-reference (`wrongReference`);
* **numbering**: two subdivisions with one designation (`duplicateDesignation`), or a skipped
  designation (`designationGap`);
* **wording**: wrong word/typo (`wrongWord`), missing word (`missingWord`), extra/repeated word
  (`extraWord`), punctuation/capitals/unbalanced parentheses (`punctuation`), or a figure that
  disagrees with its written-out Spanish numeral, conversion, sum, or list count (`figureSlip`);
* **logic**: contradictory rules (`contradiction`), coverage gap (`gap`), vacuous/impossible rule
  (`impossibleRule`), circular definition (`circular`), conflicting definitions in overlapping
  scope (`conflictingDefinition`), inverted rule (`invertedRule`);
* **outdated**: expired deadline worded as live (`expired`), defunct ministry/organ/law name
  (`staleName`), or a provision declared unconstitutional by the Tribunal Constitucional
  (`heldUnconstitutional`).

Each fault carries `Evidence`: structural & character-level evidence is **proved** by Lean's kernel
via `Evidence.check` (`decide +kernel`); official BOE/TC notes and two-pass readings are recorded
explicitly with `Evidence.proves = false` so proved and unproved findings are never conflated.
-/

namespace EsLaw

inductive Family where
  | reference | numbering | wording | logic | outdated
  deriving DecidableEq, Repr, Inhabited

inductive FaultKind where
  | danglingRef | refToInactive | wrongReference
  | duplicateDesignation | designationGap
  | wrongWord | missingWord | extraWord | punctuation | figureSlip
  | contradiction | gap | impossibleRule | circular | conflictingDefinition | invertedRule
  | expired | staleName | heldUnconstitutional
  deriving DecidableEq, Repr, Inhabited

def FaultKind.family : FaultKind → Family
  | .danglingRef | .refToInactive | .wrongReference => .reference
  | .duplicateDesignation | .designationGap => .numbering
  | .wrongWord | .missingWord | .extraWord | .punctuation | .figureSlip => .wording
  | .contradiction | .gap | .impossibleRule | .circular | .conflictingDefinition | .invertedRule => .logic
  | .expired | .staleName | .heldUnconstitutional => .outdated

/-- Whether parentheses fail to balance outside quotation marks (`«...»`, `“...”`, `"..."`).
Note: Spanish enumeration markers like `a)` at the very start of a line or after whitespace
are handled by passing prose bodies or checking balanced delimiters carefully; here we check pure
parenthesis balance outside quotes. -/
def parensUnbalanced : List Char → Option Char → Nat → Bool
  | [], _, d => d != 0
  | c :: cs, some e, d => if c = e then parensUnbalanced cs none d else parensUnbalanced cs (some e) d
  | c :: cs, none, d =>
    if c = '«' then parensUnbalanced cs (some '»') d
    else if c = '“' then parensUnbalanced cs (some '”') d
    else if c = '"' then parensUnbalanced cs (some '"') d
    else if c = '(' then parensUnbalanced cs none (d + 1)
    else if c = ')' then (match d with | 0 => true | d + 1 => parensUnbalanced cs none d)
    else parensUnbalanced cs none d

instance : Repr Index := ⟨fun x _ => "index of " ++ x.pfx⟩

inductive Evidence where
  /-- The cited subdivision does not exist in the cited provision. -/
  | missing (s : Sec) (path : String)
  /-- The cited provision or subdivision exists but is not in force (derogado, suprimido, anulado). -/
  | inactive (s : Sec) (path : String)
  /-- The cited article/precepto does not exist in the law's verified `Index`. -/
  | notAmong (num : String) (container : String) (idx : Index) (i n : Nat)
  /-- Two subdivisions of one provision carry the same designation path. -/
  | duplicate (s : Sec) (path : String)
  /-- Wrong level word: designation does not exist at `said`, but does at `fits`. -/
  | levelSlip (s : Sec) (said fits : String)
  /-- Skipped designation: `s` has `before` and `after`, but not `skipped` between them. -/
  | gap (s : Sec) (before skipped after : String)
  /-- Missing subdivision verified directly against quoted printed paragraphs. -/
  | missingWords (s : Sec) (path scope : String) (d : List Char) (words : List (List Char))
  /-- Skipped designation verified directly against quoted printed paragraphs. -/
  | gapWords (s : Sec) (before skipped after : String) (span : List (List Char)) (next : List Char)
  /-- Inactive subdivision verified directly against its quoted paragraph. -/
  | inactiveWords (s : Sec) (path : String) (line : List Char)
  /-- Unbalanced parentheses in `chars`, tied to `Fault.words` by `rfl` via `Fault.counted`. -/
  | parens (chars : List Char)
  /-- Official BOE note or Corrección de errores. -/
  | officialNote (note : String)
  /-- Mechanical pattern detector candidate or reviewed two-pass reading. -/
  | reading (quote why : String)
  /-- Conflicting definition of `term` at `other` in overlapping scope. -/
  | overlap (other : Loc) (term why : String)
  /-- Provision at `l` is marked active/cited while a Tribunal Constitucional ruling (`stc`)
  declared it unconstitutional (`holding`). Kernel checks `l.valid`; ruling is recorded. -/
  | annulledByTC (l : Loc) (stc holding : String)
  deriving Repr, Inhabited

/-- Kernel-checkable predicate for each piece of evidence. -/
noncomputable def Evidence.check (_words : String) : Evidence → Bool
  | .missing s p => !s.has p
  | .inactive s p => s.has p && !s.live p
  | .notAmong m _ x i n => x.lacks m i n
  | .duplicate s p => decide (s.count p ≥ 2)
  | .levelSlip s a b => !s.has a && s.has b
  | .gap s a p b => s.has a && !s.has p && s.has b
  | .missingWords s p sc d w =>
    !s.has p && s.has sc && within sc p && ((segs p).drop (segs sc).length).contains d &&
    !w.isEmpty && (sc == "" || (w.head?.any (printsDesig (lastSeg sc)))) && !w.any (printsDesig d)
  | .gapWords s a p b sp n =>
    s.has a && !s.has p && s.has b && sp.head?.any (printsDesig (lastSeg a)) &&
    printsDesig (lastSeg b) n && !(n :: sp).any (printsLoose (lastSeg p))
  | .inactiveWords s p l =>
    p != "" && s.has p && !s.live p && printsDesig (lastSeg p) l && saysInactive l
  | .parens cs => parensUnbalanced cs none 0
  | .officialNote n => n != ""
  | .reading q _ => q != ""
  | .overlap o t _ => o.valid && t != ""
  | .annulledByTC l stc h => l.valid && stc != "" && h != ""

/-- Whether the evidence constitutes a formal Lean kernel proof (vs. recorded note/reading). -/
def Evidence.proves : Evidence → Bool
  | .officialNote _ | .reading _ _ | .overlap _ _ _ | .annulledByTC _ _ _ => false
  | _ => true

structure Fault where
  /-- Stable identifier (hash of kind, site, target, and words). -/
  id : String
  kind : FaultKind
  /-- Where the faulty words sit. -/
  site : Loc
  /-- Exact excerpt from the official BOE consolidated text. -/
  words : String
  evidence : Evidence
  /-- Human-readable explanation for a reader. -/
  note : String := ""
  /-- BOE identifier of the norm/amendment that introduced the current version of the block. -/
  introducedBy : String := ""
  deriving Repr, Inhabited

noncomputable def Fault.ok (f : Fault) : Bool := f.site.valid && f.evidence.check f.words

/-- Ties `Evidence.parens chars` directly to `f.words` by `rfl` so the proved characters cannot
drift from the quoted text. -/
def Fault.counted (f : Fault) : Prop :=
  match f.evidence with
  | .parens cs => f.words = String.ofList cs
  | _ => True

end EsLaw
