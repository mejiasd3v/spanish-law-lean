import EsLaw.Kernel.Basic
import EsLaw.Kernel.Fault

/-!
# BillLint Kernel — Formal linting of Spanish *Proyectos de Ley* in Lean 4

Models Spanish legislative amendment instructions (*disposiciones modificativas*, *disposiciones
finales*, *disposiciones transitorias*, and *disposiciones de concordancia*) as executable patches
(`AmendmentOp` / `LawPatch`) over a live snapshot of `EsLaw.Sec` provisions and `EsLaw.Ref`
cross-references.

`lintBill` checks six drafting-fault classes purely inside Lean's kernel (`decide +kernel`, with
full kernel reduction and no extra trust assumptions):

1. **Missing target (`danglingRef` / `refToInactive`)**: every amendment must target an existing,
   in-force provision/subdivision.
2. **Duplicate designation (`duplicateDesignation`)**: adding or renumbering to a subdivision path
   that already exists.
3. **Designation gap (`designationGap`)**: adding a numbered (`"1"`, `"2"`, ...), ordinal
   (`"1º"`, `"1ª"`, ...), or lettered (`"a"`, `"b"`, ...) subdivision that skips its predecessor.
4. **Broken live cross-references (`danglingRef` / `refToInactive` / `wrongReference`)**:
   deleting, suppressing, or renumbering a provision or subdivision still cited by any live
   cross-reference in the corpus without a concordant update.
5. **Contradictory effective dates, numeric deadlines, or rule conflicts (`contradiction`)**:
   conflicting `setEffectiveDate`, conflicting `setDeadline`, or explicit `addRuleConflict`.
6. **Citation-wording and punctuation slips (`missingWord`, `wrongReference`, `punctuation`)**:
   omitted statutory words (`"previsto en el de la"`, `"en el artículo de "`, etc.), wrong level
   words (`"párrafo a)"` / `"apartado a)"`), and unbalanced parentheses in `replaceText`
   (enumeration markers such as `a)`, `2.º)` or `49.1.c)` are not counted as closers).

Faults of class 4 are reported only for references that the bill breaks: a reference that was
already broken before the bill is a corpus fault, not a bill fault, and a reference whose citing
text the bill suppresses or rewrites no longer exists after the bill. New citations written by the
bill are modeled with `cite` and must point to an existing, in-force place after the whole patch.
-/

namespace BillLint
open EsLaw

/-- An amendment or normative clause in a Spanish *Proyecto de Ley*. -/
inductive AmendmentOp where
  /-- Suprime un apartado o letra concreta de un precepto existente. -/
  | deleteSub (secId : String) (path : String) (billSite : String)
  /-- Suprime o deroga por completo un precepto existente. -/
  | suppressSec (secId : String) (billSite : String)
  /-- Añade un nuevo apartado o letra a un precepto existente. -/
  | addSub (secId : String) (path : String) (billSite : String)
  /-- Renumera un apartado o letra existente (`oldPath` → `newPath`). -/
  | renumberSub (secId : String) (oldPath newPath : String) (billSite : String)
  /-- Sustituye la redacción de un precepto o apartado. -/
  | replaceText (secId : String) (path : String) (oldText newText : List Char) (billSite : String)
  /-- Fija la fecha de entrada en vigor (año, mes, día) de un precepto o del proyecto. -/
  | setEffectiveDate (targetId : String) (year month day : Nat) (billSite : String)
  /-- Fija un plazo numérico en días para un procedimiento o trámite concreto. -/
  | setDeadline (topic : String) (days : Nat) (billSite : String)
  /-- Registra un conflicto normativo explícito entre dos preceptos del proyecto. -/
  | addRuleConflict (billSiteA billSiteB reason : String)
  /-- Disposición de concordancia: actualiza una referencia cruzada viva tras una renumeración
      o sustitución de precepto. -/
  | updateRef (srcSecId srcPath oldDstSecId oldDstPath newDstSecId newDstPath : String) (billSite : String)
  /-- Añade un precepto nuevo (`Se añade un artículo 12 bis`) o da contenido a uno sin vigencia. -/
  | addSec (secId : String) (billSite : String)
  /-- Fija la estructura de subdivisiones bajo `path` tras una nueva redacción: las subdivisiones
      anteriores bajo `path` se sustituyen por `subs` (rutas relativas a `path`). -/
  | setSubs (secId : String) (path : String) (subs : List String) (billSite : String)
  /-- La nueva redacción de `srcSecId` cita `dstSecId` (subdivisión `dstPath`). -/
  | cite (srcSecId dstSecId dstPath : String) (billSite : String)
  /-- Renumera un precepto completo (`Se renumera el artículo 786 bis, que pasa a ser artículo 787 bis`). -/
  | renumberSec (oldSecId newSecId : String) (billSite : String)
  deriving DecidableEq, Repr, Inhabited

/-- A complete *Proyecto de Ley* modeled as a sequence of amendment operations. -/
abbrev LawPatch := List AmendmentOp

/-- A drafting fault emitted by `lintBill`, classified with `EsLaw.FaultKind`. -/
structure BillFault where
  kind : FaultKind
  billSite : String
  target : String
  detail : String
  deriving DecidableEq, Repr, Inhabited

/-- Snapshot of provisions and live cross-references before or after applying a patch. -/
structure CorpusSnapshot where
  secs : List Sec
  refs : List (String × Ref)
  deriving Repr, Inhabited

