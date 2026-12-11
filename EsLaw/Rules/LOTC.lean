import EsLaw.Kernel.Norm
import EsLaw.Const.CE
import EsLaw.Laws.LOTC

/-!
# Ley Orgánica 2/1979, del Tribunal Constitucional: Typed Hohfeldian Rules (partial)

Hohfeld-style typed `Norm` rules for the Ley Orgánica del Tribunal Constitucional
(`BOE-A-1979-23709`). Curated scope (`rules/LOTC.json`): Arts. 1–10 (jurisdiction, composition,
Pleno, Salas, Secciones, President, Vicepresident) and the standing and time-limit rules of the
three main proceedings (Arts. 32, 33, 35, 43, 44, 46). Every other provision is present with
`read := false` and no rules: nobody has analysed it yet.

- Every `Norm.quote` is verbatim text of its own subdivision in `build/parsed/BOE-A-1979-23709.json`.
  `tools/rules_check.py` checks this offline; Lean's kernel does not.
- `refs` are only provisions the text cites by number, as `Loc`s into `EsLaw.Const.CE` and
  `EsLaw.Laws.LOTC`. Art. 46.1.a cites Art. 45, which is repealed; the `Loc` is kept and
  `EsLaw.Rules.lotc_a46_cites_repealed_a45` proves the defect.
-/

namespace EsLaw.Rules.LOTC
open EsLaw
open EsLaw.Const

