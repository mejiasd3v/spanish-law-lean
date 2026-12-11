import BillLint.Kernel

/-!
# Regression checks for the BillLint kernel

Small kernel-checked facts that pin the behaviour fixed during the audit of `BillLint.Kernel`:
enumeration markers are not parenthesis closers, references already broken before a bill are not
bill faults, references from text the bill removes are not checked, citations written by the bill
are checked after the whole patch, and restructuring a provision can orphan a live reference.
-/

namespace BillLint.KernelChecks
open EsLaw BillLint

/-! ### Parentheses -/

theorem marker_letter : textParensUnbalanced "a) Los actos de las Entidades locales." = false := by decide +kernel
theorem marker_compact_citation :
    textParensUnbalanced "el citado artículo 49.1.c) no será de aplicación" = false := by decide +kernel
theorem marker_ordinal : textParensUnbalanced "2.º) Los demás supuestos." = false := by decide +kernel
theorem real_parens_ok : textParensUnbalanced "a) Los actos (incluidos los presuntos)." = false := by decide +kernel
theorem unclosed_paren : textParensUnbalanced "Los actos (sin cerrar." = true := by decide +kernel
theorem word_is_not_marker : textParensUnbalanced "Los actos sin abrir) y más." = true := by decide +kernel

/-! ### Cross-references -/

def secA : Sec := ⟨"L/a1", .inForce, [("1", .inForce), ("2", .inForce)]⟩
def secB : Sec := ⟨"L/a2", .inForce, []⟩
def secDead : Sec := ⟨"L/a3", .suppressed, []⟩

/-- `a2` cites `a1.2`, `a1` cites the already suppressed `a3`. -/
def refs : List (String × Ref) := [
  ("a2 → a1.2", ⟨⟨secB, "", none⟩, ⟨secA, "2", some 1⟩⟩),
  ("a1 → a3", ⟨⟨secA, "", none⟩, ⟨secDead, "", none⟩⟩)
]

/-- A reference broken before the bill is a corpus fault, not a bill fault. -/
theorem pre_broken_not_reported : lintBill [secA, secB, secDead] refs [] = [] := by decide +kernel

/-- Deleting a cited subdivision breaks the reference. -/
theorem delete_cited_reported :
    (lintBill [secA, secB, secDead] refs [.deleteSub "L/a1" "2" "Uno"]).map (·.kind) = [.danglingRef] := by
  decide +kernel

/-- If the bill also suppresses the citing provision, the reference goes with it. -/
theorem citing_text_removed :
    lintBill [secA, secB, secDead] refs [.deleteSub "L/a1" "2" "Uno", .suppressSec "L/a2" "Dos"] = [] := by
  decide +kernel

/-- If the bill rewrites the citing provision, its old citations are gone. -/
theorem citing_text_rewritten :
    lintBill [secA, secB, secDead] refs [.deleteSub "L/a1" "2" "Uno", .replaceText "L/a2" "" [] [] "Dos"] = [] := by
  decide +kernel

/-- Rewriting `a1` with only an apartado 1 orphans the live reference to `a1.2`. -/
theorem restructure_orphans_ref :
    (lintBill [secA, secB, secDead] refs [.setSubs "L/a1" "" ["1"] "Uno"]).map (·.billSite) = ["Uno"] := by
  decide +kernel

/-- A citation written by the bill must point to a live place after the whole patch. -/
theorem new_cite_to_suppressed :
    (lintBill [secA, secB, secDead] refs [.cite "L/a2" "L/a3" "" "Uno"]).map (·.kind) = [.refToInactive] := by
  decide +kernel

theorem new_cite_to_added :
    lintBill [secA, secB, secDead] refs [.cite "L/a2" "L/a4" "" "Uno", .addSec "L/a4" "Dos"] = [] := by
  decide +kernel

/-- Renumbering a cited provision without a concordance is a `wrongReference`. -/
theorem renumber_cited_sec :
    (lintBill [secA, secB, secDead] refs [.renumberSec "L/a1" "L/a1bis" "Uno"]).map (·.kind) =
      [.wrongReference] := by
  decide +kernel

/-- Adding a designation that exists only as a repealed subdivision is not a duplicate. -/
theorem refill_repealed_designation :
    lintBill [⟨"L/a5", .inForce, [("1", .inForce), ("2", .repealed)]⟩] [] [.addSub "L/a5" "2" "Uno"] = [] := by
  decide +kernel

theorem duplicate_live_designation :
    (lintBill [⟨"L/a5", .inForce, [("1", .inForce), ("2", .inForce)]⟩] [] [.addSub "L/a5" "2" "Uno"]).map (·.kind) =
      [.duplicateDesignation] := by
  decide +kernel

end BillLint.KernelChecks
