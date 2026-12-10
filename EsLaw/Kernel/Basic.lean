/-!
# The kernel: Spanish legal provisions, places, and cross-references

Everything in `EsLaw` is built on these core definitions. Generated modules represent the Constitución
Española and consolidated Spanish legislation from the BOE Open Data API as Lean values (`Sec`),
every cross-reference between them (`Ref`), every extracted rule (`Norm`, in `Norm.lean`), and every
fault found (`Fault`, in `Fault.lean`). Theorems beside the data are checked directly by Lean's
kernel with `decide +kernel` and verified by `tools/audit.sh`.

Adapted from the CC0 kernel design of `lexifina/lean-us-law` for Spanish statutory structure
(Constitución, Leyes Orgánicas, Leyes, Reales Decretos-Leyes, Reales Decretos Legislativos,
Reales Decretos, Órdenes, and Disposiciones).
-/

namespace EsLaw

/-- Status of a Spanish legal provision (precepto or subdivision), as recorded by the BOE
consolidated legislation XML and Tribunal Constitucional rulings. -/
inductive Status where
  /-- Vigente -/
  | inForce
  /-- Derogado (explicitly repealed by a later norm) -/
  | repealed
  /-- Suprimido / dejado sin contenido -/
  | suppressed
  /-- Declarado inconstitucional y nulo por Sentencia del Tribunal Constitucional (STC) -/
  | annulledTC
  /-- Vigencia agotada (e.g., spent transitional or single-effect provision) -/
  | expired
  /-- Reserved / sin contenido / not yet determined -/
  | unknown
  deriving DecidableEq, Repr, Inhabited

/-- A provision (precepto) of Spanish law — an artículo or disposición (adicional, transitoria,
derogatoria, final) — identified by its canonical BOE path (e.g., `BOE-A-1978-31229/a49`), its
status, and every subdivision below it as a path (`"1/a"`, `"2/1º"`) with its status. -/
structure Sec where
  id : String
  status : Status
  subs : List (String × Status)
  deriving Repr, Inhabited

namespace Sec

/-- The subdivision `path` exists (`""` is the provision itself). -/
def has (s : Sec) (path : String) : Bool :=
  path == "" || s.subs.any (fun x => x.1 == path)

/-- The subdivision `path` exists and is in force (`vigente`). -/
def live (s : Sec) (path : String) : Bool :=
  s.status == .inForce && (path == "" || s.subs.any (fun x => x.1 == path && x.2 == .inForce))

/-- How many subdivisions carry the designation path `path` (≥ 2 means a duplicate designation). -/
def count (s : Sec) (path : String) : Nat :=
  (s.subs.filter (fun x => x.1 == path)).length

/-- Every recorded ancestor of subdivision `path` is in force: for `"1/21º/a"`, the entries
`"1"` and `"1/21º"` (when present in `s.subs`). `Sec.live` and `Loc.inForce` check only the
entry itself; the parsed BOE corpus contains in-force entries under a suppressed parent
(for example Art. 20.Uno.21.º LIVA), so callers that need "in force in context" use this. -/
def ancestorsLive (s : Sec) (path : String) : Bool :=
  s.subs.all fun x => !((x.1.toList ++ ['/']).isPrefixOf path.toList) || x.2 == .inForce

theorem live_has {s : Sec} {p : String} (h : s.live p = true) : s.has p = true := by
  unfold live at h
  unfold has
  simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq, List.any_eq_true] at h ⊢
  obtain ⟨_, h | ⟨x, hx, hx2⟩⟩ := h
  · exact Or.inl h
  · exact Or.inr ⟨x, hx, hx2.1⟩

end Sec

/-- The entry at position `i` (0-indexed). -/
def nth : List (String × Status) → Nat → Option (String × Status)
  | [], _ => none
  | x :: _, 0 => some x
  | _ :: xs, n + 1 => nth xs n

theorem nth_mem : ∀ (l : List (String × Status)) (i : Nat) (x : String × Status), nth l i = some x → x ∈ l
  | [], _, _, h => by simp [nth] at h
  | y :: ys, 0, x, h => by
    simp only [nth, Option.some.injEq] at h
    subst h
    exact List.mem_cons.2 (Or.inl rfl)
  | y :: ys, i + 1, x, h => by
    simp only [nth] at h
    exact List.mem_cons.2 (Or.inr (nth_mem ys i x h))

