import EsLaw.Kernel.Basic
import EsLaw.Const.CE
import EsLaw.Laws.ET
import EsLaw.Laws.LEC
import EsLaw.Laws.LGT
import EsLaw.Laws.LJCA
import EsLaw.Laws.LOPJ
import EsLaw.Laws.LPACAP

/-! Verified live cross-references originating in Ley 29/1998, de 13 de julio, reguladora de la Jurisdicción Contencioso-administrativa. (BOE-A-1998-16718). -/

namespace EsLaw.Refs.LJCA
open EsLaw

noncomputable def refs_0 : List Ref := [
  ⟨⟨EsLaw.Laws.LJCA.«a7», "", none⟩, ⟨EsLaw.Laws.LJCA.«a103», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a9», "", none⟩, ⟨EsLaw.Laws.LJCA.«a11», "1/a", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a9», "", none⟩, ⟨EsLaw.Laws.LJCA.«a8», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a9», "", none⟩, ⟨EsLaw.Laws.LJCA.«a10», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a10», "", none⟩, ⟨EsLaw.Laws.LJCA.«a122ter», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a11», "", none⟩, ⟨EsLaw.Laws.LJCA.«a10», "1/e", some 5⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a11», "", none⟩, ⟨EsLaw.Laws.LJCA.«a10», "1/k", some 11⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a11», "", none⟩, ⟨EsLaw.Laws.LJCA.«a122ter», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a12», "", none⟩, ⟨EsLaw.Laws.LOPJ.«a61», "1/1º", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a12», "", none⟩, ⟨EsLaw.Laws.LJCA.«a122ter», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a19», "", none⟩, ⟨EsLaw.Laws.LJCA.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a21», "", none⟩, ⟨EsLaw.Laws.LJCA.«a1», "3", some 6⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a21», "", none⟩, ⟨EsLaw.Laws.LJCA.«a49», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a29», "", none⟩, ⟨EsLaw.Laws.LJCA.«a78», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a32», "", none⟩, ⟨EsLaw.Laws.LJCA.«a29», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a32», "", none⟩, ⟨EsLaw.Laws.LJCA.«a31», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a36», "", none⟩, ⟨EsLaw.Laws.LJCA.«a34», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a37», "", none⟩, ⟨EsLaw.Laws.LJCA.«a34», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a37», "", none⟩, ⟨EsLaw.Laws.LJCA.«a111», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a45», "", none⟩, ⟨EsLaw.Laws.LJCA.«a19», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a45», "", none⟩, ⟨EsLaw.Laws.LJCA.«a56», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a46», "", none⟩, ⟨EsLaw.Laws.LJCA.«a29», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a46», "", none⟩, ⟨EsLaw.Laws.LJCA.«a30», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a46», "", none⟩, ⟨EsLaw.Laws.LJCA.«a44», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a47», "", none⟩, ⟨EsLaw.Laws.LJCA.«a45», "3", some 7⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a47», "", none⟩, ⟨EsLaw.Laws.LJCA.«a45», "5", some 9⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a48», "", none⟩, ⟨EsLaw.Laws.LJCA.«a49», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a48», "", none⟩, ⟨EsLaw.Laws.LJCA.«a48», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a48», "", none⟩, ⟨EsLaw.Laws.LJCA.«a79», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a49», "", none⟩, ⟨EsLaw.Laws.LJCA.«a47», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a51», "", none⟩, ⟨EsLaw.Laws.LJCA.«a29», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a52», "", none⟩, ⟨EsLaw.Laws.LJCA.«a51», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a55», "", none⟩, ⟨EsLaw.Laws.LPACAP.«a70», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a55», "", none⟩, ⟨EsLaw.Laws.LJCA.«a48», "4", some 3⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a57», "", none⟩, ⟨EsLaw.Laws.LJCA.«a61», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a58», "", none⟩, ⟨EsLaw.Laws.LJCA.«a69», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a60», "", none⟩, ⟨EsLaw.Laws.LJCA.«a56», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a62», "", none⟩, ⟨EsLaw.Laws.LJCA.«a61», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a63», "", none⟩, ⟨EsLaw.Laws.LEC.«a182», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a64», "", none⟩, ⟨EsLaw.Laws.LJCA.«a61», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a78», "", none⟩, ⟨EsLaw.Laws.LJCA.«a45», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a78», "", none⟩, ⟨EsLaw.Laws.LEC.«a182», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a78», "", none⟩, ⟨EsLaw.Laws.LJCA.«a54», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a78», "", none⟩, ⟨EsLaw.Laws.LJCA.«a61», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a78», "", none⟩, ⟨EsLaw.Laws.LEC.«a210», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a78», "", none⟩, ⟨EsLaw.Laws.LJCA.«a63», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a80», "", none⟩, ⟨EsLaw.Laws.LJCA.«a8», "6", some 8⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a81», "", none⟩, ⟨EsLaw.Laws.LJCA.«a8», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a84», "", none⟩, ⟨EsLaw.Laws.LJCA.«a133», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a87», "", none⟩, ⟨EsLaw.Laws.LJCA.«a91», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a87bis», "", none⟩, ⟨EsLaw.Laws.LJCA.«a93», "3", some 2⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a87ter», "", none⟩, ⟨EsLaw.Laws.LJCA.«a128», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a87ter», "", none⟩, ⟨EsLaw.Laws.LJCA.«a87bis», "3", some 2⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a89», "", none⟩, ⟨EsLaw.Laws.LJCA.«a102bis», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a90», "", none⟩, ⟨EsLaw.Laws.LJCA.«a88», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a90», "", none⟩, ⟨EsLaw.Laws.LJCA.«a89», "5", some 10⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a90», "", none⟩, ⟨EsLaw.Laws.LJCA.«a89», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a91», "", none⟩, ⟨EsLaw.Laws.LJCA.«a133», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a92», "", none⟩, ⟨EsLaw.Laws.LJCA.«a102bis», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a93», "", none⟩, ⟨EsLaw.Laws.LJCA.«a5», "3", some 2⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a93», "", none⟩, ⟨EsLaw.Laws.LJCA.«a139», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a94», "", none⟩, ⟨EsLaw.Laws.LJCA.«a89», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a94», "", none⟩, ⟨EsLaw.Laws.LJCA.«a92», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a103», "", none⟩, ⟨EsLaw.Laws.LJCA.«a109», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a104», "", none⟩, ⟨EsLaw.Laws.LJCA.«a71», "1/c", some 3⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a106», "", none⟩, ⟨EsLaw.Laws.LJCA.«a104», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a110», "", none⟩, ⟨EsLaw.Laws.LJCA.«a80», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a111», "", none⟩, ⟨EsLaw.Laws.LJCA.«a37», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a111», "", none⟩, ⟨EsLaw.Laws.LJCA.«a110», "5/b", some 9⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a112», "", none⟩, ⟨EsLaw.Laws.LJCA.«a48», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a113», "", none⟩, ⟨EsLaw.Laws.LJCA.«a77», "3", some 2⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a114», "", none⟩, ⟨EsLaw.Const.CE.«a53», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a116», "", none⟩, ⟨EsLaw.Laws.LJCA.«a48», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a116», "", none⟩, ⟨EsLaw.Laws.LJCA.«a117», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a120», "", none⟩, ⟨EsLaw.Laws.LJCA.«a57», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a122», "", none⟩, ⟨EsLaw.Laws.LJCA.«a63», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a122bis», "", none⟩, ⟨EsLaw.Laws.LJCA.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a122bis», "", none⟩, ⟨EsLaw.Const.CE.«a20», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a123», "", none⟩, ⟨EsLaw.Laws.LJCA.«a27», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a127bis», "", none⟩, ⟨EsLaw.Laws.LJCA.«a46», "", none⟩⟩
]
theorem refs_0_ok : refs_0.all Ref.ok = true := by decide +kernel
theorem refs_0_sound : ∀ r ∈ refs_0, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_0_ok

