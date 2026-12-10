import EsLaw.Kernel.Basic
import EsLaw.Const.CE
import EsLaw.Laws.CC
import EsLaw.Laws.LGob

/-! Verified live cross-references originating in Ley 50/1997, de 27 de noviembre, del Gobierno. (BOE-A-1997-25336). -/

namespace EsLaw.Refs.LGob
open EsLaw

noncomputable def refs_0 : List Ref := [
  ⟨⟨EsLaw.Laws.LGob.«a2», "", none⟩, ⟨EsLaw.Const.CE.«a62», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a2», "", none⟩, ⟨EsLaw.Const.CE.«a64», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a2», "", none⟩, ⟨EsLaw.Const.CE.«a91», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a5», "", none⟩, ⟨EsLaw.Const.CE.«a94», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a5», "", none⟩, ⟨EsLaw.Const.CE.«a96», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a19», "", none⟩, ⟨EsLaw.Laws.LGob.«a18», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a23», "", none⟩, ⟨EsLaw.Laws.CC.«a2», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a24», "", none⟩, ⟨EsLaw.Const.CE.«a82», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a24», "", none⟩, ⟨EsLaw.Const.CE.«a86», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a26», "", none⟩, ⟨EsLaw.Laws.LGob.«a27», "2", some 3⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a27», "", none⟩, ⟨EsLaw.Laws.LGob.«a26», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a27», "", none⟩, ⟨EsLaw.Laws.LGob.«a26», "6", some 23⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«a28», "", none⟩, ⟨EsLaw.Laws.LGob.«a25», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.LGob.«dt», "", none⟩, ⟨EsLaw.Laws.LGob.«a26», "2", some 1⟩⟩
]
theorem refs_0_ok : refs_0.all Ref.ok = true := by decide +kernel
theorem refs_0_sound : ∀ r ∈ refs_0, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_0_ok

noncomputable def count : Nat := 14
end EsLaw.Refs.LGob
