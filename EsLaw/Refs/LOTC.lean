import EsLaw.Kernel.Basic
import EsLaw.Const.CE
import EsLaw.Laws.LEC
import EsLaw.Laws.LOTC

/-! Verified live cross-references originating in Ley Orgánica 2/1979, de 3 de octubre, del Tribunal Constitucional. (BOE-A-1979-23709). -/

namespace EsLaw.Refs.LOTC
open EsLaw

noncomputable def refs_0 : List Ref := [
  ⟨⟨EsLaw.Laws.LOTC.«a10», "", none⟩, ⟨EsLaw.Const.CE.«a161», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«a10», "", none⟩, ⟨EsLaw.Laws.LOTC.«a4», "3", some 2⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«a10», "", none⟩, ⟨EsLaw.Laws.LOTC.«a23», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«a16», "", none⟩, ⟨EsLaw.Laws.LOTC.«a9», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«a33», "", none⟩, ⟨EsLaw.Laws.LOTC.«a32», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«a50», "", none⟩, ⟨EsLaw.Laws.LOTC.«a49», "4", some 5⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«a56», "", none⟩, ⟨EsLaw.Laws.LOTC.«a52», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«a73», "", none⟩, ⟨EsLaw.Laws.LOTC.«a59», "1/c", some 3⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«a85», "", none⟩, ⟨EsLaw.Laws.LEC.«a135», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«a86», "", none⟩, ⟨EsLaw.Const.CE.«a18», "4", some 3⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«a95», "", none⟩, ⟨EsLaw.Laws.LOTC.«a92», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«a97», "", none⟩, ⟨EsLaw.Laws.LOTC.«a81», "3", some 2⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«da1», "", none⟩, ⟨EsLaw.Laws.LOTC.«a97», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«da3», "", none⟩, ⟨EsLaw.Laws.LOTC.«a75ter», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«da4», "", none⟩, ⟨EsLaw.Laws.LOTC.«a39», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LOTC.«da4», "", none⟩, ⟨EsLaw.Laws.LOTC.«a75ter», "1", some 0⟩⟩
]
theorem refs_0_ok : refs_0.all Ref.ok = true := by decide +kernel
theorem refs_0_sound : ∀ r ∈ refs_0, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_0_ok

noncomputable def count : Nat := 16
end EsLaw.Refs.LOTC
