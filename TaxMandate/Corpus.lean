import EsLaw.Kernel.Basic
import EsLaw.Kernel.Norm
import EsLaw.Const.CE
import EsLaw.Rules.CE
import EsLaw.Laws.CC
import EsLaw.Laws.LGT
import EsLaw.Laws.IRPF
import EsLaw.Laws.RIRPF
import EsLaw.Laws.IVA
import EsLaw.Laws.CP
import TaxMandate.Kernel

/-!
# TaxMandate.Corpus — BOE-Verified Normative Chain for the Spanish Tax Mandate

Directly binds `TaxMandate.Kernel` to the official 2026 BOE-generated `EsLaw.Sec` and
`EsLaw.Loc` values across **7 live Spanish statutes**:

1. **Constitución Española (1978)** (`BOE-A-1978-31229`) — Arts. 9.1, 9.3, 31.1, 31.3, 53.1,
   66.2, 91, 133.1–2, 149.1.14.ª, DA 1.ª;
2. **Código Civil** (`BOE-A-1889-4763`) — Arts. 1.1, 2.1, 6.1–2, 1089, 1090;
3. **Ley 58/2003, General Tributaria (LGT)** (`BOE-A-2003-23186`) — Arts. 1.1, 2.1–2.c,
   4.1–2, 7.1.a/d, 8.a/c/h, 17.1–3/5, 18, 19, 20.1, 21.1, 23.1, 29.1/2.c, 35.1/2.a/g/h,
   36.1–2, 58.1, 60.1, 61.1, 62.1/5, 160.2.a/b, 161.1/3/4, 167.1/2/4, 183.1, 191.1–4;
4. **Ley 35/2006, del IRPF** (`BOE-A-2006-20764`) — Arts. 1, 2, 4.1–3, 6.1/2.a, 8.1.a/b/2,
   9.1.a/b/2, 12.1–2, 17.1.a, 19.2.f, 20.a, 56.1, 57.1, 62, 63.1, 73, 74.1, 79, 96.1/2.a/3.a,
   97.1, 99.1/2/4, 101.1;
5. **RD 439/2007, Reglamento del IRPF (RIRPF)** (`BOE-A-2007-6820`) — Arts. 74.1, 75.1.a,
   76.1.a, 80.1, 81.1;
6. **Ley 37/1992, del IVA (LIVA)** (`BOE-A-1992-28740`) — Arts. 1.a, 3.Uno/Dos.1.º.a–b,
   4.Uno, 84.Uno.1.º, 88.Uno, 90.Uno;
7. **LO 10/1995, Código Penal (CP)** (`BOE-A-1995-25444`) — Art. 305.1.

Crucially, `spain2026Order : LegalOrder` is NOT hardcoded to `true`: every boolean field is
computed directly by evaluating `EsLaw.Loc.inForce` over the BOE-generated `Sec` lists, and
proved in Lean's kernel (`by decide +kernel`).
-/

namespace TaxMandate.Corpus

open EsLaw
open EsLaw.Const
open EsLaw.Laws

/-! ## Individual BOE `Loc` Witnesses Across the 7-Statute Mandate Chain -/

-- Tier 1: Constitución Española (BOE-A-1978-31229)
noncomputable def loc_ce_a9_1     : Loc := ⟨CE.«a9»,    "1",     some 0⟩
noncomputable def loc_ce_a9_3     : Loc := ⟨CE.«a9»,    "3",     some 2⟩
noncomputable def loc_ce_a31_1    : Loc := ⟨CE.«a31»,   "1",     some 0⟩
noncomputable def loc_ce_a31_3    : Loc := ⟨CE.«a31»,   "3",     some 2⟩
noncomputable def loc_ce_a53_1    : Loc := ⟨CE.«a53»,   "1",     some 0⟩
noncomputable def loc_ce_a66_2    : Loc := ⟨CE.«a66»,   "2",     some 1⟩
noncomputable def loc_ce_a91      : Loc := ⟨CE.«a91»,   "",      none⟩
noncomputable def loc_ce_a133_1   : Loc := ⟨CE.«a133»,  "1",     some 0⟩
noncomputable def loc_ce_a133_2   : Loc := ⟨CE.«a133»,  "2",     some 1⟩
noncomputable def loc_ce_a149_14  : Loc := ⟨CE.«a149»,  "1/14ª", some 14⟩
noncomputable def loc_ce_da1      : Loc := ⟨CE.«da1»,   "",      none⟩

/-- All constitutional provisions grounding the Spanish tax mandate (11 BOE `Loc`s). -/
noncomputable def constitutionalLocs : List Loc :=
  [ loc_ce_a9_1, loc_ce_a9_3, loc_ce_a31_1, loc_ce_a31_3, loc_ce_a53_1
  , loc_ce_a66_2, loc_ce_a91, loc_ce_a133_1, loc_ce_a133_2, loc_ce_a149_14, loc_ce_da1
  ]

