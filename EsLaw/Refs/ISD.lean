import EsLaw.Kernel.Basic
import EsLaw.Laws.CC
import EsLaw.Laws.IP
import EsLaw.Laws.IRPF
import EsLaw.Laws.ISD
import EsLaw.Laws.LGT

/-! Verified live cross-references originating in Ley 29/1987, de 18 de diciembre, del Impuesto sobre Sucesiones y Donaciones. (BOE-A-1987-28141). -/

namespace EsLaw.Refs.ISD
open EsLaw

noncomputable def refs_0 : List Ref := [
  ⟨⟨EsLaw.Laws.ISD.«a3», "", none⟩, ⟨EsLaw.Laws.IRPF.«a16», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a4», "", none⟩, ⟨EsLaw.Laws.ISD.«a25», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a13», "", none⟩, ⟨EsLaw.Laws.CC.«a1227», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a16», "", none⟩, ⟨EsLaw.Laws.ISD.«a12», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a18», "", none⟩, ⟨EsLaw.Laws.LGT.«a57», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a18», "", none⟩, ⟨EsLaw.Laws.ISD.«a9», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a18», "", none⟩, ⟨EsLaw.Laws.ISD.«a31», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a20», "", none⟩, ⟨EsLaw.Laws.IP.«a4», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a22», "", none⟩, ⟨EsLaw.Laws.ISD.«a20», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a23bis», "", none⟩, ⟨EsLaw.Laws.ISD.«a20», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a24», "", none⟩, ⟨EsLaw.Laws.CC.«a196», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a32», "", none⟩, ⟨EsLaw.Laws.ISD.«a8», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a32», "", none⟩, ⟨EsLaw.Laws.ISD.«a40», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a35», "", none⟩, ⟨EsLaw.Laws.ISD.«a20», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a39», "", none⟩, ⟨EsLaw.Laws.IP.«a4», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a40», "", none⟩, ⟨EsLaw.Laws.ISD.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«a40», "", none⟩, ⟨EsLaw.Laws.LGT.«a188», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«dt1», "", none⟩, ⟨EsLaw.Laws.ISD.«a25», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ISD.«dt1», "", none⟩, ⟨EsLaw.Laws.ISD.«a34», "", none⟩⟩
]
theorem refs_0_ok : refs_0.all Ref.ok = true := by decide +kernel
theorem refs_0_sound : ∀ r ∈ refs_0, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_0_ok

noncomputable def count : Nat := 19
end EsLaw.Refs.ISD
