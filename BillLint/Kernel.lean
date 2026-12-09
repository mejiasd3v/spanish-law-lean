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
   words (`"párrafo 1."` / `"párrafo a)"` / `"apartado a)"`), and unbalanced parentheses in
   `replaceText`.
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
  | replaceText (secId : String) (path : String) (oldText newText : String) (billSite : String)
  /-- Fija la fecha de entrada en vigor (año, mes, día) de un precepto o del proyecto. -/
  | setEffectiveDate (targetId : String) (year month day : Nat) (billSite : String)
  /-- Fija un plazo numérico en días para un procedimiento o trámite concreto. -/
  | setDeadline (topic : String) (days : Nat) (billSite : String)
  /-- Registra un conflicto normativo explícito entre dos preceptos del proyecto. -/
  | addRuleConflict (billSiteA billSiteB reason : String)
  /-- Disposición de concordancia: actualiza una referencia cruzada viva tras una renumeración
      o sustitución de precepto. -/
  | updateRef (srcSecId srcPath oldDstSecId oldDstPath newDstSecId newDstPath : String) (billSite : String)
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

private def listContains : List Char → List Char → Bool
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

/-! ### Text-level checks for citation wording slips in `replaceText` -/

/-- Missing-word patterns commonly introduced during Spanish legislative drafting edits. -/
private def missingWordPatterns : List (String × String) := [
  ("previsto en el de la", "falta sustantivo («artículo»/«apartado») tras «previsto en el»"),
  ("dispuesto en el de la", "falta sustantivo («artículo»/«apartado») tras «dispuesto en el»"),
  ("previsto en el de esta", "falta sustantivo («artículo»/«apartado») tras «previsto en el»"),
  ("dispuesto en el de esta", "falta sustantivo («artículo»/«apartado») tras «dispuesto en el»"),
  ("previsto en la de la", "falta sustantivo («disposición»/«letra») tras «previsto en la»"),
  ("en el artículo de ", "falta el número de artículo tras «en el artículo»"),
  ("el apartado de ", "falta el número de apartado tras «el apartado»"),
  ("de la Ley de ", "falta número/año de la Ley tras «de la Ley»"),
  ("conforme a lo en el", "falta participio («dispuesto»/«previsto») tras «conforme a lo»")
]

/-- Wrong subdivision level-word patterns per Spanish *Directrices de técnica normativa*
(Directriz 31: numbered subdivisions are *apartados*, lettered subdivisions are *letras*,
never *párrafos*). -/
private def wrongLevelPatterns : List (String × String) := [
  ("el párrafo 1.", "nivel erróneo: use «apartado 1» en lugar de «párrafo 1.»"),
  ("el párrafo 2.", "nivel erróneo: use «apartado 2» en lugar de «párrafo 2.»"),
  ("el párrafo 3.", "nivel erróneo: use «apartado 3» en lugar de «párrafo 3.»"),
  ("el párrafo a)", "nivel erróneo: use «letra a)» en lugar de «párrafo a)»"),
  ("el párrafo b)", "nivel erróneo: use «letra b)» en lugar de «párrafo b)»"),
  ("el párrafo c)", "nivel erróneo: use «letra c)» en lugar de «párrafo c)»"),
  ("el apartado a)", "nivel erróneo: use «letra a)» en lugar de «apartado a)»"),
  ("el apartado b)", "nivel erróneo: use «letra b)» en lugar de «apartado b)»"),
  ("el apartado c)", "nivel erróneo: use «letra c)» en lugar de «apartado c)»"),
  ("artículo 0", "referencia malformada a «artículo 0»"),
  ("apartado 0", "referencia malformada a «apartado 0»")
]

/-- Inspect replacement prose for missing statutory words, wrong level words, and unbalanced
parentheses. -/
def lintTextSlips (secId path newText billSite : String) : List BillFault :=
  let target := if path == "" then secId else secId ++ "#" ++ path
  let missingFaults :=
    missingWordPatterns.filterMap fun (pat, msg) =>
      if containsSubstr newText pat then
        some ⟨.missingWord, billSite, target, "Redacción incompleta («" ++ pat ++ "»): " ++ msg⟩
      else
        none
  let levelFaults :=
    wrongLevelPatterns.filterMap fun (pat, msg) =>
      if containsSubstr newText pat then
        some ⟨.wrongReference, billSite, target, "Cita mal formada («" ++ pat ++ "»): " ++ msg⟩
      else
        none
  let parenFaults :=
    if parensUnbalanced newText.toList none 0 then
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
        let missingParent :=
          if parent != "" && !s.has parent then
            [⟨.danglingRef, billSite, target,
              "El apartado contenedor «" ++ parent ++ "» no existe en «" ++ secId ++ "»"⟩]
          else
            []
        let dupFault :=
          if s.has path then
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
        missingParent ++ dupFault ++ gapFault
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
    { st with faults := st.faults ++ targetFaults ++ textFaults }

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

/-- Check all live cross-references against the post-patch corpus snapshot, reporting references
broken by suppression (`refToInactive`), renumbering without concordance (`wrongReference`),
or subdivision deletion (`danglingRef`). -/
private def checkCrossRefs (st : LintState) : List BillFault :=
  st.snap.refs.filterMap fun (label, r) =>
    let dstId := r.dst.sec.id
    let dstPath := r.dst.path
    let dstTarget := if dstPath == "" then dstId else dstId ++ "#" ++ dstPath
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
            let site :=
              match st.deletions.find? (fun (sid, delP, _) =>
                  sid == dstId && pathMatchesOrUnder dstPath delP) with
              | some (_, _, s) => s
              | none => "(corpus)"
            some ⟨.danglingRef, site, dstTarget,
              "La referencia viva «" ++ label ++ "» queda huérfana tras suprimir «" ++ dstTarget ++ "»"⟩
          else if !secNow.live dstPath then
            let site :=
              match st.deletions.find? (fun (sid, delP, _) =>
                  sid == dstId && pathMatchesOrUnder dstPath delP) with
              | some (_, _, s) => s
              | none => "(corpus)"
            some ⟨.refToInactive, site, dstTarget,
              "La referencia viva «" ++ label ++ "» apunta a un apartado inactivo («" ++ dstTarget ++ "»)"⟩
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
  }
  let finalState := patch.foldl stepLint init
  finalState.faults ++ checkCrossRefs finalState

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
