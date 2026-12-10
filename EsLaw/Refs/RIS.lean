import EsLaw.Kernel.Basic
import EsLaw.Laws.IRNR
import EsLaw.Laws.IRPF
import EsLaw.Laws.IS
import EsLaw.Laws.LGT
import EsLaw.Laws.RGAT
import EsLaw.Laws.RGR
import EsLaw.Laws.RIS
import EsLaw.Laws.RIVA

/-! Verified live cross-references originating in Real Decreto 634/2015, de 10 de julio, por el que se aprueba el Reglamento del Impuesto sobre Sociedades. (BOE-A-2015-7771). -/

namespace EsLaw.Refs.RIS
open EsLaw

noncomputable def refs_0 : List Ref := [
  ⟨⟨EsLaw.Laws.RIS.«a3», "", none⟩, ⟨EsLaw.Laws.IS.«a12», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a4», "", none⟩, ⟨EsLaw.Laws.IS.«a11», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a5», "", none⟩, ⟨EsLaw.Laws.IS.«a12», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a8», "", none⟩, ⟨EsLaw.Laws.RIS.«a9», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a9», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a10», "", none⟩, ⟨EsLaw.Laws.IS.«a14», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a11», "", none⟩, ⟨EsLaw.Laws.IS.«a112», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a11», "", none⟩, ⟨EsLaw.Laws.IS.«a125», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a13», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a13», "", none⟩, ⟨EsLaw.Laws.RIS.«a14», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a13», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "3", some 10⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a13», "", none⟩, ⟨EsLaw.Laws.RIS.«a15», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a13», "", none⟩, ⟨EsLaw.Laws.RIS.«a16», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a13», "", none⟩, ⟨EsLaw.Laws.IS.«a65», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a13», "", none⟩, ⟨EsLaw.Laws.IS.«a22», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a14», "", none⟩, ⟨EsLaw.Laws.RIS.«a13», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a15», "", none⟩, ⟨EsLaw.Laws.RIS.«a13», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a15», "", none⟩, ⟨EsLaw.Laws.IS.«a101», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a15», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "13", some 50⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a16», "", none⟩, ⟨EsLaw.Laws.RIS.«a17», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a16», "", none⟩, ⟨EsLaw.Laws.RIS.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a16», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "4", some 20⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a16», "", none⟩, ⟨EsLaw.Laws.IS.«a101», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a16», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "13", some 50⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a17», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a17», "", none⟩, ⟨EsLaw.Laws.RIS.«a16», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a18», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a18», "", none⟩, ⟨EsLaw.Laws.RIS.«a16», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a19», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a19», "", none⟩, ⟨EsLaw.Laws.LGT.«a101», "4/b", some 7⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a19», "", none⟩, ⟨EsLaw.Laws.LGT.«a223», "3", some 2⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a19», "", none⟩, ⟨EsLaw.Laws.LGT.«a232», "3", some 9⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a19», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "12/3º", some 46⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a19», "", none⟩, ⟨EsLaw.Laws.LGT.«a142», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a20», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "11", some 40⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a22», "", none⟩, ⟨EsLaw.Laws.RIS.«a25», "8", some 17⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a22», "", none⟩, ⟨EsLaw.Laws.RIS.«a15», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a22», "", none⟩, ⟨EsLaw.Laws.RIS.«a16», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a23», "", none⟩, ⟨EsLaw.Laws.LGT.«a29», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a23», "", none⟩, ⟨EsLaw.Laws.RIS.«a21», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a29», "", none⟩, ⟨EsLaw.Laws.RIS.«a31», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a29», "", none⟩, ⟨EsLaw.Laws.RIS.«a25», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a31», "", none⟩, ⟨EsLaw.Laws.RIS.«a32», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a31», "", none⟩, ⟨EsLaw.Laws.RIS.«a36», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a32», "", none⟩, ⟨EsLaw.Laws.RIS.«a22», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a37», "", none⟩, ⟨EsLaw.Laws.IS.«a19», "2", some 6⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a37», "", none⟩, ⟨EsLaw.Laws.RIS.«a13», "3", some 7⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a37», "", none⟩, ⟨EsLaw.Laws.RIS.«a16», "1/a", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a37», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "13", some 50⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a37», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a37», "", none⟩, ⟨EsLaw.Laws.RIS.«a16», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a38», "", none⟩, ⟨EsLaw.Laws.IS.«a35», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a39», "", none⟩, ⟨EsLaw.Laws.IS.«a23», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a39», "", none⟩, ⟨EsLaw.Laws.LGT.«a29», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a40», "", none⟩, ⟨EsLaw.Laws.IS.«a23», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a40», "", none⟩, ⟨EsLaw.Laws.RIS.«a41», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a41», "", none⟩, ⟨EsLaw.Laws.IS.«a23», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a43», "", none⟩, ⟨EsLaw.Laws.RIS.«a41», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a45», "", none⟩, ⟨EsLaw.Laws.IS.«a36», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a46», "", none⟩, ⟨EsLaw.Laws.IS.«a43», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a47», "", none⟩, ⟨EsLaw.Laws.IS.«a58», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a50», "", none⟩, ⟨EsLaw.Laws.IS.«a106», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a53», "", none⟩, ⟨EsLaw.Laws.IS.«a113», "2/b", some 5⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a53», "", none⟩, ⟨EsLaw.Laws.IS.«a114», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a55», "", none⟩, ⟨EsLaw.Laws.RIS.«a10», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a56», "", none⟩, ⟨EsLaw.Laws.RIS.«a11», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a57», "", none⟩, ⟨EsLaw.Laws.RGAT.«a9», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a57», "", none⟩, ⟨EsLaw.Laws.IS.«a118», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a57», "", none⟩, ⟨EsLaw.Laws.IS.«a119», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a58», "", none⟩, ⟨EsLaw.Laws.IS.«a127», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a59bis», "", none⟩, ⟨EsLaw.Laws.LGT.«a120», "3", some 2⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a59bis», "", none⟩, ⟨EsLaw.Laws.RGAT.«a126», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a59bis», "", none⟩, ⟨EsLaw.Laws.RGAT.«a128», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a59bis», "", none⟩, ⟨EsLaw.Laws.LGT.«a122», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a59bis», "", none⟩, ⟨EsLaw.Laws.LGT.«a124», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a59bis», "", none⟩, ⟨EsLaw.Laws.LGT.«a127», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a59bis», "", none⟩, ⟨EsLaw.Laws.RGR.«a52», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a59bis», "", none⟩, ⟨EsLaw.Laws.IS.«a55», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a59bis», "", none⟩, ⟨EsLaw.Laws.IS.«a75», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a60», "", none⟩, ⟨EsLaw.Laws.IRPF.«a25», "", none⟩⟩
]
theorem refs_0_ok : refs_0.all Ref.ok = true := by decide +kernel
theorem refs_0_sound : ∀ r ∈ refs_0, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_0_ok