/-! ### Pure string, path, and Spanish subdivision helpers -/

private def listStartsWith : List Char → List Char → Bool
  | [], _ => true
  | _ :: _, [] => false
  | p :: ps, s :: ss => p == s && listStartsWith ps ss

/-- Substring test on character lists. -/
def listContains : List Char → List Char → Bool
  | needle, [] => needle.isEmpty
  | needle, c :: cs => listStartsWith needle (c :: cs) || listContains needle cs

/-- Pure computable substring test. -/
def containsSubstr (haystack needle : String) : Bool :=
  listContains needle.toList haystack.toList

/-- Pure computable prefix test. -/
def startsWithStr (s pfx : String) : Bool :=
  listStartsWith pfx.toList s.toList

/-- Split a subdivision path into `(parentPath, leafSegment)` on the final `'/'`. -/
def splitParentLeaf (path : String) : String × String :=
  let rec go (cs acc : List Char) (lastSlash : Option (List Char × List Char)) : String × String :=
    match cs with
    | [] =>
      match lastSlash with
      | none => ("", String.ofList acc.reverse)
      | some (parentRev, leafRev) => (String.ofList parentRev.reverse, String.ofList leafRev.reverse)
    | '/' :: rest =>
      go rest ('/' :: acc) (some (acc, []))
    | c :: rest =>
      let updated := lastSlash.map (fun (p, l) => (p, c :: l))
      go rest (c :: acc) updated
  go path.toList [] none

/-- Join a parent path and a leaf segment with `'/'` (omitting `'/'` when `parent == ""`). -/
def joinPath (parent leaf : String) : String :=
  if parent == "" then leaf else parent ++ "/" ++ leaf

/-- Parse a non-empty string of ASCII digits into a `Nat`. -/
def parseNat? (s : String) : Option Nat :=
  let rec go : List Char → Nat → Option Nat
    | [], acc => some acc
    | c :: cs, acc =>
      if c.isDigit then
        go cs (acc * 10 + (c.toNat - '0'.toNat))
      else
        none
  match s.toList with
  | [] => none
  | cs => go cs 0

/-- Given a Spanish leaf designation (`"4"`, `"3º"`, `"2ª"`, `"d"`), return its immediate
predecessor designation when one is required (`"3"`, `"2º"`, `"1ª"`, `"c"`), or `none` for
initial designations (`"1"`, `"1º"`, `"1ª"`, `"a"`) or non-sequential tags (`"3bis"`). -/
def predecessorLeaf? (leaf : String) : Option String :=
  match parseNat? leaf with
  | some n => if n > 1 then some (toString (n - 1)) else none
  | none =>
    match leaf.toList with
    | [c] =>
      if 'b'.toNat ≤ c.toNat && c.toNat ≤ 'z'.toNat then
        some (String.ofList [Char.ofNat (c.toNat - 1)])
      else
        none
    | cs =>
      match cs.reverse with
      | 'º' :: digRev =>
        match parseNat? (String.ofList digRev.reverse) with
        | some n => if n > 1 then some (toString (n - 1) ++ "º") else none
        | none => none
      | 'ª' :: digRev =>
        match parseNat? (String.ofList digRev.reverse) with
        | some n => if n > 1 then some (toString (n - 1) ++ "ª") else none
        | none => none
      | _ => none

/-- Check whether `p` is equal to `target` or a strict descendant `target/...`. -/
def pathMatchesOrUnder (p target : String) : Bool :=
  p == target || startsWithStr p (target ++ "/")

/-- Replace prefix `oldPath` with `newPath` on `p` (exact match or descendant). -/
def rewritePathPrefix (p oldPath newPath : String) : String :=
  if p == oldPath then
    newPath
  else if startsWithStr p (oldPath ++ "/") then
    let suffixChars := p.toList.drop oldPath.toList.length
    newPath ++ String.ofList suffixChars
  else
    p

/-- Look up a `Sec` by canonical BOE id. -/
def findSec? (secs : List Sec) (secId : String) : Option Sec :=
  secs.find? (fun s => s.id == secId)

/-- Look up the 0-based index of `path` in `s.subs`. -/
def findSubIdx? (s : Sec) (path : String) : Option Nat :=
  let rec go : List (String × Status) → Nat → Option Nat
    | [], _ => none
    | (p, _) :: rest, i => if p == path then some i else go rest (i + 1)
  if path == "" then none else go s.subs 0

/-- `p` is `target`, lies below it, or `target` is the whole provision (`""`). -/
def pathWithin (p target : String) : Bool :=
  target == "" || pathMatchesOrUnder p target

/-- `p` lies strictly below `target` (every non-empty path lies strictly below `""`). -/
def pathStrictlyUnder (p target : String) : Bool :=
  p != "" && p != target && pathWithin p target

/-- Replace the first `Sec` matching `secId` with `f s`. -/
def mapSec (secs : List Sec) (secId : String) (f : Sec → Sec) : List Sec :=
  secs.map (fun s => if s.id == secId then f s else s)

/-- Format a calendar date as `YYYY-MM-DD`. -/
def fmtDate (y m d : Nat) : String :=
  let pad2 (n : Nat) : String := if n < 10 then "0" ++ toString n else toString n
  toString y ++ "-" ++ pad2 m ++ "-" ++ pad2 d

