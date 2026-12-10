import EsLaw.Kernel.Fault
import EsLaw.Kernel.Chars
import EsLaw.Laws.CC
import EsLaw.Laws.CP
import EsLaw.Laws.ET
import EsLaw.Laws.IIEE
import EsLaw.Laws.IP
import EsLaw.Laws.IRNR
import EsLaw.Laws.IRPF
import EsLaw.Laws.IS
import EsLaw.Laws.ISD
import EsLaw.Laws.ITPAJD
import EsLaw.Laws.IVA
import EsLaw.Laws.LCSP
import EsLaw.Laws.LEC
import EsLaw.Laws.LECrim
import EsLaw.Laws.LGT
import EsLaw.Laws.LJCA
import EsLaw.Laws.LOPDGDD
import EsLaw.Laws.LOPJ
import EsLaw.Laws.LOTC
import EsLaw.Laws.LPACAP
import EsLaw.Laws.LRJPAC1992
import EsLaw.Laws.LRJSP
import EsLaw.Laws.RGAT
import EsLaw.Laws.RGR
import EsLaw.Laws.RGRST
import EsLaw.Laws.RGRVA
import EsLaw.Laws.RIRPF
import EsLaw.Laws.RIS
import EsLaw.Laws.RIVA

/-! All faults detected across Phase 1 Spanish laws.
Every fault with `Evidence.proves = true` is proved directly by Lean's kernel via `decide +kernel`.
Official TC rulings and reading-based findings are recorded with `Evidence.proves = false`. -/

namespace EsLaw.Faults
open EsLaw

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2020-14648) in BOE análisis: en la Cuestión 1231/2020, la inconstitucionalidad y nulidad del último párrafo del art. 238.bis, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 151/2020, de 22 de octubre -/
noncomputable def f_000_337e6834227d : Fault := {
  id := "337e6834227d",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LECrim.«a238bis», "", none⟩,
  words := "en la Cuestión 1231/2020, la inconstitucionalidad y nulidad del último párrafo del art. 238.bis, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 151/2020, de 22 de octubre",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LECrim.«a238bis», "", none⟩ "BOE-A-2020-14648" "en la Cuestión 1231/2020, la inconstitucionalidad y nulidad del último párrafo del art. 238.bis, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 151/2020, de 22 de octubre",
  note := "Tribunal Constitucional ruling (BOE-A-2020-14648) in BOE análisis: en la Cuestión 1231/2020, la inconstitucionalidad y nulidad del último párrafo del art. 238.bis, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 151/2020, de 22 de octubre",
  introducedBy := "BOE-A-2020-14648"
}
theorem f_000_337e6834227d_ok : f_000_337e6834227d.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2002-2504) in BOE análisis: en la CUESTIÓN 2829/1994, inconstitucional y derogado el art. 557, por Sentencia 10/2002, de 17 de enero -/
noncomputable def f_001_33d2de6139ed : Fault := {
  id := "33d2de6139ed",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LECrim.«a557», "", none⟩,
  words := "en la CUESTIÓN 2829/1994, inconstitucional y derogado el art. 557, por Sentencia 10/2002, de 17 de enero",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LECrim.«a557», "", none⟩ "BOE-T-2002-2504" "en la CUESTIÓN 2829/1994, inconstitucional y derogado el art. 557, por Sentencia 10/2002, de 17 de enero",
  note := "Tribunal Constitucional ruling (BOE-T-2002-2504) in BOE análisis: en la CUESTIÓN 2829/1994, inconstitucional y derogado el art. 557, por Sentencia 10/2002, de 17 de enero",
  introducedBy := "BOE-A-2002-2504"
}
theorem f_001_33d2de6139ed_ok : f_001_33d2de6139ed.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-1994-6778) in BOE análisis: en el recurso 1492/1988, inconstitucional y nulo el art. 504 bis, por Sentencia 71/1994, de 3 de marzo -/
noncomputable def f_002_127abf6a6d4f : Fault := {
  id := "127abf6a6d4f",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LECrim.«a504bis», "", none⟩,
  words := "en el recurso 1492/1988, inconstitucional y nulo el art. 504 bis, por Sentencia 71/1994, de 3 de marzo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LECrim.«a504bis», "", none⟩ "BOE-T-1994-6778" "en el recurso 1492/1988, inconstitucional y nulo el art. 504 bis, por Sentencia 71/1994, de 3 de marzo",
  note := "Tribunal Constitucional ruling (BOE-T-1994-6778) in BOE análisis: en el recurso 1492/1988, inconstitucional y nulo el art. 504 bis, por Sentencia 71/1994, de 3 de marzo",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_002_127abf6a6d4f_ok : f_002_127abf6a6d4f.ok = true := by decide +kernel

/-- [refToInactive] LECrim Artículo 746 cites LECrim Artículo 786 bis (status: repealed) -/
noncomputable def f_003_21e14cf3e56a : Fault := {
  id := "21e14cf3e56a",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LECrim.«a746», "", none⟩,
  words := "a lo dispuesto en el artículo 786 bis de esta",
  evidence := Evidence.inactive EsLaw.Laws.LECrim.«a786bis» "",
  note := "LECrim Artículo 746 cites LECrim Artículo 786 bis (status: repealed)",
  introducedBy := "BOE-A-2023-15135"
}
theorem f_003_21e14cf3e56a_ok : f_003_21e14cf3e56a.ok = true := by decide +kernel

/-- [refToInactive] LECrim Artículo 796 cites LOPJ Artículo ciento diez (status: repealed) -/
noncomputable def f_004_cb1116f57349 : Fault := {
  id := "cb1116f57349",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LECrim.«a796», "", none⟩,
  words := "con lo establecido en el artículo 110 de la Ley",
  evidence := Evidence.inactive EsLaw.Laws.LOPJ.«a110» "",
  note := "LECrim Artículo 796 cites LOPJ Artículo ciento diez (status: repealed)",
  introducedBy := "BOE-A-2010-9953"
}
theorem f_004_cb1116f57349_ok : f_004_cb1116f57349.ok = true := by decide +kernel

/-- [refToInactive] LECrim Artículo 797 bis cites LOPJ Artículo ciento diez (status: repealed) -/
noncomputable def f_005_4eacb6929de0 : Fault := {
  id := "4eacb6929de0",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LECrim.«a797bis», "", none⟩,
  words := "con lo establecido en el artículo 110 de la Ley",
  evidence := Evidence.inactive EsLaw.Laws.LOPJ.«a110» "",
  note := "LECrim Artículo 797 bis cites LOPJ Artículo ciento diez (status: repealed)",
  introducedBy := "BOE-A-2004-21760"
}
theorem f_005_4eacb6929de0_ok : f_005_4eacb6929de0.ok = true := by decide +kernel

/-- [refToInactive] LECrim Artículos 800 cites LOPJ Artículo ciento diez (status: repealed) -/
noncomputable def f_006_c6f3af87d630 : Fault := {
  id := "c6f3af87d630",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LECrim.«a800», "", none⟩,
  words := "con lo establecido en el artículo 110 de la Ley",
  evidence := Evidence.inactive EsLaw.Laws.LOPJ.«a110» "",
  note := "LECrim Artículos 800 cites LOPJ Artículo ciento diez (status: repealed)",
  introducedBy := "BOE-A-2009-17493"
}
theorem f_006_c6f3af87d630_ok : f_006_c6f3af87d630.ok = true := by decide +kernel

/-- [refToInactive] LECrim Artículo 962 cites LOPJ Artículo ciento diez (status: repealed) -/
noncomputable def f_007_3ac9268510eb : Fault := {
  id := "3ac9268510eb",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LECrim.«a962», "", none⟩,
  words := "con lo establecido en el artículo 110 de la Ley",
  evidence := Evidence.inactive EsLaw.Laws.LOPJ.«a110» "",
  note := "LECrim Artículo 962 cites LOPJ Artículo ciento diez (status: repealed)",
  introducedBy := "BOE-A-2015-3439"
}
theorem f_007_3ac9268510eb_ok : f_007_3ac9268510eb.ok = true := by decide +kernel

/-- [refToInactive] LECrim Artículo 965 cites LOPJ Artículo ciento diez (status: repealed) -/
noncomputable def f_008_5d0bc01799b9 : Fault := {
  id := "5d0bc01799b9",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LECrim.«a965», "", none⟩,
  words := "con lo establecido en el artículo 110 de la Ley",
  evidence := Evidence.inactive EsLaw.Laws.LOPJ.«a110» "",
  note := "LECrim Artículo 965 cites LOPJ Artículo ciento diez (status: repealed)",
  introducedBy := "BOE-A-2015-3439"
}
theorem f_008_5d0bc01799b9_ok : f_008_5d0bc01799b9.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2012-14060) in BOE análisis: en la Cuestión 8912/2006, inconstitucional y nulo el inciso indicado del art. 92.8, por Sentencia 185/2012, de 17 de octubre -/
noncomputable def f_009_2574895425a3 : Fault := {
  id := "2574895425a3",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.CC.«a92», "", none⟩,
  words := "en la Cuestión 8912/2006, inconstitucional y nulo el inciso indicado del art. 92.8, por Sentencia 185/2012, de 17 de octubre",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.CC.«a92», "", none⟩ "BOE-A-2012-14060" "en la Cuestión 8912/2006, inconstitucional y nulo el inciso indicado del art. 92.8, por Sentencia 185/2012, de 17 de octubre",
  note := "Tribunal Constitucional ruling (BOE-A-2012-14060) in BOE análisis: en la Cuestión 8912/2006, inconstitucional y nulo el inciso indicado del art. 92.8, por Sentencia 185/2012, de 17 de octubre",
  introducedBy := "BOE-A-2022-14580"
}
theorem f_009_2574895425a3_ok : f_009_2574895425a3.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2011-273) in BOE análisis: en la Cuestión 4511/1999, la inconstitucionalidad del primer párrafo del art. 211 con los efectos indicados por el fj6, por Sentencia 131/2010, de 2 de diciembre -/
noncomputable def f_010_de28c40c37d2 : Fault := {
  id := "de28c40c37d2",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.CC.«a211», "", none⟩,
  words := "en la Cuestión 4511/1999, la inconstitucionalidad del primer párrafo del art. 211 con los efectos indicados por el fj6, por Sentencia 131/2010, de 2 de diciembre",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.CC.«a211», "", none⟩ "BOE-A-2011-273" "en la Cuestión 4511/1999, la inconstitucionalidad del primer párrafo del art. 211 con los efectos indicados por el fj6, por Sentencia 131/2010, de 2 de diciembre",
  note := "Tribunal Constitucional ruling (BOE-A-2011-273) in BOE análisis: en la Cuestión 4511/1999, la inconstitucionalidad del primer párrafo del art. 211 con los efectos indicados por el fj6, por Sentencia 131/2010, de 2 de diciembre",
  introducedBy := "BOE-A-2021-9233"
}
theorem f_010_de28c40c37d2_ok : f_010_de28c40c37d2.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2006-4766) in BOE análisis: en la Cuestión 3180/2004, inconstitucional, en la forma indicada, el párrafo 1 del art. 133, por Sentencia 52/2006, de 16 de febrero -/
noncomputable def f_011_662137bd4ef6 : Fault := {
  id := "662137bd4ef6",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.CC.«a133», "", none⟩,
  words := "en la Cuestión 3180/2004, inconstitucional, en la forma indicada, el párrafo 1 del art. 133, por Sentencia 52/2006, de 16 de febrero",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.CC.«a133», "", none⟩ "BOE-T-2006-4766" "en la Cuestión 3180/2004, inconstitucional, en la forma indicada, el párrafo 1 del art. 133, por Sentencia 52/2006, de 16 de febrero",
  note := "Tribunal Constitucional ruling (BOE-T-2006-4766) in BOE análisis: en la Cuestión 3180/2004, inconstitucional, en la forma indicada, el párrafo 1 del art. 133, por Sentencia 52/2006, de 16 de febrero",
  introducedBy := "BOE-A-2021-9233"
}
theorem f_011_662137bd4ef6_ok : f_011_662137bd4ef6.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2005-19626) in BOE análisis: en la Cuestión 1687/1998, inconstitucional en la forma indicada el párrafo 1 del art. 133, por Sentencia 273/2005, de 27 de octubre de 2005 -/
noncomputable def f_012_140ce7ddb029 : Fault := {
  id := "140ce7ddb029",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.CC.«a133», "", none⟩,
  words := "en la Cuestión 1687/1998, inconstitucional en la forma indicada el párrafo 1 del art. 133, por Sentencia 273/2005, de 27 de octubre de 2005",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.CC.«a133», "", none⟩ "BOE-T-2005-19626" "en la Cuestión 1687/1998, inconstitucional en la forma indicada el párrafo 1 del art. 133, por Sentencia 273/2005, de 27 de octubre de 2005",
  note := "Tribunal Constitucional ruling (BOE-T-2005-19626) in BOE análisis: en la Cuestión 1687/1998, inconstitucional en la forma indicada el párrafo 1 del art. 133, por Sentencia 273/2005, de 27 de octubre de 2005",
  introducedBy := "BOE-A-2021-9233"
}
theorem f_012_140ce7ddb029_ok : f_012_140ce7ddb029.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2005-11743) in BOE análisis: en la Cuestión 4203/2003, inconstitucional el párrafo 1 del art. 136, según el fj 3, por Sentencia 156/2005, de 9 de junio -/
noncomputable def f_013_31e1dd0db2d3 : Fault := {
  id := "31e1dd0db2d3",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.CC.«a136», "", none⟩,
  words := "en la Cuestión 4203/2003, inconstitucional el párrafo 1 del art. 136, según el fj 3, por Sentencia 156/2005, de 9 de junio",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.CC.«a136», "", none⟩ "BOE-T-2005-11743" "en la Cuestión 4203/2003, inconstitucional el párrafo 1 del art. 136, según el fj 3, por Sentencia 156/2005, de 9 de junio",
  note := "Tribunal Constitucional ruling (BOE-T-2005-11743) in BOE análisis: en la Cuestión 4203/2003, inconstitucional el párrafo 1 del art. 136, según el fj 3, por Sentencia 156/2005, de 9 de junio",
  introducedBy := "BOE-A-2015-8470"
}
theorem f_013_31e1dd0db2d3_ok : f_013_31e1dd0db2d3.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2005-10545) in BOE análisis: en la Cuestión 929/1996, la inconstitucionalidad del párrafo primero del art. 136, por Sentencia 138/2005, de 26 de mayo -/
noncomputable def f_014_2d717c65f799 : Fault := {
  id := "2d717c65f799",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.CC.«a136», "", none⟩,
  words := "en la Cuestión 929/1996, la inconstitucionalidad del párrafo primero del art. 136, por Sentencia 138/2005, de 26 de mayo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.CC.«a136», "", none⟩ "BOE-T-2005-10545" "en la Cuestión 929/1996, la inconstitucionalidad del párrafo primero del art. 136, por Sentencia 138/2005, de 26 de mayo",
  note := "Tribunal Constitucional ruling (BOE-T-2005-10545) in BOE análisis: en la Cuestión 929/1996, la inconstitucionalidad del párrafo primero del art. 136, por Sentencia 138/2005, de 26 de mayo",
  introducedBy := "BOE-A-2015-8470"
}
theorem f_014_2d717c65f799_ok : f_014_2d717c65f799.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2002-5097) in BOE análisis: en la Cuestión 1724/1995 inconstitucional y derogado lo indicado del art. 9.2, por Sentencia 39/2002, de 14 de febrero -/
noncomputable def f_015_c73fa00ac8ac : Fault := {
  id := "c73fa00ac8ac",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.CC.«a9», "", none⟩,
  words := "en la Cuestión 1724/1995 inconstitucional y derogado lo indicado del art. 9.2, por Sentencia 39/2002, de 14 de febrero",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.CC.«a9», "", none⟩ "BOE-T-2002-5097" "en la Cuestión 1724/1995 inconstitucional y derogado lo indicado del art. 9.2, por Sentencia 39/2002, de 14 de febrero",
  note := "Tribunal Constitucional ruling (BOE-T-2002-5097) in BOE análisis: en la Cuestión 1724/1995 inconstitucional y derogado lo indicado del art. 9.2, por Sentencia 39/2002, de 14 de febrero",
  introducedBy := "BOE-A-2021-9233"
}
theorem f_015_c73fa00ac8ac_ok : f_015_c73fa00ac8ac.ok = true := by decide +kernel

/-- [danglingRef] CC Art 80 cites LEC 'a954', which does not exist -/
noncomputable def f_016_658eb4d6270a : Fault := {
  id := "658eb4d6270a",
  kind := .danglingRef,
  site := ⟨EsLaw.Laws.CC.«a80», "", none⟩,
  words := "a las que se refiere el artículo 954 de la Ley",
  evidence := Evidence.notAmong "a954" "LEC" EsLaw.Laws.LEC.index 0 1,
  note := "CC Art 80 cites LEC 'a954', which does not exist",
  introducedBy := "BOE-A-1981-16216"
}
theorem f_016_658eb4d6270a_ok : f_016_658eb4d6270a.ok = true := by decide +kernel

/-- [refToInactive] LOTC Artículo cuarenta y seis cites LOTC Artículo cuarenta y cinco (status: repealed) -/
noncomputable def f_017_d679fb43c924 : Fault := {
  id := "d679fb43c924",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LOTC.«a46», "", none⟩,
  words := "a) En los casos de los artículos cuarenta y dos y cuarenta y cinco, la",
  evidence := Evidence.inactive EsLaw.Laws.LOTC.«a45» "",
  note := "LOTC Artículo cuarenta y seis cites LOTC Artículo cuarenta y cinco (status: repealed)",
  introducedBy := "BOE-A-1979-23709"
}
theorem f_017_d679fb43c924_ok : f_017_d679fb43c924.ok = true := by decide +kernel

/-- [danglingRef] LOTC Artículo setenta y tres cites apartado '3' of LOTC Artículo cincuenta y nueve, which does not exist -/
noncomputable def f_018_83bdf6d51b73 : Fault := {
  id := "83bdf6d51b73",
  kind := .danglingRef,
  site := ⟨EsLaw.Laws.LOTC.«a73», "", none⟩,
  words := "a los que se refiere el artículo 59.3(*) de",
  evidence := Evidence.missing EsLaw.Laws.LOTC.«a59» "3",
  note := "LOTC Artículo setenta y tres cites apartado '3' of LOTC Artículo cincuenta y nueve, which does not exist",
  introducedBy := "BOE-A-2007-10483"
}
theorem f_018_83bdf6d51b73_ok : f_018_83bdf6d51b73.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2019-10913) in BOE análisis: en la Cuestión 4314/2018, la inconstitucionalidad y nulidad de los incisos indicados del art. 294.1, por Sentencia 85/2019, de 19 de junio -/
noncomputable def f_019_d26acf1353cd : Fault := {
  id := "d26acf1353cd",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LOPJ.«a294», "", none⟩,
  words := "en la Cuestión 4314/2018, la inconstitucionalidad y nulidad de los incisos indicados del art. 294.1, por Sentencia 85/2019, de 19 de junio",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LOPJ.«a294», "", none⟩ "BOE-A-2019-10913" "en la Cuestión 4314/2018, la inconstitucionalidad y nulidad de los incisos indicados del art. 294.1, por Sentencia 85/2019, de 19 de junio",
  note := "Tribunal Constitucional ruling (BOE-A-2019-10913) in BOE análisis: en la Cuestión 4314/2018, la inconstitucionalidad y nulidad de los incisos indicados del art. 294.1, por Sentencia 85/2019, de 19 de junio",
  introducedBy := "BOE-A-2019-10913"
}
theorem f_019_d26acf1353cd_ok : f_019_d26acf1353cd.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2019-460) in BOE análisis: en la Cuestión 135/2018, inconstitucionales y nulos el art. 367.1 y los incisos indicados del 2, por Sentencia 135/2018, de 13 de diciembre -/
noncomputable def f_020_b225134838db : Fault := {
  id := "b225134838db",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LOPJ.«a367», "", none⟩,
  words := "en la Cuestión 135/2018, inconstitucionales y nulos el art. 367.1 y los incisos indicados del 2, por Sentencia 135/2018, de 13 de diciembre",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LOPJ.«a367», "", none⟩ "BOE-A-2019-460" "en la Cuestión 135/2018, inconstitucionales y nulos el art. 367.1 y los incisos indicados del 2, por Sentencia 135/2018, de 13 de diciembre",
  note := "Tribunal Constitucional ruling (BOE-A-2019-460) in BOE análisis: en la Cuestión 135/2018, inconstitucionales y nulos el art. 367.1 y los incisos indicados del 2, por Sentencia 135/2018, de 13 de diciembre",
  introducedBy := "BOE-A-2019-460"
}
theorem f_020_b225134838db_ok : f_020_b225134838db.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-1990-10080) in BOE análisis: en los Recursos acumulados 859, 861, 864 y 870/1985, la inconstitucionalidad y nulidad del art. 37.4 y la constitucionalidad de los arts. 171.4, 439.2, 455 y 469.2 interpretados en el sentido expuesto en los fundamentos jurídicos, por Sentencia 56/1990, de 29 de marzo -/
noncomputable def f_021_5ee5048ca7d5 : Fault := {
  id := "5ee5048ca7d5",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LOPJ.«a37», "", none⟩,
  words := "en los Recursos acumulados 859, 861, 864 y 870/1985, la inconstitucionalidad y nulidad del art. 37.4 y la constitucionalidad de los arts. 171.4, 439.2, 455 y 469.2 interpretados en el sentido expuesto en los fundamentos jurídicos, por Sentencia 56/1990, de 29 de marzo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LOPJ.«a37», "", none⟩ "BOE-T-1990-10080" "en los Recursos acumulados 859, 861, 864 y 870/1985, la inconstitucionalidad y nulidad del art. 37.4 y la constitucionalidad de los arts. 171.4, 439.2, 455 y 469.2 interpretados en el sentido expuesto en los fundamentos jurídicos, por Sentencia 56/1990, de 29 de marzo",
  note := "Tribunal Constitucional ruling (BOE-T-1990-10080) in BOE análisis: en los Recursos acumulados 859, 861, 864 y 870/1985, la inconstitucionalidad y nulidad del art. 37.4 y la constitucionalidad de los arts. 171.4, 439.2, 455 y 469.2 interpretados en el sentido expuesto en los fundamentos jurídicos, por Sentencia 56/1990, de 29 de marzo",
  introducedBy := "BOE-A-2003-23644"
}
theorem f_021_5ee5048ca7d5_ok : f_021_5ee5048ca7d5.ok = true := by decide +kernel

/-- [refToInactive] LOPJ Artículo trescientos cuarenta y nueve cites LOPJ Artículo ciento dieciocho (status: repealed) -/
noncomputable def f_022_76b623ffc94a : Fault := {
  id := "76b623ffc94a",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LOPJ.«a349», "", none⟩,
  words := "establecidos en el artículo 118.2 y 3.",
  evidence := Evidence.inactive EsLaw.Laws.LOPJ.«a118» "",
  note := "LOPJ Artículo trescientos cuarenta y nueve cites LOPJ Artículo ciento dieciocho (status: repealed)",
  introducedBy := "BOE-A-2003-23644"
}
theorem f_022_76b623ffc94a_ok : f_022_76b623ffc94a.ok = true := by decide +kernel

/-- [refToInactive] LOPJ Artículo cuatrocientos veinticuatro cites LOPJ Artículo ciento cuarenta y dos (status: repealed) -/
noncomputable def f_023_0ab63aa9d0ff : Fault := {
  id := "0ab63aa9d0ff",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LOPJ.«a424», "", none⟩,
  words := "establecidos en los artículos 142 y 143 de",
  evidence := Evidence.inactive EsLaw.Laws.LOPJ.«a142» "",
  note := "LOPJ Artículo cuatrocientos veinticuatro cites LOPJ Artículo ciento cuarenta y dos (status: repealed)",
  introducedBy := "BOE-A-2003-23644"
}
theorem f_023_0ab63aa9d0ff_ok : f_023_0ab63aa9d0ff.ok = true := by decide +kernel

/-- [refToInactive] LOPJ Artículo cuatrocientos veinticuatro cites LOPJ Artículo ciento cuarenta y tres (status: repealed) -/
noncomputable def f_024_59a4aee0e5a5 : Fault := {
  id := "59a4aee0e5a5",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LOPJ.«a424», "", none⟩,
  words := "en los artículos 142 y 143 de esta",
  evidence := Evidence.inactive EsLaw.Laws.LOPJ.«a143» "",
  note := "LOPJ Artículo cuatrocientos veinticuatro cites LOPJ Artículo ciento cuarenta y tres (status: repealed)",
  introducedBy := "BOE-A-2003-23644"
}
theorem f_024_59a4aee0e5a5_ok : f_024_59a4aee0e5a5.ok = true := by decide +kernel

/-- [refToInactive] LOPJ Artículo cuatrocientos sesenta y ocho cites LRJPAC1992 Artículo 35 (status: repealed) -/
noncomputable def f_025_45bf6cb10e40 : Fault := {
  id := "45bf6cb10e40",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LOPJ.«a468», "", none⟩,
  words := "los reconocidos por el artículo 35 de la Ley",
  evidence := Evidence.inactive EsLaw.Laws.LRJPAC1992.«a35» "",
  note := "LOPJ Artículo cuatrocientos sesenta y ocho cites LRJPAC1992 Artículo 35 (status: repealed)",
  introducedBy := "BOE-A-2015-8167"
}
theorem f_025_45bf6cb10e40_ok : f_025_45bf6cb10e40.ok = true := by decide +kernel

/-- [duplicateDesignation] LOPJ Artículo cuatrocientos sesenta y ocho bis contains 2 subdivisions with designation '1' -/
noncomputable def f_026_d68d06ec2903 : Fault := {
  id := "d68d06ec2903",
  kind := .duplicateDesignation,
  site := ⟨EsLaw.Laws.LOPJ.«a468bis», "", none⟩,
  words := "1. Las faltas podrán ser muy graves, graves y leves. | 1. Se consideran faltas muy graves:",
  evidence := Evidence.duplicate EsLaw.Laws.LOPJ.«a468bis» "1",
  note := "LOPJ Artículo cuatrocientos sesenta y ocho bis contains 2 subdivisions with designation '1'",
  introducedBy := "BOE-A-2015-8167"
}
theorem f_026_d68d06ec2903_ok : f_026_d68d06ec2903.ok = true := by decide +kernel