-- Tier 2: Código Civil (BOE-A-1889-4763)
noncomputable def loc_cc_a1_1     : Loc := ⟨CC.«a1»,    "1",     some 0⟩
noncomputable def loc_cc_a2_1     : Loc := ⟨CC.«a2»,    "1",     some 0⟩
noncomputable def loc_cc_a6_1     : Loc := ⟨CC.«a6»,    "1",     some 0⟩
noncomputable def loc_cc_a6_2     : Loc := ⟨CC.«a6»,    "2",     some 1⟩
noncomputable def loc_cc_a1089    : Loc := ⟨CC.«a1089», "",      none⟩
noncomputable def loc_cc_a1090    : Loc := ⟨CC.«a1090», "",      none⟩

/-- Civil Code meta-rules on statutory validity, non-excuse of ignorance, and statutory obligations (6 `Loc`s). -/
noncomputable def civilLocs : List Loc :=
  [ loc_cc_a1_1, loc_cc_a2_1, loc_cc_a6_1, loc_cc_a6_2, loc_cc_a1089, loc_cc_a1090 ]

-- Tier 3: Ley 58/2003, General Tributaria (BOE-A-2003-23186) — Substantive Mandate Core
noncomputable def loc_lgt_a1_1    : Loc := ⟨LGT.«a1»,   "1",     some 0⟩
noncomputable def loc_lgt_a2_1    : Loc := ⟨LGT.«a2»,   "1",     some 0⟩
noncomputable def loc_lgt_a2_2c   : Loc := ⟨LGT.«a2»,   "2/c",   some 4⟩
noncomputable def loc_lgt_a4_1    : Loc := ⟨LGT.«a4»,   "1",     some 0⟩
noncomputable def loc_lgt_a4_2    : Loc := ⟨LGT.«a4»,   "2",     some 1⟩
noncomputable def loc_lgt_a7_1a   : Loc := ⟨LGT.«a7»,   "1/a",   some 1⟩
noncomputable def loc_lgt_a7_1d   : Loc := ⟨LGT.«a7»,   "1/d",   some 4⟩
noncomputable def loc_lgt_a8_a    : Loc := ⟨LGT.«a8»,   "a",     some 0⟩
noncomputable def loc_lgt_a8_c    : Loc := ⟨LGT.«a8»,   "c",     some 2⟩
noncomputable def loc_lgt_a8_h    : Loc := ⟨LGT.«a8»,   "h",     some 7⟩
noncomputable def loc_lgt_a17_1   : Loc := ⟨LGT.«a17»,  "1",     some 0⟩
noncomputable def loc_lgt_a17_2   : Loc := ⟨LGT.«a17»,  "2",     some 1⟩
noncomputable def loc_lgt_a17_3   : Loc := ⟨LGT.«a17»,  "3",     some 2⟩
noncomputable def loc_lgt_a17_5   : Loc := ⟨LGT.«a17»,  "5",     some 4⟩
noncomputable def loc_lgt_a18     : Loc := ⟨LGT.«a18»,  "",      none⟩
noncomputable def loc_lgt_a19     : Loc := ⟨LGT.«a19»,  "",      none⟩
noncomputable def loc_lgt_a20_1   : Loc := ⟨LGT.«a20»,  "1",     some 0⟩
noncomputable def loc_lgt_a21_1   : Loc := ⟨LGT.«a21»,  "1",     some 0⟩
noncomputable def loc_lgt_a23_1   : Loc := ⟨LGT.«a23»,  "1",     some 0⟩
noncomputable def loc_lgt_a29_1   : Loc := ⟨LGT.«a29»,  "1",     some 0⟩
noncomputable def loc_lgt_a29_2c  : Loc := ⟨LGT.«a29»,  "2/c",   some 4⟩
noncomputable def loc_lgt_a35_1   : Loc := ⟨LGT.«a35»,  "1",     some 0⟩
noncomputable def loc_lgt_a35_2a  : Loc := ⟨LGT.«a35»,  "2/a",   some 2⟩
noncomputable def loc_lgt_a35_2g  : Loc := ⟨LGT.«a35»,  "2/g",   some 8⟩
noncomputable def loc_lgt_a35_2h  : Loc := ⟨LGT.«a35»,  "2/h",   some 9⟩
noncomputable def loc_lgt_a36_1   : Loc := ⟨LGT.«a36»,  "1",     some 0⟩
noncomputable def loc_lgt_a36_2   : Loc := ⟨LGT.«a36»,  "2",     some 1⟩
noncomputable def loc_lgt_a58_1   : Loc := ⟨LGT.«a58»,  "1",     some 0⟩
noncomputable def loc_lgt_a60_1   : Loc := ⟨LGT.«a60»,  "1",     some 0⟩
noncomputable def loc_lgt_a61_1   : Loc := ⟨LGT.«a61»,  "1",     some 0⟩
noncomputable def loc_lgt_a62_1   : Loc := ⟨LGT.«a62»,  "1",     some 0⟩
noncomputable def loc_lgt_a62_5   : Loc := ⟨LGT.«a62»,  "5",     some 6⟩