/-- A place in Spanish law: a provision (`Sec`), a subdivision path (`""` for the provision itself),
and the 0-based index of that path in `sec.subs` (`none` for the provision itself) so the kernel
checks O(1) at the position instead of scanning long subdivision lists. -/
structure Loc where
  sec : Sec
  path : String
  idx : Option Nat
  deriving Repr, Inhabited

namespace Loc

/-- The place exists: the provision itself, or the subdivision at `idx`. -/
def valid (l : Loc) : Bool :=
  match l.idx with
  | none => l.path == ""
  | some i =>
    match nth l.sec.subs i with
    | some x => x.1 == l.path
    | none => false

/-- The place exists and is in force. -/
def inForce (l : Loc) : Bool :=
  l.sec.status == .inForce &&
  match l.idx with
  | none => l.path == ""
  | some i =>
    match nth l.sec.subs i with
    | some x => x.1 == l.path && x.2 == .inForce
    | none => false

/-- The place is in force and so is every recorded ancestor subdivision (`Sec.ancestorsLive`).
Stronger than `inForce`, which does not look at ancestors. -/
def inForceDeep (l : Loc) : Bool := l.inForce && l.sec.ancestorsLive l.path

theorem inForceDeep_inForce {l : Loc} (h : l.inForceDeep = true) : l.inForce = true := by
  simp only [inForceDeep, Bool.and_eq_true] at h
  exact h.1

theorem valid_has {l : Loc} (h : l.valid = true) : l.sec.has l.path = true := by
  obtain ⟨s, p, i⟩ := l
  cases i with
  | none =>
    simp only [valid, beq_iff_eq] at h
    simp [Sec.has, h]
  | some i =>
    simp only [valid] at h
    cases hx : nth s.subs i with
    | none => simp [hx] at h
    | some x =>
      simp only [hx, beq_iff_eq] at h
      simp only [Sec.has, Bool.or_eq_true, List.any_eq_true, beq_iff_eq]
      exact Or.inr ⟨x, nth_mem _ _ _ hx, h⟩

theorem inForce_live {l : Loc} (h : l.inForce = true) : l.sec.live l.path = true := by
  obtain ⟨s, p, i⟩ := l
  simp only [inForce, Bool.and_eq_true] at h
  obtain ⟨hs, h⟩ := h
  cases i with
  | none =>
    simp only [beq_iff_eq] at h
    simp only [Sec.live, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at hs ⊢
    exact ⟨hs, Or.inl h⟩
  | some i =>
    cases hx : nth s.subs i with
    | none => simp [hx] at h
    | some x =>
      simp only [hx, Bool.and_eq_true, beq_iff_eq] at h
      simp only [Sec.live, Bool.and_eq_true, Bool.or_eq_true, List.any_eq_true, beq_iff_eq] at hs ⊢
      exact ⟨hs, Or.inr ⟨x, nth_mem _ _ _ hx, h⟩⟩

end Loc

/-- A cross-reference parsed from the official BOE text of `src` pointing to `dst`. -/
structure Ref where
  src : Loc
  dst : Loc
  deriving Repr, Inhabited

/-- A reference is sound when the citing provision exists and the cited provision exists and is in force.

What `Ref.ok` does NOT establish: that `dst` is the provision the text of `src` means (the
parser's resolution of "artículo 87" to a law and article is trusted, and a hand-written `Ref`
can join any two live provisions), and that the ancestors of `dst` are in force (see
`Loc.inForceDeep`). -/
def Ref.ok (r : Ref) : Bool := r.src.valid && r.dst.inForce

theorem Ref.ok_sound {r : Ref} (h : r.ok = true) :
    r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := by
  simp only [Ref.ok, Bool.and_eq_true] at h
  exact ⟨Loc.valid_has h.1, Loc.inForce_live h.2⟩

theorem Ref.all_sound {rs : List Ref} (h : rs.all Ref.ok = true) :
    ∀ r ∈ rs, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := by
  intro r hr
  exact Ref.ok_sound (List.all_eq_true.1 h r hr)

end EsLaw