/-- [refToInactive] LOPJ Artículo quinientos treinta y cinco cites LRJPAC1992 Artículo 35 (status: repealed) -/
noncomputable def f_027_d5454906cc80 : Fault := {
  id := "d5454906cc80",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LOPJ.«a535», "", none⟩,
  words := "los reconocidos por el artículo 35 de la Ley",
  evidence := Evidence.inactive EsLaw.Laws.LRJPAC1992.«a35» "",
  note := "LOPJ Artículo quinientos treinta y cinco cites LRJPAC1992 Artículo 35 (status: repealed)",
  introducedBy := "BOE-A-2003-23644"
}
theorem f_027_d5454906cc80_ok : f_027_d5454906cc80.ok = true := by decide +kernel

/-- [extraWord] Repeated word 'Artículo' in LOPJ heading: 'Artículo Artículo seiscientos veinte bis' -/
noncomputable def f_028_c0ec13e8c408 : Fault := {
  id := "c0ec13e8c408",
  kind := .extraWord,
  site := ⟨EsLaw.Laws.LOPJ.«a620bis», "", none⟩,
  words := "Artículo Artículo seiscientos veinte bis",
  evidence := Evidence.reading "Artículo Artículo seiscientos veinte bis" "Repeated word 'Artículo' in official BOE heading",
  note := "Repeated word 'Artículo' in LOPJ heading: 'Artículo Artículo seiscientos veinte bis'",
  introducedBy := "BOE-A-2025-76"
}
theorem f_028_c0ec13e8c408_ok : f_028_c0ec13e8c408.ok = true := by decide +kernel

/-- [refToInactive] LOPJ Disposición adicional primera cites LOPJ Artículo ciento diez (status: repealed) -/
noncomputable def f_029_5e9d59e7d3eb : Fault := {
  id := "5e9d59e7d3eb",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LOPJ.«da1», "", none⟩,
  words := "de lo que dispone el artículo 110. Cuando",
  evidence := Evidence.inactive EsLaw.Laws.LOPJ.«a110» "",
  note := "LOPJ Disposición adicional primera cites LOPJ Artículo ciento diez (status: repealed)",
  introducedBy := "BOE-A-2000-9230"
}
theorem f_029_5e9d59e7d3eb_ok : f_029_5e9d59e7d3eb.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2006-8141) in BOE análisis: en la Cuestión 3001/1997, la inconstitucionalidad y nulidad del apartado 2 del art. 36, por Sentencia 111/2006, de 5 de abril -/
noncomputable def f_030_b542dc702100 : Fault := {
  id := "b542dc702100",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.ISD.«a36», "", none⟩,
  words := "en la Cuestión 3001/1997, la inconstitucionalidad y nulidad del apartado 2 del art. 36, por Sentencia 111/2006, de 5 de abril",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.ISD.«a36», "", none⟩ "BOE-T-2006-8141" "en la Cuestión 3001/1997, la inconstitucionalidad y nulidad del apartado 2 del art. 36, por Sentencia 111/2006, de 5 de abril",
  note := "Tribunal Constitucional ruling (BOE-T-2006-8141) in BOE análisis: en la Cuestión 3001/1997, la inconstitucionalidad y nulidad del apartado 2 del art. 36, por Sentencia 111/2006, de 5 de abril",
  introducedBy := "BOE-A-2006-8141"
}
theorem f_030_b542dc702100_ok : f_030_b542dc702100.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2003-15234) in BOE análisis: la inconstitucionalidad y nulidad del art. 70 y la disposición transitoria 7.3 y 4, en la redacción dada por el art. 34 del Real Decreto-ley 12/1995, de 28 de diciembre; en lo referente a las Islas Canarias, con los efectos citados en el f.j.10;, por Sentencia 137/2003, de 3 de julio -/
noncomputable def f_031_30fe5ac54292 : Fault := {
  id := "30fe5ac54292",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.IIEE.«a70», "", none⟩,
  words := "la inconstitucionalidad y nulidad del art. 70 y la disposición transitoria 7.3 y 4, en la redacción dada por el art. 34 del Real Decreto-ley 12/1995, de 28 de diciembre; en lo referente a las Islas Canarias, con los efectos citados en el f.j.10;, por Sentencia 137/2003, de 3 de julio",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.IIEE.«a70», "", none⟩ "BOE-T-2003-15234" "la inconstitucionalidad y nulidad del art. 70 y la disposición transitoria 7.3 y 4, en la redacción dada por el art. 34 del Real Decreto-ley 12/1995, de 28 de diciembre; en lo referente a las Islas Canarias, con los efectos citados en el f.j.10;, por Sentencia 137/2003, de 3 de julio",
  note := "Tribunal Constitucional ruling (BOE-T-2003-15234) in BOE análisis: la inconstitucionalidad y nulidad del art. 70 y la disposición transitoria 7.3 y 4, en la redacción dada por el art. 34 del Real Decreto-ley 12/1995, de 28 de diciembre; en lo referente a las Islas Canarias, con los efectos citados en el f.j.10;, por Sentencia 137/2003, de 3 de julio",
  introducedBy := "BOE-A-2021-11473"
}
theorem f_031_30fe5ac54292_ok : f_031_30fe5ac54292.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2003-15234) in BOE análisis: la inconstitucionalidad y nulidad del art. 70 y la disposición transitoria 7.3 y 4, en la redacción dada por el art. 34 del Real Decreto-ley 12/1995, de 28 de diciembre; en lo referente a las Islas Canarias, con los efectos citados en el f.j.10;, por Sentencia 137/2003, de 3 de julio -/
noncomputable def f_032_c852eeb6d09f : Fault := {
  id := "c852eeb6d09f",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.IIEE.«dt7», "", none⟩,
  words := "la inconstitucionalidad y nulidad del art. 70 y la disposición transitoria 7.3 y 4, en la redacción dada por el art. 34 del Real Decreto-ley 12/1995, de 28 de diciembre; en lo referente a las Islas Canarias, con los efectos citados en el f.j.10;, por Sentencia 137/2003, de 3 de julio",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.IIEE.«dt7», "", none⟩ "BOE-T-2003-15234" "la inconstitucionalidad y nulidad del art. 70 y la disposición transitoria 7.3 y 4, en la redacción dada por el art. 34 del Real Decreto-ley 12/1995, de 28 de diciembre; en lo referente a las Islas Canarias, con los efectos citados en el f.j.10;, por Sentencia 137/2003, de 3 de julio",
  note := "Tribunal Constitucional ruling (BOE-T-2003-15234) in BOE análisis: la inconstitucionalidad y nulidad del art. 70 y la disposición transitoria 7.3 y 4, en la redacción dada por el art. 34 del Real Decreto-ley 12/1995, de 28 de diciembre; en lo referente a las Islas Canarias, con los efectos citados en el f.j.10;, por Sentencia 137/2003, de 3 de julio",
  introducedBy := "BOE-A-2007-22295"
}
theorem f_032_c852eeb6d09f_ok : f_032_c852eeb6d09f.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Supremo ruling (BOE-A-2019-13563) in BOE análisis: la nulidad de las disposiciones transitorias 4 y 5, en la redacción dada por el Real Decreto 529/2017, de 26 de mayo, por Sentencia del TS de 5 de julio de 2019 -/
noncomputable def f_033_1200eb9de6ea : Fault := {
  id := "1200eb9de6ea",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.RIVA.«dt4», "", none⟩,
  words := "la nulidad de las disposiciones transitorias 4 y 5, en la redacción dada por el Real Decreto 529/2017, de 26 de mayo, por Sentencia del TS de 5 de julio de 2019",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.RIVA.«dt4», "", none⟩ "BOE-A-2019-13563" "la nulidad de las disposiciones transitorias 4 y 5, en la redacción dada por el Real Decreto 529/2017, de 26 de mayo, por Sentencia del TS de 5 de julio de 2019",
  note := "Tribunal Supremo ruling (BOE-A-2019-13563) in BOE análisis: la nulidad de las disposiciones transitorias 4 y 5, en la redacción dada por el Real Decreto 529/2017, de 26 de mayo, por Sentencia del TS de 5 de julio de 2019",
  introducedBy := "BOE-A-2026-4667"
}
theorem f_033_1200eb9de6ea_ok : f_033_1200eb9de6ea.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Supremo ruling (BOE-A-2019-13563) in BOE análisis: la nulidad de las disposiciones transitorias 4 y 5, en la redacción dada por el Real Decreto 529/2017, de 26 de mayo, por Sentencia del TS de 5 de julio de 2019 -/
noncomputable def f_034_568fc8fdcc74 : Fault := {
  id := "568fc8fdcc74",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.RIVA.«dt5», "", none⟩,
  words := "la nulidad de las disposiciones transitorias 4 y 5, en la redacción dada por el Real Decreto 529/2017, de 26 de mayo, por Sentencia del TS de 5 de julio de 2019",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.RIVA.«dt5», "", none⟩ "BOE-A-2019-13563" "la nulidad de las disposiciones transitorias 4 y 5, en la redacción dada por el Real Decreto 529/2017, de 26 de mayo, por Sentencia del TS de 5 de julio de 2019",
  note := "Tribunal Supremo ruling (BOE-A-2019-13563) in BOE análisis: la nulidad de las disposiciones transitorias 4 y 5, en la redacción dada por el Real Decreto 529/2017, de 26 de mayo, por Sentencia del TS de 5 de julio de 2019",
  introducedBy := "BOE-A-2019-13563"
}
theorem f_034_568fc8fdcc74_ok : f_034_568fc8fdcc74.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Supremo ruling (BOE-A-2016-4778) in BOE análisis: la nulidad del inciso indicado del art. 74.1, en la redacción dada por el art. 1.19 del Real Decreto 1073/2014, de 19 de diciembre, por Sentencia del TS de 9 de febrero de 2016 -/
noncomputable def f_035_0eb7e4f00905 : Fault := {
  id := "0eb7e4f00905",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.RIVA.«a74», "", none⟩,
  words := "la nulidad del inciso indicado del art. 74.1, en la redacción dada por el art. 1.19 del Real Decreto 1073/2014, de 19 de diciembre, por Sentencia del TS de 9 de febrero de 2016",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.RIVA.«a74», "", none⟩ "BOE-A-2016-4778" "la nulidad del inciso indicado del art. 74.1, en la redacción dada por el art. 1.19 del Real Decreto 1073/2014, de 19 de diciembre, por Sentencia del TS de 9 de febrero de 2016",
  note := "Tribunal Supremo ruling (BOE-A-2016-4778) in BOE análisis: la nulidad del inciso indicado del art. 74.1, en la redacción dada por el art. 1.19 del Real Decreto 1073/2014, de 19 de diciembre, por Sentencia del TS de 9 de febrero de 2016",
  introducedBy := "BOE-A-2021-10026"
}
theorem f_035_0eb7e4f00905_ok : f_035_0eb7e4f00905.ok = true := by decide +kernel

/-- [refToInactive] RIVA Artículo 63 cites RGAT Artículo 36 (status: suppressed) -/
noncomputable def f_036_aea9b925f4ca : Fault := {
  id := "aea9b925f4ca",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.RIVA.«a63», "", none⟩,
  words := "los artículos 33 a 36 del",
  evidence := Evidence.inactive EsLaw.Laws.RGAT.«a36» "",
  note := "RIVA Artículo 63 cites RGAT Artículo 36 (status: suppressed)",
  introducedBy := "BOE-A-2023-8576"
}
theorem f_036_aea9b925f4ca_ok : f_036_aea9b925f4ca.ok = true := by decide +kernel

/-- [refToInactive] RIVA Artículo 64 cites RGAT Artículo 36 (status: suppressed) -/
noncomputable def f_037_d3ee039b73c1 : Fault := {
  id := "d3ee039b73c1",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.RIVA.«a64», "", none⟩,
  words := "los artículos 33 a 36 del",
  evidence := Evidence.inactive EsLaw.Laws.RGAT.«a36» "",
  note := "RIVA Artículo 64 cites RGAT Artículo 36 (status: suppressed)",
  introducedBy := "BOE-A-2017-15843"
}
theorem f_037_d3ee039b73c1_ok : f_037_d3ee039b73c1.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2006-8143) in BOE análisis: en la Cuestión 1438/2000, la inconstitucionalidad y nulidad del art. 56.3, en su redacción original, y del 56.4 en la redacción dada por el art. 60.6 de la Ley 21/2001, de 27 de diciembre, por Sentencia 113/2006, de 5 de abril -/
noncomputable def f_038_d12c0f4d0d46 : Fault := {
  id := "d12c0f4d0d46",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.ITPAJD.«a56», "", none⟩,
  words := "en la Cuestión 1438/2000, la inconstitucionalidad y nulidad del art. 56.3, en su redacción original, y del 56.4 en la redacción dada por el art. 60.6 de la Ley 21/2001, de 27 de diciembre, por Sentencia 113/2006, de 5 de abril",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.ITPAJD.«a56», "", none⟩ "BOE-T-2006-8143" "en la Cuestión 1438/2000, la inconstitucionalidad y nulidad del art. 56.3, en su redacción original, y del 56.4 en la redacción dada por el art. 60.6 de la Ley 21/2001, de 27 de diciembre, por Sentencia 113/2006, de 5 de abril",
  note := "Tribunal Constitucional ruling (BOE-T-2006-8143) in BOE análisis: en la Cuestión 1438/2000, la inconstitucionalidad y nulidad del art. 56.3, en su redacción original, y del 56.4 en la redacción dada por el art. 60.6 de la Ley 21/2001, de 27 de diciembre, por Sentencia 113/2006, de 5 de abril",
  introducedBy := "BOE-A-2008-20802"
}
theorem f_038_d12c0f4d0d46_ok : f_038_d12c0f4d0d46.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2000-15261) in BOE análisis: en el recurso 1404/1989,  inconstitucional y nula la disposición adicional 4 de la Ley 8/1989, de 13 de abril y su reproducción en el art. 14.7, por Sentencia 194/2000, de 19 de julio -/
noncomputable def f_039_ac2b43cfa13f : Fault := {
  id := "ac2b43cfa13f",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.ITPAJD.«a14», "", none⟩,
  words := "en el recurso 1404/1989,  inconstitucional y nula la disposición adicional 4 de la Ley 8/1989, de 13 de abril y su reproducción en el art. 14.7, por Sentencia 194/2000, de 19 de julio",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.ITPAJD.«a14», "", none⟩ "BOE-T-2000-15261" "en el recurso 1404/1989,  inconstitucional y nula la disposición adicional 4 de la Ley 8/1989, de 13 de abril y su reproducción en el art. 14.7, por Sentencia 194/2000, de 19 de julio",
  note := "Tribunal Constitucional ruling (BOE-T-2000-15261) in BOE análisis: en el recurso 1404/1989,  inconstitucional y nula la disposición adicional 4 de la Ley 8/1989, de 13 de abril y su reproducción en el art. 14.7, por Sentencia 194/2000, de 19 de julio",
  introducedBy := "BOE-A-2000-15261"
}
theorem f_039_ac2b43cfa13f_ok : f_039_ac2b43cfa13f.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2012-7511) in BOE análisis: en la Cuestión 4246/2001, inconstitucional y nulo, en la redacción original, el art. 335, por Sentencia 101/2012, de 8 de mayo -/
noncomputable def f_040_dc62195224e2 : Fault := {
  id := "dc62195224e2",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.CP.«a335», "", none⟩,
  words := "en la Cuestión 4246/2001, inconstitucional y nulo, en la redacción original, el art. 335, por Sentencia 101/2012, de 8 de mayo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.CP.«a335», "", none⟩ "BOE-A-2012-7511" "en la Cuestión 4246/2001, inconstitucional y nulo, en la redacción original, el art. 335, por Sentencia 101/2012, de 8 de mayo",
  note := "Tribunal Constitucional ruling (BOE-A-2012-7511) in BOE análisis: en la Cuestión 4246/2001, inconstitucional y nulo, en la redacción original, el art. 335, por Sentencia 101/2012, de 8 de mayo",
  introducedBy := "BOE-A-2023-7935"
}
theorem f_040_dc62195224e2_ok : f_040_dc62195224e2.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-T-2007-21161) in BOE análisis: en la Cuestión 5152/2000, la inconstitucionalidad y nulidad de lo indicado del art. 607.2 y la constitucionalidad del primer inciso del mismo, interpretado según el f.j 9, por Sentencia 235/2007, de 7 de noviembre -/
noncomputable def f_041_920183e61793 : Fault := {
  id := "920183e61793",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.CP.«a607», "", none⟩,
  words := "en la Cuestión 5152/2000, la inconstitucionalidad y nulidad de lo indicado del art. 607.2 y la constitucionalidad del primer inciso del mismo, interpretado según el f.j 9, por Sentencia 235/2007, de 7 de noviembre",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.CP.«a607», "", none⟩ "BOE-T-2007-21161" "en la Cuestión 5152/2000, la inconstitucionalidad y nulidad de lo indicado del art. 607.2 y la constitucionalidad del primer inciso del mismo, interpretado según el f.j 9, por Sentencia 235/2007, de 7 de noviembre",
  note := "Tribunal Constitucional ruling (BOE-T-2007-21161) in BOE análisis: en la Cuestión 5152/2000, la inconstitucionalidad y nulidad de lo indicado del art. 607.2 y la constitucionalidad del primer inciso del mismo, interpretado según el f.j 9, por Sentencia 235/2007, de 7 de noviembre",
  introducedBy := "BOE-A-2015-3439"
}
theorem f_041_920183e61793_ok : f_041_920183e61793.ok = true := by decide +kernel

/-- [refToInactive] CP Artículo 94 cites CP Artículo 88 (status: suppressed) -/
noncomputable def f_042_9e0a0c305a90 : Fault := {
  id := "9e0a0c305a90",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.CP.«a94», "", none⟩,
  words := "de la pena conforme al artículo 88 y, por",
  evidence := Evidence.inactive EsLaw.Laws.CP.«a88» "",
  note := "CP Artículo 94 cites CP Artículo 88 (status: suppressed)",
  introducedBy := "BOE-A-2003-21538"
}
theorem f_042_9e0a0c305a90_ok : f_042_9e0a0c305a90.ok = true := by decide +kernel

/-- [refToInactive] CP Disposición adicional tercera cites CP Artículo 621 (status: repealed) -/
noncomputable def f_043_1c22b40cbd4e : Fault := {
  id := "1c22b40cbd4e",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.CP.«da3», "", none⟩,
  words := "en los artículos 267 y 621 del",
  evidence := Evidence.inactive EsLaw.Laws.CP.«a621» "",
  note := "CP Disposición adicional tercera cites CP Artículo 621 (status: repealed)",
  introducedBy := "BOE-A-1995-25444"
}
theorem f_043_1c22b40cbd4e_ok : f_043_1c22b40cbd4e.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2022-11086) in BOE análisis: en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio -/
noncomputable def f_044_0d9be2bec5cd : Fault := {
  id := "0d9be2bec5cd",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LJCA.«a10», "", none⟩,
  words := "en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LJCA.«a10», "", none⟩ "BOE-A-2022-11086" "en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio",
  note := "Tribunal Constitucional ruling (BOE-A-2022-11086) in BOE análisis: en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio",
  introducedBy := "BOE-A-2023-4513"
}
theorem f_044_0d9be2bec5cd_ok : f_044_0d9be2bec5cd.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2022-11086) in BOE análisis: en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio -/
noncomputable def f_045_d094adc4e0e8 : Fault := {
  id := "d094adc4e0e8",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LJCA.«a11», "", none⟩,
  words := "en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LJCA.«a11», "", none⟩ "BOE-A-2022-11086" "en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio",
  note := "Tribunal Constitucional ruling (BOE-A-2022-11086) in BOE análisis: en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio",
  introducedBy := "BOE-A-2025-76"
}
theorem f_045_d094adc4e0e8_ok : f_045_d094adc4e0e8.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2022-11086) in BOE análisis: en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio -/
noncomputable def f_046_3f9636028bf9 : Fault := {
  id := "3f9636028bf9",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LJCA.«a122quater», "", none⟩,
  words := "en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LJCA.«a122quater», "", none⟩ "BOE-A-2022-11086" "en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio",
  note := "Tribunal Constitucional ruling (BOE-A-2022-11086) in BOE análisis: en la Cuestión 6283/2020, la inconstitucionalidad y nulidad de los arts. 10.8, 11.1 i) y del inciso del 122 quater, en la redacción dada por la disposición final 2 de la Ley 3/2020, de 18 de septiembre, por Sentencia 70/2022, de 2 de junio",
  introducedBy := "BOE-A-2022-11086"
}
theorem f_046_3f9636028bf9_ok : f_046_3f9636028bf9.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2017-8464) in BOE análisis: en el Recurso 1397/2014, la inconstitucionalidad y nulidad de lo indicado del art. 127 quater, en la redacción dada por la disposición final 1.3 de la Ley 20/2013, de 9 de diciembre por Sentencia 79/2017, de 22 de junio -/
noncomputable def f_047_afcfb9255fb0 : Fault := {
  id := "afcfb9255fb0",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LJCA.«a127quater», "", none⟩,
  words := "en el Recurso 1397/2014, la inconstitucionalidad y nulidad de lo indicado del art. 127 quater, en la redacción dada por la disposición final 1.3 de la Ley 20/2013, de 9 de diciembre por Sentencia 79/2017, de 22 de junio",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LJCA.«a127quater», "", none⟩ "BOE-A-2017-8464" "en el Recurso 1397/2014, la inconstitucionalidad y nulidad de lo indicado del art. 127 quater, en la redacción dada por la disposición final 1.3 de la Ley 20/2013, de 9 de diciembre por Sentencia 79/2017, de 22 de junio",
  note := "Tribunal Constitucional ruling (BOE-A-2017-8464) in BOE análisis: en el Recurso 1397/2014, la inconstitucionalidad y nulidad de lo indicado del art. 127 quater, en la redacción dada por la disposición final 1.3 de la Ley 20/2013, de 9 de diciembre por Sentencia 79/2017, de 22 de junio",
  introducedBy := "BOE-A-2022-15818"
}
theorem f_047_afcfb9255fb0_ok : f_047_afcfb9255fb0.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2016-3911) in BOE análisis: en la Cuestión 5344/2013,  la inconstitucionalidad y nulidad del art. 102 bis.2.párrafo 1, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 58/2016, de 17 de marzo -/
noncomputable def f_048_f313ef3dd02b : Fault := {
  id := "f313ef3dd02b",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LJCA.«a102bis», "", none⟩,
  words := "en la Cuestión 5344/2013,  la inconstitucionalidad y nulidad del art. 102 bis.2.párrafo 1, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 58/2016, de 17 de marzo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LJCA.«a102bis», "", none⟩ "BOE-A-2016-3911" "en la Cuestión 5344/2013,  la inconstitucionalidad y nulidad del art. 102 bis.2.párrafo 1, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 58/2016, de 17 de marzo",
  note := "Tribunal Constitucional ruling (BOE-A-2016-3911) in BOE análisis: en la Cuestión 5344/2013,  la inconstitucionalidad y nulidad del art. 102 bis.2.párrafo 1, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 58/2016, de 17 de marzo",
  introducedBy := "BOE-A-2023-25758"
}
theorem f_048_f313ef3dd02b_ok : f_048_f313ef3dd02b.ok = true := by decide +kernel

/-- [refToInactive] LJCA Artículo 10 cites LJCA Artículo 99 (status: suppressed) -/
noncomputable def f_049_4b20bc0904da : Fault := {
  id := "4b20bc0904da",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LJCA.«a10», "", none⟩,
  words := "doctrina previsto en el artículo 99.",
  evidence := Evidence.inactive EsLaw.Laws.LJCA.«a99» "",
  note := "LJCA Artículo 10 cites LJCA Artículo 99 (status: suppressed)",
  introducedBy := "BOE-A-2023-4513"
}
theorem f_049_4b20bc0904da_ok : f_049_4b20bc0904da.ok = true := by decide +kernel

/-- [refToInactive] LJCA Artículo 10 cites LJCA Artículo 101 (status: suppressed) -/
noncomputable def f_050_59d2bd48f6e5 : Fault := {
  id := "59d2bd48f6e5",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LJCA.«a10», "", none⟩,
  words := "de la ley previsto en el artículo 101.",
  evidence := Evidence.inactive EsLaw.Laws.LJCA.«a101» "",
  note := "LJCA Artículo 10 cites LJCA Artículo 101 (status: suppressed)",
  introducedBy := "BOE-A-2023-4513"
}
theorem f_050_59d2bd48f6e5_ok : f_050_59d2bd48f6e5.ok = true := by decide +kernel

/-- [refToInactive] LJCA Artículo 15 cites LJCA Artículo 96 (status: suppressed) -/
noncomputable def f_051_955b6b99f712 : Fault := {
  id := "955b6b99f712",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LJCA.«a15», "", none⟩,
  words := "supuesto previsto en el artículo 96.6 en el que",
  evidence := Evidence.inactive EsLaw.Laws.LJCA.«a96» "",
  note := "LJCA Artículo 15 cites LJCA Artículo 96 (status: suppressed)",
  introducedBy := "BOE-A-1998-16718"
}
theorem f_051_955b6b99f712_ok : f_051_955b6b99f712.ok = true := by decide +kernel

/-- [refToInactive] LJCA Artículo 87 cites LJCA Artículo 10 subdivision '8' (status: annulledTC) -/
noncomputable def f_052_0ea605977ad1 : Fault := {
  id := "0ea605977ad1",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LJCA.«a87», "", none⟩,
  words := "en aplicación del artículo 10.8 y del",
  evidence := Evidence.inactive EsLaw.Laws.LJCA.«a10» "8",
  note := "LJCA Artículo 87 cites LJCA Artículo 10 subdivision '8' (status: annulledTC)",
  introducedBy := "BOE-A-2021-7351"
}
theorem f_052_0ea605977ad1_ok : f_052_0ea605977ad1.ok = true := by decide +kernel