/-- General Tax Act (Ley 58/2003) core substantive provisions (32 `Loc`s). -/
noncomputable def lgtCoreLocs : List Loc :=
  [ loc_lgt_a1_1, loc_lgt_a2_1, loc_lgt_a2_2c, loc_lgt_a4_1, loc_lgt_a4_2
  , loc_lgt_a7_1a, loc_lgt_a7_1d, loc_lgt_a8_a, loc_lgt_a8_c, loc_lgt_a8_h
  , loc_lgt_a17_1, loc_lgt_a17_2, loc_lgt_a17_3, loc_lgt_a17_5, loc_lgt_a18
  , loc_lgt_a19, loc_lgt_a20_1, loc_lgt_a21_1, loc_lgt_a23_1, loc_lgt_a29_1
  , loc_lgt_a29_2c, loc_lgt_a35_1, loc_lgt_a35_2a, loc_lgt_a35_2g, loc_lgt_a35_2h
  , loc_lgt_a36_1, loc_lgt_a36_2, loc_lgt_a58_1, loc_lgt_a60_1, loc_lgt_a61_1
  , loc_lgt_a62_1, loc_lgt_a62_5
  ]

-- Tier 4: Ley 35/2006 (LIRPF) & RD 439/2007 (RIRPF) — Direct Personal Income Tax
noncomputable def loc_irpf_a1     : Loc := ⟨IRPF.«a1»,   "",      none⟩
noncomputable def loc_irpf_a2     : Loc := ⟨IRPF.«a2»,   "",      none⟩
noncomputable def loc_irpf_a4_1   : Loc := ⟨IRPF.«a4»,   "1",     some 0⟩
noncomputable def loc_irpf_a4_2   : Loc := ⟨IRPF.«a4»,   "2",     some 1⟩
noncomputable def loc_irpf_a4_3   : Loc := ⟨IRPF.«a4»,   "3",     some 2⟩
noncomputable def loc_irpf_a6_1   : Loc := ⟨IRPF.«a6»,   "1",     some 0⟩
noncomputable def loc_irpf_a6_2a  : Loc := ⟨IRPF.«a6»,   "2/a",   some 2⟩
noncomputable def loc_irpf_a8_1a  : Loc := ⟨IRPF.«a8»,   "1/a",   some 1⟩
noncomputable def loc_irpf_a8_1b  : Loc := ⟨IRPF.«a8»,   "1/b",   some 2⟩
noncomputable def loc_irpf_a8_2   : Loc := ⟨IRPF.«a8»,   "2",     some 3⟩
noncomputable def loc_irpf_a9_1a  : Loc := ⟨IRPF.«a9»,   "1/a",   some 1⟩
noncomputable def loc_irpf_a9_1b  : Loc := ⟨IRPF.«a9»,   "1/b",   some 2⟩
noncomputable def loc_irpf_a9_2   : Loc := ⟨IRPF.«a9»,   "2",     some 3⟩
noncomputable def loc_irpf_a12_1  : Loc := ⟨IRPF.«a12»,  "1",     some 0⟩
noncomputable def loc_irpf_a12_2  : Loc := ⟨IRPF.«a12»,  "2",     some 1⟩
noncomputable def loc_irpf_a17_1a : Loc := ⟨IRPF.«a17»,  "1/a",   some 1⟩
noncomputable def loc_irpf_a19_2f : Loc := ⟨IRPF.«a19»,  "2/f",   some 7⟩
noncomputable def loc_irpf_a20_a  : Loc := ⟨IRPF.«a20»,  "a",     some 0⟩
noncomputable def loc_irpf_a56_1  : Loc := ⟨IRPF.«a56»,  "1",     some 0⟩
noncomputable def loc_irpf_a57_1  : Loc := ⟨IRPF.«a57»,  "1",     some 0⟩
noncomputable def loc_irpf_a62    : Loc := ⟨IRPF.«a62»,  "",      none⟩
noncomputable def loc_irpf_a63_1  : Loc := ⟨IRPF.«a63»,  "1",     some 0⟩
noncomputable def loc_irpf_a73    : Loc := ⟨IRPF.«a73»,  "",      none⟩
noncomputable def loc_irpf_a74_1  : Loc := ⟨IRPF.«a74»,  "1",     some 0⟩
noncomputable def loc_irpf_a79    : Loc := ⟨IRPF.«a79»,  "",      none⟩
noncomputable def loc_irpf_a96_1  : Loc := ⟨IRPF.«a96»,  "1",     some 0⟩
noncomputable def loc_irpf_a96_2a : Loc := ⟨IRPF.«a96»,  "2/a",   some 2⟩
noncomputable def loc_irpf_a96_3a : Loc := ⟨IRPF.«a96»,  "3/a",   some 6⟩
noncomputable def loc_irpf_a97_1  : Loc := ⟨IRPF.«a97»,  "1",     some 0⟩
noncomputable def loc_irpf_a99_1  : Loc := ⟨IRPF.«a99»,  "1",     some 0⟩
noncomputable def loc_irpf_a99_2  : Loc := ⟨IRPF.«a99»,  "2",     some 4⟩
noncomputable def loc_irpf_a99_4  : Loc := ⟨IRPF.«a99»,  "4",     some 6⟩
noncomputable def loc_irpf_a101_1 : Loc := ⟨IRPF.«a101», "1",     some 0⟩