/-- Artículo primero (`BOE-A-1979-23709/a1`) [curated Hohfeldian rules] -/
noncomputable def cov_a1 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a1»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a1», "1", some 0⟩,
      rules := [
        {
          kind := .establishment,
          who := "El Tribunal Constitucional",
          what := "es el intérprete supremo de la Constitución, independiente de los demás órganos constitucionales",
          quote := "Uno. El Tribunal Constitucional, como intérprete supremo de la Constitución, es independiente de los demás órganos constitucionales y está sometido sólo a la Constitución y a la presente Ley Orgánica."
        },
        {
          kind := .duty,
          who := "El Tribunal Constitucional",
          what := "está sometido sólo a la Constitución y a la Ley Orgánica del Tribunal Constitucional",
          quote := "Uno. El Tribunal Constitucional, como intérprete supremo de la Constitución, es independiente de los demás órganos constitucionales y está sometido sólo a la Constitución y a la presente Ley Orgánica."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a1», "2", some 1⟩,
      rules := [
        {
          kind := .establishment,
          who := "El Tribunal Constitucional",
          what := "es único en su orden y extiende su jurisdicción a todo el territorio nacional",
          quote := "Dos. Es único en su orden y extiende su jurisdicción a todo el territorio nacional."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a1_ok : cov_a1.ok = true := by decide +kernel
theorem cov_a1_complete : cov_a1.complete = true := by decide +kernel

/-- Artículo segundo (`BOE-A-1979-23709/a2`) [curated Hohfeldian rules] -/
noncomputable def cov_a2 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a2»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "1", some 0⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "conoce, en los casos y en la forma que determina esta Ley, de los asuntos de las letras a) a h)",
          quote := "Uno. El Tribunal Constitucional conocerá en los casos y en la forma que esta Ley determina:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "1/a", some 1⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "conocer del recurso y de la cuestión de inconstitucionalidad contra Leyes, disposiciones normativas o actos con fuerza de Ley",
          quote := "a) Del recurso y de la cuestión de inconstitucionalidad contra Leyes, disposiciones normativas o actos con fuerza de Ley."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "1/b", some 2⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "conocer del recurso de amparo por violación de los derechos y libertades del artículo 53.2 de la Constitución",
          refs := [⟨CE.«a53», "2", some 1⟩],
          quote := "b) Del recurso de amparo por violación de los derechos y libertades públicos relacionados en el artículo cincuenta y tres, dos, de la Constitución."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "1/c", some 3⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "conocer de los conflictos constitucionales de competencia entre el Estado y las Comunidades Autónomas o de éstas entre sí",
          quote := "c) De los conflictos constitucionales de competencia entre el Estado y las Comunidades Autónomas o de los de éstas entre sí."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "1/d", some 4⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "conocer de los conflictos entre los órganos constitucionales del Estado",
          quote := "d) De los conflictos entre los órganos constitucionales del Estado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "1/dbis", some 5⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "conocer de los conflictos en defensa de la autonomía local",
          quote := "d) bis. De los conflictos en defensa de la autonomía local."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "1/e", some 6⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "declarar sobre la constitucionalidad de los tratados internacionales",
          quote := "e) De la declaración sobre la constitucionalidad de los tratados internacionales."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "1/ebis", some 7⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "ejercer el control previo de inconstitucionalidad del artículo 79 de esta Ley",
          refs := [⟨EsLaw.Laws.LOTC.«a79», "", none⟩],
          quote := "e) bis. Del control previo de inconstitucionalidad en el supuesto previsto en el artículo setenta y nueve de la presente Ley."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "1/f", some 8⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "conocer de las impugnaciones del artículo 161.2 de la Constitución",
          refs := [⟨CE.«a161», "2", some 5⟩],
          quote := "f) De las impugnaciones previstas en el número dos del artículo ciento sesenta y uno de la Constitución."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "1/g", some 9⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "verificar si los nombramientos de sus Magistrados reúnen los requisitos de la Constitución y de esta Ley",
          quote := "g) De la verificación de los nombramientos de los Magistrados del Tribunal Constitucional, para juzgar si los mismos reúnen los requisitos requeridos por la Constitución y la presente Ley."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "1/h", some 10⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "conocer de las demás materias que le atribuyan la Constitución y las Leyes orgánicas",
          quote := "h) De las demás materias que le atribuyen la Constitución y las Leyes orgánicas."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a2», "2", some 11⟩,
      rules := [
        {
          kind := .power,
          who := "El Tribunal Constitucional",
          what := "dictar reglamentos sobre su propio funcionamiento y organización y sobre el régimen de su personal y servicios",
          cond := ["dentro del ámbito de esta Ley"],
          quote := "Dos. El Tribunal Constitucional podrá dictar reglamentos sobre su propio funcionamiento y organización, así como sobre el régimen de su personal y servicios, dentro del ámbito de la presente Ley."
        },
        {
          kind := .procedure,
          who := "Los reglamentos del Tribunal Constitucional",
          what := "se aprueban por el Tribunal en Pleno y se publican en el Boletín Oficial del Estado, autorizados por su Presidente",
          quote := "Estos reglamentos, que deberán ser aprobados por el Tribunal en Pleno, se publicarán en el «Boletín Oficial del Estado», autorizados por su Presidente."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9, some 10, some 11]
}
theorem cov_a2_ok : cov_a2.ok = true := by decide +kernel
theorem cov_a2_complete : cov_a2.complete = true := by decide +kernel

/-- Artículo tercero (`BOE-A-1979-23709/a3`) [curated Hohfeldian rules] -/
noncomputable def cov_a3 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a3»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a3», "", none⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "conocer y decidir las cuestiones prejudiciales e incidentales no constitucionales directamente relacionadas con la materia de que conoce",
          cond := ["a los solos efectos del enjuiciamiento constitucional de esa materia"],
          quote := "La competencia del Tribunal Constitucional se extiende al conocimiento y decisión de las cuestiones prejudiciales e incidentales no pertenecientes al orden constitucional, directamente relacionadas con la materia de que conoce, a los solos efectos del enjuiciamiento constitucional de ésta."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a3_ok : cov_a3.ok = true := by decide +kernel
theorem cov_a3_complete : cov_a3.complete = true := by decide +kernel

/-- Artículo cuarto (`BOE-A-1979-23709/a4`) [curated Hohfeldian rules] -/
noncomputable def cov_a4 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a4»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a4», "1", some 0⟩,
      rules := [
        {
          kind := .prohibition,
          who := "Cualquier órgano o parte",
          what := "promover cuestión de jurisdicción o competencia al Tribunal Constitucional",
          quote := "1. En ningún caso se podrá promover cuestión de jurisdicción o competencia al Tribunal Constitucional."
        },
        {
          kind := .power,
          who := "El Tribunal Constitucional",
          what := "delimitar el ámbito de su jurisdicción y adoptar las medidas necesarias para preservarla, incluida la declaración de nulidad de los actos o resoluciones que la menoscaben",
          quote := "El Tribunal Constitucional delimitará el ámbito de su jurisdicción y adoptará cuantas medidas sean necesarias para preservarla, incluyendo la declaración de nulidad de aquellos actos o resoluciones que la menoscaben; asimismo podrá apreciar de oficio o a instancia de parte su competencia o incompetencia."
        },
        {
          kind := .power,
          who := "El Tribunal Constitucional",
          what := "apreciar de oficio o a instancia de parte su competencia o incompetencia",
          quote := "El Tribunal Constitucional delimitará el ámbito de su jurisdicción y adoptará cuantas medidas sean necesarias para preservarla, incluyendo la declaración de nulidad de aquellos actos o resoluciones que la menoscaben; asimismo podrá apreciar de oficio o a instancia de parte su competencia o incompetencia."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a4», "2", some 1⟩,
      rules := [
        {
          kind := .exemption,
          who := "Las resoluciones del Tribunal Constitucional",
          what := "no pueden ser enjuiciadas por ningún órgano jurisdiccional del Estado",
          quote := "2. Las resoluciones del Tribunal Constitucional no podrán ser enjuiciadas por ningún órgano jurisdiccional del Estado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a4», "3", some 2⟩,
      rules := [
        {
          kind := .duty,
          who := "El Tribunal Constitucional",
          what := "anular motivadamente y previa audiencia al Ministerio Fiscal y al órgano autor el acto o resolución que contravenga los apartados 1 y 2",
          refs := [⟨EsLaw.Laws.LOTC.«a4», "1", some 0⟩, ⟨EsLaw.Laws.LOTC.«a4», "2", some 1⟩],
          quote := "3. Cuando el Tribunal Constitucional anule un acto o resolución que contravenga lo dispuesto en los dos apartados anteriores lo ha de hacer motivadamente y previa audiencia al Ministerio Fiscal y al órgano autor del acto o resolución."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a4_ok : cov_a4.ok = true := by decide +kernel
theorem cov_a4_complete : cov_a4.complete = true := by decide +kernel

/-- Artículo quinto (`BOE-A-1979-23709/a5`) [curated Hohfeldian rules] -/
noncomputable def cov_a5 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a5»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a5», "", none⟩,
      rules := [
        {
          kind := .establishment,
          who := "El Tribunal Constitucional",
          what := "está integrado por doce miembros con el título de Magistrados del Tribunal Constitucional",
          amt := "doce miembros",
          quote := "El Tribunal Constitucional está integrado por doce miembros, con el título de Magistrados del Tribunal Constitucional."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a5_ok : cov_a5.ok = true := by decide +kernel
theorem cov_a5_complete : cov_a5.complete = true := by decide +kernel

/-- Artículo sexto (`BOE-A-1979-23709/a6`) [curated Hohfeldian rules] -/
noncomputable def cov_a6 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a6»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a6», "1", some 0⟩,
      rules := [
        {
          kind := .establishment,
          who := "El Tribunal Constitucional",
          what := "actúa en Pleno, en Sala o en Sección",
          quote := "Uno. El Tribunal Constitucional actúa en Pleno, en Sala o en Sección."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a6», "2", some 1⟩,
      rules := [
        {
          kind := .establishment,
          who := "El Pleno del Tribunal Constitucional",
          what := "está integrado por todos los Magistrados del Tribunal",
          quote := "Dos. El Pleno está integrado por todos los Magistrados del Tribunal."
        },
        {
          kind := .procedure,
          who := "El Presidente del Tribunal; en su defecto, el Vicepresidente; a falta de ambos, el Magistrado más antiguo y, a igual antigüedad, el de mayor edad",
          what := "preside el Pleno",
          quote := "Lo preside el Presidente del Tribunal y, en su defecto, el Vicepresidente y, a falta de ambos, el Magistrado más antiguo en el cargo y, en caso de igual antigüedad, el de mayor edad."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a6_ok : cov_a6.ok = true := by decide +kernel
theorem cov_a6_complete : cov_a6.complete = true := by decide +kernel

/-- Artículo séptimo (`BOE-A-1979-23709/a7`) [curated Hohfeldian rules] -/
noncomputable def cov_a7 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a7»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a7», "1", some 0⟩,
      rules := [
        {
          kind := .establishment,
          who := "El Tribunal Constitucional",
          what := "consta de dos Salas de seis Magistrados cada una",
          amt := "dos Salas; seis Magistrados por Sala",
          quote := "Uno. El Tribunal Constitucional consta de dos Salas."
        },
        {
          kind := .power,
          who := "El Tribunal Constitucional en Pleno",
          what := "nombrar a los seis Magistrados que componen cada Sala",
          quote := "Cada Sala está compuesta por seis Magistrados nombrados por el Tribunal en Pleno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a7», "2", some 1⟩,
      rules := [
        {
          kind := .procedure,
          who := "El Presidente del Tribunal Constitucional",
          what := "preside también la Sala Primera; en su defecto, el Magistrado más antiguo y, a igual antigüedad, el de mayor edad",
          quote := "Dos. El Presidente del Tribunal lo es también de la Sala Primera, que presidirá en su defecto, el Magistrado más antiguo y, en caso de igual antigüedad, el de mayor edad."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a7», "3", some 2⟩,
      rules := [
        {
          kind := .procedure,
          who := "El Vicepresidente del Tribunal Constitucional",
          what := "preside la Sala Segunda; en su defecto, el Magistrado más antiguo y, a igual antigüedad, el de mayor edad",
          quote := "Tres. El Vicepresidente del Tribunal presidirá en la Sala Segunda y, en su defecto, el Magistrado más antiguo y, en caso de igual antigüedad, el de mayor edad."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a7_ok : cov_a7.ok = true := by decide +kernel
theorem cov_a7_complete : cov_a7.complete = true := by decide +kernel

/-- Artículo octavo (`BOE-A-1979-23709/a8`) [curated Hohfeldian rules] -/
noncomputable def cov_a8 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a8»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a8», "1", some 0⟩,
      rules := [
        {
          kind := .duty,
          who := "El Pleno y las Salas del Tribunal Constitucional",
          what := "constituir Secciones de su Presidente (o sustituto) y dos Magistrados para el despacho ordinario y la decisión o propuesta sobre la admisibilidad de los procesos",
          quote := "1. Para el despacho ordinario y la decisión o propuesta, según proceda, sobre la admisibilidad o inadmisibilidad de procesos constitucionales, el Pleno y las Salas constituirán Secciones compuestas por el respectivo Presidente o quien le sustituya y dos Magistrados."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a8», "2", some 1⟩,
      rules := [
        {
          kind := .procedure,
          who := "Las Secciones del Pleno",
          what := "dan cuenta al Pleno de las propuestas de admisión o inadmisión de asuntos de su competencia",
          quote := "2. Se dará cuenta al Pleno de las propuestas de admisión o inadmisión de asuntos de su competencia."
        },
        {
          kind := .power,
          who := "El Tribunal Constitucional en Pleno",
          what := "deferir a la Sala que corresponda el conocimiento de un asunto admitido",
          cond := ["en los términos previstos en esta ley"],
          quote := "En el caso de admisión, el Pleno podrá deferir a la Sala que corresponda el conocimiento del asunto de que se trate, en los términos previstos en esta ley."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a8», "3", some 2⟩,
      rules := [
        {
          kind := .competence,
          who := "Las Secciones del Tribunal Constitucional",
          what := "conocer y resolver los asuntos de amparo que la Sala les defiera",
          cond := ["en los términos previstos en esta ley"],
          quote := "3. Podrá corresponder también a las Secciones el conocimiento y resolución de aquellos asuntos de amparo que la Sala correspondiente les defiera en los términos previstos en esta ley."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a8_ok : cov_a8.ok = true := by decide +kernel
theorem cov_a8_complete : cov_a8.complete = true := by decide +kernel

/-- Artículo noveno (`BOE-A-1979-23709/a9`) [curated Hohfeldian rules] -/
noncomputable def cov_a9 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a9»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a9», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Tribunal Constitucional en Pleno",
          what := "elegir de entre sus miembros, por votación secreta, a su Presidente y proponer al Rey su nombramiento",
          quote := "Uno. El Tribunal en Pleno elige de entre sus miembros por votación secreta a su Presidente y propone al Rey su nombramiento."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a9», "2", some 1⟩,
      rules := [
        {
          kind := .procedure,
          who := "El Tribunal Constitucional en Pleno",
          what := "elegir al Presidente por mayoría absoluta en primera votación; si no se alcanza, por mayor número de votos en segunda votación; si hay empate repetido, se propone al de mayor antigüedad y, a igualdad, al de mayor edad",
          amt := "mayoría absoluta en primera votación",
          quote := "Dos. En primera votación se requerirá la mayoría absoluta. Si ésta no se alcanzase se procederá a una segunda votación, en la que resultará elegido quien obtuviese mayor número de votos. En caso de empate se efectuará una última votación y si éste se repitiese, será propuesto el de mayor antigüedad en el cargo y en caso de igualdad el de mayor edad."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a9», "3", some 2⟩,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "nombrar al Presidente elegido por el Pleno",
          when := "período de tres años",
          quote := "Tres. El nombre del elegido se elevará al Rey para su nombramiento por un período de tres años, expirado el cual podrá ser reelegido por una sola vez."
        },
        {
          kind := .permission,
          who := "El Presidente del Tribunal Constitucional",
          what := "ser reelegido",
          cond := ["expirado el período de tres años"],
          amt := "por una sola vez",
          quote := "Tres. El nombre del elegido se elevará al Rey para su nombramiento por un período de tres años, expirado el cual podrá ser reelegido por una sola vez."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a9», "4", some 3⟩,
      rules := [
        {
          kind := .power,
          who := "El Tribunal Constitucional en Pleno",
          what := "elegir entre sus miembros un Vicepresidente por el procedimiento del apartado 2",
          when := "período de tres años",
          refs := [⟨EsLaw.Laws.LOTC.«a9», "2", some 1⟩],
          quote := "Cuatro. El Tribunal en Pleno elegirá entre sus miembros, por el procedimiento señalado en el apartado 2 de este artículo y por el mismo período de tres años, un Vicepresidente, al que incumbe sustituir al Presidente en caso de vacante, ausencia u otro motivo legal y presidir la Sala Segunda."
        },
        {
          kind := .duty,
          who := "El Vicepresidente del Tribunal Constitucional",
          what := "sustituir al Presidente en caso de vacante, ausencia u otro motivo legal y presidir la Sala Segunda",
          quote := "Cuatro. El Tribunal en Pleno elegirá entre sus miembros, por el procedimiento señalado en el apartado 2 de este artículo y por el mismo período de tres años, un Vicepresidente, al que incumbe sustituir al Presidente en caso de vacante, ausencia u otro motivo legal y presidir la Sala Segunda."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a9_ok : cov_a9.ok = true := by decide +kernel
theorem cov_a9_complete : cov_a9.complete = true := by decide +kernel

/-- Artículo diez (`BOE-A-1979-23709/a10`) [curated Hohfeldian rules] -/
noncomputable def cov_a10 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a10»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1", some 0⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conoce de los asuntos de las letras a) a n)",
          quote := "1. El Tribunal en Pleno conoce de los siguientes asuntos:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/a", some 1⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer de la constitucionalidad o inconstitucionalidad de los tratados internacionales",
          quote := "a) De la constitucionalidad o inconstitucionalidad de los tratados internacionales."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/b", some 2⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer de los recursos de inconstitucionalidad contra las leyes y demás disposiciones con valor de ley",
          exc := ["los de mera aplicación de doctrina, cuyo conocimiento puede atribuirse a las Salas en el trámite de admisión"],
          quote := "b) De los recursos de inconstitucionalidad contra las leyes y demás disposiciones con valor de ley, excepto los de mera aplicación de doctrina, cuyo conocimiento podrá atribuirse a las Salas en el trámite de admisión."
        },
        {
          kind := .duty,
          who := "El Tribunal Constitucional en Pleno",
          what := "señalar la doctrina constitucional de aplicación al atribuir a la Sala el conocimiento del recurso",
          quote := "Al atribuir a la Sala el conocimiento del recurso, el Pleno deberá señalar la doctrina constitucional de aplicación."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/c", some 3⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer de las cuestiones de constitucionalidad que reserve para sí",
          quote := "c) De las cuestiones de constitucionalidad que reserve para sí; las demás deberán deferirse a las Salas según un turno objetivo."
        },
        {
          kind := .duty,
          who := "El Tribunal Constitucional en Pleno",
          what := "deferir las demás cuestiones de constitucionalidad a las Salas según un turno objetivo",
          quote := "c) De las cuestiones de constitucionalidad que reserve para sí; las demás deberán deferirse a las Salas según un turno objetivo."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/d", some 4⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer de los conflictos constitucionales de competencia entre el Estado y las Comunidades Autónomas o de éstas entre sí",
          quote := "d) De los conflictos constitucionales de competencia entre el Estado y las Comunidades Autónomas o de los de éstas entre sí."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/dbis", some 5⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer de los recursos previos de inconstitucionalidad contra Proyectos y Propuestas de Reforma de Estatutos de Autonomía",
          quote := "d) bis. De los recursos previos de inconstitucionalidad contra Proyectos de Estatutos de Autonomía y contra Propuestas de Reforma de los Estatutos de Autonomía."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/e", some 6⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer de las impugnaciones del artículo 161.2 de la Constitución",
          refs := [⟨CE.«a161», "2", some 5⟩],
          quote := "e) De las impugnaciones previstas en el apartado 2 del artículo 161 de la Constitución."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/f", some 7⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer de los conflictos en defensa de la autonomía local",
          quote := "f) De los conflictos en defensa de la autonomía local."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/g", some 8⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer de los conflictos entre los órganos constitucionales del Estado",
          quote := "g) De los conflictos entre los órganos constitucionales del Estado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/h", some 9⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer de las anulaciones en defensa de la jurisdicción del Tribunal del artículo 4.3",
          refs := [⟨EsLaw.Laws.LOTC.«a4», "3", some 2⟩],
          quote := "h) De las anulaciones en defensa de la jurisdicción del Tribunal previstas en el artículo 4.3."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/i", some 10⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "verificar el cumplimiento de los requisitos para el nombramiento de Magistrado del Tribunal Constitucional",
          quote := "i) De la verificación del cumplimiento de los requisitos exigidos para el nombramiento de Magistrado del Tribunal Constitucional."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/j", some 11⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "nombrar a los Magistrados que han de integrar cada una de las Salas",
          quote := "j) Del nombramiento de los Magistrados que han de integrar cada una de las Salas."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/k", some 12⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer de la recusación de los Magistrados del Tribunal Constitucional",
          quote := "k) De la recusación de los Magistrados del Tribunal Constitucional."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/l", some 13⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer del cese de los Magistrados en los casos del artículo 23",
          refs := [⟨EsLaw.Laws.LOTC.«a23», "", none⟩],
          quote := "l) Del cese de los Magistrados del Tribunal Constitucional en los casos previstos en el artículo 23."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/m", some 14⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "aprobar y modificar los reglamentos del Tribunal",
          quote := "m) De la aprobación y modificación de los reglamentos del Tribunal."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "1/n", some 15⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional en Pleno",
          what := "conocer de cualquier otro asunto de competencia del Tribunal que recabe para sí y de los que le atribuya expresamente una ley orgánica",
          cond := ["recabarlo a propuesta del Presidente o de tres Magistrados"],
          quote := "n) De cualquier otro asunto que sea competencia del Tribunal pero recabe para sí el Pleno, a propuesta del Presidente o de tres Magistrados, así como de los demás asuntos que le puedan ser atribuidos expresamente por una ley orgánica."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "2", some 16⟩,
      rules := [
        {
          kind := .power,
          who := "El Tribunal Constitucional en Pleno",
          what := "atribuir en el trámite de admisión la decisión de fondo de los asuntos de las letras d), e) y f) a la Sala que corresponda según un turno objetivo, comunicándolo a las partes",
          refs := [⟨EsLaw.Laws.LOTC.«a10», "1/d", some 4⟩, ⟨EsLaw.Laws.LOTC.«a10», "1/e", some 6⟩, ⟨EsLaw.Laws.LOTC.«a10», "1/f", some 7⟩],
          quote := "2. En los casos previstos en los párrafos d), e) y f) del apartado anterior, en el trámite de admisión la decisión de fondo podrá atribuirse a la Sala que corresponda según un turno objetivo, lo que se comunicará a las partes."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a10», "3", some 17⟩,
      rules := [
        {
          kind := .power,
          who := "El Tribunal Constitucional en Pleno",
          what := "elaborar su presupuesto, que se integra como sección independiente de los Presupuestos Generales del Estado",
          cond := ["en ejercicio de su autonomía como órgano constitucional"],
          quote := "3. El Tribunal en Pleno, en ejercicio de su autonomía como órgano constitucional, elabora su presupuesto, que se integra como una sección independiente dentro de los Presupuestos Generales del Estado."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9, some 10, some 11, some 12, some 13, some 14, some 15, some 16, some 17]
}
theorem cov_a10_ok : cov_a10.ok = true := by decide +kernel
theorem cov_a10_complete : cov_a10.complete = true := by decide +kernel

/-- Artículo once (`BOE-A-1979-23709/a11`) -/
noncomputable def cov_a11 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a11»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a11», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a11», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a11_ok : cov_a11.ok = true := by decide +kernel
theorem cov_a11_complete : cov_a11.complete = true := by decide +kernel

/-- Artículo doce (`BOE-A-1979-23709/a12`) -/
noncomputable def cov_a12 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a12»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a12», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a12_ok : cov_a12.ok = true := by decide +kernel
theorem cov_a12_complete : cov_a12.complete = true := by decide +kernel

/-- Artículo trece (`BOE-A-1979-23709/a13`) -/
noncomputable def cov_a13 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a13»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a13», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a13_ok : cov_a13.ok = true := by decide +kernel
theorem cov_a13_complete : cov_a13.complete = true := by decide +kernel

/-- Artículo catorce (`BOE-A-1979-23709/a14`) -/
noncomputable def cov_a14 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a14»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a14», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a14_ok : cov_a14.ok = true := by decide +kernel
theorem cov_a14_complete : cov_a14.complete = true := by decide +kernel

/-- Artículo quince (`BOE-A-1979-23709/a15`) -/
noncomputable def cov_a15 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a15»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a15», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a15_ok : cov_a15.ok = true := by decide +kernel
theorem cov_a15_complete : cov_a15.complete = true := by decide +kernel

/-- Artículo dieciséis (`BOE-A-1979-23709/a16`) -/
noncomputable def cov_a16 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a16»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a16», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a16», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a16», "3", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a16», "4", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a16», "5", some 4⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a16_ok : cov_a16.ok = true := by decide +kernel
theorem cov_a16_complete : cov_a16.complete = true := by decide +kernel

/-- Artículo diecisiete (`BOE-A-1979-23709/a17`) -/
noncomputable def cov_a17 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a17»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a17», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a17», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a17_ok : cov_a17.ok = true := by decide +kernel
theorem cov_a17_complete : cov_a17.complete = true := by decide +kernel

/-- Artículo dieciocho (`BOE-A-1979-23709/a18`) -/
noncomputable def cov_a18 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a18»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a18», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a18_ok : cov_a18.ok = true := by decide +kernel
theorem cov_a18_complete : cov_a18.complete = true := by decide +kernel

/-- Artículo diecinueve (`BOE-A-1979-23709/a19`) -/
noncomputable def cov_a19 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a19»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a19», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a19», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a19_ok : cov_a19.ok = true := by decide +kernel
theorem cov_a19_complete : cov_a19.complete = true := by decide +kernel

/-- Artículo veinte (`BOE-A-1979-23709/a20`) -/
noncomputable def cov_a20 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a20»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a20», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a20_ok : cov_a20.ok = true := by decide +kernel
theorem cov_a20_complete : cov_a20.complete = true := by decide +kernel

/-- Artículo veintiuno (`BOE-A-1979-23709/a21`) -/
noncomputable def cov_a21 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a21»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a21», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a21_ok : cov_a21.ok = true := by decide +kernel
theorem cov_a21_complete : cov_a21.complete = true := by decide +kernel

/-- Artículo veintidós (`BOE-A-1979-23709/a22`) -/
noncomputable def cov_a22 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a22»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a22», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a22_ok : cov_a22.ok = true := by decide +kernel
theorem cov_a22_complete : cov_a22.complete = true := by decide +kernel

/-- Artículo veintitrés (`BOE-A-1979-23709/a23`) -/
noncomputable def cov_a23 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a23»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a23», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a23», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a23_ok : cov_a23.ok = true := by decide +kernel
theorem cov_a23_complete : cov_a23.complete = true := by decide +kernel

/-- Artículo veinticuatro (`BOE-A-1979-23709/a24`) -/
noncomputable def cov_a24 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a24»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a24», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a24_ok : cov_a24.ok = true := by decide +kernel
theorem cov_a24_complete : cov_a24.complete = true := by decide +kernel

/-- Artículo veinticinco (`BOE-A-1979-23709/a25`) -/
noncomputable def cov_a25 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a25»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a25», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a25», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a25_ok : cov_a25.ok = true := by decide +kernel
theorem cov_a25_complete : cov_a25.complete = true := by decide +kernel

/-- Artículo veintiséis (`BOE-A-1979-23709/a26`) -/
noncomputable def cov_a26 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a26»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a26», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a26_ok : cov_a26.ok = true := by decide +kernel
theorem cov_a26_complete : cov_a26.complete = true := by decide +kernel

/-- Artículo veintisiete (`BOE-A-1979-23709/a27`) -/
noncomputable def cov_a27 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a27»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a27», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a27», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a27», "2/a", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a27», "2/b", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a27», "2/c", some 4⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a27», "2/d", some 5⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a27», "2/e", some 6⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a27», "2/f", some 7⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7]
}
theorem cov_a27_ok : cov_a27.ok = true := by decide +kernel
theorem cov_a27_complete : cov_a27.complete = true := by decide +kernel

/-- Artículo veintiocho (`BOE-A-1979-23709/a28`) -/
noncomputable def cov_a28 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a28»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a28», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a28», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a28_ok : cov_a28.ok = true := by decide +kernel
theorem cov_a28_complete : cov_a28.complete = true := by decide +kernel

/-- Artículo veintinueve (`BOE-A-1979-23709/a29`) -/
noncomputable def cov_a29 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a29»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a29», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a29», "1/a", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a29», "1/b", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a29», "2", some 3⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a29_ok : cov_a29.ok = true := by decide +kernel
theorem cov_a29_complete : cov_a29.complete = true := by decide +kernel

/-- Artículo treinta (`BOE-A-1979-23709/a30`) -/
noncomputable def cov_a30 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a30»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a30», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a30_ok : cov_a30.ok = true := by decide +kernel
theorem cov_a30_complete : cov_a30.complete = true := by decide +kernel

/-- Artículo treinta y uno (`BOE-A-1979-23709/a31`) -/
noncomputable def cov_a31 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a31»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a31», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a31_ok : cov_a31.ok = true := by decide +kernel
theorem cov_a31_complete : cov_a31.complete = true := by decide +kernel

/-- Artículo treinta y dos (`BOE-A-1979-23709/a32`) [curated Hohfeldian rules] -/
noncomputable def cov_a32 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a32»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a32», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno, el Defensor del Pueblo, cincuenta Diputados y cincuenta Senadores",
          what := "interponer recurso de inconstitucionalidad contra Estatutos de Autonomía, Leyes del Estado, disposiciones y actos con fuerza de ley del Estado o de las Comunidades Autónomas, Tratados Internacionales y Reglamentos de las Cámaras y de las Cortes Generales",
          quote := "Uno. Están legitimados para el ejercicio del recurso de inconstitucionalidad cuando se trate de Estatutos de Autonomía y demás Leyes del Estado, orgánicas o en cualesquiera de sus formas, y disposiciones normativas y actos del Estado o de las Comunidades Autónomas con fuerza de ley, Tratados Internacionales y Reglamentos de las Cámaras y de las Cortes Generales:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a32», "1/a", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "interponer recurso de inconstitucionalidad contra Estatutos de Autonomía, Leyes del Estado, disposiciones y actos con fuerza de ley del Estado o de las Comunidades Autónomas, Tratados Internacionales y Reglamentos de las Cámaras y de las Cortes Generales",
          quote := "a) El Presidente del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a32», "1/b", some 2⟩,
      rules := [
        {
          kind := .power,
          who := "El Defensor del Pueblo",
          what := "interponer recurso de inconstitucionalidad contra Estatutos de Autonomía, Leyes del Estado, disposiciones y actos con fuerza de ley del Estado o de las Comunidades Autónomas, Tratados Internacionales y Reglamentos de las Cámaras y de las Cortes Generales",
          quote := "b) El Defensor del Pueblo."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a32», "1/c", some 3⟩,
      rules := [
        {
          kind := .power,
          who := "Cincuenta Diputados",
          what := "interponer recurso de inconstitucionalidad contra Estatutos de Autonomía, Leyes del Estado, disposiciones y actos con fuerza de ley del Estado o de las Comunidades Autónomas, Tratados Internacionales y Reglamentos de las Cámaras y de las Cortes Generales",
          amt := "cincuenta Diputados",
          quote := "c) Cincuenta Diputados."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a32», "1/d", some 4⟩,
      rules := [
        {
          kind := .power,
          who := "Cincuenta Senadores",
          what := "interponer recurso de inconstitucionalidad contra Estatutos de Autonomía, Leyes del Estado, disposiciones y actos con fuerza de ley del Estado o de las Comunidades Autónomas, Tratados Internacionales y Reglamentos de las Cámaras y de las Cortes Generales",
          amt := "cincuenta Senadores",
          quote := "d) Cincuenta Senadores."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a32», "2", some 5⟩,
      rules := [
        {
          kind := .power,
          who := "Los órganos colegiados ejecutivos y las Asambleas de las Comunidades Autónomas",
          what := "interponer recurso de inconstitucionalidad contra Leyes, disposiciones o actos con fuerza de Ley del Estado que puedan afectar a su propio ámbito de autonomía",
          cond := ["previo acuerdo adoptado al efecto"],
          quote := "Dos. Para el ejercicio del recurso de inconstitucionalidad contra las Leyes, disposiciones o actos con fuerza de Ley del Estado que puedan afectar a su propio ámbito de autonomía, están también legitimados los órganos colegiados ejecutivos y las Asambleas de las Comunidades Autónomas, previo acuerdo adoptado al efecto."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a32_ok : cov_a32.ok = true := by decide +kernel
theorem cov_a32_complete : cov_a32.complete = true := by decide +kernel

/-- Artículo treinta y tres (`BOE-A-1979-23709/a33`) [curated Hohfeldian rules] -/
noncomputable def cov_a33 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a33»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a33», "1", some 0⟩,
      rules := [
        {
          kind := .procedure,
          who := "Quienes ejercitan el recurso de inconstitucionalidad",
          what := "formularlo mediante demanda ante el Tribunal Constitucional que identifique a los recurrentes y comisionados, concrete la norma impugnada y precise el precepto constitucional infringido",
          when := "tres meses a partir de la publicación de la Ley, disposición o acto con fuerza de Ley impugnado",
          quote := "1. El recurso de inconstitucionalidad se formulará dentro del plazo de tres meses a partir de la publicación de la Ley, disposición o acto con fuerza de Ley impugnado mediante demanda presentada ante el Tribunal Constitucional, en la que deberán expresarse las circunstancias de identidad de las personas u órganos que ejercitan la acción y, en su caso, de sus comisionados, concretar la Ley, disposición o acto impugnado, en todo o en parte, y precisar el precepto constitucional que se entiende infringido."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a33», "2", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno y los órganos colegiados ejecutivos de las Comunidades Autónomas",
          what := "interponer el recurso de inconstitucionalidad en plazo ampliado",
          cond := ["se cumplen los requisitos de las letras a) a c) con la finalidad de evitar la interposición del recurso"],
          when := "nueve meses",
          refs := [⟨EsLaw.Laws.LOTC.«a33», "1", some 0⟩],
          quote := "2. No obstante lo dispuesto en el apartado anterior, el Presidente del Gobierno y los órganos colegiados ejecutivos de las Comunidades Autónomas podrán interponer el recurso de inconstitucionalidad en el plazo de nueve meses contra leyes, disposiciones o actos con fuerza de Ley en relación con las cuales, y con la finalidad de evitar la interposición del recurso, se cumplan los siguientes requisitos:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a33», "2/a", some 2⟩,
      rules := [
        {
          kind := .procedure,
          who := "La Comisión Bilateral de Cooperación entre la Administración General del Estado y la Comunidad Autónoma",
          what := "se reúne, a solicitud de cualquiera de las dos Administraciones",
          cond := ["requisito del plazo de nueve meses"],
          quote := "a) Que se reúna la Comisión Bilateral de Cooperación entre la Administración General del Estado y la respectiva Comunidad Autónoma, pudiendo solicitar su convocatoria cualquiera de las dos Administraciones."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a33», "2/b", some 3⟩,
      rules := [
        {
          kind := .procedure,
          who := "La Comisión Bilateral de Cooperación",
          what := "adopta un acuerdo de iniciación de negociaciones para resolver las discrepancias, que puede instar la modificación del texto y referirse a la invocación de la suspensión",
          cond := ["requisito del plazo de nueve meses"],
          quote := "b) Que en el seno de la mencionada Comisión Bilateral se haya adoptado un acuerdo sobre iniciación de negociaciones para resolver las discrepancias, pudiendo instar, en su caso, la modificación del texto normativo. Este acuerdo podrá hacer referencia a la invocación o no de la suspensión de la norma en el caso de presentarse el recurso en el plazo previsto en este apartado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a33», "2/c", some 4⟩,
      rules := [
        {
          kind := .duty,
          who := "El Presidente del Gobierno y los órganos colegiados ejecutivos de las Comunidades Autónomas",
          what := "poner el acuerdo en conocimiento del Tribunal Constitucional y publicarlo en el BOE y en el Diario Oficial de la Comunidad Autónoma",
          cond := ["requisito del plazo de nueve meses"],
          when := "tres meses siguientes a la publicación de la norma",
          quote := "c) Que el acuerdo sea puesto en conocimiento del Tribunal Constitucional por los órganos anteriormente mencionados dentro de los tres meses siguientes a la publicación de la Ley, disposición o acto con fuerza de Ley, y se inserte en el \"Boletín Oficial del Estado'' y en el \"Diario Oficial'' de la Comunidad Autónoma correspondiente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a33», "3", some 5⟩,
      rules := [
        {
          kind := .effect,
          who := "Los demás órganos y personas legitimados por el artículo 32",
          what := "conservan la facultad de interponer el recurso de inconstitucionalidad",
          refs := [⟨EsLaw.Laws.LOTC.«a32», "", none⟩],
          quote := "3. Lo señalado en el apartado anterior se entiende sin perjuicio de la facultad de interposición del recurso de inconstitucionalidad por los demás órganos y personas a que hace referencia el artículo 32."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a33_ok : cov_a33.ok = true := by decide +kernel
theorem cov_a33_complete : cov_a33.complete = true := by decide +kernel

/-- Artículo treinta y cuatro (`BOE-A-1979-23709/a34`) -/
noncomputable def cov_a34 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a34»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a34», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a34», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a34_ok : cov_a34.ok = true := by decide +kernel
theorem cov_a34_complete : cov_a34.complete = true := by decide +kernel

/-- Artículo treinta y cinco (`BOE-A-1979-23709/a35`) [curated Hohfeldian rules] -/
noncomputable def cov_a35 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a35»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a35», "1", some 0⟩,
      rules := [
        {
          kind := .duty,
          who := "Los Jueces y Tribunales",
          what := "plantear la cuestión de inconstitucionalidad al Tribunal Constitucional",
          cond := ["consideran, de oficio o a instancia de parte, que una norma con rango de Ley aplicable al caso y de cuya validez dependa el fallo puede ser contraria a la Constitución"],
          quote := "Uno. Cuando un Juez o Tribunal, de oficio o a instancia de parte, considere que una norma con rango de Ley aplicable al caso y de cuya validez dependa el fallo pueda ser contraria a la Constitución, planteará la cuestión al Tribunal Constitucional con sujeción a lo dispuesto en esta Ley."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a35», "2", some 1⟩,
      rules := [
        {
          kind := .procedure,
          who := "El órgano judicial",
          what := "plantear la cuestión sólo una vez concluso el procedimiento y dentro del plazo para dictar sentencia, concretando la norma, el precepto constitucional infringido y la relevancia para el fallo",
          quote := "Dos. El órgano judicial sólo podrá plantear la cuestión una vez concluso el procedimiento y dentro del plazo para dictar sentencia, o la resolución jurisdiccional que procediese, y deberá concretar la ley o norma con fuerza de ley cuya constitucionalidad se cuestiona, el precepto constitucional que se supone infringido y especificar o justificar en qué medida la decisión del proceso depende de la validez de la norma en cuestión."
        },
        {
          kind := .duty,
          who := "El órgano judicial",
          what := "oír a las partes y al Ministerio Fiscal antes de decidir por auto y resolver después",
          when := "plazo común e improrrogable de 10 días para alegar; tres días para resolver",
          quote := "Antes de adoptar mediante auto su decisión definitiva, el órgano judicial oirá a las partes y al Ministerio Fiscal para que en el plazo común e improrrogable de 10 días puedan alegar lo que deseen sobre la pertinencia de plantear la cuestión de inconstitucionalidad, o sobre el fondo de ésta; seguidamente y sin más trámite, el juez resolverá en el plazo de tres días."
        },
        {
          kind := .exemption,
          who := "El auto que decide sobre el planteamiento de la cuestión",
          what := "no es susceptible de recurso de ninguna clase",
          quote := "Dicho auto no será susceptible de recurso de ninguna clase."
        },
        {
          kind := .permission,
          who := "Las partes",
          what := "intentar de nuevo la cuestión de inconstitucionalidad en las sucesivas instancias o grados",
          cond := ["mientras no haya sentencia firme"],
          quote := "No obstante, la cuestión de inconstitucionalidad podrá ser intentada de nuevo en las sucesivas instancias o grados en tanto no se llegue a sentencia firme."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a35», "3", some 2⟩,
      rules := [
        {
          kind := .effect,
          who := "El planteamiento de la cuestión de constitucionalidad",
          what := "suspende provisionalmente el proceso judicial hasta que el Tribunal Constitucional se pronuncie sobre su admisión y, admitida, hasta que resuelva definitivamente",
          quote := "Tres. El planteamiento de la cuestión de constitucionalidad originará la suspensión provisional de las actuaciones en el proceso judicial hasta que el Tribunal Constitucional se pronuncie sobre su admisión. Producida ésta el proceso judicial permanecerá suspendido hasta que el Tribunal Constitucional resuelva definitivamente sobre la cuestión."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a35_ok : cov_a35.ok = true := by decide +kernel
theorem cov_a35_complete : cov_a35.complete = true := by decide +kernel

/-- Artículo treinta y seis (`BOE-A-1979-23709/a36`) -/
noncomputable def cov_a36 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a36»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a36», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a36_ok : cov_a36.ok = true := by decide +kernel
theorem cov_a36_complete : cov_a36.complete = true := by decide +kernel

/-- Artículo treinta y siete (`BOE-A-1979-23709/a37`) -/
noncomputable def cov_a37 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a37»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a37», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a37», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a37», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a37_ok : cov_a37.ok = true := by decide +kernel
theorem cov_a37_complete : cov_a37.complete = true := by decide +kernel

/-- Artículo treinta y ocho (`BOE-A-1979-23709/a38`) -/
noncomputable def cov_a38 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a38»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a38», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a38», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a38», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a38_ok : cov_a38.ok = true := by decide +kernel
theorem cov_a38_complete : cov_a38.complete = true := by decide +kernel

/-- Artículo treinta y nueve (`BOE-A-1979-23709/a39`) -/
noncomputable def cov_a39 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a39»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a39», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a39», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a39_ok : cov_a39.ok = true := by decide +kernel
theorem cov_a39_complete : cov_a39.complete = true := by decide +kernel

/-- Artículo cuarenta (`BOE-A-1979-23709/a40`) -/
noncomputable def cov_a40 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a40»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a40», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a40», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a40_ok : cov_a40.ok = true := by decide +kernel
theorem cov_a40_complete : cov_a40.complete = true := by decide +kernel

/-- Artículo cuarenta y uno (`BOE-A-1979-23709/a41`) -/
noncomputable def cov_a41 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a41»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a41», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a41», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a41», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a41_ok : cov_a41.ok = true := by decide +kernel
theorem cov_a41_complete : cov_a41.complete = true := by decide +kernel

/-- Artículo cuarenta y dos (`BOE-A-1979-23709/a42`) -/
noncomputable def cov_a42 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a42»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a42», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a42_ok : cov_a42.ok = true := by decide +kernel
theorem cov_a42_complete : cov_a42.complete = true := by decide +kernel

/-- Artículo cuarenta y tres (`BOE-A-1979-23709/a43`) [curated Hohfeldian rules] -/
noncomputable def cov_a43 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a43»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a43», "1", some 0⟩,
      rules := [
        {
          kind := .right,
          who := "Quien sufre la violación de un derecho o libertad susceptible de amparo",
          what := "recurrir en amparo las violaciones originadas por disposiciones, actos, omisiones o vías de hecho del Gobierno o de los órganos ejecutivos colegiados de las Comunidades Autónomas, o de sus autoridades, funcionarios o agentes",
          cond := ["una vez agotada la vía judicial procedente"],
          quote := "Uno. Las violaciones de los derechos y libertades antes referidos originadas por disposiciones, actos jurídicos, omisiones o simple vía de hecho del Gobierno o de sus autoridades o funcionarios, o de los órganos ejecutivos colegiados de las comunidades autónomas o de sus autoridades o funcionarios o agentes, podrán dar lugar al recurso de amparo una vez que se haya agotado la vía judicial procedente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a43», "2", some 1⟩,
      rules := [
        {
          kind := .procedure,
          who := "Quien interpone el recurso de amparo del artículo 43",
          what := "interponerlo en plazo",
          when := "veinte días siguientes a la notificación de la resolución recaída en el previo proceso judicial",
          quote := "Dos. El plazo para interponer el recurso de amparo constitucional será el de los veinte días siguientes a la notificación de la resolución recaída en el previo proceso judicial."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a43», "3", some 2⟩,
      rules := [
        {
          kind := .prohibition,
          who := "Quien interpone el recurso de amparo del artículo 43",
          what := "fundarlo en algo distinto de la infracción, por una resolución firme, de los preceptos constitucionales que reconocen derechos o libertades susceptibles de amparo",
          quote := "Tres. El recurso sólo podrá fundarse en la infracción por una resolución firme de los preceptos constitucionales que reconocen los derechos o libertades susceptibles de amparo."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a43_ok : cov_a43.ok = true := by decide +kernel
theorem cov_a43_complete : cov_a43.complete = true := by decide +kernel

/-- Artículo cuarenta y cuatro (`BOE-A-1979-23709/a44`) [curated Hohfeldian rules] -/
noncomputable def cov_a44 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a44»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a44», "1", some 0⟩,
      rules := [
        {
          kind := .right,
          who := "Quien sufre una violación de un derecho o libertad susceptible de amparo originada inmediata y directamente por un órgano judicial",
          what := "recurrir en amparo",
          cond := ["se cumplen los requisitos de las letras a) a c)"],
          quote := "1. Las violaciones de los derechos y libertades susceptibles de amparo constitucional, que tuvieran su origen inmediato y directo en un acto u omisión de un órgano judicial, podrán dar lugar a este recurso siempre que se cumplan los requisitos siguientes:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a44», "1/a", some 1⟩,
      rules := [
        {
          kind := .procedure,
          who := "El recurrente en amparo (art. 44)",
          what := "haber agotado todos los medios de impugnación previstos por las normas procesales para el caso dentro de la vía judicial",
          quote := "a) Que se hayan agotado todos los medios de impugnación previstos por las normas procesales para el caso concreto dentro de la vía judicial."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a44», "1/b", some 2⟩,
      rules := [
        {
          kind := .procedure,
          who := "El recurrente en amparo (art. 44)",
          what := "que la violación sea imputable de modo inmediato y directo a una acción u omisión del órgano judicial",
          quote := "b) Que la violación del derecho o libertad sea imputable de modo inmediato y directo a una acción u omisión del órgano judicial con independencia de los hechos que dieron lugar al proceso en que aquellas se produjeron, acerca de los que, en ningún caso, entrará a conocer el Tribunal Constitucional."
        },
        {
          kind := .prohibition,
          who := "El Tribunal Constitucional",
          what := "conocer de los hechos que dieron lugar al proceso en que se produjo la violación",
          quote := "b) Que la violación del derecho o libertad sea imputable de modo inmediato y directo a una acción u omisión del órgano judicial con independencia de los hechos que dieron lugar al proceso en que aquellas se produjeron, acerca de los que, en ningún caso, entrará a conocer el Tribunal Constitucional."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a44», "1/c", some 3⟩,
      rules := [
        {
          kind := .procedure,
          who := "El recurrente en amparo (art. 44)",
          what := "haber denunciado formalmente en el proceso la vulneración tan pronto como hubiera lugar",
          cond := ["si hubo oportunidad"],
          quote := "c) Que se haya denunciado formalmente en el proceso, si hubo oportunidad, la vulneración del derecho constitucional tan pronto como, una vez conocida, hubiera lugar para ello."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a44», "2", some 4⟩,
      rules := [
        {
          kind := .procedure,
          who := "El recurrente en amparo (art. 44)",
          what := "interponer el recurso en plazo",
          when := "30 días a partir de la notificación de la resolución recaída en el proceso judicial",
          quote := "2. El plazo para interponer el recurso de amparo será de 30 días, a partir de la notificación de la resolución recaída en el proceso judicial."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a44_ok : cov_a44.ok = true := by decide +kernel
theorem cov_a44_complete : cov_a44.complete = true := by decide +kernel

/-- Artículo cuarenta y cinco (`BOE-A-1979-23709/a45`) -/
noncomputable def cov_a45 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a45»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a45», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a45_ok : cov_a45.ok = true := by decide +kernel
theorem cov_a45_complete : cov_a45.complete = true := by decide +kernel

/-- Artículo cuarenta y seis (`BOE-A-1979-23709/a46`) [curated Hohfeldian rules] -/
noncomputable def cov_a46 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a46»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a46», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "Las personas y órganos de las letras a) y b)",
          what := "interponer el recurso de amparo constitucional",
          quote := "Uno. Están legitimados para interponer el recurso de amparo constitucional:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a46», "1/a", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "La persona directamente afectada, el Defensor del Pueblo y el Ministerio Fiscal",
          what := "interponer el recurso de amparo en los casos de los artículos 42 y 45",
          refs := [⟨EsLaw.Laws.LOTC.«a42», "", none⟩, ⟨EsLaw.Laws.LOTC.«a45», "", none⟩],
          quote := "a) En los casos de los artículos cuarenta y dos y cuarenta y cinco, la persona directamente afectada, el Defensor del Pueblo y el Ministerio Fiscal."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a46», "1/b", some 2⟩,
      rules := [
        {
          kind := .power,
          who := "Quienes hayan sido parte en el proceso judicial correspondiente, el Defensor del Pueblo y el Ministerio Fiscal",
          what := "interponer el recurso de amparo en los casos de los artículos 43 y 44",
          refs := [⟨EsLaw.Laws.LOTC.«a43», "", none⟩, ⟨EsLaw.Laws.LOTC.«a44», "", none⟩],
          quote := "b) En los casos de los artículos cuarenta y tres y cuarenta y cuatro, quienes hayan sido parte en el proceso judicial correspondiente, el Defensor del Pueblo y el Ministerio Fiscal."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a46», "2", some 3⟩,
      rules := [
        {
          kind := .duty,
          who := "La Sala competente para conocer del amparo",
          what := "comunicar el recurso a los posibles agraviados conocidos y ordenar anunciar su interposición en el BOE, con carácter preferente",
          cond := ["el recurso lo promueve el Defensor del Pueblo o el Ministerio Fiscal"],
          quote := "Dos. Si el recurso se promueve por el Defensor del Pueblo o el Ministerio Fiscal, la Sala competente para conocer del amparo constitucional lo comunicara a los posibles agraviados que fueran conocidos y ordenará anunciar la interposición del recurso en el «Boletín Oficial del Estado» a efectos de comparecencia de otros posibles interesados. Dicha publicación tendrá carácter preferente."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a46_ok : cov_a46.ok = true := by decide +kernel
theorem cov_a46_complete : cov_a46.complete = true := by decide +kernel

/-- Artículo cuarenta y siete (`BOE-A-1979-23709/a47`) -/
noncomputable def cov_a47 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a47»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a47», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a47», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a47_ok : cov_a47.ok = true := by decide +kernel
theorem cov_a47_complete : cov_a47.complete = true := by decide +kernel

/-- Artículo cuarenta y ocho (`BOE-A-1979-23709/a48`) -/
noncomputable def cov_a48 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a48»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a48», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a48_ok : cov_a48.ok = true := by decide +kernel
theorem cov_a48_complete : cov_a48.complete = true := by decide +kernel

/-- Artículo cuarenta y nueve (`BOE-A-1979-23709/a49`) -/
noncomputable def cov_a49 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a49»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a49», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a49», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a49», "2/a", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a49», "2/b", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a49», "3", some 4⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a49», "4", some 5⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a49_ok : cov_a49.ok = true := by decide +kernel
theorem cov_a49_complete : cov_a49.complete = true := by decide +kernel

/-- Artículo cincuenta (`BOE-A-1979-23709/a50`) -/
noncomputable def cov_a50 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a50»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a50», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a50», "1/a", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a50», "1/b", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a50», "2", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a50», "3", some 4⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a50», "4", some 5⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a50_ok : cov_a50.ok = true := by decide +kernel
theorem cov_a50_complete : cov_a50.complete = true := by decide +kernel

/-- Artículo cincuenta y uno (`BOE-A-1979-23709/a51`) -/
noncomputable def cov_a51 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a51»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a51», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a51», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a51_ok : cov_a51.ok = true := by decide +kernel
theorem cov_a51_complete : cov_a51.complete = true := by decide +kernel

/-- Artículo cincuenta y dos (`BOE-A-1979-23709/a52`) -/
noncomputable def cov_a52 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a52»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a52», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a52», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a52», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a52_ok : cov_a52.ok = true := by decide +kernel
theorem cov_a52_complete : cov_a52.complete = true := by decide +kernel

/-- Artículo cincuenta y tres (`BOE-A-1979-23709/a53`) -/
noncomputable def cov_a53 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a53»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a53», "", none⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a53», "a", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a53», "b", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none, some 0, some 1]
}
theorem cov_a53_ok : cov_a53.ok = true := by decide +kernel
theorem cov_a53_complete : cov_a53.complete = true := by decide +kernel

/-- Artículo cincuenta y cuatro (`BOE-A-1979-23709/a54`) -/
noncomputable def cov_a54 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a54»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a54», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a54_ok : cov_a54.ok = true := by decide +kernel
theorem cov_a54_complete : cov_a54.complete = true := by decide +kernel

/-- Artículo cincuenta y cinco (`BOE-A-1979-23709/a55`) -/
noncomputable def cov_a55 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a55»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a55», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a55», "1/a", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a55», "1/b", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a55», "1/c", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a55», "2", some 4⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a55_ok : cov_a55.ok = true := by decide +kernel
theorem cov_a55_complete : cov_a55.complete = true := by decide +kernel

/-- Artículo cincuenta y seis (`BOE-A-1979-23709/a56`) -/
noncomputable def cov_a56 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a56»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a56», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a56», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a56», "3", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a56», "4", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a56», "5", some 4⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a56», "6", some 5⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a56_ok : cov_a56.ok = true := by decide +kernel
theorem cov_a56_complete : cov_a56.complete = true := by decide +kernel

/-- Artículo cincuenta y siete (`BOE-A-1979-23709/a57`) -/
noncomputable def cov_a57 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a57»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a57», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a57_ok : cov_a57.ok = true := by decide +kernel
theorem cov_a57_complete : cov_a57.complete = true := by decide +kernel

/-- Artículo cincuenta y ocho (`BOE-A-1979-23709/a58`) -/
noncomputable def cov_a58 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a58»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a58», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a58», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a58_ok : cov_a58.ok = true := by decide +kernel
theorem cov_a58_complete : cov_a58.complete = true := by decide +kernel

/-- Artículo cincuenta y nueve (`BOE-A-1979-23709/a59`) -/
noncomputable def cov_a59 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a59»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a59», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a59», "1/a", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a59», "1/b", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a59», "1/c", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a59», "2", some 4⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a59_ok : cov_a59.ok = true := by decide +kernel
theorem cov_a59_complete : cov_a59.complete = true := by decide +kernel

/-- Artículo sesenta (`BOE-A-1979-23709/a60`) -/
noncomputable def cov_a60 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a60»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a60», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a60_ok : cov_a60.ok = true := by decide +kernel
theorem cov_a60_complete : cov_a60.complete = true := by decide +kernel

/-- Artículo sesenta y uno (`BOE-A-1979-23709/a61`) -/
noncomputable def cov_a61 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a61»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a61», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a61», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a61», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a61_ok : cov_a61.ok = true := by decide +kernel
theorem cov_a61_complete : cov_a61.complete = true := by decide +kernel

/-- Artículo sesenta y dos (`BOE-A-1979-23709/a62`) -/
noncomputable def cov_a62 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a62»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a62», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a62_ok : cov_a62.ok = true := by decide +kernel
theorem cov_a62_complete : cov_a62.complete = true := by decide +kernel

/-- Artículo sesenta y tres (`BOE-A-1979-23709/a63`) -/
noncomputable def cov_a63 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a63»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a63», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a63», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a63», "3", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a63», "4", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a63», "5", some 4⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a63_ok : cov_a63.ok = true := by decide +kernel
theorem cov_a63_complete : cov_a63.complete = true := by decide +kernel

/-- Artículo sesenta y cuatro (`BOE-A-1979-23709/a64`) -/
noncomputable def cov_a64 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a64»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a64», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a64», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a64», "3", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a64», "4", some 3⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a64_ok : cov_a64.ok = true := by decide +kernel
theorem cov_a64_complete : cov_a64.complete = true := by decide +kernel

/-- Artículo sesenta y cinco (`BOE-A-1979-23709/a65`) -/
noncomputable def cov_a65 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a65»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a65», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a65», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a65_ok : cov_a65.ok = true := by decide +kernel
theorem cov_a65_complete : cov_a65.complete = true := by decide +kernel

/-- Artículo sesenta y seis (`BOE-A-1979-23709/a66`) -/
noncomputable def cov_a66 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a66»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a66», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a66_ok : cov_a66.ok = true := by decide +kernel
theorem cov_a66_complete : cov_a66.complete = true := by decide +kernel

/-- Artículo sesenta y siete (`BOE-A-1979-23709/a67`) -/
noncomputable def cov_a67 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a67»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a67», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a67_ok : cov_a67.ok = true := by decide +kernel
theorem cov_a67_complete : cov_a67.complete = true := by decide +kernel

/-- Artículo sesenta y ocho (`BOE-A-1979-23709/a68`) -/
noncomputable def cov_a68 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a68»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a68», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a68», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a68», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a68_ok : cov_a68.ok = true := by decide +kernel
theorem cov_a68_complete : cov_a68.complete = true := by decide +kernel

/-- Artículo sesenta y nueve (`BOE-A-1979-23709/a69`) -/
noncomputable def cov_a69 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a69»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a69», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a69», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a69_ok : cov_a69.ok = true := by decide +kernel
theorem cov_a69_complete : cov_a69.complete = true := by decide +kernel

/-- Artículo setenta (`BOE-A-1979-23709/a70`) -/
noncomputable def cov_a70 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a70»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a70», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a70», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a70_ok : cov_a70.ok = true := by decide +kernel
theorem cov_a70_complete : cov_a70.complete = true := by decide +kernel

/-- Artículo setenta y uno (`BOE-A-1979-23709/a71`) -/
noncomputable def cov_a71 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a71»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a71», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a71», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a71_ok : cov_a71.ok = true := by decide +kernel
theorem cov_a71_complete : cov_a71.complete = true := by decide +kernel

/-- Artículo setenta y dos (`BOE-A-1979-23709/a72`) -/
noncomputable def cov_a72 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a72»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a72», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a72», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a72», "3", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a72», "3/a", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a72», "3/b", some 4⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a72_ok : cov_a72.ok = true := by decide +kernel
theorem cov_a72_complete : cov_a72.complete = true := by decide +kernel

/-- Artículo setenta y tres (`BOE-A-1979-23709/a73`) -/
noncomputable def cov_a73 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a73»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a73», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a73», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a73_ok : cov_a73.ok = true := by decide +kernel
theorem cov_a73_complete : cov_a73.complete = true := by decide +kernel

/-- Artículo setenta y cuatro (`BOE-A-1979-23709/a74`) -/
noncomputable def cov_a74 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a74»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a74», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a74_ok : cov_a74.ok = true := by decide +kernel
theorem cov_a74_complete : cov_a74.complete = true := by decide +kernel

/-- Artículo setenta y cinco (`BOE-A-1979-23709/a75`) -/
noncomputable def cov_a75 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a75»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a75_ok : cov_a75.ok = true := by decide +kernel
theorem cov_a75_complete : cov_a75.complete = true := by decide +kernel

/-- Artículo setenta y cinco bis (`BOE-A-1979-23709/a75bis`) -/
noncomputable def cov_a75bis : Coverage := {
  sec := EsLaw.Laws.LOTC.«a75bis»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75bis», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75bis», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a75bis_ok : cov_a75bis.ok = true := by decide +kernel
theorem cov_a75bis_complete : cov_a75bis.complete = true := by decide +kernel

/-- Artículo setenta y cinco ter (`BOE-A-1979-23709/a75ter`) -/
noncomputable def cov_a75ter : Coverage := {
  sec := EsLaw.Laws.LOTC.«a75ter»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75ter», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75ter», "1/a", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75ter», "1/b", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75ter», "1/c", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75ter», "2", some 4⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75ter», "3", some 5⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75ter», "4", some 6⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6]
}
theorem cov_a75ter_ok : cov_a75ter.ok = true := by decide +kernel
theorem cov_a75ter_complete : cov_a75ter.complete = true := by decide +kernel

/-- Artículo setenta y cinco quater (`BOE-A-1979-23709/a75quater`) -/
noncomputable def cov_a75quater : Coverage := {
  sec := EsLaw.Laws.LOTC.«a75quater»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75quater», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75quater», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a75quater_ok : cov_a75quater.ok = true := by decide +kernel
theorem cov_a75quater_complete : cov_a75quater.complete = true := by decide +kernel

/-- Artículo setenta y cinco quinquies (`BOE-A-1979-23709/a75quinquies`) -/
noncomputable def cov_a75quinquies : Coverage := {
  sec := EsLaw.Laws.LOTC.«a75quinquies»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75quinquies», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75quinquies», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75quinquies», "3", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75quinquies», "4", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75quinquies», "5", some 4⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a75quinquies», "6", some 5⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a75quinquies_ok : cov_a75quinquies.ok = true := by decide +kernel
theorem cov_a75quinquies_complete : cov_a75quinquies.complete = true := by decide +kernel

/-- Artículo setenta y seis (`BOE-A-1979-23709/a76`) -/
noncomputable def cov_a76 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a76»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a76», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a76_ok : cov_a76.ok = true := by decide +kernel
theorem cov_a76_complete : cov_a76.complete = true := by decide +kernel

/-- Artículo setenta y siete (`BOE-A-1979-23709/a77`) -/
noncomputable def cov_a77 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a77»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a77», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a77_ok : cov_a77.ok = true := by decide +kernel
theorem cov_a77_complete : cov_a77.complete = true := by decide +kernel

/-- Artículo setenta y ocho (`BOE-A-1979-23709/a78`) -/
noncomputable def cov_a78 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a78»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a78», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a78», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a78», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a78_ok : cov_a78.ok = true := by decide +kernel
theorem cov_a78_complete : cov_a78.complete = true := by decide +kernel

/-- Artículo setenta y nueve (`BOE-A-1979-23709/a79`) -/
noncomputable def cov_a79 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a79»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a79», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a79», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a79», "3", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a79», "4", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a79», "5", some 4⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a79», "6", some 5⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a79», "7", some 6⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a79», "8", some 7⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a79», "9", some 8⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8]
}
theorem cov_a79_ok : cov_a79.ok = true := by decide +kernel
theorem cov_a79_complete : cov_a79.complete = true := by decide +kernel

/-- Artículo ochenta (`BOE-A-1979-23709/a80`) -/
noncomputable def cov_a80 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a80»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a80», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a80_ok : cov_a80.ok = true := by decide +kernel
theorem cov_a80_complete : cov_a80.complete = true := by decide +kernel

/-- Artículo ochenta y uno (`BOE-A-1979-23709/a81`) -/
noncomputable def cov_a81 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a81»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a81», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a81», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a81», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a81_ok : cov_a81.ok = true := by decide +kernel
theorem cov_a81_complete : cov_a81.complete = true := by decide +kernel

/-- Artículo ochenta y dos (`BOE-A-1979-23709/a82`) -/
noncomputable def cov_a82 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a82»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a82», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a82», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a82_ok : cov_a82.ok = true := by decide +kernel
theorem cov_a82_complete : cov_a82.complete = true := by decide +kernel

/-- Artículo ochenta y tres (`BOE-A-1979-23709/a83`) -/
noncomputable def cov_a83 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a83»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a83», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a83_ok : cov_a83.ok = true := by decide +kernel
theorem cov_a83_complete : cov_a83.complete = true := by decide +kernel

/-- Artículo ochenta y cuatro (`BOE-A-1979-23709/a84`) -/
noncomputable def cov_a84 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a84»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a84», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a84_ok : cov_a84.ok = true := by decide +kernel
theorem cov_a84_complete : cov_a84.complete = true := by decide +kernel

/-- Artículo ochenta y cinco (`BOE-A-1979-23709/a85`) -/
noncomputable def cov_a85 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a85»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a85», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a85», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a85», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a85_ok : cov_a85.ok = true := by decide +kernel
theorem cov_a85_complete : cov_a85.complete = true := by decide +kernel

/-- Artículo ochenta y seis (`BOE-A-1979-23709/a86`) -/
noncomputable def cov_a86 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a86»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a86», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a86», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a86», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a86_ok : cov_a86.ok = true := by decide +kernel
theorem cov_a86_complete : cov_a86.complete = true := by decide +kernel

/-- Artículo ochenta y siete (`BOE-A-1979-23709/a87`) -/
noncomputable def cov_a87 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a87»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a87», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a87», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a87_ok : cov_a87.ok = true := by decide +kernel
theorem cov_a87_complete : cov_a87.complete = true := by decide +kernel

/-- Artículo ochenta y ocho (`BOE-A-1979-23709/a88`) -/
noncomputable def cov_a88 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a88»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a88», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a88», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a88_ok : cov_a88.ok = true := by decide +kernel
theorem cov_a88_complete : cov_a88.complete = true := by decide +kernel

/-- Artículo ochenta y nueve (`BOE-A-1979-23709/a89`) -/
noncomputable def cov_a89 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a89»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a89», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a89», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a89_ok : cov_a89.ok = true := by decide +kernel
theorem cov_a89_complete : cov_a89.complete = true := by decide +kernel

/-- Artículo noventa (`BOE-A-1979-23709/a90`) -/
noncomputable def cov_a90 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a90»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a90», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a90», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a90_ok : cov_a90.ok = true := by decide +kernel
theorem cov_a90_complete : cov_a90.complete = true := by decide +kernel

/-- Artículo noventa y uno (`BOE-A-1979-23709/a91`) -/
noncomputable def cov_a91 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a91»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a91», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a91_ok : cov_a91.ok = true := by decide +kernel
theorem cov_a91_complete : cov_a91.complete = true := by decide +kernel

/-- Artículo noventa y dos (`BOE-A-1979-23709/a92`) -/
noncomputable def cov_a92 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a92»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a92», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a92», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a92», "3", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a92», "4", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a92», "4/a", some 4⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a92», "4/b", some 5⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a92», "4/c", some 6⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a92», "4/d", some 7⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a92», "5", some 8⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8]
}
theorem cov_a92_ok : cov_a92.ok = true := by decide +kernel
theorem cov_a92_complete : cov_a92.complete = true := by decide +kernel

/-- Artículo noventa y tres (`BOE-A-1979-23709/a93`) -/
noncomputable def cov_a93 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a93»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a93», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a93», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a93_ok : cov_a93.ok = true := by decide +kernel
theorem cov_a93_complete : cov_a93.complete = true := by decide +kernel

/-- Artículo noventa y cuatro (`BOE-A-1979-23709/a94`) -/
noncomputable def cov_a94 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a94»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a94», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a94_ok : cov_a94.ok = true := by decide +kernel
theorem cov_a94_complete : cov_a94.complete = true := by decide +kernel

/-- Artículo noventa y cinco (`BOE-A-1979-23709/a95`) -/
noncomputable def cov_a95 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a95»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a95», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a95», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a95», "3", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a95», "4", some 3⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a95_ok : cov_a95.ok = true := by decide +kernel
theorem cov_a95_complete : cov_a95.complete = true := by decide +kernel

/-- Artículo noventa y seis (`BOE-A-1979-23709/a96`) -/
noncomputable def cov_a96 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a96»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a96», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a96», "1/a", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a96», "1/b", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a96», "1/c", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a96», "1/d", some 4⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a96», "2", some 5⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a96», "3", some 6⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6]
}
theorem cov_a96_ok : cov_a96.ok = true := by decide +kernel
theorem cov_a96_complete : cov_a96.complete = true := by decide +kernel

/-- Artículo noventa y siete (`BOE-A-1979-23709/a97`) -/
noncomputable def cov_a97 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a97»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a97», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a97», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a97_ok : cov_a97.ok = true := by decide +kernel
theorem cov_a97_complete : cov_a97.complete = true := by decide +kernel

/-- Artículo noventa y ocho (`BOE-A-1979-23709/a98`) -/
noncomputable def cov_a98 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a98»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a98», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a98_ok : cov_a98.ok = true := by decide +kernel
theorem cov_a98_complete : cov_a98.complete = true := by decide +kernel

/-- Artículo noventa y nueve (`BOE-A-1979-23709/a99`) -/
noncomputable def cov_a99 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a99»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a99», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a99», "1/a", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a99», "1/b", some 2⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a99», "1/c", some 3⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a99», "1/d", some 4⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a99», "2", some 5⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«a99», "3", some 6⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6]
}
theorem cov_a99_ok : cov_a99.ok = true := by decide +kernel
theorem cov_a99_complete : cov_a99.complete = true := by decide +kernel

/-- Artículo ciento (`BOE-A-1979-23709/a100`) -/
noncomputable def cov_a100 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a100»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a100», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a100_ok : cov_a100.ok = true := by decide +kernel
theorem cov_a100_complete : cov_a100.complete = true := by decide +kernel

/-- Artículo ciento uno (`BOE-A-1979-23709/a101`) -/
noncomputable def cov_a101 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a101»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a101», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a101_ok : cov_a101.ok = true := by decide +kernel
theorem cov_a101_complete : cov_a101.complete = true := by decide +kernel

/-- Artículo ciento dos (`BOE-A-1979-23709/a102`) -/
noncomputable def cov_a102 : Coverage := {
  sec := EsLaw.Laws.LOTC.«a102»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«a102», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_a102_ok : cov_a102.ok = true := by decide +kernel
theorem cov_a102_complete : cov_a102.complete = true := by decide +kernel

/-- Disposición transitoria primera (`BOE-A-1979-23709/dt1`) -/
noncomputable def cov_dt1 : Coverage := {
  sec := EsLaw.Laws.LOTC.«dt1»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«dt1», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«dt1», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«dt1», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_dt1_ok : cov_dt1.ok = true := by decide +kernel
theorem cov_dt1_complete : cov_dt1.complete = true := by decide +kernel

/-- Disposición transitoria segunda (`BOE-A-1979-23709/dt2`) -/
noncomputable def cov_dt2 : Coverage := {
  sec := EsLaw.Laws.LOTC.«dt2»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«dt2», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«dt2», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_dt2_ok : cov_dt2.ok = true := by decide +kernel
theorem cov_dt2_complete : cov_dt2.complete = true := by decide +kernel

/-- Disposición transitoria tercera (`BOE-A-1979-23709/dt3`) -/
noncomputable def cov_dt3 : Coverage := {
  sec := EsLaw.Laws.LOTC.«dt3»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«dt3», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«dt3», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_dt3_ok : cov_dt3.ok = true := by decide +kernel
theorem cov_dt3_complete : cov_dt3.complete = true := by decide +kernel

/-- Disposición transitoria cuarta (`BOE-A-1979-23709/dt4`) -/
noncomputable def cov_dt4 : Coverage := {
  sec := EsLaw.Laws.LOTC.«dt4»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«dt4», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_dt4_ok : cov_dt4.ok = true := by decide +kernel
theorem cov_dt4_complete : cov_dt4.complete = true := by decide +kernel

/-- Disposición transitoria quinta (`BOE-A-1979-23709/dt5`) -/
noncomputable def cov_dt5 : Coverage := {
  sec := EsLaw.Laws.LOTC.«dt5»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«dt5», "", none⟩,
      read := false,
      rules := []
    }
  ],
  worded := [none]
}
theorem cov_dt5_ok : cov_dt5.ok = true := by decide +kernel
theorem cov_dt5_complete : cov_dt5.complete = true := by decide +kernel

/-- Disposición adicional primera (`BOE-A-1979-23709/da1`) -/
noncomputable def cov_da1 : Coverage := {
  sec := EsLaw.Laws.LOTC.«da1»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«da1», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«da1», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_da1_ok : cov_da1.ok = true := by decide +kernel
theorem cov_da1_complete : cov_da1.complete = true := by decide +kernel

/-- Disposición adicional segunda (`BOE-A-1979-23709/da2`) -/
noncomputable def cov_da2 : Coverage := {
  sec := EsLaw.Laws.LOTC.«da2»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«da2», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«da2», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_da2_ok : cov_da2.ok = true := by decide +kernel
theorem cov_da2_complete : cov_da2.complete = true := by decide +kernel

/-- Disposición adicional tercera (`BOE-A-1979-23709/da3`) -/
noncomputable def cov_da3 : Coverage := {
  sec := EsLaw.Laws.LOTC.«da3»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«da3», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«da3», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_da3_ok : cov_da3.ok = true := by decide +kernel
theorem cov_da3_complete : cov_da3.complete = true := by decide +kernel

/-- Disposición adicional cuarta (`BOE-A-1979-23709/da4`) -/
noncomputable def cov_da4 : Coverage := {
  sec := EsLaw.Laws.LOTC.«da4»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«da4», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«da4», "2", some 1⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_da4_ok : cov_da4.ok = true := by decide +kernel
theorem cov_da4_complete : cov_da4.complete = true := by decide +kernel

/-- Disposición adicional quinta (`BOE-A-1979-23709/da5`) -/
noncomputable def cov_da5 : Coverage := {
  sec := EsLaw.Laws.LOTC.«da5»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LOTC.«da5», "1", some 0⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«da5», "2", some 1⟩,
      read := false,
      rules := []
    },
    {
      loc := ⟨EsLaw.Laws.LOTC.«da5», "3", some 2⟩,
      read := false,
      rules := []
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_da5_ok : cov_da5.ok = true := by decide +kernel
theorem cov_da5_complete : cov_da5.complete = true := by decide +kernel

noncomputable def coverages_0 : List Coverage := [cov_a1, cov_a2, cov_a3, cov_a4, cov_a5, cov_a6, cov_a7, cov_a8, cov_a9, cov_a10, cov_a11, cov_a12, cov_a13, cov_a14, cov_a15, cov_a16, cov_a17, cov_a18, cov_a19, cov_a20, cov_a21, cov_a22, cov_a23, cov_a24, cov_a25, cov_a26, cov_a27, cov_a28, cov_a29, cov_a30]
theorem coverages_0_ok : coverages_0.all Coverage.ok = true := by
  simp only [coverages_0, List.all_cons, List.all_nil, Bool.and_true, cov_a1_ok, cov_a2_ok, cov_a3_ok, cov_a4_ok, cov_a5_ok, cov_a6_ok, cov_a7_ok, cov_a8_ok, cov_a9_ok, cov_a10_ok, cov_a11_ok, cov_a12_ok, cov_a13_ok, cov_a14_ok, cov_a15_ok, cov_a16_ok, cov_a17_ok, cov_a18_ok, cov_a19_ok, cov_a20_ok, cov_a21_ok, cov_a22_ok, cov_a23_ok, cov_a24_ok, cov_a25_ok, cov_a26_ok, cov_a27_ok, cov_a28_ok, cov_a29_ok, cov_a30_ok]
theorem coverages_0_complete : coverages_0.all Coverage.complete = true := by
  simp only [coverages_0, List.all_cons, List.all_nil, Bool.and_true, cov_a1_complete, cov_a2_complete, cov_a3_complete, cov_a4_complete, cov_a5_complete, cov_a6_complete, cov_a7_complete, cov_a8_complete, cov_a9_complete, cov_a10_complete, cov_a11_complete, cov_a12_complete, cov_a13_complete, cov_a14_complete, cov_a15_complete, cov_a16_complete, cov_a17_complete, cov_a18_complete, cov_a19_complete, cov_a20_complete, cov_a21_complete, cov_a22_complete, cov_a23_complete, cov_a24_complete, cov_a25_complete, cov_a26_complete, cov_a27_complete, cov_a28_complete, cov_a29_complete, cov_a30_complete]

noncomputable def coverages_1 : List Coverage := [cov_a31, cov_a32, cov_a33, cov_a34, cov_a35, cov_a36, cov_a37, cov_a38, cov_a39, cov_a40, cov_a41, cov_a42, cov_a43, cov_a44, cov_a45, cov_a46, cov_a47, cov_a48, cov_a49, cov_a50, cov_a51, cov_a52, cov_a53, cov_a54, cov_a55, cov_a56, cov_a57, cov_a58, cov_a59, cov_a60]
theorem coverages_1_ok : coverages_1.all Coverage.ok = true := by
  simp only [coverages_1, List.all_cons, List.all_nil, Bool.and_true, cov_a31_ok, cov_a32_ok, cov_a33_ok, cov_a34_ok, cov_a35_ok, cov_a36_ok, cov_a37_ok, cov_a38_ok, cov_a39_ok, cov_a40_ok, cov_a41_ok, cov_a42_ok, cov_a43_ok, cov_a44_ok, cov_a45_ok, cov_a46_ok, cov_a47_ok, cov_a48_ok, cov_a49_ok, cov_a50_ok, cov_a51_ok, cov_a52_ok, cov_a53_ok, cov_a54_ok, cov_a55_ok, cov_a56_ok, cov_a57_ok, cov_a58_ok, cov_a59_ok, cov_a60_ok]
theorem coverages_1_complete : coverages_1.all Coverage.complete = true := by
  simp only [coverages_1, List.all_cons, List.all_nil, Bool.and_true, cov_a31_complete, cov_a32_complete, cov_a33_complete, cov_a34_complete, cov_a35_complete, cov_a36_complete, cov_a37_complete, cov_a38_complete, cov_a39_complete, cov_a40_complete, cov_a41_complete, cov_a42_complete, cov_a43_complete, cov_a44_complete, cov_a45_complete, cov_a46_complete, cov_a47_complete, cov_a48_complete, cov_a49_complete, cov_a50_complete, cov_a51_complete, cov_a52_complete, cov_a53_complete, cov_a54_complete, cov_a55_complete, cov_a56_complete, cov_a57_complete, cov_a58_complete, cov_a59_complete, cov_a60_complete]

noncomputable def coverages_2 : List Coverage := [cov_a61, cov_a62, cov_a63, cov_a64, cov_a65, cov_a66, cov_a67, cov_a68, cov_a69, cov_a70, cov_a71, cov_a72, cov_a73, cov_a74, cov_a75, cov_a75bis, cov_a75ter, cov_a75quater, cov_a75quinquies, cov_a76, cov_a77, cov_a78, cov_a79, cov_a80, cov_a81, cov_a82, cov_a83, cov_a84, cov_a85, cov_a86]
theorem coverages_2_ok : coverages_2.all Coverage.ok = true := by
  simp only [coverages_2, List.all_cons, List.all_nil, Bool.and_true, cov_a61_ok, cov_a62_ok, cov_a63_ok, cov_a64_ok, cov_a65_ok, cov_a66_ok, cov_a67_ok, cov_a68_ok, cov_a69_ok, cov_a70_ok, cov_a71_ok, cov_a72_ok, cov_a73_ok, cov_a74_ok, cov_a75_ok, cov_a75bis_ok, cov_a75ter_ok, cov_a75quater_ok, cov_a75quinquies_ok, cov_a76_ok, cov_a77_ok, cov_a78_ok, cov_a79_ok, cov_a80_ok, cov_a81_ok, cov_a82_ok, cov_a83_ok, cov_a84_ok, cov_a85_ok, cov_a86_ok]
theorem coverages_2_complete : coverages_2.all Coverage.complete = true := by
  simp only [coverages_2, List.all_cons, List.all_nil, Bool.and_true, cov_a61_complete, cov_a62_complete, cov_a63_complete, cov_a64_complete, cov_a65_complete, cov_a66_complete, cov_a67_complete, cov_a68_complete, cov_a69_complete, cov_a70_complete, cov_a71_complete, cov_a72_complete, cov_a73_complete, cov_a74_complete, cov_a75_complete, cov_a75bis_complete, cov_a75ter_complete, cov_a75quater_complete, cov_a75quinquies_complete, cov_a76_complete, cov_a77_complete, cov_a78_complete, cov_a79_complete, cov_a80_complete, cov_a81_complete, cov_a82_complete, cov_a83_complete, cov_a84_complete, cov_a85_complete, cov_a86_complete]

noncomputable def coverages_3 : List Coverage := [cov_a87, cov_a88, cov_a89, cov_a90, cov_a91, cov_a92, cov_a93, cov_a94, cov_a95, cov_a96, cov_a97, cov_a98, cov_a99, cov_a100, cov_a101, cov_a102, cov_dt1, cov_dt2, cov_dt3, cov_dt4, cov_dt5, cov_da1, cov_da2, cov_da3, cov_da4, cov_da5]
theorem coverages_3_ok : coverages_3.all Coverage.ok = true := by
  simp only [coverages_3, List.all_cons, List.all_nil, Bool.and_true, cov_a87_ok, cov_a88_ok, cov_a89_ok, cov_a90_ok, cov_a91_ok, cov_a92_ok, cov_a93_ok, cov_a94_ok, cov_a95_ok, cov_a96_ok, cov_a97_ok, cov_a98_ok, cov_a99_ok, cov_a100_ok, cov_a101_ok, cov_a102_ok, cov_dt1_ok, cov_dt2_ok, cov_dt3_ok, cov_dt4_ok, cov_dt5_ok, cov_da1_ok, cov_da2_ok, cov_da3_ok, cov_da4_ok, cov_da5_ok]
theorem coverages_3_complete : coverages_3.all Coverage.complete = true := by
  simp only [coverages_3, List.all_cons, List.all_nil, Bool.and_true, cov_a87_complete, cov_a88_complete, cov_a89_complete, cov_a90_complete, cov_a91_complete, cov_a92_complete, cov_a93_complete, cov_a94_complete, cov_a95_complete, cov_a96_complete, cov_a97_complete, cov_a98_complete, cov_a99_complete, cov_a100_complete, cov_a101_complete, cov_a102_complete, cov_dt1_complete, cov_dt2_complete, cov_dt3_complete, cov_dt4_complete, cov_dt5_complete, cov_da1_complete, cov_da2_complete, cov_da3_complete, cov_da4_complete, cov_da5_complete]

/-- Complete typed rule coverage for all 116 preceptos of the Ley Orgánica 2/1979, de 3 de octubre, del Tribunal Constitucional. -/
noncomputable def allCoverages : List Coverage := coverages_0 ++ coverages_1 ++ coverages_2 ++ coverages_3

theorem allCoverages_count : allCoverages.length = 116 := by decide +kernel

theorem allCoverages_ok : allCoverages.all Coverage.ok = true := by
  simp only [allCoverages, List.all_append, Bool.and_true, coverages_0_ok, coverages_1_ok, coverages_2_ok, coverages_3_ok]

theorem allCoverages_complete : allCoverages.all Coverage.complete = true := by
  simp only [allCoverages, List.all_append, Bool.and_true, coverages_0_complete, coverages_1_complete, coverages_2_complete, coverages_3_complete]

/-- Items are exactly each provision's own text plus every official subdivision, in order. -/
theorem allCoverages_spans : allCoverages.all Coverage.spans = true := by decide +kernel

/-- Read items carry rules; unread items carry none. -/
theorem allCoverages_honest : allCoverages.all Coverage.honest = true := by decide +kernel

/-- Items whose rules a person wrote, items the keyword classifier wrote, and unread items. -/
theorem allCoverages_basis : Coverage.countItems allCoverages .curated = 76 ∧
    Coverage.countItems allCoverages .auto = 0 ∧
    Coverage.countUnread allCoverages = 249 := by decide +kernel

theorem allCoverages_match_lotc :
    allCoverages.map (fun c => c.sec.id) = EsLaw.Laws.LOTC.all.map (fun s => s.id) := by decide +kernel

end EsLaw.Rules.LOTC
