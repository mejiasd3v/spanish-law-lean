import BillLint.Kernel
import EsLaw.Laws.LPACAP
import EsLaw.Laws.CP
import EsLaw.Laws.LEC

/-!
# Proyecto de Ley de reforma de procedimientos administrativos y judiciales — Borrador original

Modela un *Proyecto de Ley* español que modifica preceptos reales consolidados del BOE en
`EsLaw.Laws.LPACAP` (Ley 39/2015), `EsLaw.Laws.LEC` (Ley 1/2000) y `EsLaw.Laws.CP` (LO 10/1995),
con **7 defectos de técnica legislativa** que reflejan exactamente las categorías clásicas de
Lexifina (H.R. 930):

1. `Art. 1.Uno` (`danglingRef`): suprime LPACAP art. 30.7, dejando huérfana la remisión viva de
   LPACAP art. 31.
2. `Art. 1.Dos` (`duplicateDesignation`): añade la letra `1/i` al art. 35 LPACAP, que ya existe.
3. `Art. 1.Tres` (`designationGap`): añade el apartado `4` al art. 53 LPACAP, saltando el `3`.
4. `Art. 2.Uno` (`wrongReference`): renumera LEC art. 250.3 → 250.4 (insertando un nuevo `3`)
   sin disposición de concordancia para LEC art. 249, que sigue citando el antiguo `250.3`.
5. `Art. 2.Tres` (`missingWord`): omite la palabra «artículo» en la nueva redacción de LEC
   art. 135.1 («previsto en el de la Ley 1/2000»).
6. `Art. 3.Uno` (`refToInactive`): suprime el art. 80 CP mientras el art. 81 CP sigue remitiéndose
   a él.
7. `DF 2.1` / `DT Única` (`contradiction`): fechas de entrada en vigor contradictorias para el
   proyecto (`2027-01-01` frente a `2026-07-01`).

La lista exacta de defectos se demuestra directamente en el núcleo de Lean mediante
`decide +kernel` sobre los preceptos reales de `EsLaw.Laws.*`.
-/

namespace BillLint.DemoOriginal
open EsLaw BillLint

/-- Subconjunto del ordenamiento vigente extraído directamente de `EsLaw.Laws.*`. -/
noncomputable def corpusSecs : List Sec := [
  EsLaw.Laws.LPACAP.«a30»,
  EsLaw.Laws.LPACAP.«a31»,
  EsLaw.Laws.LPACAP.«a35»,
  EsLaw.Laws.LPACAP.«a53»,
  EsLaw.Laws.CP.«a80»,
  EsLaw.Laws.CP.«a81»,
  EsLaw.Laws.LEC.«a135»,
  EsLaw.Laws.LEC.«a249»,
  EsLaw.Laws.LEC.«a250»
]

/-- Referencias cruzadas vivas reales extraídas de `EsLaw.Refs.{LPACAP,LEC,CP}`. -/
noncomputable def corpusRefs : List (String × Ref) := [
  ("LPACAP art. 31 → art. 30.7",
    ⟨⟨EsLaw.Laws.LPACAP.«a31», "", none⟩, ⟨EsLaw.Laws.LPACAP.«a30», "7", some 6⟩⟩),
  ("LEC art. 249 → art. 250.3",
    ⟨⟨EsLaw.Laws.LEC.«a249», "", none⟩, ⟨EsLaw.Laws.LEC.«a250», "3", some 18⟩⟩),
  ("CP art. 81 → art. 80",
    ⟨⟨EsLaw.Laws.CP.«a81», "", none⟩, ⟨EsLaw.Laws.CP.«a80», "", none⟩⟩)
]

/-- Todas las referencias cruzadas de partida son válidas y vigentes antes del proyecto. -/
theorem baseline_refs_ok : (corpusRefs.map Prod.snd).all Ref.ok = true := by
  decide +kernel

