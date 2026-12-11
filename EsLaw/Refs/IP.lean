import EsLaw.Kernel.Basic
import EsLaw.Laws.CC
import EsLaw.Laws.IP
import EsLaw.Laws.IRPF
import EsLaw.Laws.LGT

/-! Verified live cross-references originating in Ley 19/1991, de 6 de junio, del Impuesto sobre el Patrimonio. (BOE-A-1991-14392). -/

namespace EsLaw.Refs.IP
open EsLaw

noncomputable def refs_0 : List Ref := [
  ⟨⟨EsLaw.Laws.IP.«a4», "", none⟩, ⟨EsLaw.Laws.IP.«a19», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a4», "", none⟩, ⟨EsLaw.Laws.IP.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a4», "", none⟩, ⟨EsLaw.Laws.IRPF.«a51», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a4», "", none⟩, ⟨EsLaw.Laws.IP.«a16», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a4», "", none⟩, ⟨EsLaw.Laws.IRPF.«a68», "1/3º", some 6⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a5», "", none⟩, ⟨EsLaw.Laws.IP.«a10», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a5», "", none⟩, ⟨EsLaw.Laws.IP.«a9», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a6», "", none⟩, ⟨EsLaw.Laws.LGT.«a188», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a6», "", none⟩, ⟨EsLaw.Laws.LGT.«a42», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a19», "", none⟩, ⟨EsLaw.Laws.IP.«a4», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a22», "", none⟩, ⟨EsLaw.Laws.IP.«a11», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a26», "", none⟩, ⟨EsLaw.Laws.LGT.«a50», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a27», "", none⟩, ⟨EsLaw.Laws.IP.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a27», "", none⟩, ⟨EsLaw.Laws.IP.«a19», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a27», "", none⟩, ⟨EsLaw.Laws.IP.«a24», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.IP.«a34», "", none⟩, ⟨EsLaw.Laws.CC.«a1365», "", none⟩⟩
]
theorem refs_0_ok : refs_0.all Ref.ok = true := by decide +kernel
theorem refs_0_sound : ∀ r ∈ refs_0, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_0_ok

noncomputable def count : Nat := 16
end EsLaw.Refs.IP