noncomputable def loc_rirpf_a74_1  : Loc := ⟨RIRPF.«a74», "1",    some 0⟩
noncomputable def loc_rirpf_a75_1a : Loc := ⟨RIRPF.«a75», "1/a",  some 1⟩
noncomputable def loc_rirpf_a76_1a : Loc := ⟨RIRPF.«a76», "1/a",  some 1⟩
noncomputable def loc_rirpf_a80_1  : Loc := ⟨RIRPF.«a80», "1",    some 0⟩
noncomputable def loc_rirpf_a81_1  : Loc := ⟨RIRPF.«a81», "1",    some 0⟩

/-- Personal Income Tax (Ley 35/2006 & RD 439/2007) mandate & withholding provisions (38 `Loc`s). -/
noncomputable def irpfLocs : List Loc :=
  [ loc_irpf_a1, loc_irpf_a2, loc_irpf_a4_1, loc_irpf_a4_2, loc_irpf_a4_3
  , loc_irpf_a6_1, loc_irpf_a6_2a, loc_irpf_a8_1a, loc_irpf_a8_1b, loc_irpf_a8_2
  , loc_irpf_a9_1a, loc_irpf_a9_1b, loc_irpf_a9_2, loc_irpf_a12_1, loc_irpf_a12_2
  , loc_irpf_a17_1a, loc_irpf_a19_2f, loc_irpf_a20_a, loc_irpf_a56_1, loc_irpf_a57_1
  , loc_irpf_a62, loc_irpf_a63_1, loc_irpf_a73, loc_irpf_a74_1, loc_irpf_a79
  , loc_irpf_a96_1, loc_irpf_a96_2a, loc_irpf_a96_3a, loc_irpf_a97_1
  , loc_irpf_a99_1, loc_irpf_a99_2, loc_irpf_a99_4, loc_irpf_a101_1
  , loc_rirpf_a74_1, loc_rirpf_a75_1a, loc_rirpf_a76_1a, loc_rirpf_a80_1, loc_rirpf_a81_1
  ]

-- Tier 5: Ley 37/1992, del IVA (BOE-A-1992-28740) — Indirect Consumption Tax
noncomputable def loc_iva_a1_a      : Loc := ⟨IVA.«a1»,  "a",      some 0⟩
noncomputable def loc_iva_a3_1      : Loc := ⟨IVA.«a3»,  "1",      some 0⟩
noncomputable def loc_iva_a3_2_1a   : Loc := ⟨IVA.«a3»,  "2/1º/a", some 3⟩
noncomputable def loc_iva_a3_2_1b   : Loc := ⟨IVA.«a3»,  "2/1º/b", some 4⟩
noncomputable def loc_iva_a4_1      : Loc := ⟨IVA.«a4»,  "1",      some 0⟩
noncomputable def loc_iva_a84_1_1   : Loc := ⟨IVA.«a84», "1/1º",   some 1⟩
noncomputable def loc_iva_a88_1     : Loc := ⟨IVA.«a88», "1",      some 0⟩
noncomputable def loc_iva_a88_6     : Loc := ⟨IVA.«a88», "6",      some 5⟩
noncomputable def loc_iva_a90_1     : Loc := ⟨IVA.«a90», "1",      some 0⟩

/-- Value Added Tax (Ley 37/1992) consumer pass-on mandate provisions (9 `Loc`s). -/
noncomputable def ivaLocs : List Loc :=
  [ loc_iva_a1_a, loc_iva_a3_1, loc_iva_a3_2_1a, loc_iva_a3_2_1b
  , loc_iva_a4_1, loc_iva_a84_1_1, loc_iva_a88_1, loc_iva_a88_6, loc_iva_a90_1
  ]

