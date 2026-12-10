import Lean

/-!
# Trust-base audit over every project declaration

Run with `lake env lean --run tools/audit_axioms.lean <Module> ...` (`tools/audit.sh` passes every
module of the `EsLaw`, `BillLint`, `TitleX`, `TaxCalc`, and `TaxMandate` libraries).

The program imports the given modules and checks every constant whose defining module belongs to
one of those libraries, including auxiliary, private, and generated declarations:

* no constant is an `axiom` declared in the project;
* no constant is `unsafe`, or carries `@[implemented_by]` or `@[extern]`;
* the axioms that any constant transitively depends on are a subset of
  `propext`, `Classical.choice`, and `Quot.sound` (so `sorryAx`, `Lean.ofReduceBool`
  from `native_decide` / `decide +native`, and `Lean.trustCompiler` fail the audit).

Project bodies are walked directly from the kernel terms in the `.olean` files. Lean core
dependencies use the axiom lists that core precomputes at export time.
Exit code 0 on success, 1 on any violation.
-/

open Lean

def projectRoots : List Name := [`EsLaw, `BillLint, `TitleX, `TaxCalc, `TaxMandate]

def allowedAxioms : List Name := [``propext, ``Classical.choice, ``Quot.sound]

def isProjectModule (m : Name) : Bool := projectRoots.contains m.getRoot

/-- Memoized axiom closure: walks kernel terms of project constants, defers to
`Lean.collectAxioms` (core's export-time lists) for Lean core constants. -/
partial def axiomsOf (inProject : Name → Bool) (c : Name) :
    StateT (NameMap (Array Name)) CoreM (Array Name) := do
  if let some axs := (← get).find? c then return axs
  modify (·.insert c #[])  -- sentinel against cycles (inductive ↔ constructor)
  let env ← getEnv
  let axs ← if !inProject c then collectAxioms c else do
    let mut acc : NameSet := {}
    let deps : Array Expr ← match env.find? c with
      | some (.axiomInfo v)  => acc := acc.insert c; pure #[v.type]
      | some (.defnInfo v)   => pure #[v.type, v.value]
      | some (.thmInfo v)    => pure #[v.type, v.value]
      | some (.opaqueInfo v) => pure #[v.type, v.value]
      | some (.ctorInfo v)   => pure #[v.type]
      | some (.recInfo v)    => pure #[v.type]
      | some (.inductInfo v) => pure (#[v.type] ++ v.ctors.toArray.map (mkConst ·))
      | some (.quotInfo _)   => pure #[]
      | none => throwError "audit_axioms: constant {c} has no kernel body"
    for e in deps do
      for d in e.getUsedConstants do
        for ax in (← axiomsOf inProject d) do acc := acc.insert ax
    pure (acc.toArray.qsort Name.lt)
  modify (·.insert c axs)
  return axs

def main (args : List String) : IO UInt32 := do
  let t0 ← IO.monoMsNow
  if args.isEmpty then
    IO.eprintln "usage: lean --run tools/audit_axioms.lean <Module> ..."
    return 2
  initSearchPath (← findSysroot)
  let imports := args.toArray.map fun m => ({ module := m.toName } : Import)
  let env ← importModules imports {} (trustLevel := 0) (loadExts := false)
  let t1 ← IO.monoMsNow
  let modNames := env.header.moduleNames
  let inProject (c : Name) : Bool :=
    match env.getModuleIdxFor? c with
    | some i => isProjectModule (modNames[i.toNat]?.getD .anonymous)
    | none => false
  let projectMods := modNames.filter isProjectModule
  let mut names : Array Name := #[]
  let mut violations : Array String := #[]
  for (n, ci) in env.constants.map₁.toList do
    unless inProject n do continue
    names := names.push n
    match ci with
    | .axiomInfo _ => violations := violations.push s!"axiom declared in project: {n}"
    | _ => pure ()
    -- Lean itself generates `T.ctorIdx` with `@[implemented_by T.ctorIdx._impl]` (unsafe) for
    -- every inductive type; those compiler helpers are the only allowed exception.
    let generatedImpl := n matches .str (.str _ "ctorIdx") "_impl"
    if ci.isUnsafe && !generatedImpl then
      violations := violations.push s!"unsafe declaration: {n}"
    if let some impl := Compiler.getImplementedBy? env n then
      unless n matches .str _ "ctorIdx" && impl == n.str "_impl" do
        violations := violations.push s!"@[implemented_by {impl}] on: {n}"
    if isExtern env n then
      violations := violations.push s!"@[extern] on: {n}"
  -- Walk project bodies directly; use core's precomputed axiom lists for everything else.
  let privateEnv := env.setExporting false
  let ctx : Core.Context := { fileName := "<audit>", fileMap := default, maxHeartbeats := 0 }
  let job : StateT (NameMap (Array Name)) CoreM (Array (Name × Array Name)) :=
    names.mapM fun n => return (n, ← axiomsOf inProject n)
  let (results, _) ← (job.run' {}).toIO ctx { env := privateEnv }
  let mut used : NameSet := {}
  let mut perAxiom : NameMap Nat := {}
  let mut axiomFree := 0
  let mut offenders := 0
  for (n, axs) in results do
    if axs.isEmpty then axiomFree := axiomFree + 1
    for ax in axs do
      used := used.insert ax
      perAxiom := perAxiom.insert ax ((perAxiom.find? ax).getD 0 + 1)
      unless allowedAxioms.contains ax do
        offenders := offenders + 1
        if offenders ≤ 50 then
          violations := violations.push s!"{n} depends on forbidden axiom {ax}"
  if offenders > 50 then
    violations := violations.push s!"... and {offenders - 50} more forbidden-axiom dependencies"
  let t2 ← IO.monoMsNow
  let theorems := (names.filter fun n => (env.find? n).any (·.isTheorem)).size
  IO.println s!"audit_axioms: {projectMods.size} modules, {names.size} declarations ({theorems} theorems) checked"
  IO.println s!"audit_axioms: axioms used anywhere: {used.toList.map toString}"
  IO.println s!"audit_axioms: {axiomFree} declarations use no axiom; per axiom: {perAxiom.toList.map fun (a, k) => s!"{a} {k}"}"
  IO.println s!"audit_axioms: import {t1 - t0} ms, check {t2 - t1} ms"
  if violations.isEmpty then
    IO.println "OK: every project declaration depends only on propext, Classical.choice, Quot.sound"
    return 0
  else
    for v in violations do IO.eprintln s!"FAIL: {v}"
    return 1