noncomputable def refs_1 : List Ref := [
  ⟨⟨EsLaw.Laws.LJCA.«a127ter», "", none⟩, ⟨EsLaw.Laws.LJCA.«a48», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a127ter», "", none⟩, ⟨EsLaw.Laws.LJCA.«a57», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a127ter», "", none⟩, ⟨EsLaw.Laws.LJCA.«a71», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a127ter», "", none⟩, ⟨EsLaw.Laws.LJCA.«a63», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a127quinquies», "", none⟩, ⟨EsLaw.Laws.LJCA.«a78», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a134», "", none⟩, ⟨EsLaw.Laws.LJCA.«a104», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a134», "", none⟩, ⟨EsLaw.Laws.LJCA.«a107», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a135», "", none⟩, ⟨EsLaw.Laws.LJCA.«a130», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a135», "", none⟩, ⟨EsLaw.Laws.LJCA.«a63», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a135», "", none⟩, ⟨EsLaw.Laws.LJCA.«a131», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«a139», "", none⟩, ⟨EsLaw.Laws.LJCA.«a93», "4", some 3⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«da1», "", none⟩, ⟨EsLaw.Laws.LJCA.«a1», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«da5», "", none⟩, ⟨EsLaw.Laws.ET.«a1», "3/a", some 3⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«da9», "", none⟩, ⟨EsLaw.Laws.LJCA.«a1», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«da10», "", none⟩, ⟨EsLaw.Laws.LJCA.«a3», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«da10», "", none⟩, ⟨EsLaw.Laws.LGT.«a81», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LJCA.«dt7», "", none⟩, ⟨EsLaw.Laws.LJCA.«a127», "", none⟩⟩
]
theorem refs_1_ok : refs_1.all Ref.ok = true := by decide +kernel
theorem refs_1_sound : ∀ r ∈ refs_1, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_1_ok

noncomputable def count : Nat := 97
end EsLaw.Refs.LJCA