/-- [refToInactive] LJCA Artículo 87 cites LJCA Artículo 11 subdivision '1/i' (status: annulledTC) -/
noncomputable def f_053_b2ae3dbac2ba : Fault := {
  id := "b2ae3dbac2ba",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LJCA.«a87», "", none⟩,
  words := "del artículo 10.8 y del artículo 11.1.i) de esta",
  evidence := Evidence.inactive EsLaw.Laws.LJCA.«a11» "1/i",
  note := "LJCA Artículo 87 cites LJCA Artículo 11 subdivision '1/i' (status: annulledTC)",
  introducedBy := "BOE-A-2021-7351"
}
theorem f_053_b2ae3dbac2ba_ok : f_053_b2ae3dbac2ba.ok = true := by decide +kernel

/-- [refToInactive] LJCA Artículo 87 ter cites LJCA Artículo 10 subdivision '8' (status: annulledTC) -/
noncomputable def f_054_846a96bdf817 : Fault := {
  id := "846a96bdf817",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LJCA.«a87ter», "", none⟩,
  words := "en aplicación del artículo 10.8 y del",
  evidence := Evidence.inactive EsLaw.Laws.LJCA.«a10» "8",
  note := "LJCA Artículo 87 ter cites LJCA Artículo 10 subdivision '8' (status: annulledTC)",
  introducedBy := "BOE-A-2021-7351"
}
theorem f_054_846a96bdf817_ok : f_054_846a96bdf817.ok = true := by decide +kernel

/-- [refToInactive] LJCA Artículo 87 ter cites LJCA Artículo 11 subdivision '1/i' (status: annulledTC) -/
noncomputable def f_055_da7013584fe5 : Fault := {
  id := "da7013584fe5",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LJCA.«a87ter», "", none⟩,
  words := "del artículo 10.8 y del artículo 11.1.i) de esta",
  evidence := Evidence.inactive EsLaw.Laws.LJCA.«a11» "1/i",
  note := "LJCA Artículo 87 ter cites LJCA Artículo 11 subdivision '1/i' (status: annulledTC)",
  introducedBy := "BOE-A-2021-7351"
}
theorem f_055_da7013584fe5_ok : f_055_da7013584fe5.ok = true := by decide +kernel

/-- [refToInactive] LJCA Artículo 110 cites LJCA Artículo 99 (status: suppressed) -/
noncomputable def f_056_f84313b4b1e1 : Fault := {
  id := "f84313b4b1e1",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LJCA.«a110», "", none⟩,
  words := "a que se refiere el artículo 99.",
  evidence := Evidence.inactive EsLaw.Laws.LJCA.«a99» "",
  note := "LJCA Artículo 110 cites LJCA Artículo 99 (status: suppressed)",
  introducedBy := "BOE-A-2013-12888"
}
theorem f_056_f84313b4b1e1_ok : f_056_f84313b4b1e1.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2025-4079) in BOE análisis: en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero -/
noncomputable def f_057_4d7df972dd3d : Fault := {
  id := "4d7df972dd3d",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LEC.«a439», "", none⟩,
  words := "en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LEC.«a439», "", none⟩ "BOE-A-2025-4079" "en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero",
  note := "Tribunal Constitucional ruling (BOE-A-2025-4079) in BOE análisis: en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero",
  introducedBy := "BOE-A-2025-4079"
}
theorem f_057_4d7df972dd3d_ok : f_057_4d7df972dd3d.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2025-4079) in BOE análisis: en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero -/
noncomputable def f_058_895724a571fd : Fault := {
  id := "895724a571fd",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LEC.«a655bis», "", none⟩,
  words := "en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LEC.«a655bis», "", none⟩ "BOE-A-2025-4079" "en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero",
  note := "Tribunal Constitucional ruling (BOE-A-2025-4079) in BOE análisis: en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero",
  introducedBy := "BOE-A-2025-4079"
}
theorem f_058_895724a571fd_ok : f_058_895724a571fd.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2025-4079) in BOE análisis: en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero -/
noncomputable def f_059_925f39007f0e : Fault := {
  id := "925f39007f0e",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LEC.«a685», "", none⟩,
  words := "en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LEC.«a685», "", none⟩ "BOE-A-2025-4079" "en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero",
  note := "Tribunal Constitucional ruling (BOE-A-2025-4079) in BOE análisis: en el Recurso 5514/2023, la inconstitucionalidad y nulidad de los arts. 439.6.c) y 7; 655 bis.1 y 2; y por extensión al inciso indicado del art. 685.2, en la redacción dada por la disposición final 5 de la Ley 12/2023, de 24 de mayo, por Sentencia 26/2025, de 29 de enero",
  introducedBy := "BOE-A-2026-20823"
}
theorem f_059_925f39007f0e_ok : f_059_925f39007f0e.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2020-2942) in BOE análisis: en la Cuestión 2754/2019, la inconstitucionalidad y nulidad del art. 454 bis.1 párrafo 1,  en la redacción dada por el art. 4.9 de la Ley 37/2011, de 10 de octubre, por Sentencia 15/2020, de 28 de enero -/
noncomputable def f_060_ce97d14b190e : Fault := {
  id := "ce97d14b190e",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LEC.«a454bis», "", none⟩,
  words := "en la Cuestión 2754/2019, la inconstitucionalidad y nulidad del art. 454 bis.1 párrafo 1,  en la redacción dada por el art. 4.9 de la Ley 37/2011, de 10 de octubre, por Sentencia 15/2020, de 28 de enero",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LEC.«a454bis», "", none⟩ "BOE-A-2020-2942" "en la Cuestión 2754/2019, la inconstitucionalidad y nulidad del art. 454 bis.1 párrafo 1,  en la redacción dada por el art. 4.9 de la Ley 37/2011, de 10 de octubre, por Sentencia 15/2020, de 28 de enero",
  note := "Tribunal Constitucional ruling (BOE-A-2020-2942) in BOE análisis: en la Cuestión 2754/2019, la inconstitucionalidad y nulidad del art. 454 bis.1 párrafo 1,  en la redacción dada por el art. 4.9 de la Ley 37/2011, de 10 de octubre, por Sentencia 15/2020, de 28 de enero",
  introducedBy := "BOE-A-2023-25758"
}
theorem f_060_ce97d14b190e_ok : f_060_ce97d14b190e.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2019-5727) in BOE análisis: en la Cuestión 4820/2018, la inconstitucionalidad y nulidad de lo indicado de los arts. 35.2 y 34.2, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 34/2019, de 14 de marzo -/
noncomputable def f_061_631c186dc99a : Fault := {
  id := "631c186dc99a",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LEC.«a35», "", none⟩,
  words := "en la Cuestión 4820/2018, la inconstitucionalidad y nulidad de lo indicado de los arts. 35.2 y 34.2, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 34/2019, de 14 de marzo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LEC.«a35», "", none⟩ "BOE-A-2019-5727" "en la Cuestión 4820/2018, la inconstitucionalidad y nulidad de lo indicado de los arts. 35.2 y 34.2, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 34/2019, de 14 de marzo",
  note := "Tribunal Constitucional ruling (BOE-A-2019-5727) in BOE análisis: en la Cuestión 4820/2018, la inconstitucionalidad y nulidad de lo indicado de los arts. 35.2 y 34.2, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 34/2019, de 14 de marzo",
  introducedBy := "BOE-A-2023-25758"
}
theorem f_061_631c186dc99a_ok : f_061_631c186dc99a.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2019-5727) in BOE análisis: en la Cuestión 4820/2018, la inconstitucionalidad y nulidad de lo indicado de los arts. 35.2 y 34.2, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 34/2019, de 14 de marzo -/
noncomputable def f_062_f9f52f8a57f6 : Fault := {
  id := "f9f52f8a57f6",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LEC.«a34», "", none⟩,
  words := "en la Cuestión 4820/2018, la inconstitucionalidad y nulidad de lo indicado de los arts. 35.2 y 34.2, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 34/2019, de 14 de marzo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LEC.«a34», "", none⟩ "BOE-A-2019-5727" "en la Cuestión 4820/2018, la inconstitucionalidad y nulidad de lo indicado de los arts. 35.2 y 34.2, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 34/2019, de 14 de marzo",
  note := "Tribunal Constitucional ruling (BOE-A-2019-5727) in BOE análisis: en la Cuestión 4820/2018, la inconstitucionalidad y nulidad de lo indicado de los arts. 35.2 y 34.2, en la redacción dada por la Ley 13/2009, de 3 de noviembre, por Sentencia 34/2019, de 14 de marzo",
  introducedBy := "BOE-A-2023-25758"
}
theorem f_062_f9f52f8a57f6_ok : f_062_f9f52f8a57f6.ok = true := by decide +kernel

/-- [refToInactive] LEC Artículo 46 cites LOPJ Artículo noventa y ocho (status: suppressed) -/
noncomputable def f_063_fe4f7e362f37 : Fault := {
  id := "fe4f7e362f37",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LEC.«a46», "", none⟩,
  words := "con lo establecido en el artículo 98 de la Ley",
  evidence := Evidence.inactive EsLaw.Laws.LOPJ.«a98» "",
  note := "LEC Artículo 46 cites LOPJ Artículo noventa y ocho (status: suppressed)",
  introducedBy := "BOE-A-2000-323"
}
theorem f_063_fe4f7e362f37_ok : f_063_fe4f7e362f37.ok = true := by decide +kernel

/-- [refToInactive] LEC Artículo 49 bis cites LOPJ Artículo ochenta y siete ter (status: suppressed) -/
noncomputable def f_064_fe64d5d6e93e : Fault := {
  id := "fe64d5d6e93e",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LEC.«a49bis», "", none⟩,
  words := "del apartado 3 del artículo 87 ter de la Ley",
  evidence := Evidence.inactive EsLaw.Laws.LOPJ.«a87ter» "",
  note := "LEC Artículo 49 bis cites LOPJ Artículo ochenta y siete ter (status: suppressed)",
  introducedBy := "BOE-A-2025-76"
}
theorem f_064_fe64d5d6e93e_ok : f_064_fe64d5d6e93e.ok = true := by decide +kernel

/-- [refToInactive] LEC Artículo 488 cites LEC Artículo 467 (status: suppressed) -/
noncomputable def f_065_d2cc8c944949 : Fault := {
  id := "d2cc8c944949",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.LEC.«a488», "", none⟩,
  words := "de lo previsto en el artículo 467 de la",
  evidence := Evidence.inactive EsLaw.Laws.LEC.«a467» "",
  note := "LEC Artículo 488 cites LEC Artículo 467 (status: suppressed)",
  introducedBy := "BOE-A-2000-323"
}
theorem f_065_d2cc8c944949_ok : f_065_d2cc8c944949.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Supremo ruling (BOE-A-2019-13353) in BOE análisis: la nulidad del art.25.4 en la redacción dada por el Real Decreto 1072/2017, de 29 de diciembre, por Sentencia del TS de 10 de julio de 2019 -/
noncomputable def f_066_84bc9392d227 : Fault := {
  id := "84bc9392d227",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.RGRST.«a25», "", none⟩,
  words := "la nulidad del art.25.4 en la redacción dada por el Real Decreto 1072/2017, de 29 de diciembre, por Sentencia del TS de 10 de julio de 2019",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.RGRST.«a25», "", none⟩ "BOE-A-2019-13353" "la nulidad del art.25.4 en la redacción dada por el Real Decreto 1072/2017, de 29 de diciembre, por Sentencia del TS de 10 de julio de 2019",
  note := "Tribunal Supremo ruling (BOE-A-2019-13353) in BOE análisis: la nulidad del art.25.4 en la redacción dada por el Real Decreto 1072/2017, de 29 de diciembre, por Sentencia del TS de 10 de julio de 2019",
  introducedBy := "BOE-A-2019-13353"
}
theorem f_066_84bc9392d227_ok : f_066_84bc9392d227.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Supremo ruling (BOE-A-2019-9899) in BOE análisis: la nulidad del art. 51.2, en la redacción dada por el artículo único.11 del Real Decreto 1073/2017, de 29 de diciembre, por Sentencia del TS de 3 de junio de 2019 -/
noncomputable def f_067_79b22a4efb5d : Fault := {
  id := "79b22a4efb5d",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.RGRVA.«a51», "", none⟩,
  words := "la nulidad del art. 51.2, en la redacción dada por el artículo único.11 del Real Decreto 1073/2017, de 29 de diciembre, por Sentencia del TS de 3 de junio de 2019",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.RGRVA.«a51», "", none⟩ "BOE-A-2019-9899" "la nulidad del art. 51.2, en la redacción dada por el artículo único.11 del Real Decreto 1073/2017, de 29 de diciembre, por Sentencia del TS de 3 de junio de 2019",
  note := "Tribunal Supremo ruling (BOE-A-2019-9899) in BOE análisis: la nulidad del art. 51.2, en la redacción dada por el artículo único.11 del Real Decreto 1073/2017, de 29 de diciembre, por Sentencia del TS de 3 de junio de 2019",
  introducedBy := "BOE-A-2019-9899"
}
theorem f_067_79b22a4efb5d_ok : f_067_79b22a4efb5d.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2016-7298) in BOE análisis: en la Cuestión 6244/2014, inconstitucional y nulo el inciso indicado de la disposición adicional 31, en la redacción dada por la disposición final 49.1 de la Ley 2/2011, de 4 de marzo, en su aplicación a los ejercicios 2004 a 2010, por Sentencia 121/2016, de 23 de junio -/
noncomputable def f_068_d649aaf43673 : Fault := {
  id := "d649aaf43673",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.IRPF.«da31», "", none⟩,
  words := "en la Cuestión 6244/2014, inconstitucional y nulo el inciso indicado de la disposición adicional 31, en la redacción dada por la disposición final 49.1 de la Ley 2/2011, de 4 de marzo, en su aplicación a los ejercicios 2004 a 2010, por Sentencia 121/2016, de 23 de junio",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.IRPF.«da31», "", none⟩ "BOE-A-2016-7298" "en la Cuestión 6244/2014, inconstitucional y nulo el inciso indicado de la disposición adicional 31, en la redacción dada por la disposición final 49.1 de la Ley 2/2011, de 4 de marzo, en su aplicación a los ejercicios 2004 a 2010, por Sentencia 121/2016, de 23 de junio",
  note := "Tribunal Constitucional ruling (BOE-A-2016-7298) in BOE análisis: en la Cuestión 6244/2014, inconstitucional y nulo el inciso indicado de la disposición adicional 31, en la redacción dada por la disposición final 49.1 de la Ley 2/2011, de 4 de marzo, en su aplicación a los ejercicios 2004 a 2010, por Sentencia 121/2016, de 23 de junio",
  introducedBy := "BOE-A-2015-7765"
}
theorem f_068_d649aaf43673_ok : f_068_d649aaf43673.ok = true := by decide +kernel

/-- [duplicateDesignation] IRPF Artículo 32 contains 2 subdivisions with designation '2/1º/a' -/
noncomputable def f_069_ae6d0071d2ab : Fault := {
  id := "ae6d0071d2ab",
  kind := .duplicateDesignation,
  site := ⟨EsLaw.Laws.IRPF.«a32», "", none⟩,
  words := "a) Cuando los rendimientos netos de actividades económicas sean inferiores a 19.747,5 euros, siempre | a) Contribuyentes con rendimientos netos de actividades económicas iguales o inferiores a 14.047,5",
  evidence := Evidence.duplicate EsLaw.Laws.IRPF.«a32» "2/1º/a",
  note := "IRPF Artículo 32 contains 2 subdivisions with designation '2/1º/a'",
  introducedBy := "BOE-A-2022-22128"
}
theorem f_069_ae6d0071d2ab_ok : f_069_ae6d0071d2ab.ok = true := by decide +kernel

/-- [duplicateDesignation] IRPF Artículo 32 contains 2 subdivisions with designation '2/1º/b' -/
noncomputable def f_070_be87f38d05dc : Fault := {
  id := "be87f38d05dc",
  kind := .duplicateDesignation,
  site := ⟨EsLaw.Laws.IRPF.«a32», "", none⟩,
  words := "b) Contribuyentes con rendimientos netos de actividades económicas comprendidos entre 14.047,5 y 19. | b) Cuando se trate de personas con discapacidad que obtengan rendimientos netos derivados del",
  evidence := Evidence.duplicate EsLaw.Laws.IRPF.«a32» "2/1º/b",
  note := "IRPF Artículo 32 contains 2 subdivisions with designation '2/1º/b'",
  introducedBy := "BOE-A-2022-22128"
}
theorem f_070_be87f38d05dc_ok : f_070_be87f38d05dc.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Supremo ruling (BOE-A-2020-11045) in BOE análisis: la nulidad del art. 54 ter, en la redacción dada por el art. 11.1 del Real Decreto 1070/2017, de 29 de diciembre, por Sentencia del TS, de 23 de julio de 2020 -/
noncomputable def f_071_f7555e2438fc : Fault := {
  id := "f7555e2438fc",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.RGAT.«a54ter», "", none⟩,
  words := "la nulidad del art. 54 ter, en la redacción dada por el art. 11.1 del Real Decreto 1070/2017, de 29 de diciembre, por Sentencia del TS, de 23 de julio de 2020",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.RGAT.«a54ter», "", none⟩ "BOE-A-2020-11045" "la nulidad del art. 54 ter, en la redacción dada por el art. 11.1 del Real Decreto 1070/2017, de 29 de diciembre, por Sentencia del TS, de 23 de julio de 2020",
  note := "Tribunal Supremo ruling (BOE-A-2020-11045) in BOE análisis: la nulidad del art. 54 ter, en la redacción dada por el art. 11.1 del Real Decreto 1070/2017, de 29 de diciembre, por Sentencia del TS, de 23 de julio de 2020",
  introducedBy := "BOE-A-2024-1771"
}
theorem f_071_f7555e2438fc_ok : f_071_f7555e2438fc.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Supremo ruling (BOE-A-2019-16422) in BOE análisis: la nulidad del art. 197 bis. 2 del Reglamento, en la redacción dada por el Real Decreto 1070/2017, de 29 de diciembre, por Sentencia del TS de 25 de septiembre de 2019 -/
noncomputable def f_072_7986cf456f4b : Fault := {
  id := "7986cf456f4b",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.RGAT.«a197bis», "", none⟩,
  words := "la nulidad del art. 197 bis. 2 del Reglamento, en la redacción dada por el Real Decreto 1070/2017, de 29 de diciembre, por Sentencia del TS de 25 de septiembre de 2019",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.RGAT.«a197bis», "", none⟩ "BOE-A-2019-16422" "la nulidad del art. 197 bis. 2 del Reglamento, en la redacción dada por el Real Decreto 1070/2017, de 29 de diciembre, por Sentencia del TS de 25 de septiembre de 2019",
  note := "Tribunal Supremo ruling (BOE-A-2019-16422) in BOE análisis: la nulidad del art. 197 bis. 2 del Reglamento, en la redacción dada por el Real Decreto 1070/2017, de 29 de diciembre, por Sentencia del TS de 25 de septiembre de 2019",
  introducedBy := "BOE-A-2019-16422"
}
theorem f_072_7986cf456f4b_ok : f_072_7986cf456f4b.ok = true := by decide +kernel

/-- [refToInactive] RGAT Artículo 104 cites RGAT Artículo 36 (status: suppressed) -/
noncomputable def f_073_a3e2f2656db4 : Fault := {
  id := "a3e2f2656db4",
  kind := .refToInactive,
  site := ⟨EsLaw.Laws.RGAT.«a104», "", none⟩,
  words := "registro regulada en el artículo 36 de este",
  evidence := Evidence.inactive EsLaw.Laws.RGAT.«a36» "",
  note := "RGAT Artículo 104 cites RGAT Artículo 36 (status: suppressed)",
  introducedBy := "BOE-A-2017-15838"
}
theorem f_073_a3e2f2656db4_ok : f_073_a3e2f2656db4.ok = true := by decide +kernel

/-- [punctuation] Unbalanced parentheses in RGAT ANEXO (paragraph 18) -/
noncomputable def f_074_bd11b842f8fa : Fault := {
  id := "bd11b842f8fa",
  kind := .punctuation,
  site := ⟨EsLaw.Laws.RGAT.«an», "", none⟩,
  words := "2.3 Importe total de los rendimientos (o importe total a reembolsar si son valores emitidos al descuento o segregados .........……………………………………..",
  evidence := Evidence.parens (chars! "2.3 Importe total de los rendimientos (o importe total a reembolsar si son valores emitidos al descuento o segregados .........…………………………………….."),
  note := "Unbalanced parentheses in RGAT ANEXO (paragraph 18)",
  introducedBy := "BOE-A-2011-13115"
}
theorem f_074_bd11b842f8fa_ok : f_074_bd11b842f8fa.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Supremo ruling (BOE-A-2011-19782) in BOE análisis: la nulidad del inciso indicado del art. 11.3, por Sentencia del TS de 16 de noviembre de 2011 -/
noncomputable def f_075_056ccfff3fc2 : Fault := {
  id := "056ccfff3fc2",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.RIRPF.«a11», "", none⟩,
  words := "la nulidad del inciso indicado del art. 11.3, por Sentencia del TS de 16 de noviembre de 2011",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.RIRPF.«a11», "", none⟩ "BOE-A-2011-19782" "la nulidad del inciso indicado del art. 11.3, por Sentencia del TS de 16 de noviembre de 2011",
  note := "Tribunal Supremo ruling (BOE-A-2011-19782) in BOE análisis: la nulidad del inciso indicado del art. 11.3, por Sentencia del TS de 16 de noviembre de 2011",
  introducedBy := "BOE-A-2015-7770"
}
theorem f_075_056ccfff3fc2_ok : f_075_056ccfff3fc2.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2024-3277) in BOE análisis: en la Cuestión 2577/2023, la inconstitucionalidad y nulidad de las disposiciones adicional 15 y transitoria 16.3, en la redacción dada por el Real Decreto-ley 3/2016, de 2 de diciembre, por Sentencia 11/2024, de 18 de enero -/
noncomputable def f_076_fd1f00f4a63a : Fault := {
  id := "fd1f00f4a63a",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.IS.«da15», "", none⟩,
  words := "en la Cuestión 2577/2023, la inconstitucionalidad y nulidad de las disposiciones adicional 15 y transitoria 16.3, en la redacción dada por el Real Decreto-ley 3/2016, de 2 de diciembre, por Sentencia 11/2024, de 18 de enero",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.IS.«da15», "", none⟩ "BOE-A-2024-3277" "en la Cuestión 2577/2023, la inconstitucionalidad y nulidad de las disposiciones adicional 15 y transitoria 16.3, en la redacción dada por el Real Decreto-ley 3/2016, de 2 de diciembre, por Sentencia 11/2024, de 18 de enero",
  note := "Tribunal Constitucional ruling (BOE-A-2024-3277) in BOE análisis: en la Cuestión 2577/2023, la inconstitucionalidad y nulidad de las disposiciones adicional 15 y transitoria 16.3, en la redacción dada por el Real Decreto-ley 3/2016, de 2 de diciembre, por Sentencia 11/2024, de 18 de enero",
  introducedBy := "BOE-A-2024-26694"
}
theorem f_076_fd1f00f4a63a_ok : f_076_fd1f00f4a63a.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2024-3277) in BOE análisis: en la Cuestión 2577/2023, la inconstitucionalidad y nulidad de las disposiciones adicional 15 y transitoria 16.3, en la redacción dada por el Real Decreto-ley 3/2016, de 2 de diciembre, por Sentencia 11/2024, de 18 de enero -/
noncomputable def f_077_190e46dce327 : Fault := {
  id := "190e46dce327",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.IS.«dt16», "", none⟩,
  words := "en la Cuestión 2577/2023, la inconstitucionalidad y nulidad de las disposiciones adicional 15 y transitoria 16.3, en la redacción dada por el Real Decreto-ley 3/2016, de 2 de diciembre, por Sentencia 11/2024, de 18 de enero",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.IS.«dt16», "", none⟩ "BOE-A-2024-3277" "en la Cuestión 2577/2023, la inconstitucionalidad y nulidad de las disposiciones adicional 15 y transitoria 16.3, en la redacción dada por el Real Decreto-ley 3/2016, de 2 de diciembre, por Sentencia 11/2024, de 18 de enero",
  note := "Tribunal Constitucional ruling (BOE-A-2024-3277) in BOE análisis: en la Cuestión 2577/2023, la inconstitucionalidad y nulidad de las disposiciones adicional 15 y transitoria 16.3, en la redacción dada por el Real Decreto-ley 3/2016, de 2 de diciembre, por Sentencia 11/2024, de 18 de enero",
  introducedBy := "BOE-A-2024-26694"
}
theorem f_077_190e46dce327_ok : f_077_190e46dce327.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2020-8959) in BOE análisis: en la Cuestión 1021/2019, la inconstitucionalidad y nulidad, de la disposición adicional 14, con los efectos previstos fj 6, en la redacción dada por el Real Decreto-ley 2/2016, de 30 de septiembre, por Sentencia 78/2020, de 1 de julio -/
noncomputable def f_078_67f308abe360 : Fault := {
  id := "67f308abe360",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.IS.«da14», "", none⟩,
  words := "en la Cuestión 1021/2019, la inconstitucionalidad y nulidad, de la disposición adicional 14, con los efectos previstos fj 6, en la redacción dada por el Real Decreto-ley 2/2016, de 30 de septiembre, por Sentencia 78/2020, de 1 de julio",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.IS.«da14», "", none⟩ "BOE-A-2020-8959" "en la Cuestión 1021/2019, la inconstitucionalidad y nulidad, de la disposición adicional 14, con los efectos previstos fj 6, en la redacción dada por el Real Decreto-ley 2/2016, de 30 de septiembre, por Sentencia 78/2020, de 1 de julio",
  note := "Tribunal Constitucional ruling (BOE-A-2020-8959) in BOE análisis: en la Cuestión 1021/2019, la inconstitucionalidad y nulidad, de la disposición adicional 14, con los efectos previstos fj 6, en la redacción dada por el Real Decreto-ley 2/2016, de 30 de septiembre, por Sentencia 78/2020, de 1 de julio",
  introducedBy := "BOE-A-2020-8959"
}
theorem f_078_67f308abe360_ok : f_078_67f308abe360.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2018-8574) in BOE análisis: en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo -/
noncomputable def f_079_8280505a1ec7 : Fault := {
  id := "8280505a1ec7",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LPACAP.«a6», "", none⟩,
  words := "en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LPACAP.«a6», "", none⟩ "BOE-A-2018-8574" "en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo",
  note := "Tribunal Constitucional ruling (BOE-A-2018-8574) in BOE análisis: en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo",
  introducedBy := "BOE-A-2018-8574"
}
theorem f_079_8280505a1ec7_ok : f_079_8280505a1ec7.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2018-8574) in BOE análisis: en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo -/
noncomputable def f_080_0ad367244a18 : Fault := {
  id := "0ad367244a18",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LPACAP.«a129», "", none⟩,
  words := "en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LPACAP.«a129», "", none⟩ "BOE-A-2018-8574" "en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo",
  note := "Tribunal Constitucional ruling (BOE-A-2018-8574) in BOE análisis: en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo",
  introducedBy := "BOE-A-2018-8574"
}
theorem f_080_0ad367244a18_ok : f_080_0ad367244a18.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2018-8574) in BOE análisis: en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo -/
noncomputable def f_081_b49f52a876bc : Fault := {
  id := "b49f52a876bc",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LPACAP.«df1», "", none⟩,
  words := "en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LPACAP.«df1», "", none⟩ "BOE-A-2018-8574" "en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo",
  note := "Tribunal Constitucional ruling (BOE-A-2018-8574) in BOE análisis: en el Recurso 3628/2016, la inconstitucionalidad y nulidad de lo indicado de los arts. 6.4 y 129.4, y de la disposición final 1.2; contrarios al orden constitucional de competencias, los arts. 130, 132 y lo indicado del 129 y 133, según el fj.7.b) o c); y la constitucionalidad, en los términos del fj 11.f) de la disposición adicional 2.párrafo 2, por Sentencia 55/2018, de 24 de mayo",
  introducedBy := "BOE-A-2018-8574"
}
theorem f_081_b49f52a876bc_ok : f_081_b49f52a876bc.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2024-25523) in BOE análisis: en la Cuestión 6694/2023, la inconstitucionalidad, con el alcance señalado en el fj 7, del art. 48.4, por Sentencia 140/2024, de 6 de noviembre -/
noncomputable def f_082_a248e868e85f : Fault := {
  id := "a248e868e85f",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.ET.«a48», "", none⟩,
  words := "en la Cuestión 6694/2023, la inconstitucionalidad, con el alcance señalado en el fj 7, del art. 48.4, por Sentencia 140/2024, de 6 de noviembre",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.ET.«a48», "", none⟩ "BOE-A-2024-25523" "en la Cuestión 6694/2023, la inconstitucionalidad, con el alcance señalado en el fj 7, del art. 48.4, por Sentencia 140/2024, de 6 de noviembre",
  note := "Tribunal Constitucional ruling (BOE-A-2024-25523) in BOE análisis: en la Cuestión 6694/2023, la inconstitucionalidad, con el alcance señalado en el fj 7, del art. 48.4, por Sentencia 140/2024, de 6 de noviembre",
  introducedBy := "BOE-A-2026-24700"
}
theorem f_082_a248e868e85f_ok : f_082_a248e868e85f.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2021-6614) in BOE análisis: en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo -/
noncomputable def f_083_c06c94190e5c : Fault := {
  id := "c06c94190e5c",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LCSP.«a46», "", none⟩,
  words := "en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LCSP.«a46», "", none⟩ "BOE-A-2021-6614" "en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo",
  note := "Tribunal Constitucional ruling (BOE-A-2021-6614) in BOE análisis: en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo",
  introducedBy := "BOE-A-2021-6614"
}
theorem f_083_c06c94190e5c_ok : f_083_c06c94190e5c.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2021-6614) in BOE análisis: en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo -/
noncomputable def f_084_1c833cd9d093 : Fault := {
  id := "1c833cd9d093",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LCSP.«a80», "", none⟩,
  words := "en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LCSP.«a80», "", none⟩ "BOE-A-2021-6614" "en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo",
  note := "Tribunal Constitucional ruling (BOE-A-2021-6614) in BOE análisis: en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo",
  introducedBy := "BOE-A-2022-22128"
}
theorem f_084_1c833cd9d093_ok : f_084_1c833cd9d093.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2021-6614) in BOE análisis: en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo -/
noncomputable def f_085_475b5e99254a : Fault := {
  id := "475b5e99254a",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LCSP.«a347», "", none⟩,
  words := "en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LCSP.«a347», "", none⟩ "BOE-A-2021-6614" "en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo",
  note := "Tribunal Constitucional ruling (BOE-A-2021-6614) in BOE análisis: en el Recurso 4261/2018, la inconstitucionalidad y nulidad de los incisos indicados de los arts. 46.4, 80.2 y 347.3 y no conforme con el orden constitucional de competencias lo indicado, por Sentencia 68/2021, de 18 de marzo",
  introducedBy := "BOE-A-2021-6614"
}
theorem f_085_475b5e99254a_ok : f_085_475b5e99254a.ok = true := by decide +kernel

