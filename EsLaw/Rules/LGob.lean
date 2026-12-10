import EsLaw.Kernel.Norm
import EsLaw.Const.CE
import EsLaw.Laws.CC
import EsLaw.Laws.LGob
import EsLaw.Laws.LPACAP

/-!
# Ley 50/1997, del Gobierno: Typed Hohfeldian Rules and Kernel-Checked Coverage

Hohfeld-style typed `Norm` rules for all 34 provisions of the Ley del Gobierno
(`BOE-A-1997-25336`). Every item is hand-curated from `rules/LGob.json` (`basis := .curated`);
none is auto-classified or unread.

- Every `Norm.quote` is verbatim text of its own subdivision in `build/parsed/BOE-A-1997-25336.json`.
  `tools/rules_check.py` checks this offline; Lean's kernel does not (a `Sec` carries no text).
- `refs` are only provisions the text cites by number, as `Loc`s into `EsLaw.Const.CE`,
  `EsLaw.Laws.CC`, `EsLaw.Laws.LPACAP`, and this law. Citations of laws outside the corpus
  (Ley 3/2015, Ley 19/2013, Ley 12/1995, LOFAGE) carry no `Loc`.
- Where the text does not name the bearer, `who` says so ("sujeto no expreso en el texto").
- The kernel checks `Coverage.ok`, `Coverage.complete`, `Coverage.spans`, `Coverage.honest`,
  and the item counts. It does not check that a reading is legally correct.
-/

namespace EsLaw.Rules.LGob
open EsLaw
open EsLaw.Const