-- Tier 6: Coercive Enforcement & Sanctions (LGT Arts. 160–167, 183, 191 & CP Art. 305)
noncomputable def loc_lgt_a160_2a : Loc := ⟨LGT.«a160», "2/a", some 2⟩
noncomputable def loc_lgt_a160_2b : Loc := ⟨LGT.«a160», "2/b", some 3⟩
noncomputable def loc_lgt_a161_1  : Loc := ⟨LGT.«a161», "1",   some 0⟩
noncomputable def loc_lgt_a161_3  : Loc := ⟨LGT.«a161», "3",   some 4⟩
noncomputable def loc_lgt_a161_4  : Loc := ⟨LGT.«a161», "4",   some 5⟩
noncomputable def loc_lgt_a167_1  : Loc := ⟨LGT.«a167», "1",   some 0⟩
noncomputable def loc_lgt_a167_2  : Loc := ⟨LGT.«a167», "2",   some 1⟩
noncomputable def loc_lgt_a167_4  : Loc := ⟨LGT.«a167», "4",   some 8⟩
noncomputable def loc_lgt_a183_1  : Loc := ⟨LGT.«a183», "1",   some 0⟩
noncomputable def loc_lgt_a191_1  : Loc := ⟨LGT.«a191», "1",   some 0⟩
noncomputable def loc_lgt_a191_2  : Loc := ⟨LGT.«a191», "2",   some 1⟩
noncomputable def loc_lgt_a191_3  : Loc := ⟨LGT.«a191», "3",   some 5⟩
noncomputable def loc_lgt_a191_4  : Loc := ⟨LGT.«a191», "4",   some 9⟩
noncomputable def loc_cp_a305_1   : Loc := ⟨CP.«a305»,  "1",   some 0⟩

/-- Coercive collection, asset seizure (*embargo*), proportional tax fines, and criminal tax
    fraud provisions (14 `Loc`s). -/
noncomputable def enforcementLocs : List Loc :=
  [ loc_lgt_a160_2a, loc_lgt_a160_2b, loc_lgt_a161_1, loc_lgt_a161_3, loc_lgt_a161_4
  , loc_lgt_a167_1, loc_lgt_a167_2, loc_lgt_a167_4, loc_lgt_a183_1
  , loc_lgt_a191_1, loc_lgt_a191_2, loc_lgt_a191_3, loc_lgt_a191_4, loc_cp_a305_1
  ]

/-- Complete list of all 110 BOE `Loc`s across the 7 statutes forming the Spanish tax mandate chain. -/
noncomputable def allMandateLocs : List Loc :=
  constitutionalLocs ++ civilLocs ++ lgtCoreLocs ++ irpfLocs ++ ivaLocs ++ enforcementLocs

theorem allMandateLocs_length : allMandateLocs.length = 110 := rfl

/-! ## Live 2026 Spanish Legal Order Derived Directly from BOE `EsLaw` Data -/

/-- The live 2026 Spanish legal order constructed directly by evaluating `Loc.inForce` over the
    BOE-generated `EsLaw` provisions for CE, CC, LGT, LIRPF/RIRPF, LIVA, and CP.
    If any single required provision were repealed, suppressed, or annulled by the Tribunal
    Constitucional in the BOE corpus, the corresponding field would evaluate to `false`. -/
noncomputable def spain2026Order : LegalOrder :=
  { constitutionInForce := constitutionalLocs.all Loc.inForce
  , civilRulesInForce   := civilLocs.all Loc.inForce
  , lgtInForce          := lgtCoreLocs.all Loc.inForce
  , irpfInForce         := irpfLocs.all Loc.inForce
  , ivaInForce          := ivaLocs.all Loc.inForce
  , enforcementInForce  := enforcementLocs.all Loc.inForce
  , statutoryBasis      := .formalLaw  -- assumption: not computed from the corpus
  }

/-- Kernel-checked theorem: every one of the 110 BOE provisions and subdivisions in the
    Spanish tax mandate chain exists and has status `.inForce` in the 2026 BOE corpus. -/
theorem allMandateLocs_inForce : allMandateLocs.all Loc.inForce = true := by
  decide +kernel

/-- Kernel-checked: every one of the 110 provisions is also in force *in context*: no recorded
ancestor subdivision of any cited path is repealed or suppressed (`EsLaw.Loc.inForceDeep`).
`Loc.inForce` alone does not check ancestors. -/
theorem allMandateLocs_inForceDeep : allMandateLocs.all Loc.inForceDeep = true := by
  decide +kernel

/-- Why `inForceDeep` exists: `Loc.inForce` accepts a subdivision marked in force under a
suppressed parent, and `Loc.inForceDeep` rejects it. The witness is a synthetic provision, not
corpus data. -/
theorem inForce_without_live_ancestor_witness :
    let s : Sec := ⟨"synthetic/a1", .inForce, [("1", .suppressed), ("1/a", .inForce)]⟩
    let l : Loc := ⟨s, "1/a", some 1⟩
    l.inForce = true ∧ l.inForceDeep = false := by
  decide +kernel

/-- Soundness corollary via `EsLaw.Loc.inForce_live`: every provision in `allMandateLocs`
    satisfies `Sec.live`. -/
