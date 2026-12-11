import EsLaw.Kernel.Basic
import EsLaw.Kernel.Index

/-! Real Decreto Legislativo 5/2004, de 5 de marzo, por el que se aprueba el texto refundido de la Ley del Impuesto sobre la Renta de no Residentes. (BOE-A-2004-4527)
ELI: https://www.boe.es/eli/es/rdlg/2004/03/05/5
BOE consolidated text last updated: 2026-06-23.
Texto consolidado de carácter meramente informativo; only the BOE gazette edition is official.
Generated from official BOE Open Data consolidated XML. -/

namespace EsLaw.Laws.IRNR
open EsLaw

/-- [RD aprobatorio] Artículo único (BOE block `aunico`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «rd_aunico» : Sec := ⟨"BOE-A-2004-4527/rd_aunico", .inForce, []⟩

/-- [RD aprobatorio] Disposición adicional única (BOE block `daunica`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «rd_da» : Sec := ⟨"BOE-A-2004-4527/rd_da", .inForce, []⟩

/-- [RD aprobatorio] Disposición transitoria única (BOE block `dtunica`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «rd_dt» : Sec := ⟨"BOE-A-2004-4527/rd_dt", .inForce, [("a", .inForce), ("b", .inForce)]⟩

/-- [RD aprobatorio] Disposición derogatoria única (BOE block `ddunica`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «rd_dd» : Sec := ⟨"BOE-A-2004-4527/rd_dd", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- [RD aprobatorio] Disposición final única (BOE block `dfunica`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «rd_df» : Sec := ⟨"BOE-A-2004-4527/rd_df", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 1 (BOE block `a1`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a1» : Sec := ⟨"BOE-A-2004-4527/a1", .inForce, []⟩

/-- Artículo 2 (BOE block `a2`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a2» : Sec := ⟨"BOE-A-2004-4527/a2", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 3 (BOE block `a3`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a3» : Sec := ⟨"BOE-A-2004-4527/a3", .inForce, []⟩

/-- Artículo 4 (BOE block `a4`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a4» : Sec := ⟨"BOE-A-2004-4527/a4", .inForce, []⟩

/-- Artículo 5 (BOE block `a5`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a5» : Sec := ⟨"BOE-A-2004-4527/a5", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce)]⟩

/-- Artículo 6 (BOE block `a6`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a6» : Sec := ⟨"BOE-A-2004-4527/a6", .inForce, []⟩

/-- Artículo 7 (BOE block `a7`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a7» : Sec := ⟨"BOE-A-2004-4527/a7", .inForce, []⟩

/-- Artículo 8 (BOE block `a8`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a8» : Sec := ⟨"BOE-A-2004-4527/a8", .inForce, []⟩

/-- Artículo 9 (BOE block `a9`, introduced by `BOE-A-2021-11473`) -/
noncomputable def «a9» : Sec := ⟨"BOE-A-2004-4527/a9", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 10 (BOE block `a10`, introduced by `BOE-A-2021-11473`) -/
noncomputable def «a10» : Sec := ⟨"BOE-A-2004-4527/a10", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 11 (BOE block `a11`, introduced by `BOE-A-2006-20843`) -/
noncomputable def «a11» : Sec := ⟨"BOE-A-2004-4527/a11", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce)]⟩

/-- Artículo 12 (BOE block `a12`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a12» : Sec := ⟨"BOE-A-2004-4527/a12", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 13 (BOE block `a13`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a13» : Sec := ⟨"BOE-A-2004-4527/a13", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/b/1º", .inForce), ("1/b/2º", .inForce), ("1/b/3º", .inForce), ("1/c", .inForce), ("1/c/1º", .inForce), ("1/c/2º", .inForce), ("1/c/3º", .inForce), ("1/d", .inForce), ("1/e", .inForce), ("1/f", .inForce), ("1/f/1º", .inForce), ("1/f/2º", .inForce), ("1/f/3º", .inForce), ("1/f/4º", .inForce), ("1/g", .inForce), ("1/h", .inForce), ("1/i", .inForce), ("1/i/1º", .inForce), ("1/i/2º", .inForce), ("1/i/3º", .inForce), ("1/i/4º", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("3", .inForce)]⟩

/-- Artículo 14 (BOE block `a14`, introduced by `BOE-A-2022-21739`) -/
noncomputable def «a14» : Sec := ⟨"BOE-A-2004-4527/a14", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/c/1", .inForce), ("1/c/2", .inForce), ("1/c/3", .inForce), ("1/d", .inForce), ("1/e", .inForce), ("1/f", .inForce), ("1/g", .inForce), ("1/h", .inForce), ("1/h/1º", .inForce), ("1/h/2º", .inForce), ("1/h/3º", .inForce), ("1/h/1º", .inForce), ("1/h/2º", .inForce), ("1/h/3º", .inForce), ("1/h/4º", .inForce), ("1/i", .inForce), ("1/j", .suppressed), ("1/k", .inForce), ("1/l", .inForce), ("1/m", .inForce), ("1/m/1º", .inForce), ("1/m/2º", .inForce), ("1/m/3º", .inForce), ("1/m/4º", .inForce), ("1/m/6º", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 15 (BOE block `a15`, introduced by `BOE-A-2006-20843`) -/
noncomputable def «a15» : Sec := ⟨"BOE-A-2004-4527/a15", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 16 (BOE block `a16`, introduced by `BOE-A-2006-20764`) -/
noncomputable def «a16» : Sec := ⟨"BOE-A-2004-4527/a16", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce)]⟩

/-- Artículo 17 (BOE block `a17`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a17» : Sec := ⟨"BOE-A-2004-4527/a17", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce)]⟩

/-- Artículo 18 (BOE block `a18`, introduced by `BOE-A-2022-3712`) -/
noncomputable def «a18» : Sec := ⟨"BOE-A-2004-4527/a18", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/b/1º", .inForce), ("1/b/2º", .inForce), ("1/b/3º", .inForce), ("1/c", .inForce), ("2", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("3/b/1ª", .inForce), ("3/b/2ª", .inForce), ("4", .inForce), ("4/a", .inForce), ("4/a/1ª", .inForce), ("4/a/2ª", .inForce), ("4/b", .inForce), ("4/c", .inForce), ("5", .inForce), ("5/a", .inForce), ("5/b", .inForce), ("5/c", .inForce), ("6", .inForce), ("6/a", .inForce), ("6/b", .inForce), ("6/c", .inForce), ("6/d", .inForce), ("7", .inForce), ("7/a", .inForce), ("7/b", .inForce), ("7/b/1º", .inForce), ("7/b/2º", .inForce), ("7/b/3º", .inForce), ("8", .inForce), ("8/a", .inForce), ("8/b", .inForce), ("8/c", .inForce), ("8/d", .inForce), ("8/e", .inForce), ("9", .inForce), ("10", .inForce)]⟩

/-- Artículo 19 (BOE block `a19`, introduced by `BOE-A-2021-21653`) -/
noncomputable def «a19» : Sec := ⟨"BOE-A-2004-4527/a19", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("3/a", .inForce), ("3/b", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 20 (BOE block `a20`, introduced by `BOE-A-2021-11473`) -/
noncomputable def «a20» : Sec := ⟨"BOE-A-2004-4527/a20", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 21 (BOE block `a21`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a21» : Sec := ⟨"BOE-A-2004-4527/a21", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 22 (BOE block `a22`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a22» : Sec := ⟨"BOE-A-2004-4527/a22", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 23 (BOE block `a23`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a23» : Sec := ⟨"BOE-A-2004-4527/a23", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 24 (BOE block `a24`, introduced by `BOE-A-2014-12327`) -/
noncomputable def «a24» : Sec := ⟨"BOE-A-2004-4527/a24", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("6/1ª", .inForce), ("6/1ª/a", .inForce), ("6/1ª/b", .inForce), ("6/2ª", .inForce)]⟩

/-- Artículo 25 (BOE block `a25`, introduced by `BOE-A-2014-12327`) -/
noncomputable def «a25» : Sec := ⟨"BOE-A-2004-4527/a25", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("1/e", .inForce), ("1/f", .inForce), ("1/f/1º", .inForce), ("1/f/2º", .inForce), ("1/f/3º", .inForce), ("1/g", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 26 (BOE block `a26`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a26» : Sec := ⟨"BOE-A-2004-4527/a26", .inForce, [("a", .inForce), ("b", .inForce)]⟩

/-- Artículo 27 (BOE block `a27`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a27» : Sec := ⟨"BOE-A-2004-4527/a27", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 28 (BOE block `a28`, introduced by `BOE-A-2013-11331`) -/
noncomputable def «a28» : Sec := ⟨"BOE-A-2004-4527/a28", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 28 bis (BOE block `a28bis`, introduced by `BOE-A-2014-12327`) -/
noncomputable def «a28bis» : Sec := ⟨"BOE-A-2004-4527/a28bis", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 29 (BOE block `a29`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a29» : Sec := ⟨"BOE-A-2004-4527/a29", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 30 (BOE block `a30`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a30» : Sec := ⟨"BOE-A-2004-4527/a30", .inForce, []⟩

/-- Artículo 31 (BOE block `a31`, introduced by `BOE-A-2015-7897`) -/
noncomputable def «a31» : Sec := ⟨"BOE-A-2004-4527/a31", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce), ("1/e", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("4/a", .inForce), ("4/b", .inForce), ("4/c", .inForce), ("4/d", .inForce), ("4/e", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Artículo 32 (BOE block `a32`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a32» : Sec := ⟨"BOE-A-2004-4527/a32", .inForce, []⟩

/-- Artículo 33 (BOE block `a33`, introduced by `BOE-A-2008-20802`) -/
noncomputable def «a33» : Sec := ⟨"BOE-A-2004-4527/a33", .repealed, []⟩

/-- Artículo 34 (BOE block `a34`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a34» : Sec := ⟨"BOE-A-2004-4527/a34", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 35 (BOE block `a35`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a35» : Sec := ⟨"BOE-A-2004-4527/a35", .inForce, []⟩

/-- Artículo 36 (BOE block `a36`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a36» : Sec := ⟨"BOE-A-2004-4527/a36", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 37 (BOE block `a37`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a37» : Sec := ⟨"BOE-A-2004-4527/a37", .inForce, []⟩

/-- Artículo 38 (BOE block `a38`, introduced by `BOE-A-2015-7765`) -/
noncomputable def «a38» : Sec := ⟨"BOE-A-2004-4527/a38", .inForce, [("1", .inForce), ("1/1ª", .inForce), ("1/2ª", .inForce), ("1/3ª", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 39 (BOE block `a39`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a39» : Sec := ⟨"BOE-A-2004-4527/a39", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("3", .inForce), ("4", .inForce)]⟩

/-- Artículo 40 (BOE block `a40`, introduced by `BOE-A-2012-15650`) -/
noncomputable def «a40» : Sec := ⟨"BOE-A-2004-4527/a40", .inForce, []⟩

/-- Artículo 41 (BOE block `a41`, introduced by `BOE-A-2012-15650`) -/
noncomputable def «a41» : Sec := ⟨"BOE-A-2004-4527/a41", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 42 (BOE block `a42`, introduced by `BOE-A-2012-15650`) -/
noncomputable def «a42» : Sec := ⟨"BOE-A-2004-4527/a42", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce)]⟩

/-- Artículo 43 (BOE block `a43`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a43» : Sec := ⟨"BOE-A-2004-4527/a43", .inForce, []⟩

/-- Artículo 44 (BOE block `a44`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a44» : Sec := ⟨"BOE-A-2004-4527/a44", .inForce, []⟩

/-- Artículo 45 (BOE block `a45`, introduced by `BOE-A-2012-15650`) -/
noncomputable def «a45» : Sec := ⟨"BOE-A-2004-4527/a45", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce)]⟩

/-- Artículo 46 (BOE block `a46`, introduced by `BOE-A-2014-12327`) -/
noncomputable def «a46» : Sec := ⟨"BOE-A-2004-4527/a46", .inForce, [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("7", .inForce), ("8", .inForce), ("9", .inForce), ("10", .inForce)]⟩

/-- Artículo 47 (BOE block `a47`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a47» : Sec := ⟨"BOE-A-2004-4527/a47", .inForce, []⟩

/-- Artículo 48 (BOE block `a48`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a48» : Sec := ⟨"BOE-A-2004-4527/a48", .inForce, []⟩

/-- Artículo 49 (BOE block `a49`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a49» : Sec := ⟨"BOE-A-2004-4527/a49", .inForce, []⟩

/-- Artículo 50 (BOE block `a50`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a50» : Sec := ⟨"BOE-A-2004-4527/a50", .inForce, []⟩

/-- Artículo 51 (BOE block `a51`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a51» : Sec := ⟨"BOE-A-2004-4527/a51", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Artículo 52 (BOE block `a52`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «a52» : Sec := ⟨"BOE-A-2004-4527/a52", .inForce, []⟩

/-- Artículo 53 (BOE block `a53`, introduced by `BOE-A-2013-11331`) -/
noncomputable def «a53» : Sec := ⟨"BOE-A-2004-4527/a53", .inForce, [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce), ("2/c", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

/-- Disposición adicional primera (BOE block `daprimera`, introduced by `BOE-A-2023-12204`) -/
noncomputable def «da1» : Sec := ⟨"BOE-A-2004-4527/da1", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce), ("6/1º", .inForce), ("6/2º", .inForce), ("6/2º/a", .inForce), ("6/2º/b", .inForce), ("6/3º", .inForce), ("7", .inForce), ("8", .inForce), ("9", .inForce), ("10", .inForce), ("10/a", .inForce), ("10/b", .inForce), ("10/c", .inForce), ("11", .inForce), ("12", .inForce), ("13", .inForce)]⟩

/-- Disposición adicional segunda (BOE block `dasegunda`, introduced by `BOE-A-2014-12327`) -/
noncomputable def «da2» : Sec := ⟨"BOE-A-2004-4527/da2", .suppressed, []⟩

/-- Disposición adicional tercera (BOE block `datercera`, introduced by `BOE-A-2013-13616`) -/
noncomputable def «da3» : Sec := ⟨"BOE-A-2004-4527/da3", .inForce, []⟩

/-- Disposición adicional cuarta (BOE block `dacuarta`, introduced by `BOE-A-2012-13487`) -/
noncomputable def «da4» : Sec := ⟨"BOE-A-2004-4527/da4", .inForce, []⟩

/-- Disposición adicional quinta (BOE block `daquinta`, introduced by `BOE-A-2012-15650`) -/
noncomputable def «da5» : Sec := ⟨"BOE-A-2004-4527/da5", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Disposición adicional sexta (BOE block `dasexta`, introduced by `BOE-A-2014-12327`) -/
noncomputable def «da6» : Sec := ⟨"BOE-A-2004-4527/da6", .inForce, [("1º", .inForce), ("2º", .inForce), ("3º", .inForce), ("4º", .inForce), ("5º", .inForce)]⟩

/-- Disposición adicional séptima (BOE block `daseptima`, introduced by `BOE-A-2014-12327`) -/
noncomputable def «da7» : Sec := ⟨"BOE-A-2004-4527/da7", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Disposición adicional octava (BOE block `daoctava`, introduced by `BOE-A-2014-12327`) -/
noncomputable def «da8» : Sec := ⟨"BOE-A-2004-4527/da8", .inForce, []⟩

/-- Disposición adicional novena (BOE block `danovena`, introduced by `BOE-A-2015-7765`) -/
noncomputable def «da9» : Sec := ⟨"BOE-A-2004-4527/da9", .inForce, []⟩

/-- Disposición adicional décima (BOE block `da`, introduced by `BOE-A-2021-21653`) -/
noncomputable def «da10» : Sec := ⟨"BOE-A-2004-4527/da10", .inForce, []⟩

/-- Disposición transitoria única (BOE block `dtunica-2`, introduced by `BOE-A-2006-20764`) -/
noncomputable def «dt» : Sec := ⟨"BOE-A-2004-4527/dt", .repealed, [("1", .repealed), ("2", .repealed)]⟩

/-- Disposición transitoria primera (BOE block `dt`, introduced by `BOE-A-2020-17339`) -/
noncomputable def «dt1» : Sec := ⟨"BOE-A-2004-4527/dt1", .inForce, [("1", .inForce), ("2", .inForce)]⟩

/-- Disposición transitoria segunda (BOE block `dt-2`, introduced by `BOE-A-2020-17339`) -/
noncomputable def «dt2» : Sec := ⟨"BOE-A-2004-4527/dt2", .inForce, []⟩

/-- Disposición transitoria tercera (BOE block `dt-3`, introduced by `BOE-A-2023-12204`) -/
noncomputable def «dt3» : Sec := ⟨"BOE-A-2004-4527/dt3", .inForce, [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce)]⟩

/-- Disposición final primera (BOE block `dfprimera`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «df1» : Sec := ⟨"BOE-A-2004-4527/df1", .inForce, [("a", .inForce), ("b", .inForce), ("c", .inForce)]⟩

/-- Disposición final segunda (BOE block `dfsegunda`, introduced by `BOE-A-2004-4527`) -/
noncomputable def «df2» : Sec := ⟨"BOE-A-2004-4527/df2", .inForce, [("1", .inForce), ("2", .inForce)]⟩

noncomputable def all : List Sec := [«rd_aunico», «rd_da», «rd_dt», «rd_dd», «rd_df», «a1», «a2», «a3», «a4», «a5», «a6», «a7», «a8», «a9», «a10», «a11», «a12», «a13», «a14», «a15», «a16», «a17», «a18», «a19», «a20», «a21», «a22», «a23», «a24», «a25», «a26», «a27», «a28», «a28bis», «a29», «a30», «a31», «a32», «a33», «a34», «a35», «a36», «a37», «a38», «a39», «a40», «a41», «a42», «a43», «a44», «a45», «a46», «a47», «a48», «a49», «a50», «a51», «a52», «a53», «da1», «da2», «da3», «da4», «da5», «da6», «da7», «da8», «da9», «da10», «dt», «dt1», «dt2», «dt3», «df1», «df2»]

noncomputable def indexSecs : List Sec := [«a1», «a10», «a11», «a12», «a13», «a14», «a15», «a16», «a17», «a18», «a19», «a2», «a20», «a21», «a22», «a23», «a24», «a25», «a26», «a27», «a28», «a28bis», «a29», «a3», «a30», «a31», «a32», «a33», «a34», «a35», «a36», «a37», «a38», «a39», «a4», «a40», «a41», «a42», «a43», «a44», «a45», «a46», «a47», «a48», «a49», «a5», «a50», «a51», «a52», «a53», «a6», «a7», «a8», «a9», «da1», «da2», «da3», «da4», «da5», «da6», «da7», «da8», «da9», «da10», «df1», «df2», «dt», «dt1», «dt2», «dt3», «rd_aunico», «rd_da», «rd_dt», «rd_dd», «rd_df»]

noncomputable def indexGroups : List Group := [⟨"a1", ["a1"]⟩, ⟨"a10", ["a10"]⟩, ⟨"a11", ["a11"]⟩, ⟨"a12", ["a12"]⟩, ⟨"a13", ["a13"]⟩, ⟨"a14", ["a14"]⟩, ⟨"a15", ["a15"]⟩, ⟨"a16", ["a16"]⟩, ⟨"a17", ["a17"]⟩, ⟨"a18", ["a18"]⟩, ⟨"a19", ["a19"]⟩, ⟨"a2", ["a2"]⟩, ⟨"a20", ["a20"]⟩, ⟨"a21", ["a21"]⟩, ⟨"a22", ["a22"]⟩, ⟨"a23", ["a23"]⟩, ⟨"a24", ["a24"]⟩, ⟨"a25", ["a25"]⟩, ⟨"a26", ["a26"]⟩, ⟨"a27", ["a27"]⟩, ⟨"a28", ["a28", "a28bis"]⟩, ⟨"a29", ["a29"]⟩, ⟨"a3", ["a3"]⟩, ⟨"a30", ["a30"]⟩, ⟨"a31", ["a31"]⟩, ⟨"a32", ["a32"]⟩, ⟨"a33", ["a33"]⟩, ⟨"a34", ["a34"]⟩, ⟨"a35", ["a35"]⟩, ⟨"a36", ["a36"]⟩, ⟨"a37", ["a37"]⟩, ⟨"a38", ["a38"]⟩, ⟨"a39", ["a39"]⟩, ⟨"a4", ["a4"]⟩, ⟨"a40", ["a40"]⟩, ⟨"a41", ["a41"]⟩, ⟨"a42", ["a42"]⟩, ⟨"a43", ["a43"]⟩, ⟨"a44", ["a44"]⟩, ⟨"a45", ["a45"]⟩, ⟨"a46", ["a46"]⟩, ⟨"a47", ["a47"]⟩, ⟨"a48", ["a48"]⟩, ⟨"a49", ["a49"]⟩, ⟨"a5", ["a5"]⟩, ⟨"a50", ["a50"]⟩, ⟨"a51", ["a51"]⟩, ⟨"a52", ["a52"]⟩, ⟨"a53", ["a53"]⟩, ⟨"a6", ["a6"]⟩, ⟨"a7", ["a7"]⟩, ⟨"a8", ["a8"]⟩, ⟨"a9", ["a9"]⟩, ⟨"da", ["da1", "da2", "da3", "da4", "da5", "da6", "da7", "da8", "da9", "da10"]⟩, ⟨"df", ["df1", "df2"]⟩, ⟨"dt", ["dt", "dt1", "dt2", "dt3"]⟩, ⟨"rd", ["rd_aunico", "rd_da", "rd_dt", "rd_dd", "rd_df"]⟩]

noncomputable def indexPart : IndexPart :=
  ⟨"BOE-A-2004-4527/", "", "", indexSecs, indexGroups, by decide +kernel⟩

noncomputable def index : Index :=
  ⟨"BOE-A-2004-4527/", [indexPart], by decide +kernel⟩

/-- 75 provisions and 321 subdivisions. -/
theorem size : all.length = 75 ∧ (all.map (fun s => s.subs.length)).sum = 321 := by decide +kernel

end EsLaw.Laws.IRNR