/-- Artículo 1 (`BOE-A-1997-25336/a1`) [curated Hohfeldian rules] -/
noncomputable def cov_a1 : Coverage := {
  sec := EsLaw.Laws.LGob.«a1»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a1», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Gobierno",
          what := "dirige la política interior y exterior, la Administración civil y militar y la defensa del Estado",
          quote := "1. El Gobierno dirige la política interior y exterior, la Administración civil y militar y la defensa del Estado."
        },
        {
          kind := .power,
          who := "El Gobierno",
          what := "ejerce la función ejecutiva y la potestad reglamentaria",
          cond := ["de acuerdo con la Constitución y las leyes"],
          quote := "Ejerce la función ejecutiva y la potestad reglamentaria de acuerdo con la Constitución y las leyes."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a1», "2", some 1⟩,
      rules := [
        {
          kind := .establishment,
          who := "El Gobierno",
          what := "se compone del Presidente, del Vicepresidente o Vicepresidentes, en su caso, y de los Ministros",
          quote := "2. El Gobierno se compone del Presidente, del Vicepresidente o Vicepresidentes, en su caso, y de los Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a1», "3", some 2⟩,
      rules := [
        {
          kind := .establishment,
          who := "El Consejo de Ministros",
          what := "órgano en que se reúnen los miembros del Gobierno",
          quote := "3. Los miembros del Gobierno se reúnen en Consejo de Ministros y en Comisiones Delegadas del Gobierno."
        },
        {
          kind := .establishment,
          who := "Las Comisiones Delegadas del Gobierno",
          what := "órganos en que se reúnen los miembros del Gobierno",
          quote := "3. Los miembros del Gobierno se reúnen en Consejo de Ministros y en Comisiones Delegadas del Gobierno."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a1_ok : cov_a1.ok = true := by decide +kernel
theorem cov_a1_complete : cov_a1.complete = true := by decide +kernel

/-- Artículo 2 (`BOE-A-1997-25336/a2`) [curated Hohfeldian rules] -/
noncomputable def cov_a2 : Coverage := {
  sec := EsLaw.Laws.LGob.«a2»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "dirige la acción del Gobierno y coordina las funciones de los demás miembros del mismo",
          exc := ["la competencia y responsabilidad directa de los Ministros en su gestión"],
          quote := "1. El Presidente dirige la acción del Gobierno y coordina las funciones de los demás miembros del mismo, sin perjuicio de la competencia y responsabilidad directa de los Ministros en su gestión."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2", some 1⟩,
      rules := [
        {
          kind := .competence,
          who := "El Presidente del Gobierno",
          what := "le corresponden en todo caso las atribuciones de las letras a) a n)",
          quote := "2. En todo caso, corresponde al Presidente del Gobierno:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/a", some 2⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "representar al Gobierno",
          quote := "a) Representar al Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/b", some 3⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "establecer el programa político del Gobierno y determinar las directrices de la política interior y exterior",
          quote := "b) Establecer el programa político del Gobierno y determinar las directrices de la política interior y exterior y velar por su cumplimiento."
        },
        {
          kind := .duty,
          who := "El Presidente del Gobierno",
          what := "velar por el cumplimiento del programa político y de las directrices de la política interior y exterior",
          quote := "b) Establecer el programa político del Gobierno y determinar las directrices de la política interior y exterior y velar por su cumplimiento."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/c", some 4⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "proponer al Rey la disolución de las Cámaras o de las Cortes Generales",
          cond := ["previa deliberación del Consejo de Ministros"],
          quote := "c) Proponer al Rey, previa deliberación del Consejo de Ministros, la disolución del Congreso, del Senado o de las Cortes Generales."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/d", some 5⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "plantear la cuestión de confianza",
          cond := ["previa deliberación del Consejo de Ministros"],
          scope := "ante el Congreso de los Diputados",
          quote := "d) Plantear ante el Congreso de los Diputados, previa deliberación del Consejo de Ministros, la cuestión de confianza."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/e", some 6⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "proponer al Rey la convocatoria de un referéndum consultivo",
          cond := ["previa autorización del Congreso de los Diputados"],
          quote := "e) Proponer al Rey la convocatoria de un referéndum consultivo, previa autorización del Congreso de los Diputados."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/f", some 7⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "dirigir la política de defensa y ejercer respecto de las Fuerzas Armadas las funciones previstas en la legislación de defensa nacional y de organización militar",
          quote := "f) Dirigir la política de defensa y ejercer respecto de las Fuerzas Armadas las funciones previstas en la legislación reguladora de la defensa nacional y de la organización militar."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/g", some 8⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "convocar, presidir y fijar el orden del día de las reuniones del Consejo de Ministros",
          exc := ["lo previsto en el artículo 62.g) de la Constitución"],
          refs := [⟨CE.«a62», "g", some 6⟩],
          quote := "g) Convocar, presidir y fijar el orden del día de las reuniones del Consejo de Ministros, sin perjuicio de lo previsto en el artículo 62.g) de la Constitución."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/h", some 9⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "refrendar, en su caso, los actos del Rey y someterle, para su sanción, las leyes y demás normas con rango de ley",
          cond := ["de acuerdo con los artículos 64 y 91 de la Constitución"],
          refs := [⟨CE.«a64», "", none⟩, ⟨CE.«a91», "", none⟩],
          quote := "h) Refrendar, en su caso, los actos del Rey y someterle, para su sanción, las leyes y demás normas con rango de ley, de acuerdo con lo establecido en los artículos 64 y 91 de la Constitución."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/i", some 10⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "interponer el recurso de inconstitucionalidad",
          quote := "i) Interponer el recurso de inconstitucionalidad."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/j", some 11⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "crear, modificar y suprimir, por Real Decreto, los Departamentos Ministeriales y las Secretarías de Estado",
          quote := "j) Crear, modificar y suprimir, por Real Decreto, los Departamentos Ministeriales, así como las Secretarías de Estado,"
        },
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "aprobar la estructura orgánica de la Presidencia del Gobierno",
          quote := "Asimismo, le corresponde la aprobación de la estructura orgánica de la Presidencia del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/k", some 12⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "proponer al Rey el nombramiento y separación de los Vicepresidentes y de los Ministros",
          quote := "k) Proponer al Rey el nombramiento y separación de los Vicepresidentes y de los Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/l", some 13⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "resolver los conflictos de atribuciones entre los diferentes Ministerios",
          quote := "l) Resolver los conflictos de atribuciones que puedan surgir entre los diferentes Ministerios."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/m", some 14⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "impartir instrucciones a los demás miembros del Gobierno",
          quote := "m) Impartir instrucciones a los demás miembros del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a2», "2/n", some 15⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "ejercer cuantas otras atribuciones le confieran la Constitución y las leyes",
          quote := "n) Ejercer cuantas otras atribuciones le confieran la Constitución y las leyes."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9, some 10, some 11, some 12, some 13, some 14, some 15]
}
theorem cov_a2_ok : cov_a2.ok = true := by decide +kernel
theorem cov_a2_complete : cov_a2.complete = true := by decide +kernel

/-- Artículo 3 (`BOE-A-1997-25336/a3`) [curated Hohfeldian rules] -/
noncomputable def cov_a3 : Coverage := {
  sec := EsLaw.Laws.LGob.«a3»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a3», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "Los Vicepresidentes del Gobierno",
          what := "ejercen las funciones que les encomiende el Presidente",
          cond := ["cuando existan"],
          quote := "1. Al Vicepresidente o Vicepresidentes, cuando existan, les corresponderá el ejercicio de las funciones que les encomiende el Presidente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a3», "2", some 1⟩,
      rules := [
        {
          kind := .effect,
          who := "El Vicepresidente que asuma la titularidad de un Departamento Ministerial",
          what := "ostenta además la condición de Ministro",
          quote := "2. El Vicepresidente que asuma la titularidad de un Departamento Ministerial, ostentará, además, la condición de Ministro."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a3_ok : cov_a3.ok = true := by decide +kernel
theorem cov_a3_complete : cov_a3.complete = true := by decide +kernel

/-- Artículo 4 (`BOE-A-1997-25336/a4`) [curated Hohfeldian rules] -/
noncomputable def cov_a4 : Coverage := {
  sec := EsLaw.Laws.LGob.«a4»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a4», "1", some 0⟩,
      rules := [
        {
          kind := .competence,
          who := "Los Ministros",
          what := "como titulares de sus Departamentos, tienen competencia y responsabilidad en la esfera específica de su actuación y les corresponden las funciones de las letras a) a d)",
          quote := "1. Los Ministros, como titulares de sus Departamentos, tienen competencia y responsabilidad en la esfera específica de su actuación, y les corresponde el ejercicio de las siguientes funciones:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a4», "1/a", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "Los Ministros",
          what := "desarrollar la acción del Gobierno en el ámbito de su Departamento",
          cond := ["de conformidad con los acuerdos adoptados en Consejo de Ministros o con las directrices del Presidente del Gobierno"],
          quote := "a) Desarrollar la acción del Gobierno en el ámbito de su Departamento, de conformidad con los acuerdos adoptados en Consejo de Ministros o con las directrices del Presidente del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a4», "1/b", some 2⟩,
      rules := [
        {
          kind := .power,
          who := "Los Ministros",
          what := "ejercer la potestad reglamentaria en las materias propias de su Departamento",
          quote := "b) Ejercer la potestad reglamentaria en las materias propias de su Departamento."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a4», "1/c", some 3⟩,
      rules := [
        {
          kind := .power,
          who := "Los Ministros",
          what := "ejercer cuantas otras competencias les atribuyan las leyes, las normas de organización y funcionamiento del Gobierno y cualesquiera otras disposiciones",
          quote := "c) Ejercer cuantas otras competencias les atribuyan las leyes, las normas de organización y funcionamiento del Gobierno y cualesquiera otras disposiciones."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a4», "1/d", some 4⟩,
      rules := [
        {
          kind := .power,
          who := "Los Ministros",
          what := "refrendar, en su caso, los actos del Rey en materia de su competencia",
          quote := "d) Refrendar, en su caso, los actos del Rey en materia de su competencia."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a4», "2", some 5⟩,
      rules := [
        {
          kind := .establishment,
          who := "Los Ministros sin cartera",
          what := "pueden existir y se les atribuye la responsabilidad de determinadas funciones gubernamentales",
          quote := "2. Además de los Ministros titulares de un Departamento, podrán existir Ministros sin cartera, a los que se les atribuirá la responsabilidad de determinadas funciones gubernamentales."
        },
        {
          kind := .duty,
          who := "Real Decreto (el texto no precisa el órgano que lo aprueba)",
          what := "determinar el ámbito de competencias, la estructura administrativa y los medios materiales y personales de cada Ministro sin cartera",
          cond := ["en caso de que existan Ministros sin cartera"],
          quote := "En caso de que existan Ministros sin cartera, por Real Decreto se determinará el ámbito de sus competencias, la estructura administrativa, así como los medios materiales y personales que queden adscritos al mismo."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a4_ok : cov_a4.ok = true := by decide +kernel
theorem cov_a4_complete : cov_a4.complete = true := by decide +kernel

/-- Artículo 5 (`BOE-A-1997-25336/a5`) [curated Hohfeldian rules] -/
noncomputable def cov_a5 : Coverage := {
  sec := EsLaw.Laws.LGob.«a5»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1", some 0⟩,
      rules := [
        {
          kind := .competence,
          who := "El Consejo de Ministros",
          what := "como órgano colegiado del Gobierno, le corresponden las funciones de las letras a) a k)",
          quote := "1. Al Consejo de Ministros, como órgano colegiado del Gobierno, le corresponde el ejercicio de las siguientes funciones:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1/a", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "aprobar los proyectos de ley",
          quote := "a) Aprobar los proyectos de ley y su remisión al Congreso de los Diputados o, en su caso, al Senado."
        },
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "remitir proyectos de ley al Congreso de los Diputados o, en su caso, al Senado",
          quote := "a) Aprobar los proyectos de ley y su remisión al Congreso de los Diputados o, en su caso, al Senado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1/b", some 2⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "aprobar el Proyecto de Ley de Presupuestos Generales del Estado",
          quote := "b) Aprobar el Proyecto de Ley de Presupuestos Generales del Estado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1/c", some 3⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "aprobar los Reales Decretos-leyes y los Reales Decretos Legislativos",
          quote := "c) Aprobar los Reales Decretos-leyes y los Reales Decretos Legislativos."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1/d", some 4⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "acordar la negociación y firma de Tratados internacionales y su aplicación provisional",
          quote := "d) Acordar la negociación y firma de Tratados internacionales, así como su aplicación provisional."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1/e", some 5⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "remitir los Tratados internacionales a las Cortes Generales",
          cond := ["en los términos de los artículos 94 y 96.2 de la Constitución"],
          refs := [⟨CE.«a94», "", none⟩, ⟨CE.«a96», "2", some 1⟩],
          quote := "e) Remitir los Tratados internacionales a las Cortes Generales en los términos previstos en los artículos 94 y 96.2 de la Constitución."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1/f", some 6⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "declarar los estados de alarma y de excepción",
          quote := "f) Declarar los estados de alarma y de excepción y proponer al Congreso de los Diputados la declaración del estado de sitio."
        },
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "proponer al Congreso de los Diputados la declaración del estado de sitio",
          quote := "f) Declarar los estados de alarma y de excepción y proponer al Congreso de los Diputados la declaración del estado de sitio."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1/g", some 7⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "disponer la emisión de Deuda Pública o contraer crédito",
          cond := ["cuando haya sido autorizado por una Ley"],
          quote := "g) Disponer la emisión de Deuda Pública o contraer crédito, cuando haya sido autorizado por una Ley."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1/h", some 8⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "aprobar los reglamentos para el desarrollo y la ejecución de las leyes y las demás disposiciones reglamentarias que procedan",
          cond := ["previo dictamen del Consejo de Estado (reglamentos de desarrollo y ejecución)"],
          quote := "h) Aprobar los reglamentos para el desarrollo y la ejecución de las leyes, previo dictamen del Consejo de Estado, así como las demás disposiciones reglamentarias que procedan."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1/i", some 9⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "crear, modificar y suprimir los órganos directivos de los Departamentos Ministeriales",
          quote := "i) Crear, modificar y suprimir los órganos directivos de los Departamentos Ministeriales."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1/j", some 10⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "adoptar programas, planes y directrices vinculantes para todos los órganos de la Administración General del Estado",
          quote := "j) Adoptar programas, planes y directrices vinculantes para todos los órganos de la Administración General del Estado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "1/k", some 11⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "ejercer cuantas otras atribuciones le confieran la Constitución, las leyes y cualquier otra disposición",
          quote := "k) Ejercer cuantas otras atribuciones le confieran la Constitución, las leyes y cualquier otra disposición."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "2", some 12⟩,
      rules := [
        {
          kind := .permission,
          who := "Los Secretarios de Estado y, excepcionalmente, otros altos cargos",
          what := "asistir a las reuniones del Consejo de Ministros",
          cond := ["cuando sean convocados para ello"],
          exc := ["lo dispuesto en los tratados internacionales válidamente celebrados por España"],
          quote := "2. A las reuniones del Consejo de Ministros podrán asistir los Secretarios de Estado y excepcionalmente otros altos cargos, cuando sean convocados para ello, sin perjuicio de lo dispuesto en los tratados internacionales válidamente celebrados por España."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a5», "3", some 13⟩,
      rules := [
        {
          kind := .effect,
          who := "Las deliberaciones del Consejo de Ministros",
          what := "son secretas",
          quote := "3. Las deliberaciones del Consejo de Ministros serán secretas."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9, some 10, some 11, some 12, some 13]
}
theorem cov_a5_ok : cov_a5.ok = true := by decide +kernel
theorem cov_a5_complete : cov_a5.complete = true := by decide +kernel

/-- Artículo 6 (`BOE-A-1997-25336/a6`) [curated Hohfeldian rules] -/
noncomputable def cov_a6 : Coverage := {
  sec := EsLaw.Laws.LGob.«a6»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "acordar mediante Real Decreto la creación, modificación y supresión de las Comisiones Delegadas del Gobierno",
          cond := ["a propuesta del Presidente del Gobierno"],
          quote := "1. La creación, modificación y supresión de las Comisiones Delegadas del Gobierno será acordada por el Consejo de Ministros mediante Real Decreto, a propuesta del Presidente del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "2", some 1⟩,
      rules := [
        {
          kind := .duty,
          who := "El Consejo de Ministros",
          what := "especificar en el Real Decreto de creación de una Comisión Delegada, en todo caso, los extremos de las letras a) a e)",
          quote := "2. El Real Decreto de creación de una Comisión Delegada deberá especificar, en todo caso:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "2/a", some 2⟩,
      rules := [
        {
          kind := .duty,
          who := "El Consejo de Ministros",
          what := "especificar el miembro del Gobierno que asume la presidencia de la Comisión",
          quote := "a) El miembro del Gobierno que asume la presidencia de la Comisión."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "2/b", some 3⟩,
      rules := [
        {
          kind := .duty,
          who := "El Consejo de Ministros",
          what := "especificar los miembros del Gobierno y, en su caso, Secretarios de Estado que la integran",
          quote := "b) Los miembros del Gobierno y, en su caso, Secretarios de Estado que la integran."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "2/c", some 4⟩,
      rules := [
        {
          kind := .duty,
          who := "El Consejo de Ministros",
          what := "especificar las funciones que se atribuyen a la Comisión",
          quote := "c) Las funciones que se atribuyen a la Comisión."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "2/d", some 5⟩,
      rules := [
        {
          kind := .duty,
          who := "El Consejo de Ministros",
          what := "especificar el miembro de la Comisión al que corresponde su Secretaría",
          quote := "d) El miembro de la Comisión al que corresponde la Secretaría de la misma."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "2/e", some 6⟩,
      rules := [
        {
          kind := .duty,
          who := "El Consejo de Ministros",
          what := "especificar el régimen interno de funcionamiento, en particular el de convocatorias y suplencias",
          quote := "e) El régimen interno de funcionamiento y en particular el de convocatorias y suplencias."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "3", some 7⟩,
      rules := [
        {
          kind := .permission,
          who := "Los titulares de otros órganos superiores y directivos de la Administración General del Estado",
          what := "pueden ser convocados a las reuniones de las Comisiones Delegadas",
          cond := ["que se estime conveniente"],
          quote := "3. No obstante lo dispuesto en el apartado anterior, podrán ser convocados a las reuniones de las Comisiones Delegadas los titulares de aquellos otros órganos superiores y directivos de la Administración General del Estado que se estime conveniente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "4", some 8⟩,
      rules := [
        {
          kind := .competence,
          who := "Las Comisiones Delegadas del Gobierno",
          what := "como órganos colegiados del Gobierno, les corresponden las funciones de las letras a) a d)",
          quote := "4. Corresponde a las Comisiones Delegadas, como órganos colegiados del Gobierno:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "4/a", some 9⟩,
      rules := [
        {
          kind := .power,
          who := "Las Comisiones Delegadas del Gobierno",
          what := "examinar las cuestiones de carácter general relacionadas con varios de los Departamentos Ministeriales que integren la Comisión",
          quote := "a) Examinar las cuestiones de carácter general que tengan relación con varios de los Departamentos Ministeriales que integren la Comisión."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "4/b", some 10⟩,
      rules := [
        {
          kind := .power,
          who := "Las Comisiones Delegadas del Gobierno",
          what := "estudiar los asuntos que, afectando a varios Ministerios, requieran una propuesta conjunta previa a su resolución por el Consejo de Ministros",
          quote := "b) Estudiar aquellos asuntos que, afectando a varios Ministerios, requieran la elaboración de una propuesta conjunta previa a su resolución por el Consejo de Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "4/c", some 11⟩,
      rules := [
        {
          kind := .power,
          who := "Las Comisiones Delegadas del Gobierno",
          what := "resolver los asuntos que, afectando a más de un Ministerio, no requieran ser elevados al Consejo de Ministros",
          quote := "c) Resolver los asuntos que, afectando a más de un Ministerio, no requieran ser elevados al Consejo de Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "4/d", some 12⟩,
      rules := [
        {
          kind := .power,
          who := "Las Comisiones Delegadas del Gobierno",
          what := "ejercer cualquier otra atribución que les confiera el ordenamiento jurídico o que les delegue el Consejo de Ministros",
          quote := "d) Ejercer cualquier otra atribución que les confiera el ordenamiento jurídico o que les delegue el Consejo de Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a6», "5", some 13⟩,
      rules := [
        {
          kind := .effect,
          who := "Las deliberaciones de las Comisiones Delegadas del Gobierno",
          what := "son secretas",
          quote := "5. Las deliberaciones de las Comisiones Delegadas del Gobierno serán secretas."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9, some 10, some 11, some 12, some 13]
}
theorem cov_a6_ok : cov_a6.ok = true := by decide +kernel
theorem cov_a6_complete : cov_a6.complete = true := by decide +kernel

/-- Artículo 7 (`BOE-A-1997-25336/a7`) [curated Hohfeldian rules] -/
noncomputable def cov_a7 : Coverage := {
  sec := EsLaw.Laws.LGob.«a7»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a7», "1", some 0⟩,
      rules := [
        {
          kind := .establishment,
          who := "Los Secretarios de Estado",
          what := "son órganos superiores de la Administración General del Estado, directamente responsables de la ejecución de la acción del Gobierno en un sector de actividad específica de un Departamento o de la Presidencia del Gobierno",
          quote := "1. Los Secretarios de Estado son órganos superiores de la Administración General del Estado, directamente responsables de la ejecución de la acción del Gobierno en un sector de actividad específica de un Departamento o de la Presidencia del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a7», "2", some 1⟩,
      rules := [
        {
          kind := .duty,
          who := "Los Secretarios de Estado",
          what := "actúan bajo la dirección del titular del Departamento al que pertenezcan",
          quote := "2. Actúan bajo la dirección del titular del Departamento al que pertenezcan."
        },
        {
          kind := .duty,
          who := "Los Secretarios de Estado adscritos a la Presidencia del Gobierno",
          what := "actúan bajo la dirección del Presidente",
          quote := "Cuando estén adscritos a la Presidencia del Gobierno, actúan bajo la dirección del Presidente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a7», "3", some 2⟩,
      rules := [
        {
          kind := .competence,
          who := "Los Secretarios de Estado",
          what := "tienen las competencias que determina la Ley de Organización y Funcionamiento de la Administración General del Estado",
          quote := "3. Las competencias de los Secretarios de Estado son las que se determinan en la Ley de Organización y Funcionamiento de la Administración General del Estado."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a7_ok : cov_a7.ok = true := by decide +kernel
theorem cov_a7_complete : cov_a7.complete = true := by decide +kernel

/-- Artículo 8 (`BOE-A-1997-25336/a8`) [curated Hohfeldian rules] -/
noncomputable def cov_a8 : Coverage := {
  sec := EsLaw.Laws.LGob.«a8»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a8», "1", some 0⟩,
      rules := [
        {
          kind := .establishment,
          who := "La Comisión General de Secretarios de Estado y Subsecretarios",
          what := "está integrada por los titulares de las Secretarías de Estado y por los Subsecretarios de los distintos Departamentos Ministeriales",
          quote := "1. La Comisión General de Secretarios de Estado y Subsecretarios estará integrada por los titulares de las Secretarías de Estado y por los Subsecretarios de los distintos Departamentos Ministeriales."
        },
        {
          kind := .establishment,
          who := "El Abogado General del Estado y los altos cargos con rango de Secretario de Estado o Subsecretario convocados por el Presidente",
          what := "asisten a la Comisión General de Secretarios de Estado y Subsecretarios",
          cond := ["altos cargos: convocatoria del Presidente por razón de la materia"],
          quote := "Asistirá igualmente el Abogado General del Estado y aquellos altos cargos con rango de Secretario de Estado o Subsecretario que sean convocados por el Presidente por razón de la materia de que se trate."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a8», "2", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "Un Vicepresidente del Gobierno o, en su defecto, el Ministro de la Presidencia",
          what := "presidir la Comisión General de Secretarios de Estado y Subsecretarios",
          quote := "2. La Presidencia de la Comisión General de Secretarios de Estado y Subsecretarios corresponde a un Vicepresidente del Gobierno o, en su defecto, al Ministro de la Presidencia."
        },
        {
          kind := .procedure,
          who := "El Ministro que corresponda según el orden de precedencia de los Departamentos ministeriales",
          what := "asume la presidencia de la Comisión",
          cond := ["ausencia del Presidente de la Comisión"],
          quote := "En caso de ausencia del Presidente de la Comisión, la presidencia recaerá en el Ministro que corresponda según el orden de precedencia de los Departamentos ministeriales."
        },
        {
          kind := .definition,
          who := "Ausencia del Presidente de la Comisión",
          what := "no lo es la interrupción transitoria en la asistencia a la reunión",
          quote := "No se entenderá por ausencia la interrupción transitoria en la asistencia a la reunión de la Comisión."
        },
        {
          kind := .procedure,
          who := "La siguiente autoridad en rango presente",
          what := "ejerce las funciones que pudieran corresponder al Presidente durante la interrupción transitoria",
          quote := "En ese caso, las funciones que pudieran corresponder al Presidente serán ejercidas por la siguiente autoridad en rango presente, de conformidad con el orden de precedencia de los distintos Departamentos ministeriales."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a8», "3", some 2⟩,
      rules := [
        {
          kind := .competence,
          who := "El Subsecretario de la Presidencia",
          what := "ejerce la Secretaría de la Comisión General de Secretarios de Estado y Subsecretarios",
          quote := "3. La Secretaría de la Comisión General de Secretarios de Estado y Subsecretarios será ejercida por el Subsecretario de la Presidencia."
        },
        {
          kind := .procedure,
          who := "El Director del Secretariado del Gobierno",
          what := "actúa como Secretario de la Comisión",
          cond := ["ausencia, vacante o enfermedad del Subsecretario de la Presidencia"],
          quote := "En caso de ausencia, vacante o enfermedad, actuará como Secretario el Director del Secretariado del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a8», "4", some 3⟩,
      rules := [
        {
          kind := .effect,
          who := "Las deliberaciones de la Comisión General de Secretarios de Estado y Subsecretarios",
          what := "son reservadas",
          quote := "4. Las deliberaciones de la Comisión General de Secretarios de Estado y Subsecretarios serán reservadas."
        },
        {
          kind := .prohibition,
          who := "La Comisión General de Secretarios de Estado y Subsecretarios",
          what := "adoptar decisiones o acuerdos por delegación del Gobierno",
          quote := "En ningún caso la Comisión podrá adoptar decisiones o acuerdos por delegación del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a8», "5", some 4⟩,
      rules := [
        {
          kind := .competence,
          who := "La Comisión General de Secretarios de Estado y Subsecretarios",
          what := "le corresponden las funciones de las letras a) y b)",
          quote := "5. Corresponde a la Comisión General de Secretarios de Estado y Subsecretarios:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a8», "5/a", some 5⟩,
      rules := [
        {
          kind := .power,
          who := "La Comisión General de Secretarios de Estado y Subsecretarios",
          what := "examinar todos los asuntos que vayan a someterse a aprobación del Consejo de Ministros",
          exc := ["los nombramientos, ceses y ascensos a cualquiera de los empleos de la categoría de oficiales generales", "los asuntos que, excepcionalmente y por razones de urgencia, deban ser sometidos directamente al Consejo de Ministros"],
          quote := "a) El examen de todos los asuntos que vayan a someterse a aprobación del Consejo de Ministros, excepto los nombramientos, ceses, ascensos a cualquiera de los empleos de la categoría de oficiales generales y aquéllos que, excepcionalmente y por razones de urgencia, deban ser sometidos directamente al Consejo de Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a8», "5/b", some 6⟩,
      rules := [
        {
          kind := .power,
          who := "La Comisión General de Secretarios de Estado y Subsecretarios",
          what := "analizar o discutir los asuntos que, sin ser competencia del Consejo de Ministros o sus Comisiones Delegadas, afecten a varios Ministerios y le sean sometidos por su presidente",
          quote := "b) El análisis o discusión de aquellos asuntos que, sin ser competencia del Consejo de Ministros o sus Comisiones Delegadas, afecten a varios Ministerios y sean sometidos a la Comisión por su presidente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a8», "6", some 7⟩,
      rules := [
        {
          kind := .permission,
          who := "La Comisión General de Secretarios de Estado y Subsecretarios",
          what := "celebrar sesiones, deliberar y aprobar actas a distancia por medios electrónicos",
          cond := ["los miembros participantes se encuentran en territorio español", "queda acreditada su identidad"],
          quote := "6. La Comisión General de Secretarios de Estado y Subsecretarios podrá celebrar sesiones, deliberar y aprobar actas a distancia por medios electrónicos, siempre que los miembros participantes se encuentren en territorio español y quede acreditada su identidad."
        },
        {
          kind := .duty,
          who := "La Comisión General de Secretarios de Estado y Subsecretarios",
          what := "asegurar la comunicación en tiempo real entre los miembros y disponer los medios para garantizar el carácter secreto o reservado de las deliberaciones",
          cond := ["sesión a distancia por medios electrónicos"],
          quote := "Asimismo, se deberá asegurar la comunicación entre ellos en tiempo real durante la sesión, disponiéndose los medios necesarios para garantizar el carácter secreto o reservado de sus deliberaciones."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7]
}
theorem cov_a8_ok : cov_a8.ok = true := by decide +kernel
theorem cov_a8_complete : cov_a8.complete = true := by decide +kernel

/-- Artículo 9 (`BOE-A-1997-25336/a9`) [curated Hohfeldian rules] -/
noncomputable def cov_a9 : Coverage := {
  sec := EsLaw.Laws.LGob.«a9»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "1", some 0⟩,
      rules := [
        {
          kind := .establishment,
          who := "El Secretariado del Gobierno",
          what := "es órgano de apoyo del Consejo de Ministros, de las Comisiones Delegadas del Gobierno y de la Comisión General de Secretarios de Estado y Subsecretarios",
          quote := "1. El Secretariado del Gobierno, como órgano de apoyo del Consejo de Ministros, de las Comisiones Delegadas del Gobierno y de la Comisión General de Secretarios de Estado y Subsecretarios, ejercerá las siguientes funciones:"
        },
        {
          kind := .competence,
          who := "El Secretariado del Gobierno",
          what := "ejerce las funciones de las letras a) a f)",
          quote := "1. El Secretariado del Gobierno, como órgano de apoyo del Consejo de Ministros, de las Comisiones Delegadas del Gobierno y de la Comisión General de Secretarios de Estado y Subsecretarios, ejercerá las siguientes funciones:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "1/a", some 1⟩,
      rules := [
        {
          kind := .competence,
          who := "El Secretariado del Gobierno",
          what := "asistir al Ministro-Secretario del Consejo de Ministros",
          quote := "a) La asistencia al Ministro-Secretario del Consejo de Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "1/b", some 2⟩,
      rules := [
        {
          kind := .competence,
          who := "El Secretariado del Gobierno",
          what := "remitir las convocatorias a los miembros de los órganos colegiados del Gobierno",
          quote := "b) La remisión de las convocatorias a los diferentes miembros de los órganos colegiados anteriormente enumerados."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "1/c", some 3⟩,
      rules := [
        {
          kind := .competence,
          who := "El Secretariado del Gobierno",
          what := "colaborar con las Secretarías Técnicas de las Comisiones Delegadas del Gobierno",
          quote := "c) La colaboración con las Secretarías Técnicas de las Comisiones Delegadas del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "1/d", some 4⟩,
      rules := [
        {
          kind := .competence,
          who := "El Secretariado del Gobierno",
          what := "archivar y custodiar las convocatorias, órdenes del día y actas de las reuniones",
          quote := "d) El archivo y custodia de las convocatorias, órdenes del día y actas de las reuniones."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "1/e", some 5⟩,
      rules := [
        {
          kind := .duty,
          who := "El Secretariado del Gobierno",
          what := "velar por el cumplimiento de los principios de buena regulación en las iniciativas normativas y contribuir a la mejora de la calidad técnica de las disposiciones del Gobierno",
          quote := "e) Velar por el cumplimiento de los principios de buena regulación aplicables a las iniciativas normativas y contribuir a la mejora de la calidad técnica de las disposiciones aprobadas por el Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "1/f", some 6⟩,
      rules := [
        {
          kind := .duty,
          who := "El Secretariado del Gobierno",
          what := "velar por la correcta y fiel publicación en el Boletín Oficial del Estado de las disposiciones y normas del Gobierno que deban insertarse en él",
          quote := "f) Velar por la correcta y fiel publicación de las disposiciones y normas emanadas del Gobierno que deban insertarse en el \"Boletín Oficial del Estado\"."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "2", some 7⟩,
      rules := [
        {
          kind := .competence,
          who := "El Secretariado del Gobierno",
          what := "como órgano de asistencia al Ministro de la Presidencia, ejerce las funciones de las letras a) a c)",
          quote := "2. Asimismo, el Secretariado del Gobierno, como órgano de asistencia al Ministro de la Presidencia, ejercerá las siguientes funciones:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "2/a", some 8⟩,
      rules := [
        {
          kind := .competence,
          who := "El Secretariado del Gobierno",
          what := "tramitar la sanción y promulgación real de las leyes aprobadas por las Cortes Generales y la expedición de los Reales Decretos",
          quote := "a) Los trámites relativos a la sanción y promulgación real de las leyes aprobadas por las Cortes Generales y la expedición de los Reales Decretos."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "2/b", some 9⟩,
      rules := [
        {
          kind := .competence,
          who := "El Secretariado del Gobierno",
          what := "tramitar los actos y disposiciones del Rey cuyo refrendo corresponde al Presidente del Gobierno",
          quote := "b) La tramitación de los actos y disposiciones del Rey cuyo refrendo corresponde al Presidente del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "2/c", some 10⟩,
      rules := [
        {
          kind := .competence,
          who := "El Secretariado del Gobierno",
          what := "tramitar los actos y disposiciones que el ordenamiento jurídico atribuye a la competencia del Presidente del Gobierno",
          quote := "c) La tramitación de los actos y disposiciones que el ordenamiento jurídico atribuye a la competencia del Presidente del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "3", some 11⟩,
      rules := [
        {
          kind := .establishment,
          who := "El Secretariado del Gobierno",
          what := "se integra en la estructura orgánica del Ministerio de la Presidencia",
          quote := "3. El Secretariado del Gobierno se integra en la estructura orgánica del Ministerio de la Presidencia, tal como se prevea en el Real Decreto de estructura de ese Ministerio."
        },
        {
          kind := .competence,
          who := "El Director del Secretariado del Gobierno",
          what := "ejerce la secretaría adjunta de la Comisión General de Secretarios de Estado y Subsecretarios",
          quote := "El Director del Secretariado del Gobierno ejercerá la secretaría adjunta de la Comisión General de Secretarios de Estado y Subsecretarios."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a9», "4", some 12⟩,
      rules := [
        {
          kind := .duty,
          who := "El Secretariado del Gobierno",
          what := "proponer al Ministro de la Presidencia la aprobación de las instrucciones para la tramitación de asuntos ante los órganos colegiados del Gobierno",
          quote := "4. De conformidad con las funciones que tiene atribuidas y de acuerdo con las normas que rigen la elaboración de las disposiciones de carácter general, el Secretariado del Gobierno propondrá al Ministro de la Presidencia la aprobación de las instrucciones que han de seguirse para la tramitación de asuntos ante los órganos colegiados del Gobierno y los demás previstos en el apartado segundo de este artículo."
        },
        {
          kind := .procedure,
          who := "Las instrucciones de tramitación",
          what := "deben prever la forma de documentar electrónicamente propuestas y acuerdos, asegurando la identidad de los órganos intervinientes y la fehaciencia del contenido",
          quote := "Las instrucciones preverán expresamente la forma de documentar las propuestas y acuerdos adoptados por medios electrónicos, que deberán asegurar la identidad de los órganos intervinientes y la fehaciencia del contenido."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9, some 10, some 11, some 12]
}
theorem cov_a9_ok : cov_a9.ok = true := by decide +kernel
theorem cov_a9_complete : cov_a9.complete = true := by decide +kernel

/-- Artículo 10 (`BOE-A-1997-25336/a10`) [curated Hohfeldian rules] -/
noncomputable def cov_a10 : Coverage := {
  sec := EsLaw.Laws.LGob.«a10»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a10», "1", some 0⟩,
      rules := [
        {
          kind := .establishment,
          who := "Los Gabinetes",
          what := "son órganos de apoyo político y técnico del Presidente del Gobierno, de los Vicepresidentes, de los Ministros y de los Secretarios de Estado",
          quote := "1. Los Gabinetes son órganos de apoyo político y técnico del Presidente del Gobierno, de los Vicepresidentes, de los Ministros y de los Secretarios de Estado."
        },
        {
          kind := .prohibition,
          who := "Los miembros de los Gabinetes",
          what := "adoptar actos o resoluciones que correspondan legalmente a los órganos de la Administración General del Estado o de las organizaciones adscritas a ella",
          exc := ["su asistencia o pertenencia a órganos colegiados que adopten decisiones administrativas"],
          quote := "Los miembros de los Gabinetes realizan tareas de confianza y asesoramiento especial sin que en ningún caso puedan adoptar actos o resoluciones que correspondan legalmente a los órganos de la Administración General del Estado o de las organizaciones adscritas a ella, sin perjuicio de su asistencia o pertenencia a órganos colegiados que adopten decisiones administrativas."
        },
        {
          kind := .power,
          who := "Los directores de los gabinetes",
          what := "dictar los actos administrativos propios de la jefatura de la unidad que dirigen",
          quote := "Asimismo, los directores de los gabinetes podrán dictar los actos administrativos propios de la jefatura de la unidad que dirigen."
        },
        {
          kind := .purpose,
          who := "Los Gabinetes",
          what := "prestan apoyo a los miembros del Gobierno y Secretarios de Estado en su labor política, en las tareas parlamentarias y en sus relaciones con las instituciones y la organización administrativa",
          quote := "Particularmente, los Gabinetes prestan su apoyo a los miembros del Gobierno y Secretarios de Estado en el desarrollo de su labor política, en el cumplimiento de las tareas de carácter parlamentario y en sus relaciones con las instituciones y la organización administrativa."
        },
        {
          kind := .competence,
          who := "El Presidente del Gobierno",
          what := "regular por Real Decreto el Gabinete de la Presidencia del Gobierno, determinando entre otros aspectos su estructura y funciones",
          quote := "El Gabinete de la Presidencia del Gobierno se regulará por Real Decreto del Presidente en el que se determinará, entre otros aspectos, su estructura y funciones."
        },
        {
          kind := .effect,
          who := "El resto de Gabinetes",
          what := "se rigen por lo dispuesto en esta Ley",
          quote := "El resto de Gabinetes se regulará por lo dispuesto en esta Ley."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a10», "2", some 1⟩,
      rules := [
        {
          kind := .effect,
          who := "Los Directores de Gabinete",
          what := "tienen el nivel orgánico que se determine reglamentariamente",
          quote := "2. Los Directores de Gabinete tendrán el nivel orgánico que se determine reglamentariamente."
        },
        {
          kind := .effect,
          who := "El resto de miembros del Gabinete",
          what := "tienen la situación y grado administrativo que les corresponda según su legislación",
          quote := "El resto de miembros del Gabinete tendrán la situación y grado administrativo que les corresponda en virtud de la legislación correspondiente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a10», "3", some 2⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "determinar las retribuciones de los miembros de los Gabinetes",
          cond := ["dentro de las consignaciones presupuestarias establecidas al efecto", "adecuándose a las retribuciones de la Administración General del Estado"],
          quote := "3. Las retribuciones de los miembros de los Gabinetes se determinan por el Consejo de Ministros dentro de las consignaciones presupuestarias establecidas al efecto adecuándose, en todo caso, a las retribuciones de la Administración General del Estado."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a10_ok : cov_a10.ok = true := by decide +kernel
theorem cov_a10_complete : cov_a10.complete = true := by decide +kernel

/-- Artículo 11 (`BOE-A-1997-25336/a11`) [curated Hohfeldian rules] -/
noncomputable def cov_a11 : Coverage := {
  sec := EsLaw.Laws.LGob.«a11»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a11», "", none⟩,
      rules := [
        {
          kind := .definition,
          who := "Los miembros del Gobierno",
          what := "requisitos: ser español, mayor de edad, disfrutar de los derechos de sufragio activo y pasivo, no estar inhabilitado para empleo o cargo público por sentencia judicial firme y reunir los requisitos de idoneidad de la Ley 3/2015",
          quote := "Para ser miembro del Gobierno se requiere ser español, mayor de edad, disfrutar de los derechos de sufragio activo y pasivo, así como no estar inhabilitado para ejercer empleo o cargo público por sentencia judicial firme y reunir el resto de requisitos de idoneidad previstos en la Ley 3/2015, de 30 de marzo, reguladora del ejercicio del alto cargo de la Administración General del Estado."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a11_ok : cov_a11.ok = true := by decide +kernel
theorem cov_a11_complete : cov_a11.complete = true := by decide +kernel

/-- Artículo 12 (`BOE-A-1997-25336/a12`) [curated Hohfeldian rules] -/
noncomputable def cov_a12 : Coverage := {
  sec := EsLaw.Laws.LGob.«a12»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a12», "1", some 0⟩,
      rules := [
        {
          kind := .procedure,
          who := "El Presidente del Gobierno",
          what := "su nombramiento y cese se producen en los términos previstos en la Constitución",
          quote := "1. El nombramiento y cese del Presidente del Gobierno se producirá en los términos previstos en la Constitución."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a12», "2", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "nombrar y separar a los Vicepresidentes y Ministros",
          cond := ["a propuesta del Presidente del Gobierno"],
          quote := "2. Los Vicepresidentes y Ministros serán nombrados y separados por el Rey, a propuesta del Presidente del Gobierno."
        },
        {
          kind := .effect,
          who := "El nombramiento de Vicepresidente o Ministro",
          what := "conlleva el cese en el puesto que se estuviera desempeñando",
          exc := ["la designación como Vicepresidente de un Ministro que conserve la titularidad del Departamento"],
          quote := "El nombramiento conllevará el cese en el puesto que, en su caso, se estuviera desempeñando, salvo cuando en el caso de los Vicepresidentes, se designe como tal a un Ministro que conserve la titularidad del Departamento."
        },
        {
          kind := .procedure,
          who := "El nombramiento del nuevo titular",
          what := "deja constancia de que el cese en el cargo anterior correspondía al Consejo de Ministros",
          cond := ["el cese en el anterior cargo corresponde al Consejo de Ministros"],
          quote := "Cuando el cese en el anterior cargo correspondiera al Consejo de Ministros, se dejará constancia de esta circunstancia en el nombramiento del nuevo titular."
        },
        {
          kind := .effect,
          who := "La separación de los Ministros sin cartera",
          what := "lleva aparejada la extinción de dichos órganos",
          quote := "La separación de los Ministros sin cartera llevará aparejada la extinción de dichos órganos."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a12», "2bis", some 2⟩,
      rules := [
        {
          kind := .duty,
          who := "Quien propone y quien nombra a Vicepresidentes y Ministros (sujeto no expreso en el texto)",
          what := "garantizar la presencia equilibrada de mujeres y hombres en el nombramiento de las personas titulares de Vicepresidencias y Ministerios",
          amt := "cada sexo como mínimo el cuarenta por ciento en su conjunto",
          quote := "2 bis. En el nombramiento de las personas titulares de las Vicepresidencias y los Ministerios se garantizará el principio de presencia equilibrada de mujeres y hombres, de forma que cada uno de los sexos suponga como mínimo el cuarenta por ciento en su conjunto."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a12», "3", some 3⟩,
      rules := [
        {
          kind := .effect,
          who := "La separación de los Vicepresidentes del Gobierno",
          what := "lleva aparejada la extinción de dichos órganos",
          exc := ["que simultáneamente se designe otro vicepresidente en sustitución del separado"],
          quote := "3. La separación de los Vicepresidentes del Gobierno llevará aparejada la extinción de dichos órganos, salvo el caso en que simultáneamente se designe otro vicepresidente en sustitución del separado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a12», "4", some 4⟩,
      rules := [
        {
          kind := .competence,
          who := "Real Decreto (el texto no precisa el órgano que lo aprueba)",
          what := "regular el estatuto aplicable a los Presidentes del Gobierno tras su cese",
          quote := "4. Por Real Decreto se regulará el estatuto que fuera aplicable a los Presidentes del Gobierno tras su cese."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a12_ok : cov_a12.ok = true := by decide +kernel
theorem cov_a12_complete : cov_a12.complete = true := by decide +kernel

/-- Artículo 13 (`BOE-A-1997-25336/a13`) [curated Hohfeldian rules] -/
noncomputable def cov_a13 : Coverage := {
  sec := EsLaw.Laws.LGob.«a13»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a13», "1", some 0⟩,
      rules := [
        {
          kind := .procedure,
          who := "Los Vicepresidentes, según su orden de prelación, y en su defecto los Ministros, según el orden de precedencia de los Departamentos",
          what := "asumen las funciones del Presidente del Gobierno",
          cond := ["vacante, ausencia o enfermedad del Presidente del Gobierno"],
          quote := "1. En los casos de vacante, ausencia o enfermedad, las funciones del Presidente del Gobierno serán asumidas por los Vicepresidentes, de acuerdo con el correspondiente orden de prelación, y, en defecto de ellos, por los Ministros, según el orden de precedencia de los Departamentos."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a13», "2", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "determinar por Real Decreto la suplencia de los Ministros para el despacho ordinario de los asuntos de su competencia",
          quote := "2. La suplencia de los Ministros, para el despacho ordinario de los asuntos de su competencia, será determinada por Real Decreto del Presidente del Gobierno, debiendo recaer, en todo caso, en otro miembro del Gobierno."
        },
        {
          kind := .duty,
          who := "El Presidente del Gobierno",
          what := "hacer recaer la suplencia de un Ministro en otro miembro del Gobierno",
          quote := "2. La suplencia de los Ministros, para el despacho ordinario de los asuntos de su competencia, será determinada por Real Decreto del Presidente del Gobierno, debiendo recaer, en todo caso, en otro miembro del Gobierno."
        },
        {
          kind := .duty,
          who := "El Presidente del Gobierno",
          what := "expresar en el Real Decreto de suplencia, entre otras cuestiones, la causa y el carácter de la suplencia",
          quote := "El Real Decreto expresará entre otras cuestiones la causa y el carácter de la suplencia."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a13», "3", some 2⟩,
      rules := [
        {
          kind := .definition,
          who := "Ausencia de un miembro del Gobierno",
          what := "no lo es la interrupción transitoria de la asistencia a la reunión de un órgano colegiado",
          quote := "3. No se entenderá por ausencia la interrupción transitoria de la asistencia a la reunión de un órgano colegiado."
        },
        {
          kind := .procedure,
          who := "La siguiente autoridad en rango presente",
          what := "ejerce las funciones del miembro del Gobierno durante la interrupción transitoria",
          quote := "En tales casos, las funciones que pudieran corresponder al miembro del gobierno durante esa situación serán ejercidas por la siguiente autoridad en rango presente."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a13_ok : cov_a13.ok = true := by decide +kernel
theorem cov_a13_complete : cov_a13.complete = true := by decide +kernel

/-- Artículo 14 (`BOE-A-1997-25336/a14`) [curated Hohfeldian rules] -/
noncomputable def cov_a14 : Coverage := {
  sec := EsLaw.Laws.LGob.«a14»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a14», "1", some 0⟩,
      rules := [
        {
          kind := .prohibition,
          who := "Los miembros del Gobierno",
          what := "ejercer otras funciones representativas que las propias del mandato parlamentario, cualquier otra función pública que no derive de su cargo, o actividad profesional o mercantil alguna",
          quote := "1. Los miembros del Gobierno no podrán ejercer otras funciones representativas que las propias del mandato parlamentario, ni cualquier otra función pública que no derive de su cargo, ni actividad profesional o mercantil alguna."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a14», "2", some 1⟩,
      rules := [
        {
          kind := .duty,
          who := "Los miembros del Gobierno",
          what := "están sujetos al régimen de incompatibilidades de los altos cargos de la Administración General del Estado",
          quote := "2. Será de aplicación, asimismo, a los miembros del Gobierno el régimen de incompatibilidades de los altos cargos de la Administración General del Estado."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a14_ok : cov_a14.ok = true := by decide +kernel
theorem cov_a14_complete : cov_a14.complete = true := by decide +kernel

/-- Artículo 15 (`BOE-A-1997-25336/a15`) [curated Hohfeldian rules] -/
noncomputable def cov_a15 : Coverage := {
  sec := EsLaw.Laws.LGob.«a15»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a15», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "nombrar y separar por Real Decreto a los Secretarios de Estado",
          cond := ["a propuesta del Presidente del Gobierno o del miembro del Gobierno a cuyo Departamento pertenezcan"],
          quote := "1. Los Secretarios de Estado son nombrados y separados por Real Decreto del Consejo de Ministros, aprobado a propuesta del Presidente del Gobierno o del miembro del Gobierno a cuyo Departamento pertenezcan."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a15», "2", some 1⟩,
      rules := [
        {
          kind := .procedure,
          who := "La suplencia de los Secretarios de Estado del mismo Departamento",
          what := "se determina según el orden de precedencia derivado del Real Decreto de estructura orgánica del Ministerio",
          quote := "2. La suplencia de los Secretarios de Estado del mismo Departamento se determinará según el orden de precedencia que se derive del Real Decreto de estructura orgánica del Ministerio."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a15», "3", some 2⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "designar a quien supla a los Secretarios de Estado dependientes directamente de la Presidencia del Gobierno",
          quote := "3. Los Secretarios de Estado dependientes directamente de la Presidencia del Gobierno serán suplidos por quien designe el Presidente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a15», "4", some 3⟩,
      rules := [
        {
          kind := .duty,
          who := "Los Secretarios de Estado",
          what := "están sujetos al régimen de incompatibilidades de los altos cargos de la Administración General del Estado",
          quote := "4. Es de aplicación a los Secretarios de Estado el régimen de incompatibilidades previsto para los altos cargos de la Administración General del Estado."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a15_ok : cov_a15.ok = true := by decide +kernel
theorem cov_a15_complete : cov_a15.complete = true := by decide +kernel

/-- Artículo 16 (`BOE-A-1997-25336/a16`) [curated Hohfeldian rules] -/
noncomputable def cov_a16 : Coverage := {
  sec := EsLaw.Laws.LGob.«a16»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a16», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "nombrar y separar por Real Decreto a los Directores de los Gabinetes del Presidente, de los Vicepresidentes y de los Ministros",
          quote := "1. Los Directores de los Gabinetes del Presidente, de los Vicepresidentes y de los Ministros serán nombrados y separados por Real Decreto aprobado en Consejo de Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a16», "2", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "Los Ministros (mediante Orden Ministerial)",
          what := "nombrar a los Directores de Gabinete de los Secretarios de Estado",
          cond := ["previo conocimiento del Consejo de Ministros"],
          quote := "2. Los Directores de Gabinete de los Secretarios de Estado serán nombrados por Orden Ministerial, previo conocimiento del Consejo de Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a16», "3", some 2⟩,
      rules := [
        {
          kind := .effect,
          who := "Los Directores de los Gabinetes",
          what := "cesan automáticamente cuando cesa el titular del cargo del que dependen",
          quote := "3. Los Directores de los Gabinetes cesarán automáticamente cuando cese el titular del cargo del que dependen."
        },
        {
          kind := .effect,
          who := "Los Directores de los Gabinetes",
          what := "continúan hasta la formación del nuevo Gobierno",
          cond := ["Gobierno en funciones"],
          quote := "En el supuesto del Gobierno en funciones continuarán hasta la formación del nuevo Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a16», "4", some 3⟩,
      rules := [
        {
          kind := .effect,
          who := "Los funcionarios que se incorporen a los Gabinetes",
          what := "pasan a la situación de servicios especiales",
          exc := ["que opten por permanecer en la situación de servicio activo en su Administración de origen"],
          quote := "4. Los funcionarios que se incorporen a los Gabinetes a que se refiere este artículo pasarán a la situación de servicios especiales, salvo que opten por permanecer en la situación de servicio activo en su Administración de origen."
        },
        {
          kind := .right,
          who := "El personal no funcionario que se incorpore a los Gabinetes",
          what := "reserva del puesto y antigüedad",
          cond := ["conforme a su legislación específica"],
          quote := "Del mismo modo, el personal no funcionario que se incorpore a estos Gabinetes tendrá derecho a la reserva del puesto y antigüedad, conforme a lo dispuesto en su legislación específica."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a16_ok : cov_a16.ok = true := by decide +kernel
theorem cov_a16_complete : cov_a16.complete = true := by decide +kernel

/-- Artículo 17 (`BOE-A-1997-25336/a17`) [curated Hohfeldian rules] -/
noncomputable def cov_a17 : Coverage := {
  sec := EsLaw.Laws.LGob.«a17»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a17», "", none⟩,
      rules := [
        {
          kind := .effect,
          who := "El Gobierno",
          what := "se rige en su organización y funcionamiento por esta Ley y por las normas de las letras a) y b)",
          quote := "El Gobierno se rige, en su organización y funcionamiento, por la presente Ley y por:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a17», "a", some 0⟩,
      rules := [
        {
          kind := .effect,
          who := "Los Reales Decretos del Presidente del Gobierno sobre composición y organización del Gobierno y de sus órganos de colaboración y apoyo",
          what := "rigen la organización y funcionamiento del Gobierno",
          quote := "a) Los Reales Decretos del Presidente del Gobierno sobre la composición y organización del Gobierno, así como de sus órganos de colaboración y apoyo."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a17», "b", some 1⟩,
      rules := [
        {
          kind := .effect,
          who := "Las disposiciones organizativas internas, de funcionamiento y actuación del Presidente del Gobierno o del Consejo de Ministros",
          what := "rigen la organización y funcionamiento del Gobierno",
          quote := "b) Las disposiciones organizativas internas, de funcionamiento y actuación emanadas del Presidente del Gobierno o del Consejo de Ministros."
        }
      ]
    }
  ],
  worded := [none, some 0, some 1]
}
theorem cov_a17_ok : cov_a17.ok = true := by decide +kernel
theorem cov_a17_complete : cov_a17.complete = true := by decide +kernel

/-- Artículo 18 (`BOE-A-1997-25336/a18`) [curated Hohfeldian rules] -/
noncomputable def cov_a18 : Coverage := {
  sec := EsLaw.Laws.LGob.«a18»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a18», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "convocar y presidir las reuniones del Consejo de Ministros",
          quote := "1. El Presidente del Gobierno convoca y preside las reuniones del Consejo de Ministros, actuando como Secretario el Ministro de la Presidencia."
        },
        {
          kind := .competence,
          who := "El Ministro de la Presidencia",
          what := "actúa como Secretario del Consejo de Ministros",
          quote := "1. El Presidente del Gobierno convoca y preside las reuniones del Consejo de Ministros, actuando como Secretario el Ministro de la Presidencia."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a18», "2", some 1⟩,
      rules := [
        {
          kind := .definition,
          who := "Las reuniones del Consejo de Ministros",
          what := "pueden tener carácter decisorio o deliberante",
          quote := "2. Las reuniones del Consejo de Ministros podrán tener carácter decisorio o deliberante."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a18», "3", some 2⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "fijar el orden del día de las reuniones del Consejo de Ministros",
          quote := "3. El orden del día de las reuniones del Consejo de Ministros se fijará por el Presidente del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a18», "4", some 3⟩,
      rules := [
        {
          kind := .procedure,
          who := "El acta de las sesiones del Consejo de Ministros",
          what := "se levanta y recoge exclusivamente tiempo y lugar de celebración, asistentes, acuerdos adoptados e informes presentados",
          quote := "4. De las sesiones del Consejo de Ministros se levantará acta en la que figurarán, exclusivamente, las circunstancias relativas al tiempo y lugar de su celebración, la relación de asistentes, los acuerdos adoptados y los informes presentados."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a18_ok : cov_a18.ok = true := by decide +kernel
theorem cov_a18_complete : cov_a18.complete = true := by decide +kernel

/-- Artículo 19 (`BOE-A-1997-25336/a19`) [curated Hohfeldian rules] -/
noncomputable def cov_a19 : Coverage := {
  sec := EsLaw.Laws.LGob.«a19»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a19», "", none⟩,
      rules := [
        {
          kind := .effect,
          who := "Las Comisiones Delegadas del Gobierno y la Comisión General de Secretarios de Estado y Subsecretarios",
          what := "se les aplica el artículo 18 en relación con las actas",
          refs := [⟨EsLaw.Laws.LGob.«a18», "", none⟩],
          quote := "A las Comisiones Delegadas del Gobierno y a la Comisión General de Secretarios de Estado y Subsecretarios les será de aplicación lo dispuesto en el artículo 18 de la presente Ley en relación con las actas de dichos órganos colegiados."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a19_ok : cov_a19.ok = true := by decide +kernel
theorem cov_a19_complete : cov_a19.complete = true := by decide +kernel

/-- Artículo 20 (`BOE-A-1997-25336/a20`) [curated Hohfeldian rules] -/
noncomputable def cov_a20 : Coverage := {
  sec := EsLaw.Laws.LGob.«a20»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a20», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno y los Ministros",
          what := "delegar el ejercicio de competencias propias en los órganos de las letras a) y b)",
          quote := "1. Pueden delegar el ejercicio de competencias propias:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a20», "1/a", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "delegar el ejercicio de competencias propias en el Vicepresidente o Vicepresidentes y en los Ministros",
          quote := "a) El Presidente del Gobierno en favor del Vicepresidente o Vicepresidentes y de los Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a20», "1/b", some 2⟩,
      rules := [
        {
          kind := .power,
          who := "Los Ministros",
          what := "delegar el ejercicio de competencias propias en los Secretarios de Estado y Subsecretarios dependientes de ellos, en los Delegados del Gobierno en las Comunidades Autónomas y en los demás órganos directivos del Ministerio",
          quote := "b) Los Ministros en favor de los Secretarios de Estado y de los Subsecretarios dependientes de ellos, de los Delegados del Gobierno en las Comunidades Autónomas y de los demás órganos directivos del Ministerio."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a20», "2", some 3⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "delegar sus funciones administrativas en las Comisiones Delegadas del Gobierno",
          cond := ["a propuesta del Presidente del Gobierno"],
          quote := "2. Asimismo, son delegables a propuesta del Presidente del Gobierno las funciones administrativas del Consejo de Ministros en las Comisiones Delegadas del Gobierno."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a20», "3", some 4⟩,
      rules := [
        {
          kind := .prohibition,
          who := "Los órganos del Gobierno titulares de las competencias enumeradas",
          what := "delegar las competencias de las letras a) a d)",
          quote := "3. No son en ningún caso delegables las siguientes competencias:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a20», "3/a", some 5⟩,
      rules := [
        {
          kind := .prohibition,
          who := "Los órganos del Gobierno titulares de las competencias enumeradas",
          what := "delegar las competencias atribuidas directamente por la Constitución",
          quote := "a) Las atribuidas directamente por la Constitución."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a20», "3/b", some 6⟩,
      rules := [
        {
          kind := .prohibition,
          who := "El Consejo de Ministros",
          what := "delegar las competencias relativas al nombramiento y separación de los altos cargos",
          quote := "b) Las relativas al nombramiento y separación de los altos cargos atribuidas al Consejo de Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a20», "3/c", some 7⟩,
      rules := [
        {
          kind := .prohibition,
          who := "Los órganos colegiados del Gobierno",
          what := "delegar las competencias que tienen atribuidas",
          exc := ["la delegación de funciones administrativas del Consejo de Ministros en las Comisiones Delegadas (apartado 2)"],
          refs := [⟨EsLaw.Laws.LGob.«a20», "2", some 3⟩],
          quote := "c) Las atribuidas a los órganos colegiados del Gobierno, con la excepción prevista en el apartado 2 de este artículo."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a20», "3/d", some 8⟩,
      rules := [
        {
          kind := .prohibition,
          who := "Los órganos del Gobierno titulares de las competencias enumeradas",
          what := "delegar las competencias atribuidas por una ley que prohíba expresamente la delegación",
          quote := "d) Las atribuidas por una ley que prohíba expresamente la delegación."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a20», "4", some 9⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "avocar para sí el conocimiento de un asunto cuya decisión corresponda a las Comisiones Delegadas del Gobierno",
          cond := ["a propuesta del Presidente del Gobierno"],
          quote := "4. El Consejo de Ministros podrá avocar para sí, a propuesta del Presidente del Gobierno, el conocimiento de un asunto cuya decisión corresponda a las Comisiones Delegadas del Gobierno."
        },
        {
          kind := .procedure,
          who := "La avocación",
          what := "se realiza mediante acuerdo motivado, mencionado expresamente en la decisión que se adopte",
          quote := "La avocación se realizará mediante acuerdo motivado al efecto, del que se hará mención expresa en la decisión que se adopte en el ejercicio de la avocación."
        },
        {
          kind := .exemption,
          who := "El acuerdo de avocación",
          what := "no es recurrible de forma autónoma",
          exc := ["puede impugnarse en el recurso que se interponga contra la decisión adoptada"],
          quote := "Contra el acuerdo de avocación no cabrá recurso, aunque podrá impugnarse en el que, en su caso, se interponga contra la decisión adoptada."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9]
}
theorem cov_a20_ok : cov_a20.ok = true := by decide +kernel
theorem cov_a20_complete : cov_a20.complete = true := by decide +kernel

/-- Artículo 21 (`BOE-A-1997-25336/a21`) [curated Hohfeldian rules] -/
noncomputable def cov_a21 : Coverage := {
  sec := EsLaw.Laws.LGob.«a21»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a21», "1", some 0⟩,
      rules := [
        {
          kind := .effect,
          who := "El Gobierno",
          what := "cesa tras la celebración de elecciones generales, en los casos de pérdida de confianza parlamentaria previstos en la Constitución, o por dimisión o fallecimiento de su Presidente",
          quote := "1. El Gobierno cesa tras la celebración de elecciones generales, en los casos de pérdida de confianza parlamentaria previstos en la Constitución, o por dimisión o fallecimiento de su Presidente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a21», "2", some 1⟩,
      rules := [
        {
          kind := .effect,
          who := "El Gobierno cesante",
          what := "continúa en funciones hasta la toma de posesión del nuevo Gobierno, con las limitaciones de esta Ley",
          quote := "2. El Gobierno cesante continúa en funciones hasta la toma de posesión del nuevo Gobierno, con las limitaciones establecidas en esta Ley."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a21», "3", some 2⟩,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno en funciones",
          what := "facilitar el normal desarrollo del proceso de formación del nuevo Gobierno y el traspaso de poderes al mismo",
          quote := "3. El Gobierno en funciones facilitará el normal desarrollo del proceso de formación del nuevo Gobierno y el traspaso de poderes al mismo y limitará su gestión al despacho ordinario de los asuntos públicos, absteniéndose de adoptar, salvo casos de urgencia debidamente acreditados o por razones de interés general cuya acreditación expresa así lo justifique, cualesquiera otras medidas."
        },
        {
          kind := .prohibition,
          who := "El Gobierno en funciones",
          what := "adoptar medidas distintas del despacho ordinario de los asuntos públicos",
          exc := ["casos de urgencia debidamente acreditados", "razones de interés general cuya acreditación expresa así lo justifique"],
          quote := "3. El Gobierno en funciones facilitará el normal desarrollo del proceso de formación del nuevo Gobierno y el traspaso de poderes al mismo y limitará su gestión al despacho ordinario de los asuntos públicos, absteniéndose de adoptar, salvo casos de urgencia debidamente acreditados o por razones de interés general cuya acreditación expresa así lo justifique, cualesquiera otras medidas."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a21», "4", some 3⟩,
      rules := [
        {
          kind := .prohibition,
          who := "El Presidente del Gobierno en funciones",
          what := "ejercer las facultades de las letras a) a c)",
          quote := "4. El Presidente del Gobierno en funciones no podrá ejercer las siguientes facultades:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a21», "4/a", some 4⟩,
      rules := [
        {
          kind := .prohibition,
          who := "El Presidente del Gobierno en funciones",
          what := "proponer al Rey la disolución de las Cámaras o de las Cortes Generales",
          quote := "a) Proponer al Rey la disolución de alguna de las Cámaras, o de las Cortes Generales."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a21», "4/b", some 5⟩,
      rules := [
        {
          kind := .prohibition,
          who := "El Presidente del Gobierno en funciones",
          what := "plantear la cuestión de confianza",
          quote := "b) Plantear la cuestión de confianza."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a21», "4/c", some 6⟩,
      rules := [
        {
          kind := .prohibition,
          who := "El Presidente del Gobierno en funciones",
          what := "proponer al Rey la convocatoria de un referéndum consultivo",
          quote := "c) Proponer al Rey la convocatoria de un referéndum consultivo."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a21», "5", some 7⟩,
      rules := [
        {
          kind := .prohibition,
          who := "El Gobierno en funciones",
          what := "ejercer las facultades de las letras a) y b)",
          quote := "5. El Gobierno en funciones no podrá ejercer las siguientes facultades:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a21», "5/a", some 8⟩,
      rules := [
        {
          kind := .prohibition,
          who := "El Gobierno en funciones",
          what := "aprobar el Proyecto de Ley de Presupuestos Generales del Estado",
          quote := "a) Aprobar el Proyecto de Ley de Presupuestos Generales del Estado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a21», "5/b", some 9⟩,
      rules := [
        {
          kind := .prohibition,
          who := "El Gobierno en funciones",
          what := "remitir proyectos de ley al Congreso de los Diputados o, en su caso, al Senado",
          quote := "b) Presentar proyectos de ley al Congreso de los Diputados o, en su caso, al Senado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a21», "6", some 10⟩,
      rules := [
        {
          kind := .effect,
          who := "Las delegaciones legislativas otorgadas por las Cortes Generales",
          what := "quedan en suspenso",
          cond := ["el Gobierno está en funciones como consecuencia de la celebración de elecciones generales"],
          quote := "6. Las delegaciones legislativas otorgadas por las Cortes Generales quedarán en suspenso durante todo el tiempo que el Gobierno esté en funciones como consecuencia de la celebración de elecciones generales."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9, some 10]
}
theorem cov_a21_ok : cov_a21.ok = true := by decide +kernel
theorem cov_a21_complete : cov_a21.complete = true := by decide +kernel

/-- Artículo 22 (`BOE-A-1997-25336/a22`) [curated Hohfeldian rules] -/
noncomputable def cov_a22 : Coverage := {
  sec := EsLaw.Laws.LGob.«a22»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a22», "", none⟩,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno",
          what := "ejercer la iniciativa y la potestad reglamentaria de conformidad con los principios y reglas del Título VI de la Ley 39/2015 y del Título V de esta Ley",
          refs := [⟨EsLaw.Laws.LPACAP.«a127», "", none⟩, ⟨EsLaw.Laws.LPACAP.«a128», "", none⟩, ⟨EsLaw.Laws.LPACAP.«a129», "", none⟩, ⟨EsLaw.Laws.LPACAP.«a130», "", none⟩, ⟨EsLaw.Laws.LPACAP.«a131», "", none⟩, ⟨EsLaw.Laws.LPACAP.«a132», "", none⟩, ⟨EsLaw.Laws.LPACAP.«a133», "", none⟩],
          quote := "El Gobierno ejercerá la iniciativa y la potestad reglamentaria de conformidad con los principios y reglas establecidos en el Título VI de la Ley 39/2015, de 1 de octubre, del Procedimiento Administrativo Común de las Administraciones Públicas y en el presente Título."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a22_ok : cov_a22.ok = true := by decide +kernel
theorem cov_a22_complete : cov_a22.complete = true := by decide +kernel

/-- Artículo 23 (`BOE-A-1997-25336/a23`) [curated Hohfeldian rules] -/
noncomputable def cov_a23 : Coverage := {
  sec := EsLaw.Laws.LGob.«a23»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a23», "", none⟩,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno y sus miembros (como autores o proponentes de leyes y reglamentos)",
          what := "prever en las disposiciones de entrada en vigor el comienzo de la vigencia el 2 de enero o el 1 de julio siguientes a su aprobación",
          cond := ["la norma impone nuevas obligaciones a personas físicas o jurídicas que desempeñan una actividad económica o profesional, como consecuencia del ejercicio de ésta"],
          exc := ["lo establecido en el artículo 2.1 del Código Civil"],
          when := "2 de enero o 1 de julio siguientes a la aprobación",
          refs := [⟨EsLaw.Laws.CC.«a2», "1", some 0⟩],
          quote := "Sin perjuicio de lo establecido en el artículo 2.1 del Código Civil, las disposiciones de entrada en vigor de las leyes o reglamentos, cuya aprobación o propuesta corresponda al Gobierno o a sus miembros, y que impongan nuevas obligaciones a las personas físicas o jurídicas que desempeñen una actividad económica o profesional como consecuencia del ejercicio de ésta, preverán el comienzo de su vigencia el 2 de enero o el 1 de julio siguientes a su aprobación."
        },
        {
          kind := .exemption,
          who := "Los reales decretos-leyes y las normas cuyo plazo de transposición de directivas u otras razones justificadas lo aconsejen",
          what := "no están sujetos a la regla de entrada en vigor del 2 de enero o del 1 de julio",
          cond := ["la razón debe quedar acreditada en la Memoria"],
          quote := "Lo previsto en este artículo no será de aplicación a los reales decretos-leyes, ni cuando el cumplimiento del plazo de transposición de directivas europeas u otras razones justificadas así lo aconsejen, debiendo quedar este hecho debidamente acreditado en la respectiva Memoria."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a23_ok : cov_a23.ok = true := by decide +kernel
theorem cov_a23_complete : cov_a23.complete = true := by decide +kernel

/-- Artículo 24 (`BOE-A-1997-25336/a24`) [curated Hohfeldian rules] -/
noncomputable def cov_a24 : Coverage := {
  sec := EsLaw.Laws.LGob.«a24»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a24», "1", some 0⟩,
      rules := [
        {
          kind := .definition,
          who := "Las decisiones del Gobierno de la Nación y de sus miembros",
          what := "revisten las formas de las letras a) a f)",
          quote := "1. Las decisiones del Gobierno de la Nación y de sus miembros revisten las formas siguientes:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a24», "1/a", some 1⟩,
      rules := [
        {
          kind := .definition,
          who := "Reales Decretos Legislativos y Reales Decretos-leyes",
          what := "las decisiones que aprueban, respectivamente, las normas de los artículos 82 y 86 de la Constitución",
          refs := [⟨CE.«a82», "", none⟩, ⟨CE.«a86», "", none⟩],
          quote := "a) Reales Decretos Legislativos y Reales Decretos-leyes, las decisiones que aprueban, respectivamente, las normas previstas en los artículos 82 y 86 de la Constitución."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a24», "1/b", some 2⟩,
      rules := [
        {
          kind := .definition,
          who := "Reales Decretos del Presidente del Gobierno",
          what := "las disposiciones y actos cuya adopción se atribuye al Presidente",
          quote := "b) Reales Decretos del Presidente del Gobierno, las disposiciones y actos cuya adopción venga atribuida al Presidente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a24», "1/c", some 3⟩,
      rules := [
        {
          kind := .definition,
          who := "Reales Decretos acordados en Consejo de Ministros",
          what := "las decisiones que aprueban normas reglamentarias de su competencia y las resoluciones que deban adoptar esa forma",
          quote := "c) Reales Decretos acordados en Consejo de Ministros, las decisiones que aprueben normas reglamentarias de la competencia de éste y las resoluciones que deban adoptar dicha forma jurídica."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a24», "1/d", some 4⟩,
      rules := [
        {
          kind := .definition,
          who := "Acuerdos del Consejo de Ministros",
          what := "las decisiones del Consejo que no deban adoptar la forma de Real Decreto",
          quote := "d) Acuerdos del Consejo de Ministros, las decisiones de dicho órgano colegiado que no deban adoptar la forma de Real Decreto."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a24», "1/e", some 5⟩,
      rules := [
        {
          kind := .definition,
          who := "Acuerdos adoptados en Comisiones Delegadas del Gobierno",
          what := "las disposiciones y resoluciones de esas Comisiones, con forma de Orden del Ministro competente o del Ministro de la Presidencia si la competencia corresponde a distintos Ministros",
          quote := "e) Acuerdos adoptados en Comisiones Delegadas del Gobierno, las disposiciones y resoluciones de tales órganos colegiados. Tales acuerdos revestirán la forma de Orden del Ministro competente o del Ministro de la Presidencia, cuando la competencia corresponda a distintos Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a24», "1/f", some 6⟩,
      rules := [
        {
          kind := .definition,
          who := "Órdenes Ministeriales",
          what := "las disposiciones y resoluciones de los Ministros; si afectan a varios Departamentos, Orden del Ministro de la Presidencia a propuesta de los Ministros interesados",
          quote := "f) Órdenes Ministeriales, las disposiciones y resoluciones de los Ministros. Cuando la disposición o resolución afecte a varios Departamentos revestirá la forma de Orden del Ministro de la Presidencia, dictada a propuesta de los Ministros interesados."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a24», "2", some 7⟩,
      rules := [
        {
          kind := .definition,
          who := "Los reglamentos",
          what := "se ordenan según la jerarquía de los números 1.º y 2.º",
          quote := "2. Los reglamentos se ordenarán según la siguiente jerarquía:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a24», "2/1º", some 8⟩,
      rules := [
        {
          kind := .definition,
          who := "Las disposiciones aprobadas por Real Decreto del Presidente del Gobierno o acordado en el Consejo de Ministros",
          what := "ocupan el primer rango reglamentario",
          quote := "1.º Disposiciones aprobadas por Real Decreto del Presidente del Gobierno o acordado en el Consejo de Ministros."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a24», "2/2º", some 9⟩,
      rules := [
        {
          kind := .definition,
          who := "Las disposiciones aprobadas por Orden Ministerial",
          what := "ocupan el segundo rango reglamentario",
          quote := "2.º Disposiciones aprobadas por Orden Ministerial."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9]
}
theorem cov_a24_ok : cov_a24.ok = true := by decide +kernel
theorem cov_a24_complete : cov_a24.complete = true := by decide +kernel

/-- Artículo 25 (`BOE-A-1997-25336/a25`) [curated Hohfeldian rules] -/
noncomputable def cov_a25 : Coverage := {
  sec := EsLaw.Laws.LGob.«a25»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a25», "1", some 0⟩,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno",
          what := "aprobar un Plan Normativo con las iniciativas legislativas o reglamentarias que vayan a elevarse para su aprobación en el año siguiente",
          when := "anualmente",
          quote := "1. El Gobierno aprobará anualmente un Plan Normativo que contendrá las iniciativas legislativas o reglamentarias que vayan a ser elevadas para su aprobación en el año siguiente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a25», "2", some 1⟩,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno (en el Plan Anual Normativo)",
          what := "identificar las normas que habrán de someterse a un análisis de los resultados de su aplicación, atendiendo sobre todo a su coste y a las cargas administrativas",
          quote := "2. El Plan Anual Normativo identificará, con arreglo a los criterios que se establezcan reglamentariamente, las normas que habrán de someterse a un análisis sobre los resultados de su aplicación, atendiendo fundamentalmente al coste que suponen para la Administración o los destinatarios y las cargas administrativas impuestas a estos últimos."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a25», "3", some 2⟩,
      rules := [
        {
          kind := .duty,
          who := "El proponente de una propuesta normativa no incluida en el Plan Anual Normativo",
          what := "justificar este hecho en la Memoria del Análisis de Impacto Normativo",
          cond := ["la propuesta no figura en el Plan Anual Normativo"],
          quote := "3. Cuando se eleve para su aprobación por el órgano competente una propuesta normativa que no figurara en el Plan Anual Normativo al que se refiere el presente artículo será necesario justificar este hecho en la correspondiente Memoria del Análisis de Impacto Normativo."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a25», "4", some 3⟩,
      rules := [
        {
          kind := .competence,
          who := "El Ministerio de la Presidencia",
          what := "coordinar el Plan Anual Normativo para asegurar la congruencia de las iniciativas y evitar sucesivas modificaciones del régimen legal de un sector en un corto espacio de tiempo",
          quote := "4. El Plan Anual Normativo estará coordinado por el Ministerio de la Presidencia, con el objeto de asegurar la congruencia de todas las iniciativas que se tramiten y de evitar sucesivas modificaciones del régimen legal aplicable a un determinado sector o área de actividad en un corto espacio de tiempo."
        },
        {
          kind := .duty,
          who := "El Ministro de la Presidencia",
          what := "elevar el Plan Anual Normativo al Consejo de Ministros para su aprobación",
          when := "antes del 30 de abril",
          quote := "El Ministro de la Presidencia elevará el Plan al Consejo de Ministros para su aprobación antes del 30 de abril."
        },
        {
          kind := .power,
          who := "El Ministerio de la Presidencia",
          what := "aprobar por orden los modelos de información a remitir sobre cada iniciativa normativa para su inclusión en el Plan",
          quote := "Por orden del Ministerio de la Presidencia se aprobarán los modelos que contengan la información a remitir sobre cada iniciativa normativa para su inclusión en el Plan."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a25_ok : cov_a25.ok = true := by decide +kernel
theorem cov_a25_complete : cov_a25.complete = true := by decide +kernel

/-- Artículo 26 (`BOE-A-1997-25336/a26`) [curated Hohfeldian rules] -/
noncomputable def cov_a26 : Coverage := {
  sec := EsLaw.Laws.LGob.«a26»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "", none⟩,
      rules := [
        {
          kind := .procedure,
          who := "La elaboración de anteproyectos de ley, proyectos de real decreto legislativo y normas reglamentarias",
          what := "se ajusta al procedimiento de los apartados 1 a 11",
          quote := "La elaboración de los anteproyectos de ley, de los proyectos de real decreto legislativo y de normas reglamentarias se ajustará al siguiente procedimiento:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "1", some 0⟩,
      rules := [
        {
          kind := .procedure,
          who := "La redacción de la norma",
          what := "va precedida de los estudios y consultas que se estimen convenientes para garantizar el acierto y la legalidad de la norma",
          quote := "1. Su redacción estará precedida de cuantos estudios y consultas se estimen convenientes para garantizar el acierto y la legalidad de la norma."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "2", some 1⟩,
      rules := [
        {
          kind := .duty,
          who := "El departamento competente",
          what := "sustanciar, a través de su portal web y antes de elaborar el texto, una consulta pública que recabe la opinión de los sujetos potencialmente afectados y de las organizaciones más representativas sobre las letras a) a d)",
          quote := "2. Se sustanciará una consulta pública, a través del portal web del departamento competente, con carácter previo a la elaboración del texto, en la que se recabará opinión de los sujetos potencialmente afectados por la futura norma y de las organizaciones más representativas acerca de:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "2/a", some 2⟩,
      rules := [
        {
          kind := .procedure,
          who := "La consulta pública previa",
          what := "versa sobre los problemas que se pretenden solucionar con la nueva norma",
          quote := "a) Los problemas que se pretenden solucionar con la nueva norma."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "2/b", some 3⟩,
      rules := [
        {
          kind := .procedure,
          who := "La consulta pública previa",
          what := "versa sobre la necesidad y oportunidad de su aprobación",
          quote := "b) La necesidad y oportunidad de su aprobación."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "2/c", some 4⟩,
      rules := [
        {
          kind := .procedure,
          who := "La consulta pública previa",
          what := "versa sobre los objetivos de la norma",
          quote := "c) Los objetivos de la norma."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "2/d", some 5⟩,
      rules := [
        {
          kind := .procedure,
          who := "La consulta pública previa",
          what := "versa sobre las posibles soluciones alternativas regulatorias y no regulatorias",
          quote := "d) Las posibles soluciones alternativas regulatorias y no regulatorias."
        },
        {
          kind := .permission,
          who := "El departamento competente",
          what := "prescindir de la consulta pública previa cuando concurra alguna de las circunstancias siguientes (letras a) a f))",
          quote := "Podrá prescindirse del trámite de consulta pública previsto en este apartado cuando concurra cualquiera de las siguientes circunstancias:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "2/a", some 6⟩,
      rules := [
        {
          kind := .exemption,
          who := "El departamento competente",
          what := "puede prescindir de la consulta pública previa",
          cond := ["normas presupuestarias u organizativas de la Administración General del Estado o de organizaciones dependientes o vinculadas"],
          quote := "a) Cuando se trate de normas presupuestarias u organizativas de la Administración General del Estado o de las organizaciones dependientes o vinculadas a éstas."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "2/b", some 7⟩,
      rules := [
        {
          kind := .exemption,
          who := "El departamento competente",
          what := "puede prescindir de la consulta pública previa",
          cond := ["razones graves de interés público que lo justifiquen"],
          quote := "b) Cuando concurran razones graves de interés público que lo justifiquen."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "2/c", some 8⟩,
      rules := [
        {
          kind := .exemption,
          who := "El departamento competente",
          what := "puede prescindir de la consulta pública previa",
          cond := ["la propuesta no tiene un impacto significativo en la actividad económica"],
          quote := "c) Cuando la propuesta normativa no tenga un impacto significativo en la actividad económica."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "2/d", some 9⟩,
      rules := [
        {
          kind := .exemption,
          who := "El departamento competente",
          what := "puede prescindir de la consulta pública previa",
          cond := ["la propuesta no impone obligaciones relevantes a los destinatarios"],
          quote := "d) Cuando la propuesta no imponga obligaciones relevantes a los destinatarios."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "2/e", some 10⟩,
      rules := [
        {
          kind := .exemption,
          who := "El departamento competente",
          what := "puede prescindir de la consulta pública previa",
          cond := ["la propuesta regula aspectos parciales de una materia"],
          quote := "e) Cuando la propuesta regule aspectos parciales de una materia."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "2/f", some 11⟩,
      rules := [
        {
          kind := .exemption,
          who := "El departamento competente",
          what := "puede prescindir de la consulta pública previa",
          cond := ["se acuerda la tramitación urgente en los términos del artículo 27.2"],
          refs := [⟨EsLaw.Laws.LGob.«a27», "2", some 3⟩],
          quote := "f) Cuando se acuerde la tramitación urgente de iniciativas normativas, en los términos previstos en el artículo 27.2."
        },
        {
          kind := .duty,
          who := "El departamento competente",
          what := "justificar en la Memoria del Análisis de Impacto Normativo, de forma motivada, las razones para prescindir de la consulta pública",
          quote := "La concurrencia de alguna o varias de estas razones, debidamente motivadas, se justificarán en la Memoria del Análisis de Impacto Normativo."
        },
        {
          kind := .duty,
          who := "El departamento competente",
          what := "realizar la consulta pública de forma que todos los potenciales destinatarios puedan opinar, con un tiempo suficiente",
          when := "no inferior a quince días naturales",
          quote := "La consulta pública deberá realizarse de tal forma que todos los potenciales destinatarios de la norma tengan la posibilidad de emitir su opinión, para lo cual deberá proporcionarse un tiempo suficiente, que en ningún caso será inferior a quince días naturales."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "3", some 12⟩,
      rules := [
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "elaborar con carácter preceptivo una Memoria del Análisis de Impacto Normativo con los apartados a) a h)",
          quote := "3. El centro directivo competente elaborará con carácter preceptivo una Memoria del Análisis de Impacto Normativo, que deberá contener los siguientes apartados:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "3/a", some 13⟩,
      rules := [
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "incluir en la Memoria la oportunidad de la propuesta y las alternativas estudiadas, justificando la necesidad de la norma frente a no regular",
          quote := "a) Oportunidad de la propuesta y alternativas de regulación estudiadas, lo que deberá incluir una justificación de la necesidad de la nueva norma frente a la alternativa de no aprobar ninguna regulación."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "3/b", some 14⟩,
      rules := [
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "incluir en la Memoria el contenido y análisis jurídico, con el listado pormenorizado de las normas que quedarán derogadas",
          quote := "b) Contenido y análisis jurídico, con referencia al Derecho nacional y de la Unión Europea, que incluirá el listado pormenorizado de las normas que quedarán derogadas como consecuencia de la entrada en vigor de la norma."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "3/c", some 15⟩,
      rules := [
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "incluir en la Memoria el análisis de la adecuación de la norma al orden de distribución de competencias",
          quote := "c) Análisis sobre la adecuación de la norma propuesta al orden de distribución de competencias."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "3/d", some 16⟩,
      rules := [
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "incluir en la Memoria el impacto económico y presupuestario, con el efecto sobre la competencia, la unidad de mercado y la competitividad, y el test Pyme",
          quote := "d) Impacto económico y presupuestario, que evaluará las consecuencias de su aplicación sobre los sectores, colectivos o agentes afectados por la norma, incluido el efecto sobre la competencia, la unidad de mercado y la competitividad y su encaje con la legislación vigente en cada momento sobre estas materias. Este análisis incluirá la realización del test Pyme de acuerdo con la práctica de la Comisión Europea."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "3/e", some 17⟩,
      rules := [
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "identificar en la Memoria las cargas administrativas de la propuesta y cuantificar su coste de cumplimiento, en especial para las pequeñas y medianas empresas",
          quote := "e) Asimismo, se identificarán las cargas administrativas que conlleva la propuesta, se cuantificará el coste de su cumplimiento para la Administración y para los obligados a soportarlas con especial referencia al impacto sobre las pequeñas y medianas empresas."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "3/f", some 18⟩,
      rules := [
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "incluir en la Memoria el impacto por razón de género",
          quote := "f) Impacto por razón de género, que analizará y valorará los resultados que se puedan seguir de la aprobación de la norma desde la perspectiva de la eliminación de desigualdades y de su contribución a la consecución de los objetivos de igualdad de oportunidades y de trato entre mujeres y hombres, a partir de los indicadores de situación de partida, de previsión de resultados y de previsión de impacto."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "3/g", some 19⟩,
      rules := [
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "incluir en la Memoria un resumen de las principales aportaciones recibidas en la consulta pública del apartado 2",
          refs := [⟨EsLaw.Laws.LGob.«a26», "2", some 1⟩],
          quote := "g) Un resumen de las principales aportaciones recibidas en el trámite de consulta pública regulado en el apartado 2."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "3/h", some 20⟩,
      rules := [
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "incluir en la Memoria el impacto por razón de cambio climático, valorado en términos de mitigación y adaptación",
          quote := "h) Impacto por razón de cambio climático, que deberá ser valorado en términos de mitigación y adaptación al mismo."
        },
        {
          kind := .permission,
          who := "El órgano proponente",
          what := "incluir en la Memoria cualquier otro extremo que considere relevante",
          quote := "La Memoria del Análisis de Impacto Normativo incluirá cualquier otro extremo que pudiera ser relevante a criterio del órgano proponente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "4", some 21⟩,
      rules := [
        {
          kind := .duty,
          who := "El titular o titulares de los Departamentos proponentes",
          what := "elevar el anteproyecto de ley o proyecto de real decreto legislativo al Consejo de Ministros, previo sometimiento a la Comisión General de Secretarios de Estado y Subsecretarios",
          cond := ["cumplidos los trámites anteriores"],
          quote := "4. Cuando la disposición normativa sea un anteproyecto de ley o un proyecto de real decreto legislativo, cumplidos los trámites anteriores, el titular o titulares de los Departamentos proponentes lo elevarán, previo sometimiento a la Comisión General de Secretarios de Estado y Subsecretarios, al Consejo de Ministros, a fin de que éste decida sobre los ulteriores trámites y, en particular, sobre las consultas, dictámenes e informes que resulten convenientes, así como sobre los términos de su realización, sin perjuicio de los legalmente preceptivos."
        },
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "decidir los ulteriores trámites, en particular las consultas, dictámenes e informes convenientes y los términos de su realización",
          exc := ["los trámites legalmente preceptivos"],
          quote := "4. Cuando la disposición normativa sea un anteproyecto de ley o un proyecto de real decreto legislativo, cumplidos los trámites anteriores, el titular o titulares de los Departamentos proponentes lo elevarán, previo sometimiento a la Comisión General de Secretarios de Estado y Subsecretarios, al Consejo de Ministros, a fin de que éste decida sobre los ulteriores trámites y, en particular, sobre las consultas, dictámenes e informes que resulten convenientes, así como sobre los términos de su realización, sin perjuicio de los legalmente preceptivos."
        },
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "prescindir de ese trámite y acordar la aprobación del anteproyecto de ley o proyecto de real decreto legislativo y su remisión al Congreso de los Diputados o al Senado",
          cond := ["razones de urgencia", "cumplimentados los trámites de carácter preceptivo"],
          quote := "Cuando razones de urgencia así lo aconsejen, y siempre que se hayan cumplimentado los trámites de carácter preceptivo, el Consejo de Ministros podrá prescindir de este y acordar la aprobación del anteproyecto de ley o proyecto de real decreto legislativo y su remisión, en su caso, al Congreso de los Diputados o al Senado, según corresponda."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "5", some 22⟩,
      rules := [
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "recabar los informes y dictámenes preceptivos y los estudios y consultas convenientes para garantizar el acierto y la legalidad del texto",
          quote := "5. A lo largo del procedimiento de elaboración de la norma, el centro directivo competente recabará, además de los informes y dictámenes que resulten preceptivos, cuantos estudios y consultas se estimen convenientes para garantizar el acierto y la legalidad del texto."
        },
        {
          kind := .duty,
          who := "Los órganos que emiten informes preceptivos",
          what := "emitir el informe en plazo",
          exc := ["que normativamente se establezca otra cosa"],
          when := "diez días, o un mes si se solicita a otra Administración o a un órgano u Organismo dotado de especial independencia o autonomía",
          quote := "Salvo que normativamente se establezca otra cosa, los informes preceptivos se emitirán en un plazo de diez días, o de un mes cuando el informe se solicite a otra Administración o a un órgano u Organismo dotado de especial independencia o autonomía."
        },
        {
          kind := .power,
          who := "El centro directivo competente",
          what := "solicitar motivadamente la emisión urgente de los informes, estudios y consultas",
          when := "no superior a la mitad de los plazos ordinarios",
          quote := "El centro directivo competente podrá solicitar motivadamente la emisión urgente de los informes, estudios y consultas solicitados, debiendo estos ser emitidos en un plazo no superior a la mitad de la duración de los indicados en el párrafo anterior."
        },
        {
          kind := .duty,
          who := "La Secretaría General Técnica del Ministerio o Ministerios proponentes",
          what := "informar los anteproyectos de ley, los proyectos de real decreto legislativo y los proyectos de disposiciones reglamentarias",
          quote := "En todo caso, los anteproyectos de ley, los proyectos de real decreto legislativo y los proyectos de disposiciones reglamentarias, deberán ser informados por la Secretaría General Técnica del Ministerio o Ministerios proponentes."
        },
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "recabar la aprobación previa del Ministerio de Hacienda y Función Pública",
          cond := ["la propuesta afecta a la organización administrativa de la Administración General del Estado, a su régimen de personal, a los procedimientos o a la inspección de los servicios"],
          when := "tras los demás informes (salvo el dictamen del Consejo de Estado) y antes de someterla al órgano competente para promulgarla",
          quote := "Asimismo, cuando la propuesta normativa afectara a la organización administrativa de la Administración General del Estado, a su régimen de personal, a los procedimientos y a la inspección de los servicios, será necesario recabar la aprobación previa del Ministerio de Hacienda y Función Pública una vez emitidos el resto de informes que conformen el expediente, a excepción en su caso del dictamen del Consejo de Estado, y antes de ser sometida al órgano competente para promulgarla."
        },
        {
          kind := .effect,
          who := "La aprobación previa del Ministerio de Hacienda y Función Pública",
          what := "se entiende concedida si no se formula ninguna objeción",
          when := "15 días desde la recepción de la solicitud y de los textos definitivos",
          quote := "Si transcurridos 15 días desde la recepción de la solicitud y de los textos definitivos de la propuesta no se hubiera formulado ninguna objeción, se entenderá concedida la aprobación."
        },
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "recabar informe previo del Ministerio de Política Territorial",
          cond := ["la norma pudiera afectar a la distribución de las competencias entre el Estado y las Comunidades Autónomas"],
          quote := "Será además necesario informe previo del Ministerio de Política Territorial cuando la norma pudiera afectar a la distribución de las competencias entre el Estado y las Comunidades Autónomas."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "6", some 23⟩,
      rules := [
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "publicar el texto en el portal web para dar audiencia a los ciudadanos afectados y obtener aportaciones adicionales",
          cond := ["la norma afecta a los derechos e intereses legítimos de las personas"],
          quote := "6. Sin perjuicio de la consulta previa a la redacción del texto de la iniciativa, cuando la norma afecte a los derechos e intereses legítimos de las personas, el centro directivo competente publicará el texto en el portal web correspondiente, con el objeto de dar audiencia a los ciudadanos afectados y obtener cuantas aportaciones adicionales puedan hacerse por otras personas o entidades."
        },
        {
          kind := .permission,
          who := "El centro directivo competente",
          what := "recabar directamente la opinión de las organizaciones o asociaciones reconocidas por ley que agrupen o representen a las personas afectadas",
          quote := "Asimismo, podrá recabarse directamente la opinión de las organizaciones o asociaciones reconocidas por ley que agrupen o representen a las personas cuyos derechos o intereses legítimos se vieren afectados por la norma y cuyos fines guarden relación directa con su objeto."
        },
        {
          kind := .procedure,
          who := "La audiencia e información públicas",
          what := "tiene un plazo mínimo, reducible por razones debidamente motivadas o en tramitación urgente (art. 27.2)",
          when := "mínimo 15 días hábiles; reducible hasta un mínimo de siete días hábiles",
          refs := [⟨EsLaw.Laws.LGob.«a27», "2", some 3⟩],
          quote := "El plazo mínimo de esta audiencia e información públicas será de 15 días hábiles, y podrá ser reducido hasta un mínimo de siete días hábiles cuando razones debidamente motivadas así lo justifiquen; así como cuando se aplique la tramitación urgente de iniciativas normativas, tal y como se establece en el artículo 27.2."
        },
        {
          kind := .duty,
          who := "El centro directivo competente",
          what := "dejar constancia en la Memoria de la reducción del plazo de audiencia",
          quote := "De ello deberá dejarse constancia en la Memoria del Análisis de Impacto Normativo."
        },
        {
          kind := .exemption,
          who := "El centro directivo competente",
          what := "puede omitir la audiencia e información pública",
          cond := ["graves razones de interés público, justificadas en la Memoria"],
          quote := "El trámite de audiencia e información pública sólo podrá omitirse cuando existan graves razones de interés público, que deberán justificarse en la Memoria del Análisis de Impacto Normativo."
        },
        {
          kind := .exemption,
          who := "Las disposiciones presupuestarias o que regulen los órganos, cargos y autoridades del Gobierno o de organizaciones dependientes o vinculadas",
          what := "no se someten al trámite de audiencia e información pública",
          quote := "Asimismo, no será de aplicación a las disposiciones presupuestarias o que regulen los órganos, cargos y autoridades del Gobierno o de las organizaciones dependientes o vinculadas a éstas."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "7", some 24⟩,
      rules := [
        {
          kind := .duty,
          who := "El órgano proponente (sujeto no expreso en el texto)",
          what := "recabar el dictamen del Consejo de Estado u órgano consultivo equivalente",
          cond := ["cuando fuera preceptivo o se considere conveniente"],
          quote := "7. Se recabará el dictamen del Consejo de Estado u órgano consultivo equivalente cuando fuera preceptivo o se considere conveniente."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "8", some 25⟩,
      rules := [
        {
          kind := .procedure,
          who := "La propuesta normativa",
          what := "se somete a la Comisión General de Secretarios de Estado y Subsecretarios y se eleva al Consejo de Ministros; los proyectos de ley se remiten al Congreso o al Senado con Exposición de Motivos y la documentación del procedimiento",
          cond := ["cumplidos los trámites anteriores"],
          quote := "8. Cumplidos los trámites anteriores, la propuesta se someterá a la Comisión General de Secretarios de Estado y Subsecretarios y se elevará al Consejo de Ministros para su aprobación y, en caso de proyectos de ley, su remisión al Congreso de los Diputados o, en su caso, al Senado, acompañándolo de una Exposición de Motivos y de la documentación propia del procedimiento de elaboración a que se refieren las letras b) y d) del artículo 7 de la Ley 19/2013, de 9 de diciembre, de transparencia, acceso a la información pública y buen gobierno y su normativa de desarrollo."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "9", some 26⟩,
      rules := [
        {
          kind := .duty,
          who := "El Ministerio de la Presidencia",
          what := "analizar los aspectos de las letras a) a g) para asegurar la coordinación y la calidad de la actividad normativa del Gobierno",
          quote := "9. El Ministerio de la Presidencia, con el objeto de asegurar la coordinación y la calidad de la actividad normativa del Gobierno analizará los siguientes aspectos:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "9/a", some 27⟩,
      rules := [
        {
          kind := .duty,
          who := "El Ministerio de la Presidencia",
          what := "analizar la calidad técnica y el rango de la propuesta normativa",
          quote := "a) La calidad técnica y el rango de la propuesta normativa."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "9/b", some 28⟩,
      rules := [
        {
          kind := .duty,
          who := "El Ministerio de la Presidencia",
          what := "analizar la congruencia de la iniciativa con el ordenamiento nacional y de la Unión Europea, con otras en elaboración o previstas en el Plan Anual Normativo y con las que se tramitan en las Cortes Generales",
          quote := "b) La congruencia de la iniciativa con el resto del ordenamiento jurídico, nacional y de la Unión Europea, con otras que se estén elaborando en los distintos Ministerios o que vayan a hacerlo de acuerdo con el Plan Anual Normativo, así como con las que se estén tramitando en las Cortes Generales."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "9/c", some 29⟩,
      rules := [
        {
          kind := .duty,
          who := "El Ministerio de la Presidencia",
          what := "analizar la necesidad de incluir la derogación expresa de otras normas y de refundir en la nueva otras del mismo ámbito",
          quote := "c) La necesidad de incluir la derogación expresa de otras normas, así como de refundir en la nueva otras existentes en el mismo ámbito."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "9/d", some 30⟩,
      rules := [
        {
          kind := .duty,
          who := "El Ministerio de la Presidencia",
          what := "analizar el contenido preceptivo de la Memoria y, en particular, la inclusión de una evaluación posterior cuando sea preceptiva",
          quote := "d) El contenido preceptivo de la Memoria del Análisis de Impacto Normativo y, en particular, la inclusión de una sistemática de evaluación posterior de la aplicación de la norma cuando fuere preceptivo."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "9/e", some 31⟩,
      rules := [
        {
          kind := .duty,
          who := "El Ministerio de la Presidencia",
          what := "analizar el cumplimiento de los principios y reglas de este Título",
          quote := "e) El cumplimiento de los principios y reglas establecidos en este Título."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "9/f", some 32⟩,
      rules := [
        {
          kind := .duty,
          who := "El Ministerio de la Presidencia",
          what := "analizar la congruencia con los proyectos de reducción de cargas administrativas o buena regulación aprobados para la Administración General del Estado",
          quote := "f) El cumplimiento o congruencia de la iniciativa con los proyectos de reducción de cargas administrativas o buena regulación que se hayan aprobado en disposiciones o acuerdos de carácter general para la Administración General del Estado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "9/g", some 33⟩,
      rules := [
        {
          kind := .duty,
          who := "El Ministerio de la Presidencia",
          what := "analizar la posible extralimitación de la iniciativa respecto de la norma comunitaria que se trasponga",
          quote := "g) La posible extralimitación de la iniciativa normativa respecto del contenido de la norma comunitaria que se trasponga al derecho interno."
        },
        {
          kind := .competence,
          who := "Reglamento (el texto no precisa el órgano)",
          what := "determinar la composición del órgano encargado de esta función y su modo de intervención en el procedimiento",
          quote := "Reglamentariamente se determinará la composición del órgano encargado de la realización de esta función así como su modo de intervención en el procedimiento."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "10", some 34⟩,
      rules := [
        {
          kind := .duty,
          who := "El órgano proponente (sujeto no expreso en el texto)",
          what := "conservar en el expediente administrativo, en formato electrónico, la Memoria, los informes y dictámenes, los estudios y consultas y demás actuaciones",
          quote := "10. Se conservarán en el correspondiente expediente administrativo, en formato electrónico, la Memoria del Análisis de Impacto Normativo, los informes y dictámenes recabados para su tramitación, así como todos los estudios y consultas emitidas y demás actuaciones practicadas."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a26», "11", some 35⟩,
      rules := [
        {
          kind := .exemption,
          who := "Los decretos-leyes",
          what := "no se tramitan conforme a los artículos 26 y 27",
          exc := ["la memoria del apartado 3, con carácter abreviado", "lo establecido en los números 1, 8, 9 y 10"],
          refs := [⟨EsLaw.Laws.LGob.«a26», "3", some 12⟩, ⟨EsLaw.Laws.LGob.«a26», "1", some 0⟩, ⟨EsLaw.Laws.LGob.«a26», "8", some 25⟩, ⟨EsLaw.Laws.LGob.«a26», "9", some 26⟩, ⟨EsLaw.Laws.LGob.«a26», "10", some 34⟩, ⟨EsLaw.Laws.LGob.«a27», "", none⟩],
          quote := "11. Lo dispuesto en este artículo y en el siguiente no será de aplicación para la tramitación y aprobación de decretos-leyes, a excepción de la elaboración de la memoria prevista en el apartado 3, con carácter abreviado, y lo establecido en los números 1, 8, 9 y 10."
        }
      ]
    }
  ],
  worded := [none, some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9, some 10, some 11, some 12, some 13, some 14, some 15, some 16, some 17, some 18, some 19, some 20, some 21, some 22, some 23, some 24, some 25, some 26, some 27, some 28, some 29, some 30, some 31, some 32, some 33, some 34, some 35]
}
theorem cov_a26_ok : cov_a26.ok = true := by decide +kernel
theorem cov_a26_complete : cov_a26.complete = true := by decide +kernel

/-- Artículo 27 (`BOE-A-1997-25336/a27`) [curated Hohfeldian rules] -/
noncomputable def cov_a27 : Coverage := {
  sec := EsLaw.Laws.LGob.«a27»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a27», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "acordar la tramitación urgente del procedimiento de elaboración y aprobación de anteproyectos de ley, reales decretos legislativos y reales decretos",
          cond := ["a propuesta del titular del departamento al que corresponda la iniciativa normativa", "concurre alguno de los casos de las letras a) o b)"],
          quote := "1. El Consejo de Ministros, a propuesta del titular del departamento al que corresponda la iniciativa normativa, podrá acordar la tramitación urgente del procedimiento de elaboración y aprobación de anteproyectos de ley, reales decretos legislativos y de reales decretos, en alguno de los siguientes casos:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a27», "1/a", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "acordar la tramitación urgente",
          cond := ["es necesario para que la norma entre en vigor en el plazo de transposición de directivas comunitarias o el establecido en otras normas de Derecho de la Unión Europea"],
          quote := "a) Cuando fuere necesario para que la norma entre en vigor en el plazo exigido para la transposición de directivas comunitarias o el establecido en otras leyes o normas de Derecho de la Unión Europea."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a27», "1/b", some 2⟩,
      rules := [
        {
          kind := .power,
          who := "El Consejo de Ministros",
          what := "acordar la tramitación urgente",
          cond := ["concurren circunstancias extraordinarias que, no habiendo podido preverse con anterioridad, exigen la aprobación urgente de la norma"],
          quote := "b) Cuando concurran otras circunstancias extraordinarias que, no habiendo podido preverse con anterioridad, exijan la aprobación urgente de la norma."
        },
        {
          kind := .duty,
          who := "El órgano proponente (sujeto no expreso en el texto)",
          what := "mencionar en la Memoria el acuerdo de tramitación urgente y las circunstancias que lo fundamentan",
          quote := "La Memoria del Análisis de Impacto Normativo que acompañe al proyecto mencionará la existencia del acuerdo de tramitación urgente, así como las circunstancias que le sirven de fundamento."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a27», "2", some 3⟩,
      rules := [
        {
          kind := .effect,
          who := "La tramitación por vía de urgencia",
          what := "produce los efectos de las letras a) a c)",
          quote := "2. La tramitación por vía de urgencia implicará que:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a27», "2/a", some 4⟩,
      rules := [
        {
          kind := .effect,
          who := "Los plazos de los trámites del procedimiento de elaboración",
          what := "se reducen a la mitad de su duración",
          quote := "a) Los plazos previstos para la realización de los trámites del procedimiento de elaboración, establecidos en ésta o en otra norma, se reducirán a la mitad de su duración."
        },
        {
          kind := .procedure,
          who := "El órgano competente o, en su caso, el Consejo de Ministros",
          what := "adoptar el acuerdo necesario para requerir el dictamen de un órgano consultivo en el plazo reducido",
          cond := ["la normativa del órgano consultivo exige un acuerdo para requerirlo en ese plazo"],
          quote := "Si, en aplicación de la normativa reguladora de los órganos consultivos que hubieran de emitir dictamen, fuera necesario un acuerdo para requerirlo en dicho plazo, se adoptará por el órgano competente; y si fuera el Consejo de Ministros, se recogerá en el acuerdo previsto en el apartado 1 de este artículo."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a27», "2/b", some 5⟩,
      rules := [
        {
          kind := .exemption,
          who := "El departamento proponente",
          what := "no precisa el trámite de consulta pública del artículo 26.2",
          exc := ["los trámites de audiencia o información pública del artículo 26.6"],
          when := "siete días (audiencia o información pública)",
          refs := [⟨EsLaw.Laws.LGob.«a26», "2", some 1⟩, ⟨EsLaw.Laws.LGob.«a26», "6", some 23⟩],
          quote := "b) No será preciso el trámite de consulta pública previsto en el artículo 26.2, sin perjuicio de la realización de los trámites de audiencia pública o de información pública sobre el texto a los que se refiere el artículo 26.6, cuyo plazo de realización será de siete días."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a27», "2/c", some 6⟩,
      rules := [
        {
          kind := .effect,
          who := "La falta de emisión en plazo de un dictamen o informe preceptivo",
          what := "no impide la continuación del procedimiento",
          exc := ["su eventual incorporación y consideración cuando se reciba"],
          quote := "c) La falta de emisión de un dictamen o informe preceptivo en plazo no impedirá la continuación del procedimiento, sin perjuicio de su eventual incorporación y consideración cuando se reciba."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6]
}
theorem cov_a27_ok : cov_a27.ok = true := by decide +kernel
theorem cov_a27_complete : cov_a27.complete = true := by decide +kernel

/-- Artículo 28 (`BOE-A-1997-25336/a28`) [curated Hohfeldian rules] -/
noncomputable def cov_a28 : Coverage := {
  sec := EsLaw.Laws.LGob.«a28»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a28», "1", some 0⟩,
      rules := [
        {
          kind := .duty,
          who := "El Consejo de Ministros",
          what := "aprobar un informe anual sobre el grado de cumplimiento del Plan Anual Normativo del año anterior, las iniciativas no incluidas en el Plan y las evaluaciones plurianuales con efectos en el año evaluado",
          cond := ["a propuesta del Ministerio de la Presidencia"],
          when := "antes del 30 de abril de cada año",
          quote := "1. El Consejo de Ministros, a propuesta del Ministerio de la Presidencia, aprobará, antes del 30 de abril de cada año, un informe anual en el que se refleje el grado de cumplimiento del Plan Anual Normativo del año anterior, las iniciativas adoptadas que no estaban inicialmente incluidas en el citado Plan, así como las incluidas en anteriores informes de evaluación con objetivos plurianuales que hayan producido al menos parte de sus efectos en el año que se evalúa."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a28», "2", some 1⟩,
      rules := [
        {
          kind := .duty,
          who := "El Consejo de Ministros",
          what := "incluir en el informe anual las conclusiones del análisis de la aplicación de las normas del artículo 25.2 que debían evaluarse en el ejercicio anterior",
          refs := [⟨EsLaw.Laws.LGob.«a25», "2", some 1⟩],
          quote := "2. En el informe se incluirán las conclusiones del análisis de la aplicación de las normas a que se refiere el artículo 25.2, que, de acuerdo con lo previsto en su respectiva Memoria, hayan tenido que ser evaluadas en el ejercicio anterior. La evaluación se realizará en los términos y plazos previstos en la Memoria del Análisis de Impacto Normativo y deberá comprender, en todo caso:"
        },
        {
          kind := .procedure,
          who := "La evaluación de la aplicación de las normas",
          what := "se realiza en los términos y plazos de la Memoria y comprende en todo caso las letras a) a c)",
          quote := "2. En el informe se incluirán las conclusiones del análisis de la aplicación de las normas a que se refiere el artículo 25.2, que, de acuerdo con lo previsto en su respectiva Memoria, hayan tenido que ser evaluadas en el ejercicio anterior. La evaluación se realizará en los términos y plazos previstos en la Memoria del Análisis de Impacto Normativo y deberá comprender, en todo caso:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a28», "2/a", some 2⟩,
      rules := [
        {
          kind := .definition,
          who := "La eficacia de la norma",
          what := "la medida en que ha conseguido los fines pretendidos con su aprobación",
          quote := "a) La eficacia de la norma, entendiendo por tal la medida en que ha conseguido los fines pretendidos con su aprobación."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a28», "2/b", some 3⟩,
      rules := [
        {
          kind := .definition,
          who := "La eficiencia de la norma",
          what := "se evalúa identificando las cargas administrativas que podrían no haber sido necesarias",
          quote := "b) La eficiencia de la norma, identificando las cargas administrativas que podrían no haber sido necesarias."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a28», "2/c", some 4⟩,
      rules := [
        {
          kind := .procedure,
          who := "La evaluación de la aplicación de las normas",
          what := "comprende la sostenibilidad de la disposición",
          quote := "c) La sostenibilidad de la disposición."
        },
        {
          kind := .permission,
          who := "El Consejo de Ministros (en el informe anual)",
          what := "incluir recomendaciones específicas de modificación y, en su caso, derogación de las normas evaluadas",
          cond := ["cuando así lo aconseje el resultado del análisis"],
          quote := "El informe podrá contener recomendaciones específicas de modificación y, en su caso, derogación de las normas evaluadas, cuando así lo aconsejase el resultado del análisis."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a28_ok : cov_a28.ok = true := by decide +kernel
theorem cov_a28_complete : cov_a28.complete = true := by decide +kernel

/-- Artículo 29 (`BOE-A-1997-25336/a29`) [curated Hohfeldian rules] -/
noncomputable def cov_a29 : Coverage := {
  sec := EsLaw.Laws.LGob.«a29»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«a29», "1", some 0⟩,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno",
          what := "está sujeto a la Constitución y al resto del ordenamiento jurídico en toda su actuación",
          quote := "1. El Gobierno está sujeto a la Constitución y al resto del ordenamiento jurídico en toda su actuación."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a29», "2", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "Las Cortes Generales",
          what := "controlar políticamente todos los actos y omisiones del Gobierno",
          quote := "2. Todos los actos y omisiones del Gobierno están sometidos al control político de las Cortes Generales."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a29», "3", some 2⟩,
      rules := [
        {
          kind := .competence,
          who := "La jurisdicción contencioso-administrativa",
          what := "conocer de la impugnación de los actos, la inactividad y las vías de hecho del Gobierno y de los órganos y autoridades regulados en esta Ley",
          cond := ["de conformidad con su Ley reguladora"],
          quote := "3. Los actos, la inactividad y las actuaciones materiales que constituyan una vía de hecho del Gobierno y de los órganos y autoridades regulados en la presente Ley son impugnables ante la jurisdicción contencioso-administrativa, de conformidad con lo dispuesto en su Ley reguladora."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«a29», "4", some 3⟩,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Constitucional",
          what := "conocer de la impugnación de la actuación del Gobierno",
          cond := ["en los términos de su Ley Orgánica"],
          quote := "4. La actuación del Gobierno es impugnable ante el Tribunal Constitucional en los términos de la Ley Orgánica reguladora del mismo."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a29_ok : cov_a29.ok = true := by decide +kernel
theorem cov_a29_complete : cov_a29.complete = true := by decide +kernel

/-- Disposición adicional primera (`BOE-A-1997-25336/da1`) [curated Hohfeldian rules] -/
noncomputable def cov_da1 : Coverage := {
  sec := EsLaw.Laws.LGob.«da1»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«da1», "", none⟩,
      rules := [
        {
          kind := .right,
          who := "Quienes hubieran sido Presidentes del Gobierno",
          what := "utilizar el título de Presidente del Gobierno",
          quote := "Quienes hubieran sido Presidentes del Gobierno tienen derecho a utilizar dicho título y gozarán de todos aquellos derechos, honores y precedencias que legal o reglamentariamente se determinen."
        },
        {
          kind := .right,
          who := "Quienes hubieran sido Presidentes del Gobierno",
          what := "gozar de los derechos, honores y precedencias que legal o reglamentariamente se determinen",
          quote := "Quienes hubieran sido Presidentes del Gobierno tienen derecho a utilizar dicho título y gozarán de todos aquellos derechos, honores y precedencias que legal o reglamentariamente se determinen."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_da1_ok : cov_da1.ok = true := by decide +kernel
theorem cov_da1_complete : cov_da1.complete = true := by decide +kernel

/-- Disposición adicional segunda (`BOE-A-1997-25336/da2`) [curated Hohfeldian rules] -/
noncomputable def cov_da2 : Coverage := {
  sec := EsLaw.Laws.LGob.«da2»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«da2», "", none⟩,
      rules := [
        {
          kind := .definition,
          who := "El Consejo de Estado",
          what := "es el supremo órgano consultivo del Gobierno",
          quote := "El Consejo de Estado, supremo órgano consultivo del Gobierno, se ajustará en su organización, funcionamiento y régimen interior, a lo dispuesto en su Ley Orgánica y en su Reglamento, en garantía de la autonomía que le corresponde."
        },
        {
          kind := .duty,
          who := "El Consejo de Estado",
          what := "ajustarse en su organización, funcionamiento y régimen interior a su Ley Orgánica y a su Reglamento, en garantía de su autonomía",
          quote := "El Consejo de Estado, supremo órgano consultivo del Gobierno, se ajustará en su organización, funcionamiento y régimen interior, a lo dispuesto en su Ley Orgánica y en su Reglamento, en garantía de la autonomía que le corresponde."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_da2_ok : cov_da2.ok = true := by decide +kernel
theorem cov_da2_complete : cov_da2.complete = true := by decide +kernel

/-- Disposición adicional tercera (`BOE-A-1997-25336/da3`) [curated Hohfeldian rules] -/
noncomputable def cov_da3 : Coverage := {
  sec := EsLaw.Laws.LGob.«da3»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«da3», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Presidente del Gobierno",
          what := "decidir motivadamente que el Consejo de Ministros y las Comisiones Delegadas celebren sesiones, adopten acuerdos y aprueben actas a distancia por medios electrónicos",
          cond := ["situaciones excepcionales en que la naturaleza de la crisis lo exija", "los miembros participantes se encuentran en territorio español", "queda acreditada su identidad"],
          quote := "1. En situaciones excepcionales, y cuando la naturaleza de la crisis lo exija, el Presidente del Gobierno podrá decidir motivadamente que el Consejo de Ministros y las Comisiones Delegadas del Gobierno puedan celebrar sesiones, adoptar acuerdos y aprobar actas a distancia por medios electrónicos, siempre que los miembros participantes se encuentren en territorio español y quede acreditada su identidad."
        },
        {
          kind := .duty,
          who := "El Consejo de Ministros y las Comisiones Delegadas del Gobierno (en sesión a distancia)",
          what := "asegurar la comunicación en tiempo real y disponer los medios para garantizar el carácter secreto o reservado de las deliberaciones",
          quote := "Asimismo, se deberá asegurar la comunicación entre ellos en tiempo real durante la sesión, disponiéndose los medios necesarios para garantizar el carácter secreto o reservado de sus deliberaciones."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«da3», "2", some 1⟩,
      rules := [
        {
          kind := .definition,
          who := "Medios electrónicos válidos (a efectos de esta disposición)",
          what := "las audioconferencias y videoconferencias",
          quote := "2. A estos efectos, se consideran medios electrónicos válidos las audioconferencias y videoconferencias."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_da3_ok : cov_da3.ok = true := by decide +kernel
theorem cov_da3_complete : cov_da3.complete = true := by decide +kernel

/-- Disposición transitoria única (`BOE-A-1997-25336/dt`) [curated Hohfeldian rules] -/
noncomputable def cov_dt : Coverage := {
  sec := EsLaw.Laws.LGob.«dt»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«dt», "", none⟩,
      rules := [
        {
          kind := .exemption,
          who := "Los procedimientos de elaboración de normas con rango de ley y reglamentos ya iniciados a la entrada en vigor de la Ley Orgánica de medidas en materia de eficiencia del Servicio Público de Justicia",
          what := "no necesitan consulta pública",
          cond := ["concurre alguna de las circunstancias del artículo 26.2"],
          refs := [⟨EsLaw.Laws.LGob.«a26», "2", some 1⟩],
          quote := "No será necesaria la consulta pública en aquellos procedimientos de elaboración de normas con rango de ley y reglamentos ya iniciados a la entrada en vigor de la Ley Orgánica de medidas en materia de eficiencia del Servicio Público de Justicia, en los que concurra cualquiera de las circunstancias previstas en el artículo 26.2 de esta ley."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_dt_ok : cov_dt.ok = true := by decide +kernel
theorem cov_dt_complete : cov_dt.complete = true := by decide +kernel

/-- Disposición derogatoria única (`BOE-A-1997-25336/dd`) [curated Hohfeldian rules] -/
noncomputable def cov_dd : Coverage := {
  sec := EsLaw.Laws.LGob.«dd»,
  items := [
    {
      loc := ⟨EsLaw.Laws.LGob.«dd», "1", some 0⟩,
      rules := [
        {
          kind := .effect,
          who := "Las disposiciones de igual o inferior rango que se opongan a esta Ley",
          what := "quedan derogadas, en concreto las de las letras a) a e)",
          quote := "1. Quedan derogadas cuantas disposiciones de igual o inferior rango se opongan a lo dispuesto en la presente Ley y, en concreto:"
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«dd», "1/a", some 1⟩,
      rules := [
        {
          kind := .effect,
          who := "Los artículos aún vigentes de la Ley de Régimen Jurídico de la Administración del Estado (texto refundido de 26 de julio de 1957)",
          what := "quedan derogados",
          quote := "a) Los artículos que conforme a la disposición derogatoria 2.a) de la Ley de Organización y Funcionamiento de la Administración General del Estado continuaban vigentes de la Ley de Régimen Jurídico de la Administración del Estado, texto refundido aprobado por Decreto de 26 de julio de 1957."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«dd», "1/b", some 2⟩,
      rules := [
        {
          kind := .effect,
          who := "Los artículos aún vigentes de la Ley 10/1983, de Organización de la Administración Central del Estado",
          what := "quedan derogados",
          quote := "b) Los artículos que conforme a la disposición derogatoria 2.b) de la Ley de Organización y Funcionamiento de la Administración General del Estado continuaban vigentes de la Ley 10/1983, de 16 de agosto, de Organización de la Administración Central del Estado."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«dd», "1/c", some 3⟩,
      rules := [
        {
          kind := .effect,
          who := "Los artículos 48 a 53 de la Ley de Conflictos Jurisdiccionales de 17 de julio de 1948",
          what := "quedan derogados",
          quote := "c) Los artículos 48 a 53 de la Ley de Conflictos Jurisdiccionales, de 17 de julio de 1948."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«dd», "1/d", some 4⟩,
      rules := [
        {
          kind := .effect,
          who := "Los artículos 129 a 132 de la Ley de Procedimiento Administrativo de 17 de julio de 1958",
          what := "quedan derogados",
          quote := "d) Los artículos 129 a 132 de la Ley de Procedimiento Administrativo, de 17 de julio de 1958."
        }
      ]
    },
    {
      loc := ⟨EsLaw.Laws.LGob.«dd», "1/e", some 5⟩,
      rules := [
        {
          kind := .effect,
          who := "Las menciones a los Directores de los Gabinetes de los Secretarios de Estado del artículo 1.g) de la Ley 12/1995",
          what := "se suprimen",
          quote := "e) Se suprimen las menciones a los Directores de los Gabinetes de los Secretarios de Estado contenidas en el artículo 1.g) de la Ley 12/1995, de 11 de mayo, de Incompatibilidades de los miembros del Gobierno de la Nación y de los altos cargos de la Administración General del Estado."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_dd_ok : cov_dd.ok = true := by decide +kernel
theorem cov_dd_complete : cov_dd.complete = true := by decide +kernel

noncomputable def coverages_0 : List Coverage := [cov_a1, cov_a2, cov_a3, cov_a4, cov_a5, cov_a6, cov_a7, cov_a8, cov_a9, cov_a10, cov_a11, cov_a12, cov_a13, cov_a14, cov_a15, cov_a16, cov_a17, cov_a18, cov_a19, cov_a20, cov_a21, cov_a22, cov_a23, cov_a24, cov_a25, cov_a26, cov_a27, cov_a28, cov_a29, cov_da1]
theorem coverages_0_ok : coverages_0.all Coverage.ok = true := by
  simp only [coverages_0, List.all_cons, List.all_nil, Bool.and_true, cov_a1_ok, cov_a2_ok, cov_a3_ok, cov_a4_ok, cov_a5_ok, cov_a6_ok, cov_a7_ok, cov_a8_ok, cov_a9_ok, cov_a10_ok, cov_a11_ok, cov_a12_ok, cov_a13_ok, cov_a14_ok, cov_a15_ok, cov_a16_ok, cov_a17_ok, cov_a18_ok, cov_a19_ok, cov_a20_ok, cov_a21_ok, cov_a22_ok, cov_a23_ok, cov_a24_ok, cov_a25_ok, cov_a26_ok, cov_a27_ok, cov_a28_ok, cov_a29_ok, cov_da1_ok]
theorem coverages_0_complete : coverages_0.all Coverage.complete = true := by
  simp only [coverages_0, List.all_cons, List.all_nil, Bool.and_true, cov_a1_complete, cov_a2_complete, cov_a3_complete, cov_a4_complete, cov_a5_complete, cov_a6_complete, cov_a7_complete, cov_a8_complete, cov_a9_complete, cov_a10_complete, cov_a11_complete, cov_a12_complete, cov_a13_complete, cov_a14_complete, cov_a15_complete, cov_a16_complete, cov_a17_complete, cov_a18_complete, cov_a19_complete, cov_a20_complete, cov_a21_complete, cov_a22_complete, cov_a23_complete, cov_a24_complete, cov_a25_complete, cov_a26_complete, cov_a27_complete, cov_a28_complete, cov_a29_complete, cov_da1_complete]

noncomputable def coverages_1 : List Coverage := [cov_da2, cov_da3, cov_dt, cov_dd]
theorem coverages_1_ok : coverages_1.all Coverage.ok = true := by
  simp only [coverages_1, List.all_cons, List.all_nil, Bool.and_true, cov_da2_ok, cov_da3_ok, cov_dt_ok, cov_dd_ok]
theorem coverages_1_complete : coverages_1.all Coverage.complete = true := by
  simp only [coverages_1, List.all_cons, List.all_nil, Bool.and_true, cov_da2_complete, cov_da3_complete, cov_dt_complete, cov_dd_complete]

/-- Complete typed rule coverage for all 34 preceptos of the Ley 50/1997, de 27 de noviembre, del Gobierno. -/
noncomputable def allCoverages : List Coverage := coverages_0 ++ coverages_1

theorem allCoverages_count : allCoverages.length = 34 := by decide +kernel

theorem allCoverages_ok : allCoverages.all Coverage.ok = true := by
  simp only [allCoverages, List.all_append, Bool.and_true, coverages_0_ok, coverages_1_ok]

theorem allCoverages_complete : allCoverages.all Coverage.complete = true := by
  simp only [allCoverages, List.all_append, Bool.and_true, coverages_0_complete, coverages_1_complete]

/-- Items are exactly each provision's own text plus every official subdivision, in order. -/
theorem allCoverages_spans : allCoverages.all Coverage.spans = true := by decide +kernel

/-- Read items carry rules; unread items carry none. -/
theorem allCoverages_honest : allCoverages.all Coverage.honest = true := by decide +kernel

/-- Items whose rules a person wrote, items the keyword classifier wrote, and unread items. -/
theorem allCoverages_basis : Coverage.countItems allCoverages .curated = 210 ∧
    Coverage.countItems allCoverages .auto = 0 ∧
    Coverage.countUnread allCoverages = 0 := by decide +kernel

theorem allCoverages_match_lgob :
    allCoverages.map (fun c => c.sec.id) = EsLaw.Laws.LGob.all.map (fun s => s.id) := by decide +kernel

end EsLaw.Rules.LGob
