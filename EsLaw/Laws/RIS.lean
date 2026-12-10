import EsLaw.Kernel.Basic
import EsLaw.Kernel.Index

/-! Real Decreto 634/2015, de 10 de julio, por el que se aprueba el Reglamento del Impuesto sobre Sociedades. (BOE-A-2015-7771)
ELI: https://www.boe.es/eli/es/rd/2015/07/10/634
BOE consolidated text last updated: 2026-05-29.
Texto consolidado de carácter meramente informativo; only the BOE gazette edition is official.
Generated from official BOE Open Data consolidated XML. -/

namespace EsLaw.Laws.RIS
open EsLaw

/-- [RD aprobatorio] Artículo único (BOE block `aunico`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «rd_aunico» : Sec := ⟨"BOE-A-2015-7771/rd_aunico", .inForce, []⟩

/-- [RD aprobatorio] Disposición adicional única (BOE block `daunica`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «rd_da» : Sec := ⟨"BOE-A-2015-7771/rd_da", .inForce, []⟩

/-- [RD aprobatorio] Disposición derogatoria única (BOE block `ddunica`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «rd_dd» : Sec := ⟨"BOE-A-2015-7771/rd_dd", .inForce, []⟩

/-- [RD aprobatorio] Disposición final primera (BOE block `dfprimera`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «rd_df1» : Sec := ⟨"BOE-A-2015-7771/rd_df1", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- [RD aprobatorio] Disposición final segunda (BOE block `dfsegunda`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «rd_df2» : Sec := ⟨"BOE-A-2015-7771/rd_df2", .inForce, []⟩

/-- [RD aprobatorio] Disposición final tercera (BOE block `dftercera`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «rd_df3» : Sec := ⟨"BOE-A-2015-7771/rd_df3", .inForce, []⟩

/-- Artículo 1 (BOE block `a1`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a1» : Sec := ⟨"BOE-A-2015-7771/a1", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("6/a", .inForce), ("6/b", .inForce), ("7", .inForce)]⟩

/-- Artículo 2 (BOE block `a2`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a2» : Sec := ⟨"BOE-A-2015-7771/a2", .inForce, []⟩

/-- Artículo 3 (BOE block `a3`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a3» : Sec := ⟨"BOE-A-2015-7771/a3", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 4 (BOE block `a4`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a4» : Sec := ⟨"BOE-A-2015-7771/a4", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce)]⟩

/-- Artículo 5 (BOE block `a5`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a5» : Sec := ⟨"BOE-A-2015-7771/a5", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 6 (BOE block `a6`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a6» : Sec := ⟨"BOE-A-2015-7771/a6", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 7 (BOE block `a7`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a7» : Sec := ⟨"BOE-A-2015-7771/a7", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/e", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("6/a", .inForce), ("6/b", .inForce), ("6/c", .inForce), ("7", .inForce), ("8", .inForce), ("9", .inForce), ("10", .inForce), ("11", .inForce)]⟩

/-- Artículo 8 (BOE block `a8`, introduced by `BOE-A-2020-17268`) -/
noncomputable def «a8» : Sec := ⟨"BOE-A-2015-7771/a8", .inForce, []⟩

/-- Artículo 9 (BOE block `a9`, introduced by `BOE-A-2020-17268`) -/
noncomputable def «a9» : Sec := ⟨"BOE-A-2015-7771/a9", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("3/d", .inForce), ("3/e", .inForce), ("3/f", .inForce), ("3/g", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Artículo 10 (BOE block `a10`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a10» : Sec := ⟨"BOE-A-2015-7771/a10", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/e", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("6/a", .inForce), ("6/b", .inForce), ("6/c", .inForce), ("7", .inForce), ("8", .inForce)]⟩

/-- Artículo 11 (BOE block `a11`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a11» : Sec := ⟨"BOE-A-2015-7771/a11", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/e", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("6/a", .inForce), ("6/b", .inForce), ("6/c", .inForce), ("7", .inForce), ("8", .inForce)]⟩

/-- Artículo 12 (BOE block `a12`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a12» : Sec := ⟨"BOE-A-2015-7771/a12", .inForce, []⟩

/-- Artículo 13 (BOE block `a13`, introduced by `BOE-A-2020-17268`) -/
noncomputable def «a13» : Sec := ⟨"BOE-A-2015-7771/a13", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("3/d", .inForce), ("4", .inForce)]⟩

/-- Artículo 14 (BOE block `a14`, introduced by `BOE-A-2017-15842`) -/
noncomputable def «a14» : Sec := ⟨"BOE-A-2015-7771/a14", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/e", .inForce), ("2/f", .inForce), ("2/g", .inForce), ("2/h", .inForce), ("2/i", .inForce), ("3", .inForce)]⟩

/-- Artículo 15 (BOE block `a15`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a15» : Sec := ⟨"BOE-A-2015-7771/a15", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/a/1º", .inForce), ("1/a/2º", .inForce), ("1/b", .inForce), ("1/b/1º", .inForce), ("1/b/2º", .inForce), ("1/b/3º", .inForce), ("1/b/4º", .inForce), ("1/b/5º", .inForce), ("1/c", .inForce), ("1/c/1º", .inForce), ("1/c/2º", .inForce), ("1/c/3º", .inForce), ("1/c/4º", .inForce), ("1/c/5º", .inForce), ("1/d", .inForce), ("1/d/1º", .inForce), ("1/d/2º", .inForce), ("1/d/3º", .inForce), ("1/e", .inForce), ("1/e/1º", .inForce), ("1/e/2º", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 16 (BOE block `a16`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a16» : Sec := ⟨"BOE-A-2015-7771/a16", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/a/1º", .inForce), ("1/a/2º", .inForce), ("1/a/3º", .inForce), ("1/b", .inForce), ("1/b/1º", .inForce), ("1/b/2º", .inForce), ("1/b/3º", .inForce), ("1/b/4º", .inForce), ("1/b/5º", .inForce), ("1/b/6º", .inForce), ("1/b/7º", .inForce), ("1/c", .inForce), ("1/c/1º", .inForce), ("1/c/2º", .inForce), ("1/c/3º", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("4/a", .inForce), ("4/b", .inForce), ("4/c", .inForce), ("4/d", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce), ("5/c", .inForce), ("5/d", .inForce), ("5/e", .inForce), ("6", .inForce)]⟩

/-- Artículo 17 (BOE block `a17`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a17» : Sec := ⟨"BOE-A-2015-7771/a17", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/e", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("7", .inForce)]⟩

/-- Artículo 18 (BOE block `a18`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a18» : Sec := ⟨"BOE-A-2015-7771/a18", .inForce, []⟩

/-- Artículo 19 (BOE block `a19`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a19» : Sec := ⟨"BOE-A-2015-7771/a19", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 20 (BOE block `a20`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a20» : Sec := ⟨"BOE-A-2015-7771/a20", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 21 (BOE block `a21`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a21» : Sec := ⟨"BOE-A-2015-7771/a21", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce)]⟩

/-- Artículo 22 (BOE block `a22`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a22» : Sec := ⟨"BOE-A-2015-7771/a22", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 23 (BOE block `a23`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a23» : Sec := ⟨"BOE-A-2015-7771/a23", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 24 (BOE block `a24`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a24» : Sec := ⟨"BOE-A-2015-7771/a24", .inForce, []⟩

/-- Artículo 25 (BOE block `a25`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a25» : Sec := ⟨"BOE-A-2015-7771/a25", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/e", .inForce), ("2/f", .inForce), ("2/g", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("7", .inForce), ("8", .inForce)]⟩

/-- Artículo 26 (BOE block `a26`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a26» : Sec := ⟨"BOE-A-2015-7771/a26", .inForce, []⟩

/-- Artículo 27 (BOE block `a27`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a27» : Sec := ⟨"BOE-A-2015-7771/a27", .inForce, []⟩

/-- Artículo 28 (BOE block `a28`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a28» : Sec := ⟨"BOE-A-2015-7771/a28", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce), ("d", .inForce), ("e", .inForce)]⟩

/-- Artículo 29 (BOE block `a29`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a29» : Sec := ⟨"BOE-A-2015-7771/a29", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/b/1º", .inForce), ("2/b/2º", .inForce), ("2/b/3º", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("3/c/1º", .inForce), ("3/c/2º", .inForce), ("3/c/3º", .inForce), ("3/c/4º", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("7", .inForce), ("8", .inForce), ("9", .inForce), ("9/a", .inForce), ("9/b", .inForce)]⟩

/-- Artículo 30 (BOE block `a30`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a30» : Sec := ⟨"BOE-A-2015-7771/a30", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Artículo 31 (BOE block `a31`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a31» : Sec := ⟨"BOE-A-2015-7771/a31", .inForce, []⟩

/-- Artículo 32 (BOE block `a32`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a32» : Sec := ⟨"BOE-A-2015-7771/a32", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 33 (BOE block `a33`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a33» : Sec := ⟨"BOE-A-2015-7771/a33", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 34 (BOE block `a34`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a34» : Sec := ⟨"BOE-A-2015-7771/a34", .inForce, []⟩

/-- Artículo 35 (BOE block `a35`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a35» : Sec := ⟨"BOE-A-2015-7771/a35", .inForce, []⟩

/-- Artículo 36 (BOE block `a36`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a36» : Sec := ⟨"BOE-A-2015-7771/a36", .inForce, []⟩

/-- Artículo 37 (BOE block `a37`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a37» : Sec := ⟨"BOE-A-2015-7771/a37", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce), ("d", .inForce), ("d/1º", .inForce), ("d/2º", .inForce)]⟩

/-- Artículo 38 (BOE block `a38`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a38» : Sec := ⟨"BOE-A-2015-7771/a38", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce), ("5/c", .inForce), ("6", .inForce), ("6/a", .inForce), ("6/b", .inForce), ("6/c", .inForce), ("6/d", .inForce), ("6/e", .inForce), ("6/f", .inForce), ("7", .inForce), ("8", .inForce), ("9", .inForce), ("10", .inForce), ("11", .inForce)]⟩

/-- Artículo 39 (BOE block `a39`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a39» : Sec := ⟨"BOE-A-2015-7771/a39", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/e", .inForce), ("2/f", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 40 (BOE block `a40`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a40» : Sec := ⟨"BOE-A-2015-7771/a40", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 41 (BOE block `a41`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a41» : Sec := ⟨"BOE-A-2015-7771/a41", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("3/d", .inForce), ("3/e", .inForce), ("3/f", .inForce), ("3/g", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("7", .inForce), ("8", .inForce), ("9", .inForce)]⟩

/-- Artículo 42 (BOE block `a42`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a42» : Sec := ⟨"BOE-A-2015-7771/a42", .inForce, []⟩

/-- Artículo 43 (BOE block `a43`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a43» : Sec := ⟨"BOE-A-2015-7771/a43", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/b/1º", .inForce), ("2/b/2º", .inForce), ("2/b/3º", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("3/c/1º", .inForce), ("3/c/2º", .inForce), ("3/c/3º", .inForce), ("3/c/4º", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("7", .inForce), ("8", .inForce), ("8/a", .inForce), ("8/b", .inForce)]⟩

/-- Artículo 44 (BOE block `a44`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a44» : Sec := ⟨"BOE-A-2015-7771/a44", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 45 (BOE block `a45`, introduced by `BOE-A-2015-12399`) -/
noncomputable def «a45» : Sec := ⟨"BOE-A-2015-7771/a45", .inForce, [("a", .inForce), ("b", .inForce)]⟩

/-- Artículo 46 (BOE block `a46`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a46» : Sec := ⟨"BOE-A-2015-7771/a46", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/b/1º", .inForce), ("1/b/2º", .inForce), ("1/b/3º", .inForce), ("1/b/4º", .inForce), ("1/b/5º", .inForce), ("1/b/6º", .inForce), ("1/b/7º", .inForce), ("1/b/8º", .inForce), ("1/c", .inForce), ("2", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 47 (BOE block `a47`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a47» : Sec := ⟨"BOE-A-2015-7771/a47", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 48 (BOE block `a48`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a48» : Sec := ⟨"BOE-A-2015-7771/a48", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 49 (BOE block `a49`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a49» : Sec := ⟨"BOE-A-2015-7771/a49", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce), ("d", .inForce)]⟩

/-- Artículo 50 (BOE block `a50`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a50» : Sec := ⟨"BOE-A-2015-7771/a50", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("3/d", .inForce)]⟩

/-- Artículo 51 (BOE block `a51`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a51» : Sec := ⟨"BOE-A-2015-7771/a51", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 52 (BOE block `a52`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a52» : Sec := ⟨"BOE-A-2015-7771/a52", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce)]⟩

/-- Artículo 53 (BOE block `a53`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a53» : Sec := ⟨"BOE-A-2015-7771/a53", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("1/e", .inForce), ("1/f", .inForce), ("1/g", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce), ("6", .inForce), ("7", .inForce)]⟩

/-- Artículo 54 (BOE block `a54`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a54» : Sec := ⟨"BOE-A-2015-7771/a54", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 55 (BOE block `a55`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a55» : Sec := ⟨"BOE-A-2015-7771/a55", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Artículo 56 (BOE block `a56`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a56» : Sec := ⟨"BOE-A-2015-7771/a56", .inForce, []⟩

/-- Artículo 57 (BOE block `a57`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a57» : Sec := ⟨"BOE-A-2015-7771/a57", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 58 (BOE block `a58`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a58» : Sec := ⟨"BOE-A-2015-7771/a58", .inForce, []⟩

/-- Artículo 59 (BOE block `a59`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a59» : Sec := ⟨"BOE-A-2015-7771/a59", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("2/e", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 59 bis (BOE block `a5-2`, introduced by `BOE-A-2024-1771`) -/
noncomputable def «a59bis» : Sec := ⟨"BOE-A-2015-7771/a59bis", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("4/a", .inForce), ("4/b", .inForce), ("4/c", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 60 (BOE block `a60`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a60» : Sec := ⟨"BOE-A-2015-7771/a60", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("1/e", .inForce), ("1/f", .inForce), ("1/g", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 61 (BOE block `a61`, introduced by `BOE-A-2023-24841`) -/
noncomputable def «a61» : Sec := ⟨"BOE-A-2015-7771/a61", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce), ("d", .inForce), ("e", .inForce), ("f", .inForce), ("g", .inForce), ("h", .inForce), ("i", .inForce), ("i/1º", .inForce), ("i/2º", .inForce), ("i/3º", .inForce), ("i/4º", .inForce), ("j", .inForce), ("k", .inForce), ("l", .inForce), ("m", .inForce), ("n", .inForce), ("ñ", .inForce), ("o", .inForce), ("p", .inForce), ("q", .inForce), ("q/1º", .inForce), ("q/2º", .inForce), ("r", .inForce), ("s", .inForce), ("t", .inForce), ("t/1º", .inForce), ("t/2º", .inForce), ("u", .inForce), ("v", .inForce), ("w", .inForce), ("x", .inForce), ("y", .inForce), ("y/1º", .inForce), ("y/2º", .inForce), ("z", .inForce)]⟩

/-- Artículo 62 (BOE block `a62`, introduced by `BOE-A-2017-15842`) -/
noncomputable def «a62» : Sec := ⟨"BOE-A-2015-7771/a62", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("4/a", .inForce), ("4/b", .inForce), ("4/c", .inForce), ("5", .inForce), ("6", .inForce), ("6/a", .inForce), ("6/b", .inForce), ("6/c", .inForce), ("6/d", .inForce), ("6/e", .inForce), ("7", .inForce), ("8", .inForce), ("9", .inForce)]⟩

/-- Artículo 63 (BOE block `a63`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a63» : Sec := ⟨"BOE-A-2015-7771/a63", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce), ("5/c", .inForce), ("5/d", .inForce), ("6", .inForce), ("7", .inForce), ("8", .inForce), ("9", .inForce)]⟩

/-- Artículo 64 (BOE block `a64`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a64» : Sec := ⟨"BOE-A-2015-7771/a64", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("7", .inForce), ("8", .inForce)]⟩

/-- Artículo 65 (BOE block `a65`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a65» : Sec := ⟨"BOE-A-2015-7771/a65", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 66 (BOE block `a66`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a66» : Sec := ⟨"BOE-A-2015-7771/a66", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce)]⟩

/-- Artículo 67 (BOE block `a67`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a67» : Sec := ⟨"BOE-A-2015-7771/a67", .inForce, []⟩

/-- Artículo 68 (BOE block `a68`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «a68» : Sec := ⟨"BOE-A-2015-7771/a68", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("2/d", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 69 (BOE block `a69`, introduced by `BOE-A-2017-15842`) -/
noncomputable def «a69» : Sec := ⟨"BOE-A-2015-7771/a69", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce), ("5/c", .inForce)]⟩

/-- Disposición adicional única (BOE block `daunica-2`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «da» : Sec := ⟨"BOE-A-2015-7771/da", .inForce, []⟩

/-- Disposición transitoria primera (BOE block `dtprimera`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «dt1» : Sec := ⟨"BOE-A-2015-7771/dt1", .inForce, []⟩

/-- Disposición transitoria segunda (BOE block `dtsegunda`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «dt2» : Sec := ⟨"BOE-A-2015-7771/dt2", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Disposición transitoria tercera (BOE block `dttercera`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «dt3» : Sec := ⟨"BOE-A-2015-7771/dt3", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/a/1º", .inForce), ("2/a/2º", .inForce), ("2/b", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/c", .inForce), ("4", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce), ("5/c", .inForce), ("6", .inForce), ("6/a", .inForce), ("6/b", .inForce), ("7", .inForce), ("7/a", .inForce), ("7/a/1º", .inForce), ("7/a/2º", .inForce), ("7/b", .inForce), ("7/b/1º", .inForce), ("7/b/2º", .inForce), ("7/c", .inForce), ("7/d", .inForce), ("7/e", .inForce), ("8", .inForce), ("8/a", .inForce), ("8/a/1º", .inForce), ("8/a/2º", .inForce), ("8/a/3º", .inForce), ("8/a/4º", .inForce), ("8/a/5º", .inForce), ("8/a/6º", .inForce), ("8/b", .inForce), ("9", .inForce), ("9/a", .inForce), ("9/a/1º", .inForce), ("9/a/2º", .inForce), ("9/a/3º", .inForce), ("9/a/4º", .inForce), ("9/a/5º", .inForce), ("9/b", .inForce), ("9/b/1º", .inForce), ("9/b/2º", .inForce), ("9/c", .inForce), ("9/d", .inForce)]⟩

/-- Disposición transitoria cuarta (BOE block `dtcuaa`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «dt4» : Sec := ⟨"BOE-A-2015-7771/dt4", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Disposición transitoria quinta (BOE block `dtquinta`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «dt5» : Sec := ⟨"BOE-A-2015-7771/dt5", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce), ("d", .inForce)]⟩

/-- Disposición transitoria sexta (BOE block `dt`, introduced by `BOE-A-2017-7582`) -/
noncomputable def «dt6» : Sec := ⟨"BOE-A-2015-7771/dt6", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce)]⟩

/-- Disposición transitoria séptima (BOE block `dt-2`, introduced by `BOE-A-2017-7582`) -/
noncomputable def «dt7» : Sec := ⟨"BOE-A-2015-7771/dt7", .inForce, []⟩

/-- Disposición transitoria octava (BOE block `dt-3`, introduced by `BOE-A-2017-7582`) -/
noncomputable def «dt8» : Sec := ⟨"BOE-A-2015-7771/dt8", .inForce, []⟩

/-- Disposición final única (BOE block `dfunica`, introduced by `BOE-A-2015-7771`) -/
noncomputable def «df» : Sec := ⟨"BOE-A-2015-7771/df", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce), ("d", .inForce), ("e", .inForce), ("f", .inForce)]⟩

noncomputable def all : List Sec := [«rd_aunico», «rd_da», «rd_dd», «rd_df1», «rd_df2», «rd_df3», «a1», «a2», «a3», «a4», «a5», «a6», «a7», «a8», «a9», «a10», «a11», «a12», «a13», «a14», «a15», «a16», «a17», «a18», «a19», «a20», «a21», «a22», «a23», «a24», «a25», «a26», «a27», «a28», «a29», «a30», «a31», «a32», «a33», «a34», «a35», «a36», «a37», «a38», «a39», «a40», «a41», «a42», «a43», «a44», «a45», «a46», «a47», «a48», «a49», «a50», «a51», «a52», «a53», «a54», «a55», «a56», «a57», «a58», «a59», «a59bis», «a60», «a61», «a62», «a63», «a64», «a65», «a66», «a67», «a68», «a69», «da», «dt1», «dt2», «dt3», «dt4», «dt5», «dt6», «dt7», «dt8», «df»]

noncomputable def indexSecs : List Sec := [«a1», «a10», «a11», «a12», «a13», «a14», «a15», «a16», «a17», «a18», «a19», «a2», «a20», «a21», «a22», «a23», «a24», «a25», «a26», «a27», «a28», «a29», «a3», «a30», «a31», «a32», «a33», «a34», «a35», «a36», «a37», «a38», «a39», «a4», «a40», «a41», «a42», «a43», «a44», «a45», «a46», «a47», «a48», «a49», «a5», «a50», «a51», «a52», «a53», «a54», «a55», «a56», «a57», «a58», «a59», «a59bis», «a6», «a60», «a61», «a62», «a63», «a64», «a65», «a66», «a67», «a68», «a69», «a7», «a8», «a9», «da», «df», «dt1», «dt2», «dt3», «dt4», «dt5», «dt6», «dt7», «dt8», «rd_aunico», «rd_da», «rd_dd», «rd_df1», «rd_df2», «rd_df3»]

noncomputable def indexGroups : List Group := [⟨"a1", ["a1"]⟩, ⟨"a10", ["a10"]⟩, ⟨"a11", ["a11"]⟩, ⟨"a12", ["a12"]⟩, ⟨"a13", ["a13"]⟩, ⟨"a14", ["a14"]⟩, ⟨"a15", ["a15"]⟩, ⟨"a16", ["a16"]⟩, ⟨"a17", ["a17"]⟩, ⟨"a18", ["a18"]⟩, ⟨"a19", ["a19"]⟩, ⟨"a2", ["a2"]⟩, ⟨"a20", ["a20"]⟩, ⟨"a21", ["a21"]⟩, ⟨"a22", ["a22"]⟩, ⟨"a23", ["a23"]⟩, ⟨"a24", ["a24"]⟩, ⟨"a25", ["a25"]⟩, ⟨"a26", ["a26"]⟩, ⟨"a27", ["a27"]⟩, ⟨"a28", ["a28"]⟩, ⟨"a29", ["a29"]⟩, ⟨"a3", ["a3"]⟩, ⟨"a30", ["a30"]⟩, ⟨"a31", ["a31"]⟩, ⟨"a32", ["a32"]⟩, ⟨"a33", ["a33"]⟩, ⟨"a34", ["a34"]⟩, ⟨"a35", ["a35"]⟩, ⟨"a36", ["a36"]⟩, ⟨"a37", ["a37"]⟩, ⟨"a38", ["a38"]⟩, ⟨"a39", ["a39"]⟩, ⟨"a4", ["a4"]⟩, ⟨"a40", ["a40"]⟩, ⟨"a41", ["a41"]⟩, ⟨"a42", ["a42"]⟩, ⟨"a43", ["a43"]⟩, ⟨"a44", ["a44"]⟩, ⟨"a45", ["a45"]⟩, ⟨"a46", ["a46"]⟩, ⟨"a47", ["a47"]⟩, ⟨"a48", ["a48"]⟩, ⟨"a49", ["a49"]⟩, ⟨"a5", ["a5"]⟩, ⟨"a50", ["a50"]⟩, ⟨"a51", ["a51"]⟩, ⟨"a52", ["a52"]⟩, ⟨"a53", ["a53"]⟩, ⟨"a54", ["a54"]⟩, ⟨"a55", ["a55"]⟩, ⟨"a56", ["a56"]⟩, ⟨"a57", ["a57"]⟩, ⟨"a58", ["a58"]⟩, ⟨"a59", ["a59", "a59bis"]⟩, ⟨"a6", ["a6"]⟩, ⟨"a60", ["a60"]⟩, ⟨"a61", ["a61"]⟩, ⟨"a62", ["a62"]⟩, ⟨"a63", ["a63"]⟩, ⟨"a64", ["a64"]⟩, ⟨"a65", ["a65"]⟩, ⟨"a66", ["a66"]⟩, ⟨"a67", ["a67"]⟩, ⟨"a68", ["a68"]⟩, ⟨"a69", ["a69"]⟩, ⟨"a7", ["a7"]⟩, ⟨"a8", ["a8"]⟩, ⟨"a9", ["a9"]⟩, ⟨"da", ["da"]⟩, ⟨"df", ["df"]⟩, ⟨"dt", ["dt1", "dt2", "dt3", "dt4", "dt5", "dt6", "dt7", "dt8"]⟩, ⟨"rd", ["rd_aunico", "rd_da", "rd_dd", "rd_df1", "rd_df2", "rd_df3"]⟩]

noncomputable def indexPart : IndexPart :=
  ⟨"BOE-A-2015-7771/", "", "", indexSecs, indexGroups, by decide +kernel⟩

noncomputable def index : Index :=
  ⟨"BOE-A-2015-7771/", [indexPart], by decide +kernel⟩

/-- 86 provisions and 642 subdivisions. -/
theorem size : all.length = 86 ∧ (all.map (fun s => s.subs.length)).sum = 642 := by decide +kernel

end EsLaw.Laws.RIS