theorem allMandateLocs_live :
    ∀ l ∈ allMandateLocs, l.sec.live l.path = true := by
  intro l hl
  exact Loc.inForce_live (List.all_eq_true.1 allMandateLocs_inForce l hl)

/-- Kernel-checked theorem: `spain2026Order` is complete (all 6 normative tiers live and
    enacted by formal statute satisfying *reserva de ley*). -/
theorem spain2026Order_isComplete : spain2026Order.isComplete = true := by
  decide +kernel

/-- Foundational validity witness for `spain2026Order`. -/
theorem spain2026Order_hasFoundation : spain2026Order.hasFoundation := by
  have h := spain2026Order_isComplete
  unfold LegalOrder.isComplete at h
  simp only [Bool.and_eq_true] at h
  exact ⟨h.1.1.1.1.1.1, h.1.1.1.1.1.2, h.1.1.1.1.2, h.1.2, h.2⟩

theorem spain2026Order_irpf_inForce : spain2026Order.irpfInForce = true := by
  decide +kernel

theorem spain2026Order_iva_inForce : spain2026Order.ivaInForce = true := by
  decide +kernel

theorem spain2026Order_enforcement_inForce : spain2026Order.enforcementInForce = true := by
  decide +kernel

/-! ## Normative Chain Cross-References (`Ref`) & Kernel-Checked Soundness -/

/-- Explicit inter- and intra-statute normative links connecting the Constitution -> LGT ->
    LIRPF/RIRPF & LIVA -> Coercive Enforcement & Sanctions.
    These links are written by hand (author-asserted), not parsed from the citing text.
    `Ref.ok` checks only that both ends exist and are in force; 9 of the 27 sources name
    their destination article in the BOE text (`tools/audit_grounding.py` reports this). -/
noncomputable def mandateRefs : List Ref :=
  [ -- LGT grounded in CE Art. 149.1.14.ª and Art. 133.1
    ⟨loc_lgt_a1_1,    loc_ce_a149_14⟩
  , ⟨loc_lgt_a4_1,    loc_ce_a133_1⟩
  , ⟨loc_lgt_a7_1a,   loc_ce_a31_1⟩
    -- LGT internal normative chain: hecho imponible -> obligación principal -> pago
  , ⟨loc_lgt_a17_3,   loc_lgt_a29_1⟩
  , ⟨loc_lgt_a20_1,   loc_lgt_a19⟩
  , ⟨loc_lgt_a21_1,   loc_lgt_a19⟩
  , ⟨loc_lgt_a36_1,   loc_lgt_a19⟩
  , ⟨loc_lgt_a36_2,   loc_lgt_a20_1⟩
  , ⟨loc_lgt_a58_1,   loc_lgt_a19⟩
    -- LGT collection & coercive seizure chain
  , ⟨loc_lgt_a160_2a, loc_lgt_a62_1⟩
  , ⟨loc_lgt_a161_1,  loc_lgt_a62_1⟩
  , ⟨loc_lgt_a167_4,  loc_lgt_a62_5⟩
  , ⟨loc_lgt_a191_1,  loc_lgt_a161_1⟩
    -- IRPF chain: contribuyente -> residencia -> hecho imponible -> cuota -> declaración -> pago
  , ⟨loc_irpf_a8_1a,  loc_irpf_a9_1a⟩
  , ⟨loc_irpf_a6_1,   loc_lgt_a20_1⟩
  , ⟨loc_irpf_a62,    loc_irpf_a63_1⟩
  , ⟨loc_irpf_a73,    loc_irpf_a74_1⟩
  , ⟨loc_irpf_a97_1,  loc_irpf_a96_1⟩
  , ⟨loc_irpf_a97_1,  loc_lgt_a19⟩
  , ⟨loc_irpf_a99_2,  loc_lgt_a23_1⟩
  , ⟨loc_rirpf_a74_1, loc_irpf_a99_2⟩
  , ⟨loc_rirpf_a75_1a, loc_irpf_a17_1a⟩
    -- IVA chain: hecho imponible -> sujeto pasivo -> obligación del consumidor de soportar IVA
  , ⟨loc_iva_a88_1,   loc_lgt_a35_2g⟩
  , ⟨loc_iva_a88_1,   loc_iva_a4_1⟩
  , ⟨loc_iva_a88_6,   loc_iva_a88_1⟩
  , ⟨loc_iva_a90_1,   loc_iva_a88_1⟩
    -- Criminal sanction backstop grounded in LGT payment obligation
  , ⟨loc_cp_a305_1,   loc_lgt_a19⟩
  ]

theorem mandateRefs_length : mandateRefs.length = 27 := rfl

/-- Kernel-checked proof that every normative link in `mandateRefs` resolves to valid, live
    provisions in the 2026 BOE corpus (`Ref.all_sound`). -/
theorem mandateRefs_ok : mandateRefs.all Ref.ok = true := by
  decide +kernel