noncomputable def refs_1 : List Ref := [
  ⟨⟨EsLaw.Laws.RIS.«a61», "", none⟩, ⟨EsLaw.Laws.RIS.«a60», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a61», "", none⟩, ⟨EsLaw.Laws.RIS.«a62», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a61», "", none⟩, ⟨EsLaw.Laws.IRNR.«a14», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a61», "", none⟩, ⟨EsLaw.Laws.IS.«a106», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a61», "", none⟩, ⟨EsLaw.Laws.IS.«a9», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a61», "", none⟩, ⟨EsLaw.Laws.IS.«a21», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a61», "", none⟩, ⟨EsLaw.Laws.IRPF.«a14», "2/h", some 12⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a61», "", none⟩, ⟨EsLaw.Laws.IS.«a54», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a62», "", none⟩, ⟨EsLaw.Laws.RIS.«a60», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a62», "", none⟩, ⟨EsLaw.Laws.RIS.«a64», "8", some 7⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a62», "", none⟩, ⟨EsLaw.Laws.RIS.«a65», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a62», "", none⟩, ⟨EsLaw.Laws.RIS.«a66», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a64», "", none⟩, ⟨EsLaw.Laws.RIS.«a60», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a64», "", none⟩, ⟨EsLaw.Laws.IS.«a18», "11", some 40⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a64», "", none⟩, ⟨EsLaw.Laws.IS.«a17», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a68», "", none⟩, ⟨EsLaw.Laws.RIVA.«a71», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a68», "", none⟩, ⟨EsLaw.Laws.RIS.«a62», "6", some 11⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a69», "", none⟩, ⟨EsLaw.Laws.IS.«a13», "1/a", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a69», "", none⟩, ⟨EsLaw.Laws.IS.«a14», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a69», "", none⟩, ⟨EsLaw.Laws.IS.«a130», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«a69», "", none⟩, ⟨EsLaw.Laws.LGT.«a31», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«da», "", none⟩, ⟨EsLaw.Laws.RIS.«a5», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«dt6», "", none⟩, ⟨EsLaw.Laws.RIS.«a9», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«dt7», "", none⟩, ⟨EsLaw.Laws.RIS.«a9», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.RIS.«dt8», "", none⟩, ⟨EsLaw.Laws.RIS.«a9», "", none⟩⟩
]
theorem refs_1_ok : refs_1.all Ref.ok = true := by decide +kernel
theorem refs_1_sound : ∀ r ∈ refs_1, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_1_ok

noncomputable def count : Nat := 105
end EsLaw.Refs.RIS
