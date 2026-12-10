import EsLaw.Rules.CE
import EsLaw.Rules.LGob
import EsLaw.Rules.LOTC

/-!
# Law-wide theorems over the rules layer

Each theorem is checked by Lean's kernel over the generated rule data. They state properties of
the *encoded reading* (`Norm` values), not of the law itself: a theorem about `who` or `what`
is only as good as the curation in `rules/<CODE>.json`.
-/

namespace EsLaw.Rules
open EsLaw

/-- Kinds that place a legal position on someone, so the rule must say on whom. -/
def needsBearer : NKind → Bool
  | .duty | .prohibition | .power | .competence | .right | .exemption => true
  | _ => false

/-- The rule names its bearer when its kind needs one. -/
def bearerNamed (n : Norm) : Bool := !needsBearer n.kind || n.who != ""

/-- Every `(who, what)` pair of a `power` rule. -/
def powers (cs : List Coverage) : List (String × String) :=
  (Coverage.norms cs).filterMap (fun p => if p.2.kind == .power then some (p.2.who, p.2.what) else none)

/-! ## Ley del Gobierno -/

/-- Every duty, prohibition, power, competence, right, and exemption in the Ley del Gobierno
names who bears or holds it. -/
theorem lgob_bearers_named :
    (Coverage.norms LGob.allCoverages).all (fun p => bearerNamed p.2) = true := by decide +kernel

/-- Every provision cited by a Ley del Gobierno rule (in the CE, the Código Civil, the
LPACAP, or the Ley del Gobierno itself) exists and is in force. -/
theorem lgob_refs_inForce :
    (Coverage.norms LGob.allCoverages).all (fun p => p.2.refs.all Loc.inForce) = true := by
  decide +kernel

/-- The lettered limits on a Government in office *en funciones* (Art. 21.4 and 21.5). -/
noncomputable def caretakerItems : List Item :=
  LGob.cov_a21.items.filter (fun it => it.loc.path.startsWith "4/" || it.loc.path.startsWith "5/")

/-- Art. 21.4–5 of the Ley del Gobierno withdraw from a Government *en funciones* exactly five
powers, and each one is a power that the same law grants in ordinary times: to the President
(Art. 2.2.c, d, e) or to the Consejo de Ministros (Art. 5.1.a, b). No caretaker limit is vacuous. -/
theorem lgob_caretaker_limits_withdraw_granted_powers :
    caretakerItems.length = 5 ∧
    caretakerItems.all (fun it => it.rules.all (fun n => n.kind == .prohibition &&
      ((n.who == "El Presidente del Gobierno en funciones" &&
          (powers LGob.allCoverages).contains ("El Presidente del Gobierno", n.what)) ||
       (n.who == "El Gobierno en funciones" &&
          (powers LGob.allCoverages).contains ("El Consejo de Ministros", n.what))))) = true := by
  decide +kernel

/-! ## Ley Orgánica del Tribunal Constitucional (partial curation) -/

/-- Every curated LOTC rule that needs a bearer names one. -/
theorem lotc_bearers_named :
    (Coverage.norms LOTC.allCoverages).all (fun p => bearerNamed p.2) = true := by decide +kernel

/-- Art. 46.1.a LOTC still cites Art. 45 ("en los casos de los artículos cuarenta y dos y
cuarenta y cinco"), but Art. 45 is repealed (Ley Orgánica 8/1984): the cited place exists and is
not in force. -/
theorem lotc_a46_cites_repealed_a45 :
    (Coverage.norms [LOTC.cov_a46]).any (fun p => p.2.refs.any (fun l =>
      l.sec.id == "BOE-A-1979-23709/a45" && l.valid && !l.inForce)) = true := by decide +kernel

/-- Apart from that citation of Art. 45, every provision cited by a curated LOTC rule (in the
CE or the LOTC) exists and is in force. -/
theorem lotc_refs_inForce_except_a45 :
    (Coverage.norms LOTC.allCoverages).all (fun p => p.2.refs.all (fun l =>
      l.inForce || l.sec.id == "BOE-A-1979-23709/a45")) = true := by decide +kernel

/-! ## Constitución Española -/

/-- Every hand-curated CE rule that needs a bearer names one. (Auto-classified rules may leave
`who` empty when the text names nobody; that is reported, not hidden.) -/
theorem ce_curated_bearers_named :
    (Coverage.norms CE.allCoverages).all (fun p => p.1 != .curated || bearerNamed p.2) = true := by
  decide +kernel

/-- Every intra-CE provision cited by any CE rule exists and is in force. -/
theorem ce_refs_inForce :
    (Coverage.norms CE.allCoverages).all (fun p => p.2.refs.all Loc.inForce) = true := by
  decide +kernel

end EsLaw.Rules
