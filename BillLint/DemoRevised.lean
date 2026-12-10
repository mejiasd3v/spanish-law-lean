import BillLint.Kernel
import BillLint.DemoOriginal

/-!
# Proyecto de Ley de reforma de procedimientos administrativos y judiciales — Texto revisado

Aplica las correcciones quirúrgicas a cada uno de los 7 defectos demostrados en
`BillLint.DemoOriginal`:

1. `Art. 1.Uno`: en lugar de suprimir LPACAP art. 30.7 (citado por art. 31), actualiza su
   redacción mediante `replaceText`.
2. `Art. 1.Dos`: añade la letra `1/j` al art. 35 LPACAP (en lugar de la duplicada `1/i`).
3. `Art. 1.Tres`: añade el apartado `3` al art. 53 LPACAP (sin saltar numeración).
4. `Art. 2.Uno` + `Art. 2.Dos` + `DF 1.Uno`: mantiene la renumeración LEC art. 250.3 → 250.4 y
   el nuevo apartado `3`, e incorpora la disposición de concordancia (`updateRef`) que actualiza
   LEC art. 249 para remitir a LEC art. 250.4.
5. `Art. 2.Tres`: restituye la palabra omitida en la cita de LEC art. 135.1 («previsto en el
   artículo 162 de la Ley 1/2000»).
6. `Art. 3.Uno`: en lugar de suprimir el art. 80 CP (citado por art. 81), actualiza su apartado `1`
   conservando la vigencia del precepto.
7. `DF 2.1` / `DT Única`: armoniza ambas cláusulas de entrada en vigor a `2027-01-01`.

`revised_passes` demuestra directamente en el núcleo de Lean (`decide +kernel`) que
`lintBill corpusSecs corpusRefs revisedBill = []`.
-/

namespace BillLint.DemoRevised
open EsLaw BillLint BillLint.DemoOriginal

/-- Texto revisado del *Proyecto de Ley de reforma de procedimientos administrativos y judiciales*. -/
def revisedBill : LawPatch := [
  -- Artículo primero: modificación de la Ley 39/2015 (LPACAP)
  .replaceText "BOE-A-2015-10565/a30" "7"
    "La Administración General del Estado y las Administraciones de las Comunidades Autónomas...".toList
    "La Administración General del Estado y las Administraciones de las Comunidades Autónomas fijarán el calendario de días inhábiles en sus sedes electrónicas.".toList
    "Art. 1.Uno",
  .addSub "BOE-A-2015-10565/a35" "1/j" "Art. 1.Dos",
  .addSub "BOE-A-2015-10565/a53" "3" "Art. 1.Tres",
  -- Artículo segundo: modificación de la Ley 1/2000 (LEC) + concordancia en DF 1.Uno
  .renumberSub "BOE-A-2000-323/a250" "3" "4" "Art. 2.Uno",
  .addSub "BOE-A-2000-323/a250" "3" "Art. 2.Dos",
  .updateRef
    "BOE-A-2000-323/a249" ""
    "BOE-A-2000-323/a250" "3"
    "BOE-A-2000-323/a250" "4"
    "DF 1.Uno",
  .replaceText "BOE-A-2000-323/a135" "1"
    "Cuando las oficinas judiciales y los sujetos intervinientes en un proceso estén obligados...".toList
    "Cuando los escritos se presenten conforme a lo previsto en el artículo 162 de la Ley 1/2000, de 7 de enero...".toList
    "Art. 2.Tres",
  -- Artículo tercero: modificación de la Ley Orgánica 10/1995 (CP)
  .replaceText "BOE-A-1995-25444/a80" "1"
    "Los jueces o tribunales, mediante resolución motivada, podrán dejar en suspenso la ejecución...".toList
    "Los jueces o tribunales, mediante resolución motivada, podrán dejar en suspenso la ejecución de las penas privativas de libertad no superiores a dos años.".toList
    "Art. 3.Uno",
  -- Disposiciones de entrada en vigor armonizadas
  .setEffectiveDate "proyecto" 2027 1 1 "DF 2.1",
  .setEffectiveDate "proyecto" 2027 1 1 "DT Única"
]

/-- Prueba en el núcleo de Lean de que el texto revisado pasa el linter con cero defectos. -/
theorem revised_passes :
    lintBill corpusSecs corpusRefs revisedBill = [] := by
  decide +kernel

/-- Todas las referencias cruzadas siguen siendo válidas y vigentes tras aplicar el texto revisado.
`liveRefs` vuelve a resolver cada referencia contra los preceptos ya modificados, de modo que el
enunciado trata del corpus resultante y no de los valores `Sec` anteriores al proyecto. -/
theorem revised_refs_ok :
    (liveRefs (applyPatch corpusSecs corpusRefs revisedBill)).all Ref.ok = true := by
  decide +kernel

/-- Contraste: el borrador original sí rompe referencias vivas del corpus resultante, de modo que
`revised_refs_ok` no es verdadero por construcción. -/
theorem original_breaks_refs :
    (liveRefs (applyPatch corpusSecs corpusRefs originalBill)).all Ref.ok = false := by
  decide +kernel

#eval IO.println (formatReport "Proyecto de Ley — Texto revisado" (lintBill evalSecs evalRefs revisedBill))

end BillLint.DemoRevised
