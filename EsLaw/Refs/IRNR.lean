import EsLaw.Kernel.Basic
import EsLaw.Const.CE
import EsLaw.Laws.CC
import EsLaw.Laws.CP
import EsLaw.Laws.IRNR
import EsLaw.Laws.IRPF
import EsLaw.Laws.IS
import EsLaw.Laws.LGT

/-! Verified live cross-references originating in Real Decreto Legislativo 5/2004, de 5 de marzo, por el que se aprueba el texto refundido de la Ley del Impuesto sobre la Renta de no Residentes. (BOE-A-2004-4527). -/

namespace EsLaw.Refs.IRNR
open EsLaw

noncomputable def refs_0 : List Ref := [
  ⟨⟨EsLaw.Laws.IRNR.«a4», "", none⟩, ⟨EsLaw.Const.CE.«a96», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a5», "", none⟩, ⟨EsLaw.Laws.IRNR.«a6», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a5», "", none⟩, ⟨EsLaw.Laws.IRNR.«a38», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a9», "", none⟩, ⟨EsLaw.Laws.IRNR.«a31», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a9», "", none⟩, ⟨EsLaw.Laws.LGT.«a41», "5", some 4⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a9», "", none⟩, ⟨EsLaw.Laws.IRNR.«a10», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a9», "", none⟩, ⟨EsLaw.Laws.IRNR.«a38», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a10», "", none⟩, ⟨EsLaw.Laws.IRNR.«a24», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a10», "", none⟩, ⟨EsLaw.Laws.IRNR.«a38», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a10», "", none⟩, ⟨EsLaw.Laws.IRNR.«a5», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a10», "", none⟩, ⟨EsLaw.Laws.LGT.«a188», "3", some 6⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a14», "", none⟩, ⟨EsLaw.Laws.IRNR.«a7», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a14», "", none⟩, ⟨EsLaw.Laws.IRPF.«a42», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a14», "", none⟩, ⟨EsLaw.Laws.IRPF.«a25», "2", some 6⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a14», "", none⟩, ⟨EsLaw.Laws.IS.«a21», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a14», "", none⟩, ⟨EsLaw.Laws.IRNR.«a3», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a18», "", none⟩, ⟨EsLaw.Laws.IRNR.«a24», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a18», "", none⟩, ⟨EsLaw.Laws.IRNR.«a25», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a18», "", none⟩, ⟨EsLaw.Laws.IS.«a15bis», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a18», "", none⟩, ⟨EsLaw.Laws.IRNR.«a15», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a18», "", none⟩, ⟨EsLaw.Laws.LGT.«a62», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a18», "", none⟩, ⟨EsLaw.Laws.LGT.«a167», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a18», "", none⟩, ⟨EsLaw.Laws.LGT.«a62», "5", some 6⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a19», "", none⟩, ⟨EsLaw.Laws.IRNR.«a18», "1/a", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a19», "", none⟩, ⟨EsLaw.Laws.IS.«a127», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a21», "", none⟩, ⟨EsLaw.Laws.IRNR.«a20», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a24», "", none⟩, ⟨EsLaw.Laws.IRPF.«a33», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a24», "", none⟩, ⟨EsLaw.Laws.IRPF.«a94», "1/a", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a24», "", none⟩, ⟨EsLaw.Laws.IRNR.«a13», "1/i", some 19⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a24», "", none⟩, ⟨EsLaw.Laws.IRPF.«a95bis», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a25», "", none⟩, ⟨EsLaw.Laws.IRNR.«a13», "1/i", some 19⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a27», "", none⟩, ⟨EsLaw.Laws.IRNR.«a12», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a28», "", none⟩, ⟨EsLaw.Laws.IRNR.«a9», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a28», "", none⟩, ⟨EsLaw.Laws.IRNR.«a31», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a28», "", none⟩, ⟨EsLaw.Laws.IRNR.«a24», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a28», "", none⟩, ⟨EsLaw.Laws.IRNR.«a25», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a28bis», "", none⟩, ⟨EsLaw.Laws.IRNR.«a28», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a28bis», "", none⟩, ⟨EsLaw.Laws.IRNR.«a13», "1/h", some 18⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a29», "", none⟩, ⟨EsLaw.Laws.IRNR.«a24», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a30», "", none⟩, ⟨EsLaw.Laws.IRNR.«a24», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a31», "", none⟩, ⟨EsLaw.Laws.IRNR.«a30», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a31», "", none⟩, ⟨EsLaw.Laws.IRNR.«a5», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a31», "", none⟩, ⟨EsLaw.Laws.IRNR.«a24», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a31», "", none⟩, ⟨EsLaw.Laws.IRNR.«a24», "6", some 5⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a31», "", none⟩, ⟨EsLaw.Laws.IRNR.«a26», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a31», "", none⟩, ⟨EsLaw.Laws.IRNR.«a44», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a31», "", none⟩, ⟨EsLaw.Laws.IRNR.«a14», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a31», "", none⟩, ⟨EsLaw.Laws.IRNR.«a14», "1/d", some 7⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a31», "", none⟩, ⟨EsLaw.Laws.IRNR.«a25», "2", some 11⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a34», "", none⟩, ⟨EsLaw.Laws.IRNR.«a7», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a36», "", none⟩, ⟨EsLaw.Laws.IRNR.«a31», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a36», "", none⟩, ⟨EsLaw.Laws.IRNR.«a25», "2", some 11⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a38», "", none⟩, ⟨EsLaw.Laws.IRNR.«a19», "4", some 5⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a39», "", none⟩, ⟨EsLaw.Laws.IRNR.«a14», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a39», "", none⟩, ⟨EsLaw.Laws.IRNR.«a25», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a39», "", none⟩, ⟨EsLaw.Laws.IRNR.«a25», "2", some 11⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a41», "", none⟩, ⟨EsLaw.Laws.IRNR.«a40», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a47», "", none⟩, ⟨EsLaw.Laws.LGT.«a39», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a48», "", none⟩, ⟨EsLaw.Laws.CC.«a1365», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a51», "", none⟩, ⟨EsLaw.Laws.LGT.«a133», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«a51», "", none⟩, ⟨EsLaw.Laws.LGT.«a139», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da1», "", none⟩, ⟨EsLaw.Laws.CP.«a305», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da1», "", none⟩, ⟨EsLaw.Laws.CP.«a305bis», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da1», "", none⟩, ⟨EsLaw.Laws.LGT.«a191», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da1», "", none⟩, ⟨EsLaw.Laws.LGT.«a192», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da1», "", none⟩, ⟨EsLaw.Laws.LGT.«a193», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da1», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "13/2º", some 54⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da1», "", none⟩, ⟨EsLaw.Laws.LGT.«a184», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da1», "", none⟩, ⟨EsLaw.Laws.LGT.«a95», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da3», "", none⟩, ⟨EsLaw.Laws.IRNR.«a19», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da3», "", none⟩, ⟨EsLaw.Laws.IRNR.«a25», "1/f", some 6⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da3», "", none⟩, ⟨EsLaw.Laws.IRNR.«a25», "1/a", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da5», "", none⟩, ⟨EsLaw.Laws.IRNR.«a31», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da6», "", none⟩, ⟨EsLaw.Laws.IRNR.«a18», "1/a", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da6», "", none⟩, ⟨EsLaw.Laws.IRNR.«a15», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da6», "", none⟩, ⟨EsLaw.Laws.IRNR.«a31», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da6», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da7», "", none⟩, ⟨EsLaw.Laws.IRPF.«a38», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da7», "", none⟩, ⟨EsLaw.Laws.IRNR.«a25», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da7», "", none⟩, ⟨EsLaw.Laws.IRNR.«a28», "", none⟩⟩
]
theorem refs_0_ok : refs_0.all Ref.ok = true := by decide +kernel
theorem refs_0_sound : ∀ r ∈ refs_0, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_0_ok

noncomputable def refs_1 : List Ref := [
  ⟨⟨EsLaw.Laws.IRNR.«da9», "", none⟩, ⟨EsLaw.Laws.IRNR.«a19», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da9», "", none⟩, ⟨EsLaw.Laws.IRNR.«a25», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da10», "", none⟩, ⟨EsLaw.Laws.IRNR.«a19», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«da10», "", none⟩, ⟨EsLaw.Laws.IS.«a30bis», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IRNR.«dt2», "", none⟩, ⟨EsLaw.Laws.IRNR.«a14», "", none⟩⟩
]
theorem refs_1_ok : refs_1.all Ref.ok = true := by decide +kernel
theorem refs_1_sound : ∀ r ∈ refs_1, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_1_ok

noncomputable def count : Nat := 85
end EsLaw.Refs.IRNR