/-- [heldUnconstitutional] Tribunal Constitucional ruling (BOE-A-2019-9548) in BOE análisis: en el Recurso 1405/2019, la inconstitucionalidad y nulidad de lo indicado de la disposición final 3.2, por Sentencia 76/2019, de 22 de mayo -/
noncomputable def f_086_fd675b8e43a4 : Fault := {
  id := "fd675b8e43a4",
  kind := .heldUnconstitutional,
  site := ⟨EsLaw.Laws.LOPDGDD.«df3», "", none⟩,
  words := "en el Recurso 1405/2019, la inconstitucionalidad y nulidad de lo indicado de la disposición final 3.2, por Sentencia 76/2019, de 22 de mayo",
  evidence := Evidence.annulledByTC ⟨EsLaw.Laws.LOPDGDD.«df3», "", none⟩ "BOE-A-2019-9548" "en el Recurso 1405/2019, la inconstitucionalidad y nulidad de lo indicado de la disposición final 3.2, por Sentencia 76/2019, de 22 de mayo",
  note := "Tribunal Constitucional ruling (BOE-A-2019-9548) in BOE análisis: en el Recurso 1405/2019, la inconstitucionalidad y nulidad de lo indicado de la disposición final 3.2, por Sentencia 76/2019, de 22 de mayo",
  introducedBy := "BOE-A-2019-9548"
}
theorem f_086_fd675b8e43a4_ok : f_086_fd675b8e43a4.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 27 refers to defunct 'Juez municipal' -/
noncomputable def f_087_32c462cc8ac6 : Fault := {
  id := "32c462cc8ac6",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a27», "", none⟩,
  words := "El Juez municipal ante quien se proponga la inhibitoria, oyendo al Fiscal cuando éste no la",
  evidence := Evidence.reading "El Juez municipal ante quien se proponga la inhibitoria, oyendo al Fiscal cuando éste no la" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 27 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_087_32c462cc8ac6_ok : f_087_32c462cc8ac6.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 28 refers to defunct 'Juez municipal' -/
noncomputable def f_088_cceb9faa4f56 : Fault := {
  id := "cceb9faa4f56",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a28», "", none⟩,
  words := "Si el Juez municipal estimare que procede el requerimiento de inhibición, lo mandará practicar",
  evidence := Evidence.reading "Si el Juez municipal estimare que procede el requerimiento de inhibición, lo mandará practicar" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 28 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_088_cceb9faa4f56_ok : f_088_cceb9faa4f56.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 29 refers to defunct 'Juez municipal' -/
noncomputable def f_089_3811ffb6d95e : Fault := {
  id := "3811ffb6d95e",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a29», "", none⟩,
  words := "El Juez municipal requerido de inhibición, oyendo al Fiscal, resolverá en término de segundo",
  evidence := Evidence.reading "El Juez municipal requerido de inhibición, oyendo al Fiscal, resolverá en término de segundo" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 29 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_089_3811ffb6d95e_ok : f_089_3811ffb6d95e.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 32 refers to defunct 'Juez municipal' -/
noncomputable def f_090_5170bd759ad4 : Fault := {
  id := "5170bd759ad4",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a32», "", none⟩,
  words := "Cuando se proponga declinatoria ante un Juez municipal, resolverá éste en término de segundo día, oyendo previamente al Fiscal",
  evidence := Evidence.reading "Cuando se proponga declinatoria ante un Juez municipal, resolverá éste en término de segundo día, oyendo previamente al Fiscal" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 32 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_090_5170bd759ad4_ok : f_090_5170bd759ad4.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 70 refers to defunct 'pesetas' -/
noncomputable def f_091_a2e042b59eb2 : Fault := {
  id := "a2e042b59eb2",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a70», "", none⟩,
  words := "impondrá, además, una multa de 200 a 2.000 pesetas, cuando el recusado fuere Juez de instrucción; de 500 a 2.500, cuando",
  evidence := Evidence.reading "impondrá, además, una multa de 200 a 2.000 pesetas, cuando el recusado fuere Juez de instrucción; de 500 a 2.500, cuando" "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 70 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_091_a2e042b59eb2_ok : f_091_a2e042b59eb2.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 73 refers to defunct 'Juez municipal' -/
noncomputable def f_092_a195255ec1cb : Fault := {
  id := "a195255ec1cb",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a73», "", none⟩,
  words := "expresadas en el artículo 54 y cierta, el Juez municipal se dará por recusado, pasando el conocimiento de la falta a su suplente.",
  evidence := Evidence.reading "expresadas en el artículo 54 y cierta, el Juez municipal se dará por recusado, pasando el conocimiento de la falta a su suplente." "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 73 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_092_a195255ec1cb_ok : f_092_a195255ec1cb.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 74 refers to defunct 'Juez municipal' -/
noncomputable def f_093_50e5fa8794df : Fault := {
  id := "50e5fa8794df",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a74», "", none⟩,
  words := "da recurso alguno contra lo resuelto por el Juez municipal.",
  evidence := Evidence.reading "da recurso alguno contra lo resuelto por el Juez municipal." "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 74 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_093_50e5fa8794df_ok : f_093_50e5fa8794df.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 75 refers to defunct 'Juez municipal' -/
noncomputable def f_094_6a30c7f600a9 : Fault := {
  id := "6a30c7f600a9",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a75», "", none⟩,
  words := "El Juez municipal recusado no podrá intervenir en la sustanciación de la pieza de recusación",
  evidence := Evidence.reading "El Juez municipal recusado no podrá intervenir en la sustanciación de la pieza de recusación" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 75 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_094_6a30c7f600a9_ok : f_094_6a30c7f600a9.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 77 refers to defunct 'Juez municipal' -/
noncomputable def f_095_3d794dfba08c : Fault := {
  id := "3d794dfba08c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a77», "", none⟩,
  words := "cuestión de derecho no fuera necesaria, el Juez municipal suplente resolverá si ha o no lugar a la recusación en auto fundado y en",
  evidence := Evidence.reading "cuestión de derecho no fuera necesaria, el Juez municipal suplente resolverá si ha o no lugar a la recusación en auto fundado y en" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 77 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_095_3d794dfba08c_ok : f_095_3d794dfba08c.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 77 refers to defunct 'pesetas' -/
noncomputable def f_096_57fa2872f6e3 : Fault := {
  id := "57fa2872f6e3",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a77», "", none⟩,
  words := "recusante las costas y una multa de 25 a 100 pesetas con la responsabilidad personal subsidiaria establecida en el artículo 71.",
  evidence := Evidence.reading "recusante las costas y una multa de 25 a 100 pesetas con la responsabilidad personal subsidiaria establecida en el artículo 71." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 77 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_096_57fa2872f6e3_ok : f_096_57fa2872f6e3.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 79 refers to defunct 'Juez municipal' -/
noncomputable def f_097_dd8c3750a22c : Fault := {
  id := "dd8c3750a22c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a79», "", none⟩,
  words := "en el acto de la comparecencia ante el mismo Juez municipal suplente, si éste resolviese en el momento.",
  evidence := Evidence.reading "en el acto de la comparecencia ante el mismo Juez municipal suplente, si éste resolviese en el momento." "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 79 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_097_dd8c3750a22c_ok : f_097_dd8c3750a22c.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 86 refers to defunct 'Juez municipal' -/
noncomputable def f_098_f31f6b13ac20 : Fault := {
  id := "f31f6b13ac20",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a86», "", none⟩,
  words := "que no pudiere ejecutar por sí mismo en el Juez municipal o en uno de los Jueces de instrucción de la respectiva circunscripción.",
  evidence := Evidence.reading "que no pudiere ejecutar por sí mismo en el Juez municipal o en uno de los Jueces de instrucción de la respectiva circunscripción." "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 86 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_098_f31f6b13ac20_ok : f_098_f31f6b13ac20.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 88 refers to defunct 'Juez municipal' -/
noncomputable def f_099_f3566760fdeb : Fault := {
  id := "f3566760fdeb",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a88», "", none⟩,
  words := "y fallará la pieza de recusación el Juez municipal donde sólo hubiere uno.",
  evidence := Evidence.reading "y fallará la pieza de recusación el Juez municipal donde sólo hubiere uno." "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 88 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_099_f3566760fdeb_ok : f_099_f3566760fdeb.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 94 refers to defunct 'Juez municipal' -/
noncomputable def f_100_0e20af789d5d : Fault := {
  id := "0e20af789d5d",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a94», "", none⟩,
  words := "El mismo Juez municipal apreciará la excusa para admitirla o desestimarla. Si la desestimase,",
  evidence := Evidence.reading "El mismo Juez municipal apreciará la excusa para admitirla o desestimarla. Si la desestimase," "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 94 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_100_0e20af789d5d_ok : f_100_0e20af789d5d.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 95 refers to defunct 'Juez municipal' -/
noncomputable def f_101_312dceb6a2d7 : Fault := {
  id := "312dceb6a2d7",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a95», "", none⟩,
  words := "se hará por medio de escrito dirigido al Juez municipal.",
  evidence := Evidence.reading "se hará por medio de escrito dirigido al Juez municipal." "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 95 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_101_312dceb6a2d7_ok : f_101_312dceb6a2d7.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 171 refers to defunct 'pesetas' -/
noncomputable def f_102_c2cf5f345cae : Fault := {
  id := "c2cf5f345cae",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a171», "", none⟩,
  words := "negarse a serlo, bajo la multa de 25 a 100 pesetas.",
  evidence := Evidence.reading "negarse a serlo, bajo la multa de 25 a 100 pesetas." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 171 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_102_c2cf5f345cae_ok : f_102_c2cf5f345cae.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 173 refers to defunct 'pesetas' -/
noncomputable def f_103_935dc3375f0c : Fault := {
  id := "935dc3375f0c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a173», "", none⟩,
  words := "a su domicilio, bajo la multa de 25 a 200 pesetas si deja de entregarla.",
  evidence := Evidence.reading "a su domicilio, bajo la multa de 25 a 200 pesetas si deja de entregarla." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 173 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_103_935dc3375f0c_ok : f_103_935dc3375f0c.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 181 refers to defunct 'pesetas' -/
noncomputable def f_104_0ca956bd9973 : Fault := {
  id := "0ca956bd9973",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a181», "", none⟩,
  words := "de quien dependa, con multa de 50 a 500 pesetas.",
  evidence := Evidence.reading "de quien dependa, con multa de 50 a 500 pesetas." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 181 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_104_0ca956bd9973_ok : f_104_0ca956bd9973.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 215 refers to defunct 'pesetas' -/
noncomputable def f_105_f40bfd821e6c : Fault := {
  id := "f40bfd821e6c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a215», "", none⟩,
  words := "con imposición de multa de 25 a 250 pesetas a quien diere lugar a la recogida, si no lo entregare en el acto o lo",
  evidence := Evidence.reading "con imposición de multa de 25 a 250 pesetas a quien diere lugar a la recogida, si no lo entregare en el acto o lo" "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 215 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_105_f40bfd821e6c_ok : f_105_f40bfd821e6c.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 259 refers to defunct 'pesetas' -/
noncomputable def f_106_72f41a9df3c3 : Fault := {
  id := "72f41a9df3c3",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a259», "", none⟩,
  words := "en que se hallare, bajo la multa de 25 a 250 pesetas.",
  evidence := Evidence.reading "en que se hallare, bajo la multa de 25 a 250 pesetas." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 259 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_106_72f41a9df3c3_ok : f_106_72f41a9df3c3.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 262 refers to defunct 'pesetas' -/
noncomputable def f_107_f8c3ff229617 : Fault := {
  id := "f8c3ff229617",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a262», "", none⟩,
  words := "la multa no podrá ser inferior a 125 pesetas ni superior a 250.",
  evidence := Evidence.reading "la multa no podrá ser inferior a 125 pesetas ni superior a 250." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 262 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_107_f8c3ff229617_ok : f_107_f8c3ff229617.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 289 refers to defunct 'Juez municipal' -/
noncomputable def f_108_341d5186e8e3 : Fault := {
  id := "341d5186e8e3",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a289», "", none⟩,
  words := "fiscal, del Juez de instrucción, del Juez municipal, o de la Autoridad o agente que hubiese prevenido las primeras diligencias",
  evidence := Evidence.reading "fiscal, del Juez de instrucción, del Juez municipal, o de la Autoridad o agente que hubiese prevenido las primeras diligencias" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 289 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_108_341d5186e8e3_ok : f_108_341d5186e8e3.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 295 refers to defunct 'pesetas' -/
noncomputable def f_109_f384f4522ee0 : Fault := {
  id := "f384f4522ee0",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a295», "", none⟩,
  words := "disciplinariamente con multa de 250 a 1.000 pesetas, si la omisión no mereciere la calificación de delito, y al propio tiempo",
  evidence := Evidence.reading "disciplinariamente con multa de 250 a 1.000 pesetas, si la omisión no mereciere la calificación de delito, y al propio tiempo" "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 295 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-2015-10726"
}
theorem f_109_f384f4522ee0_ok : f_109_f384f4522ee0.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 307 refers to defunct 'Juez municipal' -/
noncomputable def f_110_b375d6152dfc : Fault := {
  id := "b375d6152dfc",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a307», "", none⟩,
  words := "En el caso de que el Juez municipal comenzare a instruir las primeras diligencias del sumario, practicadas que",
  evidence := Evidence.reading "En el caso de que el Juez municipal comenzare a instruir las primeras diligencias del sumario, practicadas que" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 307 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_110_b375d6152dfc_ok : f_110_b375d6152dfc.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 317 refers to defunct 'Juez municipal' -/
noncomputable def f_111_39c16df2ae23 : Fault := {
  id := "39c16df2ae23",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a317», "", none⟩,
  words := "El Juez municipal tendrá las mismas facultades que el de instrucción para no comunicar al",
  evidence := Evidence.reading "El Juez municipal tendrá las mismas facultades que el de instrucción para no comunicar al" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 317 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_111_39c16df2ae23_ok : f_111_39c16df2ae23.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 318 refers to defunct 'Juez municipal' -/
noncomputable def f_112_fce0ee50469b : Fault := {
  id := "fce0ee50469b",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a318», "", none⟩,
  words := "de las actuaciones que hubiese practicado el Juez municipal, y recibiendo las averiguaciones y datos que le suministren los",
  evidence := Evidence.reading "de las actuaciones que hubiese practicado el Juez municipal, y recibiendo las averiguaciones y datos que le suministren los" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 318 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_112_fce0ee50469b_ok : f_112_fce0ee50469b.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 322 refers to defunct 'Juez municipal' -/
noncomputable def f_113_dd71eee3eece : Fault := {
  id := "dd71eee3eece",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a322», "", none⟩,
  words := "del Juez de instrucción o del término del Juez municipal que las ordenaren tendrán lugar en la forma que determina el título VIII",
  evidence := Evidence.reading "del Juez de instrucción o del término del Juez municipal que las ordenaren tendrán lugar en la forma que determina el título VIII" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 322 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_113_dd71eee3eece_ok : f_113_dd71eee3eece.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 346 refers to defunct 'pesetas' -/
noncomputable def f_114_551fbc3f0683 : Fault := {
  id := "551fbc3f0683",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a346», "", none⟩,
  words := "eludieren, incurrirán en multa de 125 a 500 pesetas.",
  evidence := Evidence.reading "eludieren, incurrirán en multa de 125 a 500 pesetas." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 346 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_114_551fbc3f0683_ok : f_114_551fbc3f0683.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 412 refers to defunct 'Gobernador civil' -/
noncomputable def f_115_087837646a59 : Fault := {
  id := "087837646a59",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a412», "", none⟩,
  words := "Autónomas y en Ceuta y Melilla, los Gobernadores civiles y los Delegados de Hacienda.",
  evidence := Evidence.reading "Autónomas y en Ceuta y Melilla, los Gobernadores civiles y los Delegados de Hacienda." "Abolished office 'Gobernador civil' (suppressed by Ley 6/1997, LOFAGE)",
  note := "LECrim Artículo 412 refers to defunct 'Gobernador civil'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_115_087837646a59_ok : f_115_087837646a59.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 477 refers to defunct 'Juez municipal' -/
noncomputable def f_116_c718b923f5fc : Fault := {
  id := "c718b923f5fc",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a477», "", none⟩,
  words := "o, en virtud de su delegación, por el Juez municipal. Podrá también delegar, en el caso del artículo 353, en un funcionario de",
  evidence := Evidence.reading "o, en virtud de su delegación, por el Juez municipal. Podrá también delegar, en el caso del artículo 353, en un funcionario de" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 477 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_116_c718b923f5fc_ok : f_116_c718b923f5fc.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 563 refers to defunct 'Juez municipal' -/
noncomputable def f_117_c4dc212fa82f : Fault := {
  id := "c4dc212fa82f",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a563», "", none⟩,
  words := "podrá encomendar la entrada y registro al Juez municipal del territorio en que el edificio o lugar cerrado radiquen, o a cualquier",
  evidence := Evidence.reading "podrá encomendar la entrada y registro al Juez municipal del territorio en que el edificio o lugar cerrado radiquen, o a cualquier" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 563 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_117_c4dc212fa82f_ok : f_117_c4dc212fa82f.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 575 refers to defunct 'pesetas' -/
noncomputable def f_118_19edd9f0a4f4 : Fault := {
  id := "19edd9f0a4f4",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a575», "", none⟩,
  words := "será corregido con multa de 125 a 500 pesetas; y cuando insistiera en su negativa, si el objeto o papel fueren de",
  evidence := Evidence.reading "será corregido con multa de 125 a 500 pesetas; y cuando insistiera en su negativa, si el objeto o papel fueren de" "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 575 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_118_19edd9f0a4f4_ok : f_118_19edd9f0a4f4.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 624 refers to defunct 'Juez municipal' -/
noncomputable def f_119_85b2d1931b5a : Fault := {
  id := "85b2d1931b5a",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a624», "", none⟩,
  words := "al sumario, mandará remitir el proceso al Juez municipal, consultando el auto en que así lo acuerde con el Tribunal superior",
  evidence := Evidence.reading "al sumario, mandará remitir el proceso al Juez municipal, consultando el auto en que así lo acuerde con el Tribunal superior" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 624 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_119_85b2d1931b5a_ok : f_119_85b2d1931b5a.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 625 refers to defunct 'Juez municipal' -/
noncomputable def f_120_093b4c051b7e : Fault := {
  id := "093b4c051b7e",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a625», "", none⟩,
  words := "el término de cinco días comparezcan ante el Juez municipal a quien corresponda su conocimiento.",
  evidence := Evidence.reading "el término de cinco días comparezcan ante el Juez municipal a quien corresponda su conocimiento." "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 625 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_120_093b4c051b7e_ok : f_120_093b4c051b7e.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 639 refers to defunct 'Juez municipal' -/
noncomputable def f_121_0aa45861f738 : Fault := {
  id := "0aa45861f738",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a639», "", none⟩,
  words := "una falta, se mandará remitir la causa al Juez municipal competente para la celebración del juicio que corresponda.",
  evidence := Evidence.reading "una falta, se mandará remitir la causa al Juez municipal competente para la celebración del juicio que corresponda." "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "LECrim Artículo 639 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_121_0aa45861f738_ok : f_121_0aa45861f738.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 684 refers to defunct 'pesetas' -/
noncomputable def f_122_14e2e4db6dc2 : Fault := {
  id := "14e2e4db6dc2",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a684», "", none⟩,
  words := "en el acto con multa de 5.000 a 25.000 pesetas las infracciones que no constituyan delito, o que no tengan señalada en la",
  evidence := Evidence.reading "en el acto con multa de 5.000 a 25.000 pesetas las infracciones que no constituyan delito, o que no tengan señalada en la" "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 684 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_122_14e2e4db6dc2_ok : f_122_14e2e4db6dc2.ok = true := by decide +kernel

/-- [staleName] LECrim Artículo 875 refers to defunct 'pesetas' -/
noncomputable def f_123_06d954380b9d : Fault := {
  id := "06d954380b9d",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LECrim.«a875», "", none⟩,
  words := "que acredite haber depositado 12.000 pesetas en el establecimiento público destinado al efecto, debiendo consignarse",
  evidence := Evidence.reading "que acredite haber depositado 12.000 pesetas en el establecimiento público destinado al efecto, debiendo consignarse" "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "LECrim Artículo 875 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1882-6036"
}
theorem f_123_06d954380b9d_ok : f_123_06d954380b9d.ok = true := by decide +kernel

/-- [staleName] CC Art 616 refers to defunct 'pesetas' -/
noncomputable def f_124_26a570a34505 : Fault := {
  id := "26a570a34505",
  kind := .staleName,
  site := ⟨EsLaw.Laws.CC.«a616», "", none⟩,
  words := "el valor del hallazgo excediese de 2.000 pesetas, el premio se reducirá a la vigésima parte en cuanto al exceso.",
  evidence := Evidence.reading "el valor del hallazgo excediese de 2.000 pesetas, el premio se reducirá a la vigésima parte en cuanto al exceso." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "CC Art 616 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1889-4763"
}
theorem f_124_26a570a34505_ok : f_124_26a570a34505.ok = true := by decide +kernel

/-- [staleName] CC Art 747 refers to defunct 'Gobernador civil' -/
noncomputable def f_125_3079abd28394 : Fault := {
  id := "3079abd28394",
  kind := .staleName,
  site := ⟨EsLaw.Laws.CC.«a747», "", none⟩,
  words := "de la Iglesia, y la otra mitad al Gobernador civil correspondiente para los establecimientos benéficos del domicilio del",
  evidence := Evidence.reading "de la Iglesia, y la otra mitad al Gobernador civil correspondiente para los establecimientos benéficos del domicilio del" "Abolished office 'Gobernador civil' (suppressed by Ley 6/1997, LOFAGE)",
  note := "CC Art 747 refers to defunct 'Gobernador civil'",
  introducedBy := "BOE-A-1889-4763"
}
theorem f_125_3079abd28394_ok : f_125_3079abd28394.ok = true := by decide +kernel

/-- [staleName] CC Art 749 refers to defunct 'Juez municipal' -/
noncomputable def f_126_17845faeaaa3 : Fault := {
  id := "17845faeaaa3",
  kind := .staleName,
  site := ⟨EsLaw.Laws.CC.«a749», "", none⟩,
  words := "los hubiere, por el Párroco, el Alcalde y el Juez municipal, los cuales resolverán, por mayoría de votos, las dudas que ocurran.",
  evidence := Evidence.reading "los hubiere, por el Párroco, el Alcalde y el Juez municipal, los cuales resolverán, por mayoría de votos, las dudas que ocurran." "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "CC Art 749 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1889-4763"
}
theorem f_126_17845faeaaa3_ok : f_126_17845faeaaa3.ok = true := by decide +kernel

/-- [staleName] CC Art 788 refers to defunct 'Gobernador civil' -/
noncomputable def f_127_311dd83a2d0c : Fault := {
  id := "311dd83a2d0c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.CC.«a788», "", none⟩,
  words := "del capital se hará interviniendo el Gobernador civil de la provincia y con audiencia del Ministerio Público.",
  evidence := Evidence.reading "del capital se hará interviniendo el Gobernador civil de la provincia y con audiencia del Ministerio Público." "Abolished office 'Gobernador civil' (suppressed by Ley 6/1997, LOFAGE)",
  note := "CC Art 788 refers to defunct 'Gobernador civil'",
  introducedBy := "BOE-A-1889-4763"
}
theorem f_127_311dd83a2d0c_ok : f_127_311dd83a2d0c.ok = true := by decide +kernel

/-- [staleName] CC Art 960 refers to defunct 'Juez municipal' -/
noncomputable def f_128_b123a70b5a70 : Fault := {
  id := "b123a70b5a70",
  kind := .staleName,
  site := ⟨EsLaw.Laws.CC.«a960», "", none⟩,
  words := "el precedente artículo podrán pedir al Juez municipal o al de primera instancia, donde lo hubiere, que dicte las providencias",
  evidence := Evidence.reading "el precedente artículo podrán pedir al Juez municipal o al de primera instancia, donde lo hubiere, que dicte las providencias" "Abolished judicial office 'Juez municipal' (suppressed by RDL 1/1977 and LOPJ 1985)",
  note := "CC Art 960 refers to defunct 'Juez municipal'",
  introducedBy := "BOE-A-1889-4763"
}
theorem f_128_b123a70b5a70_ok : f_128_b123a70b5a70.ok = true := by decide +kernel

/-- [staleName] CC Art 1280 refers to defunct 'pesetas' -/
noncomputable def f_129_8d7acbc75d54 : Fault := {
  id := "8d7acbc75d54",
  kind := .staleName,
  site := ⟨EsLaw.Laws.CC.«a1280», "", none⟩,
  words := "o de los dos contratantes exceda de 1.500 pesetas.",
  evidence := Evidence.reading "o de los dos contratantes exceda de 1.500 pesetas." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "CC Art 1280 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1981-11198"
}
theorem f_129_8d7acbc75d54_ok : f_129_8d7acbc75d54.ok = true := by decide +kernel

/-- [staleName] LOPJ Artículo sesenta y uno bis refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_130_864b086c0580 : Fault := {
  id := "864b086c0580",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LOPJ.«a61bis», "", none⟩,
  words := "del Poder Judicial e informe favorable del Ministerio de Hacienda y Administraciones Públicas, determinará la composición y plantilla del Gabinete Técnico.",
  evidence := Evidence.reading "del Poder Judicial e informe favorable del Ministerio de Hacienda y Administraciones Públicas, determinará la composición y plantilla del Gabinete Técnico." "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LOPJ Artículo sesenta y uno bis refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-8167"
}
theorem f_130_864b086c0580_ok : f_130_864b086c0580.ok = true := by decide +kernel

/-- [staleName] ISD Artículo 22 refers to defunct 'pesetas' -/
noncomputable def f_131_ca5a62ab51e5 : Fault := {
  id := "ca5a62ab51e5",
  kind := .staleName,
  site := ⟨EsLaw.Laws.ISD.«a22», "", none⟩,
  words := "preexistente exceda de 669.000.000 de pesetas, sin perjuicio de la devolución que proceda una vez que aquéllos fuesen",
  evidence := Evidence.reading "preexistente exceda de 669.000.000 de pesetas, sin perjuicio de la devolución que proceda una vez que aquéllos fuesen" "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "ISD Artículo 22 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-2001-8543"
}
theorem f_131_ca5a62ab51e5_ok : f_131_ca5a62ab51e5.ok = true := by decide +kernel

/-- [staleName] IP Artículo 13 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_132_8e569a06e7f0 : Fault := {
  id := "8e569a06e7f0",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IP.«a13», "", none⟩,
  words := "A estos efectos, por el Ministerio de Economía y Hacienda se publicará anualmente la relación de valores que se negocien en Bolsa,",
  evidence := Evidence.reading "A estos efectos, por el Ministerio de Economía y Hacienda se publicará anualmente la relación de valores que se negocien en Bolsa," "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "IP Artículo 13 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-1991-14392"
}
theorem f_132_8e569a06e7f0_ok : f_132_8e569a06e7f0.ok = true := by decide +kernel

/-- [staleName] IP Artículo 15 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_133_21310ee64063 : Fault := {
  id := "21310ee64063",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IP.«a15», "", none⟩,
  words := "A estos efectos, por el Ministerio de Economía y Hacienda se publicará anualmente la relación de los valores que se negocien en",
  evidence := Evidence.reading "A estos efectos, por el Ministerio de Economía y Hacienda se publicará anualmente la relación de los valores que se negocien en" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "IP Artículo 15 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-1998-30155"
}
theorem f_133_21310ee64063_ok : f_133_21310ee64063.ok = true := by decide +kernel

/-- [staleName] IP Artículo 18 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_134_73859bb9f027 : Fault := {
  id := "73859bb9f027",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IP.«a18», "", none⟩,
  words := "ación de vehículos usados aprobadas por el Ministerio de Economía y Hacienda, a efectos del Impuesto sobre Transmisiones Patrimoniales y Actos",
  evidence := Evidence.reading "ación de vehículos usados aprobadas por el Ministerio de Economía y Hacienda, a efectos del Impuesto sobre Transmisiones Patrimoniales y Actos" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "IP Artículo 18 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-1991-14392"
}
theorem f_134_73859bb9f027_ok : f_134_73859bb9f027.ok = true := by decide +kernel

/-- [staleName] IP Artículo 31 refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_135_e1a9659c8b42 : Fault := {
  id := "e1a9659c8b42",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IP.«a31», "", none⟩,
  words := "Impuesto sobre Sociedades aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "IP Artículo 31 refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2006-20764"
}
theorem f_135_e1a9659c8b42_ok : f_135_e1a9659c8b42.ok = true := by decide +kernel

/-- [staleName] IP Artículo 36 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_136_7d506583b9f6 : Fault := {
  id := "7d506583b9f6",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IP.«a36», "", none⟩,
  words := "plazos que se determinen por el titular del Ministerio de Economía y Hacienda.",
  evidence := Evidence.reading "plazos que se determinen por el titular del Ministerio de Economía y Hacienda." "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "IP Artículo 36 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2020-17339"
}
theorem f_136_7d506583b9f6_ok : f_136_7d506583b9f6.ok = true := by decide +kernel

/-- [staleName] IVA Artículo 75 refers to defunct 'Real Decreto Legislativo 3/2011' -/
noncomputable def f_137_57212c771504 : Fault := {
  id := "57212c771504",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IVA.«a75», "", none⟩,
  words := "del Sector Público, aprobado por el Real Decreto Legislativo 3/2011, de 14 de noviembre.",
  evidence := Evidence.reading "del Sector Público, aprobado por el Real Decreto Legislativo 3/2011, de 14 de noviembre." "Repealed statute 'Real Decreto Legislativo 3/2011' (TRLCSP, repealed by Ley 9/2017, LCSP)",
  note := "IVA Artículo 75 refers to defunct 'Real Decreto Legislativo 3/2011'",
  introducedBy := "BOE-A-2021-6872"
}
theorem f_137_57212c771504_ok : f_137_57212c771504.ok = true := by decide +kernel

/-- [staleName] IVA Artículo 79 refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_138_11c01dcd5bd6 : Fault := {
  id := "11c01dcd5bd6",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IVA.«a79», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "IVA Artículo 79 refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2022-5809"
}
theorem f_138_11c01dcd5bd6_ok : f_138_11c01dcd5bd6.ok = true := by decide +kernel

/-- [staleName] IVA Artículo 80 refers to defunct 'Ley 22/2003' -/
noncomputable def f_139_003f0873cbc9 : Fault := {
  id := "003f0873cbc9",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IVA.«a80», "", none⟩,
  words := "5.º del apartado 1 del artículo 21 de la Ley 22/2003, de 9 de julio, Concursal.",
  evidence := Evidence.reading "5.º del apartado 1 del artículo 21 de la Ley 22/2003, de 9 de julio, Concursal." "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "IVA Artículo 80 refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2022-22128"
}
theorem f_139_003f0873cbc9_ok : f_139_003f0873cbc9.ok = true := by decide +kernel

/-- [staleName] IVA Artículo 108 refers to defunct 'pesetas' -/
noncomputable def f_140_9e2acb387ac2 : Fault := {
  id := "9e2acb387ac2",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IVA.«a108», "", none⟩,
  words := "de adquisición sea inferior a quinientas mil pesetas.",
  evidence := Evidence.reading "de adquisición sea inferior a quinientas mil pesetas." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "IVA Artículo 108 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1992-28740"
}
theorem f_140_9e2acb387ac2_ok : f_140_9e2acb387ac2.ok = true := by decide +kernel

/-- [staleName] IIEE Artículo 30 refers to defunct 'pesetas' -/
noncomputable def f_141_bc75494efc7b : Fault := {
  id := "bc75494efc7b",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IIEE.«a30», "", none⟩,
  words := "Epígrafe 1. Vinos tranquilos. 0 pesetas por hectolitro.",
  evidence := Evidence.reading "Epígrafe 1. Vinos tranquilos. 0 pesetas por hectolitro." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "IIEE Artículo 30 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-1992-28741"
}
theorem f_141_bc75494efc7b_ok : f_141_bc75494efc7b.ok = true := by decide +kernel

/-- [staleName] ITPAJD Artículo 14 refers to defunct 'pesetas' -/
noncomputable def f_142_23ce263399c1 : Fault := {
  id := "23ce263399c1",
  kind := .staleName,
  site := ⟨EsLaw.Laws.ITPAJD.«a14», "", none⟩,
  words := "en más del 20 por 100 y en 2.000.000 de pesetas a la de la pensión, la liquidación a cargo del cesionario de los bienes se",
  evidence := Evidence.reading "en más del 20 por 100 y en 2.000.000 de pesetas a la de la pensión, la liquidación a cargo del cesionario de los bienes se" "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "ITPAJD Artículo 14 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-2000-15261"
}
theorem f_142_23ce263399c1_ok : f_142_23ce263399c1.ok = true := by decide +kernel

/-- [staleName] ITPAJD Artículo 21 refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_143_da0003e46997 : Fault := {
  id := "da0003e46997",
  kind := .staleName,
  site := ⟨EsLaw.Laws.ITPAJD.«a21», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "ITPAJD Artículo 21 refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2008-20802"
}
theorem f_143_da0003e46997_ok : f_143_da0003e46997.ok = true := by decide +kernel

/-- [staleName] ITPAJD Artículo 37 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_144_95442098190a : Fault := {
  id := "95442098190a",
  kind := .staleName,
  site := ⟨EsLaw.Laws.ITPAJD.«a37», "", none⟩,
  words := "3. El Ministerio de Economía y Hacienda podrá autorizar el pago en metálico, en sustitución del empleo de efectos",
  evidence := Evidence.reading "3. El Ministerio de Economía y Hacienda podrá autorizar el pago en metálico, en sustitución del empleo de efectos" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "ITPAJD Artículo 37 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2001-8543"
}
theorem f_144_95442098190a_ok : f_144_95442098190a.ok = true := by decide +kernel

/-- [staleName] ITPAJD Artículo 37 refers to defunct 'pesetas' -/
noncomputable def f_145_831200461b2f : Fault := {
  id := "831200461b2f",
  kind := .staleName,
  site := ⟨EsLaw.Laws.ITPAJD.«a37», "", none⟩,
  words := "al vencimiento, tributarán al tipo de tres pesetas por cada mil o fracción, que se liquidará en metálico.",
  evidence := Evidence.reading "al vencimiento, tributarán al tipo de tres pesetas por cada mil o fracción, que se liquidará en metálico." "Obsolete currency 'pesetas' (replaced by the euro in 2002)",
  note := "ITPAJD Artículo 37 refers to defunct 'pesetas'",
  introducedBy := "BOE-A-2001-8543"
}
theorem f_145_831200461b2f_ok : f_145_831200461b2f.ok = true := by decide +kernel

/-- [staleName] ITPAJD Artículo 45 refers to defunct 'Ley 22/2003' -/
noncomputable def f_146_3c0d37849ce7 : Fault := {
  id := "3c0d37849ce7",
  kind := .staleName,
  site := ⟨EsLaw.Laws.ITPAJD.«a45», "", none⟩,
  words := "extrajudiciales de pago establecidos en la Ley 22/2003, de 9 de julio, Concursal, siempre que, en todos los casos, el sujeto",
  evidence := Evidence.reading "extrajudiciales de pago establecidos en la Ley 22/2003, de 9 de julio, Concursal, siempre que, en todos los casos, el sujeto" "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "ITPAJD Artículo 45 refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2026-24702"
}
theorem f_146_3c0d37849ce7_ok : f_146_3c0d37849ce7.ok = true := by decide +kernel

/-- [staleName] ITPAJD Artículo 45 refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_147_798881ff04e9 : Fault := {
  id := "798881ff04e9",
  kind := .staleName,
  site := ⟨EsLaw.Laws.ITPAJD.«a45», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo, salvo que, con carácter excepcional, medie la autorización",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo, salvo que, con carácter excepcional, medie la autorización" "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "ITPAJD Artículo 45 refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2026-24702"
}
theorem f_147_798881ff04e9_ok : f_147_798881ff04e9.ok = true := by decide +kernel

/-- [staleName] ITPAJD Artículo 54 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_148_90c98544da0b : Fault := {
  id := "90c98544da0b",
  kind := .staleName,
  site := ⟨EsLaw.Laws.ITPAJD.«a54», "", none⟩,
  words := "a actos y contratos para los cuales el Ministerio de Economía y Hacienda acuerde el empleo obligatorio de efectos timbrados como forma de exacción",
  evidence := Evidence.reading "a actos y contratos para los cuales el Ministerio de Economía y Hacienda acuerde el empleo obligatorio de efectos timbrados como forma de exacción" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "ITPAJD Artículo 54 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2008-20802"
}
theorem f_148_90c98544da0b_ok : f_148_90c98544da0b.ok = true := by decide +kernel

/-- [staleName] CP Artículo 523 refers to defunct 'Ministerio de Justicia e Interior' -/
noncomputable def f_149_da5917f8c8c1 : Fault := {
  id := "da5917f8c8c1",
  kind := .staleName,
  site := ⟨EsLaw.Laws.CP.«a523», "", none⟩,
  words := "en el correspondiente registro público del Ministerio de Justicia e Interior, será castigado con la pena de prisión de seis meses a seis años, si el",
  evidence := Evidence.reading "en el correspondiente registro público del Ministerio de Justicia e Interior, será castigado con la pena de prisión de seis meses a seis años, si el" "Defunct ministry 'Ministerio de Justicia e Interior' (existed only 1994–1996; split by RD 758/1996)",
  note := "CP Artículo 523 refers to defunct 'Ministerio de Justicia e Interior'",
  introducedBy := "BOE-A-1995-25444"
}
theorem f_149_da5917f8c8c1_ok : f_149_da5917f8c8c1.ok = true := by decide +kernel

/-- [staleName] LJCA Disposición adicional cuarta refers to defunct 'Comisión Nacional de la Competencia' -/
noncomputable def f_150_14ad590ada1b : Fault := {
  id := "14ad590ada1b",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LJCA.«da4», "", none⟩,
  words := "y actos del Presidente y del Consejo de la Comisión Nacional de la Competencia, directamente, en única instancia, ante la Sala de lo",
  evidence := Evidence.reading "y actos del Presidente y del Consejo de la Comisión Nacional de la Competencia, directamente, en única instancia, ante la Sala de lo" "Defunct body 'Comisión Nacional de la Competencia' (merged into CNMC by Ley 3/2013)",
  note := "LJCA Disposición adicional cuarta refers to defunct 'Comisión Nacional de la Competencia'",
  introducedBy := "BOE-A-2023-25758"
}
theorem f_150_14ad590ada1b_ok : f_150_14ad590ada1b.ok = true := by decide +kernel

/-- [staleName] LEC Artículo 52 refers to defunct 'Dirección General de los Registros y del Notariado' -/
noncomputable def f_151_64f01558818d : Fault := {
  id := "64f01558818d",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LEC.«a52», "", none⟩,
  words := "contra las resoluciones y actos que dicte la Dirección General de los Registros y del Notariado en materia de Registro Civil, a excepción de las solicitudes de",
  evidence := Evidence.reading "contra las resoluciones y actos que dicte la Dirección General de los Registros y del Notariado en materia de Registro Civil, a excepción de las solicitudes de" "Defunct organ name 'Dirección General de los Registros y del Notariado' (renamed Dirección General de Seguridad Jurídica y Fe Pública by RD 139/2020)",
  note := "LEC Artículo 52 refers to defunct 'Dirección General de los Registros y del Notariado'",
  introducedBy := "BOE-A-2022-12578"
}
theorem f_151_64f01558818d_ok : f_151_64f01558818d.ok = true := by decide +kernel

/-- [staleName] LEC Artículo 212 refers to defunct 'Comisión Nacional de la Competencia' -/
noncomputable def f_152_ce44904dfe06 : Fault := {
  id := "ce44904dfe06",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LEC.«a212», "", none⟩,
  words := "de la Administración de Justicia a la Comisión Nacional de la Competencia.",
  evidence := Evidence.reading "de la Administración de Justicia a la Comisión Nacional de la Competencia." "Defunct body 'Comisión Nacional de la Competencia' (merged into CNMC by Ley 3/2013)",
  note := "LEC Artículo 212 refers to defunct 'Comisión Nacional de la Competencia'",
  introducedBy := "BOE-A-2023-25758"
}
theorem f_152_ce44904dfe06_ok : f_152_ce44904dfe06.ok = true := by decide +kernel

/-- [staleName] LEC Artículo 404 refers to defunct 'Comisión Nacional de la Competencia' -/
noncomputable def f_153_81dfda1083f1 : Fault := {
  id := "81dfda1083f1",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LEC.«a404», "", none⟩,
  words := "de Justicia dará traslado a la Comisión Nacional de la Competencia de la resolución admitiendo la demanda en el plazo previsto en el párrafo",
  evidence := Evidence.reading "de Justicia dará traslado a la Comisión Nacional de la Competencia de la resolución admitiendo la demanda en el plazo previsto en el párrafo" "Defunct body 'Comisión Nacional de la Competencia' (merged into CNMC by Ley 3/2013)",
  note := "LEC Artículo 404 refers to defunct 'Comisión Nacional de la Competencia'",
  introducedBy := "BOE-A-2015-8167"
}
theorem f_153_81dfda1083f1_ok : f_153_81dfda1083f1.ok = true := by decide +kernel

/-- [staleName] LEC Artículo 434 refers to defunct 'Comisión Nacional de la Competencia' -/
noncomputable def f_154_a25897b55ec4 : Fault := {
  id := "a25897b55ec4",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LEC.«a434», "", none⟩,
  words := "administrativo ante la Comisión Europea, la Comisión Nacional de la Competencia o los órganos competentes de las Comunidades Autónomas y resulte necesario",
  evidence := Evidence.reading "administrativo ante la Comisión Europea, la Comisión Nacional de la Competencia o los órganos competentes de las Comunidades Autónomas y resulte necesario" "Defunct body 'Comisión Nacional de la Competencia' (merged into CNMC by Ley 3/2013)",
  note := "LEC Artículo 434 refers to defunct 'Comisión Nacional de la Competencia'",
  introducedBy := "BOE-A-2007-12946"
}
theorem f_154_a25897b55ec4_ok : f_154_a25897b55ec4.ok = true := by decide +kernel

/-- [staleName] LEC Artículo 461 refers to defunct 'Comisión Nacional de la Competencia' -/
noncomputable def f_155_1fbb7eb5ab19 : Fault := {
  id := "1fbb7eb5ab19",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LEC.«a461», "", none⟩,
  words := "de Justicia dará traslado a la Comisión Nacional de la Competencia del escrito de interposición del recurso de apelación.",
  evidence := Evidence.reading "de Justicia dará traslado a la Comisión Nacional de la Competencia del escrito de interposición del recurso de apelación." "Defunct body 'Comisión Nacional de la Competencia' (merged into CNMC by Ley 3/2013)",
  note := "LEC Artículo 461 refers to defunct 'Comisión Nacional de la Competencia'",
  introducedBy := "BOE-A-2023-25758"
}
theorem f_155_1fbb7eb5ab19_ok : f_155_1fbb7eb5ab19.ok = true := by decide +kernel

/-- [staleName] LEC Artículo 465 refers to defunct 'Comisión Nacional de la Competencia' -/
noncomputable def f_156_a4ed9675b590 : Fault := {
  id := "a4ed9675b590",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LEC.«a465», "", none⟩,
  words := "administrativo ante la Comisión Europea, la Comisión Nacional de la Competencia o los órganos competentes de las Comunidades Autónomas y resulte necesario",
  evidence := Evidence.reading "administrativo ante la Comisión Europea, la Comisión Nacional de la Competencia o los órganos competentes de las Comunidades Autónomas y resulte necesario" "Defunct body 'Comisión Nacional de la Competencia' (merged into CNMC by Ley 3/2013)",
  note := "LEC Artículo 465 refers to defunct 'Comisión Nacional de la Competencia'",
  introducedBy := "BOE-A-2023-25758"
}
theorem f_156_a4ed9675b590_ok : f_156_a4ed9675b590.ok = true := by decide +kernel

/-- [staleName] LEC Artículo 781 bis refers to defunct 'Dirección General de los Registros y del Notariado' -/
noncomputable def f_157_3a4fe4ce32ac : Fault := {
  id := "3a4fe4ce32ac",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LEC.«a781bis», "", none⟩,
  words := "1. La oposición a las resoluciones de la Dirección General de los Registros y del Notariado en materia de Registro Civil, a excepción de las dictadas en materia de",
  evidence := Evidence.reading "1. La oposición a las resoluciones de la Dirección General de los Registros y del Notariado en materia de Registro Civil, a excepción de las dictadas en materia de" "Defunct organ name 'Dirección General de los Registros y del Notariado' (renamed Dirección General de Seguridad Jurídica y Fe Pública by RD 139/2020)",
  note := "LEC Artículo 781 bis refers to defunct 'Dirección General de los Registros y del Notariado'",
  introducedBy := "BOE-A-2023-25758"
}
theorem f_157_3a4fe4ce32ac_ok : f_157_3a4fe4ce32ac.ok = true := by decide +kernel

/-- [staleName] LGT Artículo 5 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_158_adb372900c2c : Fault := {
  id := "adb372900c2c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LGT.«a5», "", none⟩,
  words := "en vía administrativa corresponde al Ministerio de Economía y Hacienda, en tanto no haya sido expresamente encomendada por Ley a otro órgano o",
  evidence := Evidence.reading "en vía administrativa corresponde al Ministerio de Economía y Hacienda, en tanto no haya sido expresamente encomendada por Ley a otro órgano o" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "LGT Artículo 5 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2015-10143"
}
theorem f_158_adb372900c2c_ok : f_158_adb372900c2c.ok = true := by decide +kernel

/-- [staleName] LGT Artículo 77 refers to defunct 'Ley 22/2003' -/
noncomputable def f_159_d5408746b519 : Fault := {
  id := "d5408746b519",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LGT.«a77», "", none⟩,
  words := "quedarán sometidos a lo establecido en la Ley 22/2003, de 9 de julio, Concursal.",
  evidence := Evidence.reading "quedarán sometidos a lo establecido en la Ley 22/2003, de 9 de julio, Concursal." "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "LGT Artículo 77 refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2011-15938"
}
theorem f_159_d5408746b519_ok : f_159_d5408746b519.ok = true := by decide +kernel

/-- [staleName] LGT Artículo 94 refers to defunct 'Ley Orgánica 15/1999' -/
noncomputable def f_160_3d7eb717949a : Fault := {
  id := "3d7eb717949a",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LGT.«a94», "", none⟩,
  words := "en el apartado 1 del artículo 21 de la Ley Orgánica 15/1999, de 13 de diciembre, de Protección de Datos de Carácter Personal.",
  evidence := Evidence.reading "en el apartado 1 del artículo 21 de la Ley Orgánica 15/1999, de 13 de diciembre, de Protección de Datos de Carácter Personal." "Repealed pillar statute 'Ley Orgánica 15/1999' (LOPD, repealed by LO 3/2018, LOPDGDD)",
  note := "LGT Artículo 94 refers to defunct 'Ley Orgánica 15/1999'",
  introducedBy := "BOE-A-2003-23186"
}
theorem f_160_3d7eb717949a_ok : f_160_3d7eb717949a.ok = true := by decide +kernel

/-- [staleName] LGT Artículo 164 refers to defunct 'Ley 22/2003' -/
noncomputable def f_161_74959add6f15 : Fault := {
  id := "74959add6f15",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LGT.«a164», "", none⟩,
  words := "de acreedores se aplicará lo dispuesto en la Ley 22/2003, de 9 de julio, Concursal y, en su caso, en la Ley 47/2003, de 26 de",
  evidence := Evidence.reading "de acreedores se aplicará lo dispuesto en la Ley 22/2003, de 9 de julio, Concursal y, en su caso, en la Ley 47/2003, de 26 de" "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "LGT Artículo 164 refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2011-15938"
}
theorem f_161_74959add6f15_ok : f_161_74959add6f15.ok = true := by decide +kernel

/-- [staleName] LGT Artículo 229 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_162_489bdeb9da8f : Fault := {
  id := "489bdeb9da8f",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LGT.«a229», "", none⟩,
  words := "dictados por los órganos centrales del Ministerio de Economía y Hacienda u otros departamentos ministeriales, de la Agencia Estatal de",
  evidence := Evidence.reading "dictados por los órganos centrales del Ministerio de Economía y Hacienda u otros departamentos ministeriales, de la Agencia Estatal de" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "LGT Artículo 229 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2015-10143"
}
theorem f_162_489bdeb9da8f_ok : f_162_489bdeb9da8f.ok = true := by decide +kernel

/-- [staleName] LGT Artículo 229 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_163_bb4a03665444 : Fault := {
  id := "bb4a03665444",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LGT.«a229», "", none⟩,
  words := "de criterio, a los Directores Generales del Ministerio de Hacienda y Administraciones Públicas, a los Directores de Departamento de la Agencia Estatal de Administración",
  evidence := Evidence.reading "de criterio, a los Directores Generales del Ministerio de Hacienda y Administraciones Públicas, a los Directores de Departamento de la Agencia Estatal de Administración" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LGT Artículo 229 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10143"
}
theorem f_163_bb4a03665444_ok : f_163_bb4a03665444.ok = true := by decide +kernel

/-- [staleName] LGT Artículo 241 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_164_865678c92a70 : Fault := {
  id := "865678c92a70",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LGT.«a241», "", none⟩,
  words := "interesados, los Directores Generales del Ministerio de Economía y Hacienda y los Directores de Departamento de la Agencia Estatal de Administración",
  evidence := Evidence.reading "interesados, los Directores Generales del Ministerio de Economía y Hacienda y los Directores de Departamento de la Agencia Estatal de Administración" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "LGT Artículo 241 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2015-10143"
}
theorem f_164_865678c92a70_ok : f_164_865678c92a70.ok = true := by decide +kernel

/-- [staleName] LGT Artículo 242 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_165_b5505429da90 : Fault := {
  id := "b5505429da90",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LGT.«a242», "", none⟩,
  words := "criterio, por los Directores Generales del Ministerio de Economía y Hacienda y por los Directores de Departamento de la Agencia Estatal de",
  evidence := Evidence.reading "criterio, por los Directores Generales del Ministerio de Economía y Hacienda y por los Directores de Departamento de la Agencia Estatal de" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "LGT Artículo 242 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2015-10143"
}
theorem f_165_b5505429da90_ok : f_165_b5505429da90.ok = true := by decide +kernel

/-- [staleName] LGT Artículo 243 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_166_8771d13d81e6 : Fault := {
  id := "8771d13d81e6",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LGT.«a243», "", none⟩,
  words := "por el Director General de Tributos del Ministerio de Economía y Hacienda, cuando esté en desacuerdo con el contenido de dichas resoluciones.",
  evidence := Evidence.reading "por el Director General de Tributos del Ministerio de Economía y Hacienda, cuando esté en desacuerdo con el contenido de dichas resoluciones." "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "LGT Artículo 243 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2009-20375"
}
theorem f_166_8771d13d81e6_ok : f_166_8771d13d81e6.ok = true := by decide +kernel

/-- [staleName] LGT Disposición adicional decimotercera refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_167_9275b90f2fb9 : Fault := {
  id := "9275b90f2fb9",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LGT.«da13», "", none⟩,
  words := ", y en virtud de Convenio celebrado entre el Ministerio de Economía y Hacienda y el órgano superior competente de la Comunidad Autónoma y de la Ciudad",
  evidence := Evidence.reading ", y en virtud de Convenio celebrado entre el Ministerio de Economía y Hacienda y el órgano superior competente de la Comunidad Autónoma y de la Ciudad" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "LGT Disposición adicional decimotercera refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2009-20375"
}
theorem f_167_9275b90f2fb9_ok : f_167_9275b90f2fb9.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 5 refers to defunct 'Real Decreto Legislativo 3/2004' -/
noncomputable def f_168_3c271b69b701 : Fault := {
  id := "3c271b69b701",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a5», "", none⟩,
  words := "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo.",
  evidence := Evidence.reading "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
  note := "IRNR Artículo 5 refers to defunct 'Real Decreto Legislativo 3/2004'",
  introducedBy := "BOE-A-2004-4527"
}
theorem f_168_3c271b69b701_ok : f_168_3c271b69b701.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 6 refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_169_982bdd22c13c : Fault := {
  id := "982bdd22c13c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a6», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "IRNR Artículo 6 refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2004-4527"
}
theorem f_169_982bdd22c13c_ok : f_169_982bdd22c13c.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 6 refers to defunct 'Real Decreto Legislativo 3/2004' -/
noncomputable def f_170_b64147534c60 : Fault := {
  id := "b64147534c60",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a6», "", none⟩,
  words := "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, y en el artículo 8.1 del texto refundido de la Ley del",
  evidence := Evidence.reading "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, y en el artículo 8.1 del texto refundido de la Ley del" "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
  note := "IRNR Artículo 6 refers to defunct 'Real Decreto Legislativo 3/2004'",
  introducedBy := "BOE-A-2004-4527"
}
theorem f_170_b64147534c60_ok : f_170_b64147534c60.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 7 refers to defunct 'Real Decreto Legislativo 3/2004' -/
noncomputable def f_171_5972428f8c26 : Fault := {
  id := "5972428f8c26",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a7», "", none⟩,
  words := "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, así como las retenciones e ingresos a cuenta que hayan",
  evidence := Evidence.reading "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, así como las retenciones e ingresos a cuenta que hayan" "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
  note := "IRNR Artículo 7 refers to defunct 'Real Decreto Legislativo 3/2004'",
  introducedBy := "BOE-A-2004-4527"
}
theorem f_171_5972428f8c26_ok : f_171_5972428f8c26.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 8 refers to defunct 'Real Decreto Legislativo 3/2004' -/
noncomputable def f_172_8eaeaedd4d97 : Fault := {
  id := "8eaeaedd4d97",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a8», "", none⟩,
  words := "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, sobre individualización de rentas.",
  evidence := Evidence.reading "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, sobre individualización de rentas." "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
  note := "IRNR Artículo 8 refers to defunct 'Real Decreto Legislativo 3/2004'",
  introducedBy := "BOE-A-2004-4527"
}
theorem f_172_8eaeaedd4d97_ok : f_172_8eaeaedd4d97.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 13 refers to defunct 'Real Decreto Legislativo 3/2004' -/
noncomputable def f_173_37e50f03681c : Fault := {
  id := "37e50f03681c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a13», "", none⟩,
  words := "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo.",
  evidence := Evidence.reading "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
  note := "IRNR Artículo 13 refers to defunct 'Real Decreto Legislativo 3/2004'",
  introducedBy := "BOE-A-2004-4527"
}
theorem f_173_37e50f03681c_ok : f_173_37e50f03681c.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 13 refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_174_d0a2c6054dbf : Fault := {
  id := "d0a2c6054dbf",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a13», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "IRNR Artículo 13 refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2004-4527"
}
theorem f_174_d0a2c6054dbf_ok : f_174_d0a2c6054dbf.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 15 refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_175_2fa8c7236bee : Fault := {
  id := "2fa8c7236bee",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a15», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "IRNR Artículo 15 refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2006-20843"
}
theorem f_175_2fa8c7236bee_ok : f_175_2fa8c7236bee.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 18 refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_176_a1d46e41ef3b : Fault := {
  id := "a1d46e41ef3b",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a18», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "IRNR Artículo 18 refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2022-3712"
}
theorem f_176_a1d46e41ef3b_ok : f_176_a1d46e41ef3b.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 24 refers to defunct 'Real Decreto Legislativo 3/2004' -/
noncomputable def f_177_3ce007f70436 : Fault := {
  id := "3ce007f70436",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a24», "", none⟩,
  words := "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, sin que sean de aplicación los porcentajes multiplicadores",
  evidence := Evidence.reading "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, sin que sean de aplicación los porcentajes multiplicadores" "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
  note := "IRNR Artículo 24 refers to defunct 'Real Decreto Legislativo 3/2004'",
  introducedBy := "BOE-A-2014-12327"
}
theorem f_177_3ce007f70436_ok : f_177_3ce007f70436.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 26 refers to defunct 'Real Decreto Legislativo 3/2004' -/
noncomputable def f_178_ed02a5f37711 : Fault := {
  id := "ed02a5f37711",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a26», "", none⟩,
  words := "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo.",
  evidence := Evidence.reading "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
  note := "IRNR Artículo 26 refers to defunct 'Real Decreto Legislativo 3/2004'",
  introducedBy := "BOE-A-2004-4527"
}
theorem f_178_ed02a5f37711_ok : f_178_ed02a5f37711.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 31 refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_179_6b937ad0eb54 : Fault := {
  id := "6b937ad0eb54",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a31», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "IRNR Artículo 31 refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2015-7897"
}
theorem f_179_6b937ad0eb54_ok : f_179_6b937ad0eb54.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 34 refers to defunct 'Real Decreto Legislativo 3/2004' -/
noncomputable def f_180_efb4685bcd90 : Fault := {
  id := "efb4685bcd90",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a34», "", none⟩,
  words := "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, con las especialidades previstas en este capítulo según se",
  evidence := Evidence.reading "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, con las especialidades previstas en este capítulo según se" "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
  note := "IRNR Artículo 34 refers to defunct 'Real Decreto Legislativo 3/2004'",
  introducedBy := "BOE-A-2004-4527"
}
theorem f_180_efb4685bcd90_ok : f_180_efb4685bcd90.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 38 refers to defunct 'Real Decreto Legislativo 3/2004' -/
noncomputable def f_181_e6b554d5453a : Fault := {
  id := "e6b554d5453a",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a38», "", none⟩,
  words := "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, que resulte atribuible a los miembros no residentes de la",
  evidence := Evidence.reading "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo, que resulte atribuible a los miembros no residentes de la" "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
  note := "IRNR Artículo 38 refers to defunct 'Real Decreto Legislativo 3/2004'",
  introducedBy := "BOE-A-2015-7765"
}
theorem f_181_e6b554d5453a_ok : f_181_e6b554d5453a.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 39 refers to defunct 'Real Decreto Legislativo 3/2004' -/
noncomputable def f_182_1249d2b30adf : Fault := {
  id := "1249d2b30adf",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a39», "", none⟩,
  words := "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo. Las retenciones o ingresos a cuenta se practicarán de la",
  evidence := Evidence.reading "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo. Las retenciones o ingresos a cuenta se practicarán de la" "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
  note := "IRNR Artículo 39 refers to defunct 'Real Decreto Legislativo 3/2004'",
  introducedBy := "BOE-A-2004-4527"
}
theorem f_182_1249d2b30adf_ok : f_182_1249d2b30adf.ok = true := by decide +kernel

/-- [staleName] IRNR Artículo 46 refers to defunct 'Real Decreto Legislativo 3/2004' -/
noncomputable def f_183_4281eeacc1d6 : Fault := {
  id := "4281eeacc1d6",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«a46», "", none⟩,
  words := "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo.",
  evidence := Evidence.reading "de las Personas Físicas, aprobado por el Real Decreto Legislativo 3/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 3/2004' (TRLIRPF, repealed by Ley 35/2006, LIRPF)",
  note := "IRNR Artículo 46 refers to defunct 'Real Decreto Legislativo 3/2004'",
  introducedBy := "BOE-A-2014-12327"
}
theorem f_183_4281eeacc1d6_ok : f_183_4281eeacc1d6.ok = true := by decide +kernel

/-- [staleName] IRNR Disposición adicional cuarta refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_184_346f6ab78a50 : Fault := {
  id := "346f6ab78a50",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRNR.«da4», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "IRNR Disposición adicional cuarta refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2012-13487"
}
theorem f_184_346f6ab78a50_ok : f_184_346f6ab78a50.ok = true := by decide +kernel

/-- [staleName] RGR Artículo 19 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_185_45142bd62918 : Fault := {
  id := "45142bd62918",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGR.«a19», "", none⟩,
  words := "de ingreso según modelo establecido por el Ministerio de Economía y Hacienda.",
  evidence := Evidence.reading "de ingreso según modelo establecido por el Ministerio de Economía y Hacienda." "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "RGR Artículo 19 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2024-1771"
}
theorem f_185_45142bd62918_ok : f_185_45142bd62918.ok = true := by decide +kernel

/-- [staleName] RGR Artículo 34 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_186_ae7004d45d8b : Fault := {
  id := "ae7004d45d8b",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGR.«a34», "", none⟩,
  words := ") Cualesquiera otros que se autoricen por el Ministerio de Economía y Hacienda.",
  evidence := Evidence.reading ") Cualesquiera otros que se autoricen por el Ministerio de Economía y Hacienda." "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "RGR Artículo 34 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2005-14803"
}
theorem f_186_ae7004d45d8b_ok : f_186_ae7004d45d8b.ok = true := by decide +kernel

/-- [staleName] RGR Artículo 41 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_187_9a873f178190 : Fault := {
  id := "9a873f178190",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGR.«a41», "", none⟩,
  words := "el carácter de justificante de pago por el Ministerio de Economía y Hacienda y, en particular, los determinados por la normativa reguladora de los",
  evidence := Evidence.reading "el carácter de justificante de pago por el Ministerio de Economía y Hacienda y, en particular, los determinados por la normativa reguladora de los" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "RGR Artículo 41 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2005-14803"
}
theorem f_187_9a873f178190_ok : f_187_9a873f178190.ok = true := by decide +kernel

/-- [staleName] RGR Artículo 56 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_188_7657f69a5b86 : Fault := {
  id := "7657f69a5b86",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGR.«a56», "", none⟩,
  words := "El Ministerio de Economía y Hacienda podrá dictar las disposiciones oportunas para normalizar las mencionadas",
  evidence := Evidence.reading "El Ministerio de Economía y Hacienda podrá dictar las disposiciones oportunas para normalizar las mencionadas" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "RGR Artículo 56 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2023-8576"
}
theorem f_188_7657f69a5b86_ok : f_188_7657f69a5b86.ok = true := by decide +kernel

/-- [staleName] RGR Artículo 88 refers to defunct 'Dirección General de los Registros y del Notariado' -/
noncomputable def f_189_904f38032bc9 : Fault := {
  id := "904f38032bc9",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGR.«a88», "", none⟩,
  words := "Tributaria para su traslado a la Dirección General de los Registros y del Notariado a los efectos que procedan.",
  evidence := Evidence.reading "Tributaria para su traslado a la Dirección General de los Registros y del Notariado a los efectos que procedan." "Defunct organ name 'Dirección General de los Registros y del Notariado' (renamed Dirección General de Seguridad Jurídica y Fe Pública by RD 139/2020)",
  note := "RGR Artículo 88 refers to defunct 'Dirección General de los Registros y del Notariado'",
  introducedBy := "BOE-A-2005-14803"
}
theorem f_189_904f38032bc9_ok : f_189_904f38032bc9.ok = true := by decide +kernel

/-- [staleName] RGRVA Artículo 29 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_190_c4ff277ce2f5 : Fault := {
  id := "c4ff277ce2f5",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGRVA.«a29», "", none⟩,
  words := "tendrá la categoría de director general del Ministerio de Economía y Hacienda.",
  evidence := Evidence.reading "tendrá la categoría de director general del Ministerio de Economía y Hacienda." "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "RGRVA Artículo 29 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2005-8662"
}
theorem f_190_c4ff277ce2f5_ok : f_190_c4ff277ce2f5.ok = true := by decide +kernel

/-- [staleName] RGRVA Artículo 31 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_191_c28e006286c1 : Fault := {
  id := "c28e006286c1",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGRVA.«a31», "", none⟩,
  words := "crearse en virtud de un convenio entre el Ministerio de Economía y Hacienda y la consejería competente de la comunidad autónoma estará presidida por",
  evidence := Evidence.reading "crearse en virtud de un convenio entre el Ministerio de Economía y Hacienda y la consejería competente de la comunidad autónoma estará presidida por" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "RGRVA Artículo 31 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2005-8662"
}
theorem f_191_c28e006286c1_ok : f_191_c28e006286c1.ok = true := by decide +kernel

/-- [staleName] RGRVA Artículo 72 refers to defunct 'Ley 30/1992' -/
noncomputable def f_192_8ba72d054704 : Fault := {
  id := "8ba72d054704",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGRVA.«a72», "", none⟩,
  words := "patrimonial previsto en el título X de la Ley 30/1992, de 26 de noviembre, de Régimen Jurídico de las Administraciones Públicas",
  evidence := Evidence.reading "patrimonial previsto en el título X de la Ley 30/1992, de 26 de noviembre, de Régimen Jurídico de las Administraciones Públicas" "Repealed pillar statute 'Ley 30/1992' (LRJPAC, repealed by Ley 39/2015, LPACAP)",
  note := "RGRVA Artículo 72 refers to defunct 'Ley 30/1992'",
  introducedBy := "BOE-A-2005-8662"
}
theorem f_192_8ba72d054704_ok : f_192_8ba72d054704.ok = true := by decide +kernel

/-- [staleName] IRPF Artículo 7 refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_193_fff0617db24d : Fault := {
  id := "fff0617db24d",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRPF.«a7», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "IRPF Artículo 7 refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2026-20823"
}
theorem f_193_fff0617db24d_ok : f_193_fff0617db24d.ok = true := by decide +kernel

/-- [staleName] IRPF Artículo 14 refers to defunct 'Ley 22/2003' -/
noncomputable def f_194_ed0028991b2b : Fault := {
  id := "ed0028991b2b",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRPF.«a14», "", none⟩,
  words := "bis y la disposición adicional cuarta de la Ley 22/2003, de 9 de julio, Concursal, o en un acuerdo extrajudicial de pagos a los",
  evidence := Evidence.reading "bis y la disposición adicional cuarta de la Ley 22/2003, de 9 de julio, Concursal, o en un acuerdo extrajudicial de pagos a los" "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "IRPF Artículo 14 refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2022-21739"
}
theorem f_194_ed0028991b2b_ok : f_194_ed0028991b2b.ok = true := by decide +kernel

/-- [staleName] IRPF Disposición adicional vigésima quinta refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_195_db408e50a593 : Fault := {
  id := "db408e50a593",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRPF.«da25», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "IRPF Disposición adicional vigésima quinta refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2013-13616"
}
theorem f_195_db408e50a593_ok : f_195_db408e50a593.ok = true := by decide +kernel

/-- [staleName] IRPF Disposición adicional cuadragésima tercera refers to defunct 'Ley 22/2003' -/
noncomputable def f_196_2c068a87a19b : Fault := {
  id := "2c068a87a19b",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IRPF.«da43», "", none⟩,
  words := "conforme al procedimiento fijado en la Ley 22/2003, de 9 de julio, Concursal, en un acuerdo de refinanciación judicialmente",
  evidence := Evidence.reading "conforme al procedimiento fijado en la Ley 22/2003, de 9 de julio, Concursal, en un acuerdo de refinanciación judicialmente" "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "IRPF Disposición adicional cuadragésima tercera refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2015-8469"
}
theorem f_196_2c068a87a19b_ok : f_196_2c068a87a19b.ok = true := by decide +kernel

/-- [staleName] RGAT Artículo 5 refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_197_9520feb0d1ef : Fault := {
  id := "9520feb0d1ef",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGAT.«a5», "", none⟩,
  words := "del Impuesto sobre Sociedades, aprobado por Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "del Impuesto sobre Sociedades, aprobado por Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "RGAT Artículo 5 refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2023-8576"
}
theorem f_197_9520feb0d1ef_ok : f_197_9520feb0d1ef.ok = true := by decide +kernel

/-- [staleName] RGAT Artículo 33 refers to defunct 'Real Decreto Legislativo 3/2011' -/
noncomputable def f_198_af511135819e : Fault := {
  id := "af511135819e",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGAT.«a33», "", none⟩,
  words := "se refiere el apartado 2 del artículo 3 del Real Decreto Legislativo 3/2011, de 14 de noviembre, por el que se aprueba el texto refundido de la Ley de",
  evidence := Evidence.reading "se refiere el apartado 2 del artículo 3 del Real Decreto Legislativo 3/2011, de 14 de noviembre, por el que se aprueba el texto refundido de la Ley de" "Repealed statute 'Real Decreto Legislativo 3/2011' (TRLCSP, repealed by Ley 9/2017, LCSP)",
  note := "RGAT Artículo 33 refers to defunct 'Real Decreto Legislativo 3/2011'",
  introducedBy := "BOE-A-2013-11216"
}
theorem f_198_af511135819e_ok : f_198_af511135819e.ok = true := by decide +kernel

/-- [staleName] RGAT Artículo 42 bis refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_199_37c508f78f76 : Fault := {
  id := "37c508f78f76",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGAT.«a42bis», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado, por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado, por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "RGAT Artículo 42 bis refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2012-14452"
}
theorem f_199_37c508f78f76_ok : f_199_37c508f78f76.ok = true := by decide +kernel

/-- [staleName] RGAT Artículo 42 ter refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_200_a0da5c342091 : Fault := {
  id := "a0da5c342091",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGAT.«a42ter», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado, por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado, por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "RGAT Artículo 42 ter refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2023-8576"
}
theorem f_200_a0da5c342091_ok : f_200_a0da5c342091.ok = true := by decide +kernel

/-- [staleName] RGAT Artículo 54 bis refers to defunct 'Real Decreto Legislativo 4/2004' -/
noncomputable def f_201_fc5a8b7173ce : Fault := {
  id := "fc5a8b7173ce",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGAT.«a54bis», "", none⟩,
  words := "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo.",
  evidence := Evidence.reading "Impuesto sobre Sociedades, aprobado por el Real Decreto Legislativo 4/2004, de 5 de marzo." "Repealed statute 'Real Decreto Legislativo 4/2004' (TRLIS, repealed by Ley 27/2014, LIS)",
  note := "RGAT Artículo 54 bis refers to defunct 'Real Decreto Legislativo 4/2004'",
  introducedBy := "BOE-A-2012-14452"
}
theorem f_201_fc5a8b7173ce_ok : f_201_fc5a8b7173ce.ok = true := by decide +kernel

/-- [staleName] RGAT Artículo 65 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_202_8aa20ab94920 : Fault := {
  id := "8aa20ab94920",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGAT.«a65», "", none⟩,
  words := "a la Dirección General de Tributos del Ministerio de Economía y Hacienda, sin perjuicio de lo dispuesto en el artículo 88.8 de la Ley 58/2003, de",
  evidence := Evidence.reading "a la Dirección General de Tributos del Ministerio de Economía y Hacienda, sin perjuicio de lo dispuesto en el artículo 88.8 de la Ley 58/2003, de" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "RGAT Artículo 65 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2007-15984"
}
theorem f_202_8aa20ab94920_ok : f_202_8aa20ab94920.ok = true := by decide +kernel

/-- [staleName] RGAT Artículo 82 refers to defunct 'Ley Orgánica 15/1999' -/
noncomputable def f_203_1b3e79a209d9 : Fault := {
  id := "1b3e79a209d9",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGAT.«a82», "", none⟩,
  words := "personal en los términos establecidos en la Ley Orgánica 15/1999, de 13 de diciembre, de protección de datos de carácter personal, en las",
  evidence := Evidence.reading "personal en los términos establecidos en la Ley Orgánica 15/1999, de 13 de diciembre, de protección de datos de carácter personal, en las" "Repealed pillar statute 'Ley Orgánica 15/1999' (LOPD, repealed by LO 3/2018, LOPDGDD)",
  note := "RGAT Artículo 82 refers to defunct 'Ley Orgánica 15/1999'",
  introducedBy := "BOE-A-2007-15984"
}
theorem f_203_1b3e79a209d9_ok : f_203_1b3e79a209d9.ok = true := by decide +kernel

/-- [staleName] RGAT Artículo 94 refers to defunct 'Ley Orgánica 15/1999' -/
noncomputable def f_204_cc08fc0a283f : Fault := {
  id := "cc08fc0a283f",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGAT.«a94», "", none⟩,
  words := "que se determinen y con lo dispuesto en la Ley Orgánica 15/1999, de 13 de diciembre, de protección de datos de carácter personal.",
  evidence := Evidence.reading "que se determinen y con lo dispuesto en la Ley Orgánica 15/1999, de 13 de diciembre, de protección de datos de carácter personal." "Repealed pillar statute 'Ley Orgánica 15/1999' (LOPD, repealed by LO 3/2018, LOPDGDD)",
  note := "RGAT Artículo 94 refers to defunct 'Ley Orgánica 15/1999'",
  introducedBy := "BOE-A-2007-15984"
}
theorem f_204_cc08fc0a283f_ok : f_204_cc08fc0a283f.ok = true := by decide +kernel

/-- [staleName] RGAT Artículo 194 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_205_0adff2245360 : Fault := {
  id := "0adff2245360",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGAT.«a194», "", none⟩,
  words := "de la Dirección General de Tributos del Ministerio de Economía y Hacienda designados por resolución del Director General de Tributos, uno de los",
  evidence := Evidence.reading "de la Dirección General de Tributos del Ministerio de Economía y Hacienda designados por resolución del Director General de Tributos, uno de los" "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "RGAT Artículo 194 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2017-15838"
}
theorem f_205_0adff2245360_ok : f_205_0adff2245360.ok = true := by decide +kernel

/-- [staleName] RGAT Artículo 197 refers to defunct 'Ministerio de Economía y Hacienda' -/
noncomputable def f_206_96fb78929691 : Fault := {
  id := "96fb78929691",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RGAT.«a197», "", none⟩,
  words := "tributarias, a los órganos dependientes del Ministerio de Economía y Hacienda, así como a cualquier organismo que lo solicite.",
  evidence := Evidence.reading "tributarias, a los órganos dependientes del Ministerio de Economía y Hacienda, así como a cualquier organismo que lo solicite." "Defunct ministry 'Ministerio de Economía y Hacienda' (split by RD 1823/2011)",
  note := "RGAT Artículo 197 refers to defunct 'Ministerio de Economía y Hacienda'",
  introducedBy := "BOE-A-2017-15838"
}
theorem f_206_96fb78929691_ok : f_206_96fb78929691.ok = true := by decide +kernel

/-- [staleName] IS Artículo 11 refers to defunct 'Ley 22/2003' -/
noncomputable def f_207_edc883211572 : Fault := {
  id := "edc883211572",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IS.«a11», "", none⟩,
  words := "esperas consecuencia de la aplicación de la Ley 22/2003, de 9 de julio, Concursal, se imputará en la base imponible del deudor a",
  evidence := Evidence.reading "esperas consecuencia de la aplicación de la Ley 22/2003, de 9 de julio, Concursal, se imputará en la base imponible del deudor a" "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "IS Artículo 11 refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2016-11475"
}
theorem f_207_edc883211572_ok : f_207_edc883211572.ok = true := by decide +kernel

/-- [staleName] IS Artículo 13 refers to defunct 'Ley 22/2003' -/
noncomputable def f_208_3e5a790c2c12 : Fault := {
  id := "3e5a790c2c12",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IS.«a13», "", none⟩,
  words := "el juez, en los términos establecidos en la Ley 22/2003, de 9 de julio, Concursal.",
  evidence := Evidence.reading "el juez, en los términos establecidos en la Ley 22/2003, de 9 de julio, Concursal." "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "IS Artículo 13 refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2016-11475"
}
theorem f_208_3e5a790c2c12_ok : f_208_3e5a790c2c12.ok = true := by decide +kernel

/-- [staleName] IS Artículo 18 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_209_479a81b82528 : Fault := {
  id := "479a81b82528",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IS.«a18», "", none⟩,
  words := "e inscritas en el registro especial del Ministerio de Hacienda y Administraciones Públicas. No obstante, la documentación específica será exigible en el caso de",
  evidence := Evidence.reading "e inscritas en el registro especial del Ministerio de Hacienda y Administraciones Públicas. No obstante, la documentación específica será exigible en el caso de" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "IS Artículo 18 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10143"
}
theorem f_209_479a81b82528_ok : f_209_479a81b82528.ok = true := by decide +kernel

/-- [staleName] IS Artículo 45 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_210_e6aac07d6693 : Fault := {
  id := "e6aac07d6693",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IS.«a45», "", none⟩,
  words := "e inscritas en el registro especial del Ministerio de Hacienda y Administraciones Públicas, así como sus empresas miembros, tributarán con arreglo a lo establecido",
  evidence := Evidence.reading "e inscritas en el registro especial del Ministerio de Hacienda y Administraciones Públicas, así como sus empresas miembros, tributarán con arreglo a lo establecido" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "IS Artículo 45 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2014-12328"
}
theorem f_210_e6aac07d6693_ok : f_210_e6aac07d6693.ok = true := by decide +kernel

/-- [staleName] IS Artículo 106 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_211_557c2d710c3c : Fault := {
  id := "557c2d710c3c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IS.«a106», "", none⟩,
  words := "optar, a través de una comunicación al Ministerio de Hacienda y Administraciones Públicas en los términos que reglamentariamente se establezcan, por establecer que",
  evidence := Evidence.reading "optar, a través de una comunicación al Ministerio de Hacienda y Administraciones Públicas en los términos que reglamentariamente se establezcan, por establecer que" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "IS Artículo 106 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2014-12328"
}
theorem f_211_557c2d710c3c_ok : f_211_557c2d710c3c.ok = true := by decide +kernel

/-- [staleName] IS Artículo 107 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_212_2b90915dd9a1 : Fault := {
  id := "2b90915dd9a1",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IS.«a107», "", none⟩,
  words := "de valores extranjeros deberá comunicarse al Ministerio de Hacienda y Administraciones Públicas. El régimen se aplicará al período impositivo que finalice con",
  evidence := Evidence.reading "de valores extranjeros deberá comunicarse al Ministerio de Hacienda y Administraciones Públicas. El régimen se aplicará al período impositivo que finalice con" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "IS Artículo 107 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2014-12328"
}
theorem f_212_2b90915dd9a1_ok : f_212_2b90915dd9a1.ok = true := by decide +kernel

/-- [staleName] IS Artículo 117 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_213_bf82db757df5 : Fault := {
  id := "bf82db757df5",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IS.«a117», "", none⟩,
  words := "estará condicionada a la autorización por el Ministerio de Hacienda y Administraciones Públicas, previa solicitud del contribuyente. Esta autorización se concederá por un",
  evidence := Evidence.reading "estará condicionada a la autorización por el Ministerio de Hacienda y Administraciones Públicas, previa solicitud del contribuyente. Esta autorización se concederá por un" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "IS Artículo 117 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2014-12328"
}
theorem f_213_bf82db757df5_ok : f_213_bf82db757df5.ok = true := by decide +kernel

/-- [staleName] IS Disposición adicional cuarta refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_214_8f15fc2b5850 : Fault := {
  id := "8f15fc2b5850",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IS.«da4», "", none⟩,
  words := "al tipo que se determine por el Ministerio de Hacienda y Administraciones Públicas, de las diferencias en los ingresos fiscales que se producirían con y sin",
  evidence := Evidence.reading "al tipo que se determine por el Ministerio de Hacienda y Administraciones Públicas, de las diferencias en los ingresos fiscales que se producirían con y sin" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "IS Disposición adicional cuarta refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2014-12328"
}
theorem f_214_8f15fc2b5850_ok : f_214_8f15fc2b5850.ok = true := by decide +kernel

/-- [staleName] IS Disposición adicional octava refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_215_47c7d98e3dac : Fault := {
  id := "47c7d98e3dac",
  kind := .staleName,
  site := ⟨EsLaw.Laws.IS.«da8», "", none⟩,
  words := "a la Dirección General de Tributos del Ministerio de Hacienda y Administraciones Públicas, sobre las consecuencias tributarias que se deriven de las mismas.",
  evidence := Evidence.reading "a la Dirección General de Tributos del Ministerio de Hacienda y Administraciones Públicas, sobre las consecuencias tributarias que se deriven de las mismas." "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "IS Disposición adicional octava refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2014-12328"
}
theorem f_215_47c7d98e3dac_ok : f_215_47c7d98e3dac.ok = true := by decide +kernel

/-- [staleName] LPACAP Disposición adicional segunda refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_216_b7bf707cbd9c : Fault := {
  id := "b7bf707cbd9c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LPACAP.«da2», "", none⟩,
  words := "o una Entidad Local justifique ante el Ministerio de Hacienda y Administraciones Públicas que puede prestar el servicio de un modo más eficiente, de acuerdo con los",
  evidence := Evidence.reading "o una Entidad Local justifique ante el Ministerio de Hacienda y Administraciones Públicas que puede prestar el servicio de un modo más eficiente, de acuerdo con los" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LPACAP Disposición adicional segunda refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2018-8574"
}
theorem f_216_b7bf707cbd9c_ok : f_216_b7bf707cbd9c.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 32 refers to defunct 'Real Decreto Legislativo 3/2011' -/
noncomputable def f_217_7defdd3d4635 : Fault := {
  id := "7defdd3d4635",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a32», "", none⟩,
  words := "especialidades que, en su caso establezca el Real Decreto Legislativo 3/2011, de 14 de noviembre, por el que se aprueba el texto refundido de la Ley de",
  evidence := Evidence.reading "especialidades que, en su caso establezca el Real Decreto Legislativo 3/2011, de 14 de noviembre, por el que se aprueba el texto refundido de la Ley de" "Repealed statute 'Real Decreto Legislativo 3/2011' (TRLCSP, repealed by Ley 9/2017, LCSP)",
  note := "LRJSP Artículo 32 refers to defunct 'Real Decreto Legislativo 3/2011'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_217_7defdd3d4635_ok : f_217_7defdd3d4635.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 54 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_218_b51f3ba4b517 : Fault := {
  id := "b51f3ba4b517",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a54», "", none⟩,
  words := "Estado, ni al Gobierno, corresponderán al Ministerio de Hacienda y Administraciones Públicas.",
  evidence := Evidence.reading "Estado, ni al Gobierno, corresponderán al Ministerio de Hacienda y Administraciones Públicas." "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 54 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2024-15936"
}
theorem f_218_b51f3ba4b517_ok : f_218_b51f3ba4b517.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 61 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_219_2934f527c3cb : Fault := {
  id := "2934f527c3cb",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a61», "", none⟩,
  words := "públicos dependientes y remitirlas al Ministerio de Hacienda y Administraciones Públicas.",
  evidence := Evidence.reading "públicos dependientes y remitirlas al Ministerio de Hacienda y Administraciones Públicas." "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 61 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_219_2934f527c3cb_ok : f_219_2934f527c3cb.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 62 refers to defunct 'Real Decreto Legislativo 3/2011' -/
noncomputable def f_220_1ae67728d2ae : Fault := {
  id := "1ae67728d2ae",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a62», "", none⟩,
  words := "en la disposición transitoria tercera del Real Decreto Legislativo 3/2011, de 14 de noviembre por el que se aprueba el Texto Refundido de la Ley de",
  evidence := Evidence.reading "en la disposición transitoria tercera del Real Decreto Legislativo 3/2011, de 14 de noviembre por el que se aprueba el Texto Refundido de la Ley de" "Repealed statute 'Real Decreto Legislativo 3/2011' (TRLCSP, repealed by Ley 9/2017, LCSP)",
  note := "LRJSP Artículo 62 refers to defunct 'Real Decreto Legislativo 3/2011'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_220_1ae67728d2ae_ok : f_220_1ae67728d2ae.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 63 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_221_049313b76f6a : Fault := {
  id := "049313b76f6a",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a63», "", none⟩,
  words := "de trabajo, en el marco definido por el Ministerio de Hacienda y Administraciones Públicas.",
  evidence := Evidence.reading "de trabajo, en el marco definido por el Ministerio de Hacienda y Administraciones Públicas." "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 63 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2023-25758"
}
theorem f_221_049313b76f6a_ok : f_221_049313b76f6a.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 68 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_222_c3071219d332 : Fault := {
  id := "c3071219d332",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a68», "", none⟩,
  words := "a) Mediante su coordinación directa por el Ministerio de Hacienda y Administraciones Públicas o por un organismo autónomo vinculado o dependiente del mismo, que",
  evidence := Evidence.reading "a) Mediante su coordinación directa por el Ministerio de Hacienda y Administraciones Públicas o por un organismo autónomo vinculado o dependiente del mismo, que" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 68 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_222_c3071219d332_ok : f_222_c3071219d332.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 69 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_223_bb98d0bb11f8 : Fault := {
  id := "bb98d0bb11f8",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a69», "", none⟩,
  words := "Gobierno están adscritas orgánicamente al Ministerio de Hacienda y Administraciones Públicas.",
  evidence := Evidence.reading "Gobierno están adscritas orgánicamente al Ministerio de Hacienda y Administraciones Públicas." "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 69 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_223_bb98d0bb11f8_ok : f_223_bb98d0bb11f8.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 73 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_224_d703f86844ad : Fault := {
  id := "d703f86844ad",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a73», "", none⟩,
  words := "con carácter anual, a través del titular del Ministerio de Hacienda y Administraciones Públicas, un informe sobre el funcionamiento de los servicios públicos estatales en",
  evidence := Evidence.reading "con carácter anual, a través del titular del Ministerio de Hacienda y Administraciones Públicas, un informe sobre el funcionamiento de los servicios públicos estatales en" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 73 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_224_d703f86844ad_ok : f_224_d703f86844ad.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 76 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_225_677dc78fed68 : Fault := {
  id := "677dc78fed68",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a76», "", none⟩,
  words := "del Consejo de Ministros a propuesta del Ministerio de Hacienda y Administraciones Públicas, en razón de la dependencia orgánica de las Delegaciones del Gobierno, y",
  evidence := Evidence.reading "del Consejo de Ministros a propuesta del Ministerio de Hacienda y Administraciones Públicas, en razón de la dependencia orgánica de las Delegaciones del Gobierno, y" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 76 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_225_677dc78fed68_ok : f_225_677dc78fed68.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 78 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_226_8a2d07e16659 : Fault := {
  id := "8a2d07e16659",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a78», "", none⟩,
  words := "Estado es un órgano colegiado, adscrito al Ministerio de Hacienda y Administraciones Públicas.",
  evidence := Evidence.reading "Estado es un órgano colegiado, adscrito al Ministerio de Hacienda y Administraciones Públicas." "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 78 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_226_8a2d07e16659_ok : f_226_8a2d07e16659.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 85 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_227_07e93bba7478 : Fault := {
  id := "07e93bba7478",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a85», "", none⟩,
  words := "su extinción a la supervisión continua del Ministerio de Hacienda y Administraciones Públicas, a través de la Intervención General de la Administración del Estado, que",
  evidence := Evidence.reading "su extinción a la supervisión continua del Ministerio de Hacienda y Administraciones Públicas, a través de la Intervención General de la Administración del Estado, que" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 85 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_227_07e93bba7478_ok : f_227_07e93bba7478.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 91 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_228_9a0f98095cc4 : Fault := {
  id := "9a0f98095cc4",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a91», "", none⟩,
  words := "con el informe preceptivo favorable del Ministerio de Hacienda y Administraciones Públicas que valorará el cumplimiento de lo previsto en este artículo.",
  evidence := Evidence.reading "con el informe preceptivo favorable del Ministerio de Hacienda y Administraciones Públicas que valorará el cumplimiento de lo previsto en este artículo." "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 91 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_228_9a0f98095cc4_ok : f_228_9a0f98095cc4.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 93 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_229_4fcca13f439b : Fault := {
  id := "4fcca13f439b",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a93», "", none⟩,
  words := "de Ministros a propuesta conjunta del Ministerio de Hacienda y Administraciones Públicas y del Ministerio al que el organismo esté vinculado o sea dependiente.",
  evidence := Evidence.reading "de Ministros a propuesta conjunta del Ministerio de Hacienda y Administraciones Públicas y del Ministerio al que el organismo esté vinculado o sea dependiente." "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 93 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_229_4fcca13f439b_ok : f_229_4fcca13f439b.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 95 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_230_42868177b585 : Fault := {
  id := "42868177b585",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a95», "", none⟩,
  words := "por el Ministerio de adscripción, por el Ministerio de Hacienda y Administraciones Públicas o por un organismo público vinculado o dependiente del mismo.",
  evidence := Evidence.reading "por el Ministerio de adscripción, por el Ministerio de Hacienda y Administraciones Públicas o por un organismo público vinculado o dependiente del mismo." "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 95 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_230_42868177b585_ok : f_230_42868177b585.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 99 refers to defunct 'Real Decreto Legislativo 3/2011' -/
noncomputable def f_231_846f8b4d3526 : Fault := {
  id := "846f8b4d3526",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a99», "", none⟩,
  words := "Común de las Administraciones Públicas, el Real Decreto Legislativo 3/2011, de 14 de noviembre, la Ley 33/2003, de 3 de noviembre, y el resto de las",
  evidence := Evidence.reading "Común de las Administraciones Públicas, el Real Decreto Legislativo 3/2011, de 14 de noviembre, la Ley 33/2003, de 3 de noviembre, y el resto de las" "Repealed statute 'Real Decreto Legislativo 3/2011' (TRLCSP, repealed by Ley 9/2017, LCSP)",
  note := "LRJSP Artículo 99 refers to defunct 'Real Decreto Legislativo 3/2011'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_231_846f8b4d3526_ok : f_231_846f8b4d3526.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 100 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_232_2e14d183d69c : Fault := {
  id := "2e14d183d69c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a100», "", none⟩,
  words := "sobre recursos humanos dictadas por el Ministerio de Hacienda y Administraciones Públicas y a comunicarle a este departamento cuantos acuerdos o resoluciones adopte",
  evidence := Evidence.reading "sobre recursos humanos dictadas por el Ministerio de Hacienda y Administraciones Públicas y a comunicarle a este departamento cuantos acuerdos o resoluciones adopte" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 100 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_232_2e14d183d69c_ok : f_232_2e14d183d69c.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 104 refers to defunct 'Real Decreto Legislativo 3/2011' -/
noncomputable def f_233_dfbdc8d82323 : Fault := {
  id := "dfbdc8d82323",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a104», "", none⟩,
  words := "de Procedimiento Administrativo Común, el Real Decreto Legislativo 3/2011, de 14 de noviembre, la Ley 33/2003, de 3 de noviembre, y el resto de",
  evidence := Evidence.reading "de Procedimiento Administrativo Común, el Real Decreto Legislativo 3/2011, de 14 de noviembre, la Ley 33/2003, de 3 de noviembre, y el resto de" "Repealed statute 'Real Decreto Legislativo 3/2011' (TRLCSP, repealed by Ley 9/2017, LCSP)",
  note := "LRJSP Artículo 104 refers to defunct 'Real Decreto Legislativo 3/2011'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_233_dfbdc8d82323_ok : f_233_dfbdc8d82323.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 106 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_234_d5918626fa63 : Fault := {
  id := "d5918626fa63",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a106», "", none⟩,
  words := "4. El Ministerio de Hacienda y Administraciones Públicas efectuará, con la periodicidad adecuada, controles específicos sobre la",
  evidence := Evidence.reading "4. El Ministerio de Hacienda y Administraciones Públicas efectuará, con la periodicidad adecuada, controles específicos sobre la" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 106 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2020-17339"
}
theorem f_234_d5918626fa63_ok : f_234_d5918626fa63.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 110 refers to defunct 'Real Decreto Legislativo 3/2011' -/
noncomputable def f_235_c62b4229ea2b : Fault := {
  id := "c62b4229ea2b",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a110», "", none⟩,
  words := "la Ley 47/2003, de 26 de noviembre, el Real Decreto Legislativo 3/2011, de 14 de noviembre, la Ley 33/2003, de 3 de noviembre, así como el resto",
  evidence := Evidence.reading "la Ley 47/2003, de 26 de noviembre, el Real Decreto Legislativo 3/2011, de 14 de noviembre, la Ley 33/2003, de 3 de noviembre, así como el resto" "Repealed statute 'Real Decreto Legislativo 3/2011' (TRLCSP, repealed by Ley 9/2017, LCSP)",
  note := "LRJSP Artículo 110 refers to defunct 'Real Decreto Legislativo 3/2011'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_235_c62b4229ea2b_ok : f_235_c62b4229ea2b.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 114 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_236_4e442b01069b : Fault := {
  id := "4e442b01069b",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a114», "", none⟩,
  words := "un informe preceptivo favorable del Ministerio de Hacienda y Administraciones Públicas o la Intervención General de la Administración del Estado, según se",
  evidence := Evidence.reading "un informe preceptivo favorable del Ministerio de Hacienda y Administraciones Públicas o la Intervención General de la Administración del Estado, según se" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 114 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_236_4e442b01069b_ok : f_236_4e442b01069b.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 116 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_237_767eaaf8c200 : Fault := {
  id := "767eaaf8c200",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a116», "", none⟩,
  words := "expresa corresponderá íntegramente al Ministerio de Hacienda y Administraciones Públicas el ejercicio de las facultades que esta Ley y la Ley 33/2003, de 3 de",
  evidence := Evidence.reading "expresa corresponderá íntegramente al Ministerio de Hacienda y Administraciones Públicas el ejercicio de las facultades que esta Ley y la Ley 33/2003, de 3 de" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 116 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_237_767eaaf8c200_ok : f_237_767eaaf8c200.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 123 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_238_f2f725d63b3c : Fault := {
  id := "f2f725d63b3c",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a123», "", none⟩,
  words := "además del informe preceptivo favorable del Ministerio de Hacienda y Administraciones Públicas. El convenio suscrito junto con los estatutos, así como sus modificaciones",
  evidence := Evidence.reading "además del informe preceptivo favorable del Ministerio de Hacienda y Administraciones Públicas. El convenio suscrito junto con los estatutos, así como sus modificaciones" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 123 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_238_f2f725d63b3c_ok : f_238_f2f725d63b3c.ok = true := by decide +kernel

/-- [staleName] LRJSP Artículo 133 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_239_e7d09e3455da : Fault := {
  id := "e7d09e3455da",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«a133», "", none⟩,
  words := "con el informe preceptivo favorable del Ministerio de Hacienda y Administraciones Públicas o la Intervención General de la Administración del Estado, según se",
  evidence := Evidence.reading "con el informe preceptivo favorable del Ministerio de Hacienda y Administraciones Públicas o la Intervención General de la Administración del Estado, según se" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Artículo 133 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_239_e7d09e3455da_ok : f_239_e7d09e3455da.ok = true := by decide +kernel

/-- [expired] LRJSP Disposición adicional cuarta imposes a live obligation with expired deadline 'antes del 1 de octubre de 2024' -/
noncomputable def f_240_1aaf51eb7520 : Fault := {
  id := "1aaf51eb7520",
  kind := .expired,
  site := ⟨EsLaw.Laws.LRJSP.«da4», "", none⟩,
  words := "en vigor de la misma, deberán adaptarse a su contenido antes del 1 de octubre de 2024, rigiéndose hasta que se realice la adaptación por su normativa específica.",
  evidence := Evidence.reading "en vigor de la misma, deberán adaptarse a su contenido antes del 1 de octubre de 2024, rigiéndose hasta que se realice la adaptación por su normativa específica." "Live non-transitional obligation carries an already-elapsed hard deadline ('antes del 1 de octubre de 2024')",
  note := "LRJSP Disposición adicional cuarta imposes a live obligation with expired deadline 'antes del 1 de octubre de 2024'",
  introducedBy := "BOE-A-2021-21653"
}
theorem f_240_1aaf51eb7520_ok : f_240_1aaf51eb7520.ok = true := by decide +kernel

/-- [staleName] LRJSP Disposición adicional quinta refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_241_e0c7d69fe930 : Fault := {
  id := "e0c7d69fe930",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LRJSP.«da5», "", none⟩,
  words := "elaborada al efecto y que se dirigirá al Ministerio de Hacienda y Administraciones Públicas, en términos de eficiencia, conforme al artículo 7 de la Ley Orgánica",
  evidence := Evidence.reading "elaborada al efecto y que se dirigirá al Ministerio de Hacienda y Administraciones Públicas, en términos de eficiencia, conforme al artículo 7 de la Ley Orgánica" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "LRJSP Disposición adicional quinta refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-10566"
}
theorem f_241_e0c7d69fe930_ok : f_241_e0c7d69fe930.ok = true := by decide +kernel

/-- [staleName] ET Artículo 32 refers to defunct 'Ley 22/2003' -/
noncomputable def f_242_33daecf9d3bf : Fault := {
  id := "33daecf9d3bf",
  kind := .staleName,
  site := ⟨EsLaw.Laws.ET.«a32», "", none⟩,
  words := "serán de aplicación las disposiciones de la Ley 22/2003, de 9 de julio, Concursal, relativas a la clasificación de los créditos y",
  evidence := Evidence.reading "serán de aplicación las disposiciones de la Ley 22/2003, de 9 de julio, Concursal, relativas a la clasificación de los créditos y" "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "ET Artículo 32 refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2015-11430"
}
theorem f_242_33daecf9d3bf_ok : f_242_33daecf9d3bf.ok = true := by decide +kernel

/-- [staleName] ET Artículo 57 refers to defunct 'Ley 22/2003' -/
noncomputable def f_243_ba4f3ab1b685 : Fault := {
  id := "ba4f3ab1b685",
  kind := .staleName,
  site := ⟨EsLaw.Laws.ET.«a57», "", none⟩,
  words := "aplicarán las especialidades previstas en la Ley 22/2003, de 9 de julio, Concursal.",
  evidence := Evidence.reading "aplicarán las especialidades previstas en la Ley 22/2003, de 9 de julio, Concursal." "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "ET Artículo 57 refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2015-11430"
}
theorem f_243_ba4f3ab1b685_ok : f_243_ba4f3ab1b685.ok = true := by decide +kernel

/-- [staleName] RIS Artículo 13 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_244_3e4407a3e455 : Fault := {
  id := "3e4407a3e455",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RIS.«a13», "", none⟩,
  words := "e inscritas en el registro especial del Ministerio de Hacienda y Administraciones Públicas. No obstante la documentación específica será exigible en el caso de",
  evidence := Evidence.reading "e inscritas en el registro especial del Ministerio de Hacienda y Administraciones Públicas. No obstante la documentación específica será exigible en el caso de" "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "RIS Artículo 13 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2020-17268"
}
theorem f_244_3e4407a3e455_ok : f_244_3e4407a3e455.ok = true := by decide +kernel

/-- [staleName] RIS Artículo 50 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas' -/
noncomputable def f_245_eca198dbef0d : Fault := {
  id := "eca198dbef0d",
  kind := .staleName,
  site := ⟨EsLaw.Laws.RIS.«a50», "", none⟩,
  words := "a la Dirección General de Tributos del Ministerio de Hacienda y Administraciones Públicas.",
  evidence := Evidence.reading "a la Dirección General de Tributos del Ministerio de Hacienda y Administraciones Públicas." "Defunct ministry 'Ministerio de Hacienda y Administraciones Públicas' (reorganized by RD 415/2016)",
  note := "RIS Artículo 50 refers to defunct 'Ministerio de Hacienda y Administraciones Públicas'",
  introducedBy := "BOE-A-2015-7771"
}
theorem f_245_eca198dbef0d_ok : f_245_eca198dbef0d.ok = true := by decide +kernel

/-- [staleName] LCSP Artículo 71 refers to defunct 'Ley 22/2003' -/
noncomputable def f_246_33673b1c3cde : Fault := {
  id := "33673b1c3cde",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LCSP.«a71», "", none⟩,
  words := "o haber sido inhabilitados conforme a la Ley 22/2003, de 9 de julio, Concursal, sin que haya concluido el período de",
  evidence := Evidence.reading "o haber sido inhabilitados conforme a la Ley 22/2003, de 9 de julio, Concursal, sin que haya concluido el período de" "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "LCSP Artículo 71 refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2024-15936"
}
theorem f_246_33673b1c3cde_ok : f_246_33673b1c3cde.ok = true := by decide +kernel

/-- [staleName] LCSP Artículo 113 refers to defunct 'Ley 22/2003' -/
noncomputable def f_247_e5e32e489eb3 : Fault := {
  id := "e5e32e489eb3",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LCSP.«a113», "", none⟩,
  words := "de lo establecido en el artículo 90 de la Ley 22/2003, de 9 de julio, Concursal, en el caso de concurso los créditos derivados",
  evidence := Evidence.reading "de lo establecido en el artículo 90 de la Ley 22/2003, de 9 de julio, Concursal, en el caso de concurso los créditos derivados" "Repealed statute 'Ley 22/2003' (Ley Concursal, repealed by Real Decreto Legislativo 1/2020, TRLC)",
  note := "LCSP Artículo 113 refers to defunct 'Ley 22/2003'",
  introducedBy := "BOE-A-2017-12902"
}
theorem f_247_e5e32e489eb3_ok : f_247_e5e32e489eb3.ok = true := by decide +kernel

/-- [staleName] LCSP Artículo 133 refers to defunct 'Ley Orgánica 15/1999' -/
noncomputable def f_248_d145e7c9af84 : Fault := {
  id := "d145e7c9af84",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LCSP.«a133», "", none⟩,
  words := ", respetando en todo caso lo dispuesto en la Ley Orgánica 15/1999, de 13 de diciembre, de Protección de Datos de Carácter Personal.",
  evidence := Evidence.reading ", respetando en todo caso lo dispuesto en la Ley Orgánica 15/1999, de 13 de diciembre, de Protección de Datos de Carácter Personal." "Repealed pillar statute 'Ley Orgánica 15/1999' (LOPD, repealed by LO 3/2018, LOPDGDD)",
  note := "LCSP Artículo 133 refers to defunct 'Ley Orgánica 15/1999'",
  introducedBy := "BOE-A-2017-12902"
}
theorem f_248_d145e7c9af84_ok : f_248_d145e7c9af84.ok = true := by decide +kernel

/-- [staleName] LCSP Disposición adicional vigésima quinta refers to defunct 'Ley Orgánica 15/1999' -/
noncomputable def f_249_819f8105f867 : Fault := {
  id := "819f8105f867",
  kind := .staleName,
  site := ⟨EsLaw.Laws.LCSP.«da25», "", none⟩,
  words := "deberán respetar en su integridad la Ley Orgánica 15/1999, de 13 de diciembre, de Protección de Datos de Carácter Personal, y su",
  evidence := Evidence.reading "deberán respetar en su integridad la Ley Orgánica 15/1999, de 13 de diciembre, de Protección de Datos de Carácter Personal, y su" "Repealed pillar statute 'Ley Orgánica 15/1999' (LOPD, repealed by LO 3/2018, LOPDGDD)",
  note := "LCSP Disposición adicional vigésima quinta refers to defunct 'Ley Orgánica 15/1999'",
  introducedBy := "BOE-A-2017-12902"
}
theorem f_249_819f8105f867_ok : f_249_819f8105f867.ok = true := by decide +kernel

/-- [expired] LCSP Disposición adicional trigésima segunda imposes a live obligation with expired deadline 'Antes del 30 de junio de 2018' -/
noncomputable def f_250_65f1a1a69528 : Fault := {
  id := "65f1a1a69528",
  kind := .expired,
  site := ⟨EsLaw.Laws.LCSP.«da32», "", none⟩,
  words := "3. Antes del 30 de junio de 2018, por el Ministerio de Hacienda y Función Pública, se pondrá a disposición de los",
  evidence := Evidence.reading "3. Antes del 30 de junio de 2018, por el Ministerio de Hacienda y Función Pública, se pondrá a disposición de los" "Live non-transitional obligation carries an already-elapsed hard deadline ('Antes del 30 de junio de 2018')",
  note := "LCSP Disposición adicional trigésima segunda imposes a live obligation with expired deadline 'Antes del 30 de junio de 2018'",
  introducedBy := "BOE-A-2017-12902"
}
theorem f_250_65f1a1a69528_ok : f_250_65f1a1a69528.ok = true := by decide +kernel

/-- [expired] LCSP Disposición adicional quincuagésima imposes a live obligation with expired deadline 'antes del 31 de diciembre de 2017' -/
noncomputable def f_251_487944378c6a : Fault := {
  id := "487944378c6a",
  kind := .expired,
  site := ⟨EsLaw.Laws.LCSP.«da50», "", none⟩,
  words := "2. El Gobierno deberá modificar antes del 31 de diciembre de 2017 el artículo 13 del Reglamento del Impuesto sobre Sociedades, aprobado por Real Decreto",
  evidence := Evidence.reading "2. El Gobierno deberá modificar antes del 31 de diciembre de 2017 el artículo 13 del Reglamento del Impuesto sobre Sociedades, aprobado por Real Decreto" "Live non-transitional obligation carries an already-elapsed hard deadline ('antes del 31 de diciembre de 2017')",
  note := "LCSP Disposición adicional quincuagésima imposes a live obligation with expired deadline 'antes del 31 de diciembre de 2017'",
  introducedBy := "BOE-A-2017-12902"
}
theorem f_251_487944378c6a_ok : f_251_487944378c6a.ok = true := by decide +kernel

/-- [conflictingDefinition] Divergent definitions of 'administraciones públicas': LJCA Artículo 1 vs LPACAP Artículo 2, LRJSP Artículo 2 -/
noncomputable def f_252_04c0fcfdb82e : Fault := {
  id := "04c0fcfdb82e",
  kind := .conflictingDefinition,
  site := ⟨EsLaw.Laws.LJCA.«a1», "", none⟩,
  words := "2. Se entenderá a estos efectos por Administraciones públicas: a) La Administración General del Estado. b) Las Administraciones de las Comunidades Autónomas. c) Las Entidades que integran la Administración local. d) Las Entidades de Derecho",
  evidence := Evidence.overlap ⟨EsLaw.Laws.LPACAP.«a2», "", none⟩ "administraciones públicas" "Materially divergent statutory definitions of 'administraciones públicas' (LJCA Artículo 1 vs LPACAP Artículo 2, LRJSP Artículo 2; lexical overlap 43%)",
  note := "Divergent definitions of 'administraciones públicas': LJCA Artículo 1 vs LPACAP Artículo 2, LRJSP Artículo 2",
  introducedBy := "BOE-A-1998-16718"
}
theorem f_252_04c0fcfdb82e_ok : f_252_04c0fcfdb82e.ok = true := by decide +kernel

/-- [conflictingDefinition] Divergent definitions of 'administraciones públicas': LJCA Artículo 1 vs LCSP Artículo 3 -/
noncomputable def f_253_8e15b41a5e79 : Fault := {
  id := "8e15b41a5e79",
  kind := .conflictingDefinition,
  site := ⟨EsLaw.Laws.LJCA.«a1», "", none⟩,
  words := "2. Se entenderá a estos efectos por Administraciones públicas: a) La Administración General del Estado. b) Las Administraciones de las Comunidades Autónomas. c) Las Entidades que integran la Administración local. d) Las Entidades de Derecho",
  evidence := Evidence.overlap ⟨EsLaw.Laws.LCSP.«a3», "", none⟩ "administraciones públicas" "Materially divergent statutory definitions of 'administraciones públicas' (LJCA Artículo 1 vs LCSP Artículo 3; lexical overlap 14%)",
  note := "Divergent definitions of 'administraciones públicas': LJCA Artículo 1 vs LCSP Artículo 3",
  introducedBy := "BOE-A-1998-16718"
}
theorem f_253_8e15b41a5e79_ok : f_253_8e15b41a5e79.ok = true := by decide +kernel

/-- [conflictingDefinition] Divergent definitions of 'administraciones públicas': LPACAP Artículo 2, LRJSP Artículo 2 vs LCSP Artículo 3 -/
noncomputable def f_254_2ad11dfdd02d : Fault := {
  id := "2ad11dfdd02d",
  kind := .conflictingDefinition,
  site := ⟨EsLaw.Laws.LPACAP.«a2», "", none⟩,
  words := "3. Tienen la consideración de Administraciones Públicas la Administración General del Estado, las Administraciones de las Comunidades Autónomas, las Entidades que integran la Administración Local, así como los organismos públicos y entidade",
  evidence := Evidence.overlap ⟨EsLaw.Laws.LCSP.«a3», "", none⟩ "administraciones públicas" "Materially divergent statutory definitions of 'administraciones públicas' (LPACAP Artículo 2, LRJSP Artículo 2 vs LCSP Artículo 3; lexical overlap 17%)",
  note := "Divergent definitions of 'administraciones públicas': LPACAP Artículo 2, LRJSP Artículo 2 vs LCSP Artículo 3",
  introducedBy := "BOE-A-2015-10565"
}
theorem f_254_2ad11dfdd02d_ok : f_254_2ad11dfdd02d.ok = true := by decide +kernel

/-- [conflictingDefinition] Divergent definitions of 'gasto deducible': RIRPF Artículo 13 vs IS Artículo 31 -/
noncomputable def f_255_f5a47fe61606 : Fault := {
  id := "f5a47fe61606",
  kind := .conflictingDefinition,
  site := ⟨EsLaw.Laws.RIRPF.«a13», "", none⟩,
  words := "Tendrán la consideración de gasto deducible para la determinación del rendimiento neto del capital inmobiliario todos los gastos necesarios para su obtención.",
  evidence := Evidence.overlap ⟨EsLaw.Laws.IS.«a31», "", none⟩ "gasto deducible" "Materially divergent statutory definitions of 'gasto deducible' (RIRPF Artículo 13 vs IS Artículo 31; lexical overlap 10%)",
  note := "Divergent definitions of 'gasto deducible': RIRPF Artículo 13 vs IS Artículo 31",
  introducedBy := "BOE-A-2020-16823"
}
theorem f_255_f5a47fe61606_ok : f_255_f5a47fe61606.ok = true := by decide +kernel

/-- [conflictingDefinition] Divergent definitions of 'valor de mercado': ISD Artículo 9, ITPAJD Artículo 10 vs IVA Artículo 79 -/
noncomputable def f_256_f3ee03f61b27 : Fault := {
  id := "f3ee03f61b27",
  kind := .conflictingDefinition,
  site := ⟨EsLaw.Laws.ISD.«a9», "", none⟩,
  words := "Se entenderá por valor de mercado el precio más probable por el cual podría venderse, entre partes independientes, un bien libre de cargas.",
  evidence := Evidence.overlap ⟨EsLaw.Laws.IVA.«a79», "", none⟩ "valor de mercado" "Materially divergent statutory definitions of 'valor de mercado' (ISD Artículo 9, ITPAJD Artículo 10 vs IVA Artículo 79; lexical overlap 11%)",
  note := "Divergent definitions of 'valor de mercado': ISD Artículo 9, ITPAJD Artículo 10 vs IVA Artículo 79",
  introducedBy := "BOE-A-2021-11473"
}
theorem f_256_f3ee03f61b27_ok : f_256_f3ee03f61b27.ok = true := by decide +kernel

/-- [conflictingDefinition] Divergent definitions of 'valor de mercado': ISD Artículo 9, ITPAJD Artículo 10 vs IS Artículo 17 -/
noncomputable def f_257_4b961f6dfa2f : Fault := {
  id := "4b961f6dfa2f",
  kind := .conflictingDefinition,
  site := ⟨EsLaw.Laws.ISD.«a9», "", none⟩,
  words := "Se entenderá por valor de mercado el precio más probable por el cual podría venderse, entre partes independientes, un bien libre de cargas.",
  evidence := Evidence.overlap ⟨EsLaw.Laws.IS.«a17», "", none⟩ "valor de mercado" "Materially divergent statutory definitions of 'valor de mercado' (ISD Artículo 9, ITPAJD Artículo 10 vs IS Artículo 17; lexical overlap 24%)",
  note := "Divergent definitions of 'valor de mercado': ISD Artículo 9, ITPAJD Artículo 10 vs IS Artículo 17",
  introducedBy := "BOE-A-2021-11473"
}
theorem f_257_4b961f6dfa2f_ok : f_257_4b961f6dfa2f.ok = true := by decide +kernel

/-- [conflictingDefinition] Divergent definitions of 'valor de mercado': ISD Artículo 9, ITPAJD Artículo 10 vs IS Artículo 18 -/
noncomputable def f_258_cc6aeb5800e5 : Fault := {
  id := "cc6aeb5800e5",
  kind := .conflictingDefinition,
  site := ⟨EsLaw.Laws.ISD.«a9», "", none⟩,
  words := "Se entenderá por valor de mercado el precio más probable por el cual podría venderse, entre partes independientes, un bien libre de cargas.",
  evidence := Evidence.overlap ⟨EsLaw.Laws.IS.«a18», "", none⟩ "valor de mercado" "Materially divergent statutory definitions of 'valor de mercado' (ISD Artículo 9, ITPAJD Artículo 10 vs IS Artículo 18; lexical overlap 23%)",
  note := "Divergent definitions of 'valor de mercado': ISD Artículo 9, ITPAJD Artículo 10 vs IS Artículo 18",
  introducedBy := "BOE-A-2021-11473"
}
theorem f_258_cc6aeb5800e5_ok : f_258_cc6aeb5800e5.ok = true := by decide +kernel

/-- [conflictingDefinition] Divergent definitions of 'valor de mercado': IVA Artículo 79 vs IS Artículo 17 -/
noncomputable def f_259_0a928563d58c : Fault := {
  id := "0a928563d58c",
  kind := .conflictingDefinition,
  site := ⟨EsLaw.Laws.IVA.«a79», "", none⟩,
  words := "Cuando no exista entrega de bienes o prestación de servicios comparable, se entenderá por valor de mercado: a) Con respecto a las entregas de bienes, un importe igual o superior al precio de adquisición de dichos bienes o bienes similares o",
  evidence := Evidence.overlap ⟨EsLaw.Laws.IS.«a17», "", none⟩ "valor de mercado" "Materially divergent statutory definitions of 'valor de mercado' (IVA Artículo 79 vs IS Artículo 17; lexical overlap 12%)",
  note := "Divergent definitions of 'valor de mercado': IVA Artículo 79 vs IS Artículo 17",
  introducedBy := "BOE-A-2022-5809"
}
theorem f_259_0a928563d58c_ok : f_259_0a928563d58c.ok = true := by decide +kernel

/-- [conflictingDefinition] Divergent definitions of 'valor de mercado': IVA Artículo 79 vs IS Artículo 18 -/
noncomputable def f_260_c520c8988e96 : Fault := {
  id := "c520c8988e96",
  kind := .conflictingDefinition,
  site := ⟨EsLaw.Laws.IVA.«a79», "", none⟩,
  words := "Cuando no exista entrega de bienes o prestación de servicios comparable, se entenderá por valor de mercado: a) Con respecto a las entregas de bienes, un importe igual o superior al precio de adquisición de dichos bienes o bienes similares o",
  evidence := Evidence.overlap ⟨EsLaw.Laws.IS.«a18», "", none⟩ "valor de mercado" "Materially divergent statutory definitions of 'valor de mercado' (IVA Artículo 79 vs IS Artículo 18; lexical overlap 12%)",
  note := "Divergent definitions of 'valor de mercado': IVA Artículo 79 vs IS Artículo 18",
  introducedBy := "BOE-A-2022-5809"
}
theorem f_260_c520c8988e96_ok : f_260_c520c8988e96.ok = true := by decide +kernel

noncomputable def provedFaults : List Fault := [f_003_21e14cf3e56a, f_004_cb1116f57349, f_005_4eacb6929de0, f_006_c6f3af87d630, f_007_3ac9268510eb, f_008_5d0bc01799b9, f_016_658eb4d6270a, f_017_d679fb43c924, f_018_83bdf6d51b73, f_022_76b623ffc94a, f_023_0ab63aa9d0ff, f_024_59a4aee0e5a5, f_025_45bf6cb10e40, f_026_d68d06ec2903, f_027_d5454906cc80, f_029_5e9d59e7d3eb, f_036_aea9b925f4ca, f_037_d3ee039b73c1, f_042_9e0a0c305a90, f_043_1c22b40cbd4e, f_049_4b20bc0904da, f_050_59d2bd48f6e5, f_051_955b6b99f712, f_052_0ea605977ad1, f_053_b2ae3dbac2ba, f_054_846a96bdf817, f_055_da7013584fe5, f_056_f84313b4b1e1, f_063_fe4f7e362f37, f_064_fe64d5d6e93e, f_065_d2cc8c944949, f_069_ae6d0071d2ab, f_070_be87f38d05dc, f_073_a3e2f2656db4, f_074_bd11b842f8fa]
noncomputable def recordedFaults : List Fault := [f_000_337e6834227d, f_001_33d2de6139ed, f_002_127abf6a6d4f, f_009_2574895425a3, f_010_de28c40c37d2, f_011_662137bd4ef6, f_012_140ce7ddb029, f_013_31e1dd0db2d3, f_014_2d717c65f799, f_015_c73fa00ac8ac, f_019_d26acf1353cd, f_020_b225134838db, f_021_5ee5048ca7d5, f_028_c0ec13e8c408, f_030_b542dc702100, f_031_30fe5ac54292, f_032_c852eeb6d09f, f_033_1200eb9de6ea, f_034_568fc8fdcc74, f_035_0eb7e4f00905, f_038_d12c0f4d0d46, f_039_ac2b43cfa13f, f_040_dc62195224e2, f_041_920183e61793, f_044_0d9be2bec5cd, f_045_d094adc4e0e8, f_046_3f9636028bf9, f_047_afcfb9255fb0, f_048_f313ef3dd02b, f_057_4d7df972dd3d, f_058_895724a571fd, f_059_925f39007f0e, f_060_ce97d14b190e, f_061_631c186dc99a, f_062_f9f52f8a57f6, f_066_84bc9392d227, f_067_79b22a4efb5d, f_068_d649aaf43673, f_071_f7555e2438fc, f_072_7986cf456f4b, f_075_056ccfff3fc2, f_076_fd1f00f4a63a, f_077_190e46dce327, f_078_67f308abe360, f_079_8280505a1ec7, f_080_0ad367244a18, f_081_b49f52a876bc, f_082_a248e868e85f, f_083_c06c94190e5c, f_084_1c833cd9d093, f_085_475b5e99254a, f_086_fd675b8e43a4, f_087_32c462cc8ac6, f_088_cceb9faa4f56, f_089_3811ffb6d95e, f_090_5170bd759ad4, f_091_a2e042b59eb2, f_092_a195255ec1cb, f_093_50e5fa8794df, f_094_6a30c7f600a9, f_095_3d794dfba08c, f_096_57fa2872f6e3, f_097_dd8c3750a22c, f_098_f31f6b13ac20, f_099_f3566760fdeb, f_100_0e20af789d5d, f_101_312dceb6a2d7, f_102_c2cf5f345cae, f_103_935dc3375f0c, f_104_0ca956bd9973, f_105_f40bfd821e6c, f_106_72f41a9df3c3, f_107_f8c3ff229617, f_108_341d5186e8e3, f_109_f384f4522ee0, f_110_b375d6152dfc, f_111_39c16df2ae23, f_112_fce0ee50469b, f_113_dd71eee3eece, f_114_551fbc3f0683, f_115_087837646a59, f_116_c718b923f5fc, f_117_c4dc212fa82f, f_118_19edd9f0a4f4, f_119_85b2d1931b5a, f_120_093b4c051b7e, f_121_0aa45861f738, f_122_14e2e4db6dc2, f_123_06d954380b9d, f_124_26a570a34505, f_125_3079abd28394, f_126_17845faeaaa3, f_127_311dd83a2d0c, f_128_b123a70b5a70, f_129_8d7acbc75d54, f_130_864b086c0580, f_131_ca5a62ab51e5, f_132_8e569a06e7f0, f_133_21310ee64063, f_134_73859bb9f027, f_135_e1a9659c8b42, f_136_7d506583b9f6, f_137_57212c771504, f_138_11c01dcd5bd6, f_139_003f0873cbc9, f_140_9e2acb387ac2, f_141_bc75494efc7b, f_142_23ce263399c1, f_143_da0003e46997, f_144_95442098190a, f_145_831200461b2f, f_146_3c0d37849ce7, f_147_798881ff04e9, f_148_90c98544da0b, f_149_da5917f8c8c1, f_150_14ad590ada1b, f_151_64f01558818d, f_152_ce44904dfe06, f_153_81dfda1083f1, f_154_a25897b55ec4, f_155_1fbb7eb5ab19, f_156_a4ed9675b590, f_157_3a4fe4ce32ac, f_158_adb372900c2c, f_159_d5408746b519, f_160_3d7eb717949a, f_161_74959add6f15, f_162_489bdeb9da8f, f_163_bb4a03665444, f_164_865678c92a70, f_165_b5505429da90, f_166_8771d13d81e6, f_167_9275b90f2fb9, f_168_3c271b69b701, f_169_982bdd22c13c, f_170_b64147534c60, f_171_5972428f8c26, f_172_8eaeaedd4d97, f_173_37e50f03681c, f_174_d0a2c6054dbf, f_175_2fa8c7236bee, f_176_a1d46e41ef3b, f_177_3ce007f70436, f_178_ed02a5f37711, f_179_6b937ad0eb54, f_180_efb4685bcd90, f_181_e6b554d5453a, f_182_1249d2b30adf, f_183_4281eeacc1d6, f_184_346f6ab78a50, f_185_45142bd62918, f_186_ae7004d45d8b, f_187_9a873f178190, f_188_7657f69a5b86, f_189_904f38032bc9, f_190_c4ff277ce2f5, f_191_c28e006286c1, f_192_8ba72d054704, f_193_fff0617db24d, f_194_ed0028991b2b, f_195_db408e50a593, f_196_2c068a87a19b, f_197_9520feb0d1ef, f_198_af511135819e, f_199_37c508f78f76, f_200_a0da5c342091, f_201_fc5a8b7173ce, f_202_8aa20ab94920, f_203_1b3e79a209d9, f_204_cc08fc0a283f, f_205_0adff2245360, f_206_96fb78929691, f_207_edc883211572, f_208_3e5a790c2c12, f_209_479a81b82528, f_210_e6aac07d6693, f_211_557c2d710c3c, f_212_2b90915dd9a1, f_213_bf82db757df5, f_214_8f15fc2b5850, f_215_47c7d98e3dac, f_216_b7bf707cbd9c, f_217_7defdd3d4635, f_218_b51f3ba4b517, f_219_2934f527c3cb, f_220_1ae67728d2ae, f_221_049313b76f6a, f_222_c3071219d332, f_223_bb98d0bb11f8, f_224_d703f86844ad, f_225_677dc78fed68, f_226_8a2d07e16659, f_227_07e93bba7478, f_228_9a0f98095cc4, f_229_4fcca13f439b, f_230_42868177b585, f_231_846f8b4d3526, f_232_2e14d183d69c, f_233_dfbdc8d82323, f_234_d5918626fa63, f_235_c62b4229ea2b, f_236_4e442b01069b, f_237_767eaaf8c200, f_238_f2f725d63b3c, f_239_e7d09e3455da, f_240_1aaf51eb7520, f_241_e0c7d69fe930, f_242_33daecf9d3bf, f_243_ba4f3ab1b685, f_244_3e4407a3e455, f_245_eca198dbef0d, f_246_33673b1c3cde, f_247_e5e32e489eb3, f_248_d145e7c9af84, f_249_819f8105f867, f_250_65f1a1a69528, f_251_487944378c6a, f_252_04c0fcfdb82e, f_253_8e15b41a5e79, f_254_2ad11dfdd02d, f_255_f5a47fe61606, f_256_f3ee03f61b27, f_257_4b961f6dfa2f, f_258_cc6aeb5800e5, f_259_0a928563d58c, f_260_c520c8988e96]
noncomputable def allFaults : List Fault := provedFaults ++ recordedFaults

theorem proved_are_proved : provedFaults.all (fun f => f.evidence.proves) = true := by decide +kernel
theorem recorded_are_not_proved : recordedFaults.all (fun f => !f.evidence.proves) = true := by decide +kernel
theorem counts : provedFaults.length = 35 ∧ recordedFaults.length = 226 := by decide +kernel

end EsLaw.Faults
