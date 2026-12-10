import EsLaw.Kernel.Basic
import EsLaw.Laws.CP
import EsLaw.Laws.IVA
import EsLaw.Laws.LGT
import EsLaw.Laws.RGR
import EsLaw.Laws.RGRST
import EsLaw.Laws.RIVA

/-! Verified live cross-references originating in Real Decreto 2063/2004, de 15 de octubre, por el que se aprueba el Reglamento general del régimen sancionador tributario. (BOE-A-2004-18398). -/

namespace EsLaw.Refs.RGRST
open EsLaw

noncomputable def refs_0 : List Ref := [
  ⟨⟨EsLaw.Laws.RGRST.«a1», "", none⟩, ⟨EsLaw.Laws.LGT.«a1», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a2», "", none⟩, ⟨EsLaw.Laws.LGT.«a179», "3", some 7⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a3», "", none⟩, ⟨EsLaw.Laws.LGT.«a191», "6", some 11⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a4», "", none⟩, ⟨EsLaw.Laws.LGT.«a184», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a4», "", none⟩, ⟨EsLaw.Laws.LGT.«a184», "3/a", some 3⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a4», "", none⟩, ⟨EsLaw.Laws.LGT.«a184», "3/b", some 7⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a5», "", none⟩, ⟨EsLaw.Laws.LGT.«a187», "1/a", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a5», "", none⟩, ⟨EsLaw.Laws.RGRST.«a3», "3", some 2⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a6», "", none⟩, ⟨EsLaw.Laws.LGT.«a187», "1/c", some 5⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a7», "", none⟩, ⟨EsLaw.Laws.RGR.«a124», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a8», "", none⟩, ⟨EsLaw.Laws.LGT.«a191», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a8», "", none⟩, ⟨EsLaw.Laws.LGT.«a191», "6", some 11⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a8», "", none⟩, ⟨EsLaw.Laws.LGT.«a192», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a8», "", none⟩, ⟨EsLaw.Laws.LGT.«a193», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a10», "", none⟩, ⟨EsLaw.Laws.LGT.«a191», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a10», "", none⟩, ⟨EsLaw.Laws.LGT.«a192», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a10», "", none⟩, ⟨EsLaw.Laws.LGT.«a193», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a10», "", none⟩, ⟨EsLaw.Laws.LGT.«a195», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a11», "", none⟩, ⟨EsLaw.Laws.LGT.«a191», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a11», "", none⟩, ⟨EsLaw.Laws.LGT.«a192», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a11», "", none⟩, ⟨EsLaw.Laws.LGT.«a193», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a11», "", none⟩, ⟨EsLaw.Laws.LGT.«a195», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a12», "", none⟩, ⟨EsLaw.Laws.LGT.«a191», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a12», "", none⟩, ⟨EsLaw.Laws.LGT.«a192», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a12», "", none⟩, ⟨EsLaw.Laws.LGT.«a193», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a12», "", none⟩, ⟨EsLaw.Laws.LGT.«a195», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a13», "", none⟩, ⟨EsLaw.Laws.LGT.«a195», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a14», "", none⟩, ⟨EsLaw.Laws.LGT.«a198», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a15», "", none⟩, ⟨EsLaw.Laws.LGT.«a199», "4", some 3⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a15», "", none⟩, ⟨EsLaw.Laws.LGT.«a199», "5", some 4⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a15», "", none⟩, ⟨EsLaw.Laws.LGT.«a199», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a15», "", none⟩, ⟨EsLaw.Laws.LGT.«a179», "3", some 7⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a15», "", none⟩, ⟨EsLaw.Laws.LGT.«a27», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a16», "", none⟩, ⟨EsLaw.Laws.LGT.«a200», "3", some 9⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a16», "", none⟩, ⟨EsLaw.Laws.RIVA.«a61decies», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a16», "", none⟩, ⟨EsLaw.Laws.LGT.«a200», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a17», "", none⟩, ⟨EsLaw.Laws.LGT.«a201», "2/b", some 3⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a17», "", none⟩, ⟨EsLaw.Laws.LGT.«a201», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a18», "", none⟩, ⟨EsLaw.Laws.LGT.«a203», "5", some 12⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a18», "", none⟩, ⟨EsLaw.Laws.LGT.«a203», "4/a", some 9⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a18», "", none⟩, ⟨EsLaw.Laws.LGT.«a203», "5/c", some 15⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a19», "", none⟩, ⟨EsLaw.Laws.LGT.«a206», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a22», "", none⟩, ⟨EsLaw.Laws.RGRST.«a25», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a23», "", none⟩, ⟨EsLaw.Laws.LGT.«a210», "5", some 4⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a24», "", none⟩, ⟨EsLaw.Laws.RGRST.«a29», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a25», "", none⟩, ⟨EsLaw.Laws.LGT.«a209», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a26», "", none⟩, ⟨EsLaw.Laws.LGT.«a208», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a26», "", none⟩, ⟨EsLaw.Laws.RGRST.«a28», "5", some 4⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a26», "", none⟩, ⟨EsLaw.Laws.LGT.«a209», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a27», "", none⟩, ⟨EsLaw.Laws.LGT.«a104», "2", some 3⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a27», "", none⟩, ⟨EsLaw.Laws.RGRST.«a25», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a28», "", none⟩, ⟨EsLaw.Laws.LGT.«a208», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a28», "", none⟩, ⟨EsLaw.Laws.LGT.«a155», "5", some 10⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a30», "", none⟩, ⟨EsLaw.Laws.LGT.«a186», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a31», "", none⟩, ⟨EsLaw.Laws.RGRST.«a22», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a32», "", none⟩, ⟨EsLaw.Laws.CP.«a305», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a32», "", none⟩, ⟨EsLaw.Laws.CP.«a305bis», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a33», "", none⟩, ⟨EsLaw.Laws.CP.«a310», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a33», "", none⟩, ⟨EsLaw.Laws.CP.«a306», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«a33», "", none⟩, ⟨EsLaw.Laws.CP.«a308», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«da3», "", none⟩, ⟨EsLaw.Laws.IVA.«a170», "2/4º", some 5⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«da3», "", none⟩, ⟨EsLaw.Laws.LGT.«a191», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«da3», "", none⟩, ⟨EsLaw.Laws.LGT.«a193», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RGRST.«dt», "", none⟩, ⟨EsLaw.Laws.RGRST.«a26», "1", some 0⟩⟩
]
theorem refs_0_ok : refs_0.all Ref.ok = true := by decide +kernel
theorem refs_0_sound : ∀ r ∈ refs_0, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_0_ok

noncomputable def count : Nat := 64
end EsLaw.Refs.RGRST
