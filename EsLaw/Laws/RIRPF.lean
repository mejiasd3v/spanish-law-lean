import EsLaw.Kernel.Basic
import EsLaw.Kernel.Index

/-! Real Decreto 439/2007, de 30 de marzo, por el que se aprueba el Reglamento del Impuesto sobre la Renta de las Personas Físicas y se modifica el Reglamento de Planes y Fondos de Pensiones, aprobado por Real Decreto 304/2004, de 20 de febrero. (BOE-A-2007-6820)
ELI: https://www.boe.es/eli/es/rd/2007/03/30/439
BOE consolidated text last updated: 2026-11-25.
Texto consolidado de carácter meramente informativo; only the BOE gazette edition is official.
Generated from official BOE Open Data consolidated XML. -/

namespace EsLaw.Laws.RIRPF
open EsLaw

/-- [RD aprobatorio] Artículo único (BOE block `aunico`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «rd_aunico» : Sec := ⟨"BOE-A-2007-6820/rd_aunico", .inForce, []⟩

/-- [RD aprobatorio] Disposición adicional única (BOE block `daunica`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «rd_da» : Sec := ⟨"BOE-A-2007-6820/rd_da", .inForce, []⟩

/-- [RD aprobatorio] Disposición transitoria primera (BOE block `dtprimera`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «rd_dt1» : Sec := ⟨"BOE-A-2007-6820/rd_dt1", .inForce, []⟩

/-- [RD aprobatorio] Disposición transitoria segunda (BOE block `dtsegunda`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «rd_dt2» : Sec := ⟨"BOE-A-2007-6820/rd_dt2", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- [RD aprobatorio] Disposición transitoria tercera (BOE block `dttercera`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «rd_dt3» : Sec := ⟨"BOE-A-2007-6820/rd_dt3", .inForce, []⟩

/-- [RD aprobatorio] Disposición derogatoria única (BOE block `ddunica`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «rd_dd» : Sec := ⟨"BOE-A-2007-6820/rd_dd", .inForce, [("1", .inForce), ("1/1º", .inForce), ("1/2º", .inForce), ("2", .inForce)]⟩

/-- [RD aprobatorio] Disposición final primera (BOE block `dfprimera`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «rd_df1» : Sec := ⟨"BOE-A-2007-6820/rd_df1", .inForce, [("Uno", .inForce), ("Dos", .inForce), ("Dos/1", .inForce), ("Dos/1/a", .inForce), ("Dos/1/b", .inForce), ("Dos/1/c", .inForce), ("Dos/2", .inForce), ("Dos/3", .inForce), ("Dos/3/a", .inForce), ("Dos/3/b", .inForce), ("Dos/3/c", .inForce), ("Tres", .inForce), ("Tres/a", .inForce), ("Tres/a/1º", .inForce), ("Tres/a/2º", .inForce), ("Tres/b", .inForce), ("Tres/c", .inForce), ("Tres/d", .inForce), ("Cuatro", .inForce), ("Cuatro/1", .inForce), ("Cuatro/1/a", .inForce), ("Cuatro/1/b", .inForce), ("Cuatro/1/c", .inForce), ("Cuatro/1/d", .inForce), ("Cuatro/2", .inForce), ("Cuatro/3", .inForce), ("Cuatro/4", .inForce), ("Cuatro/5", .inForce), ("Cuatro/6", .inForce), ("Cinco", .inForce), ("Cinco/1", .inForce), ("Cinco/2", .inForce), ("Cinco/3", .inForce), ("Cinco/3/a", .inForce), ("Cinco/3/b", .inForce), ("Cinco/3/c", .inForce), ("Cinco/4", .inForce), ("Cinco/5", .inForce), ("Cinco/6", .inForce), ("Cinco/6/a", .inForce), ("Cinco/6/b", .inForce), ("Cinco/6/c", .inForce), ("Cinco/6/d", .inForce), ("Seis", .inForce), ("Seis/a", .inForce), ("Seis/b", .inForce), ("Seis/c", .inForce), ("Seis/d", .inForce), ("Seis/e", .inForce), ("Seis/f", .inForce), ("Siete", .inForce), ("Ocho", .inForce), ("Nueve", .inForce), ("Diez", .inForce), ("Once", .inForce), ("Doce", .inForce), ("Doce/1", .inForce), ("Doce/2", .inForce), ("Doce/3", .inForce), ("Doce/4", .inForce), ("Doce/5", .inForce), ("Doce/6", .inForce), ("Doce/7", .inForce), ("Doce/8", .inForce), ("Trece", .inForce), ("Trece/1", .inForce), ("Trece/2", .inForce), ("Trece/3", .inForce), ("Catorce", .inForce), ("Quince", .inForce), ("Quince/a", .inForce), ("Quince/b", .inForce), ("Quince/c", .inForce), ("Quince/d", .inForce), ("Quince/e", .inForce), ("Quince/f", .inForce), ("Quince/g", .inForce), ("Quince/h", .inForce), ("Quince/i", .inForce), ("Dieciséis", .inForce), ("Dieciséis/1", .inForce), ("Dieciséis/2", .inForce), ("Dieciséis/3", .inForce), ("Diecisiete", .inForce), ("Dieciocho", .inForce), ("Dieciocho/a", .inForce), ("Dieciocho/b", .inForce)]⟩

/-- [RD aprobatorio] Disposición final segunda (BOE block `dfsegunda`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «rd_df2» : Sec := ⟨"BOE-A-2007-6820/rd_df2", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 1 (BOE block `a1`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a1» : Sec := ⟨"BOE-A-2007-6820/a1", .inForce, []⟩

/-- Artículo 2 (BOE block `a2`, introduced by `BOE-A-2017-15842`) -/
noncomputable def «a2» : Sec := ⟨"BOE-A-2007-6820/a2", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("2/1º", .inForce), ("2/2º", .inForce), ("2/3º", .inForce)]⟩

/-- Artículo 3 (BOE block `a3`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a3» : Sec := ⟨"BOE-A-2007-6820/a3", .inForce, [("1", .inForce), ("2", .inForce), ("2/1º", .inForce), ("2/2º", .inForce), ("2/3º", .inForce), ("2/3º/a", .inForce), ("2/3º/b", .inForce), ("2/3º/c", .inForce), ("2/4º", .inForce), ("2/4º/a", .inForce), ("2/4º/b", .inForce), ("3", .inForce)]⟩

/-- Artículo 4 (BOE block `a4`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a4» : Sec := ⟨"BOE-A-2007-6820/a4", .inForce, [("a", .inForce), ("b", .inForce)]⟩

/-- Artículo 5 (BOE block `a5`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a5» : Sec := ⟨"BOE-A-2007-6820/a5", .inForce, [("a", .inForce), ("b", .inForce)]⟩

/-- Artículo 6 (BOE block `a6`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a6» : Sec := ⟨"BOE-A-2007-6820/a6", .inForce, [("1", .inForce), ("1/1º", .inForce), ("1/2º", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 7 (BOE block `a7`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a7» : Sec := ⟨"BOE-A-2007-6820/a7", .inForce, [("1", .inForce), ("2", .inForce), ("2/1º", .inForce), ("2/2º", .inForce), ("2/3º", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 8 (BOE block `a8`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a8» : Sec := ⟨"BOE-A-2007-6820/a8", .inForce, []⟩

/-- Artículo 9 (BOE block `a9`, introduced by `BOE-A-2023-16461`) -/
noncomputable def «a9» : Sec := ⟨"BOE-A-2007-6820/a9", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/a/1º", .inForce), ("3/a/2º", .inForce), ("3/b", .inForce), ("3/b/1º", .inForce), ("3/b/2º", .inForce), ("3/b/3º", .inForce), ("3/b/4º", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 10 (BOE block `a10`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a10» : Sec := ⟨"BOE-A-2007-6820/a10", .inForce, []⟩

/-- Artículo 11 (BOE block `a11`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a11» : Sec := ⟨"BOE-A-2007-6820/a11", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 12 (BOE block `a12`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a12» : Sec := ⟨"BOE-A-2007-6820/a12", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("1/e", .inForce), ("1/f", .inForce), ("1/g", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 13 (BOE block `a13`, introduced by `BOE-A-2020-16823`) -/
noncomputable def «a13» : Sec := ⟨"BOE-A-2007-6820/a13", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce), ("d", .inForce), ("e", .inForce), ("e/1º", .inForce), ("e/2º", .inForce), ("f", .inForce), ("g", .inForce), ("h", .inForce)]⟩

/-- Artículo 14 (BOE block `a14`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a14» : Sec := ⟨"BOE-A-2007-6820/a14", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce)]⟩

/-- Artículo 15 (BOE block `a15`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a15» : Sec := ⟨"BOE-A-2007-6820/a15", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce)]⟩

/-- Artículo 16 (BOE block `a16`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a16» : Sec := ⟨"BOE-A-2007-6820/a16", .suppressed, []⟩

/-- Artículo 17 (BOE block `a17`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a17» : Sec := ⟨"BOE-A-2007-6820/a17", .inForce, []⟩

/-- Artículo 18 (BOE block `a18`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a18» : Sec := ⟨"BOE-A-2007-6820/a18", .inForce, []⟩

/-- Artículo 19 (BOE block `a19`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a19» : Sec := ⟨"BOE-A-2007-6820/a19", .inForce, [("1º", .inForce), ("2º", .inForce)]⟩

/-- Artículo 20 (BOE block `a20`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a20» : Sec := ⟨"BOE-A-2007-6820/a20", .inForce, []⟩

/-- Artículo 21 (BOE block `a21`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a21» : Sec := ⟨"BOE-A-2007-6820/a21", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce)]⟩

/-- Artículo 22 (BOE block `a22`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a22» : Sec := ⟨"BOE-A-2007-6820/a22", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("2/1º", .inForce), ("2/2º", .inForce), ("3", .inForce), ("4", .inForce), ("4/a", .inForce), ("4/b", .inForce), ("4/c", .inForce), ("4/d", .inForce), ("4/e", .inForce)]⟩

/-- Artículo 23 (BOE block `a23`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a23» : Sec := ⟨"BOE-A-2007-6820/a23", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 24 (BOE block `a24`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a24» : Sec := ⟨"BOE-A-2007-6820/a24", .inForce, []⟩

/-- Artículo 25 (BOE block `a25`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a25» : Sec := ⟨"BOE-A-2007-6820/a25", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce), ("d", .inForce)]⟩

/-- Artículo 26 (BOE block `a26`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a26» : Sec := ⟨"BOE-A-2007-6820/a26", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 27 (BOE block `a27`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a27» : Sec := ⟨"BOE-A-2007-6820/a27", .inForce, [("1", .inForce), ("1/1º", .inForce), ("1/2º", .inForce), ("2", .inForce)]⟩

/-- Artículo 28 (BOE block `a28`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a28» : Sec := ⟨"BOE-A-2007-6820/a28", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 29 (BOE block `a29`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a29» : Sec := ⟨"BOE-A-2007-6820/a29", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 30 (BOE block `a30`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a30» : Sec := ⟨"BOE-A-2007-6820/a30", .inForce, [("1ª", .inForce), ("2ª", .inForce)]⟩

/-- Artículo 31 (BOE block `a31`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a31» : Sec := ⟨"BOE-A-2007-6820/a31", .inForce, [("1", .inForce), ("1/1º", .inForce), ("1/2º", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 32 (BOE block `a32`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a32» : Sec := ⟨"BOE-A-2007-6820/a32", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce)]⟩

/-- Artículo 33 (BOE block `a33`, introduced by `BOE-A-2026-24701`) -/
noncomputable def «a33» : Sec := ⟨"BOE-A-2007-6820/a33", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 34 (BOE block `a34`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a34» : Sec := ⟨"BOE-A-2007-6820/a34", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 35 (BOE block `a35`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a35» : Sec := ⟨"BOE-A-2007-6820/a35", .inForce, []⟩

/-- Artículo 36 (BOE block `a36`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a36» : Sec := ⟨"BOE-A-2007-6820/a36", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 37 (BOE block `a37`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a37» : Sec := ⟨"BOE-A-2007-6820/a37", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("4/1º", .inForce), ("4/2º", .inForce), ("4/3º", .inForce), ("5", .inForce)]⟩

/-- Artículo 38 (BOE block `a38`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a38» : Sec := ⟨"BOE-A-2007-6820/a38", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 39 (BOE block `a39`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a39» : Sec := ⟨"BOE-A-2007-6820/a39", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 40 (BOE block `a40`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a40» : Sec := ⟨"BOE-A-2007-6820/a40", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 41 (BOE block `a41`, introduced by `BOE-A-2013-12771`) -/
noncomputable def «a41» : Sec := ⟨"BOE-A-2007-6820/a41", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Artículo 41 bis (BOE block `a41bis`, introduced by `BOE-A-2026-20823`) -/
noncomputable def «a41bis» : Sec := ⟨"BOE-A-2007-6820/a41bis", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 42 (BOE block `a42`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a42» : Sec := ⟨"BOE-A-2007-6820/a42", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Artículo 43 (BOE block `a43`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a43» : Sec := ⟨"BOE-A-2007-6820/a43", .inForce, [("1", .inForce), ("1/1º", .inForce), ("1/2º", .inForce), ("2", .inForce), ("2/1º", .inForce), ("2/2º", .inForce), ("2/3º", .inForce)]⟩

/-- Artículo 44 (BOE block `a44`, introduced by `BOE-A-2017-15842`) -/
noncomputable def «a44» : Sec := ⟨"BOE-A-2007-6820/a44", .inForce, []⟩

/-- Artículo 45 (BOE block `a45`, introduced by `BOE-A-2017-15842`) -/
noncomputable def «a45» : Sec := ⟨"BOE-A-2007-6820/a45", .inForce, [("1", .inForce), ("1/1º", .inForce), ("1/2º", .inForce), ("2", .inForce), ("2/1º", .inForce), ("2/2º", .inForce), ("2/2º/a", .inForce), ("2/2º/b", .inForce), ("2/2º/c", .inForce), ("2/2º/d", .inForce), ("2/2º/e", .inForce)]⟩

/-- Artículo 46 (BOE block `a46`, introduced by `BOE-A-2017-15842`) -/
noncomputable def «a46» : Sec := ⟨"BOE-A-2007-6820/a46", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 46 bis (BOE block `a46bis`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a46bis» : Sec := ⟨"BOE-A-2007-6820/a46bis", .inForce, [("1", .inForce), ("1/1º", .inForce), ("1/2º", .inForce), ("1/3º", .inForce), ("1/4º", .inForce), ("1/5º", .inForce), ("1/6º", .inForce), ("1/6º/a", .inForce), ("1/6º/b", .inForce), ("2", .inForce)]⟩

/-- Artículo 47 (BOE block `a47`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a47» : Sec := ⟨"BOE-A-2007-6820/a47", .inForce, []⟩

/-- Artículo 48 (BOE block `a48`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a48» : Sec := ⟨"BOE-A-2007-6820/a48", .inForce, []⟩

/-- Artículo 48 bis (BOE block `a48bis`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a48bis» : Sec := ⟨"BOE-A-2007-6820/a48bis", .inForce, [("1º", .inForce), ("2º", .inForce), ("3º", .inForce)]⟩

/-- Artículo 49 (BOE block `a49`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a49» : Sec := ⟨"BOE-A-2007-6820/a49", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 50 (BOE block `a50`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a50» : Sec := ⟨"BOE-A-2007-6820/a50", .inForce, []⟩

/-- Artículo 51 (BOE block `a51`, introduced by `BOE-A-2022-23042`) -/
noncomputable def «a51» : Sec := ⟨"BOE-A-2007-6820/a51", .inForce, []⟩

/-- Artículo 52 (BOE block `a52`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a52» : Sec := ⟨"BOE-A-2007-6820/a52", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce)]⟩

/-- Artículo 53 (BOE block `a53`, introduced by `BOE-A-2017-15842`) -/
noncomputable def «a53» : Sec := ⟨"BOE-A-2007-6820/a53", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 54 (BOE block `a54`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a54» : Sec := ⟨"BOE-A-2007-6820/a54", .repealed, [("1", .repealed), ("2", .repealed), ("3", .repealed), ("4", .repealed)]⟩

/-- Artículo 55 (BOE block `a55`, introduced by `BOE-A-2008-8997`) -/
noncomputable def «a55» : Sec := ⟨"BOE-A-2007-6820/a55", .repealed, [("1", .repealed), ("1/1º", .repealed), ("1/2º", .repealed), ("2", .repealed), ("2/a", .repealed), ("2/b", .repealed), ("2/c", .repealed), ("3", .repealed), ("4", .repealed), ("5", .repealed), ("5/a", .repealed), ("5/b", .repealed)]⟩

/-- Artículo 56 (BOE block `a56`, introduced by `BOE-A-2010-20141`) -/
noncomputable def «a56» : Sec := ⟨"BOE-A-2007-6820/a56", .repealed, [("1", .repealed), ("2", .repealed), ("2/a", .repealed), ("2/b", .repealed), ("2/c", .repealed), ("3", .repealed), ("4", .repealed)]⟩

/-- Artículo 57 (BOE block `a57`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a57» : Sec := ⟨"BOE-A-2007-6820/a57", .repealed, [("1", .repealed), ("2", .repealed)]⟩

/-- Artículo 58 (BOE block `a58`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a58» : Sec := ⟨"BOE-A-2007-6820/a58", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce)]⟩

/-- Artículo 59 (BOE block `a59`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a59» : Sec := ⟨"BOE-A-2007-6820/a59", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce)]⟩

/-- Artículo 60 (BOE block `a60`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a60» : Sec := ⟨"BOE-A-2007-6820/a60", .inForce, [("1", .inForce), ("2", .inForce), ("2/1ª", .inForce), ("2/2ª", .inForce), ("2/3ª", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("5/1º", .inForce), ("5/1º/a", .inForce), ("5/1º/b", .inForce), ("5/1º/c", .inForce), ("5/2º", .inForce), ("5/3º", .inForce), ("5/4º", .inForce)]⟩

/-- Artículo 60 bis (BOE block `a60bis`, introduced by `BOE-A-2018-17601`) -/
noncomputable def «a60bis» : Sec := ⟨"BOE-A-2007-6820/a60bis", .inForce, [("1", .inForce), ("2", .inForce), ("2/1ª", .inForce), ("2/2ª", .inForce), ("2/3ª", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("3/d", .inForce), ("4", .inForce), ("4/1º", .inForce), ("4/1º/a", .inForce), ("4/1º/b", .inForce), ("4/1º/c", .inForce), ("4/2º", .inForce), ("4/3º", .inForce), ("4/4º", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce), ("5/c", .inForce), ("5/d", .inForce), ("6", .inForce)]⟩

/-- Artículo 61 (BOE block `a61`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a61» : Sec := ⟨"BOE-A-2007-6820/a61", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("3/A", .inForce), ("3/A/1º", .inForce), ("3/A/1º/a", .inForce), ("3/A/1º/b", .inForce), ("3/A/2º", .inForce), ("3/A/2º/a", .inForce), ("3/A/2º/b", .inForce), ("3/A/2º/c", .inForce), ("3/A/2º/d", .inForce), ("3/B", .inForce), ("3/C", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 62 (BOE block `a62`, introduced by `BOE-A-2023-8576`) -/
noncomputable def «a62» : Sec := ⟨"BOE-A-2007-6820/a62", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 63 (BOE block `a63`, introduced by `BOE-A-2013-12771`) -/
noncomputable def «a63» : Sec := ⟨"BOE-A-2007-6820/a63", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("4/a", .inForce), ("4/b", .inForce), ("4/c", .inForce)]⟩

/-- Artículo 64 (BOE block `a64`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a64» : Sec := ⟨"BOE-A-2007-6820/a64", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 65 (BOE block `a65`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a65» : Sec := ⟨"BOE-A-2007-6820/a65", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 66 (BOE block `a66`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a66» : Sec := ⟨"BOE-A-2007-6820/a66", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 67 (BOE block `a67`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a67» : Sec := ⟨"BOE-A-2007-6820/a67", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/e", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 67 bis (BOE block `a6-2`, introduced by `BOE-A-2024-1771`) -/
noncomputable def «a67bis» : Sec := ⟨"BOE-A-2007-6820/a67bis", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("4/a", .inForce), ("4/b", .inForce), ("4/c", .inForce), ("5", .inForce)]⟩

/-- Artículo 68 (BOE block `a68`, introduced by `BOE-A-2018-17601`) -/
noncomputable def «a68» : Sec := ⟨"BOE-A-2007-6820/a68", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("4", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce), ("5/c", .inForce), ("5/d", .inForce), ("6", .inForce), ("7", .inForce), ("8", .inForce), ("9", .inForce), ("10", .inForce)]⟩

/-- Artículo 69 (BOE block `a69`, introduced by `BOE-A-2026-20823`) -/
noncomputable def «a69» : Sec := ⟨"BOE-A-2007-6820/a69", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("1/e", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("3/d", .inForce), ("3/e", .inForce), ("3/f", .inForce), ("3/g", .inForce), ("4", .inForce), ("4/a", .inForce), ("4/b", .inForce), ("4/c", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce), ("5/c", .inForce), ("5/d", .inForce), ("6", .inForce), ("6/a", .inForce), ("6/b", .inForce), ("6/c", .inForce), ("7", .inForce), ("7/a", .inForce), ("7/b", .inForce), ("8", .inForce), ("8/a", .inForce), ("8/b", .inForce), ("8/c", .inForce), ("8/d", .inForce), ("9", .inForce), ("9/a", .inForce), ("9/b", .inForce), ("9/c", .inForce), ("9/d", .inForce), ("9/e", .inForce), ("10", .inForce)]⟩

/-- Artículo 70 (BOE block `a70`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a70» : Sec := ⟨"BOE-A-2007-6820/a70", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/b/1º", .inForce), ("1/b/2º", .inForce), ("1/b/3º", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("1/e", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 71 (BOE block `a71`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a71» : Sec := ⟨"BOE-A-2007-6820/a71", .inForce, []⟩

/-- Artículo 72 (BOE block `a72`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a72» : Sec := ⟨"BOE-A-2007-6820/a72", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 73 (BOE block `a73`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a73» : Sec := ⟨"BOE-A-2007-6820/a73", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 74 (BOE block `a74`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a74» : Sec := ⟨"BOE-A-2007-6820/a74", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 75 (BOE block `a75`, introduced by `BOE-A-2026-20823`) -/
noncomputable def «a75» : Sec := ⟨"BOE-A-2007-6820/a75", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("3/d", .inForce), ("3/e", .inForce), ("3/e/1º", .inForce), ("3/e/2º", .inForce), ("3/e/1º", .inForce), ("3/e/2º", .inForce), ("3/f", .inForce), ("3/g", .inForce), ("3/g/1º", .inForce), ("3/g/2º", .inForce), ("3/g/3º", .inForce), ("3/h", .inForce), ("3/i", .inForce), ("3/j", .inForce), ("3/j/1º", .inForce), ("3/j/2º", .inForce), ("3/k", .inForce), ("4", .inForce)]⟩

/-- Artículo 76 (BOE block `a76`, introduced by `BOE-A-2026-20823`) -/
noncomputable def «a76» : Sec := ⟨"BOE-A-2007-6820/a76", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("1/d/1º", .inForce), ("1/d/2º", .inForce), ("1/d/3º", .inForce), ("1/d/4º", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/b/1º", .inForce), ("2/b/2º", .inForce), ("2/b/3º", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/d/1º", .inForce), ("2/d/2º", .inForce), ("2/d/3º", .inForce), ("2/d/4º", .inForce), ("2/d/5º", .inForce), ("2/e", .inForce), ("2/f", .inForce), ("2/g", .inForce), ("2/g/1º", .inForce), ("2/g/2º", .inForce), ("2/g/3º", .inForce), ("2/g/4º", .inForce), ("2/h", .inForce), ("2/i", .inForce)]⟩

/-- Artículo 77 (BOE block `a77`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a77» : Sec := ⟨"BOE-A-2007-6820/a77", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 78 (BOE block `a78`, introduced by `BOE-A-2017-15842`) -/
noncomputable def «a78» : Sec := ⟨"BOE-A-2007-6820/a78", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 79 (BOE block `a79`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a79» : Sec := ⟨"BOE-A-2007-6820/a79", .inForce, []⟩

/-- Artículo 80 (BOE block `a80`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a80» : Sec := ⟨"BOE-A-2007-6820/a80", .inForce, [("1", .inForce), ("1/1º", .inForce), ("1/2º", .inForce), ("1/3º", .inForce), ("1/4º", .inForce), ("1/5º", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce)]⟩

/-- Artículo 81 (BOE block `a81`, introduced by `BOE-A-2024-2249`) -/
noncomputable def «a81» : Sec := ⟨"BOE-A-2007-6820/a81", .inForce, [("1", .inForce), ("1/1ª", .inForce), ("1/2ª", .inForce), ("1/3ª", .inForce), ("1/3ª/a", .inForce), ("1/3ª/b", .inForce), ("1/3ª/c", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 82 (BOE block `a82`, introduced by `BOE-A-2014-12730`) -/
noncomputable def «a82» : Sec := ⟨"BOE-A-2007-6820/a82", .inForce, [("1ª", .inForce), ("2ª", .inForce), ("3ª", .inForce), ("4ª", .inForce), ("5ª", .inForce)]⟩

/-- Artículo 83 (BOE block `a83`, introduced by `BOE-A-2024-2249`) -/
noncomputable def «a83» : Sec := ⟨"BOE-A-2007-6820/a83", .inForce, [("1", .inForce), ("2", .inForce), ("2/1ª", .inForce), ("2/2ª", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("3/d", .inForce), ("3/d/1º", .inForce), ("3/d/2º", .inForce), ("3/d/3º", .inForce), ("3/e", .inForce), ("3/f", .inForce)]⟩

/-- Artículo 84 (BOE block `a84`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a84» : Sec := ⟨"BOE-A-2007-6820/a84", .inForce, [("1º", .inForce), ("2º", .inForce)]⟩

/-- Artículo 85 (BOE block `a85`, introduced by `BOE-A-2026-24120`) -/
noncomputable def «a85» : Sec := ⟨"BOE-A-2007-6820/a85", .inForce, [("1", .inForce), ("1/1º", .inForce), ("1/2º", .inForce), ("2", .inForce), ("2/1º", .inForce), ("2/2º", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("4", .inForce)]⟩

/-- Artículo 85 bis (BOE block `a85bis`, introduced by `BOE-A-2014-12730`) -/
noncomputable def «a85bis» : Sec := ⟨"BOE-A-2007-6820/a85bis", .suppressed, []⟩

/-- Artículo 86 (BOE block `a86`, introduced by `BOE-A-2023-2023`) -/
noncomputable def «a86» : Sec := ⟨"BOE-A-2007-6820/a86", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 87 (BOE block `a87`, introduced by `BOE-A-2021-17046`) -/
noncomputable def «a87» : Sec := ⟨"BOE-A-2007-6820/a87", .inForce, [("1", .inForce), ("2", .inForce), ("2/1º", .inForce), ("2/2º", .inForce), ("2/3º", .inForce), ("2/4º", .inForce), ("2/5º", .inForce), ("2/6º", .inForce), ("2/7º", .inForce), ("2/8º", .inForce), ("2/9º", .inForce), ("2/10º", .inForce), ("2/11º", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Artículo 88 (BOE block `a88`, introduced by `BOE-A-2013-12771`) -/
noncomputable def «a88» : Sec := ⟨"BOE-A-2007-6820/a88", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce)]⟩

/-- Artículo 89 (BOE block `a89`, introduced by `BOE-A-2014-12730`) -/
noncomputable def «a89» : Sec := ⟨"BOE-A-2007-6820/a89", .inForce, [("A", .inForce), ("A/1", .inForce), ("A/1/a", .inForce), ("A/1/b", .inForce), ("A/1/c", .inForce), ("A/1/d", .inForce), ("A/2", .inForce), ("A/2/a", .inForce), ("A/2/b", .inForce), ("A/2/c", .inForce), ("A/3", .inForce), ("A/4", .inForce), ("A/4/a", .inForce), ("A/4/b", .inForce), ("A/4/c", .inForce), ("B", .inForce), ("B/1", .inForce), ("B/2", .inForce), ("B/3", .inForce), ("B/4", .inForce), ("B/5", .inForce)]⟩

/-- Artículo 90 (BOE block `a90`, introduced by `BOE-A-2018-17601`) -/
noncomputable def «a90» : Sec := ⟨"BOE-A-2007-6820/a90", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 91 (BOE block `a91`, introduced by `BOE-A-2013-13759`) -/
noncomputable def «a91» : Sec := ⟨"BOE-A-2007-6820/a91", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 92 (BOE block `a92`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a92» : Sec := ⟨"BOE-A-2007-6820/a92", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 93 (BOE block `a93`, introduced by `BOE-A-2026-20823`) -/
noncomputable def «a93» : Sec := ⟨"BOE-A-2007-6820/a93", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("7", .inForce)]⟩

/-- Artículo 94 (BOE block `a94`, introduced by `BOE-A-2026-20823`) -/
noncomputable def «a94» : Sec := ⟨"BOE-A-2007-6820/a94", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 95 (BOE block `a95`, introduced by `BOE-A-2023-2023`) -/
noncomputable def «a95» : Sec := ⟨"BOE-A-2007-6820/a95", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/b/1º", .inForce), ("2/b/2º", .inForce), ("2/b/3º", .inForce), ("3", .inForce), ("4", .inForce), ("4/1º", .inForce), ("4/2º", .inForce), ("4/2º/a", .inForce), ("4/2º/b", .inForce), ("4/2º/c", .inForce), ("5", .inForce), ("6", .inForce), ("6/1º", .inForce), ("6/2º", .inForce), ("6/3º", .inForce), ("6/3º/a", .inForce), ("6/3º/b", .inForce), ("6/3º/c", .inForce), ("6/3º/d", .inForce), ("6/3º/e", .inForce), ("6/4º", .inForce), ("6/5º", .inForce)]⟩

/-- Artículo 96 (BOE block `a96`, introduced by `BOE-A-2009-21046`) -/
noncomputable def «a96» : Sec := ⟨"BOE-A-2007-6820/a96", .inForce, []⟩

/-- Artículo 97 (BOE block `a97`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a97» : Sec := ⟨"BOE-A-2007-6820/a97", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 98 (BOE block `a98`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a98» : Sec := ⟨"BOE-A-2007-6820/a98", .inForce, []⟩

/-- Artículo 99 (BOE block `a99`, introduced by `BOE-A-2017-15842`) -/
noncomputable def «a99» : Sec := ⟨"BOE-A-2007-6820/a99", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 100 (BOE block `a100`, introduced by `BOE-A-2018-17601`) -/
noncomputable def «a100» : Sec := ⟨"BOE-A-2007-6820/a100", .inForce, []⟩

/-- Artículo 101 (BOE block `a101`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a101» : Sec := ⟨"BOE-A-2007-6820/a101", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 102 (BOE block `a102`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a102» : Sec := ⟨"BOE-A-2007-6820/a102", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 103 (BOE block `a103`, introduced by `BOE-A-2014-12730`) -/
noncomputable def «a103» : Sec := ⟨"BOE-A-2007-6820/a103", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 104 (BOE block `a104`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a104» : Sec := ⟨"BOE-A-2007-6820/a104", .inForce, []⟩

/-- Artículo 105 (BOE block `a105`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a105» : Sec := ⟨"BOE-A-2007-6820/a105", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 106 (BOE block `a106`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a106» : Sec := ⟨"BOE-A-2007-6820/a106", .inForce, []⟩

/-- Artículo 107 (BOE block `a107`, introduced by `BOE-A-2009-21046`) -/
noncomputable def «a107» : Sec := ⟨"BOE-A-2007-6820/a107", .inForce, []⟩

/-- Artículo 108 (BOE block `a108`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a108» : Sec := ⟨"BOE-A-2007-6820/a108", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/e", .inForce), ("2/f", .inForce), ("2/g", .inForce), ("2/h", .inForce), ("2/i", .inForce), ("2/j", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 109 (BOE block `a109`, introduced by `BOE-A-2026-24701`) -/
noncomputable def «a109» : Sec := ⟨"BOE-A-2007-6820/a109", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Artículo 110 (BOE block `a110`, introduced by `BOE-A-2026-24701`) -/
noncomputable def «a110» : Sec := ⟨"BOE-A-2007-6820/a110", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/a/1º", .inForce), ("3/a/2º", .inForce), ("3/a/3º", .inForce), ("3/b", .inForce), ("3/b/1º", .inForce), ("3/b/2º", .inForce), ("3/c", .inForce), ("3/d", .inForce), ("3/d/1º", .inForce), ("3/d/2º", .inForce), ("3/d/3º", .inForce), ("4", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce)]⟩

/-- Artículo 111 (BOE block `a111`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a111» : Sec := ⟨"BOE-A-2007-6820/a111", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 112 (BOE block `a112`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a112» : Sec := ⟨"BOE-A-2007-6820/a112", .inForce, []⟩

/-- Artículo 113 (BOE block `a113`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a113» : Sec := ⟨"BOE-A-2007-6820/a113", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 114 (BOE block `a114`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a114» : Sec := ⟨"BOE-A-2007-6820/a114", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 115 (BOE block `a115`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a115» : Sec := ⟨"BOE-A-2007-6820/a115", .inForce, []⟩

/-- Artículo 116 (BOE block `a116`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a116» : Sec := ⟨"BOE-A-2007-6820/a116", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 117 (BOE block `a117`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a117» : Sec := ⟨"BOE-A-2007-6820/a117", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 118 (BOE block `a118`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a118» : Sec := ⟨"BOE-A-2007-6820/a118", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Artículo 119 (BOE block `a119`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a119» : Sec := ⟨"BOE-A-2007-6820/a119", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/e", .inForce), ("2/f", .inForce), ("2/g", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Artículo 120 (BOE block `a120`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «a120» : Sec := ⟨"BOE-A-2007-6820/a120", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 121 (BOE block `a121`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a121» : Sec := ⟨"BOE-A-2007-6820/a121", .inForce, []⟩

/-- Artículo 122 (BOE block `a122`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a122» : Sec := ⟨"BOE-A-2007-6820/a122", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("2", .inForce)]⟩

/-- Artículo 123 (BOE block `a123`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «a123» : Sec := ⟨"BOE-A-2007-6820/a123", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce)]⟩

/-- Disposición adicional primera (BOE block `daprimera`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «da1» : Sec := ⟨"BOE-A-2007-6820/da1", .inForce, []⟩

/-- Disposición adicional segunda (BOE block `dasegunda`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «da2» : Sec := ⟨"BOE-A-2007-6820/da2", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("3", .inForce), ("4", .inForce), ("4/a", .inForce), ("4/b", .inForce), ("4/c", .inForce), ("4/a", .inForce), ("4/b", .inForce), ("4/c", .inForce), ("4/d", .inForce), ("4/e", .inForce), ("4/f", .inForce), ("4/g", .inForce), ("5", .inForce), ("6", .inForce), ("7", .inForce)]⟩

/-- Disposición adicional tercera (BOE block `datercera`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «da3» : Sec := ⟨"BOE-A-2007-6820/da3", .inForce, []⟩

/-- Disposición adicional cuarta (BOE block `dacuarta`, introduced by `BOE-A-2010-9101`) -/
noncomputable def «da4» : Sec := ⟨"BOE-A-2007-6820/da4", .inForce, []⟩

/-- Disposición adicional quinta (BOE block `daquinta`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «da5» : Sec := ⟨"BOE-A-2007-6820/da5", .inForce, []⟩

/-- Disposición adicional sexta (BOE block `dasexta`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «da6» : Sec := ⟨"BOE-A-2007-6820/da6", .inForce, []⟩

/-- Disposición adicional séptima (BOE block `daseptima`, introduced by `BOE-A-2008-18548`) -/
noncomputable def «da7» : Sec := ⟨"BOE-A-2007-6820/da7", .inForce, []⟩

/-- Disposición adicional octava (BOE block `daoctava`, introduced by `BOE-A-2026-20823`) -/
noncomputable def «da8» : Sec := ⟨"BOE-A-2007-6820/da8", .inForce, []⟩

/-- Disposición adicional novena (BOE block `da`, introduced by `BOE-A-2018-17601`) -/
noncomputable def «da9» : Sec := ⟨"BOE-A-2007-6820/da9", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce)]⟩

/-- Disposición adicional décima (BOE block `da-2`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «da10» : Sec := ⟨"BOE-A-2007-6820/da10", .inForce, []⟩

/-- Disposición transitoria primera (BOE block `dtprimera-2`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «dt1» : Sec := ⟨"BOE-A-2007-6820/dt1", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("3/1ª", .inForce), ("3/2ª", .inForce)]⟩

/-- Disposición transitoria segunda (BOE block `dtsegunda-2`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «dt2» : Sec := ⟨"BOE-A-2007-6820/dt2", .inForce, []⟩

/-- Disposición transitoria tercera (BOE block `dttercera-2`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «dt3» : Sec := ⟨"BOE-A-2007-6820/dt3", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Disposición transitoria cuarta (BOE block `dtcuarta`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «dt4» : Sec := ⟨"BOE-A-2007-6820/dt4", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Disposición transitoria quinta (BOE block `dtquinta`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «dt5» : Sec := ⟨"BOE-A-2007-6820/dt5", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Disposición transitoria sexta (BOE block `dtsexta`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «dt6» : Sec := ⟨"BOE-A-2007-6820/dt6", .inForce, []⟩

/-- Disposición transitoria séptima (BOE block `dtseptima`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «dt7» : Sec := ⟨"BOE-A-2007-6820/dt7", .inForce, []⟩

/-- Disposición transitoria octava (BOE block `dtoctava`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «dt8» : Sec := ⟨"BOE-A-2007-6820/dt8", .inForce, []⟩

/-- Disposición transitoria novena (BOE block `dtnovena`, introduced by `BOE-A-2008-19437`) -/
noncomputable def «dt9» : Sec := ⟨"BOE-A-2007-6820/dt9", .inForce, []⟩

/-- Disposición transitoria décima (BOE block `dtdecima`, introduced by `BOE-A-2008-19437`) -/
noncomputable def «dt10» : Sec := ⟨"BOE-A-2007-6820/dt10", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Disposición transitoria undécima (BOE block `dtundecima`, introduced by `BOE-A-2013-12771`) -/
noncomputable def «dt11» : Sec := ⟨"BOE-A-2007-6820/dt11", .inForce, []⟩

/-- Disposición transitoria duodécima (BOE block `dtduodecima`, introduced by `BOE-A-2013-12771`) -/
noncomputable def «dt12» : Sec := ⟨"BOE-A-2007-6820/dt12", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Disposición transitoria decimotercera (BOE block `dtdecimotercera`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «dt13» : Sec := ⟨"BOE-A-2007-6820/dt13", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Disposición transitoria decimocuarta (BOE block `dtdecimocuaa`, introduced by `BOE-A-2014-12730`) -/
noncomputable def «dt14» : Sec := ⟨"BOE-A-2007-6820/dt14", .inForce, []⟩

/-- Disposición transitoria decimoquinta (BOE block `dtdecimoquinta`, introduced by `BOE-A-2014-12730`) -/
noncomputable def «dt15» : Sec := ⟨"BOE-A-2007-6820/dt15", .inForce, []⟩

/-- Disposición transitoria decimosexta (BOE block `dtdecimosexta`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «dt16» : Sec := ⟨"BOE-A-2007-6820/dt16", .inForce, []⟩

/-- Disposición transitoria decimoséptima (BOE block `dtdecimoseptima`, introduced by `BOE-A-2015-7770`) -/
noncomputable def «dt17» : Sec := ⟨"BOE-A-2007-6820/dt17", .inForce, []⟩

/-- Disposición transitoria decimoctava (BOE block `dt`, introduced by `BOE-A-2018-17601`) -/
noncomputable def «dt18» : Sec := ⟨"BOE-A-2007-6820/dt18", .inForce, []⟩

/-- Disposición transitoria decimonovena (BOE block `dt-2`, introduced by `BOE-A-2022-23042`) -/
noncomputable def «dt19» : Sec := ⟨"BOE-A-2007-6820/dt19", .inForce, []⟩

/-- Disposición transitoria vigésima (BOE block `dt-3`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «dt20» : Sec := ⟨"BOE-A-2007-6820/dt20", .inForce, []⟩

/-- Disposición transitoria vigésimoprimera (BOE block `dt-4`, introduced by `BOE-A-2024-2249`) -/
noncomputable def «dt21» : Sec := ⟨"BOE-A-2007-6820/dt21", .inForce, []⟩

/-- Disposición transitoria vigésima segunda (BOE block `dt-5`, introduced by `BOE-A-2026-24701`) -/
noncomputable def «dt22» : Sec := ⟨"BOE-A-2007-6820/dt22", .inForce, []⟩

/-- Disposición final única (BOE block `dfunica`, introduced by `BOE-A-2007-6820`) -/
noncomputable def «df» : Sec := ⟨"BOE-A-2007-6820/df", .inForce, []⟩

noncomputable def all : List Sec := [«rd_aunico», «rd_da», «rd_dt1», «rd_dt2», «rd_dt3», «rd_dd», «rd_df1», «rd_df2», «a1», «a2», «a3», «a4», «a5», «a6», «a7», «a8», «a9», «a10», «a11», «a12», «a13», «a14», «a15», «a16», «a17», «a18», «a19», «a20», «a21», «a22», «a23», «a24», «a25», «a26», «a27», «a28», «a29», «a30», «a31», «a32», «a33», «a34», «a35», «a36», «a37», «a38», «a39», «a40», «a41», «a41bis», «a42», «a43», «a44», «a45», «a46», «a46bis», «a47», «a48», «a48bis», «a49», «a50», «a51», «a52», «a53», «a54», «a55», «a56», «a57», «a58», «a59», «a60», «a60bis», «a61», «a62», «a63», «a64», «a65», «a66», «a67», «a67bis», «a68», «a69», «a70», «a71», «a72», «a73», «a74», «a75», «a76», «a77», «a78», «a79», «a80», «a81», «a82», «a83», «a84», «a85», «a85bis», «a86», «a87», «a88», «a89», «a90», «a91», «a92», «a93», «a94», «a95», «a96», «a97», «a98», «a99», «a100», «a101», «a102», «a103», «a104», «a105», «a106», «a107», «a108», «a109», «a110», «a111», «a112», «a113», «a114», «a115», «a116», «a117», «a118», «a119», «a120», «a121», «a122», «a123», «da1», «da2», «da3», «da4», «da5», «da6», «da7», «da8», «da9», «da10», «dt1», «dt2», «dt3», «dt4», «dt5», «dt6», «dt7», «dt8», «dt9», «dt10», «dt11», «dt12», «dt13», «dt14», «dt15», «dt16», «dt17», «dt18», «dt19», «dt20», «dt21», «dt22», «df»]

noncomputable def indexSecs : List Sec := [«a1», «a10», «a100», «a101», «a102», «a103», «a104», «a105», «a106», «a107», «a108», «a109», «a11», «a110», «a111», «a112», «a113», «a114», «a115», «a116», «a117», «a118», «a119», «a12», «a120», «a121», «a122», «a123», «a13», «a14», «a15», «a16», «a17», «a18», «a19», «a2», «a20», «a21», «a22», «a23», «a24», «a25», «a26», «a27», «a28», «a29», «a3», «a30», «a31», «a32», «a33», «a34», «a35», «a36», «a37», «a38», «a39», «a4», «a40», «a41», «a41bis», «a42», «a43», «a44», «a45», «a46», «a46bis», «a47», «a48», «a48bis», «a49», «a5», «a50», «a51», «a52», «a53», «a54», «a55», «a56», «a57», «a58», «a59», «a6», «a60», «a60bis», «a61», «a62», «a63», «a64», «a65», «a66», «a67», «a67bis», «a68», «a69», «a7», «a70», «a71», «a72», «a73», «a74», «a75», «a76», «a77», «a78», «a79», «a8», «a80», «a81», «a82», «a83», «a84», «a85», «a85bis», «a86», «a87», «a88», «a89», «a9», «a90», «a91», «a92», «a93», «a94», «a95», «a96», «a97», «a98», «a99», «da1», «da2», «da3», «da4», «da5», «da6», «da7», «da8», «da9», «da10», «df», «dt1», «dt2», «dt3», «dt4», «dt5», «dt6», «dt7», «dt8», «dt9», «dt10», «dt11», «dt12», «dt13», «dt14», «dt15», «dt16», «dt17», «dt18», «dt19», «dt20», «dt21», «dt22», «rd_aunico», «rd_da», «rd_dt1», «rd_dt2», «rd_dt3», «rd_dd», «rd_df1», «rd_df2»]

noncomputable def indexGroups : List Group := [⟨"a1", ["a1"]⟩, ⟨"a10", ["a10", "a100", "a101", "a102", "a103", "a104", "a105", "a106", "a107", "a108", "a109"]⟩, ⟨"a11", ["a11", "a110", "a111", "a112", "a113", "a114", "a115", "a116", "a117", "a118", "a119"]⟩, ⟨"a12", ["a12", "a120", "a121", "a122", "a123"]⟩, ⟨"a13", ["a13"]⟩, ⟨"a14", ["a14"]⟩, ⟨"a15", ["a15"]⟩, ⟨"a16", ["a16"]⟩, ⟨"a17", ["a17"]⟩, ⟨"a18", ["a18"]⟩, ⟨"a19", ["a19"]⟩, ⟨"a2", ["a2"]⟩, ⟨"a20", ["a20"]⟩, ⟨"a21", ["a21"]⟩, ⟨"a22", ["a22"]⟩, ⟨"a23", ["a23"]⟩, ⟨"a24", ["a24"]⟩, ⟨"a25", ["a25"]⟩, ⟨"a26", ["a26"]⟩, ⟨"a27", ["a27"]⟩, ⟨"a28", ["a28"]⟩, ⟨"a29", ["a29"]⟩, ⟨"a3", ["a3"]⟩, ⟨"a30", ["a30"]⟩, ⟨"a31", ["a31"]⟩, ⟨"a32", ["a32"]⟩, ⟨"a33", ["a33"]⟩, ⟨"a34", ["a34"]⟩, ⟨"a35", ["a35"]⟩, ⟨"a36", ["a36"]⟩, ⟨"a37", ["a37"]⟩, ⟨"a38", ["a38"]⟩, ⟨"a39", ["a39"]⟩, ⟨"a4", ["a4"]⟩, ⟨"a40", ["a40"]⟩, ⟨"a41", ["a41", "a41bis"]⟩, ⟨"a42", ["a42"]⟩, ⟨"a43", ["a43"]⟩, ⟨"a44", ["a44"]⟩, ⟨"a45", ["a45"]⟩, ⟨"a46", ["a46", "a46bis"]⟩, ⟨"a47", ["a47"]⟩, ⟨"a48", ["a48", "a48bis"]⟩, ⟨"a49", ["a49"]⟩, ⟨"a5", ["a5"]⟩, ⟨"a50", ["a50"]⟩, ⟨"a51", ["a51"]⟩, ⟨"a52", ["a52"]⟩, ⟨"a53", ["a53"]⟩, ⟨"a54", ["a54"]⟩, ⟨"a55", ["a55"]⟩, ⟨"a56", ["a56"]⟩, ⟨"a57", ["a57"]⟩, ⟨"a58", ["a58"]⟩, ⟨"a59", ["a59"]⟩, ⟨"a6", ["a6"]⟩, ⟨"a60", ["a60", "a60bis"]⟩, ⟨"a61", ["a61"]⟩, ⟨"a62", ["a62"]⟩, ⟨"a63", ["a63"]⟩, ⟨"a64", ["a64"]⟩, ⟨"a65", ["a65"]⟩, ⟨"a66", ["a66"]⟩, ⟨"a67", ["a67", "a67bis"]⟩, ⟨"a68", ["a68"]⟩, ⟨"a69", ["a69"]⟩, ⟨"a7", ["a7"]⟩, ⟨"a70", ["a70"]⟩, ⟨"a71", ["a71"]⟩, ⟨"a72", ["a72"]⟩, ⟨"a73", ["a73"]⟩, ⟨"a74", ["a74"]⟩, ⟨"a75", ["a75"]⟩, ⟨"a76", ["a76"]⟩, ⟨"a77", ["a77"]⟩, ⟨"a78", ["a78"]⟩, ⟨"a79", ["a79"]⟩, ⟨"a8", ["a8"]⟩, ⟨"a80", ["a80"]⟩, ⟨"a81", ["a81"]⟩, ⟨"a82", ["a82"]⟩, ⟨"a83", ["a83"]⟩, ⟨"a84", ["a84"]⟩, ⟨"a85", ["a85", "a85bis"]⟩, ⟨"a86", ["a86"]⟩, ⟨"a87", ["a87"]⟩, ⟨"a88", ["a88"]⟩, ⟨"a89", ["a89"]⟩, ⟨"a9", ["a9"]⟩, ⟨"a90", ["a90"]⟩, ⟨"a91", ["a91"]⟩, ⟨"a92", ["a92"]⟩, ⟨"a93", ["a93"]⟩, ⟨"a94", ["a94"]⟩, ⟨"a95", ["a95"]⟩, ⟨"a96", ["a96"]⟩, ⟨"a97", ["a97"]⟩, ⟨"a98", ["a98"]⟩, ⟨"a99", ["a99"]⟩, ⟨"da", ["da1", "da2", "da3", "da4", "da5", "da6", "da7", "da8", "da9", "da10"]⟩, ⟨"df", ["df"]⟩, ⟨"dt", ["dt1", "dt2", "dt3", "dt4", "dt5", "dt6", "dt7", "dt8", "dt9", "dt10", "dt11", "dt12", "dt13", "dt14", "dt15", "dt16", "dt17", "dt18", "dt19", "dt20", "dt21", "dt22"]⟩, ⟨"rd", ["rd_aunico", "rd_da", "rd_dt1", "rd_dt2", "rd_dt3", "rd_dd", "rd_df1", "rd_df2"]⟩]

noncomputable def indexPart : IndexPart :=
  ⟨"BOE-A-2007-6820/", "", "", indexSecs, indexGroups, by decide +kernel⟩

noncomputable def index : Index :=
  ⟨"BOE-A-2007-6820/", [indexPart], by decide +kernel⟩

/-- 170 provisions and 917 subdivisions. -/
theorem size : all.length = 170 ∧ (all.map (fun s => s.subs.length)).sum = 917 := by decide +kernel

end EsLaw.Laws.RIRPF