/-! ### Applying patches to a `CorpusSnapshot` -/

/-- Apply a single `AmendmentOp` to a `CorpusSnapshot`. -/
def applyOp (snap : CorpusSnapshot) : AmendmentOp → CorpusSnapshot
  | .deleteSub secId path _ =>
    let secs' := mapSec snap.secs secId fun s =>
      { s with subs := s.subs.filter (fun x => !pathMatchesOrUnder x.1 path) }
    { snap with secs := secs' }
  | .suppressSec secId _ =>
    let secs' := mapSec snap.secs secId fun s =>
      { s with status := .suppressed, subs := s.subs.map (fun x => (x.1, .suppressed)) }
    { snap with secs := secs' }
  | .addSub secId path _ =>
    let secs' := mapSec snap.secs secId fun s =>
      { s with subs := s.subs ++ [(path, .inForce)] }
    { snap with secs := secs' }
  | .renumberSub secId oldPath newPath _ =>
    let secs' := mapSec snap.secs secId fun s =>
      { s with subs := s.subs.map (fun x => (rewritePathPrefix x.1 oldPath newPath, x.2)) }
    { snap with secs := secs' }
  | .replaceText _ _ _ _ _ => snap
  | .setEffectiveDate _ _ _ _ _ => snap
  | .setDeadline _ _ _ => snap
  | .addRuleConflict _ _ _ => snap
  | .addSec secId _ =>
    match findSec? snap.secs secId with
    | some _ =>
      { snap with secs := mapSec snap.secs secId fun s => { s with status := .inForce, subs := [] } }
    | none => { snap with secs := snap.secs ++ [⟨secId, .inForce, []⟩] }
  | .setSubs secId path subs _ =>
    let secs' := mapSec snap.secs secId fun s =>
      { s with subs := s.subs.filter (fun x => !pathStrictlyUnder x.1 path) ++
          subs.map (fun q => (joinPath path q, .inForce)) }
    { snap with secs := secs' }
  | .cite _ _ _ _ => snap
  | .renumberSec oldId newId _ =>
    { snap with secs := snap.secs.map (fun s => if s.id == oldId then { s with id := newId } else s) }
  | .updateRef srcSecId srcPath oldDstSecId oldDstPath newDstSecId newDstPath _ =>
    let refs' := snap.refs.map fun (label, r) =>
      if r.src.sec.id == srcSecId && r.src.path == srcPath &&
         r.dst.sec.id == oldDstSecId && r.dst.path == oldDstPath then
        match findSec? snap.secs newDstSecId with
        | some dstSec =>
          let newLoc : Loc := ⟨dstSec, newDstPath, findSubIdx? dstSec newDstPath⟩
          (label, { r with dst := newLoc })
        | none => (label, r)
      else
        (label, r)
    { snap with refs := refs' }

/-- Apply an entire `LawPatch` in order to `(secs, refs)`. -/
def applyPatch (secs : List Sec) (refs : List (String × Ref)) (patch : LawPatch) : CorpusSnapshot :=
  patch.foldl applyOp ⟨secs, refs⟩

theorem applyPatch_nil (secs : List Sec) (refs : List (String × Ref)) :
    applyPatch secs refs [] = ⟨secs, refs⟩ := rfl

/-- Re-resolve a place against `secs` by provision id, so that its `Sec` value and subdivision
index reflect the patched provision rather than the value captured before the patch. -/
def refreshLoc (secs : List Sec) (l : Loc) : Loc :=
  match findSec? secs l.sec.id with
  | some s => ⟨s, l.path, findSubIdx? s l.path⟩
  | none => l

/-- The cross-references of a snapshot, each re-resolved against the snapshot's provisions.
`Ref.ok` on these references is a statement about the patched corpus. -/
def liveRefs (snap : CorpusSnapshot) : List Ref :=
  snap.refs.map fun (_, r) => ⟨refreshLoc snap.secs r.src, refreshLoc snap.secs r.dst⟩

/-! ### Text-level checks for citation wording slips in `replaceText` -/

/-- Missing-word patterns commonly introduced during Spanish legislative drafting edits. Each pattern
is a `List Char` literal so the kernel compares characters without decoding UTF-8 strings. -/
private def missingWordPatterns : List (String × List Char × String) := [
  ("previsto en el de la", ['p', 'r', 'e', 'v', 'i', 's', 't', 'o', ' ', 'e', 'n', ' ', 'e', 'l', ' ', 'd', 'e', ' ', 'l', 'a'],
    "falta sustantivo («artículo»/«apartado») tras «previsto en el»"),
  ("dispuesto en el de la", ['d', 'i', 's', 'p', 'u', 'e', 's', 't', 'o', ' ', 'e', 'n', ' ', 'e', 'l', ' ', 'd', 'e', ' ', 'l', 'a'],
    "falta sustantivo («artículo»/«apartado») tras «dispuesto en el»"),
  ("previsto en el de esta", ['p', 'r', 'e', 'v', 'i', 's', 't', 'o', ' ', 'e', 'n', ' ', 'e', 'l', ' ', 'd', 'e', ' ', 'e', 's', 't', 'a'],
    "falta sustantivo («artículo»/«apartado») tras «previsto en el»"),
  ("dispuesto en el de esta", ['d', 'i', 's', 'p', 'u', 'e', 's', 't', 'o', ' ', 'e', 'n', ' ', 'e', 'l', ' ', 'd', 'e', ' ', 'e', 's', 't', 'a'],
    "falta sustantivo («artículo»/«apartado») tras «dispuesto en el»"),
  ("previsto en la de la", ['p', 'r', 'e', 'v', 'i', 's', 't', 'o', ' ', 'e', 'n', ' ', 'l', 'a', ' ', 'd', 'e', ' ', 'l', 'a'],
    "falta sustantivo («disposición»/«letra») tras «previsto en la»"),
  ("en el artículo de ", ['e', 'n', ' ', 'e', 'l', ' ', 'a', 'r', 't', 'í', 'c', 'u', 'l', 'o', ' ', 'd', 'e', ' '],
    "falta el número de artículo tras «en el artículo»"),
  ("el apartado de ", ['e', 'l', ' ', 'a', 'p', 'a', 'r', 't', 'a', 'd', 'o', ' ', 'd', 'e', ' '],
    "falta el número de apartado tras «el apartado»"),
  ("conforme a lo en el", ['c', 'o', 'n', 'f', 'o', 'r', 'm', 'e', ' ', 'a', ' ', 'l', 'o', ' ', 'e', 'n', ' ', 'e', 'l'],
    "falta participio («dispuesto»/«previsto») tras «conforme a lo»")
]

/-- Wrong subdivision level-word patterns per Spanish *Directrices de técnica normativa*
(Directriz 31: numbered subdivisions are *apartados*, lettered subdivisions are *letras*,
never *párrafos*). -/
private def wrongLevelPatterns : List (String × List Char × String) := [
  ("el párrafo a)", ['e', 'l', ' ', 'p', 'á', 'r', 'r', 'a', 'f', 'o', ' ', 'a', ')'],
    "nivel erróneo: use «letra a)» en lugar de «párrafo a)»"),
  ("el párrafo b)", ['e', 'l', ' ', 'p', 'á', 'r', 'r', 'a', 'f', 'o', ' ', 'b', ')'],
    "nivel erróneo: use «letra b)» en lugar de «párrafo b)»"),
  ("el párrafo c)", ['e', 'l', ' ', 'p', 'á', 'r', 'r', 'a', 'f', 'o', ' ', 'c', ')'],
    "nivel erróneo: use «letra c)» en lugar de «párrafo c)»"),
  ("el apartado a)", ['e', 'l', ' ', 'a', 'p', 'a', 'r', 't', 'a', 'd', 'o', ' ', 'a', ')'],
    "nivel erróneo: use «letra a)» en lugar de «apartado a)»"),
  ("el apartado b)", ['e', 'l', ' ', 'a', 'p', 'a', 'r', 't', 'a', 'd', 'o', ' ', 'b', ')'],
    "nivel erróneo: use «letra b)» en lugar de «apartado b)»"),
  ("el apartado c)", ['e', 'l', ' ', 'a', 'p', 'a', 'r', 't', 'a', 'd', 'o', ' ', 'c', ')'],
    "nivel erróneo: use «letra c)» en lugar de «apartado c)»"),
  ("artículo 0", ['a', 'r', 't', 'í', 'c', 'u', 'l', 'o', ' ', '0'],
    "referencia malformada a «artículo 0»"),
  ("apartado 0", ['a', 'p', 'a', 'r', 't', 'a', 'd', 'o', ' ', '0'],
    "referencia malformada a «apartado 0»")
]

/-- Characters that may form a Spanish enumeration marker or a compact citation before `)`:
`a)`, `bis)`, `2.º)`, `a´)`, `49.1.c)`, `421.1,d)`. -/
def isMarkerChar (c : Char) : Bool :=
  c.isAlphanum || isStrongMarkerChar c || ['ñ', 'Ñ', 'á', 'é', 'í', 'ó', 'ú'].contains c
where
  /-- Digits and the marks of ordinals, primes, and compact citations. -/
  isStrongMarkerChar (c : Char) : Bool :=
    c.isDigit || ['º', 'ª', '°', '.', '\'', '’', '´', '`', ','].contains c

/-- Parenthesis balance outside quotation marks. A `)` at depth 0 closes an enumeration marker,
not a parenthesis, when the token before it (since the last whitespace) has 1 to 24 marker
characters and either contains a digit or mark (`2.º)`, `49.1.c)`, `a´)`) or has at most 3
characters (`a)`, `bis)`). Arguments: remaining characters, open quotation mark, depth, token
length, whether the token is still marker-shaped, and whether it contains a digit or mark.
On the enacted corpus (44,892 in-force paragraphs) this flags 2 paragraphs, against 10,440 for
plain balance counting. -/
def parensScan : List Char → Option Char → Nat → Nat → Bool → Bool → Bool
  | [], _, d, _, _, _ => d != 0
  | c :: cs, some e, d, tok, ok, strong =>
    if c = e then parensScan cs none d tok ok strong else parensScan cs (some e) d tok ok strong
  | c :: cs, none, d, tok, ok, strong =>
    if c.isWhitespace then parensScan cs none d 0 true false
    else if c = '«' then parensScan cs (some '»') d (tok + 1) false strong
    else if c = '“' then parensScan cs (some '”') d (tok + 1) false strong
    else if c = '"' then parensScan cs (some '"') d (tok + 1) false strong
    else if c = '(' then parensScan cs none (d + 1) (tok + 1) false strong
    else if c = ')' then
      match d with
      | d + 1 => parensScan cs none d (tok + 1) false strong
      | 0 =>
        if 1 ≤ tok && tok ≤ 24 && ok && (strong || tok ≤ 3) then parensScan cs none 0 (tok + 1) ok strong
        else true
    else
      parensScan cs none d (tok + 1) (ok && isMarkerChar c) (strong || isMarkerChar.isStrongMarkerChar c)

/-- Whether `text` has unbalanced parentheses, ignoring enumeration markers. -/
def textParensUnbalanced (text : String) : Bool :=
  parensScan text.toList none 0 0 true false

/-- Inspect replacement prose for missing statutory words, wrong level words, and unbalanced
parentheses. -/
def lintTextSlips (secId path : String) (newText : List Char) (billSite : String) : List BillFault :=
  let target := if path == "" then secId else secId ++ "#" ++ path
  let missingFaults :=
    missingWordPatterns.filterMap fun (pat, patChars, msg) =>
      if listContains patChars newText then
        some ⟨.missingWord, billSite, target, "Redacción incompleta («" ++ pat ++ "»): " ++ msg⟩
      else
        none
  let levelFaults :=
    wrongLevelPatterns.filterMap fun (pat, patChars, msg) =>
      if listContains patChars newText then
        some ⟨.wrongReference, billSite, target, "Cita mal formada («" ++ pat ++ "»): " ++ msg⟩
      else
        none
  let parenFaults :=
    if parensScan newText none 0 0 true false then
      [⟨.punctuation, billSite, target, "Paréntesis desequilibrados en la nueva redacción"⟩]
    else
      []
  missingFaults ++ levelFaults ++ parenFaults

/-! ### Stateful single-pass + post-patch linter -/

private structure LintState where
  snap : CorpusSnapshot
  faults : List BillFault
  /-- `(secId, path, billSite)` of deleted subdivisions. -/
  deletions : List (String × String × String)
  /-- `(secId, billSite)` of suppressed provisions. -/
  suppressions : List (String × String)
  /-- `(secId, oldPath, newPath, billSite)` of renumbered subdivisions. -/
  renumberings : List (String × String × String × String)
  /-- `(targetId, year, month, day, billSite)` of effective-date clauses. -/
  effectiveDates : List (String × Nat × Nat × Nat × String)
  /-- `(topic, days, billSite)` of numeric deadline clauses. -/
  deadlines : List (String × Nat × String)
  /-- `(secId, path)` of provisions or subdivisions whose text the bill replaces. -/
  rewrites : List (String × String)
  /-- `(secId, path, billSite)` of subdivision trees the bill restructures (`setSubs`). -/
  restructures : List (String × String × String)
  /-- `(srcSecId, dstSecId, dstPath, billSite)` of citations written by the bill. -/
  cites : List (String × String × String × String)
  /-- `(oldSecId, newSecId, billSite)` of renumbered provisions. -/
  secRenumberings : List (String × String × String)

private def stepLint (st : LintState) (op : AmendmentOp) : LintState :=
  match op with
  | .deleteSub secId path billSite =>
    let target := if path == "" then secId else secId ++ "#" ++ path
    let newFaults :=
      match findSec? st.snap.secs secId with
      | none =>
        [⟨.danglingRef, billSite, target, "El precepto «" ++ secId ++ "» no existe en el corpus"⟩]
      | some s =>
        if path == "" || !s.has path then
          [⟨.danglingRef, billSite, target, "El apartado «" ++ path ++ "» no existe en «" ++ secId ++ "»"⟩]
        else if !s.live path then
          [⟨.refToInactive, billSite, target, "El apartado «" ++ path ++ "» ya estaba inactivo en «" ++ secId ++ "»"⟩]
        else
          []
    { st with
      snap := applyOp st.snap op
      faults := st.faults ++ newFaults
      deletions := st.deletions ++ [(secId, path, billSite)] }

  | .suppressSec secId billSite =>
    let newFaults :=
      match findSec? st.snap.secs secId with
      | none =>
        [⟨.danglingRef, billSite, secId, "El precepto «" ++ secId ++ "» no existe en el corpus"⟩]
      | some s =>
        if s.status != .inForce then
          [⟨.refToInactive, billSite, secId, "El precepto «" ++ secId ++ "» ya no está vigente"⟩]
        else
          []
    { st with
      snap := applyOp st.snap op
      faults := st.faults ++ newFaults
      suppressions := st.suppressions ++ [(secId, billSite)] }

  | .addSub secId path billSite =>
    let target := secId ++ "#" ++ path
    let newFaults :=
      match findSec? st.snap.secs secId with
      | none =>
        [⟨.danglingRef, billSite, target, "El precepto «" ++ secId ++ "» no existe en el corpus"⟩]
      | some s =>
        let (parent, leaf) := splitParentLeaf path
        let inactiveSec :=
          if s.status != .inForce then
            [⟨.refToInactive, billSite, target, "El precepto «" ++ secId ++ "» no está vigente"⟩]
          else
            []
        let missingParent :=
          if parent != "" && !s.has parent then
            [⟨.danglingRef, billSite, target,
              "El apartado contenedor «" ++ parent ++ "» no existe en «" ++ secId ++ "»"⟩]
          else
            []
        -- A designation left without effect ("90. (Derogado)") may be given new content.
        let dupFault :=
          if s.subs.any (fun x => x.1 == path && x.2 == .inForce) then
            [⟨.duplicateDesignation, billSite, target,
              "La designación «" ++ path ++ "» ya existe en «" ++ secId ++ "»"⟩]
          else
            []
        let gapFault :=
          if dupFault.isEmpty && missingParent.isEmpty then
            match predecessorLeaf? leaf with
            | some prevLeaf =>
              let prevPath := joinPath parent prevLeaf
              if !s.has prevPath then
                [⟨.designationGap, billSite, target,
                  "Salto de numeración en «" ++ secId ++ "»: se añade «" ++ path ++
                  "» sin existir «" ++ prevPath ++ "»"⟩]
              else
                []
            | none => []
          else
            []
        inactiveSec ++ missingParent ++ dupFault ++ gapFault
    { st with
      snap := applyOp st.snap op
      faults := st.faults ++ newFaults }

  | .renumberSub secId oldPath newPath billSite =>
    let target := secId ++ "#" ++ oldPath ++ "→" ++ newPath
    let newFaults :=
      match findSec? st.snap.secs secId with
      | none =>
        [⟨.danglingRef, billSite, target, "El precepto «" ++ secId ++ "» no existe en el corpus"⟩]
      | some s =>
        if !s.has oldPath then
          [⟨.danglingRef, billSite, target,
            "No existe el apartado origen «" ++ oldPath ++ "» en «" ++ secId ++ "»"⟩]
        else if oldPath != newPath && s.has newPath then
          [⟨.duplicateDesignation, billSite, target,
            "La nueva designación «" ++ newPath ++ "» ya existe en «" ++ secId ++ "»"⟩]
        else
          []
    { st with
      snap := applyOp st.snap op
      faults := st.faults ++ newFaults
      renumberings := st.renumberings ++ [(secId, oldPath, newPath, billSite)] }

  | .replaceText secId path _oldText newText billSite =>
    let target := if path == "" then secId else secId ++ "#" ++ path
    let targetFaults :=
      match findSec? st.snap.secs secId with
      | none =>
        [⟨.danglingRef, billSite, target, "El precepto «" ++ secId ++ "» no existe en el corpus"⟩]
      | some s =>
        if path != "" && !s.has path then
          [⟨.danglingRef, billSite, target,
            "El apartado «" ++ path ++ "» no existe en «" ++ secId ++ "»"⟩]
        else if !s.live path then
          [⟨.refToInactive, billSite, target,
            "No se puede modificar la redacción de «" ++ target ++ "» porque no está vigente"⟩]
        else
          []
    let textFaults := lintTextSlips secId path newText billSite
    { st with
      faults := st.faults ++ targetFaults ++ textFaults
      rewrites := st.rewrites ++ [(secId, path)] }

  | .setEffectiveDate targetId y m d billSite =>
    let conflicts :=
      st.effectiveDates.filterMap fun (t0, y0, m0, d0, site0) =>
        if t0 == targetId && (y0 != y || m0 != m || d0 != d) then
          some ⟨.contradiction, site0 ++ " / " ++ billSite, targetId,
            "Fechas de entrada en vigor contradictorias para «" ++ targetId ++ "»: " ++
            fmtDate y0 m0 d0 ++ " (" ++ site0 ++ ") frente a " ++ fmtDate y m d ++ " (" ++ billSite ++ ")"⟩
        else
          none
    { st with
      faults := st.faults ++ conflicts
      effectiveDates := st.effectiveDates ++ [(targetId, y, m, d, billSite)] }

  | .setDeadline topic days billSite =>
    let conflicts :=
      st.deadlines.filterMap fun (t0, d0, site0) =>
        if t0 == topic && d0 != days then
          some ⟨.contradiction, site0 ++ " / " ++ billSite, topic,
            "Plazos contradictorios para «" ++ topic ++ "»: " ++ toString d0 ++ " días (" ++ site0 ++
            ") frente a " ++ toString days ++ " días (" ++ billSite ++ ")"⟩
        else
          none
    { st with
      faults := st.faults ++ conflicts
      deadlines := st.deadlines ++ [(topic, days, billSite)] }

  | .addRuleConflict billSiteA billSiteB reason =>
    let f : BillFault :=
      ⟨.contradiction, billSiteA ++ " / " ++ billSiteB, billSiteA ++ " ↔ " ++ billSiteB, reason⟩
    { st with faults := st.faults ++ [f] }

  | .addSec secId billSite =>
    let newFaults :=
      match findSec? st.snap.secs secId with
      | some s =>
        if s.status == .inForce then
          [⟨.duplicateDesignation, billSite, secId, "El precepto «" ++ secId ++ "» ya existe y está vigente"⟩]
        else
          []
      | none => []
    { st with
      snap := applyOp st.snap op
      faults := st.faults ++ newFaults
      rewrites := st.rewrites ++ [(secId, "")] }

  | .setSubs secId path _ billSite =>
    { st with
      snap := applyOp st.snap op
      restructures := st.restructures ++ [(secId, path, billSite)] }

  | .cite srcSecId dstSecId dstPath billSite =>
    { st with cites := st.cites ++ [(srcSecId, dstSecId, dstPath, billSite)] }

  | .renumberSec oldId newId billSite =>
    let target := oldId ++ "→" ++ newId
    let newFaults :=
      match findSec? st.snap.secs oldId with
      | none =>
        [⟨.danglingRef, billSite, target, "El precepto «" ++ oldId ++ "» no existe en el corpus"⟩]
      | some _ =>
        match findSec? st.snap.secs newId with
        | some s =>
          if s.status == .inForce then
            [⟨.duplicateDesignation, billSite, target, "El precepto «" ++ newId ++ "» ya existe y está vigente"⟩]
          else
            []
        | none => []
    { st with
      snap := applyOp st.snap op
      faults := st.faults ++ newFaults
      secRenumberings := st.secRenumberings ++ [(oldId, newId, billSite)] }

  | .updateRef srcSecId _srcPath _oldDstSecId _oldDstPath newDstSecId newDstPath billSite =>
    let target := if newDstPath == "" then newDstSecId else newDstSecId ++ "#" ++ newDstPath
    let targetFaults :=
      match findSec? st.snap.secs newDstSecId with
      | none =>
        [⟨.danglingRef, billSite, target,
          "La concordancia en «" ++ srcSecId ++ "» apunta a un precepto inexistente «" ++ newDstSecId ++ "»"⟩]
      | some s =>
        if !s.live newDstPath then
          [⟨.danglingRef, billSite, target,
            "La concordancia en «" ++ srcSecId ++ "» apunta a «" ++ target ++ "» que no está vigente"⟩]
        else
          []
    { st with
      snap := applyOp st.snap op
      faults := st.faults ++ targetFaults }

/-- Whether a reference's citing text survives the patch: its provision is still in force and
the bill did not replace the text that contains it. -/
private def srcSurvives (st : LintState) (r : Ref) : Bool :=
  let srcId := r.src.sec.id
  (match findSec? st.snap.secs srcId with
   | some s => s.status == .inForce
   | none => true) &&
  !st.rewrites.any (fun (sid, p) => sid == srcId && pathWithin r.src.path p)

/-- Whether `(dstId, dstPath)` is an existing, in-force place in `secs`. -/
private def placeLive (secs : List Sec) (dstId dstPath : String) : Bool :=
  match findSec? secs dstId with
  | some s => s.live dstPath
  | none => false

/-- Site of the operation that removed `(dstId, dstPath)`, or `"(corpus)"`. -/
private def removalSite (st : LintState) (dstId dstPath : String) : String :=
  match st.deletions.find? (fun (sid, delP, _) => sid == dstId && pathMatchesOrUnder dstPath delP) with
  | some (_, _, s) => s
  | none =>
    match st.restructures.find? (fun (sid, p, _) => sid == dstId && pathStrictlyUnder dstPath p) with
    | some (_, _, s) => s
    | none => "(corpus)"

/-- Check the corpus's cross-references against the post-patch snapshot, reporting references the
bill breaks by suppression (`refToInactive`), renumbering without concordance (`wrongReference`),
or subdivision deletion or restructuring (`danglingRef`). `pre` holds the references before the
patch, position by position: a reference already broken before the patch is not a bill fault, and
a reference whose citing text the bill removes or rewrites is not checked. -/
private def checkCrossRefs (pre : CorpusSnapshot) (st : LintState) : List BillFault :=
  (pre.refs.zip st.snap.refs).filterMap fun ((_, r0), (label, r)) =>
    let dstId := r.dst.sec.id
    let dstPath := r.dst.path
    let dstTarget := if dstPath == "" then dstId else dstId ++ "#" ++ dstPath
    if !placeLive pre.secs r0.dst.sec.id r0.dst.path || !srcSurvives st r then none else
    match st.secRenumberings.find? (fun (o, _, _) => o == dstId) with
    | some (_, newId, site) =>
      some ⟨.wrongReference, site, dstTarget,
        "La referencia viva «" ++ label ++ "» sigue citando «" ++ dstId ++ "», renumerado a «" ++ newId ++
        "» sin disposición de concordancia"⟩
    | none =>
    match findSec? st.snap.secs dstId with
    | none => none
    | some secNow =>
      if secNow.status != .inForce then
        let site :=
          match st.suppressions.find? (fun (sid, _) => sid == dstId) with
          | some (_, s) => s
          | none => "(corpus)"
        some ⟨.refToInactive, site, dstTarget,
          "La referencia viva «" ++ label ++ "» queda apuntando a un precepto suprimido («" ++ dstId ++ "»)"⟩
      else
        match st.renumberings.find? (fun (sid, oldP, _, _) =>
            sid == dstId && dstPath != "" && pathMatchesOrUnder dstPath oldP) with
        | some (_, oldP, newP, site) =>
          some ⟨.wrongReference, site, dstTarget,
            "La referencia viva «" ++ label ++ "» sigue citando «" ++ oldP ++
            "» en «" ++ dstId ++ "», renumerado a «" ++ newP ++ "» sin disposición de concordancia"⟩
        | none =>
          if !secNow.has dstPath then
            some ⟨.danglingRef, removalSite st dstId dstPath, dstTarget,
              "La referencia viva «" ++ label ++ "» queda huérfana tras suprimir «" ++ dstTarget ++ "»"⟩
          else if !secNow.live dstPath then
            some ⟨.refToInactive, removalSite st dstId dstPath, dstTarget,
              "La referencia viva «" ++ label ++ "» apunta a un apartado inactivo («" ++ dstTarget ++ "»)"⟩
          else
            none

/-- Check every citation written by the bill against the post-patch snapshot. A citation from a
provision that the bill later suppresses is not checked. -/
private def checkCites (st : LintState) : List BillFault :=
  st.cites.filterMap fun (srcId, dstId, dstPath, site) =>
    let dstTarget := if dstPath == "" then dstId else dstId ++ "#" ++ dstPath
    let srcLive :=
      match findSec? st.snap.secs srcId with
      | some s => s.status == .inForce
      | none => true
    if !srcLive then none else
    match findSec? st.snap.secs dstId with
    | none =>
      some ⟨.danglingRef, site, dstTarget,
        "La nueva redacción de «" ++ srcId ++ "» cita «" ++ dstId ++ "», que no existe"⟩
    | some s =>
      if !s.has dstPath then
        some ⟨.danglingRef, site, dstTarget,
          "La nueva redacción de «" ++ srcId ++ "» cita «" ++ dstTarget ++ "», que no existe"⟩
      else if !s.live dstPath then
        some ⟨.refToInactive, site, dstTarget,
          "La nueva redacción de «" ++ srcId ++ "» cita «" ++ dstTarget ++ "», que no está vigente"⟩
      else
        none

/-- Lint a Spanish *Proyecto de Ley* (`patch`) against a snapshot of provisions (`secs`)
and live cross-references (`refs`), returning every detected `BillFault`. -/
def lintBill (secs : List Sec) (refs : List (String × Ref)) (patch : List AmendmentOp) : List BillFault :=
  let init : LintState := {
    snap := ⟨secs, refs⟩
    faults := []
    deletions := []
    suppressions := []
    renumberings := []
    effectiveDates := []
    deadlines := []
    rewrites := []
    restructures := []
    cites := []
    secRenumberings := []
  }
  let finalState := patch.foldl stepLint init
  finalState.faults ++ checkCrossRefs ⟨secs, refs⟩ finalState ++ checkCites finalState

/-! ### Separating wording checks from the structural lint

`lintBill` reads a replacement text only through `lintTextSlips`. So a text with no wording slip
can be replaced by `[]` without changing the result (`lintBill_map_stripText`). Replays of long
real acts use this to check each text in its own small kernel proof and run the full lint on the
stripped patch, which keeps kernel memory bounded. -/

/-- Drop the texts of a `replaceText` whose new text has no wording slip; other ops are unchanged. -/
def stripText : AmendmentOp → AmendmentOp
  | .replaceText s p o t site =>
    if (lintTextSlips s p t site).isEmpty then .replaceText s p [] [] site else .replaceText s p o t site
  | op => op

theorem lintTextSlips_nil (s p site : String) : lintTextSlips s p [] site = [] := by
  simp [lintTextSlips, missingWordPatterns, wrongLevelPatterns, listContains, parensScan]

private theorem stepLint_stripText (st : LintState) (op : AmendmentOp) :
    stepLint st (stripText op) = stepLint st op := by
  cases op with
  | replaceText s p o t site =>
    simp only [stripText]
    split
    · next h =>
      have ht : lintTextSlips s p t site = [] := List.isEmpty_iff.mp h
      simp only [stepLint, lintTextSlips_nil, ht]
    · rfl
  | _ => rfl

/-- Stripping slip-free replacement texts does not change the lint result. -/
theorem lintBill_map_stripText (secs : List Sec) (refs : List (String × Ref)) (patch : List AmendmentOp) :
    lintBill secs refs (patch.map stripText) = lintBill secs refs patch := by
  have hf : (fun st op => stepLint st (stripText op)) = stepLint := by
    funext st op; exact stepLint_stripText st op
  simp only [lintBill, List.foldl_map, hf]

/-- Pretty-print a `FaultKind` tag for human-readable `#eval` reports. -/
def fmtFaultKind : FaultKind → String
  | .danglingRef => "danglingRef"
  | .refToInactive => "refToInactive"
  | .wrongReference => "wrongReference"
  | .duplicateDesignation => "duplicateDesignation"
  | .designationGap => "designationGap"
  | .wrongWord => "wrongWord"
  | .missingWord => "missingWord"
  | .extraWord => "extraWord"
  | .punctuation => "punctuation"
  | .figureSlip => "figureSlip"
  | .contradiction => "contradiction"
  | .gap => "gap"
  | .impossibleRule => "impossibleRule"
  | .circular => "circular"
  | .conflictingDefinition => "conflictingDefinition"
  | .invertedRule => "invertedRule"
  | .expired => "expired"
  | .staleName => "staleName"
  | .heldUnconstitutional => "heldUnconstitutional"

/-- Format a list of `BillFault`s into a clean CLI/IDE summary string. -/
def formatReport (title : String) (faults : List BillFault) : String :=
  if faults.isEmpty then
    "=== " ++ title ++ " ===\nOK: 0 defectos detectados."
  else
    let header := "=== " ++ title ++ " (" ++ toString faults.length ++ " defectos) ===\n"
    let rec renderLines : List BillFault → Nat → List String
      | [], _ => []
      | f :: fs, i =>
        let line :=
          toString i ++ ". [" ++ fmtFaultKind f.kind ++ "] " ++ f.billSite ++
          " (" ++ f.target ++ "): " ++ f.detail
        line :: renderLines fs (i + 1)
    header ++ String.intercalate "\n" (renderLines faults 1)

end BillLint