theorem mandateRefs_sound :
    ∀ r ∈ mandateRefs, r.src.sec.has r.src.path = true ∧ r.dst.sec.live r.dst.path = true :=
  Ref.all_sound mandateRefs_ok

/-! ## Verbatim Hohfeldian Rules (`EsLaw.Norm`) for the Key Mandate Provisions -/

/-- Curated Hohfeldian `Norm` items with verbatim BOE quotes documenting the exact textual
    mandate across CE, CC, LGT, LIRPF, LIVA, and CP. Lean checks that each `Loc` is in force;
    `tools/audit_grounding.py` checks that each quote occurs verbatim in the BOE text of that
    `Loc` (an `...` marks an omission). -/
noncomputable def keyMandateItems : List Item :=
  [ { loc := loc_ce_a9_1
      rules := [{ kind := .duty
                  who := "Los ciudadanos y los poderes públicos"
                  what := "Subjection to the Constitution and the entire Spanish legal order"
                  quote := "1. Los ciudadanos y los poderes públicos están sujetos a la Constitución y al resto del ordenamiento jurídico." }] }
  , { loc := loc_ce_a31_1
      rules := [{ kind := .duty
                  who := "Todos"
                  what := "Constitutional duty to contribute to sustaining public expenditure according to economic capacity via a fair, equal, progressive, non-confiscatory tax system"
                  quote := "1. Todos contribuirán al sostenimiento de los gastos públicos de acuerdo con su capacidad económica mediante un sistema tributario justo inspirado en los principios de igualdad y progresividad que, en ningún caso, tendrá alcance confiscatorio." }] }
  , { loc := loc_ce_a31_3
      rules := [{ kind := .prohibition
                  who := "Los poderes públicos"
                  what := "Reserva de ley: public personal or patrimonial prestaciones may only be established in accordance with statute"
                  quote := "3. Sólo podrán establecerse prestaciones personales o patrimoniales de carácter público con arreglo a la ley." }] }
  , { loc := loc_ce_a133_1
      rules := [{ kind := .power
                  who := "El Estado (mediante ley)"
                  what := "Exclusive original power to establish taxes by statute"
                  quote := "1. La potestad originaria para establecer los tributos corresponde exclusivamente al Estado, mediante ley." }] }
  , { loc := loc_cc_a6_1
      rules := [{ kind := .effect
                  who := "Todos los destinatarios de la ley"
                  what := "Ignorance of statutes does not excuse compliance"
                  quote := "1. La ignorancia de las leyes no excusa de su cumplimiento." }] }
  , { loc := loc_cc_a1090
      rules := [{ kind := .effect
                  who := "Los obligados por ley"
                  what := "Statutory obligations expressly established by special laws are legally enforceable"
                  quote := "Las obligaciones derivadas de la ley no se presumen. Sólo son exigibles las expresamente determinadas en este Código o en leyes especiales, y se regirán por los preceptos de la ley que las hubiere establecido; y, en lo que ésta no hubiere previsto, por las disposiciones del presente libro." }] }
  , { loc := loc_lgt_a17_5
      rules := [{ kind := .prohibition
                  who := "Los particulares"
                  what := "Private acts or agreements cannot alter the elements of the tax obligation vis-à-vis the Administration"
                  quote := "5. Los elementos de la obligación tributaria no podrán ser alterados por actos o convenios de los particulares, que no producirán efectos ante la Administración, sin perjuicio de sus consecuencias jurídico-privadas." }] }
  , { loc := loc_lgt_a19
      rules := [{ kind := .duty
                  who := "El sujeto pasivo (contribuyente)"
                  what := "Principal tax obligation has as its object payment of the tax quota"
                  quote := "La obligación tributaria principal tiene por objeto el pago de la cuota tributaria." }] }
  , { loc := loc_lgt_a20_1
      rules := [{ kind := .effect
                  who := "Quien realice el hecho imponible"
                  what := "Realization of the statutory taxable event gives birth to the principal tax obligation"
                  refs := [loc_lgt_a19]
                  quote := "1. El hecho imponible es el presupuesto fijado por la ley para configurar cada tributo y cuya realización origina el nacimiento de la obligación tributaria principal." }] }
  , { loc := loc_lgt_a36_1
      rules := [{ kind := .duty
                  who := "El sujeto pasivo (contribuyente)"
                  what := "Statutory obligation to fulfill the principal tax obligation and inherent formal duties"
                  refs := [loc_lgt_a19]
                  quote := "1. Es sujeto pasivo el obligado tributario que, según la ley, debe cumplir la obligación tributaria principal, así como las obligaciones formales inherentes a la misma, sea como contribuyente o como sustituto del mismo." }] }
  , { loc := loc_irpf_a8_1a
      rules := [{ kind := .definition
                  who := "Las personas físicas residentes habitualmente en territorio español"
                  what := "Habitual residents in Spanish territory are IRPF contribuyentes"
                  refs := [loc_irpf_a9_1a]
                  quote := "a) Las personas físicas que tengan su residencia habitual en territorio español." }] }
  , { loc := loc_irpf_a97_1
      rules := [{ kind := .duty
                  who := "Los contribuyentes del IRPF"
                  what := "Duty to determine the IRPF tax debt and pay it into the Treasury in the prescribed place, form, and deadlines"
                  refs := [loc_irpf_a96_1, loc_lgt_a19]
                  quote := "1. Los contribuyentes, al tiempo de presentar su declaración, deberán determinar la deuda tributaria correspondiente e ingresarla en el lugar, forma y plazos determinados por el Ministro de Economía y Hacienda." }] }
  , { loc := loc_iva_a88_1
      rules := [{ kind := .duty
                  who := "El destinatario de la operación gravada (consumidor)"
                  what := "Mandatory duty to bear passed-on VAT regardless of private agreements"
                  refs := [loc_lgt_a35_2g]
                  quote := "Uno. Los sujetos pasivos deberán repercutir íntegramente el importe del impuesto sobre aquel para quien se realice la operación gravada, quedando éste obligado a soportarlo siempre que la repercusión se ajuste a lo dispuesto en esta Ley, cualesquiera que fueran las estipulaciones existentes entre ellos." }] }
  , { loc := loc_lgt_a167_2
      rules := [{ kind := .power
                  who := "La Administración tributaria"
                  what := "Providencia de apremio has the same executive force as a court judgment to proceed against assets"
                  refs := [loc_lgt_a167_4]
                  quote := "2. La providencia de apremio será título suficiente para iniciar el procedimiento de apremio y tendrá la misma fuerza ejecutiva que la sentencia judicial para proceder contra los bienes y derechos de los obligados tributarios." }] }
  , { loc := loc_lgt_a191_1
      rules := [{ kind := .penalty
                  who := "El obligado tributario que deje de ingresar"
                  what := "Failure to pay tax due on a self-assessment constitutes a tax infringement (50%–150% fine), unless regularized under Art. 27 LGT or covered by Art. 161.1.b LGT; Art. 183.1 LGT also requires dolo or culpa"
                  quote := "1. Constituye infracción tributaria dejar de ingresar dentro del plazo establecido en la normativa de cada tributo la totalidad o parte de la deuda tributaria que debiera resultar de la correcta autoliquidación del tributo, salvo que se regularice con arreglo al artículo 27 o proceda la aplicación del párrafo b) del apartado 1 del artículo 161, ambos de esta ley." }] }
  , { loc := loc_cp_a305_1
      rules := [{ kind := .penalty
                  who := "Quien defraude a la Hacienda Pública > 120.000 €"
                  what := "Criminal tax fraud (defraudación, not mere non-payment) above 120.000 € per tax and period, punishable by 1–5 years imprisonment and a fine of 1x–6x, unless regularized under Art. 305.4 CP"
                  amt := "> 120.000 €"
                  quote := "1. El que, por acción u omisión, defraude a la Hacienda Pública estatal, autonómica, foral o local, eludiendo el pago de tributos ... siempre que la cuantía de la cuota defraudada ... exceda de ciento veinte mil euros será castigado con la pena de prisión de uno a cinco años y multa del tanto al séxtuplo de la citada cuantía, salvo que hubiere regularizado su situación tributaria en los términos del apartado 4 del presente artículo." }] }
  ]

