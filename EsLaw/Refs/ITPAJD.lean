import EsLaw.Kernel.Basic
import EsLaw.Laws.CC
import EsLaw.Laws.ITPAJD
import EsLaw.Laws.LGT

/-! Verified live cross-references originating in Real Decreto Legislativo 1/1993, de 24 de septiembre, por el que se aprueba el Texto refundido de la Ley del Impuesto sobre Transmisiones Patrimoniales y Actos Jurídicos Documentados. (BOE-A-1993-25359). -/

namespace EsLaw.Refs.ITPAJD
open EsLaw

noncomputable def refs_0 : List Ref := [
  ⟨⟨EsLaw.Laws.ITPAJD.«a2», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a57», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a7», "", none⟩, ⟨EsLaw.Laws.CC.«a821», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a7», "", none⟩, ⟨EsLaw.Laws.CC.«a829», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a11», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a12», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a13», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a11», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a13», "", none⟩, ⟨EsLaw.Laws.LGT.«a52», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a16», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a11», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a18», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a27», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a25», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a10», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a28», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a31», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a30», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a10», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a31», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a1», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a32», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a31», "1", some 0⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a45», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a1», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a45», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a19», "2", some 4⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a45», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a20», "2", some 1⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a45», "", none⟩, ⟨EsLaw.Laws.LGT.«a67», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a45», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a31», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a46», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a10», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a46», "", none⟩, ⟨EsLaw.Laws.LGT.«a57», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a50», "", none⟩, ⟨EsLaw.Laws.CC.«a1227», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a50», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a51», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a57», "", none⟩, ⟨EsLaw.Laws.LGT.«a64», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«a57», "", none⟩, ⟨EsLaw.Laws.CC.«a1295», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«dt6», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a56», "", none⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«dt7», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a7», "1/B", some 2⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«dt7», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a7», "3", some 8⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«dt7», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a7», "5", some 10⟩⟩,
  ⟨⟨EsLaw.Laws.ITPAJD.«dt7», "", none⟩, ⟨EsLaw.Laws.ITPAJD.«a10», "2", some 1⟩⟩
]
theorem refs_0_ok : refs_0.all Ref.ok = true := by decide +kernel
theorem refs_0_sound : ∀ r ∈ refs_0, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true := Ref.all_sound refs_0_ok

noncomputable def count : Nat := 29
end EsLaw.Refs.ITPAJD