/-- Borrador original del *Proyecto de Ley de reforma de procedimientos administrativos y judiciales*. -/
def originalBill : LawPatch := [
  -- Artículo primero: modificación de la Ley 39/2015 (LPACAP)
  .deleteSub "BOE-A-2015-10565/a30" "7" "Art. 1.Uno",
  .addSub "BOE-A-2015-10565/a35" "1/i" "Art. 1.Dos",
  .addSub "BOE-A-2015-10565/a53" "4" "Art. 1.Tres",
  -- Artículo segundo: modificación de la Ley 1/2000 (LEC)
  .renumberSub "BOE-A-2000-323/a250" "3" "4" "Art. 2.Uno",
  .addSub "BOE-A-2000-323/a250" "3" "Art. 2.Dos",
  .replaceText "BOE-A-2000-323/a135" "1"
    "Cuando las oficinas judiciales y los sujetos intervinientes en un proceso estén obligados...".toList
    "Cuando los escritos se presenten conforme a lo previsto en el de la Ley 1/2000, de 7 de enero...".toList
    "Art. 2.Tres",
  -- Artículo tercero: modificación de la Ley Orgánica 10/1995 (CP)
  .suppressSec "BOE-A-1995-25444/a80" "Art. 3.Uno",
  -- Disposiciones de entrada en vigor contradictorias
  .setEffectiveDate "proyecto" 2027 1 1 "DF 2.1",
  .setEffectiveDate "proyecto" 2026 7 1 "DT Única"
]

/-- Lista exacta de los 7 defectos de técnica legislativa esperados en el borrador original. -/
def expectedOriginalFaults : List BillFault := [
  ⟨.duplicateDesignation, "Art. 1.Dos", "BOE-A-2015-10565/a35#1/i",
    "La designación «1/i» ya existe en «BOE-A-2015-10565/a35»"⟩,
  ⟨.designationGap, "Art. 1.Tres", "BOE-A-2015-10565/a53#4",
    "Salto de numeración en «BOE-A-2015-10565/a53»: se añade «4» sin existir «3»"⟩,
  ⟨.missingWord, "Art. 2.Tres", "BOE-A-2000-323/a135#1",
    "Redacción incompleta («previsto en el de la»): falta sustantivo («artículo»/«apartado») tras «previsto en el»"⟩,
  ⟨.contradiction, "DF 2.1 / DT Única", "proyecto",
    "Fechas de entrada en vigor contradictorias para «proyecto»: 2027-01-01 (DF 2.1) frente a 2026-07-01 (DT Única)"⟩,
  ⟨.danglingRef, "Art. 1.Uno", "BOE-A-2015-10565/a30#7",
    "La referencia viva «LPACAP art. 31 → art. 30.7» queda huérfana tras suprimir «BOE-A-2015-10565/a30#7»"⟩,
  ⟨.wrongReference, "Art. 2.Uno", "BOE-A-2000-323/a250#3",
    "La referencia viva «LEC art. 249 → art. 250.3» sigue citando «3» en «BOE-A-2000-323/a250», renumerado a «4» sin disposición de concordancia"⟩,
  ⟨.refToInactive, "Art. 3.Uno", "BOE-A-1995-25444/a80",
    "La referencia viva «CP art. 81 → art. 80» queda apuntando a un precepto suprimido («BOE-A-1995-25444/a80»)"⟩
]

/-- Prueba en el núcleo de Lean de la lista exacta de defectos del borrador original. -/
theorem original_has_faults :
    lintBill corpusSecs corpusRefs originalBill = expectedOriginalFaults := by
  decide +kernel

/-- El borrador original contiene exactamente 7 defectos verificados. -/
theorem original_fault_count :
    (lintBill corpusSecs corpusRefs originalBill).length = 7 := by
  decide +kernel

/-! ### Espejo computable verificado por `rfl` para salida `#eval`

Los módulos generados `EsLaw.Laws.*` marcan cada `Sec` como `noncomputable` para acelerar la
compilación del corpus completo. Aquí definimos el espejo computable y demostramos igualdad
definicional (`rfl`) contra `corpusSecs` y `corpusRefs` para permitir `#eval` directo sin perder
un ápice de fidelidad. -/

def evalSecLPACAPa30 : Sec := ⟨"BOE-A-2015-10565/a30", .inForce,
  [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce),
   ("6", .inForce), ("7", .inForce), ("8", .inForce)]⟩

