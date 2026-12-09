import EsLaw.Kernel.Basic

/-!
# Verified per-law index of provisions

To prove that a cited article/precepto (`num`, e.g. `"a999"` or `"da15"`) does not exist in a
Spanish law without linearly scanning thousands of provisions (e.g., the Código Civil has 1,976+
articles), each law's generated module builds a verified `Index` grouped by key. The kernel checks
that the index covers exactly the law's `Sec` list in strictly ascending key order.
-/

namespace EsLaw

/-- The bucket key a provision id (without the law prefix `"BOE-A-.../"`) is filed under:
leading letters + first digit (or the whole tag if short), giving clean buckets for `a1..a1976`,
`da*`, `dt*`, `dd*`, `df*`. -/
def keyOf (n : String) : List Char :=
  match n.toList with
  | 'a' :: d :: rest =>
    if d.isDigit then
      match rest with
      | d2 :: _ => if d2.isDigit then ['a', d, d2] else ['a', d]
      | [] => ['a', d]
    else ['a']
  | c1 :: c2 :: _ => [c1, c2]
  | cs => cs

/-- Strictly ascending lexicographical order on character lists. -/
def ascending : List (List Char) → Bool
  | a :: b :: t => decide (a < b) && ascending (b :: t)
  | _ => true

/-- All provision ids sharing a single bucket key. -/
structure Group where
  key : String
  nums : List String
  deriving Repr, Inhabited

/-- `groups` indexes every provision in `secs` (ordered by bucket key): keys strictly ascend,
every provision id falls under its own `keyOf`, and the flattened ids equal the sorted `Sec.id`
list of the law. -/
def Group.indexes (pfx : String) (groups : List Group) (secs : List Sec) : Bool :=
  ascending (groups.map (·.key.toList)) &&
  groups.all (fun g => g.nums.all (fun n => keyOf n == g.key.toList)) &&
  (groups.flatMap (fun g => g.nums.map (pfx ++ ·)) == secs.map Sec.id)

/-- One part of a law's verified index (one structure file). -/
structure IndexPart where
  pfx : String
  prev : String
  next : String
  secs : List Sec
  groups : List Group
  ok : Group.indexes pfx groups secs = true

namespace IndexPart
def firstId (p : IndexPart) : String := (p.secs.head?.map Sec.id).getD ""
def lastId (p : IndexPart) : String := (p.secs.getLast?.map Sec.id).getD ""
def firstKey (p : IndexPart) : List Char := (p.groups.head?.map (·.key.toList)).getD []
def lastKey (p : IndexPart) : List Char := (p.groups.getLast?.map (·.key.toList)).getD []
end IndexPart

/-- Adjacent parts chain with no gap and non-decreasing keys. -/
def chained : List IndexPart → Bool
  | a :: b :: t =>
    a.next == b.firstId && b.prev == a.lastId && !decide (b.firstKey < a.lastKey) && chained (b :: t)
  | [a] => a.next == ""
  | [] => false

/-- Complete verified index of a Spanish law (BOE norma). -/
structure Index where
  pfx : String
  parts : List IndexPart
  ok : (parts.all (fun p => p.pfx == pfx) && (parts.head?.map (·.prev == "")).getD false &&
    chained parts) = true

/-- `num` does not exist anywhere in this law: all buckets for `keyOf num` lie inside the `n` parts
starting at `i`, and none of those buckets contains `num`. -/
def Index.lacks (x : Index) (num : String) (i n : Nat) : Bool :=
  let k := keyOf num
  (i == 0 || (x.parts[i - 1]?.map (fun p => decide (p.lastKey < k))).getD false) &&
  (x.parts[i + n]?.map (fun p => decide (k < p.firstKey))).getD true &&
  ((x.parts.drop i).take n).all
    (fun p => p.groups.all (fun g => g.key.toList != k || !g.nums.contains num))

end EsLaw