/-- Kernel-checked theorem: every `Item` in `keyMandateItems` sits on a live BOE `Loc` and
    every `Loc` cited in its `Norm.refs` is also live. -/
theorem keyMandateItems_all_inForce :
    keyMandateItems.all (fun it =>
      it.loc.inForce && it.rules.all (fun n => n.refs.all Loc.inForce)) = true := by
  decide +kernel

/-- Direct alignment with `EsLaw.Rules.CE`: the full-Constitution coverage proofs for
    Art. 9, Art. 31, and Art. 133 CE are verified complete and sound. -/
theorem ce_fiscal_coverages_verified :
    EsLaw.Rules.CE.cov_a9.ok = true ∧ EsLaw.Rules.CE.cov_a9.complete = true ∧
    EsLaw.Rules.CE.cov_a31.ok = true ∧ EsLaw.Rules.CE.cov_a31.complete = true ∧
    EsLaw.Rules.CE.cov_a133.ok = true ∧ EsLaw.Rules.CE.cov_a133.complete = true :=
  ⟨ EsLaw.Rules.CE.cov_a9_ok, EsLaw.Rules.CE.cov_a9_complete
  , EsLaw.Rules.CE.cov_a31_ok, EsLaw.Rules.CE.cov_a31_complete
  , EsLaw.Rules.CE.cov_a133_ok, EsLaw.Rules.CE.cov_a133_complete
  ⟩

end TaxMandate.Corpus