def evalSecLPACAPa31 : Sec := ⟨"BOE-A-2015-10565/a31", .inForce,
  [("1", .inForce), ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce),
   ("2/c", .inForce), ("3", .inForce)]⟩

def evalSecLPACAPa35 : Sec := ⟨"BOE-A-2015-10565/a35", .inForce,
  [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce),
   ("1/e", .inForce), ("1/f", .inForce), ("1/g", .inForce), ("1/h", .inForce), ("1/i", .inForce),
   ("2", .inForce)]⟩

def evalSecLPACAPa53 : Sec := ⟨"BOE-A-2015-10565/a53", .inForce,
  [("1", .inForce), ("1/a", .inForce), ("1/b", .inForce), ("1/c", .inForce), ("1/d", .inForce),
   ("1/e", .inForce), ("1/f", .inForce), ("1/g", .inForce), ("1/h", .inForce), ("1/i", .inForce),
   ("2", .inForce), ("2/a", .inForce), ("2/b", .inForce)]⟩

def evalSecCPa80 : Sec := ⟨"BOE-A-1995-25444/a80", .inForce,
  [("1", .inForce), ("2", .inForce), ("2/1ª", .inForce), ("2/2ª", .inForce), ("2/3ª", .inForce),
   ("3", .inForce), ("4", .inForce), ("5", .inForce), ("6", .inForce)]⟩

def evalSecCPa81 : Sec := ⟨"BOE-A-1995-25444/a81", .inForce, []⟩

def evalSecLECa135 : Sec := ⟨"BOE-A-2000-323/a135", .inForce,
  [("1", .inForce), ("2", .inForce), ("3", .inForce), ("4", .inForce), ("5", .inForce)]⟩

def evalSecLECa249 : Sec := ⟨"BOE-A-2000-323/a249", .inForce,
  [("1", .inForce), ("1/1º", .inForce), ("1/2º", .inForce), ("1/3º", .inForce), ("1/4º", .inForce),
   ("1/5º", .inForce), ("1/6º", .inForce), ("1/7º", .inForce), ("1/8º", .inForce), ("2", .inForce)]⟩

def evalSecLECa250 : Sec := ⟨"BOE-A-2000-323/a250", .inForce,
  [("1", .inForce), ("1/1º", .inForce), ("1/2º", .inForce), ("1/3º", .inForce), ("1/4º", .inForce),
   ("1/5º", .inForce), ("1/6º", .inForce), ("1/7º", .inForce), ("1/8º", .inForce), ("1/9º", .inForce),
   ("1/10º", .inForce), ("1/11º", .inForce), ("1/12º", .inForce), ("1/13º", .inForce),
   ("1/14º", .inForce), ("1/15º", .inForce), ("1/16º", .inForce), ("2", .inForce), ("3", .inForce)]⟩

def evalSecs : List Sec := [
  evalSecLPACAPa30, evalSecLPACAPa31, evalSecLPACAPa35, evalSecLPACAPa53,
  evalSecCPa80, evalSecCPa81, evalSecLECa135, evalSecLECa249, evalSecLECa250
]

def evalRefs : List (String × Ref) := [
  ("LPACAP art. 31 → art. 30.7",
    ⟨⟨evalSecLPACAPa31, "", none⟩, ⟨evalSecLPACAPa30, "7", some 6⟩⟩),
  ("LEC art. 249 → art. 250.3",
    ⟨⟨evalSecLECa249, "", none⟩, ⟨evalSecLECa250, "3", some 18⟩⟩),
  ("CP art. 81 → art. 80",
    ⟨⟨evalSecCPa81, "", none⟩, ⟨evalSecCPa80, "", none⟩⟩)
]

theorem evalSecs_eq_corpus : evalSecs = corpusSecs := rfl
theorem evalRefs_eq_corpus : evalRefs = corpusRefs := rfl

#eval IO.println (formatReport "Proyecto de Ley — Borrador original" (lintBill evalSecs evalRefs originalBill))

end BillLint.DemoOriginal
