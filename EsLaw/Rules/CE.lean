import EsLaw.Kernel.Norm
import EsLaw.Const.CE

/-!
# Constitución Española: Typed Hohfeldian Rules and Kernel-Checked Coverage

Hohfeld-style typed `Norm` rules (`EsLaw.Norm`, `EsLaw.Item`, `EsLaw.Coverage`) for all
184 preceptos of the Constitución Española (`BOE-A-1978-31229`).

- 21 provisions (Arts. 1–10, 14, 15, 24, 31, 49, 53, 133, 166–169) carry hand-curated rules from
  `rules/CE.json` (`basis := .curated`).
- The other 163 provisions carry one rule per paragraph from the keyword classifier in
  `tools/rules_auto.py` (`basis := .auto`). These are heuristic readings: on a held-out random
  sample of 40 the `kind` was right for 30 and the bearer (`who`) for 26. `who` is empty when the
  classifier finds no named actor.
- Every `Norm.quote` is verbatim text of its own subdivision in
  `build/parsed/BOE-A-1978-31229.json`. `tools/rules_check.py` checks this offline; Lean's kernel
  does not (a `Sec` carries no text).
- The kernel checks `Coverage.ok`, `Coverage.complete`, `Coverage.spans`, `Coverage.honest`, and
  the item counts per basis. It does not check that any reading is legally correct.
-/

namespace EsLaw.Rules.CE
open EsLaw
open EsLaw.Const

/-- Artículo 1 (`BOE-A-1978-31229/a1`) [curated Hohfeldian rules] -/
noncomputable def cov_a1 : Coverage := {
  sec := CE.«a1»,
  items := [
    {
      loc := ⟨CE.«a1», "1", some 0⟩,
      rules := [
        {
          kind := .establishment,
          who := "España",
          what := "se constituye en un Estado social y democrático de Derecho",
          scope := "Estado español",
          quote := "1. España se constituye en un Estado social y democrático de Derecho, que propugna como valores superiores de su ordenamiento jurídico la libertad, la justicia, la igualdad y el pluralismo político."
        },
        {
          kind := .purpose,
          who := "ordenamiento jurídico español",
          what := "propugna como valores superiores la libertad, la justicia, la igualdad y el pluralismo político",
          scope := "ordenamiento jurídico",
          quote := "1. España se constituye en un Estado social y democrático de Derecho, que propugna como valores superiores de su ordenamiento jurídico la libertad, la justicia, la igualdad y el pluralismo político."
        }
      ]
    },
    {
      loc := ⟨CE.«a1», "2", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "pueblo español",
          what := "ostenta la soberanía nacional, de la que emanan los poderes del Estado",
          scope := "Estado español",
          quote := "2. La soberanía nacional reside en el pueblo español, del que emanan los poderes del Estado."
        }
      ]
    },
    {
      loc := ⟨CE.«a1», "3", some 2⟩,
      rules := [
        {
          kind := .establishment,
          who := "Estado español",
          what := "tiene como forma política la Monarquía parlamentaria",
          scope := "Estado español",
          quote := "3. La forma política del Estado español es la Monarquía parlamentaria."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a1_ok : cov_a1.ok = true := by decide +kernel
theorem cov_a1_complete : cov_a1.complete = true := by decide +kernel

/-- Artículo 2 (`BOE-A-1978-31229/a2`) [curated Hohfeldian rules] -/
noncomputable def cov_a2 : Coverage := {
  sec := CE.«a2»,
  items := [
    {
      loc := ⟨CE.«a2», "", none⟩,
      rules := [
        {
          kind := .establishment,
          who := "La Constitución",
          what := "se fundamenta en la indisoluble unidad de la Nación española, patria común e indivisible de todos los españoles",
          scope := "Nación española",
          quote := "La Constitución se fundamenta en la indisoluble unidad de la Nación española, patria común e indivisible de todos los españoles, y reconoce y garantiza el derecho a la autonomía de las nacionalidades y regiones que la integran y la solidaridad entre todas ellas."
        },
        {
          kind := .right,
          who := "nacionalidades y regiones que integran la Nación española",
          what := "tienen reconocido y garantizado el derecho a la autonomía y la solidaridad entre todas ellas",
          scope := "organización territorial del Estado",
          quote := "La Constitución se fundamenta en la indisoluble unidad de la Nación española, patria común e indivisible de todos los españoles, y reconoce y garantiza el derecho a la autonomía de las nacionalidades y regiones que la integran y la solidaridad entre todas ellas."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a2_ok : cov_a2.ok = true := by decide +kernel
theorem cov_a2_complete : cov_a2.complete = true := by decide +kernel

/-- Artículo 3 (`BOE-A-1978-31229/a3`) [curated Hohfeldian rules] -/
noncomputable def cov_a3 : Coverage := {
  sec := CE.«a3»,
  items := [
    {
      loc := ⟨CE.«a3», "1", some 0⟩,
      rules := [
        {
          kind := .definition,
          who := "El castellano",
          what := "es la lengua española oficial del Estado",
          scope := "todo el Estado",
          quote := "1. El castellano es la lengua española oficial del Estado. Todos los españoles tienen el deber de conocerla y el derecho a usarla."
        },
        {
          kind := .duty,
          who := "Todos los españoles",
          what := "tienen el deber de conocer el castellano",
          quote := "1. El castellano es la lengua española oficial del Estado. Todos los españoles tienen el deber de conocerla y el derecho a usarla."
        },
        {
          kind := .right,
          who := "Todos los españoles",
          what := "tienen el derecho a usar el castellano",
          quote := "1. El castellano es la lengua española oficial del Estado. Todos los españoles tienen el deber de conocerla y el derecho a usarla."
        }
      ]
    },
    {
      loc := ⟨CE.«a3», "2", some 1⟩,
      rules := [
        {
          kind := .effect,
          who := "Las demás lenguas españolas",
          what := "serán también oficiales en las respectivas Comunidades Autónomas",
          cond := ["de acuerdo con sus Estatutos"],
          scope := "Comunidades Autónomas respectivas",
          quote := "2. Las demás lenguas españolas serán también oficiales en las respectivas Comunidades Autónomas de acuerdo con sus Estatutos."
        }
      ]
    },
    {
      loc := ⟨CE.«a3», "3", some 2⟩,
      rules := [
        {
          kind := .duty,
          who := "poderes públicos",
          what := "prestar especial respeto y protección a la riqueza de las distintas modalidades lingüísticas de España como patrimonio cultural",
          quote := "3. La riqueza de las distintas modalidades lingüísticas de España es un patrimonio cultural que será objeto de especial respeto y protección."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a3_ok : cov_a3.ok = true := by decide +kernel
theorem cov_a3_complete : cov_a3.complete = true := by decide +kernel

/-- Artículo 4 (`BOE-A-1978-31229/a4`) [curated Hohfeldian rules] -/
noncomputable def cov_a4 : Coverage := {
  sec := CE.«a4»,
  items := [
    {
      loc := ⟨CE.«a4», "1", some 0⟩,
      rules := [
        {
          kind := .definition,
          who := "La bandera de España",
          what := "está formada por tres franjas horizontales, roja, amarilla y roja, siendo la amarilla de doble anchura que cada una de las rojas",
          quote := "1. La bandera de España está formada por tres franjas horizontales, roja, amarilla y roja, siendo la amarilla de doble anchura que cada una de las rojas."
        }
      ]
    },
    {
      loc := ⟨CE.«a4», "2", some 1⟩,
      rules := [
        {
          kind := .permission,
          who := "Los Estatutos de Autonomía",
          what := "podrán reconocer banderas y enseñas propias de las Comunidades Autónomas",
          quote := "2. Los Estatutos podrán reconocer banderas y enseñas propias de las Comunidades Autónomas. Estas se utilizarán junto a la bandera de España en sus edificios públicos y en sus actos oficiales."
        },
        {
          kind := .duty,
          who := "Comunidades Autónomas",
          what := "utilizarán sus banderas y enseñas propias junto a la bandera de España en sus edificios públicos y actos oficiales",
          quote := "2. Los Estatutos podrán reconocer banderas y enseñas propias de las Comunidades Autónomas. Estas se utilizarán junto a la bandera de España en sus edificios públicos y en sus actos oficiales."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a4_ok : cov_a4.ok = true := by decide +kernel
theorem cov_a4_complete : cov_a4.complete = true := by decide +kernel

/-- Artículo 5 (`BOE-A-1978-31229/a5`) [curated Hohfeldian rules] -/
noncomputable def cov_a5 : Coverage := {
  sec := CE.«a5»,
  items := [
    {
      loc := ⟨CE.«a5», "", none⟩,
      rules := [
        {
          kind := .establishment,
          who := "El Estado",
          what := "tiene su capital en la villa de Madrid",
          quote := "La capital del Estado es la villa de Madrid."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a5_ok : cov_a5.ok = true := by decide +kernel
theorem cov_a5_complete : cov_a5.complete = true := by decide +kernel

/-- Artículo 6 (`BOE-A-1978-31229/a6`) [curated Hohfeldian rules] -/
noncomputable def cov_a6 : Coverage := {
  sec := CE.«a6»,
  items := [
    {
      loc := ⟨CE.«a6», "", none⟩,
      rules := [
        {
          kind := .purpose,
          who := "Los partidos políticos",
          what := "expresan el pluralismo político, concurren a la formación y manifestación de la voluntad popular y son instrumento fundamental para la participación política",
          quote := "Los partidos políticos expresan el pluralismo político, concurren a la formación y manifestación de la voluntad popular y son instrumento fundamental para la participación política. Su creación y el ejercicio de su actividad son libres dentro del respeto a la Constitución y a la ley. Su estructura interna y funcionamiento deberán ser democráticos."
        },
        {
          kind := .right,
          who := "ciudadanos / partidos políticos",
          what := "creación y ejercicio de la actividad de los partidos políticos son libres",
          cond := ["dentro del respeto a la Constitución y a la ley"],
          quote := "Los partidos políticos expresan el pluralismo político, concurren a la formación y manifestación de la voluntad popular y son instrumento fundamental para la participación política. Su creación y el ejercicio de su actividad son libres dentro del respeto a la Constitución y a la ley. Su estructura interna y funcionamiento deberán ser democráticos."
        },
        {
          kind := .duty,
          who := "Los partidos políticos",
          what := "deberán tener estructura interna y funcionamiento democráticos",
          quote := "Los partidos políticos expresan el pluralismo político, concurren a la formación y manifestación de la voluntad popular y son instrumento fundamental para la participación política. Su creación y el ejercicio de su actividad son libres dentro del respeto a la Constitución y a la ley. Su estructura interna y funcionamiento deberán ser democráticos."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a6_ok : cov_a6.ok = true := by decide +kernel
theorem cov_a6_complete : cov_a6.complete = true := by decide +kernel

/-- Artículo 7 (`BOE-A-1978-31229/a7`) [curated Hohfeldian rules] -/
noncomputable def cov_a7 : Coverage := {
  sec := CE.«a7»,
  items := [
    {
      loc := ⟨CE.«a7», "", none⟩,
      rules := [
        {
          kind := .purpose,
          who := "Los sindicatos de trabajadores y las asociaciones empresariales",
          what := "contribuyen a la defensa y promoción de los intereses económicos y sociales que les son propios",
          quote := "Los sindicatos de trabajadores y las asociaciones empresariales contribuyen a la defensa y promoción de los intereses económicos y sociales que les son propios. Su creación y el ejercicio de su actividad son libres dentro del respeto a la Constitución y a la ley. Su estructura interna y funcionamiento deberán ser democráticos."
        },
        {
          kind := .right,
          who := "sindicatos de trabajadores y asociaciones empresariales",
          what := "su creación y el ejercicio de su actividad son libres",
          cond := ["dentro del respeto a la Constitución y a la ley"],
          quote := "Los sindicatos de trabajadores y las asociaciones empresariales contribuyen a la defensa y promoción de los intereses económicos y sociales que les son propios. Su creación y el ejercicio de su actividad son libres dentro del respeto a la Constitución y a la ley. Su estructura interna y funcionamiento deberán ser democráticos."
        },
        {
          kind := .duty,
          who := "Los sindicatos de trabajadores y las asociaciones empresariales",
          what := "deberán tener estructura interna y funcionamiento democráticos",
          quote := "Los sindicatos de trabajadores y las asociaciones empresariales contribuyen a la defensa y promoción de los intereses económicos y sociales que les son propios. Su creación y el ejercicio de su actividad son libres dentro del respeto a la Constitución y a la ley. Su estructura interna y funcionamiento deberán ser democráticos."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a7_ok : cov_a7.ok = true := by decide +kernel
theorem cov_a7_complete : cov_a7.complete = true := by decide +kernel

/-- Artículo 8 (`BOE-A-1978-31229/a8`) [curated Hohfeldian rules] -/
noncomputable def cov_a8 : Coverage := {
  sec := CE.«a8»,
  items := [
    {
      loc := ⟨CE.«a8», "1", some 0⟩,
      rules := [
        {
          kind := .duty,
          who := "Las Fuerzas Armadas (Ejército de Tierra, Armada y Ejército del Aire)",
          what := "tienen como misión garantizar la soberanía e independencia de España, defender su integridad territorial y el ordenamiento constitucional",
          quote := "1. Las Fuerzas Armadas, constituidas por el Ejército de Tierra, la Armada y el Ejército del Aire, tienen como misión garantizar la soberanía e independencia de España, defender su integridad territorial y el ordenamiento constitucional."
        }
      ]
    },
    {
      loc := ⟨CE.«a8», "2", some 1⟩,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (mediante ley orgánica)",
          what := "regularán las bases de la organización militar conforme a los principios de la Constitución",
          scope := "ley orgánica",
          quote := "2. Una ley orgánica regulará las bases de la organización militar conforme a los principios de la presente Constitución."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a8_ok : cov_a8.ok = true := by decide +kernel
theorem cov_a8_complete : cov_a8.complete = true := by decide +kernel

/-- Artículo 9 (`BOE-A-1978-31229/a9`) [curated Hohfeldian rules] -/
noncomputable def cov_a9 : Coverage := {
  sec := CE.«a9»,
  items := [
    {
      loc := ⟨CE.«a9», "1", some 0⟩,
      rules := [
        {
          kind := .duty,
          who := "Los ciudadanos y los poderes públicos",
          what := "están sujetos a la Constitución y al resto del ordenamiento jurídico",
          quote := "1. Los ciudadanos y los poderes públicos están sujetos a la Constitución y al resto del ordenamiento jurídico."
        }
      ]
    },
    {
      loc := ⟨CE.«a9», "2", some 1⟩,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "promover condiciones para la libertad e igualdad reales y efectivas, remover obstáculos que impidan o dificulten su plenitud y facilitar la participación ciudadana en la vida política, económica, cultural y social",
          quote := "2. Corresponde a los poderes públicos promover las condiciones para que la libertad y la igualdad del individuo y de los grupos en que se integra sean reales y efectivas; remover los obstáculos que impidan o dificulten su plenitud y facilitar la participación de todos los ciudadanos en la vida política, económica, cultural y social."
        }
      ]
    },
    {
      loc := ⟨CE.«a9», "3", some 2⟩,
      rules := [
        {
          kind := .effect,
          who := "La Constitución",
          what := "garantiza el principio de legalidad, la jerarquía normativa, la publicidad de las normas, la irretroactividad de disposiciones sancionadoras no favorables o restrictivas de derechos individuales, la seguridad jurídica, la responsabilidad y la interdicción de la arbitrariedad de los poderes públicos",
          quote := "3. La Constitución garantiza el principio de legalidad, la jerarquía normativa, la publicidad de las normas, la irretroactividad de las disposiciones sancionadoras no favorables o restrictivas de derechos individuales, la seguridad jurídica, la responsabilidad y la interdicción de la arbitrariedad de los poderes públicos."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a9_ok : cov_a9.ok = true := by decide +kernel
theorem cov_a9_complete : cov_a9.complete = true := by decide +kernel

/-- Artículo 10 (`BOE-A-1978-31229/a10`) [curated Hohfeldian rules] -/
noncomputable def cov_a10 : Coverage := {
  sec := CE.«a10»,
  items := [
    {
      loc := ⟨CE.«a10», "1", some 0⟩,
      rules := [
        {
          kind := .purpose,
          who := "La persona",
          what := "su dignidad, derechos inviolables inherentes, libre desarrollo de la personalidad y respeto a la ley y derechos de los demás son fundamento del orden político y la paz social",
          quote := "1. La dignidad de la persona, los derechos inviolables que le son inherentes, el libre desarrollo de la personalidad, el respeto a la ley y a los derechos de los demás son fundamento del orden político y de la paz social."
        }
      ]
    },
    {
      loc := ⟨CE.«a10», "2", some 1⟩,
      rules := [
        {
          kind := .duty,
          who := "intérpretes y poderes públicos",
          what := "interpretar las normas relativas a derechos fundamentales y libertades constitucionales conforme a la Declaración Universal de Derechos Humanos y los tratados internacionales ratificados por España",
          scope := "derechos fundamentales y libertades",
          quote := "2. Las normas relativas a los derechos fundamentales y a las libertades que la Constitución reconoce se interpretarán de conformidad con la Declaración Universal de Derechos Humanos y los tratados y acuerdos internacionales sobre las mismas materias ratificados por España."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a10_ok : cov_a10.ok = true := by decide +kernel
theorem cov_a10_complete : cov_a10.complete = true := by decide +kernel

/-- Artículo 11 (`BOE-A-1978-31229/a11`) -/
noncomputable def cov_a11 : Coverage := {
  sec := CE.«a11»,
  items := [
    {
      loc := ⟨CE.«a11», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "La nacionalidad española se adquiere, se conserva y se pierde de acuerdo con lo establecido por la ley.",
          quote := "1. La nacionalidad española se adquiere, se conserva y se pierde de acuerdo con lo establecido por la ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a11», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Ningún español de origen podrá ser privado de su nacionalidad.",
          quote := "2. Ningún español de origen podrá ser privado de su nacionalidad."
        }
      ]
    },
    {
      loc := ⟨CE.«a11», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "El Estado",
          what := "El Estado podrá concertar tratados de doble nacionalidad con los países iberoamericanos o con aquellos que hayan tenido o tengan una particular vinculación con España. En estos...",
          cond := ["cuando no reconozcan a sus ciudadanos un derecho recíproco"],
          quote := "3. El Estado podrá concertar tratados de doble nacionalidad con los países iberoamericanos o con aquellos que hayan tenido o tengan una particular vinculación con España. En estos mismos países, aun cuando no reconozcan a sus ciudadanos un derecho recíproco, podrán naturalizarse los españoles sin perder su nacionalidad de origen."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a11_ok : cov_a11.ok = true := by decide +kernel
theorem cov_a11_complete : cov_a11.complete = true := by decide +kernel

/-- Artículo 12 (`BOE-A-1978-31229/a12`) -/
noncomputable def cov_a12 : Coverage := {
  sec := CE.«a12»,
  items := [
    {
      loc := ⟨CE.«a12», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "Los españoles",
          what := "Los españoles son mayores de edad a los dieciocho años.",
          quote := "Los españoles son mayores de edad a los dieciocho años."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a12_ok : cov_a12.ok = true := by decide +kernel
theorem cov_a12_complete : cov_a12.complete = true := by decide +kernel

/-- Artículo 13 (`BOE-A-1978-31229/a13`) -/
noncomputable def cov_a13 : Coverage := {
  sec := CE.«a13»,
  items := [
    {
      loc := ⟨CE.«a13», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los extranjeros",
          what := "Los extranjeros gozarán en España de las libertades públicas que garantiza el presente Título en los términos que establezcan los tratados y la ley.",
          quote := "1. Los extranjeros gozarán en España de las libertades públicas que garantiza el presente Título en los términos que establezcan los tratados y la ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a13», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "Los españoles",
          what := "Solamente los españoles serán titulares de los derechos reconocidos en el artículo 23, salvo lo que, atendiendo a criterios de reciprocidad, pueda establecerse por tratado o ley...",
          exc := ["salvo lo que, atendiendo a criterios de reciprocidad, pueda establecerse por tratado o ley para"],
          refs := [⟨CE.«a23», "", none⟩],
          quote := "2. Solamente los españoles serán titulares de los derechos reconocidos en el artículo 23, salvo lo que, atendiendo a criterios de reciprocidad, pueda establecerse por tratado o ley para el derecho de sufragio activo y pasivo en las elecciones municipales."
        }
      ]
    },
    {
      loc := ⟨CE.«a13», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El legislador (la ley)",
          what := "La extradición sólo se concederá en cumplimiento de un tratado o de la ley, atendiendo al principio de reciprocidad. Quedan excluidos de la extradición los delitos políticos, no...",
          quote := "3. La extradición sólo se concederá en cumplimiento de un tratado o de la ley, atendiendo al principio de reciprocidad. Quedan excluidos de la extradición los delitos políticos, no considerándose como tales los actos de terrorismo."
        }
      ]
    },
    {
      loc := ⟨CE.«a13», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley establecerá los términos en que los ciudadanos de otros países y los apátridas podrán gozar del derecho de asilo en España.",
          quote := "4. La ley establecerá los términos en que los ciudadanos de otros países y los apátridas podrán gozar del derecho de asilo en España."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a13_ok : cov_a13.ok = true := by decide +kernel
theorem cov_a13_complete : cov_a13.complete = true := by decide +kernel

/-- Artículo 14 (`BOE-A-1978-31229/a14`) [curated Hohfeldian rules] -/
noncomputable def cov_a14 : Coverage := {
  sec := CE.«a14»,
  items := [
    {
      loc := ⟨CE.«a14», "", none⟩,
      rules := [
        {
          kind := .right,
          who := "Los españoles",
          what := "son iguales ante la ley",
          quote := "Los españoles son iguales ante la ley, sin que pueda prevalecer discriminación alguna por razón de nacimiento, raza, sexo, religión, opinión o cualquier otra condición o circunstancia personal o social."
        },
        {
          kind := .prohibition,
          who := "poderes públicos y ordenamiento",
          what := "prohibida toda discriminación por razón de nacimiento, raza, sexo, religión, opinión o cualquier otra condición o circunstancia personal o social",
          quote := "Los españoles son iguales ante la ley, sin que pueda prevalecer discriminación alguna por razón de nacimiento, raza, sexo, religión, opinión o cualquier otra condición o circunstancia personal o social."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a14_ok : cov_a14.ok = true := by decide +kernel
theorem cov_a14_complete : cov_a14.complete = true := by decide +kernel

/-- Artículo 15 (`BOE-A-1978-31229/a15`) [curated Hohfeldian rules] -/
noncomputable def cov_a15 : Coverage := {
  sec := CE.«a15»,
  items := [
    {
      loc := ⟨CE.«a15», "", none⟩,
      rules := [
        {
          kind := .right,
          who := "Todos",
          what := "tienen derecho a la vida y a la integridad física y moral",
          quote := "Todos tienen derecho a la vida y a la integridad física y moral, sin que, en ningún caso, puedan ser sometidos a tortura ni a penas o tratos inhumanos o degradantes. Queda abolida la pena de muerte, salvo lo que puedan disponer las leyes penales militares para tiempos de guerra."
        },
        {
          kind := .prohibition,
          who := "Todos / poderes públicos",
          what := "nadie puede en ningún caso ser sometido a tortura ni a penas o tratos inhumanos o degradantes",
          quote := "Todos tienen derecho a la vida y a la integridad física y moral, sin que, en ningún caso, puedan ser sometidos a tortura ni a penas o tratos inhumanos o degradantes. Queda abolida la pena de muerte, salvo lo que puedan disponer las leyes penales militares para tiempos de guerra."
        },
        {
          kind := .prohibition,
          who := "Estado",
          what := "queda abolida la pena de muerte",
          exc := ["lo que puedan disponer las leyes penales militares para tiempos de guerra"],
          quote := "Todos tienen derecho a la vida y a la integridad física y moral, sin que, en ningún caso, puedan ser sometidos a tortura ni a penas o tratos inhumanos o degradantes. Queda abolida la pena de muerte, salvo lo que puedan disponer las leyes penales militares para tiempos de guerra."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a15_ok : cov_a15.ok = true := by decide +kernel
theorem cov_a15_complete : cov_a15.complete = true := by decide +kernel

/-- Artículo 16 (`BOE-A-1978-31229/a16`) -/
noncomputable def cov_a16 : Coverage := {
  sec := CE.«a16»,
  items := [
    {
      loc := ⟨CE.«a16», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "El legislador (la ley)",
          what := "Se garantiza la libertad ideológica, religiosa y de culto de los individuos y las comunidades sin más limitación, en sus manifestaciones, que la necesaria para el mantenimiento...",
          quote := "1. Se garantiza la libertad ideológica, religiosa y de culto de los individuos y las comunidades sin más limitación, en sus manifestaciones, que la necesaria para el mantenimiento del orden público protegido por la ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a16», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Todas las personas",
          what := "Nadie podrá ser obligado a declarar sobre su ideología, religión o creencias.",
          quote := "2. Nadie podrá ser obligado a declarar sobre su ideología, religión o creencias."
        }
      ]
    },
    {
      loc := ⟨CE.«a16», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Ninguna confesión tendrá carácter estatal. Los poderes públicos tendrán en cuenta las creencias religiosas de la sociedad española y mantendrán las consiguientes relaciones de c...",
          quote := "3. Ninguna confesión tendrá carácter estatal. Los poderes públicos tendrán en cuenta las creencias religiosas de la sociedad española y mantendrán las consiguientes relaciones de cooperación con la Iglesia Católica y las demás confesiones."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a16_ok : cov_a16.ok = true := by decide +kernel
theorem cov_a16_complete : cov_a16.complete = true := by decide +kernel

/-- Artículo 17 (`BOE-A-1978-31229/a17`) -/
noncomputable def cov_a17 : Coverage := {
  sec := CE.«a17»,
  items := [
    {
      loc := ⟨CE.«a17», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Todas las personas",
          what := "Toda persona tiene derecho a la libertad y a la seguridad. Nadie puede ser privado de su libertad, sino con la observancia de lo establecido en este artículo y en los casos y en...",
          quote := "1. Toda persona tiene derecho a la libertad y a la seguridad. Nadie puede ser privado de su libertad, sino con la observancia de lo establecido en este artículo y en los casos y en la forma previstos en la ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a17», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "",
          what := "La detención preventiva no podrá durar más del tiempo estrictamente necesario para la realización de las averiguaciones tendentes al esclarecimiento de los hechos, y, en todo ca...",
          when := "en el plazo máximo de setenta y dos horas",
          quote := "2. La detención preventiva no podrá durar más del tiempo estrictamente necesario para la realización de las averiguaciones tendentes al esclarecimiento de los hechos, y, en todo caso, en el plazo máximo de setenta y dos horas, el detenido deberá ser puesto en libertad o a disposición de la autoridad judicial."
        }
      ]
    },
    {
      loc := ⟨CE.«a17», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Todas las personas",
          what := "Toda persona detenida debe ser informada de forma inmediata, y de modo que le sea comprensible, de sus derechos y de las razones de su detención, no pudiendo ser obligada a decl...",
          quote := "3. Toda persona detenida debe ser informada de forma inmediata, y de modo que le sea comprensible, de sus derechos y de las razones de su detención, no pudiendo ser obligada a declarar. Se garantiza la asistencia de abogado al detenido en las diligencias policiales y judiciales, en los términos que la ley establezca."
        }
      ]
    },
    {
      loc := ⟨CE.«a17», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley regulará un procedimiento de «habeas corpus» para producir la inmediata puesta a disposición judicial de toda persona detenida ilegalmente. Asimismo, por ley se determina...",
          quote := "4. La ley regulará un procedimiento de «habeas corpus» para producir la inmediata puesta a disposición judicial de toda persona detenida ilegalmente. Asimismo, por ley se determinará el plazo máximo de duración de la prisión provisional."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a17_ok : cov_a17.ok = true := by decide +kernel
theorem cov_a17_complete : cov_a17.complete = true := by decide +kernel

/-- Artículo 18 (`BOE-A-1978-31229/a18`) -/
noncomputable def cov_a18 : Coverage := {
  sec := CE.«a18»,
  items := [
    {
      loc := ⟨CE.«a18», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "Se garantiza el derecho al honor, a la intimidad personal y familiar y a la propia imagen.",
          quote := "1. Se garantiza el derecho al honor, a la intimidad personal y familiar y a la propia imagen."
        }
      ]
    },
    {
      loc := ⟨CE.«a18», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "El domicilio es inviolable. Ninguna entrada o registro podrá hacerse en él sin consentimiento del titular o resolución judicial, salvo en caso de flagrante delito.",
          cond := ["en caso de flagrante delito"],
          exc := ["salvo en caso de flagrante delito"],
          quote := "2. El domicilio es inviolable. Ninguna entrada o registro podrá hacerse en él sin consentimiento del titular o resolución judicial, salvo en caso de flagrante delito."
        }
      ]
    },
    {
      loc := ⟨CE.«a18», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "Se garantiza el secreto de las comunicaciones y, en especial, de las postales, telegráficas y telefónicas, salvo resolución judicial.",
          exc := ["salvo resolución judicial"],
          quote := "3. Se garantiza el secreto de las comunicaciones y, en especial, de las postales, telegráficas y telefónicas, salvo resolución judicial."
        }
      ]
    },
    {
      loc := ⟨CE.«a18», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley limitará el uso de la informática para garantizar el honor y la intimidad personal y familiar de los ciudadanos y el pleno ejercicio de sus derechos.",
          quote := "4. La ley limitará el uso de la informática para garantizar el honor y la intimidad personal y familiar de los ciudadanos y el pleno ejercicio de sus derechos."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a18_ok : cov_a18.ok = true := by decide +kernel
theorem cov_a18_complete : cov_a18.complete = true := by decide +kernel

/-- Artículo 19 (`BOE-A-1978-31229/a19`) -/
noncomputable def cov_a19 : Coverage := {
  sec := CE.«a19»,
  items := [
    {
      loc := ⟨CE.«a19», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los españoles",
          what := "Los españoles tienen derecho a elegir libremente su residencia y a circular por el territorio nacional.",
          quote := "Los españoles tienen derecho a elegir libremente su residencia y a circular por el territorio nacional."
        },
        {
          kind := .right,
          who := "El legislador (la ley)",
          what := "Asimismo, tienen derecho a entrar y salir libremente de España en los términos que la ley establezca. Este derecho no podrá ser limitado por motivos políticos o ideológicos.",
          quote := "Asimismo, tienen derecho a entrar y salir libremente de España en los términos que la ley establezca. Este derecho no podrá ser limitado por motivos políticos o ideológicos."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a19_ok : cov_a19.ok = true := by decide +kernel
theorem cov_a19_complete : cov_a19.complete = true := by decide +kernel

/-- Artículo 20 (`BOE-A-1978-31229/a20`) -/
noncomputable def cov_a20 : Coverage := {
  sec := CE.«a20»,
  items := [
    {
      loc := ⟨CE.«a20», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "Se reconocen y protegen los derechos:",
          quote := "1. Se reconocen y protegen los derechos:"
        }
      ]
    },
    {
      loc := ⟨CE.«a20», "1/a", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "A expresar y difundir libremente los pensamientos, ideas y opiniones mediante la palabra, el escrito o cualquier otro medio de reproducción.",
          quote := "a) A expresar y difundir libremente los pensamientos, ideas y opiniones mediante la palabra, el escrito o cualquier otro medio de reproducción."
        }
      ]
    },
    {
      loc := ⟨CE.«a20», "1/b", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "A la producción y creación literaria, artística, científica y técnica.",
          quote := "b) A la producción y creación literaria, artística, científica y técnica."
        }
      ]
    },
    {
      loc := ⟨CE.«a20», "1/c", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "A la libertad de cátedra.",
          quote := "c) A la libertad de cátedra."
        }
      ]
    },
    {
      loc := ⟨CE.«a20», "1/d", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "El legislador (la ley)",
          what := "A comunicar o recibir libremente información veraz por cualquier medio de difusión. La ley regulará el derecho a la cláusula de conciencia y al secreto profesional en el ejercic...",
          quote := "d) A comunicar o recibir libremente información veraz por cualquier medio de difusión. La ley regulará el derecho a la cláusula de conciencia y al secreto profesional en el ejercicio de estas libertades."
        }
      ]
    },
    {
      loc := ⟨CE.«a20», "2", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "",
          what := "El ejercicio de estos derechos no puede restringirse mediante ningún tipo de censura previa.",
          quote := "2. El ejercicio de estos derechos no puede restringirse mediante ningún tipo de censura previa."
        }
      ]
    },
    {
      loc := ⟨CE.«a20», "3", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley regulará la organización y el control parlamentario de los medios de comunicación social dependientes del Estado o de cualquier ente público y garantizará el acceso a dic...",
          quote := "3. La ley regulará la organización y el control parlamentario de los medios de comunicación social dependientes del Estado o de cualquier ente público y garantizará el acceso a dichos medios de los grupos sociales y políticos significativos, respetando el pluralismo de la sociedad y de las diversas lenguas de España."
        }
      ]
    },
    {
      loc := ⟨CE.«a20», "4", some 7⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "Estas libertades tienen su límite en el respeto a los derechos reconocidos en este Título, en los preceptos de las leyes que lo desarrollen y, especialmente, en el derecho al ho...",
          quote := "4. Estas libertades tienen su límite en el respeto a los derechos reconocidos en este Título, en los preceptos de las leyes que lo desarrollen y, especialmente, en el derecho al honor, a la intimidad, a la propia imagen y a la protección de la juventud y de la infancia."
        }
      ]
    },
    {
      loc := ⟨CE.«a20», "5", some 8⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Sólo podrá acordarse el secuestro de publicaciones, grabaciones y otros medios de información en virtud de resolución judicial.",
          quote := "5. Sólo podrá acordarse el secuestro de publicaciones, grabaciones y otros medios de información en virtud de resolución judicial."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8]
}
theorem cov_a20_ok : cov_a20.ok = true := by decide +kernel
theorem cov_a20_complete : cov_a20.complete = true := by decide +kernel

/-- Artículo 21 (`BOE-A-1978-31229/a21`) -/
noncomputable def cov_a21 : Coverage := {
  sec := CE.«a21»,
  items := [
    {
      loc := ⟨CE.«a21», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "Se reconoce el derecho de reunión pacífica y sin armas. El ejercicio de este derecho no necesitará autorización previa.",
          quote := "1. Se reconoce el derecho de reunión pacífica y sin armas. El ejercicio de este derecho no necesitará autorización previa."
        }
      ]
    },
    {
      loc := ⟨CE.«a21», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "En los casos de reuniones en lugares de tránsito público y manifestaciones se dará comunicación previa a la autoridad, que sólo podrá prohibirlas cuando existan razones fundadas...",
          cond := ["cuando existan razones fundadas de alteración del orden público"],
          quote := "2. En los casos de reuniones en lugares de tránsito público y manifestaciones se dará comunicación previa a la autoridad, que sólo podrá prohibirlas cuando existan razones fundadas de alteración del orden público, con peligro para personas o bienes."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a21_ok : cov_a21.ok = true := by decide +kernel
theorem cov_a21_complete : cov_a21.complete = true := by decide +kernel

/-- Artículo 22 (`BOE-A-1978-31229/a22`) -/
noncomputable def cov_a22 : Coverage := {
  sec := CE.«a22»,
  items := [
    {
      loc := ⟨CE.«a22», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "Se reconoce el derecho de asociación.",
          quote := "1. Se reconoce el derecho de asociación."
        }
      ]
    },
    {
      loc := ⟨CE.«a22», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "",
          what := "Las asociaciones que persigan fines o utilicen medios tipificados como delito son ilegales.",
          quote := "2. Las asociaciones que persigan fines o utilicen medios tipificados como delito son ilegales."
        }
      ]
    },
    {
      loc := ⟨CE.«a22», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "",
          what := "Las asociaciones constituidas al amparo de este artículo deberán inscribirse en un registro a los solos efectos de publicidad.",
          quote := "3. Las asociaciones constituidas al amparo de este artículo deberán inscribirse en un registro a los solos efectos de publicidad."
        }
      ]
    },
    {
      loc := ⟨CE.«a22», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Las asociaciones sólo podrán ser disueltas o suspendidas en sus actividades en virtud de resolución judicial motivada.",
          quote := "4. Las asociaciones sólo podrán ser disueltas o suspendidas en sus actividades en virtud de resolución judicial motivada."
        }
      ]
    },
    {
      loc := ⟨CE.«a22», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "",
          what := "Se prohíben las asociaciones secretas y las de carácter paramilitar.",
          quote := "5. Se prohíben las asociaciones secretas y las de carácter paramilitar."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a22_ok : cov_a22.ok = true := by decide +kernel
theorem cov_a22_complete : cov_a22.complete = true := by decide +kernel

/-- Artículo 23 (`BOE-A-1978-31229/a23`) -/
noncomputable def cov_a23 : Coverage := {
  sec := CE.«a23»,
  items := [
    {
      loc := ⟨CE.«a23», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los ciudadanos",
          what := "Los ciudadanos tienen el derecho a participar en los asuntos públicos, directamente o por medio de representantes, libremente elegidos en elecciones periódicas por sufragio univ...",
          quote := "1. Los ciudadanos tienen el derecho a participar en los asuntos públicos, directamente o por medio de representantes, libremente elegidos en elecciones periódicas por sufragio universal."
        }
      ]
    },
    {
      loc := ⟨CE.«a23», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "El legislador (la ley)",
          what := "Asimismo, tienen derecho a acceder en condiciones de igualdad a las funciones y cargos públicos, con los requisitos que señalen las leyes.",
          quote := "2. Asimismo, tienen derecho a acceder en condiciones de igualdad a las funciones y cargos públicos, con los requisitos que señalen las leyes."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a23_ok : cov_a23.ok = true := by decide +kernel
theorem cov_a23_complete : cov_a23.complete = true := by decide +kernel

/-- Artículo 24 (`BOE-A-1978-31229/a24`) [curated Hohfeldian rules] -/
noncomputable def cov_a24 : Coverage := {
  sec := CE.«a24»,
  items := [
    {
      loc := ⟨CE.«a24», "1", some 0⟩,
      rules := [
        {
          kind := .right,
          who := "Todas las personas",
          what := "tienen derecho a obtener la tutela efectiva de los jueces y tribunales en el ejercicio de sus derechos e intereses legítimos, sin que en ningún caso pueda producirse indefensión",
          quote := "1. Todas las personas tienen derecho a obtener la tutela efectiva de los jueces y tribunales en el ejercicio de sus derechos e intereses legítimos, sin que, en ningún caso, pueda producirse indefensión."
        }
      ]
    },
    {
      loc := ⟨CE.«a24», "2", some 1⟩,
      rules := [
        {
          kind := .right,
          who := "Todos",
          what := "tienen derecho al Juez ordinario predeterminado por la ley, defensa y asistencia de letrado, información de la acusación, proceso público sin dilaciones indebidas y con todas las garantías, utilización de medios de prueba pertinentes, no declarar contra sí mismos, no confesarse culpables y presunción de inocencia",
          quote := "2. Asimismo, todos tienen derecho al Juez ordinario predeterminado por la ley, a la defensa y a la asistencia de letrado, a ser informados de la acusación formulada contra ellos, a un proceso público sin dilaciones indebidas y con todas las garantías, a utilizar los medios de prueba pertinentes para su defensa, a no declarar contra sí mismos, a no confesarse culpables y a la presunción de inocencia."
        },
        {
          kind := .exemption,
          who := "personas vinculadas por parentesco o secreto profesional",
          what := "la ley regulará los casos en que no se estará obligado a declarar sobre hechos presuntamente delictivos",
          cond := ["por razón de parentesco o de secreto profesional"],
          quote := "La ley regulará los casos en que, por razón de parentesco o de secreto profesional, no se estará obligado a declarar sobre hechos presuntamente delictivos."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a24_ok : cov_a24.ok = true := by decide +kernel
theorem cov_a24_complete : cov_a24.complete = true := by decide +kernel

/-- Artículo 25 (`BOE-A-1978-31229/a25`) -/
noncomputable def cov_a25 : Coverage := {
  sec := CE.«a25»,
  items := [
    {
      loc := ⟨CE.«a25», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Todas las personas",
          what := "Nadie puede ser condenado o sancionado por acciones u omisiones que en el momento de producirse no constituyan delito, falta o infracción administrativa, según la legislación vi...",
          quote := "1. Nadie puede ser condenado o sancionado por acciones u omisiones que en el momento de producirse no constituyan delito, falta o infracción administrativa, según la legislación vigente en aquel momento."
        }
      ]
    },
    {
      loc := ⟨CE.«a25», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "El legislador (la ley)",
          what := "Las penas privativas de libertad y las medidas de seguridad estarán orientadas hacia la reeducación y reinserción social y no podrán consistir en trabajos forzados. El condenado...",
          quote := "2. Las penas privativas de libertad y las medidas de seguridad estarán orientadas hacia la reeducación y reinserción social y no podrán consistir en trabajos forzados. El condenado a pena de prisión que estuviere cumpliendo la misma gozará de los derechos fundamentales de este Capítulo, a excepción de los que se vean expresamente limitados por el contenido del fallo condenatorio, el sentido de la pena y la ley penitenciaria. En todo caso, tendrá derecho a un trabajo remunerado y a los beneficios correspondientes de la Seguridad Social, así como al acceso a la cultura y al desarrollo integral de su personalidad."
        }
      ]
    },
    {
      loc := ⟨CE.«a25», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "La Administración Pública",
          what := "La Administración civil no podrá imponer sanciones que, directa o subsidiariamente, impliquen privación de libertad.",
          quote := "3. La Administración civil no podrá imponer sanciones que, directa o subsidiariamente, impliquen privación de libertad."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a25_ok : cov_a25.ok = true := by decide +kernel
theorem cov_a25_complete : cov_a25.complete = true := by decide +kernel

/-- Artículo 26 (`BOE-A-1978-31229/a26`) -/
noncomputable def cov_a26 : Coverage := {
  sec := CE.«a26»,
  items := [
    {
      loc := ⟨CE.«a26», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Los Jueces y Tribunales",
          what := "Se prohíben los Tribunales de Honor en el ámbito de la Administración civil y de las organizaciones profesionales.",
          quote := "Se prohíben los Tribunales de Honor en el ámbito de la Administración civil y de las organizaciones profesionales."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a26_ok : cov_a26.ok = true := by decide +kernel
theorem cov_a26_complete : cov_a26.complete = true := by decide +kernel

/-- Artículo 27 (`BOE-A-1978-31229/a27`) -/
noncomputable def cov_a27 : Coverage := {
  sec := CE.«a27»,
  items := [
    {
      loc := ⟨CE.«a27», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Todas las personas",
          what := "Todos tienen el derecho a la educación. Se reconoce la libertad de enseñanza.",
          quote := "1. Todos tienen el derecho a la educación. Se reconoce la libertad de enseñanza."
        }
      ]
    },
    {
      loc := ⟨CE.«a27», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "",
          what := "La educación tendrá por objeto el pleno desarrollo de la personalidad humana en el respeto a los principios democráticos de convivencia y a los derechos y libertades fundamentales.",
          quote := "2. La educación tendrá por objeto el pleno desarrollo de la personalidad humana en el respeto a los principios democráticos de convivencia y a los derechos y libertades fundamentales."
        }
      ]
    },
    {
      loc := ⟨CE.«a27», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los poderes públicos",
          what := "Los poderes públicos garantizan el derecho que asiste a los padres para que sus hijos reciban la formación religiosa y moral que esté de acuerdo con sus propias convicciones.",
          quote := "3. Los poderes públicos garantizan el derecho que asiste a los padres para que sus hijos reciban la formación religiosa y moral que esté de acuerdo con sus propias convicciones."
        }
      ]
    },
    {
      loc := ⟨CE.«a27», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "",
          what := "La enseñanza básica es obligatoria y gratuita.",
          quote := "4. La enseñanza básica es obligatoria y gratuita."
        }
      ]
    },
    {
      loc := ⟨CE.«a27», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los poderes públicos",
          what := "Los poderes públicos garantizan el derecho de todos a la educación, mediante una programación general de la enseñanza, con participación efectiva de todos los sectores afectados...",
          quote := "5. Los poderes públicos garantizan el derecho de todos a la educación, mediante una programación general de la enseñanza, con participación efectiva de todos los sectores afectados y la creación de centros docentes."
        }
      ]
    },
    {
      loc := ⟨CE.«a27», "6", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "Se reconoce a las personas físicas y jurídicas la libertad de creación de centros docentes, dentro del respeto a los principios constitucionales.",
          quote := "6. Se reconoce a las personas físicas y jurídicas la libertad de creación de centros docentes, dentro del respeto a los principios constitucionales."
        }
      ]
    },
    {
      loc := ⟨CE.«a27», "7", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los padres",
          what := "Los profesores, los padres y, en su caso, los alumnos intervendrán en el control y gestión de todos los centros sostenidos por la Administración con fondos públicos, en los térm...",
          quote := "7. Los profesores, los padres y, en su caso, los alumnos intervendrán en el control y gestión de todos los centros sostenidos por la Administración con fondos públicos, en los términos que la ley establezca."
        }
      ]
    },
    {
      loc := ⟨CE.«a27», "8", some 7⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos inspeccionarán y homologarán el sistema educativo para garantizar el cumplimiento de las leyes.",
          quote := "8. Los poderes públicos inspeccionarán y homologarán el sistema educativo para garantizar el cumplimiento de las leyes."
        }
      ]
    },
    {
      loc := ⟨CE.«a27», "9", some 8⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos ayudarán a los centros docentes que reúnan los requisitos que la ley establezca.",
          quote := "9. Los poderes públicos ayudarán a los centros docentes que reúnan los requisitos que la ley establezca."
        }
      ]
    },
    {
      loc := ⟨CE.«a27», "10", some 9⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "El legislador (la ley)",
          what := "Se reconoce la autonomía de las Universidades, en los términos que la ley establezca.",
          quote := "10. Se reconoce la autonomía de las Universidades, en los términos que la ley establezca."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9]
}
theorem cov_a27_ok : cov_a27.ok = true := by decide +kernel
theorem cov_a27_complete : cov_a27.complete = true := by decide +kernel

/-- Artículo 28 (`BOE-A-1978-31229/a28`) -/
noncomputable def cov_a28 : Coverage := {
  sec := CE.«a28»,
  items := [
    {
      loc := ⟨CE.«a28», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Todas las personas",
          what := "Todos tienen derecho a sindicarse libremente. La ley podrá limitar o exceptuar el ejercicio de este derecho a las Fuerzas o Institutos armados o a los demás Cuerpos sometidos a...",
          quote := "1. Todos tienen derecho a sindicarse libremente. La ley podrá limitar o exceptuar el ejercicio de este derecho a las Fuerzas o Institutos armados o a los demás Cuerpos sometidos a disciplina militar y regulará las peculiaridades de su ejercicio para los funcionarios públicos. La libertad sindical comprende el derecho a fundar sindicatos y a afiliarse al de su elección, así como el derecho de los sindicatos a formar confederaciones y a fundar organizaciones sindicales internacionales o a afiliarse a las mismas. Nadie podrá ser obligado a afiliarse a un sindicato."
        }
      ]
    },
    {
      loc := ⟨CE.«a28», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "El legislador (la ley)",
          what := "Se reconoce el derecho a la huelga de los trabajadores para la defensa de sus intereses. La ley que regule el ejercicio de este derecho establecerá las garantías precisas para a...",
          quote := "2. Se reconoce el derecho a la huelga de los trabajadores para la defensa de sus intereses. La ley que regule el ejercicio de este derecho establecerá las garantías precisas para asegurar el mantenimiento de los servicios esenciales de la comunidad."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a28_ok : cov_a28.ok = true := by decide +kernel
theorem cov_a28_complete : cov_a28.complete = true := by decide +kernel

/-- Artículo 29 (`BOE-A-1978-31229/a29`) -/
noncomputable def cov_a29 : Coverage := {
  sec := CE.«a29»,
  items := [
    {
      loc := ⟨CE.«a29», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los españoles",
          what := "Todos los españoles tendrán el derecho de petición individual y colectiva, por escrito, en la forma y con los efectos que determine la ley.",
          quote := "1. Todos los españoles tendrán el derecho de petición individual y colectiva, por escrito, en la forma y con los efectos que determine la ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a29», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Los miembros de las Fuerzas o Institutos armados o de los Cuerpos sometidos a disciplina militar podrán ejercer este derecho sólo individualmente y con arreglo a lo dispuesto en...",
          quote := "2. Los miembros de las Fuerzas o Institutos armados o de los Cuerpos sometidos a disciplina militar podrán ejercer este derecho sólo individualmente y con arreglo a lo dispuesto en su legislación específica."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a29_ok : cov_a29.ok = true := by decide +kernel
theorem cov_a29_complete : cov_a29.complete = true := by decide +kernel

/-- Artículo 30 (`BOE-A-1978-31229/a30`) -/
noncomputable def cov_a30 : Coverage := {
  sec := CE.«a30»,
  items := [
    {
      loc := ⟨CE.«a30», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los españoles",
          what := "Los españoles tienen el derecho y el deber de defender a España.",
          quote := "1. Los españoles tienen el derecho y el deber de defender a España."
        }
      ]
    },
    {
      loc := ⟨CE.«a30», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley fijará las obligaciones militares de los españoles y regulará, con las debidas garantías, la objeción de conciencia, así como las demás causas de exención del servicio mi...",
          quote := "2. La ley fijará las obligaciones militares de los españoles y regulará, con las debidas garantías, la objeción de conciencia, así como las demás causas de exención del servicio militar obligatorio, pudiendo imponer, en su caso, una prestación social sustitutoria."
        }
      ]
    },
    {
      loc := ⟨CE.«a30», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Podrá establecerse un servicio civil para el cumplimiento de fines de interés general.",
          quote := "3. Podrá establecerse un servicio civil para el cumplimiento de fines de interés general."
        }
      ]
    },
    {
      loc := ⟨CE.«a30», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Los ciudadanos",
          what := "Mediante ley podrán regularse los deberes de los ciudadanos en los casos de grave riesgo, catástrofe o calamidad pública.",
          quote := "4. Mediante ley podrán regularse los deberes de los ciudadanos en los casos de grave riesgo, catástrofe o calamidad pública."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a30_ok : cov_a30.ok = true := by decide +kernel
theorem cov_a30_complete : cov_a30.complete = true := by decide +kernel

/-- Artículo 31 (`BOE-A-1978-31229/a31`) [curated Hohfeldian rules] -/
noncomputable def cov_a31 : Coverage := {
  sec := CE.«a31»,
  items := [
    {
      loc := ⟨CE.«a31», "1", some 0⟩,
      rules := [
        {
          kind := .duty,
          who := "Todos",
          what := "contribuirán al sostenimiento de los gastos públicos de acuerdo con su capacidad económica mediante un sistema tributario justo inspirado en los principios de igualdad y progresividad",
          cond := ["de acuerdo con su capacidad económica"],
          scope := "sistema tributario",
          quote := "1. Todos contribuirán al sostenimiento de los gastos públicos de acuerdo con su capacidad económica mediante un sistema tributario justo inspirado en los principios de igualdad y progresividad que, en ningún caso, tendrá alcance confiscatorio."
        },
        {
          kind := .prohibition,
          who := "El sistema tributario / legislador",
          what := "en ningún caso tendrá alcance confiscatorio",
          scope := "sistema tributario",
          quote := "1. Todos contribuirán al sostenimiento de los gastos públicos de acuerdo con su capacidad económica mediante un sistema tributario justo inspirado en los principios de igualdad y progresividad que, en ningún caso, tendrá alcance confiscatorio."
        }
      ]
    },
    {
      loc := ⟨CE.«a31», "2", some 1⟩,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos (gasto público)",
          what := "realizar una asignación equitativa de los recursos públicos y responder en su programación y ejecución a los criterios de eficiencia y economía",
          quote := "2. El gasto público realizará una asignación equitativa de los recursos públicos, y su programación y ejecución responderán a los criterios de eficiencia y economía."
        }
      ]
    },
    {
      loc := ⟨CE.«a31», "3", some 2⟩,
      rules := [
        {
          kind := .prohibition,
          who := "Los poderes públicos",
          what := "sólo podrán establecerse prestaciones personales o patrimoniales de carácter público con arreglo a la ley (reserva de ley)",
          cond := ["con arreglo a la ley"],
          scope := "prestaciones personales o patrimoniales de carácter público",
          quote := "3. Sólo podrán establecerse prestaciones personales o patrimoniales de carácter público con arreglo a la ley."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a31_ok : cov_a31.ok = true := by decide +kernel
theorem cov_a31_complete : cov_a31.complete = true := by decide +kernel

/-- Artículo 32 (`BOE-A-1978-31229/a32`) -/
noncomputable def cov_a32 : Coverage := {
  sec := CE.«a32»,
  items := [
    {
      loc := ⟨CE.«a32», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "El hombre y la mujer tienen derecho a contraer matrimonio con plena igualdad jurídica.",
          quote := "1. El hombre y la mujer tienen derecho a contraer matrimonio con plena igualdad jurídica."
        }
      ]
    },
    {
      loc := ⟨CE.«a32», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley regulará las formas de matrimonio, la edad y capacidad para contraerlo, los derechos y deberes de los cónyuges, las causas de separación y disolución y sus efectos.",
          quote := "2. La ley regulará las formas de matrimonio, la edad y capacidad para contraerlo, los derechos y deberes de los cónyuges, las causas de separación y disolución y sus efectos."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a32_ok : cov_a32.ok = true := by decide +kernel
theorem cov_a32_complete : cov_a32.complete = true := by decide +kernel

/-- Artículo 33 (`BOE-A-1978-31229/a33`) -/
noncomputable def cov_a33 : Coverage := {
  sec := CE.«a33»,
  items := [
    {
      loc := ⟨CE.«a33», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "Se reconoce el derecho a la propiedad privada y a la herencia.",
          quote := "1. Se reconoce el derecho a la propiedad privada y a la herencia."
        }
      ]
    },
    {
      loc := ⟨CE.«a33», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "La función social de estos derechos delimitará su contenido, de acuerdo con las leyes.",
          quote := "2. La función social de estos derechos delimitará su contenido, de acuerdo con las leyes."
        }
      ]
    },
    {
      loc := ⟨CE.«a33», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Todas las personas",
          what := "Nadie podrá ser privado de sus bienes y derechos sino por causa justificada de utilidad pública o interés social, mediante la correspondiente indemnización y de conformidad con...",
          quote := "3. Nadie podrá ser privado de sus bienes y derechos sino por causa justificada de utilidad pública o interés social, mediante la correspondiente indemnización y de conformidad con lo dispuesto por las leyes."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a33_ok : cov_a33.ok = true := by decide +kernel
theorem cov_a33_complete : cov_a33.complete = true := by decide +kernel

/-- Artículo 34 (`BOE-A-1978-31229/a34`) -/
noncomputable def cov_a34 : Coverage := {
  sec := CE.«a34»,
  items := [
    {
      loc := ⟨CE.«a34», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "El legislador (la ley)",
          what := "Se reconoce el derecho de fundación para fines de interés general, con arreglo a la ley.",
          quote := "1. Se reconoce el derecho de fundación para fines de interés general, con arreglo a la ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a34», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "",
          what := "Regirá también para las fundaciones lo dispuesto en los apartados 2 y 4 del artículo 22.",
          refs := [⟨CE.«a22», "2", some 1⟩, ⟨CE.«a22», "4", some 3⟩],
          quote := "2. Regirá también para las fundaciones lo dispuesto en los apartados 2 y 4 del artículo 22."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a34_ok : cov_a34.ok = true := by decide +kernel
theorem cov_a34_complete : cov_a34.complete = true := by decide +kernel

/-- Artículo 35 (`BOE-A-1978-31229/a35`) -/
noncomputable def cov_a35 : Coverage := {
  sec := CE.«a35»,
  items := [
    {
      loc := ⟨CE.«a35», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los españoles",
          what := "Todos los españoles tienen el deber de trabajar y el derecho al trabajo, a la libre elección de profesión u oficio, a la promoción a través del trabajo y a una remuneración sufi...",
          quote := "1. Todos los españoles tienen el deber de trabajar y el derecho al trabajo, a la libre elección de profesión u oficio, a la promoción a través del trabajo y a una remuneración suficiente para satisfacer sus necesidades y las de su familia, sin que en ningún caso pueda hacerse discriminación por razón de sexo."
        }
      ]
    },
    {
      loc := ⟨CE.«a35», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley regulará un estatuto de los trabajadores.",
          quote := "2. La ley regulará un estatuto de los trabajadores."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a35_ok : cov_a35.ok = true := by decide +kernel
theorem cov_a35_complete : cov_a35.complete = true := by decide +kernel

/-- Artículo 36 (`BOE-A-1978-31229/a36`) -/
noncomputable def cov_a36 : Coverage := {
  sec := CE.«a36»,
  items := [
    {
      loc := ⟨CE.«a36», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley regulará las peculiaridades propias del régimen jurídico de los Colegios Profesionales y el ejercicio de las profesiones tituladas. La estructura interna y el funcionamie...",
          quote := "La ley regulará las peculiaridades propias del régimen jurídico de los Colegios Profesionales y el ejercicio de las profesiones tituladas. La estructura interna y el funcionamiento de los Colegios deberán ser democráticos."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a36_ok : cov_a36.ok = true := by decide +kernel
theorem cov_a36_complete : cov_a36.complete = true := by decide +kernel

/-- Artículo 37 (`BOE-A-1978-31229/a37`) -/
noncomputable def cov_a37 : Coverage := {
  sec := CE.«a37»,
  items := [
    {
      loc := ⟨CE.«a37», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El legislador (la ley)",
          what := "La ley garantizará el derecho a la negociación colectiva laboral entre los representantes de los trabajadores y empresarios, así como la fuerza vinculante de los convenios.",
          quote := "1. La ley garantizará el derecho a la negociación colectiva laboral entre los representantes de los trabajadores y empresarios, así como la fuerza vinculante de los convenios."
        }
      ]
    },
    {
      loc := ⟨CE.«a37», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "El legislador (la ley)",
          what := "Se reconoce el derecho de los trabajadores y empresarios a adoptar medidas de conflicto colectivo. La ley que regule el ejercicio de este derecho, sin perjuicio de las limitacio...",
          exc := ["sin perjuicio de las limitaciones que puedan establecer, incluirá las garantías precisas para asegurar el f"],
          quote := "2. Se reconoce el derecho de los trabajadores y empresarios a adoptar medidas de conflicto colectivo. La ley que regule el ejercicio de este derecho, sin perjuicio de las limitaciones que puedan establecer, incluirá las garantías precisas para asegurar el funcionamiento de los servicios esenciales de la comunidad."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a37_ok : cov_a37.ok = true := by decide +kernel
theorem cov_a37_complete : cov_a37.complete = true := by decide +kernel

/-- Artículo 38 (`BOE-A-1978-31229/a38`) -/
noncomputable def cov_a38 : Coverage := {
  sec := CE.«a38»,
  items := [
    {
      loc := ⟨CE.«a38», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los poderes públicos",
          what := "Se reconoce la libertad de empresa en el marco de la economía de mercado. Los poderes públicos garantizan y protegen su ejercicio y la defensa de la productividad, de acuerdo co...",
          quote := "Se reconoce la libertad de empresa en el marco de la economía de mercado. Los poderes públicos garantizan y protegen su ejercicio y la defensa de la productividad, de acuerdo con las exigencias de la economía general y, en su caso, de la planificación."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a38_ok : cov_a38.ok = true := by decide +kernel
theorem cov_a38_complete : cov_a38.complete = true := by decide +kernel

/-- Artículo 39 (`BOE-A-1978-31229/a39`) -/
noncomputable def cov_a39 : Coverage := {
  sec := CE.«a39»,
  items := [
    {
      loc := ⟨CE.«a39», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos aseguran la protección social, económica y jurídica de la familia.",
          quote := "1. Los poderes públicos aseguran la protección social, económica y jurídica de la familia."
        }
      ]
    },
    {
      loc := ⟨CE.«a39», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos aseguran, asimismo, la protección integral de los hijos, iguales éstos ante la ley con independencia de su filiación, y de las madres, cualquiera que sea su...",
          quote := "2. Los poderes públicos aseguran, asimismo, la protección integral de los hijos, iguales éstos ante la ley con independencia de su filiación, y de las madres, cualquiera que sea su estado civil. La ley posibilitará la investigación de la paternidad."
        }
      ]
    },
    {
      loc := ⟨CE.«a39», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los padres",
          what := "Los padres deben prestar asistencia de todo orden a los hijos habidos dentro o fuera del matrimonio, durante su minoría de edad y en los demás casos en que legalmente proceda.",
          quote := "3. Los padres deben prestar asistencia de todo orden a los hijos habidos dentro o fuera del matrimonio, durante su minoría de edad y en los demás casos en que legalmente proceda."
        }
      ]
    },
    {
      loc := ⟨CE.«a39», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "Los niños gozarán de la protección prevista en los acuerdos internacionales que velan por sus derechos.",
          quote := "4. Los niños gozarán de la protección prevista en los acuerdos internacionales que velan por sus derechos."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a39_ok : cov_a39.ok = true := by decide +kernel
theorem cov_a39_complete : cov_a39.complete = true := by decide +kernel

/-- Artículo 40 (`BOE-A-1978-31229/a40`) -/
noncomputable def cov_a40 : Coverage := {
  sec := CE.«a40»,
  items := [
    {
      loc := ⟨CE.«a40», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos promoverán las condiciones favorables para el progreso social y económico y para una distribución de la renta regional y personal más equitativa, en el marc...",
          quote := "1. Los poderes públicos promoverán las condiciones favorables para el progreso social y económico y para una distribución de la renta regional y personal más equitativa, en el marco de una política de estabilidad económica. De manera especial realizarán una política orientada al pleno empleo."
        }
      ]
    },
    {
      loc := ⟨CE.«a40», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Asimismo, los poderes públicos fomentarán una política que garantice la formación y readaptación profesionales; velarán por la seguridad e higiene en el trabajo y garantizarán e...",
          quote := "2. Asimismo, los poderes públicos fomentarán una política que garantice la formación y readaptación profesionales; velarán por la seguridad e higiene en el trabajo y garantizarán el descanso necesario, mediante la limitación de la jornada laboral, las vacaciones periódicas retribuidas y la promoción de centros adecuados."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a40_ok : cov_a40.ok = true := by decide +kernel
theorem cov_a40_complete : cov_a40.complete = true := by decide +kernel

/-- Artículo 41 (`BOE-A-1978-31229/a41`) -/
noncomputable def cov_a41 : Coverage := {
  sec := CE.«a41»,
  items := [
    {
      loc := ⟨CE.«a41», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos mantendrán un régimen público de Seguridad Social para todos los ciudadanos, que garantice la asistencia y prestaciones sociales suficientes ante situacione...",
          cond := ["en caso de desempleo"],
          quote := "Los poderes públicos mantendrán un régimen público de Seguridad Social para todos los ciudadanos, que garantice la asistencia y prestaciones sociales suficientes ante situaciones de necesidad, especialmente en caso de desempleo. La asistencia y prestaciones complementarias serán libres."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a41_ok : cov_a41.ok = true := by decide +kernel
theorem cov_a41_complete : cov_a41.complete = true := by decide +kernel

/-- Artículo 42 (`BOE-A-1978-31229/a42`) -/
noncomputable def cov_a42 : Coverage := {
  sec := CE.«a42»,
  items := [
    {
      loc := ⟨CE.«a42», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Estado",
          what := "El Estado velará especialmente por la salvaguardia de los derechos económicos y sociales de los trabajadores españoles en el extranjero y orientará su política hacia su retorno.",
          quote := "El Estado velará especialmente por la salvaguardia de los derechos económicos y sociales de los trabajadores españoles en el extranjero y orientará su política hacia su retorno."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a42_ok : cov_a42.ok = true := by decide +kernel
theorem cov_a42_complete : cov_a42.complete = true := by decide +kernel

/-- Artículo 43 (`BOE-A-1978-31229/a43`) -/
noncomputable def cov_a43 : Coverage := {
  sec := CE.«a43»,
  items := [
    {
      loc := ⟨CE.«a43», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "Se reconoce el derecho a la protección de la salud.",
          quote := "1. Se reconoce el derecho a la protección de la salud."
        }
      ]
    },
    {
      loc := ⟨CE.«a43», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Los poderes públicos",
          what := "Compete a los poderes públicos organizar y tutelar la salud pública a través de medidas preventivas y de las prestaciones y servicios necesarios. La ley establecerá los derechos...",
          quote := "2. Compete a los poderes públicos organizar y tutelar la salud pública a través de medidas preventivas y de las prestaciones y servicios necesarios. La ley establecerá los derechos y deberes de todos al respecto."
        }
      ]
    },
    {
      loc := ⟨CE.«a43», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos fomentarán la educación sanitaria, la educación física y el deporte. Asimismo facilitarán la adecuada utilización del ocio.",
          quote := "3. Los poderes públicos fomentarán la educación sanitaria, la educación física y el deporte. Asimismo facilitarán la adecuada utilización del ocio."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a43_ok : cov_a43.ok = true := by decide +kernel
theorem cov_a43_complete : cov_a43.complete = true := by decide +kernel

/-- Artículo 44 (`BOE-A-1978-31229/a44`) -/
noncomputable def cov_a44 : Coverage := {
  sec := CE.«a44»,
  items := [
    {
      loc := ⟨CE.«a44», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los poderes públicos",
          what := "Los poderes públicos promoverán y tutelarán el acceso a la cultura, a la que todos tienen derecho.",
          quote := "1. Los poderes públicos promoverán y tutelarán el acceso a la cultura, a la que todos tienen derecho."
        }
      ]
    },
    {
      loc := ⟨CE.«a44», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos promoverán la ciencia y la investigación científica y técnica en beneficio del interés general.",
          quote := "2. Los poderes públicos promoverán la ciencia y la investigación científica y técnica en beneficio del interés general."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a44_ok : cov_a44.ok = true := by decide +kernel
theorem cov_a44_complete : cov_a44.complete = true := by decide +kernel

/-- Artículo 45 (`BOE-A-1978-31229/a45`) -/
noncomputable def cov_a45 : Coverage := {
  sec := CE.«a45»,
  items := [
    {
      loc := ⟨CE.«a45», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Todas las personas",
          what := "Todos tienen el derecho a disfrutar de un medio ambiente adecuado para el desarrollo de la persona, así como el deber de conservarlo.",
          quote := "1. Todos tienen el derecho a disfrutar de un medio ambiente adecuado para el desarrollo de la persona, así como el deber de conservarlo."
        }
      ]
    },
    {
      loc := ⟨CE.«a45», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos velarán por la utilización racional de todos los recursos naturales, con el fin de proteger y mejorar la calidad de la vida y defender y restaurar el medio...",
          quote := "2. Los poderes públicos velarán por la utilización racional de todos los recursos naturales, con el fin de proteger y mejorar la calidad de la vida y defender y restaurar el medio ambiente, apoyándose en la indispensable solidaridad colectiva."
        }
      ]
    },
    {
      loc := ⟨CE.«a45», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El legislador (la ley)",
          what := "Para quienes violen lo dispuesto en el apartado anterior, en los términos que la ley fije se establecerán sanciones penales o, en su caso, administrativas, así como la obligació...",
          quote := "3. Para quienes violen lo dispuesto en el apartado anterior, en los términos que la ley fije se establecerán sanciones penales o, en su caso, administrativas, así como la obligación de reparar el daño causado."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a45_ok : cov_a45.ok = true := by decide +kernel
theorem cov_a45_complete : cov_a45.complete = true := by decide +kernel

/-- Artículo 46 (`BOE-A-1978-31229/a46`) -/
noncomputable def cov_a46 : Coverage := {
  sec := CE.«a46»,
  items := [
    {
      loc := ⟨CE.«a46», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos garantizarán la conservación y promoverán el enriquecimiento del patrimonio histórico, cultural y artístico de los pueblos de España y de los bienes que lo...",
          quote := "Los poderes públicos garantizarán la conservación y promoverán el enriquecimiento del patrimonio histórico, cultural y artístico de los pueblos de España y de los bienes que lo integran, cualquiera que sea su régimen jurídico y su titularidad. La ley penal sancionará los atentados contra este patrimonio."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a46_ok : cov_a46.ok = true := by decide +kernel
theorem cov_a46_complete : cov_a46.complete = true := by decide +kernel

/-- Artículo 47 (`BOE-A-1978-31229/a47`) -/
noncomputable def cov_a47 : Coverage := {
  sec := CE.«a47»,
  items := [
    {
      loc := ⟨CE.«a47», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los españoles",
          what := "Todos los españoles tienen derecho a disfrutar de una vivienda digna y adecuada. Los poderes públicos promoverán las condiciones necesarias y establecerán las normas pertinentes...",
          quote := "Todos los españoles tienen derecho a disfrutar de una vivienda digna y adecuada. Los poderes públicos promoverán las condiciones necesarias y establecerán las normas pertinentes para hacer efectivo este derecho, regulando la utilización del suelo de acuerdo con el interés general para impedir la especulación. La comunidad participará en las plusvalías que genere la acción urbanística de los entes públicos."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a47_ok : cov_a47.ok = true := by decide +kernel
theorem cov_a47_complete : cov_a47.complete = true := by decide +kernel

/-- Artículo 48 (`BOE-A-1978-31229/a48`) -/
noncomputable def cov_a48 : Coverage := {
  sec := CE.«a48»,
  items := [
    {
      loc := ⟨CE.«a48», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos promoverán las condiciones para la participación libre y eficaz de la juventud en el desarrollo político, social, económico y cultural.",
          quote := "Los poderes públicos promoverán las condiciones para la participación libre y eficaz de la juventud en el desarrollo político, social, económico y cultural."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a48_ok : cov_a48.ok = true := by decide +kernel
theorem cov_a48_complete : cov_a48.complete = true := by decide +kernel

/-- Artículo 49 (`BOE-A-1978-31229/a49`) [curated Hohfeldian rules] -/
noncomputable def cov_a49 : Coverage := {
  sec := CE.«a49»,
  items := [
    {
      loc := ⟨CE.«a49», "1", some 0⟩,
      rules := [
        {
          kind := .right,
          who := "Las personas con discapacidad",
          what := "ejercen los derechos previstos en el Título I en condiciones de libertad e igualdad reales y efectivas, regulándose por ley la protección especial necesaria",
          scope := "Título I (reforma constitucional de 15 de febrero de 2024)",
          quote := "1. Las personas con discapacidad ejercen los derechos previstos en este Título en condiciones de libertad e igualdad reales y efectivas. Se regulará por ley la protección especial que sea necesaria para dicho ejercicio."
        }
      ]
    },
    {
      loc := ⟨CE.«a49», "2", some 1⟩,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "impulsarán políticas que garanticen la plena autonomía personal e inclusión social en entornos universalmente accesibles, fomentarán la participación de sus organizaciones y atenderán particularmente a mujeres y menores con discapacidad",
          quote := "2. Los poderes públicos impulsarán las políticas que garanticen la plena autonomía personal y la inclusión social de las personas con discapacidad, en entornos universalmente accesibles. Asimismo, fomentarán la participación de sus organizaciones, en los términos que la ley establezca. Se atenderán particularmente las necesidades específicas de las mujeres y los menores con discapacidad."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a49_ok : cov_a49.ok = true := by decide +kernel
theorem cov_a49_complete : cov_a49.complete = true := by decide +kernel

/-- Artículo 50 (`BOE-A-1978-31229/a50`) -/
noncomputable def cov_a50 : Coverage := {
  sec := CE.«a50»,
  items := [
    {
      loc := ⟨CE.«a50», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos garantizarán, mediante pensiones adecuadas y periódicamente actualizadas, la suficiencia económica a los ciudadanos durante la tercera edad. Asimismo, y con...",
          quote := "Los poderes públicos garantizarán, mediante pensiones adecuadas y periódicamente actualizadas, la suficiencia económica a los ciudadanos durante la tercera edad. Asimismo, y con independencia de las obligaciones familiares, promoverán su bienestar mediante un sistema de servicios sociales que atenderán sus problemas específicos de salud, vivienda, cultura y ocio."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a50_ok : cov_a50.ok = true := by decide +kernel
theorem cov_a50_complete : cov_a50.complete = true := by decide +kernel

/-- Artículo 51 (`BOE-A-1978-31229/a51`) -/
noncomputable def cov_a51 : Coverage := {
  sec := CE.«a51»,
  items := [
    {
      loc := ⟨CE.«a51», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos garantizarán la defensa de los consumidores y usuarios, protegiendo, mediante procedimientos eficaces, la seguridad, la salud y los legítimos intereses econ...",
          quote := "1. Los poderes públicos garantizarán la defensa de los consumidores y usuarios, protegiendo, mediante procedimientos eficaces, la seguridad, la salud y los legítimos intereses económicos de los mismos."
        }
      ]
    },
    {
      loc := ⟨CE.«a51», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos promoverán la información y la educación de los consumidores y usuarios, fomentarán sus organizaciones y oirán a éstas en las cuestiones que puedan afectar...",
          quote := "2. Los poderes públicos promoverán la información y la educación de los consumidores y usuarios, fomentarán sus organizaciones y oirán a éstas en las cuestiones que puedan afectar a aquéllos, en los términos que la ley establezca."
        }
      ]
    },
    {
      loc := ⟨CE.«a51», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "En el marco de lo dispuesto por los apartados anteriores, la ley regulará el comercio interior y el régimen de autorización de productos comerciales.",
          quote := "3. En el marco de lo dispuesto por los apartados anteriores, la ley regulará el comercio interior y el régimen de autorización de productos comerciales."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a51_ok : cov_a51.ok = true := by decide +kernel
theorem cov_a51_complete : cov_a51.complete = true := by decide +kernel

/-- Artículo 52 (`BOE-A-1978-31229/a52`) -/
noncomputable def cov_a52 : Coverage := {
  sec := CE.«a52»,
  items := [
    {
      loc := ⟨CE.«a52», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley regulará las organizaciones profesionales que contribuyan a la defensa de los intereses económicos que les sean propios. Su estructura interna y funcionamiento deberán se...",
          quote := "La ley regulará las organizaciones profesionales que contribuyan a la defensa de los intereses económicos que les sean propios. Su estructura interna y funcionamiento deberán ser democráticos."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a52_ok : cov_a52.ok = true := by decide +kernel
theorem cov_a52_complete : cov_a52.complete = true := by decide +kernel

/-- Artículo 53 (`BOE-A-1978-31229/a53`) [curated Hohfeldian rules] -/
noncomputable def cov_a53 : Coverage := {
  sec := CE.«a53»,
  items := [
    {
      loc := ⟨CE.«a53», "1", some 0⟩,
      rules := [
        {
          kind := .duty,
          who := "Todos los poderes públicos",
          what := "quedan vinculados por los derechos y libertades del Capítulo segundo del Título I; su ejercicio solo puede regularse por ley respetando su contenido esencial",
          scope := "Capítulo segundo del Título I",
          refs := [⟨CE.«a161», "1/a", some 1⟩],
          quote := "1. Los derechos y libertades reconocidos en el Capítulo segundo del presente Título vinculan a todos los poderes públicos. Sólo por ley, que en todo caso deberá respetar su contenido esencial, podrá regularse el ejercicio de tales derechos y libertades, que se tutelarán de acuerdo con lo previsto en el artículo 161, 1, a)."
        }
      ]
    },
    {
      loc := ⟨CE.«a53», "2", some 1⟩,
      rules := [
        {
          kind := .right,
          who := "Cualquier ciudadano",
          what := "podrá recabar la tutela de las libertades y derechos del artículo 14 y Sección 1.ª del Capítulo II ante los Tribunales ordinarios por procedimiento preferente y sumario y, en su caso, mediante recurso de amparo ante el Tribunal Constitucional (aplicable también a la objeción de conciencia del artículo 30)",
          refs := [⟨CE.«a14», "", none⟩, ⟨CE.«a30», "", none⟩],
          quote := "2. Cualquier ciudadano podrá recabar la tutela de las libertades y derechos reconocidos en el artículo 14 y la Sección primera del Capítulo segundo ante los Tribunales ordinarios por un procedimiento basado en los principios de preferencia y sumariedad y, en su caso, a través del recurso de amparo ante el Tribunal Constitucional. Este último recurso será aplicable a la objeción de conciencia reconocida en el artículo 30."
        }
      ]
    },
    {
      loc := ⟨CE.«a53», "3", some 2⟩,
      rules := [
        {
          kind := .effect,
          who := "legislación positiva, práctica judicial y poderes públicos",
          what := "serán informados por los principios rectores del Capítulo tercero del Título I, que solo podrán alegarse ante la Jurisdicción ordinaria conforme a las leyes que los desarrollen",
          scope := "Capítulo tercero del Título I",
          quote := "3. El reconocimiento, el respeto y la protección de los principios reconocidos en el Capítulo tercero informarán la legislación positiva, la práctica judicial y la actuación de los poderes públicos. Sólo podrán ser alegados ante la Jurisdicción ordinaria de acuerdo con lo que dispongan las leyes que los desarrollen."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a53_ok : cov_a53.ok = true := by decide +kernel
theorem cov_a53_complete : cov_a53.complete = true := by decide +kernel

/-- Artículo 54 (`BOE-A-1978-31229/a54`) -/
noncomputable def cov_a54 : Coverage := {
  sec := CE.«a54»,
  items := [
    {
      loc := ⟨CE.«a54», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "Una ley orgánica regulará la institución del Defensor del Pueblo, como alto comisionado de las Cortes Generales, designado por éstas para la defensa de los derechos comprendidos...",
          quote := "Una ley orgánica regulará la institución del Defensor del Pueblo, como alto comisionado de las Cortes Generales, designado por éstas para la defensa de los derechos comprendidos en este Título, a cuyo efecto podrá supervisar la actividad de la Administración, dando cuenta a las Cortes Generales."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a54_ok : cov_a54.ok = true := by decide +kernel
theorem cov_a54_complete : cov_a54.complete = true := by decide +kernel

/-- Artículo 55 (`BOE-A-1978-31229/a55`) -/
noncomputable def cov_a55 : Coverage := {
  sec := CE.«a55»,
  items := [
    {
      loc := ⟨CE.«a55», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Los derechos reconocidos en los artículos 17, 18, apartados 2 y 3, artículos 19, 20, apartados 1, a) y d), y 5, artículos 21, 28, apartado 2, y artículo 37, apartado 2, podrán s...",
          cond := ["cuando se acuerde la declaración del estado de excepción o de sitio en los términos pre"],
          refs := [⟨CE.«a17», "3", some 2⟩, ⟨CE.«a19», "", none⟩, ⟨CE.«a21», "", none⟩, ⟨CE.«a37», "2", some 1⟩],
          quote := "1. Los derechos reconocidos en los artículos 17, 18, apartados 2 y 3, artículos 19, 20, apartados 1, a) y d), y 5, artículos 21, 28, apartado 2, y artículo 37, apartado 2, podrán ser suspendidos cuando se acuerde la declaración del estado de excepción o de sitio en los términos previstos en la Constitución. Se exceptúa de lo establecido anteriormente el apartado 3 del artículo 17 para el supuesto de declaración de estado de excepción."
        }
      ]
    },
    {
      loc := ⟨CE.«a55», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Cortes Generales (ley orgánica)",
          what := "Una ley orgánica podrá determinar la forma y los casos en los que, de forma individual y con la necesaria intervención judicial y el adecuado control parlamentario, los derechos...",
          refs := [⟨CE.«a17», "2", some 1⟩],
          quote := "2. Una ley orgánica podrá determinar la forma y los casos en los que, de forma individual y con la necesaria intervención judicial y el adecuado control parlamentario, los derechos reconocidos en los artículos 17, apartado 2, y 18, apartados 2 y 3, pueden ser suspendidos para personas determinadas, en relación con las investigaciones correspondientes a la actuación de bandas armadas o elementos terroristas."
        },
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "La utilización injustificada o abusiva de las facultades reconocidas en dicha ley orgánica producirá responsabilidad penal, como violación de los derechos y libertades reconocid...",
          quote := "La utilización injustificada o abusiva de las facultades reconocidas en dicha ley orgánica producirá responsabilidad penal, como violación de los derechos y libertades reconocidos por las leyes."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a55_ok : cov_a55.ok = true := by decide +kernel
theorem cov_a55_complete : cov_a55.complete = true := by decide +kernel

/-- Artículo 56 (`BOE-A-1978-31229/a56`) -/
noncomputable def cov_a56 : Coverage := {
  sec := CE.«a56»,
  items := [
    {
      loc := ⟨CE.«a56», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "El Rey",
          what := "El Rey es el Jefe del Estado, símbolo de su unidad y permanencia, arbitra y modera el funcionamiento regular de las instituciones, asume la más alta representación del Estado es...",
          quote := "1. El Rey es el Jefe del Estado, símbolo de su unidad y permanencia, arbitra y modera el funcionamiento regular de las instituciones, asume la más alta representación del Estado español en las relaciones internacionales, especialmente con las naciones de su comunidad histórica, y ejerce las funciones que le atribuyen expresamente la Constitución y las leyes."
        }
      ]
    },
    {
      loc := ⟨CE.«a56», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "La Corona",
          what := "Su título es el de Rey de España y podrá utilizar los demás que correspondan a la Corona.",
          quote := "2. Su título es el de Rey de España y podrá utilizar los demás que correspondan a la Corona."
        }
      ]
    },
    {
      loc := ⟨CE.«a56», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "La persona del Rey es inviolable y no está sujeta a responsabilidad. Sus actos estarán siempre refrendados en la forma establecida en el artículo 64, careciendo de validez sin d...",
          exc := ["salvo lo dispuesto en el artículo 65, 2"],
          refs := [⟨CE.«a64», "", none⟩, ⟨CE.«a65», "", none⟩],
          quote := "3. La persona del Rey es inviolable y no está sujeta a responsabilidad. Sus actos estarán siempre refrendados en la forma establecida en el artículo 64, careciendo de validez sin dicho refrendo, salvo lo dispuesto en el artículo 65, 2."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a56_ok : cov_a56.ok = true := by decide +kernel
theorem cov_a56_complete : cov_a56.complete = true := by decide +kernel

/-- Artículo 57 (`BOE-A-1978-31229/a57`) -/
noncomputable def cov_a57 : Coverage := {
  sec := CE.«a57»,
  items := [
    {
      loc := ⟨CE.«a57», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "La Corona",
          what := "La Corona de España es hereditaria en los sucesores de S. M. Don Juan Carlos I de Borbón, legítimo heredero de la dinastía histórica. La sucesión en el trono seguirá el orden re...",
          quote := "1. La Corona de España es hereditaria en los sucesores de S. M. Don Juan Carlos I de Borbón, legítimo heredero de la dinastía histórica. La sucesión en el trono seguirá el orden regular de primogenitura y representación, siendo preferida siempre la línea anterior a las posteriores; en la misma línea, el grado más próximo al más remoto; en el mismo grado, el varón a la mujer, y en el mismo sexo, la persona de más edad a la de menos."
        }
      ]
    },
    {
      loc := ⟨CE.«a57», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El Príncipe heredero",
          what := "El Príncipe heredero, desde su nacimiento o desde que se produzca el hecho que origine el llamamiento, tendrá la dignidad de Príncipe de Asturias y los demás títulos vinculados...",
          quote := "2. El Príncipe heredero, desde su nacimiento o desde que se produzca el hecho que origine el llamamiento, tendrá la dignidad de Príncipe de Asturias y los demás títulos vinculados tradicionalmente al sucesor de la Corona de España."
        }
      ]
    },
    {
      loc := ⟨CE.«a57», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cortes Generales",
          what := "Extinguidas todas las líneas llamadas en Derecho, las Cortes Generales proveerán a la sucesión en la Corona en la forma que más convenga a los intereses de España.",
          quote := "3. Extinguidas todas las líneas llamadas en Derecho, las Cortes Generales proveerán a la sucesión en la Corona en la forma que más convenga a los intereses de España."
        }
      ]
    },
    {
      loc := ⟨CE.«a57», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "Las Cortes Generales",
          what := "Aquellas personas que teniendo derecho a la sucesión en el trono contrajeren matrimonio contra la expresa prohibición del Rey y de las Cortes Generales, quedarán excluidas en la...",
          quote := "4. Aquellas personas que teniendo derecho a la sucesión en el trono contrajeren matrimonio contra la expresa prohibición del Rey y de las Cortes Generales, quedarán excluidas en la sucesión a la Corona por sí y sus descendientes."
        }
      ]
    },
    {
      loc := ⟨CE.«a57», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "La Corona",
          what := "Las abdicaciones y renuncias y cualquier duda de hecho o de derecho que ocurra en el orden de sucesión a la Corona se resolverán por una ley orgánica.",
          quote := "5. Las abdicaciones y renuncias y cualquier duda de hecho o de derecho que ocurra en el orden de sucesión a la Corona se resolverán por una ley orgánica."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a57_ok : cov_a57.ok = true := by decide +kernel
theorem cov_a57_complete : cov_a57.complete = true := by decide +kernel

/-- Artículo 58 (`BOE-A-1978-31229/a58`) -/
noncomputable def cov_a58 : Coverage := {
  sec := CE.«a58»,
  items := [
    {
      loc := ⟨CE.«a58», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "La Regencia",
          what := "La Reina consorte o el consorte de la Reina no podrán asumir funciones constitucionales, salvo lo dispuesto para la Regencia.",
          exc := ["salvo lo dispuesto para la Regencia"],
          quote := "La Reina consorte o el consorte de la Reina no podrán asumir funciones constitucionales, salvo lo dispuesto para la Regencia."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a58_ok : cov_a58.ok = true := by decide +kernel
theorem cov_a58_complete : cov_a58.complete = true := by decide +kernel

/-- Artículo 59 (`BOE-A-1978-31229/a59`) -/
noncomputable def cov_a59 : Coverage := {
  sec := CE.«a59»,
  items := [
    {
      loc := ⟨CE.«a59», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El Rey",
          what := "Cuando el Rey fuere menor de edad, el padre o la madre del Rey y, en su defecto, el pariente mayor de edad más próximo a suceder en la Corona, según el orden establecido en la C...",
          cond := ["Cuando el Rey fuere menor de edad"],
          quote := "1. Cuando el Rey fuere menor de edad, el padre o la madre del Rey y, en su defecto, el pariente mayor de edad más próximo a suceder en la Corona, según el orden establecido en la Constitución, entrará a ejercer inmediatamente la Regencia y la ejercerá durante el tiempo de la minoría de edad del Rey."
        }
      ]
    },
    {
      loc := ⟨CE.«a59», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El Rey",
          what := "Si el Rey se inhabilitare para el ejercicio de su autoridad y la imposibilidad fuere reconocida por las Cortes Generales, entrará a ejercer inmediatamente la Regencia el Príncip...",
          quote := "2. Si el Rey se inhabilitare para el ejercicio de su autoridad y la imposibilidad fuere reconocida por las Cortes Generales, entrará a ejercer inmediatamente la Regencia el Príncipe heredero de la Corona, si fuere mayor de edad. Si no lo fuere, se procederá de la manera prevista en el apartado anterior, hasta que el Príncipe heredero alcance la mayoría de edad."
        }
      ]
    },
    {
      loc := ⟨CE.«a59», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "La Regencia",
          what := "Si no hubiere ninguna persona a quien corresponda la Regencia, ésta será nombrada por las Cortes Generales, y se compondrá de una, tres o cinco personas.",
          quote := "3. Si no hubiere ninguna persona a quien corresponda la Regencia, ésta será nombrada por las Cortes Generales, y se compondrá de una, tres o cinco personas."
        }
      ]
    },
    {
      loc := ⟨CE.«a59», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "La Regencia",
          what := "Para ejercer la Regencia es preciso ser español y mayor de edad.",
          quote := "4. Para ejercer la Regencia es preciso ser español y mayor de edad."
        }
      ]
    },
    {
      loc := ⟨CE.«a59», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "La Regencia",
          what := "La Regencia se ejercerá por mandato constitucional y siempre en nombre del Rey.",
          quote := "5. La Regencia se ejercerá por mandato constitucional y siempre en nombre del Rey."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a59_ok : cov_a59.ok = true := by decide +kernel
theorem cov_a59_complete : cov_a59.complete = true := by decide +kernel

/-- Artículo 60 (`BOE-A-1978-31229/a60`) -/
noncomputable def cov_a60 : Coverage := {
  sec := CE.«a60»,
  items := [
    {
      loc := ⟨CE.«a60», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El Rey",
          what := "Será tutor del Rey menor la persona que en su testamento hubiese nombrado el Rey difunto, siempre que sea mayor de edad y español de nacimiento; si no lo hubiese nombrado, será...",
          cond := ["siempre que sea mayor de edad y español de nacimiento"],
          quote := "1. Será tutor del Rey menor la persona que en su testamento hubiese nombrado el Rey difunto, siempre que sea mayor de edad y español de nacimiento; si no lo hubiese nombrado, será tutor el padre o la madre mientras permanezcan viudos. En su defecto, lo nombrarán las Cortes Generales, pero no podrán acumularse los cargos de Regente y de tutor sino en el padre, madre o ascendientes directos del Rey."
        }
      ]
    },
    {
      loc := ⟨CE.«a60», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "",
          what := "El ejercicio de la tutela es también incompatible con el de todo cargo o representación política.",
          quote := "2. El ejercicio de la tutela es también incompatible con el de todo cargo o representación política."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a60_ok : cov_a60.ok = true := by decide +kernel
theorem cov_a60_complete : cov_a60.complete = true := by decide +kernel

/-- Artículo 61 (`BOE-A-1978-31229/a61`) -/
noncomputable def cov_a61 : Coverage := {
  sec := CE.«a61»,
  items := [
    {
      loc := ⟨CE.«a61», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Rey",
          what := "El Rey, al ser proclamado ante las Cortes Generales, prestará juramento de desempeñar fielmente sus funciones, guardar y hacer guardar la Constitución y las leyes y respetar los...",
          quote := "1. El Rey, al ser proclamado ante las Cortes Generales, prestará juramento de desempeñar fielmente sus funciones, guardar y hacer guardar la Constitución y las leyes y respetar los derechos de los ciudadanos y de las Comunidades Autónomas."
        }
      ]
    },
    {
      loc := ⟨CE.«a61», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Príncipe heredero",
          what := "El Príncipe heredero, al alcanzar la mayoría de edad, y el Regente o Regentes al hacerse cargo de sus funciones, prestarán el mismo juramento, así como el de fidelidad al Rey.",
          quote := "2. El Príncipe heredero, al alcanzar la mayoría de edad, y el Regente o Regentes al hacerse cargo de sus funciones, prestarán el mismo juramento, así como el de fidelidad al Rey."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a61_ok : cov_a61.ok = true := by decide +kernel
theorem cov_a61_complete : cov_a61.complete = true := by decide +kernel

/-- Artículo 62 (`BOE-A-1978-31229/a62`) -/
noncomputable def cov_a62 : Coverage := {
  sec := CE.«a62»,
  items := [
    {
      loc := ⟨CE.«a62», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "Corresponde al Rey:",
          quote := "Corresponde al Rey:"
        }
      ]
    },
    {
      loc := ⟨CE.«a62», "a", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "Sancionar y promulgar las leyes.",
          quote := "a) Sancionar y promulgar las leyes."
        }
      ]
    },
    {
      loc := ⟨CE.«a62», "b", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "Convocar y disolver las Cortes Generales y convocar elecciones en los términos previstos en la Constitución.",
          quote := "b) Convocar y disolver las Cortes Generales y convocar elecciones en los términos previstos en la Constitución."
        }
      ]
    },
    {
      loc := ⟨CE.«a62», "c", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "Convocar a referéndum en los casos previstos en la Constitución.",
          quote := "c) Convocar a referéndum en los casos previstos en la Constitución."
        }
      ]
    },
    {
      loc := ⟨CE.«a62», "d", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "Proponer el candidato a Presidente del Gobierno y, en su caso, nombrarlo, así como poner fin a sus funciones en los términos previstos en la Constitución.",
          quote := "d) Proponer el candidato a Presidente del Gobierno y, en su caso, nombrarlo, así como poner fin a sus funciones en los términos previstos en la Constitución."
        }
      ]
    },
    {
      loc := ⟨CE.«a62», "e", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "Nombrar y separar a los miembros del Gobierno, a propuesta de su Presidente.",
          quote := "e) Nombrar y separar a los miembros del Gobierno, a propuesta de su Presidente."
        }
      ]
    },
    {
      loc := ⟨CE.«a62», "f", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "Expedir los decretos acordados en el Consejo de Ministros, conferir los empleos civiles y militares y conceder honores y distinciones con arreglo a las leyes.",
          quote := "f) Expedir los decretos acordados en el Consejo de Ministros, conferir los empleos civiles y militares y conceder honores y distinciones con arreglo a las leyes."
        }
      ]
    },
    {
      loc := ⟨CE.«a62», "g", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "Ser informado de los asuntos de Estado y presidir, a estos efectos, las sesiones del Consejo de Ministros, cuando lo estime oportuno, a petición del Presidente del Gobierno.",
          cond := ["cuando lo estime oportuno"],
          quote := "g) Ser informado de los asuntos de Estado y presidir, a estos efectos, las sesiones del Consejo de Ministros, cuando lo estime oportuno, a petición del Presidente del Gobierno."
        }
      ]
    },
    {
      loc := ⟨CE.«a62», "h", some 7⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "El mando supremo de las Fuerzas Armadas.",
          quote := "h) El mando supremo de las Fuerzas Armadas."
        }
      ]
    },
    {
      loc := ⟨CE.«a62», "i", some 8⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "Ejercer el derecho de gracia con arreglo a la ley, que no podrá autorizar indultos generales.",
          quote := "i) Ejercer el derecho de gracia con arreglo a la ley, que no podrá autorizar indultos generales."
        }
      ]
    },
    {
      loc := ⟨CE.«a62», "j", some 9⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "El Alto Patronazgo de las Reales Academias.",
          quote := "j) El Alto Patronazgo de las Reales Academias."
        }
      ]
    }
  ],
  worded := [none, some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9]
}
theorem cov_a62_ok : cov_a62.ok = true := by decide +kernel
theorem cov_a62_complete : cov_a62.complete = true := by decide +kernel

/-- Artículo 63 (`BOE-A-1978-31229/a63`) -/
noncomputable def cov_a63 : Coverage := {
  sec := CE.«a63»,
  items := [
    {
      loc := ⟨CE.«a63», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "El Rey acredita a los embajadores y otros representantes diplomáticos. Los representantes extranjeros en España están acreditados ante él.",
          quote := "1. El Rey acredita a los embajadores y otros representantes diplomáticos. Los representantes extranjeros en España están acreditados ante él."
        }
      ]
    },
    {
      loc := ⟨CE.«a63», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "Al Rey corresponde manifestar el consentimiento del Estado para obligarse internacionalmente por medio de tratados, de conformidad con la Constitución y las leyes.",
          quote := "2. Al Rey corresponde manifestar el consentimiento del Estado para obligarse internacionalmente por medio de tratados, de conformidad con la Constitución y las leyes."
        }
      ]
    },
    {
      loc := ⟨CE.«a63», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "Al Rey corresponde, previa autorización de las Cortes Generales, declarar la guerra y hacer la paz.",
          cond := ["previa autorización de las Cortes Generales"],
          quote := "3. Al Rey corresponde, previa autorización de las Cortes Generales, declarar la guerra y hacer la paz."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a63_ok : cov_a63.ok = true := by decide +kernel
theorem cov_a63_complete : cov_a63.complete = true := by decide +kernel

/-- Artículo 64 (`BOE-A-1978-31229/a64`) -/
noncomputable def cov_a64 : Coverage := {
  sec := CE.«a64»,
  items := [
    {
      loc := ⟨CE.«a64», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El Presidente del Gobierno",
          what := "Los actos del Rey serán refrendados por el Presidente del Gobierno y, en su caso, por los Ministros competentes. La propuesta y el nombramiento del Presidente del Gobierno, y la...",
          refs := [⟨CE.«a99», "", none⟩],
          quote := "1. Los actos del Rey serán refrendados por el Presidente del Gobierno y, en su caso, por los Ministros competentes. La propuesta y el nombramiento del Presidente del Gobierno, y la disolución prevista en el artículo 99, serán refrendados por el Presidente del Congreso."
        }
      ]
    },
    {
      loc := ⟨CE.«a64», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "",
          what := "De los actos del Rey serán responsables las personas que los refrenden.",
          quote := "2. De los actos del Rey serán responsables las personas que los refrenden."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a64_ok : cov_a64.ok = true := by decide +kernel
theorem cov_a64_complete : cov_a64.complete = true := by decide +kernel

/-- Artículo 65 (`BOE-A-1978-31229/a65`) -/
noncomputable def cov_a65 : Coverage := {
  sec := CE.«a65»,
  items := [
    {
      loc := ⟨CE.«a65», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El Rey",
          what := "El Rey recibe de los Presupuestos del Estado una cantidad global para el sostenimiento de su Familia y Casa, y distribuye libremente la misma.",
          quote := "1. El Rey recibe de los Presupuestos del Estado una cantidad global para el sostenimiento de su Familia y Casa, y distribuye libremente la misma."
        }
      ]
    },
    {
      loc := ⟨CE.«a65», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "El Rey nombra y releva libremente a los miembros civiles y militares de su Casa.",
          quote := "2. El Rey nombra y releva libremente a los miembros civiles y militares de su Casa."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a65_ok : cov_a65.ok = true := by decide +kernel
theorem cov_a65_complete : cov_a65.complete = true := by decide +kernel

/-- Artículo 66 (`BOE-A-1978-31229/a66`) -/
noncomputable def cov_a66 : Coverage := {
  sec := CE.«a66»,
  items := [
    {
      loc := ⟨CE.«a66», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "Las Cortes Generales",
          what := "Las Cortes Generales representan al pueblo español y están formadas por el Congreso de los Diputados y el Senado.",
          quote := "1. Las Cortes Generales representan al pueblo español y están formadas por el Congreso de los Diputados y el Senado."
        }
      ]
    },
    {
      loc := ⟨CE.«a66», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Las Cortes Generales",
          what := "Las Cortes Generales ejercen la potestad legislativa del Estado, aprueban sus Presupuestos, controlan la acción del Gobierno y tienen las demás competencias que les atribuya la...",
          quote := "2. Las Cortes Generales ejercen la potestad legislativa del Estado, aprueban sus Presupuestos, controlan la acción del Gobierno y tienen las demás competencias que les atribuya la Constitución."
        }
      ]
    },
    {
      loc := ⟨CE.«a66», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .exemption,
          who := "Las Cortes Generales",
          what := "Las Cortes Generales son inviolables.",
          quote := "3. Las Cortes Generales son inviolables."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a66_ok : cov_a66.ok = true := by decide +kernel
theorem cov_a66_complete : cov_a66.complete = true := by decide +kernel

/-- Artículo 67 (`BOE-A-1978-31229/a67`) -/
noncomputable def cov_a67 : Coverage := {
  sec := CE.«a67»,
  items := [
    {
      loc := ⟨CE.«a67», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Todas las personas",
          what := "Nadie podrá ser miembro de las dos Cámaras simultáneamente, ni acumular el acta de una Asamblea de Comunidad Autónoma con la de Diputado al Congreso.",
          quote := "1. Nadie podrá ser miembro de las dos Cámaras simultáneamente, ni acumular el acta de una Asamblea de Comunidad Autónoma con la de Diputado al Congreso."
        }
      ]
    },
    {
      loc := ⟨CE.«a67», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Los Diputados y Senadores",
          what := "Los miembros de las Cortes Generales no estarán ligados por mandato imperativo.",
          quote := "2. Los miembros de las Cortes Generales no estarán ligados por mandato imperativo."
        }
      ]
    },
    {
      loc := ⟨CE.«a67», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Las Cámaras",
          what := "Las reuniones de Parlamentarios que se celebren sin convocatoria reglamentaria no vincularán a las Cámaras, y no podrán ejercer sus funciones ni ostentar sus privilegios.",
          quote := "3. Las reuniones de Parlamentarios que se celebren sin convocatoria reglamentaria no vincularán a las Cámaras, y no podrán ejercer sus funciones ni ostentar sus privilegios."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a67_ok : cov_a67.ok = true := by decide +kernel
theorem cov_a67_complete : cov_a67.complete = true := by decide +kernel

/-- Artículo 68 (`BOE-A-1978-31229/a68`) -/
noncomputable def cov_a68 : Coverage := {
  sec := CE.«a68»,
  items := [
    {
      loc := ⟨CE.«a68», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "El Congreso de los Diputados",
          what := "El Congreso se compone de un mínimo de 300 y un máximo de 400 Diputados, elegidos por sufragio universal, libre, igual, directo y secreto, en los términos que establezca la ley.",
          amt := "un mínimo de 300 y un máximo de 400 Diputados",
          quote := "1. El Congreso se compone de un mínimo de 300 y un máximo de 400 Diputados, elegidos por sufragio universal, libre, igual, directo y secreto, en los términos que establezca la ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a68», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "El legislador (la ley)",
          what := "La circunscripción electoral es la provincia. Las poblaciones de Ceuta y Melilla estarán representadas cada una de ellas por un Diputado. La ley distribuirá el número total de D...",
          quote := "2. La circunscripción electoral es la provincia. Las poblaciones de Ceuta y Melilla estarán representadas cada una de ellas por un Diputado. La ley distribuirá el número total de Diputados, asignando una representación mínima inicial a cada circunscripción y distribuyendo los demás en proporción a la población."
        }
      ]
    },
    {
      loc := ⟨CE.«a68», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "",
          what := "La elección se verificará en cada circunscripción atendiendo a criterios de representación proporcional.",
          quote := "3. La elección se verificará en cada circunscripción atendiendo a criterios de representación proporcional."
        }
      ]
    },
    {
      loc := ⟨CE.«a68», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "El Congreso de los Diputados",
          what := "El Congreso es elegido por cuatro años. El mandato de los Diputados termina cuatro años después de su elección o el día de la disolución de la Cámara.",
          quote := "4. El Congreso es elegido por cuatro años. El mandato de los Diputados termina cuatro años después de su elección o el día de la disolución de la Cámara."
        }
      ]
    },
    {
      loc := ⟨CE.«a68», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los españoles",
          what := "Son electores y elegibles todos los españoles que estén en pleno uso de sus derechos políticos.",
          quote := "5. Son electores y elegibles todos los españoles que estén en pleno uso de sus derechos políticos."
        },
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley reconocerá y el Estado facilitará el ejercicio del derecho de sufragio a los españoles que se encuentren fuera del territorio de España.",
          quote := "La ley reconocerá y el Estado facilitará el ejercicio del derecho de sufragio a los españoles que se encuentren fuera del territorio de España."
        }
      ]
    },
    {
      loc := ⟨CE.«a68», "6", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Congreso de los Diputados",
          what := "Las elecciones tendrán lugar entre los treinta días y sesenta días desde la terminación del mandato. El Congreso electo deberá ser convocado dentro de los veinticinco días sigui...",
          when := "dentro de los veinticinco días",
          quote := "6. Las elecciones tendrán lugar entre los treinta días y sesenta días desde la terminación del mandato. El Congreso electo deberá ser convocado dentro de los veinticinco días siguientes a la celebración de las elecciones."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a68_ok : cov_a68.ok = true := by decide +kernel
theorem cov_a68_complete : cov_a68.complete = true := by decide +kernel

/-- Artículo 69 (`BOE-A-1978-31229/a69`) -/
noncomputable def cov_a69 : Coverage := {
  sec := CE.«a69»,
  items := [
    {
      loc := ⟨CE.«a69», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "El Senado",
          what := "El Senado es la Cámara de representación territorial.",
          quote := "1. El Senado es la Cámara de representación territorial."
        }
      ]
    },
    {
      loc := ⟨CE.«a69», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "Cortes Generales (ley orgánica)",
          what := "En cada provincia se elegirán cuatro Senadores por sufragio universal, libre, igual, directo y secreto por los votantes de cada una de ellas, en los términos que señale una ley...",
          amt := "cuatro Senadores",
          quote := "2. En cada provincia se elegirán cuatro Senadores por sufragio universal, libre, igual, directo y secreto por los votantes de cada una de ellas, en los términos que señale una ley orgánica."
        }
      ]
    },
    {
      loc := ⟨CE.«a69», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "",
          what := "En las provincias insulares, cada isla con Cabildo o Consejo Insular constituirá una circunscripción a efectos de elección de Senadores, correspondiendo tres a cada una de las i...",
          quote := "3. En las provincias insulares, cada isla con Cabildo o Consejo Insular constituirá una circunscripción a efectos de elección de Senadores, correspondiendo tres a cada una de las islas mayores −Gran Canaria, Mallorca y Tenerife− y uno a cada una de las siguientes islas: Ibiza, Formentera, Menorca, Fuerteventura, La Gomera, El Hierro, Lanzarote y La Palma."
        }
      ]
    },
    {
      loc := ⟨CE.«a69», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "",
          what := "Las poblaciones de Ceuta y Melilla elegirán cada una de ellas dos Senadores.",
          quote := "4. Las poblaciones de Ceuta y Melilla elegirán cada una de ellas dos Senadores."
        }
      ]
    },
    {
      loc := ⟨CE.«a69», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Las Comunidades Autónomas",
          what := "Las Comunidades Autónomas designarán además un Senador y otro más por cada millón de habitantes de su respectivo territorio. La designación corresponderá a la Asamblea legislati...",
          quote := "5. Las Comunidades Autónomas designarán además un Senador y otro más por cada millón de habitantes de su respectivo territorio. La designación corresponderá a la Asamblea legislativa o, en su defecto, al órgano colegiado superior de la Comunidad Autónoma, de acuerdo con lo que establezcan los Estatutos, que asegurarán, en todo caso, la adecuada representación proporcional."
        }
      ]
    },
    {
      loc := ⟨CE.«a69», "6", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "El Senado",
          what := "El Senado es elegido por cuatro años. El mandato de los Senadores termina cuatro años después de su elección o el día de la disolución de la Cámara.",
          quote := "6. El Senado es elegido por cuatro años. El mandato de los Senadores termina cuatro años después de su elección o el día de la disolución de la Cámara."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a69_ok : cov_a69.ok = true := by decide +kernel
theorem cov_a69_complete : cov_a69.complete = true := by decide +kernel

/-- Artículo 70 (`BOE-A-1978-31229/a70`) -/
noncomputable def cov_a70 : Coverage := {
  sec := CE.«a70»,
  items := [
    {
      loc := ⟨CE.«a70», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley electoral determinará las causas de inelegibilidad e incompatibilidad de los Diputados y Senadores, que comprenderán, en todo caso:",
          quote := "1. La ley electoral determinará las causas de inelegibilidad e incompatibilidad de los Diputados y Senadores, que comprenderán, en todo caso:"
        }
      ]
    },
    {
      loc := ⟨CE.«a70», "1/a", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "A los componentes del Tribunal Constitucional.",
          quote := "a) A los componentes del Tribunal Constitucional."
        }
      ]
    },
    {
      loc := ⟨CE.«a70», "1/b", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "A los altos cargos de la Administración del Estado que determine la ley, con la excepción de los miembros del Gobierno.",
          quote := "b) A los altos cargos de la Administración del Estado que determine la ley, con la excepción de los miembros del Gobierno."
        }
      ]
    },
    {
      loc := ⟨CE.«a70», "1/c", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "Al Defensor del Pueblo.",
          quote := "c) Al Defensor del Pueblo."
        }
      ]
    },
    {
      loc := ⟨CE.«a70», "1/d", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "A los Magistrados, Jueces y Fiscales en activo.",
          quote := "d) A los Magistrados, Jueces y Fiscales en activo."
        }
      ]
    },
    {
      loc := ⟨CE.«a70», "1/e", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "A los militares profesionales y miembros de las Fuerzas y Cuerpos de Seguridad y Policía en activo.",
          quote := "e) A los militares profesionales y miembros de las Fuerzas y Cuerpos de Seguridad y Policía en activo."
        }
      ]
    },
    {
      loc := ⟨CE.«a70», "1/f", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "A los miembros de las Juntas Electorales.",
          quote := "f) A los miembros de las Juntas Electorales."
        }
      ]
    },
    {
      loc := ⟨CE.«a70», "2", some 7⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cámaras",
          what := "La validez de las actas y credenciales de los miembros de ambas Cámaras estará sometida al control judicial, en los términos que establezca la ley electoral.",
          quote := "2. La validez de las actas y credenciales de los miembros de ambas Cámaras estará sometida al control judicial, en los términos que establezca la ley electoral."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7]
}
theorem cov_a70_ok : cov_a70.ok = true := by decide +kernel
theorem cov_a70_complete : cov_a70.complete = true := by decide +kernel

/-- Artículo 71 (`BOE-A-1978-31229/a71`) -/
noncomputable def cov_a71 : Coverage := {
  sec := CE.«a71»,
  items := [
    {
      loc := ⟨CE.«a71», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los Diputados y Senadores",
          what := "Los Diputados y Senadores gozarán de inviolabilidad por las opiniones manifestadas en el ejercicio de sus funciones.",
          quote := "1. Los Diputados y Senadores gozarán de inviolabilidad por las opiniones manifestadas en el ejercicio de sus funciones."
        }
      ]
    },
    {
      loc := ⟨CE.«a71», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los Diputados y Senadores",
          what := "Durante el período de su mandato los Diputados y Senadores gozarán asimismo de inmunidad y sólo podrán ser detenidos en caso de flagrante delito. No podrán ser inculpados ni pro...",
          cond := ["en caso de flagrante delito", "previa autorización de la Cámara respectiva"],
          quote := "2. Durante el período de su mandato los Diputados y Senadores gozarán asimismo de inmunidad y sólo podrán ser detenidos en caso de flagrante delito. No podrán ser inculpados ni procesados sin la previa autorización de la Cámara respectiva."
        }
      ]
    },
    {
      loc := ⟨CE.«a71», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Tribunal Supremo",
          what := "En las causas contra Diputados y Senadores será competente la Sala de lo Penal del Tribunal Supremo.",
          quote := "3. En las causas contra Diputados y Senadores será competente la Sala de lo Penal del Tribunal Supremo."
        }
      ]
    },
    {
      loc := ⟨CE.«a71», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "Los Diputados y Senadores",
          what := "Los Diputados y Senadores percibirán una asignación que será fijada por las respectivas Cámaras.",
          quote := "4. Los Diputados y Senadores percibirán una asignación que será fijada por las respectivas Cámaras."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a71_ok : cov_a71.ok = true := by decide +kernel
theorem cov_a71_complete : cov_a71.complete = true := by decide +kernel

/-- Artículo 72 (`BOE-A-1978-31229/a72`) -/
noncomputable def cov_a72 : Coverage := {
  sec := CE.«a72»,
  items := [
    {
      loc := ⟨CE.«a72», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cámaras",
          what := "Las Cámaras establecen sus propios Reglamentos, aprueban autónomamente sus presupuestos y, de común acuerdo, regulan el Estatuto del Personal de las Cortes Generales. Los Reglam...",
          amt := "mayoría absoluta",
          quote := "1. Las Cámaras establecen sus propios Reglamentos, aprueban autónomamente sus presupuestos y, de común acuerdo, regulan el Estatuto del Personal de las Cortes Generales. Los Reglamentos y su reforma serán sometidos a una votación final sobre su totalidad, que requerirá la mayoría absoluta."
        }
      ]
    },
    {
      loc := ⟨CE.«a72», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "Las Cámaras",
          what := "Las Cámaras eligen sus respectivos Presidentes y los demás miembros de sus Mesas. Las sesiones conjuntas serán presididas por el Presidente del Congreso y se regirán por un Regl...",
          amt := "mayoría absoluta",
          quote := "2. Las Cámaras eligen sus respectivos Presidentes y los demás miembros de sus Mesas. Las sesiones conjuntas serán presididas por el Presidente del Congreso y se regirán por un Reglamento de las Cortes Generales aprobado por mayoría absoluta de cada Cámara."
        }
      ]
    },
    {
      loc := ⟨CE.«a72», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Las Cámaras",
          what := "Los Presidentes de las Cámaras ejercen en nombre de las mismas todos los poderes administrativos y facultades de policía en el interior de sus respectivas sedes.",
          quote := "3. Los Presidentes de las Cámaras ejercen en nombre de las mismas todos los poderes administrativos y facultades de policía en el interior de sus respectivas sedes."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a72_ok : cov_a72.ok = true := by decide +kernel
theorem cov_a72_complete : cov_a72.complete = true := by decide +kernel

/-- Artículo 73 (`BOE-A-1978-31229/a73`) -/
noncomputable def cov_a73 : Coverage := {
  sec := CE.«a73»,
  items := [
    {
      loc := ⟨CE.«a73», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "Las Cámaras",
          what := "Las Cámaras se reunirán anualmente en dos períodos ordinarios de sesiones: el primero, de septiembre a diciembre, y el segundo, de febrero a junio.",
          quote := "1. Las Cámaras se reunirán anualmente en dos períodos ordinarios de sesiones: el primero, de septiembre a diciembre, y el segundo, de febrero a junio."
        }
      ]
    },
    {
      loc := ⟨CE.«a73», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cámaras",
          what := "Las Cámaras podrán reunirse en sesiones extraordinarias a petición del Gobierno, de la Diputación Permanente o de la mayoría absoluta de los miembros de cualquiera de las Cámara...",
          amt := "mayoría absoluta",
          quote := "2. Las Cámaras podrán reunirse en sesiones extraordinarias a petición del Gobierno, de la Diputación Permanente o de la mayoría absoluta de los miembros de cualquiera de las Cámaras. Las sesiones extraordinarias deberán convocarse sobre un orden del día determinado y serán clausuradas una vez que éste haya sido agotado."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a73_ok : cov_a73.ok = true := by decide +kernel
theorem cov_a73_complete : cov_a73.complete = true := by decide +kernel

/-- Artículo 74 (`BOE-A-1978-31229/a74`) -/
noncomputable def cov_a74 : Coverage := {
  sec := CE.«a74»,
  items := [
    {
      loc := ⟨CE.«a74», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "Las Cámaras",
          what := "Las Cámaras se reunirán en sesión conjunta para ejercer las competencias no legislativas que el Título II atribuye expresamente a las Cortes Generales.",
          quote := "1. Las Cámaras se reunirán en sesión conjunta para ejercer las competencias no legislativas que el Título II atribuye expresamente a las Cortes Generales."
        }
      ]
    },
    {
      loc := ⟨CE.«a74», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cortes Generales",
          what := "Las decisiones de las Cortes Generales previstas en los artículos 94, 1, 145, 2 y 158, 2, se adoptarán por mayoría de cada una de las Cámaras. En el primer caso, el procedimient...",
          amt := "mayoría absoluta",
          refs := [⟨CE.«a94», "", none⟩],
          quote := "2. Las decisiones de las Cortes Generales previstas en los artículos 94, 1, 145, 2 y 158, 2, se adoptarán por mayoría de cada una de las Cámaras. En el primer caso, el procedimiento se iniciará por el Congreso, y en los otros dos, por el Senado. En ambos casos, si no hubiera acuerdo entre Senado y Congreso, se intentará obtener por una Comisión Mixta compuesta de igual número de Diputados y Senadores. La Comisión presentará un texto que será votado por ambas Cámaras. Si no se aprueba en la forma establecida, decidirá el Congreso por mayoría absoluta."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a74_ok : cov_a74.ok = true := by decide +kernel
theorem cov_a74_complete : cov_a74.complete = true := by decide +kernel

/-- Artículo 75 (`BOE-A-1978-31229/a75`) -/
noncomputable def cov_a75 : Coverage := {
  sec := CE.«a75»,
  items := [
    {
      loc := ⟨CE.«a75», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "Las Cámaras",
          what := "Las Cámaras funcionarán en Pleno y por Comisiones.",
          quote := "1. Las Cámaras funcionarán en Pleno y por Comisiones."
        }
      ]
    },
    {
      loc := ⟨CE.«a75», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Cámaras",
          what := "Las Cámaras podrán delegar en las Comisiones Legislativas Permanentes la aprobación de proyectos o proposiciones de ley. El Pleno podrá, no obstante, recabar en cualquier moment...",
          quote := "2. Las Cámaras podrán delegar en las Comisiones Legislativas Permanentes la aprobación de proyectos o proposiciones de ley. El Pleno podrá, no obstante, recabar en cualquier momento el debate y votación de cualquier proyecto o proposición de ley que haya sido objeto de esta delegación."
        }
      ]
    },
    {
      loc := ⟨CE.«a75», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "Quedan exceptuados de lo dispuesto en el apartado anterior la reforma constitucional, las cuestiones internacionales, las leyes orgánicas y de bases y los Presupuestos Generales...",
          quote := "3. Quedan exceptuados de lo dispuesto en el apartado anterior la reforma constitucional, las cuestiones internacionales, las leyes orgánicas y de bases y los Presupuestos Generales del Estado."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a75_ok : cov_a75.ok = true := by decide +kernel
theorem cov_a75_complete : cov_a75.complete = true := by decide +kernel

/-- Artículo 76 (`BOE-A-1978-31229/a76`) -/
noncomputable def cov_a76 : Coverage := {
  sec := CE.«a76»,
  items := [
    {
      loc := ⟨CE.«a76», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "El Congreso de los Diputados",
          what := "El Congreso y el Senado, y, en su caso, ambas Cámaras conjuntamente, podrán nombrar Comisiones de investigación sobre cualquier asunto de interés público. Sus conclusiones no se...",
          cond := ["cuando proceda"],
          exc := ["sin perjuicio de que el resultado de la investigación sea comunicado al Ministerio Fiscal para el ejercicio"],
          quote := "1. El Congreso y el Senado, y, en su caso, ambas Cámaras conjuntamente, podrán nombrar Comisiones de investigación sobre cualquier asunto de interés público. Sus conclusiones no serán vinculantes para los Tribunales, ni afectarán a las resoluciones judiciales, sin perjuicio de que el resultado de la investigación sea comunicado al Ministerio Fiscal para el ejercicio, cuando proceda, de las acciones oportunas."
        }
      ]
    },
    {
      loc := ⟨CE.«a76», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Cámaras",
          what := "Será obligatorio comparecer a requerimiento de las Cámaras. La ley regulará las sanciones que puedan imponerse por incumplimiento de esta obligación.",
          quote := "2. Será obligatorio comparecer a requerimiento de las Cámaras. La ley regulará las sanciones que puedan imponerse por incumplimiento de esta obligación."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a76_ok : cov_a76.ok = true := by decide +kernel
theorem cov_a76_complete : cov_a76.complete = true := by decide +kernel

/-- Artículo 77 (`BOE-A-1978-31229/a77`) -/
noncomputable def cov_a77 : Coverage := {
  sec := CE.«a77»,
  items := [
    {
      loc := ⟨CE.«a77», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Las Cámaras",
          what := "Las Cámaras pueden recibir peticiones individuales y colectivas, siempre por escrito, quedando prohibida la presentación directa por manifestaciones ciudadanas.",
          quote := "1. Las Cámaras pueden recibir peticiones individuales y colectivas, siempre por escrito, quedando prohibida la presentación directa por manifestaciones ciudadanas."
        }
      ]
    },
    {
      loc := ⟨CE.«a77», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cámaras",
          what := "Las Cámaras pueden remitir al Gobierno las peticiones que reciban. El Gobierno está obligado a explicarse sobre su contenido, siempre que las Cámaras lo exijan.",
          cond := ["siempre que las Cámaras lo exijan"],
          quote := "2. Las Cámaras pueden remitir al Gobierno las peticiones que reciban. El Gobierno está obligado a explicarse sobre su contenido, siempre que las Cámaras lo exijan."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a77_ok : cov_a77.ok = true := by decide +kernel
theorem cov_a77_complete : cov_a77.complete = true := by decide +kernel

/-- Artículo 78 (`BOE-A-1978-31229/a78`) -/
noncomputable def cov_a78 : Coverage := {
  sec := CE.«a78»,
  items := [
    {
      loc := ⟨CE.«a78», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "Las Cámaras",
          what := "En cada Cámara habrá una Diputación Permanente compuesta por un mínimo de veintiún miembros, que representarán a los grupos parlamentarios, en proporción a su importancia numérica.",
          quote := "1. En cada Cámara habrá una Diputación Permanente compuesta por un mínimo de veintiún miembros, que representarán a los grupos parlamentarios, en proporción a su importancia numérica."
        }
      ]
    },
    {
      loc := ⟨CE.«a78», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "La Diputación Permanente",
          what := "Las Diputaciones Permanentes estarán presididas por el Presidente de la Cámara respectiva y tendrán como funciones la prevista en el artículo 73, la de asumir las facultades que...",
          cond := ["en caso de que éstas hubieren sido disueltas o hubiere expirado su mandato y la de velar po", "cuando éstas no estén reunidas"],
          refs := [⟨CE.«a86», "", none⟩, ⟨CE.«a116», "", none⟩, ⟨CE.«a73», "", none⟩],
          quote := "2. Las Diputaciones Permanentes estarán presididas por el Presidente de la Cámara respectiva y tendrán como funciones la prevista en el artículo 73, la de asumir las facultades que correspondan a las Cámaras, de acuerdo con los artículos 86 y 116, en caso de que éstas hubieren sido disueltas o hubiere expirado su mandato y la de velar por los poderes de las Cámaras cuando éstas no estén reunidas."
        }
      ]
    },
    {
      loc := ⟨CE.«a78», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "La Diputación Permanente",
          what := "Expirado el mandato o en caso de disolución, las Diputaciones Permanentes seguirán ejerciendo sus funciones hasta la constitución de las nuevas Cortes Generales.",
          cond := ["en caso de disolución"],
          quote := "3. Expirado el mandato o en caso de disolución, las Diputaciones Permanentes seguirán ejerciendo sus funciones hasta la constitución de las nuevas Cortes Generales."
        }
      ]
    },
    {
      loc := ⟨CE.«a78», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "La Diputación Permanente",
          what := "Reunida la Cámara correspondiente, la Diputación Permanente dará cuenta de los asuntos tratados y de sus decisiones.",
          quote := "4. Reunida la Cámara correspondiente, la Diputación Permanente dará cuenta de los asuntos tratados y de sus decisiones."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a78_ok : cov_a78.ok = true := by decide +kernel
theorem cov_a78_complete : cov_a78.complete = true := by decide +kernel

/-- Artículo 79 (`BOE-A-1978-31229/a79`) -/
noncomputable def cov_a79 : Coverage := {
  sec := CE.«a79»,
  items := [
    {
      loc := ⟨CE.«a79», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cámaras",
          what := "Para adoptar acuerdos, las Cámaras deben estar reunidas reglamentariamente y con asistencia de la mayoría de sus miembros.",
          quote := "1. Para adoptar acuerdos, las Cámaras deben estar reunidas reglamentariamente y con asistencia de la mayoría de sus miembros."
        }
      ]
    },
    {
      loc := ⟨CE.«a79», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El legislador (la ley)",
          what := "Dichos acuerdos, para ser válidos, deberán ser aprobados por la mayoría de los miembros presentes, sin perjuicio de las mayorías especiales que establezcan la Constitución o las...",
          exc := ["sin perjuicio de las mayorías especiales que establezcan la Constitución o las leyes orgánicas y las que pa"],
          quote := "2. Dichos acuerdos, para ser válidos, deberán ser aprobados por la mayoría de los miembros presentes, sin perjuicio de las mayorías especiales que establezcan la Constitución o las leyes orgánicas y las que para elección de personas establezcan los Reglamentos de las Cámaras."
        }
      ]
    },
    {
      loc := ⟨CE.«a79», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "",
          what := "El voto de Senadores y Diputados es personal e indelegable.",
          quote := "3. El voto de Senadores y Diputados es personal e indelegable."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a79_ok : cov_a79.ok = true := by decide +kernel
theorem cov_a79_complete : cov_a79.complete = true := by decide +kernel

/-- Artículo 80 (`BOE-A-1978-31229/a80`) -/
noncomputable def cov_a80 : Coverage := {
  sec := CE.«a80»,
  items := [
    {
      loc := ⟨CE.«a80», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "Las Cámaras",
          what := "Las sesiones plenarias de las Cámaras serán públicas, salvo acuerdo en contrario de cada Cámara, adoptado por mayoría absoluta o con arreglo al Reglamento.",
          exc := ["salvo acuerdo en contrario de cada Cámara, adoptado por mayoría absoluta o con arreglo al Reglam"],
          amt := "mayoría absoluta",
          quote := "Las sesiones plenarias de las Cámaras serán públicas, salvo acuerdo en contrario de cada Cámara, adoptado por mayoría absoluta o con arreglo al Reglamento."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a80_ok : cov_a80.ok = true := by decide +kernel
theorem cov_a80_complete : cov_a80.complete = true := by decide +kernel

/-- Artículo 81 (`BOE-A-1978-31229/a81`) -/
noncomputable def cov_a81 : Coverage := {
  sec := CE.«a81»,
  items := [
    {
      loc := ⟨CE.«a81», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "Los Estatutos de Autonomía",
          what := "Son leyes orgánicas las relativas al desarrollo de los derechos fundamentales y de las libertades públicas, las que aprueben los Estatutos de Autonomía y el régimen electoral ge...",
          quote := "1. Son leyes orgánicas las relativas al desarrollo de los derechos fundamentales y de las libertades públicas, las que aprueben los Estatutos de Autonomía y el régimen electoral general y las demás previstas en la Constitución."
        }
      ]
    },
    {
      loc := ⟨CE.«a81», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El legislador (la ley)",
          what := "La aprobación, modificación o derogación de las leyes orgánicas exigirá mayoría absoluta del Congreso, en una votación final sobre el conjunto del proyecto.",
          amt := "mayoría absoluta",
          quote := "2. La aprobación, modificación o derogación de las leyes orgánicas exigirá mayoría absoluta del Congreso, en una votación final sobre el conjunto del proyecto."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a81_ok : cov_a81.ok = true := by decide +kernel
theorem cov_a81_complete : cov_a81.complete = true := by decide +kernel

/-- Artículo 82 (`BOE-A-1978-31229/a82`) -/
noncomputable def cov_a82 : Coverage := {
  sec := CE.«a82»,
  items := [
    {
      loc := ⟨CE.«a82», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Cortes Generales",
          what := "Las Cortes Generales podrán delegar en el Gobierno la potestad de dictar normas con rango de ley sobre materias determinadas no incluidas en el artículo anterior.",
          quote := "1. Las Cortes Generales podrán delegar en el Gobierno la potestad de dictar normas con rango de ley sobre materias determinadas no incluidas en el artículo anterior."
        }
      ]
    },
    {
      loc := ⟨CE.«a82», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "",
          what := "La delegación legislativa deberá otorgarse mediante una ley de bases cuando su objeto sea la formación de textos articulados o por una ley ordinaria cuando se trate de refundir...",
          cond := ["cuando su objeto sea la formación de textos articulados o por una ley ordinaria cuando"],
          quote := "2. La delegación legislativa deberá otorgarse mediante una ley de bases cuando su objeto sea la formación de textos articulados o por una ley ordinaria cuando se trate de refundir varios textos legales en uno solo."
        }
      ]
    },
    {
      loc := ⟨CE.«a82», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El Gobierno",
          what := "La delegación legislativa habrá de otorgarse al Gobierno de forma expresa para materia concreta y con fijación del plazo para su ejercicio. La delegación se agota por el uso que...",
          quote := "3. La delegación legislativa habrá de otorgarse al Gobierno de forma expresa para materia concreta y con fijación del plazo para su ejercicio. La delegación se agota por el uso que de ella haga el Gobierno mediante la publicación de la norma correspondiente. No podrá entenderse concedida de modo implícito o por tiempo indeterminado. Tampoco podrá permitir la subdelegación a autoridades distintas del propio Gobierno."
        }
      ]
    },
    {
      loc := ⟨CE.«a82», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "Las leyes de bases delimitarán con precisión el objeto y alcance de la delegación legislativa y los principios y criterios que han de seguirse en su ejercicio.",
          quote := "4. Las leyes de bases delimitarán con precisión el objeto y alcance de la delegación legislativa y los principios y criterios que han de seguirse en su ejercicio."
        }
      ]
    },
    {
      loc := ⟨CE.«a82», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "",
          what := "La autorización para refundir textos legales determinará el ámbito normativo a que se refiere el contenido de la delegación, especificando si se circunscribe a la mera formulaci...",
          quote := "5. La autorización para refundir textos legales determinará el ámbito normativo a que se refiere el contenido de la delegación, especificando si se circunscribe a la mera formulación de un texto único o si se incluye la de regularizar, aclarar y armonizar los textos legales que han de ser refundidos."
        }
      ]
    },
    {
      loc := ⟨CE.«a82», "6", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Los Jueces y Tribunales",
          what := "Sin perjuicio de la competencia propia de los Tribunales, las leyes de delegación podrán establecer en cada caso fórmulas adicionales de control.",
          exc := ["Sin perjuicio de la competencia propia de los Tribunales, las leyes de delegación podrán establecer en cada"],
          quote := "6. Sin perjuicio de la competencia propia de los Tribunales, las leyes de delegación podrán establecer en cada caso fórmulas adicionales de control."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a82_ok : cov_a82.ok = true := by decide +kernel
theorem cov_a82_complete : cov_a82.complete = true := by decide +kernel

/-- Artículo 83 (`BOE-A-1978-31229/a83`) -/
noncomputable def cov_a83 : Coverage := {
  sec := CE.«a83»,
  items := [
    {
      loc := ⟨CE.«a83», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El legislador (la ley)",
          what := "Las leyes de bases no podrán en ningún caso:",
          quote := "Las leyes de bases no podrán en ningún caso:"
        }
      ]
    },
    {
      loc := ⟨CE.«a83», "a", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El legislador (la ley)",
          what := "Autorizar la modificación de la propia ley de bases.",
          quote := "a) Autorizar la modificación de la propia ley de bases."
        }
      ]
    },
    {
      loc := ⟨CE.«a83», "b", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El legislador (la ley)",
          what := "Facultar para dictar normas con carácter retroactivo.",
          quote := "b) Facultar para dictar normas con carácter retroactivo."
        }
      ]
    }
  ],
  worded := [none, some 0, some 1]
}
theorem cov_a83_ok : cov_a83.ok = true := by decide +kernel
theorem cov_a83_complete : cov_a83.complete = true := by decide +kernel

/-- Artículo 84 (`BOE-A-1978-31229/a84`) -/
noncomputable def cov_a84 : Coverage := {
  sec := CE.«a84»,
  items := [
    {
      loc := ⟨CE.«a84», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "El Gobierno",
          what := "Cuando una proposición de ley o una enmienda fuere contraria a una delegación legislativa en vigor, el Gobierno está facultado para oponerse a su tramitación. En tal supuesto, p...",
          cond := ["Cuando una proposición de ley o una enmienda fuere contraria a una delegación legislati"],
          quote := "Cuando una proposición de ley o una enmienda fuere contraria a una delegación legislativa en vigor, el Gobierno está facultado para oponerse a su tramitación. En tal supuesto, podrá presentarse una proposición de ley para la derogación total o parcial de la ley de delegación."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a84_ok : cov_a84.ok = true := by decide +kernel
theorem cov_a84_complete : cov_a84.complete = true := by decide +kernel

/-- Artículo 85 (`BOE-A-1978-31229/a85`) -/
noncomputable def cov_a85 : Coverage := {
  sec := CE.«a85»,
  items := [
    {
      loc := ⟨CE.«a85», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "",
          what := "Las disposiciones del Gobierno que contengan legislación delegada recibirán el título de Decretos Legislativos.",
          quote := "Las disposiciones del Gobierno que contengan legislación delegada recibirán el título de Decretos Legislativos."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a85_ok : cov_a85.ok = true := by decide +kernel
theorem cov_a85_complete : cov_a85.complete = true := by decide +kernel

/-- Artículo 86 (`BOE-A-1978-31229/a86`) -/
noncomputable def cov_a86 : Coverage := {
  sec := CE.«a86»,
  items := [
    {
      loc := ⟨CE.«a86», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El Gobierno",
          what := "En caso de extraordinaria y urgente necesidad, el Gobierno podrá dictar disposiciones legislativas provisionales que tomarán la forma de Decretos-leyes y que no podrán afectar a...",
          cond := ["En caso de extraordinaria y urgente necesidad"],
          quote := "1. En caso de extraordinaria y urgente necesidad, el Gobierno podrá dictar disposiciones legislativas provisionales que tomarán la forma de Decretos-leyes y que no podrán afectar al ordenamiento de las instituciones básicas del Estado, a los derechos, deberes y libertades de los ciudadanos regulados en el Título I, al régimen de las Comunidades Autónomas ni al Derecho electoral general."
        }
      ]
    },
    {
      loc := ⟨CE.«a86», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Congreso de los Diputados",
          what := "Los Decretos-leyes deberán ser inmediatamente sometidos a debate y votación de totalidad al Congreso de los Diputados, convocado al efecto si no estuviere reunido, en el plazo d...",
          when := "en el plazo de los treinta días",
          quote := "2. Los Decretos-leyes deberán ser inmediatamente sometidos a debate y votación de totalidad al Congreso de los Diputados, convocado al efecto si no estuviere reunido, en el plazo de los treinta días siguientes a su promulgación. El Congreso habrá de pronunciarse expresamente dentro de dicho plazo sobre su convalidación o derogación, para lo cual el Reglamento establecerá un procedimiento especial y sumario."
        }
      ]
    },
    {
      loc := ⟨CE.«a86», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Durante el plazo establecido en el apartado anterior, las Cortes podrán tramitarlos como proyectos de ley por el procedimiento de urgencia.",
          quote := "3. Durante el plazo establecido en el apartado anterior, las Cortes podrán tramitarlos como proyectos de ley por el procedimiento de urgencia."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a86_ok : cov_a86.ok = true := by decide +kernel
theorem cov_a86_complete : cov_a86.complete = true := by decide +kernel

/-- Artículo 87 (`BOE-A-1978-31229/a87`) -/
noncomputable def cov_a87 : Coverage := {
  sec := CE.«a87»,
  items := [
    {
      loc := ⟨CE.«a87», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El legislador (la ley)",
          what := "La iniciativa legislativa corresponde al Gobierno, al Congreso y al Senado, de acuerdo con la Constitución y los Reglamentos de las Cámaras.",
          quote := "1. La iniciativa legislativa corresponde al Gobierno, al Congreso y al Senado, de acuerdo con la Constitución y los Reglamentos de las Cámaras."
        }
      ]
    },
    {
      loc := ⟨CE.«a87», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Comunidades Autónomas",
          what := "Las Asambleas de las Comunidades Autónomas podrán solicitar del Gobierno la adopción de un proyecto de ley o remitir a la Mesa del Congreso una proposición de ley, delegando ant...",
          quote := "2. Las Asambleas de las Comunidades Autónomas podrán solicitar del Gobierno la adopción de un proyecto de ley o remitir a la Mesa del Congreso una proposición de ley, delegando ante dicha Cámara un máximo de tres miembros de la Asamblea encargados de su defensa."
        }
      ]
    },
    {
      loc := ⟨CE.«a87», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Cortes Generales (ley orgánica)",
          what := "Una ley orgánica regulará las formas de ejercicio y requisitos de la iniciativa popular para la presentación de proposiciones de ley. En todo caso se exigirán no menos de 500.00...",
          quote := "3. Una ley orgánica regulará las formas de ejercicio y requisitos de la iniciativa popular para la presentación de proposiciones de ley. En todo caso se exigirán no menos de 500.000 firmas acreditadas. No procederá dicha iniciativa en materias propias de ley orgánica, tributarias o de carácter internacional, ni en lo relativo a la prerrogativa de gracia."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a87_ok : cov_a87.ok = true := by decide +kernel
theorem cov_a87_complete : cov_a87.complete = true := by decide +kernel

/-- Artículo 88 (`BOE-A-1978-31229/a88`) -/
noncomputable def cov_a88 : Coverage := {
  sec := CE.«a88»,
  items := [
    {
      loc := ⟨CE.«a88», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "",
          what := "Los proyectos de ley serán aprobados en Consejo de Ministros, que los someterá al Congreso, acompañados de una exposición de motivos y de los antecedentes necesarios para pronun...",
          quote := "Los proyectos de ley serán aprobados en Consejo de Ministros, que los someterá al Congreso, acompañados de una exposición de motivos y de los antecedentes necesarios para pronunciarse sobre ellos."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a88_ok : cov_a88.ok = true := by decide +kernel
theorem cov_a88_complete : cov_a88.complete = true := by decide +kernel

/-- Artículo 89 (`BOE-A-1978-31229/a89`) -/
noncomputable def cov_a89 : Coverage := {
  sec := CE.«a89»,
  items := [
    {
      loc := ⟨CE.«a89», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La tramitación de las proposiciones de ley se regulará por los Reglamentos de las Cámaras, sin que la prioridad debida a los proyectos de ley impida el ejercicio de la iniciativ...",
          refs := [⟨CE.«a87», "", none⟩],
          quote := "1. La tramitación de las proposiciones de ley se regulará por los Reglamentos de las Cámaras, sin que la prioridad debida a los proyectos de ley impida el ejercicio de la iniciativa legislativa en los términos regulados por el artículo 87."
        }
      ]
    },
    {
      loc := ⟨CE.«a89», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Senado",
          what := "Las proposiciones de ley que, de acuerdo con el artículo 87, tome en consideración el Senado, se remitirán al Congreso para su trámite en éste como tal proposición.",
          refs := [⟨CE.«a87», "", none⟩],
          quote := "2. Las proposiciones de ley que, de acuerdo con el artículo 87, tome en consideración el Senado, se remitirán al Congreso para su trámite en éste como tal proposición."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a89_ok : cov_a89.ok = true := by decide +kernel
theorem cov_a89_complete : cov_a89.complete = true := by decide +kernel

/-- Artículo 90 (`BOE-A-1978-31229/a90`) -/
noncomputable def cov_a90 : Coverage := {
  sec := CE.«a90»,
  items := [
    {
      loc := ⟨CE.«a90», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "El Congreso de los Diputados",
          what := "Aprobado un proyecto de ley ordinaria u orgánica por el Congreso de los Diputados, su Presidente dará inmediata cuenta del mismo al Presidente del Senado, el cual lo someterá a...",
          quote := "1. Aprobado un proyecto de ley ordinaria u orgánica por el Congreso de los Diputados, su Presidente dará inmediata cuenta del mismo al Presidente del Senado, el cual lo someterá a la deliberación de éste."
        }
      ]
    },
    {
      loc := ⟨CE.«a90», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El Senado",
          what := "El Senado en el plazo de dos meses, a partir del día de la recepción del texto, puede, mediante mensaje motivado, oponer su veto o introducir enmiendas al mismo. El veto deberá...",
          cond := ["en caso de veto"],
          when := "en el plazo de dos meses",
          amt := "mayoría absoluta",
          quote := "2. El Senado en el plazo de dos meses, a partir del día de la recepción del texto, puede, mediante mensaje motivado, oponer su veto o introducir enmiendas al mismo. El veto deberá ser aprobado por mayoría absoluta. El proyecto no podrá ser sometido al Rey para sanción sin que el Congreso ratifique por mayoría absoluta, en caso de veto, el texto inicial, o por mayoría simple, una vez transcurridos dos meses desde la interposición del mismo, o se pronuncie sobre las enmiendas, aceptándolas o no por mayoría simple."
        }
      ]
    },
    {
      loc := ⟨CE.«a90», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "El Senado",
          what := "El plazo de dos meses de que el Senado dispone para vetar o enmendar el proyecto se reducirá al de veinte días naturales en los proyectos declarados urgentes por el Gobierno o p...",
          quote := "3. El plazo de dos meses de que el Senado dispone para vetar o enmendar el proyecto se reducirá al de veinte días naturales en los proyectos declarados urgentes por el Gobierno o por el Congreso de los Diputados."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a90_ok : cov_a90.ok = true := by decide +kernel
theorem cov_a90_complete : cov_a90.complete = true := by decide +kernel

/-- Artículo 91 (`BOE-A-1978-31229/a91`) -/
noncomputable def cov_a91 : Coverage := {
  sec := CE.«a91»,
  items := [
    {
      loc := ⟨CE.«a91», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "El Rey",
          what := "El Rey sancionará en el plazo de quince días las leyes aprobadas por las Cortes Generales, y las promulgará y ordenará su inmediata publicación.",
          when := "en el plazo de quince días",
          quote := "El Rey sancionará en el plazo de quince días las leyes aprobadas por las Cortes Generales, y las promulgará y ordenará su inmediata publicación."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a91_ok : cov_a91.ok = true := by decide +kernel
theorem cov_a91_complete : cov_a91.complete = true := by decide +kernel

/-- Artículo 92 (`BOE-A-1978-31229/a92`) -/
noncomputable def cov_a92 : Coverage := {
  sec := CE.«a92»,
  items := [
    {
      loc := ⟨CE.«a92», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Los ciudadanos",
          what := "Las decisiones políticas de especial trascendencia podrán ser sometidas a referéndum consultivo de todos los ciudadanos.",
          quote := "1. Las decisiones políticas de especial trascendencia podrán ser sometidas a referéndum consultivo de todos los ciudadanos."
        }
      ]
    },
    {
      loc := ⟨CE.«a92», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "El referéndum será convocado por el Rey, mediante propuesta del Presidente del Gobierno, previamente autorizada por el Congreso de los Diputados.",
          quote := "2. El referéndum será convocado por el Rey, mediante propuesta del Presidente del Gobierno, previamente autorizada por el Congreso de los Diputados."
        }
      ]
    },
    {
      loc := ⟨CE.«a92», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "Una ley orgánica regulará las condiciones y el procedimiento de las distintas modalidades de referéndum previstas en esta Constitución.",
          quote := "3. Una ley orgánica regulará las condiciones y el procedimiento de las distintas modalidades de referéndum previstas en esta Constitución."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a92_ok : cov_a92.ok = true := by decide +kernel
theorem cov_a92_complete : cov_a92.complete = true := by decide +kernel

/-- Artículo 93 (`BOE-A-1978-31229/a93`) -/
noncomputable def cov_a93 : Coverage := {
  sec := CE.«a93»,
  items := [
    {
      loc := ⟨CE.«a93», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Cortes Generales",
          what := "Mediante ley orgánica se podrá autorizar la celebración de tratados por los que se atribuya a una organización o institución internacional el ejercicio de competencias derivadas...",
          quote := "Mediante ley orgánica se podrá autorizar la celebración de tratados por los que se atribuya a una organización o institución internacional el ejercicio de competencias derivadas de la Constitución. Corresponde a las Cortes Generales o al Gobierno, según los casos, la garantía del cumplimiento de estos tratados y de las resoluciones emanadas de los organismos internacionales o supranacionales titulares de la cesión."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a93_ok : cov_a93.ok = true := by decide +kernel
theorem cov_a93_complete : cov_a93.complete = true := by decide +kernel

/-- Artículo 94 (`BOE-A-1978-31229/a94`) -/
noncomputable def cov_a94 : Coverage := {
  sec := CE.«a94»,
  items := [
    {
      loc := ⟨CE.«a94», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cortes Generales",
          what := "La prestación del consentimiento del Estado para obligarse por medio de tratados o convenios requerirá la previa autorización de las Cortes Generales, en los siguientes casos:",
          cond := ["previa autorización de las Cortes Generales"],
          quote := "1. La prestación del consentimiento del Estado para obligarse por medio de tratados o convenios requerirá la previa autorización de las Cortes Generales, en los siguientes casos:"
        }
      ]
    },
    {
      loc := ⟨CE.«a94», "1/a", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cortes Generales",
          what := "Tratados de carácter político.",
          quote := "a) Tratados de carácter político."
        }
      ]
    },
    {
      loc := ⟨CE.«a94», "1/b", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cortes Generales",
          what := "Tratados o convenios de carácter militar.",
          quote := "b) Tratados o convenios de carácter militar."
        }
      ]
    },
    {
      loc := ⟨CE.«a94», "1/c", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cortes Generales",
          what := "Tratados o convenios que afecten a la integridad territorial del Estado o a los derechos y deberes fundamentales establecidos en el Título I.",
          quote := "c) Tratados o convenios que afecten a la integridad territorial del Estado o a los derechos y deberes fundamentales establecidos en el Título I."
        }
      ]
    },
    {
      loc := ⟨CE.«a94», "1/d", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cortes Generales",
          what := "Tratados o convenios que impliquen obligaciones financieras para la Hacienda Pública.",
          quote := "d) Tratados o convenios que impliquen obligaciones financieras para la Hacienda Pública."
        }
      ]
    },
    {
      loc := ⟨CE.«a94», "1/e", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cortes Generales",
          what := "Tratados o convenios que supongan modificación o derogación de alguna ley o exijan medidas legislativas para su ejecución.",
          quote := "e) Tratados o convenios que supongan modificación o derogación de alguna ley o exijan medidas legislativas para su ejecución."
        }
      ]
    },
    {
      loc := ⟨CE.«a94», "2", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Congreso de los Diputados",
          what := "El Congreso y el Senado serán inmediatamente informados de la conclusión de los restantes tratados o convenios.",
          quote := "2. El Congreso y el Senado serán inmediatamente informados de la conclusión de los restantes tratados o convenios."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6]
}
theorem cov_a94_ok : cov_a94.ok = true := by decide +kernel
theorem cov_a94_complete : cov_a94.complete = true := by decide +kernel

/-- Artículo 95 (`BOE-A-1978-31229/a95`) -/
noncomputable def cov_a95 : Coverage := {
  sec := CE.«a95»,
  items := [
    {
      loc := ⟨CE.«a95», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "",
          what := "La celebración de un tratado internacional que contenga estipulaciones contrarias a la Constitución exigirá la previa revisión constitucional.",
          quote := "1. La celebración de un tratado internacional que contenga estipulaciones contrarias a la Constitución exigirá la previa revisión constitucional."
        }
      ]
    },
    {
      loc := ⟨CE.«a95», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Gobierno",
          what := "El Gobierno o cualquiera de las Cámaras puede requerir al Tribunal Constitucional para que declare si existe o no esa contradicción.",
          quote := "2. El Gobierno o cualquiera de las Cámaras puede requerir al Tribunal Constitucional para que declare si existe o no esa contradicción."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a95_ok : cov_a95.ok = true := by decide +kernel
theorem cov_a95_complete : cov_a95.complete = true := by decide +kernel

/-- Artículo 96 (`BOE-A-1978-31229/a96`) -/
noncomputable def cov_a96 : Coverage := {
  sec := CE.«a96»,
  items := [
    {
      loc := ⟨CE.«a96», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Los tratados internacionales válidamente celebrados, una vez publicados oficialmente en España, formarán parte del ordenamiento interno. Sus disposiciones sólo podrán ser deroga...",
          quote := "1. Los tratados internacionales válidamente celebrados, una vez publicados oficialmente en España, formarán parte del ordenamiento interno. Sus disposiciones sólo podrán ser derogadas, modificadas o suspendidas en la forma prevista en los propios tratados o de acuerdo con las normas generales del Derecho internacional."
        }
      ]
    },
    {
      loc := ⟨CE.«a96», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "",
          what := "Para la denuncia de los tratados y convenios internacionales se utilizará el mismo procedimiento previsto para su aprobación en el artículo 94.",
          refs := [⟨CE.«a94», "", none⟩],
          quote := "2. Para la denuncia de los tratados y convenios internacionales se utilizará el mismo procedimiento previsto para su aprobación en el artículo 94."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a96_ok : cov_a96.ok = true := by decide +kernel
theorem cov_a96_complete : cov_a96.complete = true := by decide +kernel

/-- Artículo 97 (`BOE-A-1978-31229/a97`) -/
noncomputable def cov_a97 : Coverage := {
  sec := CE.«a97»,
  items := [
    {
      loc := ⟨CE.«a97», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Gobierno",
          what := "El Gobierno dirige la política interior y exterior, la Administración civil y militar y la defensa del Estado. Ejerce la función ejecutiva y la potestad reglamentaria de acuerdo...",
          quote := "El Gobierno dirige la política interior y exterior, la Administración civil y militar y la defensa del Estado. Ejerce la función ejecutiva y la potestad reglamentaria de acuerdo con la Constitución y las leyes."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a97_ok : cov_a97.ok = true := by decide +kernel
theorem cov_a97_complete : cov_a97.complete = true := by decide +kernel

/-- Artículo 98 (`BOE-A-1978-31229/a98`) -/
noncomputable def cov_a98 : Coverage := {
  sec := CE.«a98»,
  items := [
    {
      loc := ⟨CE.«a98», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "El Gobierno",
          what := "El Gobierno se compone del Presidente, de los Vicepresidentes, en su caso, de los Ministros y de los demás miembros que establezca la ley.",
          quote := "1. El Gobierno se compone del Presidente, de los Vicepresidentes, en su caso, de los Ministros y de los demás miembros que establezca la ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a98», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "",
          what := "El Presidente dirige la acción del Gobierno y coordina las funciones de los demás miembros del mismo, sin perjuicio de la competencia y responsabilidad directa de éstos en su ge...",
          exc := ["sin perjuicio de la competencia y responsabilidad directa de éstos en su gestión"],
          quote := "2. El Presidente dirige la acción del Gobierno y coordina las funciones de los demás miembros del mismo, sin perjuicio de la competencia y responsabilidad directa de éstos en su gestión."
        }
      ]
    },
    {
      loc := ⟨CE.«a98», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Los miembros del Gobierno",
          what := "Los miembros del Gobierno no podrán ejercer otras funciones representativas que las propias del mandato parlamentario, ni cualquier otra función pública que no derive de su carg...",
          quote := "3. Los miembros del Gobierno no podrán ejercer otras funciones representativas que las propias del mandato parlamentario, ni cualquier otra función pública que no derive de su cargo, ni actividad profesional o mercantil alguna."
        }
      ]
    },
    {
      loc := ⟨CE.«a98», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley regulará el estatuto e incompatibilidades de los miembros del Gobierno.",
          quote := "4. La ley regulará el estatuto e incompatibilidades de los miembros del Gobierno."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a98_ok : cov_a98.ok = true := by decide +kernel
theorem cov_a98_complete : cov_a98.complete = true := by decide +kernel

/-- Artículo 99 (`BOE-A-1978-31229/a99`) -/
noncomputable def cov_a99 : Coverage := {
  sec := CE.«a99»,
  items := [
    {
      loc := ⟨CE.«a99», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El Rey",
          what := "Después de cada renovación del Congreso de los Diputados, y en los demás supuestos constitucionales en que así proceda, el Rey, previa consulta con los representantes designados...",
          quote := "1. Después de cada renovación del Congreso de los Diputados, y en los demás supuestos constitucionales en que así proceda, el Rey, previa consulta con los representantes designados por los Grupos políticos con representación parlamentaria, y a través del Presidente del Congreso, propondrá un candidato a la Presidencia del Gobierno."
        }
      ]
    },
    {
      loc := ⟨CE.«a99», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "El Congreso de los Diputados",
          what := "El candidato propuesto conforme a lo previsto en el apartado anterior expondrá ante el Congreso de los Diputados el programa político del Gobierno que pretenda formar y solicita...",
          quote := "2. El candidato propuesto conforme a lo previsto en el apartado anterior expondrá ante el Congreso de los Diputados el programa político del Gobierno que pretenda formar y solicitará la confianza de la Cámara."
        }
      ]
    },
    {
      loc := ⟨CE.«a99», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "El Congreso de los Diputados",
          what := "Si el Congreso de los Diputados, por el voto de la mayoría absoluta de sus miembros, otorgare su confianza a dicho candidato, el Rey le nombrará Presidente. De no alcanzarse dic...",
          amt := "mayoría absoluta",
          quote := "3. Si el Congreso de los Diputados, por el voto de la mayoría absoluta de sus miembros, otorgare su confianza a dicho candidato, el Rey le nombrará Presidente. De no alcanzarse dicha mayoría, se someterá la misma propuesta a nueva votación cuarenta y ocho horas después de la anterior, y la confianza se entenderá otorgada si obtuviere la mayoría simple."
        }
      ]
    },
    {
      loc := ⟨CE.«a99», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "",
          what := "Si efectuadas las citadas votaciones no se otorgase la confianza para la investidura, se tramitarán sucesivas propuestas en la forma prevista en los apartados anteriores.",
          quote := "4. Si efectuadas las citadas votaciones no se otorgase la confianza para la investidura, se tramitarán sucesivas propuestas en la forma prevista en los apartados anteriores."
        }
      ]
    },
    {
      loc := ⟨CE.«a99», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "El Rey",
          what := "Si transcurrido el plazo de dos meses, a partir de la primera votación de investidura, ningún candidato hubiere obtenido la confianza del Congreso, el Rey disolverá ambas Cámara...",
          quote := "5. Si transcurrido el plazo de dos meses, a partir de la primera votación de investidura, ningún candidato hubiere obtenido la confianza del Congreso, el Rey disolverá ambas Cámaras y convocará nuevas elecciones con el refrendo del Presidente del Congreso."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a99_ok : cov_a99.ok = true := by decide +kernel
theorem cov_a99_complete : cov_a99.complete = true := by decide +kernel

/-- Artículo 100 (`BOE-A-1978-31229/a100`) -/
noncomputable def cov_a100 : Coverage := {
  sec := CE.«a100»,
  items := [
    {
      loc := ⟨CE.«a100», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Los miembros del Gobierno",
          what := "Los demás miembros del Gobierno serán nombrados y separados por el Rey, a propuesta de su Presidente.",
          quote := "Los demás miembros del Gobierno serán nombrados y separados por el Rey, a propuesta de su Presidente."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a100_ok : cov_a100.ok = true := by decide +kernel
theorem cov_a100_complete : cov_a100.complete = true := by decide +kernel

/-- Artículo 101 (`BOE-A-1978-31229/a101`) -/
noncomputable def cov_a101 : Coverage := {
  sec := CE.«a101»,
  items := [
    {
      loc := ⟨CE.«a101», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "El Gobierno",
          what := "El Gobierno cesa tras la celebración de elecciones generales, en los casos de pérdida de la confianza parlamentaria previstos en la Constitución, o por dimisión o fallecimiento...",
          quote := "1. El Gobierno cesa tras la celebración de elecciones generales, en los casos de pérdida de la confianza parlamentaria previstos en la Constitución, o por dimisión o fallecimiento de su Presidente."
        }
      ]
    },
    {
      loc := ⟨CE.«a101», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno",
          what := "El Gobierno cesante continuará en funciones hasta la toma de posesión del nuevo Gobierno.",
          quote := "2. El Gobierno cesante continuará en funciones hasta la toma de posesión del nuevo Gobierno."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a101_ok : cov_a101.ok = true := by decide +kernel
theorem cov_a101_complete : cov_a101.complete = true := by decide +kernel

/-- Artículo 102 (`BOE-A-1978-31229/a102`) -/
noncomputable def cov_a102 : Coverage := {
  sec := CE.«a102»,
  items := [
    {
      loc := ⟨CE.«a102», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "Los miembros del Gobierno",
          what := "La responsabilidad criminal del Presidente y los demás miembros del Gobierno será exigible, en su caso, ante la Sala de lo Penal del Tribunal Supremo.",
          quote := "1. La responsabilidad criminal del Presidente y los demás miembros del Gobierno será exigible, en su caso, ante la Sala de lo Penal del Tribunal Supremo."
        }
      ]
    },
    {
      loc := ⟨CE.«a102», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Si la acusación fuere por traición o por cualquier delito contra la seguridad del Estado en el ejercicio de sus funciones, sólo podrá ser planteada por iniciativa de la cuarta p...",
          amt := "mayoría absoluta",
          quote := "2. Si la acusación fuere por traición o por cualquier delito contra la seguridad del Estado en el ejercicio de sus funciones, sólo podrá ser planteada por iniciativa de la cuarta parte de los miembros del Congreso, y con la aprobación de la mayoría absoluta del mismo."
        }
      ]
    },
    {
      loc := ⟨CE.«a102», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .exemption,
          who := "",
          what := "La prerrogativa real de gracia no será aplicable a ninguno de los supuestos del presente artículo.",
          quote := "3. La prerrogativa real de gracia no será aplicable a ninguno de los supuestos del presente artículo."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a102_ok : cov_a102.ok = true := by decide +kernel
theorem cov_a102_complete : cov_a102.complete = true := by decide +kernel

/-- Artículo 103 (`BOE-A-1978-31229/a103`) -/
noncomputable def cov_a103 : Coverage := {
  sec := CE.«a103»,
  items := [
    {
      loc := ⟨CE.«a103», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "La Administración Pública",
          what := "La Administración Pública sirve con objetividad los intereses generales y actúa de acuerdo con los principios de eficacia, jerarquía, descentralización, desconcentración y coord...",
          quote := "1. La Administración Pública sirve con objetividad los intereses generales y actúa de acuerdo con los principios de eficacia, jerarquía, descentralización, desconcentración y coordinación, con sometimiento pleno a la ley y al Derecho."
        }
      ]
    },
    {
      loc := ⟨CE.«a103», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "La Administración Pública",
          what := "Los órganos de la Administración del Estado son creados, regidos y coordinados de acuerdo con la ley.",
          quote := "2. Los órganos de la Administración del Estado son creados, regidos y coordinados de acuerdo con la ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a103», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley regulará el estatuto de los funcionarios públicos, el acceso a la función pública de acuerdo con los principios de mérito y capacidad, las peculiaridades del ejercicio de...",
          quote := "3. La ley regulará el estatuto de los funcionarios públicos, el acceso a la función pública de acuerdo con los principios de mérito y capacidad, las peculiaridades del ejercicio de su derecho a sindicación, el sistema de incompatibilidades y las garantías para la imparcialidad en el ejercicio de sus funciones."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a103_ok : cov_a103.ok = true := by decide +kernel
theorem cov_a103_complete : cov_a103.complete = true := by decide +kernel

/-- Artículo 104 (`BOE-A-1978-31229/a104`) -/
noncomputable def cov_a104 : Coverage := {
  sec := CE.«a104»,
  items := [
    {
      loc := ⟨CE.«a104», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Fuerzas y Cuerpos de seguridad",
          what := "Las Fuerzas y Cuerpos de seguridad, bajo la dependencia del Gobierno, tendrán como misión proteger el libre ejercicio de los derechos y libertades y garantizar la seguridad ciud...",
          quote := "1. Las Fuerzas y Cuerpos de seguridad, bajo la dependencia del Gobierno, tendrán como misión proteger el libre ejercicio de los derechos y libertades y garantizar la seguridad ciudadana."
        }
      ]
    },
    {
      loc := ⟨CE.«a104», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "Una ley orgánica determinará las funciones, principios básicos de actuación y estatutos de las Fuerzas y Cuerpos de seguridad.",
          quote := "2. Una ley orgánica determinará las funciones, principios básicos de actuación y estatutos de las Fuerzas y Cuerpos de seguridad."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a104_ok : cov_a104.ok = true := by decide +kernel
theorem cov_a104_complete : cov_a104.complete = true := by decide +kernel

/-- Artículo 105 (`BOE-A-1978-31229/a105`) -/
noncomputable def cov_a105 : Coverage := {
  sec := CE.«a105»,
  items := [
    {
      loc := ⟨CE.«a105», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley regulará:",
          quote := "La ley regulará:"
        }
      ]
    },
    {
      loc := ⟨CE.«a105», "a", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La audiencia de los ciudadanos, directamente o a través de las organizaciones y asociaciones reconocidas por la ley, en el procedimiento de elaboración de las disposiciones admi...",
          quote := "a) La audiencia de los ciudadanos, directamente o a través de las organizaciones y asociaciones reconocidas por la ley, en el procedimiento de elaboración de las disposiciones administrativas que les afecten."
        }
      ]
    },
    {
      loc := ⟨CE.«a105», "b", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "El acceso de los ciudadanos a los archivos y registros administrativos, salvo en lo que afecte a la seguridad y defensa del Estado, la averiguación de los delitos y la intimidad...",
          exc := ["salvo en lo que afecte a la seguridad y defensa del Estado, la averiguación de los delitos y la"],
          quote := "b) El acceso de los ciudadanos a los archivos y registros administrativos, salvo en lo que afecte a la seguridad y defensa del Estado, la averiguación de los delitos y la intimidad de las personas."
        }
      ]
    },
    {
      loc := ⟨CE.«a105», "c", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "El procedimiento a través del cual deben producirse los actos administrativos, garantizando, cuando proceda, la audiencia del interesado.",
          cond := ["cuando proceda"],
          quote := "c) El procedimiento a través del cual deben producirse los actos administrativos, garantizando, cuando proceda, la audiencia del interesado."
        }
      ]
    }
  ],
  worded := [none, some 0, some 1, some 2]
}
theorem cov_a105_ok : cov_a105.ok = true := by decide +kernel
theorem cov_a105_complete : cov_a105.complete = true := by decide +kernel

/-- Artículo 106 (`BOE-A-1978-31229/a106`) -/
noncomputable def cov_a106 : Coverage := {
  sec := CE.«a106»,
  items := [
    {
      loc := ⟨CE.«a106», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Los Jueces y Tribunales",
          what := "Los Tribunales controlan la potestad reglamentaria y la legalidad de la actuación administrativa, así como el sometimiento de ésta a los fines que la justifican.",
          quote := "1. Los Tribunales controlan la potestad reglamentaria y la legalidad de la actuación administrativa, así como el sometimiento de ésta a los fines que la justifican."
        }
      ]
    },
    {
      loc := ⟨CE.«a106», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los particulares",
          what := "Los particulares, en los términos establecidos por la ley, tendrán derecho a ser indemnizados por toda lesión que sufran en cualquiera de sus bienes y derechos, salvo en los cas...",
          cond := ["siempre que la lesión sea consecuencia del funcionamiento de los servicios públicos"],
          exc := ["salvo en los casos de fuerza mayor, siempre que la lesión sea consecuencia del funcionamiento de"],
          quote := "2. Los particulares, en los términos establecidos por la ley, tendrán derecho a ser indemnizados por toda lesión que sufran en cualquiera de sus bienes y derechos, salvo en los casos de fuerza mayor, siempre que la lesión sea consecuencia del funcionamiento de los servicios públicos."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a106_ok : cov_a106.ok = true := by decide +kernel
theorem cov_a106_complete : cov_a106.complete = true := by decide +kernel

/-- Artículo 107 (`BOE-A-1978-31229/a107`) -/
noncomputable def cov_a107 : Coverage := {
  sec := CE.«a107»,
  items := [
    {
      loc := ⟨CE.«a107», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Consejo de Estado",
          what := "El Consejo de Estado es el supremo órgano consultivo del Gobierno. Una ley orgánica regulará su composición y competencia.",
          quote := "El Consejo de Estado es el supremo órgano consultivo del Gobierno. Una ley orgánica regulará su composición y competencia."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a107_ok : cov_a107.ok = true := by decide +kernel
theorem cov_a107_complete : cov_a107.complete = true := by decide +kernel

/-- Artículo 108 (`BOE-A-1978-31229/a108`) -/
noncomputable def cov_a108 : Coverage := {
  sec := CE.«a108»,
  items := [
    {
      loc := ⟨CE.«a108», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno",
          what := "El Gobierno responde solidariamente en su gestión política ante el Congreso de los Diputados.",
          quote := "El Gobierno responde solidariamente en su gestión política ante el Congreso de los Diputados."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a108_ok : cov_a108.ok = true := by decide +kernel
theorem cov_a108_complete : cov_a108.complete = true := by decide +kernel

/-- Artículo 109 (`BOE-A-1978-31229/a109`) -/
noncomputable def cov_a109 : Coverage := {
  sec := CE.«a109»,
  items := [
    {
      loc := ⟨CE.«a109», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Cámaras",
          what := "Las Cámaras y sus Comisiones podrán recabar, a través de los Presidentes de aquéllas, la información y ayuda que precisen del Gobierno y de sus Departamentos y de cualesquiera a...",
          quote := "Las Cámaras y sus Comisiones podrán recabar, a través de los Presidentes de aquéllas, la información y ayuda que precisen del Gobierno y de sus Departamentos y de cualesquiera autoridades del Estado y de las Comunidades Autónomas."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a109_ok : cov_a109.ok = true := by decide +kernel
theorem cov_a109_complete : cov_a109.complete = true := by decide +kernel

/-- Artículo 110 (`BOE-A-1978-31229/a110`) -/
noncomputable def cov_a110 : Coverage := {
  sec := CE.«a110»,
  items := [
    {
      loc := ⟨CE.«a110», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Las Cámaras",
          what := "Las Cámaras y sus Comisiones pueden reclamar la presencia de los miembros del Gobierno.",
          quote := "1. Las Cámaras y sus Comisiones pueden reclamar la presencia de los miembros del Gobierno."
        }
      ]
    },
    {
      loc := ⟨CE.«a110», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Los miembros del Gobierno",
          what := "Los miembros del Gobierno tienen acceso a las sesiones de las Cámaras y a sus Comisiones y la facultad de hacerse oír en ellas, y podrán solicitar que informen ante las mismas f...",
          quote := "2. Los miembros del Gobierno tienen acceso a las sesiones de las Cámaras y a sus Comisiones y la facultad de hacerse oír en ellas, y podrán solicitar que informen ante las mismas funcionarios de sus Departamentos."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a110_ok : cov_a110.ok = true := by decide +kernel
theorem cov_a110_complete : cov_a110.complete = true := by decide +kernel

/-- Artículo 111 (`BOE-A-1978-31229/a111`) -/
noncomputable def cov_a111 : Coverage := {
  sec := CE.«a111»,
  items := [
    {
      loc := ⟨CE.«a111», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno",
          what := "El Gobierno y cada uno de sus miembros están sometidos a las interpelaciones y preguntas que se le formulen en las Cámaras. Para esta clase de debate los Reglamentos establecerá...",
          quote := "1. El Gobierno y cada uno de sus miembros están sometidos a las interpelaciones y preguntas que se le formulen en las Cámaras. Para esta clase de debate los Reglamentos establecerán un tiempo mínimo semanal."
        }
      ]
    },
    {
      loc := ⟨CE.«a111», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Toda interpelación podrá dar lugar a una moción en la que la Cámara manifieste su posición.",
          quote := "2. Toda interpelación podrá dar lugar a una moción en la que la Cámara manifieste su posición."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a111_ok : cov_a111.ok = true := by decide +kernel
theorem cov_a111_complete : cov_a111.complete = true := by decide +kernel

/-- Artículo 112 (`BOE-A-1978-31229/a112`) -/
noncomputable def cov_a112 : Coverage := {
  sec := CE.«a112»,
  items := [
    {
      loc := ⟨CE.«a112», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "El Presidente del Gobierno",
          what := "El Presidente del Gobierno, previa deliberación del Consejo de Ministros, puede plantear ante el Congreso de los Diputados la cuestión de confianza sobre su programa o sobre una...",
          cond := ["cuando vote a favor de la misma la mayoría simple de los Diputados"],
          amt := "mayoría simple",
          quote := "El Presidente del Gobierno, previa deliberación del Consejo de Ministros, puede plantear ante el Congreso de los Diputados la cuestión de confianza sobre su programa o sobre una declaración de política general. La confianza se entenderá otorgada cuando vote a favor de la misma la mayoría simple de los Diputados."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a112_ok : cov_a112.ok = true := by decide +kernel
theorem cov_a112_complete : cov_a112.complete = true := by decide +kernel

/-- Artículo 113 (`BOE-A-1978-31229/a113`) -/
noncomputable def cov_a113 : Coverage := {
  sec := CE.«a113»,
  items := [
    {
      loc := ⟨CE.«a113», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Congreso de los Diputados",
          what := "El Congreso de los Diputados puede exigir la responsabilidad política del Gobierno mediante la adopción por mayoría absoluta de la moción de censura.",
          amt := "mayoría absoluta",
          quote := "1. El Congreso de los Diputados puede exigir la responsabilidad política del Gobierno mediante la adopción por mayoría absoluta de la moción de censura."
        }
      ]
    },
    {
      loc := ⟨CE.«a113», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "",
          what := "La moción de censura deberá ser propuesta al menos por la décima parte de los Diputados, y habrá de incluir un candidato a la Presidencia del Gobierno.",
          quote := "2. La moción de censura deberá ser propuesta al menos por la décima parte de los Diputados, y habrá de incluir un candidato a la Presidencia del Gobierno."
        }
      ]
    },
    {
      loc := ⟨CE.«a113», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "",
          what := "La moción de censura no podrá ser votada hasta que transcurran cinco días desde su presentación. En los dos primeros días de dicho plazo podrán presentarse mociones alternativas.",
          quote := "3. La moción de censura no podrá ser votada hasta que transcurran cinco días desde su presentación. En los dos primeros días de dicho plazo podrán presentarse mociones alternativas."
        }
      ]
    },
    {
      loc := ⟨CE.«a113», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El Congreso de los Diputados",
          what := "Si la moción de censura no fuere aprobada por el Congreso, sus signatarios no podrán presentar otra durante el mismo período de sesiones.",
          quote := "4. Si la moción de censura no fuere aprobada por el Congreso, sus signatarios no podrán presentar otra durante el mismo período de sesiones."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a113_ok : cov_a113.ok = true := by decide +kernel
theorem cov_a113_complete : cov_a113.complete = true := by decide +kernel

/-- Artículo 114 (`BOE-A-1978-31229/a114`) -/
noncomputable def cov_a114 : Coverage := {
  sec := CE.«a114»,
  items := [
    {
      loc := ⟨CE.«a114», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Congreso de los Diputados",
          what := "Si el Congreso niega su confianza al Gobierno, éste presentará su dimisión al Rey, procediéndose a continuación a la designación de Presidente del Gobierno, según lo dispuesto e...",
          refs := [⟨CE.«a99», "", none⟩],
          quote := "1. Si el Congreso niega su confianza al Gobierno, éste presentará su dimisión al Rey, procediéndose a continuación a la designación de Presidente del Gobierno, según lo dispuesto en el artículo 99."
        }
      ]
    },
    {
      loc := ⟨CE.«a114», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Congreso de los Diputados",
          what := "Si el Congreso adopta una moción de censura, el Gobierno presentará su dimisión al Rey y el candidato incluido en aquélla se entenderá investido de la confianza de la Cámara a l...",
          refs := [⟨CE.«a99», "", none⟩],
          quote := "2. Si el Congreso adopta una moción de censura, el Gobierno presentará su dimisión al Rey y el candidato incluido en aquélla se entenderá investido de la confianza de la Cámara a los efectos previstos en el artículo 99. El Rey le nombrará Presidente del Gobierno."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a114_ok : cov_a114.ok = true := by decide +kernel
theorem cov_a114_complete : cov_a114.complete = true := by decide +kernel

/-- Artículo 115 (`BOE-A-1978-31229/a115`) -/
noncomputable def cov_a115 : Coverage := {
  sec := CE.«a115»,
  items := [
    {
      loc := ⟨CE.«a115», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "El Presidente del Gobierno",
          what := "El Presidente del Gobierno, previa deliberación del Consejo de Ministros, y bajo su exclusiva responsabilidad, podrá proponer la disolución del Congreso, del Senado o de las Cor...",
          quote := "1. El Presidente del Gobierno, previa deliberación del Consejo de Ministros, y bajo su exclusiva responsabilidad, podrá proponer la disolución del Congreso, del Senado o de las Cortes Generales, que será decretada por el Rey. El decreto de disolución fijará la fecha de las elecciones."
        }
      ]
    },
    {
      loc := ⟨CE.«a115», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "",
          what := "La propuesta de disolución no podrá presentarse cuando esté en trámite una moción de censura.",
          cond := ["cuando esté en trámite una moción de censura"],
          quote := "2. La propuesta de disolución no podrá presentarse cuando esté en trámite una moción de censura."
        }
      ]
    },
    {
      loc := ⟨CE.«a115», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "",
          what := "No procederá nueva disolución antes de que transcurra un año desde la anterior, salvo lo dispuesto en el artículo 99, apartado 5.",
          exc := ["salvo lo dispuesto en el artículo 99, apartado 5"],
          refs := [⟨CE.«a99», "5", some 4⟩],
          quote := "3. No procederá nueva disolución antes de que transcurra un año desde la anterior, salvo lo dispuesto en el artículo 99, apartado 5."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a115_ok : cov_a115.ok = true := by decide +kernel
theorem cov_a115_complete : cov_a115.complete = true := by decide +kernel

/-- Artículo 116 (`BOE-A-1978-31229/a116`) -/
noncomputable def cov_a116 : Coverage := {
  sec := CE.«a116»,
  items := [
    {
      loc := ⟨CE.«a116», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "Una ley orgánica regulará los estados de alarma, de excepción y de sitio, y las competencias y limitaciones correspondientes.",
          quote := "1. Una ley orgánica regulará los estados de alarma, de excepción y de sitio, y las competencias y limitaciones correspondientes."
        }
      ]
    },
    {
      loc := ⟨CE.«a116», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El Estado",
          what := "El estado de alarma será declarado por el Gobierno mediante decreto acordado en Consejo de Ministros por un plazo máximo de quince días, dando cuenta al Congreso de los Diputado...",
          when := "máximo de quince días",
          quote := "2. El estado de alarma será declarado por el Gobierno mediante decreto acordado en Consejo de Ministros por un plazo máximo de quince días, dando cuenta al Congreso de los Diputados, reunido inmediatamente al efecto y sin cuya autorización no podrá ser prorrogado dicho plazo. El decreto determinará el ámbito territorial a que se extienden los efectos de la declaración."
        }
      ]
    },
    {
      loc := ⟨CE.«a116», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El Estado",
          what := "El estado de excepción será declarado por el Gobierno mediante decreto acordado en Consejo de Ministros, previa autorización del Congreso de los Diputados. La autorización y pro...",
          cond := ["previa autorización del Congreso de los Diputados"],
          quote := "3. El estado de excepción será declarado por el Gobierno mediante decreto acordado en Consejo de Ministros, previa autorización del Congreso de los Diputados. La autorización y proclamación del estado de excepción deberá determinar expresamente los efectos del mismo, el ámbito territorial a que se extiende y su duración, que no podrá exceder de treinta días, prorrogables por otro plazo igual, con los mismos requisitos."
        }
      ]
    },
    {
      loc := ⟨CE.«a116», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Estado",
          what := "El estado de sitio será declarado por la mayoría absoluta del Congreso de los Diputados, a propuesta exclusiva del Gobierno. El Congreso determinará su ámbito territorial, durac...",
          amt := "mayoría absoluta",
          quote := "4. El estado de sitio será declarado por la mayoría absoluta del Congreso de los Diputados, a propuesta exclusiva del Gobierno. El Congreso determinará su ámbito territorial, duración y condiciones."
        }
      ]
    },
    {
      loc := ⟨CE.«a116», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Las Cámaras",
          what := "No podrá procederse a la disolución del Congreso mientras estén declarados algunos de los estados comprendidos en el presente artículo, quedando automáticamente convocadas las C...",
          quote := "5. No podrá procederse a la disolución del Congreso mientras estén declarados algunos de los estados comprendidos en el presente artículo, quedando automáticamente convocadas las Cámaras si no estuvieren en período de sesiones. Su funcionamiento, así como el de los demás poderes constitucionales del Estado, no podrán interrumpirse durante la vigencia de estos estados."
        },
        {
          kind := .other,
          who := "El Congreso de los Diputados",
          what := "Disuelto el Congreso o expirado su mandato, si se produjere alguna de las situaciones que dan lugar a cualquiera de dichos estados, las competencias del Congreso serán asumidas...",
          quote := "Disuelto el Congreso o expirado su mandato, si se produjere alguna de las situaciones que dan lugar a cualquiera de dichos estados, las competencias del Congreso serán asumidas por su Diputación Permanente."
        }
      ]
    },
    {
      loc := ⟨CE.«a116», "6", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El legislador (la ley)",
          what := "La declaración de los estados de alarma, de excepción y de sitio no modificarán el principio de responsabilidad del Gobierno y de sus agentes reconocidos en la Constitución y en...",
          quote := "6. La declaración de los estados de alarma, de excepción y de sitio no modificarán el principio de responsabilidad del Gobierno y de sus agentes reconocidos en la Constitución y en las leyes."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a116_ok : cov_a116.ok = true := by decide +kernel
theorem cov_a116_complete : cov_a116.complete = true := by decide +kernel

/-- Artículo 117 (`BOE-A-1978-31229/a117`) -/
noncomputable def cov_a117 : Coverage := {
  sec := CE.«a117»,
  items := [
    {
      loc := ⟨CE.«a117», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .exemption,
          who := "El legislador (la ley)",
          what := "La justicia emana del pueblo y se administra en nombre del Rey por Jueces y Magistrados integrantes del poder judicial, independientes, inamovibles, responsables y sometidos úni...",
          quote := "1. La justicia emana del pueblo y se administra en nombre del Rey por Jueces y Magistrados integrantes del poder judicial, independientes, inamovibles, responsables y sometidos únicamente al imperio de la ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a117», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Los Jueces y Tribunales",
          what := "Los Jueces y Magistrados no podrán ser separados, suspendidos, trasladados ni jubilados, sino por alguna de las causas y con las garantías previstas en la ley.",
          quote := "2. Los Jueces y Magistrados no podrán ser separados, suspendidos, trasladados ni jubilados, sino por alguna de las causas y con las garantías previstas en la ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a117», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Los Jueces y Tribunales",
          what := "El ejercicio de la potestad jurisdiccional en todo tipo de procesos, juzgando y haciendo ejecutar lo juzgado, corresponde exclusivamente a los Juzgados y Tribunales determinados...",
          quote := "3. El ejercicio de la potestad jurisdiccional en todo tipo de procesos, juzgando y haciendo ejecutar lo juzgado, corresponde exclusivamente a los Juzgados y Tribunales determinados por las leyes, según las normas de competencia y procedimiento que las mismas establezcan."
        }
      ]
    },
    {
      loc := ⟨CE.«a117», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Los Jueces y Tribunales",
          what := "Los Juzgados y Tribunales no ejercerán más funciones que las señaladas en el apartado anterior y las que expresamente les sean atribuidas por ley en garantía de cualquier derecho.",
          quote := "4. Los Juzgados y Tribunales no ejercerán más funciones que las señaladas en el apartado anterior y las que expresamente les sean atribuidas por ley en garantía de cualquier derecho."
        }
      ]
    },
    {
      loc := ⟨CE.«a117», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Los Jueces y Tribunales",
          what := "El principio de unidad jurisdiccional es la base de la organización y funcionamiento de los Tribunales. La ley regulará el ejercicio de la jurisdicción militar en el ámbito estr...",
          quote := "5. El principio de unidad jurisdiccional es la base de la organización y funcionamiento de los Tribunales. La ley regulará el ejercicio de la jurisdicción militar en el ámbito estrictamente castrense y en los supuestos de estado de sitio, de acuerdo con los principios de la Constitución."
        }
      ]
    },
    {
      loc := ⟨CE.«a117», "6", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Los Jueces y Tribunales",
          what := "Se prohíben los Tribunales de excepción.",
          quote := "6. Se prohíben los Tribunales de excepción."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a117_ok : cov_a117.ok = true := by decide +kernel
theorem cov_a117_complete : cov_a117.complete = true := by decide +kernel

/-- Artículo 118 (`BOE-A-1978-31229/a118`) -/
noncomputable def cov_a118 : Coverage := {
  sec := CE.«a118»,
  items := [
    {
      loc := ⟨CE.«a118», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los Jueces y Tribunales",
          what := "Es obligado cumplir las sentencias y demás resoluciones firmes de los Jueces y Tribunales, así como prestar la colaboración requerida por éstos en el curso del proceso y en la e...",
          quote := "Es obligado cumplir las sentencias y demás resoluciones firmes de los Jueces y Tribunales, así como prestar la colaboración requerida por éstos en el curso del proceso y en la ejecución de lo resuelto."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a118_ok : cov_a118.ok = true := by decide +kernel
theorem cov_a118_complete : cov_a118.complete = true := by decide +kernel

/-- Artículo 119 (`BOE-A-1978-31229/a119`) -/
noncomputable def cov_a119 : Coverage := {
  sec := CE.«a119»,
  items := [
    {
      loc := ⟨CE.«a119», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "La justicia será gratuita cuando así lo disponga la ley y, en todo caso, respecto de quienes acrediten insuficiencia de recursos para litigar.",
          cond := ["cuando así lo disponga la ley y"],
          quote := "La justicia será gratuita cuando así lo disponga la ley y, en todo caso, respecto de quienes acrediten insuficiencia de recursos para litigar."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a119_ok : cov_a119.ok = true := by decide +kernel
theorem cov_a119_complete : cov_a119.complete = true := by decide +kernel

/-- Artículo 120 (`BOE-A-1978-31229/a120`) -/
noncomputable def cov_a120 : Coverage := {
  sec := CE.«a120»,
  items := [
    {
      loc := ⟨CE.«a120», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "El legislador (la ley)",
          what := "Las actuaciones judiciales serán públicas, con las excepciones que prevean las leyes de procedimiento.",
          quote := "1. Las actuaciones judiciales serán públicas, con las excepciones que prevean las leyes de procedimiento."
        }
      ]
    },
    {
      loc := ⟨CE.«a120», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "",
          what := "El procedimiento será predominantemente oral, sobre todo en materia criminal.",
          quote := "2. El procedimiento será predominantemente oral, sobre todo en materia criminal."
        }
      ]
    },
    {
      loc := ⟨CE.«a120», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "",
          what := "Las sentencias serán siempre motivadas y se pronunciarán en audiencia pública.",
          quote := "3. Las sentencias serán siempre motivadas y se pronunciarán en audiencia pública."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a120_ok : cov_a120.ok = true := by decide +kernel
theorem cov_a120_complete : cov_a120.complete = true := by decide +kernel

/-- Artículo 121 (`BOE-A-1978-31229/a121`) -/
noncomputable def cov_a121 : Coverage := {
  sec := CE.«a121»,
  items := [
    {
      loc := ⟨CE.«a121», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "La Administración Pública",
          what := "Los daños causados por error judicial, así como los que sean consecuencia del funcionamiento anormal de la Administración de Justicia, darán derecho a una indemnización a cargo...",
          quote := "Los daños causados por error judicial, así como los que sean consecuencia del funcionamiento anormal de la Administración de Justicia, darán derecho a una indemnización a cargo del Estado, conforme a la ley."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a121_ok : cov_a121.ok = true := by decide +kernel
theorem cov_a121_complete : cov_a121.complete = true := by decide +kernel

/-- Artículo 122 (`BOE-A-1978-31229/a122`) -/
noncomputable def cov_a122 : Coverage := {
  sec := CE.«a122»,
  items := [
    {
      loc := ⟨CE.«a122», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "La ley orgánica del poder judicial determinará la constitución, funcionamiento y gobierno de los Juzgados y Tribunales, así como el estatuto jurídico de los Jueces y Magistrados...",
          quote := "1. La ley orgánica del poder judicial determinará la constitución, funcionamiento y gobierno de los Juzgados y Tribunales, así como el estatuto jurídico de los Jueces y Magistrados de carrera, que formarán un Cuerpo único, y del personal al servicio de la Administración de Justicia."
        }
      ]
    },
    {
      loc := ⟨CE.«a122», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Consejo General del Poder Judicial",
          what := "El Consejo General del Poder Judicial es el órgano de gobierno del mismo. La ley orgánica establecerá su estatuto y el régimen de incompatibilidades de sus miembros y sus funcio...",
          quote := "2. El Consejo General del Poder Judicial es el órgano de gobierno del mismo. La ley orgánica establecerá su estatuto y el régimen de incompatibilidades de sus miembros y sus funciones, en particular en materia de nombramientos, ascensos, inspección y régimen disciplinario."
        }
      ]
    },
    {
      loc := ⟨CE.«a122», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "El Consejo General del Poder Judicial",
          what := "El Consejo General del Poder Judicial estará integrado por el Presidente del Tribunal Supremo, que lo presidirá, y por veinte miembros nombrados por el Rey por un período de cin...",
          amt := "veinte miembros",
          quote := "3. El Consejo General del Poder Judicial estará integrado por el Presidente del Tribunal Supremo, que lo presidirá, y por veinte miembros nombrados por el Rey por un período de cinco años. De éstos, doce entre Jueces y Magistrados de todas las categorías judiciales, en los términos que establezca la ley orgánica; cuatro a propuesta del Congreso de los Diputados, y cuatro a propuesta del Senado, elegidos en ambos casos por mayoría de tres quintos de sus miembros, entre abogados y otros juristas, todos ellos de reconocida competencia y con más de quince años de ejercicio en su profesión."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a122_ok : cov_a122.ok = true := by decide +kernel
theorem cov_a122_complete : cov_a122.complete = true := by decide +kernel

/-- Artículo 123 (`BOE-A-1978-31229/a123`) -/
noncomputable def cov_a123 : Coverage := {
  sec := CE.«a123»,
  items := [
    {
      loc := ⟨CE.«a123», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "El Tribunal Supremo",
          what := "El Tribunal Supremo, con jurisdicción en toda España, es el órgano jurisdiccional superior en todos los órdenes, salvo lo dispuesto en materia de garantías constitucionales.",
          exc := ["salvo lo dispuesto en materia de garantías constitucionales"],
          quote := "1. El Tribunal Supremo, con jurisdicción en toda España, es el órgano jurisdiccional superior en todos los órdenes, salvo lo dispuesto en materia de garantías constitucionales."
        }
      ]
    },
    {
      loc := ⟨CE.«a123», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "El Presidente del Tribunal Supremo será nombrado por el Rey, a propuesta del Consejo General del Poder Judicial, en la forma que determine la ley.",
          quote := "2. El Presidente del Tribunal Supremo será nombrado por el Rey, a propuesta del Consejo General del Poder Judicial, en la forma que determine la ley."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a123_ok : cov_a123.ok = true := by decide +kernel
theorem cov_a123_complete : cov_a123.complete = true := by decide +kernel

/-- Artículo 124 (`BOE-A-1978-31229/a124`) -/
noncomputable def cov_a124 : Coverage := {
  sec := CE.«a124»,
  items := [
    {
      loc := ⟨CE.«a124», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Ministerio Fiscal",
          what := "El Ministerio Fiscal, sin perjuicio de las funciones encomendadas a otros órganos, tiene por misión promover la acción de la justicia en defensa de la legalidad, de los derechos...",
          exc := ["sin perjuicio de las funciones encomendadas a otros órganos, tiene por misión promover la acción de la just"],
          quote := "1. El Ministerio Fiscal, sin perjuicio de las funciones encomendadas a otros órganos, tiene por misión promover la acción de la justicia en defensa de la legalidad, de los derechos de los ciudadanos y del interés público tutelado por la ley, de oficio o a petición de los interesados, así como velar por la independencia de los Tribunales y procurar ante éstos la satisfacción del interés social."
        }
      ]
    },
    {
      loc := ⟨CE.«a124», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El Ministerio Fiscal",
          what := "El Ministerio Fiscal ejerce sus funciones por medio de órganos propios conforme a los principios de unidad de actuación y dependencia jerárquica y con sujeción, en todo caso, a...",
          quote := "2. El Ministerio Fiscal ejerce sus funciones por medio de órganos propios conforme a los principios de unidad de actuación y dependencia jerárquica y con sujeción, en todo caso, a los de legalidad e imparcialidad."
        }
      ]
    },
    {
      loc := ⟨CE.«a124», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley regulará el estatuto orgánico del Ministerio Fiscal.",
          quote := "3. La ley regulará el estatuto orgánico del Ministerio Fiscal."
        }
      ]
    },
    {
      loc := ⟨CE.«a124», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Fiscal General del Estado",
          what := "El Fiscal General del Estado será nombrado por el Rey, a propuesta del Gobierno, oído el Consejo General del Poder Judicial.",
          quote := "4. El Fiscal General del Estado será nombrado por el Rey, a propuesta del Gobierno, oído el Consejo General del Poder Judicial."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a124_ok : cov_a124.ok = true := by decide +kernel
theorem cov_a124_complete : cov_a124.complete = true := by decide +kernel

/-- Artículo 125 (`BOE-A-1978-31229/a125`) -/
noncomputable def cov_a125 : Coverage := {
  sec := CE.«a125»,
  items := [
    {
      loc := ⟨CE.«a125», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Los ciudadanos",
          what := "Los ciudadanos podrán ejercer la acción popular y participar en la Administración de Justicia mediante la institución del Jurado, en la forma y con respecto a aquellos procesos...",
          quote := "Los ciudadanos podrán ejercer la acción popular y participar en la Administración de Justicia mediante la institución del Jurado, en la forma y con respecto a aquellos procesos penales que la ley determine, así como en los Tribunales consuetudinarios y tradicionales."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a125_ok : cov_a125.ok = true := by decide +kernel
theorem cov_a125_complete : cov_a125.complete = true := by decide +kernel

/-- Artículo 126 (`BOE-A-1978-31229/a126`) -/
noncomputable def cov_a126 : Coverage := {
  sec := CE.«a126»,
  items := [
    {
      loc := ⟨CE.«a126», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "Los Jueces y Tribunales",
          what := "La policía judicial depende de los Jueces, de los Tribunales y del Ministerio Fiscal en sus funciones de averiguación del delito y descubrimiento y aseguramiento del delincuente...",
          quote := "La policía judicial depende de los Jueces, de los Tribunales y del Ministerio Fiscal en sus funciones de averiguación del delito y descubrimiento y aseguramiento del delincuente, en los términos que la ley establezca."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a126_ok : cov_a126.ok = true := by decide +kernel
theorem cov_a126_complete : cov_a126.complete = true := by decide +kernel

/-- Artículo 127 (`BOE-A-1978-31229/a127`) -/
noncomputable def cov_a127 : Coverage := {
  sec := CE.«a127»,
  items := [
    {
      loc := ⟨CE.«a127», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Los Jueces y Tribunales",
          what := "Los Jueces y Magistrados así como los Fiscales, mientras se hallen en activo, no podrán desempeñar otros cargos públicos, ni pertenecer a partidos políticos o sindicatos. La ley...",
          quote := "1. Los Jueces y Magistrados así como los Fiscales, mientras se hallen en activo, no podrán desempeñar otros cargos públicos, ni pertenecer a partidos políticos o sindicatos. La ley establecerá el sistema y modalidades de asociación profesional de los Jueces, Magistrados y Fiscales."
        }
      ]
    },
    {
      loc := ⟨CE.«a127», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley establecerá el régimen de incompatibilidades de los miembros del poder judicial, que deberá asegurar la total independencia de los mismos.",
          quote := "2. La ley establecerá el régimen de incompatibilidades de los miembros del poder judicial, que deberá asegurar la total independencia de los mismos."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a127_ok : cov_a127.ok = true := by decide +kernel
theorem cov_a127_complete : cov_a127.complete = true := by decide +kernel

/-- Artículo 128 (`BOE-A-1978-31229/a128`) -/
noncomputable def cov_a128 : Coverage := {
  sec := CE.«a128»,
  items := [
    {
      loc := ⟨CE.«a128», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "",
          what := "Toda la riqueza del país en sus distintas formas y sea cual fuere su titularidad está subordinada al interés general.",
          quote := "1. Toda la riqueza del país en sus distintas formas y sea cual fuere su titularidad está subordinada al interés general."
        }
      ]
    },
    {
      loc := ⟨CE.«a128», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "Se reconoce la iniciativa pública en la actividad económica. Mediante ley se podrá reservar al sector público recursos o servicios esenciales, especialmente en caso de monopolio...",
          cond := ["en caso de monopolio y asimismo acordar la intervención de empresas cuando así lo exigiere"],
          quote := "2. Se reconoce la iniciativa pública en la actividad económica. Mediante ley se podrá reservar al sector público recursos o servicios esenciales, especialmente en caso de monopolio y asimismo acordar la intervención de empresas cuando así lo exigiere el interés general."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a128_ok : cov_a128.ok = true := by decide +kernel
theorem cov_a128_complete : cov_a128.complete = true := by decide +kernel

/-- Artículo 129 (`BOE-A-1978-31229/a129`) -/
noncomputable def cov_a129 : Coverage := {
  sec := CE.«a129»,
  items := [
    {
      loc := ⟨CE.«a129», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley establecerá las formas de participación de los interesados en la Seguridad Social y en la actividad de los organismos públicos cuya función afecte directamente a la calid...",
          quote := "1. La ley establecerá las formas de participación de los interesados en la Seguridad Social y en la actividad de los organismos públicos cuya función afecte directamente a la calidad de la vida o al bienestar general."
        }
      ]
    },
    {
      loc := ⟨CE.«a129», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos promoverán eficazmente las diversas formas de participación en la empresa y fomentarán, mediante una legislación adecuada, las sociedades cooperativas. Tamb...",
          quote := "2. Los poderes públicos promoverán eficazmente las diversas formas de participación en la empresa y fomentarán, mediante una legislación adecuada, las sociedades cooperativas. También establecerán los medios que faciliten el acceso de los trabajadores a la propiedad de los medios de producción."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a129_ok : cov_a129.ok = true := by decide +kernel
theorem cov_a129_complete : cov_a129.complete = true := by decide +kernel

/-- Artículo 130 (`BOE-A-1978-31229/a130`) -/
noncomputable def cov_a130 : Coverage := {
  sec := CE.«a130»,
  items := [
    {
      loc := ⟨CE.«a130», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los poderes públicos",
          what := "Los poderes públicos atenderán a la modernización y desarrollo de todos los sectores económicos y, en particular, de la agricultura, de la ganadería, de la pesca y de la artesan...",
          quote := "1. Los poderes públicos atenderán a la modernización y desarrollo de todos los sectores económicos y, en particular, de la agricultura, de la ganadería, de la pesca y de la artesanía, a fin de equiparar el nivel de vida de todos los españoles."
        }
      ]
    },
    {
      loc := ⟨CE.«a130», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "",
          what := "Con el mismo fin, se dispensará un tratamiento especial a las zonas de montaña.",
          quote := "2. Con el mismo fin, se dispensará un tratamiento especial a las zonas de montaña."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a130_ok : cov_a130.ok = true := by decide +kernel
theorem cov_a130_complete : cov_a130.complete = true := by decide +kernel

/-- Artículo 131 (`BOE-A-1978-31229/a131`) -/
noncomputable def cov_a131 : Coverage := {
  sec := CE.«a131»,
  items := [
    {
      loc := ⟨CE.«a131», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "El Estado",
          what := "El Estado, mediante ley, podrá planificar la actividad económica general para atender a las necesidades colectivas, equilibrar y armonizar el desarrollo regional y sectorial y e...",
          quote := "1. El Estado, mediante ley, podrá planificar la actividad económica general para atender a las necesidades colectivas, equilibrar y armonizar el desarrollo regional y sectorial y estimular el crecimiento de la renta y de la riqueza y su más justa distribución."
        }
      ]
    },
    {
      loc := ⟨CE.«a131», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno",
          what := "El Gobierno elaborará los proyectos de planificación, de acuerdo con las previsiones que le sean suministradas por las Comunidades Autónomas y el asesoramiento y colaboración de...",
          quote := "2. El Gobierno elaborará los proyectos de planificación, de acuerdo con las previsiones que le sean suministradas por las Comunidades Autónomas y el asesoramiento y colaboración de los sindicatos y otras organizaciones profesionales, empresariales y económicas. A tal fin se constituirá un Consejo, cuya composición y funciones se desarrollarán por ley."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a131_ok : cov_a131.ok = true := by decide +kernel
theorem cov_a131_complete : cov_a131.complete = true := by decide +kernel

/-- Artículo 132 (`BOE-A-1978-31229/a132`) -/
noncomputable def cov_a132 : Coverage := {
  sec := CE.«a132»,
  items := [
    {
      loc := ⟨CE.«a132», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "La ley regulará el régimen jurídico de los bienes de dominio público y de los comunales, inspirándose en los principios de inalienabilidad, imprescriptibilidad e inembargabilida...",
          quote := "1. La ley regulará el régimen jurídico de los bienes de dominio público y de los comunales, inspirándose en los principios de inalienabilidad, imprescriptibilidad e inembargabilidad, así como su desafectación."
        }
      ]
    },
    {
      loc := ⟨CE.«a132», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "El legislador (la ley)",
          what := "Son bienes de dominio público estatal los que determine la ley y, en todo caso, la zona marítimo-terrestre, las playas, el mar territorial y los recursos naturales de la zona ec...",
          quote := "2. Son bienes de dominio público estatal los que determine la ley y, en todo caso, la zona marítimo-terrestre, las playas, el mar territorial y los recursos naturales de la zona económica y la plataforma continental."
        }
      ]
    },
    {
      loc := ⟨CE.«a132», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El legislador (la ley)",
          what := "Por ley se regularán el Patrimonio del Estado y el Patrimonio Nacional, su administración, defensa y conservación.",
          quote := "3. Por ley se regularán el Patrimonio del Estado y el Patrimonio Nacional, su administración, defensa y conservación."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a132_ok : cov_a132.ok = true := by decide +kernel
theorem cov_a132_complete : cov_a132.complete = true := by decide +kernel

/-- Artículo 133 (`BOE-A-1978-31229/a133`) [curated Hohfeldian rules] -/
noncomputable def cov_a133 : Coverage := {
  sec := CE.«a133»,
  items := [
    {
      loc := ⟨CE.«a133», "1", some 0⟩,
      rules := [
        {
          kind := .power,
          who := "El Estado (mediante ley)",
          what := "ostenta en exclusiva la potestad originaria para establecer los tributos mediante ley",
          cond := ["mediante ley"],
          scope := "potestad tributaria originaria",
          quote := "1. La potestad originaria para establecer los tributos corresponde exclusivamente al Estado, mediante ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a133», "2", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "Las Comunidades Autónomas y las Corporaciones locales",
          what := "podrán establecer y exigir tributos de acuerdo con la Constitución y las leyes",
          cond := ["de acuerdo con la Constitución y las leyes"],
          scope := "potestad tributaria derivada",
          quote := "2. Las Comunidades Autónomas y las Corporaciones locales podrán establecer y exigir tributos, de acuerdo con la Constitución y las leyes."
        }
      ]
    },
    {
      loc := ⟨CE.«a133», "3", some 2⟩,
      rules := [
        {
          kind := .duty,
          who := "El legislador (Cortes Generales)",
          what := "todo beneficio fiscal que afecte a los tributos del Estado deberá establecerse en virtud de ley",
          cond := ["en virtud de ley"],
          scope := "beneficios fiscales estatales",
          quote := "3. Todo beneficio fiscal que afecte a los tributos del Estado deberá establecerse en virtud de ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a133», "4", some 3⟩,
      rules := [
        {
          kind := .prohibition,
          who := "Las administraciones públicas",
          what := "sólo podrán contraer obligaciones financieras y realizar gastos de acuerdo con las leyes",
          cond := ["de acuerdo con las leyes"],
          quote := "4. Las administraciones públicas sólo podrán contraer obligaciones financieras y realizar gastos de acuerdo con las leyes."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a133_ok : cov_a133.ok = true := by decide +kernel
theorem cov_a133_complete : cov_a133.complete = true := by decide +kernel

/-- Artículo 134 (`BOE-A-1978-31229/a134`) -/
noncomputable def cov_a134 : Coverage := {
  sec := CE.«a134»,
  items := [
    {
      loc := ⟨CE.«a134», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Las Cortes Generales",
          what := "Corresponde al Gobierno la elaboración de los Presupuestos Generales del Estado y a las Cortes Generales, su examen, enmienda y aprobación.",
          quote := "1. Corresponde al Gobierno la elaboración de los Presupuestos Generales del Estado y a las Cortes Generales, su examen, enmienda y aprobación."
        }
      ]
    },
    {
      loc := ⟨CE.«a134», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "",
          what := "Los Presupuestos Generales del Estado tendrán carácter anual, incluirán la totalidad de los gastos e ingresos del sector público estatal y en ellos se consignará el importe de l...",
          quote := "2. Los Presupuestos Generales del Estado tendrán carácter anual, incluirán la totalidad de los gastos e ingresos del sector público estatal y en ellos se consignará el importe de los beneficios fiscales que afecten a los tributos del Estado."
        }
      ]
    },
    {
      loc := ⟨CE.«a134», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno",
          what := "El Gobierno deberá presentar ante el Congreso de los Diputados los Presupuestos Generales del Estado al menos tres meses antes de la expiración de los del año anterior.",
          quote := "3. El Gobierno deberá presentar ante el Congreso de los Diputados los Presupuestos Generales del Estado al menos tres meses antes de la expiración de los del año anterior."
        }
      ]
    },
    {
      loc := ⟨CE.«a134», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "Si la Ley de Presupuestos no se aprobara antes del primer día del ejercicio económico correspondiente, se considerarán automáticamente prorrogados los Presupuestos del ejercicio...",
          quote := "4. Si la Ley de Presupuestos no se aprobara antes del primer día del ejercicio económico correspondiente, se considerarán automáticamente prorrogados los Presupuestos del ejercicio anterior hasta la aprobación de los nuevos."
        }
      ]
    },
    {
      loc := ⟨CE.«a134», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "El Gobierno",
          what := "Aprobados los Presupuestos Generales del Estado, el Gobierno podrá presentar proyectos de ley que impliquen aumento del gasto público o disminución de los ingresos correspondien...",
          quote := "5. Aprobados los Presupuestos Generales del Estado, el Gobierno podrá presentar proyectos de ley que impliquen aumento del gasto público o disminución de los ingresos correspondientes al mismo ejercicio presupuestario."
        }
      ]
    },
    {
      loc := ⟨CE.«a134», "6", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "",
          what := "Toda proposición o enmienda que suponga aumento de los créditos o disminución de los ingresos presupuestarios requerirá la conformidad del Gobierno para su tramitación.",
          quote := "6. Toda proposición o enmienda que suponga aumento de los créditos o disminución de los ingresos presupuestarios requerirá la conformidad del Gobierno para su tramitación."
        }
      ]
    },
    {
      loc := ⟨CE.«a134», "7", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El legislador (la ley)",
          what := "La Ley de Presupuestos no puede crear tributos. Podrá modificarlos cuando una ley tributaria sustantiva así lo prevea.",
          cond := ["cuando una ley tributaria sustantiva así lo prevea"],
          quote := "7. La Ley de Presupuestos no puede crear tributos. Podrá modificarlos cuando una ley tributaria sustantiva así lo prevea."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6]
}
theorem cov_a134_ok : cov_a134.ok = true := by decide +kernel
theorem cov_a134_complete : cov_a134.complete = true := by decide +kernel

/-- Artículo 135 (`BOE-A-1978-31229/a135`) -/
noncomputable def cov_a135 : Coverage := {
  sec := CE.«a135»,
  items := [
    {
      loc := ⟨CE.«a135», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "La Administración Pública",
          what := "Todas las Administraciones Públicas adecuarán sus actuaciones al principio de estabilidad presupuestaria.",
          quote := "1. Todas las Administraciones Públicas adecuarán sus actuaciones al principio de estabilidad presupuestaria."
        }
      ]
    },
    {
      loc := ⟨CE.«a135», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "El Estado",
          what := "El Estado y las Comunidades Autónomas no podrán incurrir en un déficit estructural que supere los márgenes establecidos, en su caso, por la Unión Europea para sus Estados Miembros.",
          quote := "2. El Estado y las Comunidades Autónomas no podrán incurrir en un déficit estructural que supere los márgenes establecidos, en su caso, por la Unión Europea para sus Estados Miembros."
        },
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "Una ley orgánica fijará el déficit estructural máximo permitido al Estado y a las Comunidades Autónomas, en relación con su producto interior bruto. Las Entidades Locales deberá...",
          quote := "Una ley orgánica fijará el déficit estructural máximo permitido al Estado y a las Comunidades Autónomas, en relación con su producto interior bruto. Las Entidades Locales deberán presentar equilibrio presupuestario."
        }
      ]
    },
    {
      loc := ⟨CE.«a135», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Estado",
          what := "El Estado y las Comunidades Autónomas habrán de estar autorizados por ley para emitir deuda pública o contraer crédito.",
          quote := "3. El Estado y las Comunidades Autónomas habrán de estar autorizados por ley para emitir deuda pública o contraer crédito."
        },
        {
          kind := .right,
          who := "El Estado",
          what := "Los créditos para satisfacer los intereses y el capital de la deuda pública de las Administraciones se entenderán siempre incluidos en el estado de gastos de sus presupuestos y...",
          quote := "Los créditos para satisfacer los intereses y el capital de la deuda pública de las Administraciones se entenderán siempre incluidos en el estado de gastos de sus presupuestos y su pago gozará de prioridad absoluta. Estos créditos no podrán ser objeto de enmienda o modificación, mientras se ajusten a las condiciones de la ley de emisión."
        },
        {
          kind := .prohibition,
          who := "La Administración Pública",
          what := "El volumen de deuda pública del conjunto de las Administraciones Públicas en relación con el producto interior bruto del Estado no podrá superar el valor de referencia estableci...",
          quote := "El volumen de deuda pública del conjunto de las Administraciones Públicas en relación con el producto interior bruto del Estado no podrá superar el valor de referencia establecido en el Tratado de Funcionamiento de la Unión Europea."
        }
      ]
    },
    {
      loc := ⟨CE.«a135», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Los límites de déficit estructural y de volumen de deuda pública sólo podrán superarse en caso de catástrofes naturales, recesión económica o situaciones de emergencia extraordi...",
          cond := ["en caso de catástrofes naturales"],
          amt := "mayoría absoluta",
          quote := "4. Los límites de déficit estructural y de volumen de deuda pública sólo podrán superarse en caso de catástrofes naturales, recesión económica o situaciones de emergencia extraordinaria que escapen al control del Estado y perjudiquen considerablemente la situación financiera o la sostenibilidad económica o social del Estado, apreciadas por la mayoría absoluta de los miembros del Congreso de los Diputados."
        }
      ]
    },
    {
      loc := ⟨CE.«a135», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "Una ley orgánica desarrollará los principios a que se refiere este artículo, así como la participación, en los procedimientos respectivos, de los órganos de coordinación institu...",
          quote := "5. Una ley orgánica desarrollará los principios a que se refiere este artículo, así como la participación, en los procedimientos respectivos, de los órganos de coordinación institucional entre las Administraciones Públicas en materia de política fiscal y financiera. En todo caso, regulará:"
        }
      ]
    },
    {
      loc := ⟨CE.«a135», "5/a", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "La distribución de los límites de déficit y de deuda entre las distintas Administraciones Públicas, los supuestos excepcionales de superación de los mismos y la forma y plazo de...",
          quote := "a) La distribución de los límites de déficit y de deuda entre las distintas Administraciones Públicas, los supuestos excepcionales de superación de los mismos y la forma y plazo de corrección de las desviaciones que sobre uno y otro pudieran producirse."
        }
      ]
    },
    {
      loc := ⟨CE.«a135», "5/b", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "La metodología y el procedimiento para el cálculo del déficit estructural.",
          quote := "b) La metodología y el procedimiento para el cálculo del déficit estructural."
        }
      ]
    },
    {
      loc := ⟨CE.«a135», "5/c", some 7⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "La responsabilidad de cada Administración Pública en caso de incumplimiento de los objetivos de estabilidad presupuestaria.",
          cond := ["en caso de incumplimiento de los objetivos de estabilidad presupuestaria"],
          quote := "c) La responsabilidad de cada Administración Pública en caso de incumplimiento de los objetivos de estabilidad presupuestaria."
        }
      ]
    },
    {
      loc := ⟨CE.«a135», "6", some 8⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "Las Comunidades Autónomas",
          what := "Las Comunidades Autónomas, de acuerdo con sus respectivos Estatutos y dentro de los límites a que se refiere este artículo, adoptarán las disposiciones que procedan para la apli...",
          quote := "6. Las Comunidades Autónomas, de acuerdo con sus respectivos Estatutos y dentro de los límites a que se refiere este artículo, adoptarán las disposiciones que procedan para la aplicación efectiva del principio de estabilidad en sus normas y decisiones presupuestarias."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8]
}
theorem cov_a135_ok : cov_a135.ok = true := by decide +kernel
theorem cov_a135_complete : cov_a135.complete = true := by decide +kernel

/-- Artículo 136 (`BOE-A-1978-31229/a136`) -/
noncomputable def cov_a136 : Coverage := {
  sec := CE.«a136»,
  items := [
    {
      loc := ⟨CE.«a136», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "El Tribunal de Cuentas",
          what := "El Tribunal de Cuentas es el supremo órgano fiscalizador de las cuentas y de la gestión económica de Estado, así como del sector público.",
          quote := "1. El Tribunal de Cuentas es el supremo órgano fiscalizador de las cuentas y de la gestión económica de Estado, así como del sector público."
        },
        {
          kind := .power,
          who := "Las Cortes Generales",
          what := "Dependerá directamente de las Cortes Generales y ejercerá sus funciones por delegación de ellas en el examen y comprobación de la Cuenta General del Estado.",
          quote := "Dependerá directamente de las Cortes Generales y ejercerá sus funciones por delegación de ellas en el examen y comprobación de la Cuenta General del Estado."
        }
      ]
    },
    {
      loc := ⟨CE.«a136», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "",
          what := "Las cuentas del Estado y del sector público estatal se rendirán al Tribunal de Cuentas y serán censuradas por éste.",
          quote := "2. Las cuentas del Estado y del sector público estatal se rendirán al Tribunal de Cuentas y serán censuradas por éste."
        },
        {
          kind := .duty,
          who := "El Tribunal de Cuentas",
          what := "El Tribunal de Cuentas, sin perjuicio de su propia jurisdicción, remitirá a las Cortes Generales un informe anual en el que, cuando proceda, comunicará las infracciones o respon...",
          cond := ["cuando proceda"],
          exc := ["sin perjuicio de su propia jurisdicción, remitirá a las Cortes Generales un informe anual en el que, cuando"],
          quote := "El Tribunal de Cuentas, sin perjuicio de su propia jurisdicción, remitirá a las Cortes Generales un informe anual en el que, cuando proceda, comunicará las infracciones o responsabilidades en que, a su juicio, se hubiere incurrido."
        }
      ]
    },
    {
      loc := ⟨CE.«a136», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los Jueces y Tribunales",
          what := "Los miembros del Tribunal de Cuentas gozarán de la misma independencia e inamovilidad y estarán sometidos a las mismas incompatibilidades que los Jueces.",
          quote := "3. Los miembros del Tribunal de Cuentas gozarán de la misma independencia e inamovilidad y estarán sometidos a las mismas incompatibilidades que los Jueces."
        }
      ]
    },
    {
      loc := ⟨CE.«a136», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "Una ley orgánica regulará la composición, organización y funciones del Tribunal de Cuentas.",
          quote := "4. Una ley orgánica regulará la composición, organización y funciones del Tribunal de Cuentas."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a136_ok : cov_a136.ok = true := by decide +kernel
theorem cov_a136_complete : cov_a136.complete = true := by decide +kernel

/-- Artículo 137 (`BOE-A-1978-31229/a137`) -/
noncomputable def cov_a137 : Coverage := {
  sec := CE.«a137»,
  items := [
    {
      loc := ⟨CE.«a137», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "El Estado",
          what := "El Estado se organiza territorialmente en municipios, en provincias y en las Comunidades Autónomas que se constituyan. Todas estas entidades gozan de autonomía para la gestión d...",
          quote := "El Estado se organiza territorialmente en municipios, en provincias y en las Comunidades Autónomas que se constituyan. Todas estas entidades gozan de autonomía para la gestión de sus respectivos intereses."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a137_ok : cov_a137.ok = true := by decide +kernel
theorem cov_a137_complete : cov_a137.complete = true := by decide +kernel

/-- Artículo 138 (`BOE-A-1978-31229/a138`) -/
noncomputable def cov_a138 : Coverage := {
  sec := CE.«a138»,
  items := [
    {
      loc := ⟨CE.«a138», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Estado",
          what := "El Estado garantiza la realización efectiva del principio de solidaridad consagrado en el artículo 2 de la Constitución, velando por el establecimiento de un equilibrio económic...",
          refs := [⟨CE.«a2», "", none⟩],
          quote := "1. El Estado garantiza la realización efectiva del principio de solidaridad consagrado en el artículo 2 de la Constitución, velando por el establecimiento de un equilibrio económico, adecuado y justo entre las diversas partes del territorio español, y atendiendo en particular a las circunstancias del hecho insular."
        }
      ]
    },
    {
      loc := ⟨CE.«a138», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Los Estatutos de Autonomía",
          what := "Las diferencias entre los Estatutos de las distintas Comunidades Autónomas no podrán implicar, en ningún caso, privilegios económicos o sociales.",
          quote := "2. Las diferencias entre los Estatutos de las distintas Comunidades Autónomas no podrán implicar, en ningún caso, privilegios económicos o sociales."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a138_ok : cov_a138.ok = true := by decide +kernel
theorem cov_a138_complete : cov_a138.complete = true := by decide +kernel

/-- Artículo 139 (`BOE-A-1978-31229/a139`) -/
noncomputable def cov_a139 : Coverage := {
  sec := CE.«a139»,
  items := [
    {
      loc := ⟨CE.«a139», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los españoles",
          what := "Todos los españoles tienen los mismos derechos y obligaciones en cualquier parte del territorio del Estado.",
          quote := "1. Todos los españoles tienen los mismos derechos y obligaciones en cualquier parte del territorio del Estado."
        }
      ]
    },
    {
      loc := ⟨CE.«a139», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Toda autoridad",
          what := "Ninguna autoridad podrá adoptar medidas que directa o indirectamente obstaculicen la libertad de circulación y establecimiento de las personas y la libre circulación de bienes e...",
          quote := "2. Ninguna autoridad podrá adoptar medidas que directa o indirectamente obstaculicen la libertad de circulación y establecimiento de las personas y la libre circulación de bienes en todo el territorio español."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a139_ok : cov_a139.ok = true := by decide +kernel
theorem cov_a139_complete : cov_a139.complete = true := by decide +kernel

/-- Artículo 140 (`BOE-A-1978-31229/a140`) -/
noncomputable def cov_a140 : Coverage := {
  sec := CE.«a140»,
  items := [
    {
      loc := ⟨CE.«a140», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los municipios",
          what := "La Constitución garantiza la autonomía de los municipios. Estos gozarán de personalidad jurídica plena. Su gobierno y administración corresponde a sus respectivos Ayuntamientos,...",
          quote := "La Constitución garantiza la autonomía de los municipios. Estos gozarán de personalidad jurídica plena. Su gobierno y administración corresponde a sus respectivos Ayuntamientos, integrados por los Alcaldes y los Concejales. Los Concejales serán elegidos por los vecinos del municipio mediante sufragio universal, igual, libre, directo y secreto, en la forma establecida por la ley. Los Alcaldes serán elegidos por los Concejales o por los vecinos. La ley regulará las condiciones en las que proceda el régimen del concejo abierto."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a140_ok : cov_a140.ok = true := by decide +kernel
theorem cov_a140_complete : cov_a140.complete = true := by decide +kernel

/-- Artículo 141 (`BOE-A-1978-31229/a141`) -/
noncomputable def cov_a141 : Coverage := {
  sec := CE.«a141»,
  items := [
    {
      loc := ⟨CE.«a141», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Las Cortes Generales",
          what := "La provincia es una entidad local con personalidad jurídica propia, determinada por la agrupación de municipios y división territorial para el cumplimiento de las actividades de...",
          quote := "1. La provincia es una entidad local con personalidad jurídica propia, determinada por la agrupación de municipios y división territorial para el cumplimiento de las actividades del Estado. Cualquier alteración de los límites provinciales habrá de ser aprobada por las Cortes Generales mediante ley orgánica."
        }
      ]
    },
    {
      loc := ⟨CE.«a141», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "El Gobierno",
          what := "El gobierno y la administración autónoma de las provincias estarán encomendados a Diputaciones u otras Corporaciones de carácter representativo.",
          quote := "2. El gobierno y la administración autónoma de las provincias estarán encomendados a Diputaciones u otras Corporaciones de carácter representativo."
        }
      ]
    },
    {
      loc := ⟨CE.«a141», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Se podrán crear agrupaciones de municipios diferentes de la provincia.",
          quote := "3. Se podrán crear agrupaciones de municipios diferentes de la provincia."
        }
      ]
    },
    {
      loc := ⟨CE.«a141», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "",
          what := "En los archipiélagos, las islas tendrán además su administración propia en forma de Cabildos o Consejos.",
          quote := "4. En los archipiélagos, las islas tendrán además su administración propia en forma de Cabildos o Consejos."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a141_ok : cov_a141.ok = true := by decide +kernel
theorem cov_a141_complete : cov_a141.complete = true := by decide +kernel

/-- Artículo 142 (`BOE-A-1978-31229/a142`) -/
noncomputable def cov_a142 : Coverage := {
  sec := CE.«a142»,
  items := [
    {
      loc := ⟨CE.«a142», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El legislador (la ley)",
          what := "Las Haciendas locales deberán disponer de los medios suficientes para el desempeño de las funciones que la ley atribuye a las Corporaciones respectivas y se nutrirán fundamental...",
          quote := "Las Haciendas locales deberán disponer de los medios suficientes para el desempeño de las funciones que la ley atribuye a las Corporaciones respectivas y se nutrirán fundamentalmente de tributos propios y de participación en los del Estado y de las Comunidades Autónomas."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a142_ok : cov_a142.ok = true := by decide +kernel
theorem cov_a142_complete : cov_a142.complete = true := by decide +kernel

/-- Artículo 143 (`BOE-A-1978-31229/a143`) -/
noncomputable def cov_a143 : Coverage := {
  sec := CE.«a143»,
  items := [
    {
      loc := ⟨CE.«a143», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "En el ejercicio del derecho a la autonomía reconocido en el artículo 2 de la Constitución, las provincias limítrofes con características históricas, culturales y económicas comu...",
          refs := [⟨CE.«a2», "", none⟩],
          quote := "1. En el ejercicio del derecho a la autonomía reconocido en el artículo 2 de la Constitución, las provincias limítrofes con características históricas, culturales y económicas comunes, los territorios insulares y las provincias con entidad regional histórica podrán acceder a su autogobierno y constituirse en Comunidades Autónomas con arreglo a lo previsto en este Título y en los respectivos Estatutos."
        }
      ]
    },
    {
      loc := ⟨CE.«a143», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Los municipios",
          what := "La iniciativa del proceso autonómico corresponde a todas las Diputaciones interesadas o al órgano interinsular correspondiente y a las dos terceras partes de los municipios cuya...",
          when := "en el plazo de seis meses",
          quote := "2. La iniciativa del proceso autonómico corresponde a todas las Diputaciones interesadas o al órgano interinsular correspondiente y a las dos terceras partes de los municipios cuya población represente, al menos, la mayoría del censo electoral de cada provincia o isla. Estos requisitos deberán ser cumplidos en el plazo de seis meses desde el primer acuerdo adoptado al respecto por alguna de las Corporaciones locales interesadas."
        }
      ]
    },
    {
      loc := ⟨CE.«a143», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "La iniciativa, en caso de no prosperar, solamente podrá reiterarse pasados cinco años.",
          cond := ["en caso de no prosperar"],
          quote := "3. La iniciativa, en caso de no prosperar, solamente podrá reiterarse pasados cinco años."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a143_ok : cov_a143.ok = true := by decide +kernel
theorem cov_a143_complete : cov_a143.complete = true := by decide +kernel

/-- Artículo 144 (`BOE-A-1978-31229/a144`) -/
noncomputable def cov_a144 : Coverage := {
  sec := CE.«a144»,
  items := [
    {
      loc := ⟨CE.«a144», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "Las Cortes Generales",
          what := "Las Cortes Generales, mediante ley orgánica, podrán, por motivos de interés nacional:",
          quote := "Las Cortes Generales, mediante ley orgánica, podrán, por motivos de interés nacional:"
        }
      ]
    },
    {
      loc := ⟨CE.«a144», "a", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Las Cortes Generales",
          what := "Autorizar la constitución de una comunidad autónoma cuando su ámbito territorial no supere el de una provincia y no reúna las condiciones del apartado 1 del artículo 143.",
          cond := ["cuando su ámbito territorial no supere el de una provincia y no reúna las condiciones d"],
          refs := [⟨CE.«a143», "1", some 0⟩],
          quote := "a) Autorizar la constitución de una comunidad autónoma cuando su ámbito territorial no supere el de una provincia y no reúna las condiciones del apartado 1 del artículo 143."
        }
      ]
    },
    {
      loc := ⟨CE.«a144», "b", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Las Cortes Generales",
          what := "Autorizar o acordar, en su caso, un Estatuto de autonomía para territorios que no estén integrados en la organización provincial.",
          quote := "b) Autorizar o acordar, en su caso, un Estatuto de autonomía para territorios que no estén integrados en la organización provincial."
        }
      ]
    },
    {
      loc := ⟨CE.«a144», "c", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "Las Cortes Generales",
          what := "Sustituir la iniciativa de las Corporaciones locales a que se refiere el apartado 2 del artículo 143.",
          refs := [⟨CE.«a143», "2", some 1⟩],
          quote := "c) Sustituir la iniciativa de las Corporaciones locales a que se refiere el apartado 2 del artículo 143."
        }
      ]
    }
  ],
  worded := [none, some 0, some 1, some 2]
}
theorem cov_a144_ok : cov_a144.ok = true := by decide +kernel
theorem cov_a144_complete : cov_a144.complete = true := by decide +kernel

/-- Artículo 145 (`BOE-A-1978-31229/a145`) -/
noncomputable def cov_a145 : Coverage := {
  sec := CE.«a145»,
  items := [
    {
      loc := ⟨CE.«a145», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "",
          what := "En ningún caso se admitirá la federación de Comunidades Autónomas.",
          quote := "1. En ningún caso se admitirá la federación de Comunidades Autónomas."
        }
      ]
    },
    {
      loc := ⟨CE.«a145», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Los Estatutos de Autonomía",
          what := "Los Estatutos podrán prever los supuestos, requisitos y términos en que las Comunidades Autónomas podrán celebrar convenios entre sí para la gestión y prestación de servicios pr...",
          quote := "2. Los Estatutos podrán prever los supuestos, requisitos y términos en que las Comunidades Autónomas podrán celebrar convenios entre sí para la gestión y prestación de servicios propios de las mismas, así como el carácter y efectos de la correspondiente comunicación a las Cortes Generales. En los demás supuestos, los acuerdos de cooperación entre las Comunidades Autónomas necesitarán la autorización de las Cortes Generales."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a145_ok : cov_a145.ok = true := by decide +kernel
theorem cov_a145_complete : cov_a145.complete = true := by decide +kernel

/-- Artículo 146 (`BOE-A-1978-31229/a146`) -/
noncomputable def cov_a146 : Coverage := {
  sec := CE.«a146»,
  items := [
    {
      loc := ⟨CE.«a146», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "Los Diputados y Senadores",
          what := "El proyecto de Estatuto será elaborado por una asamblea compuesta por los miembros de la Diputación u órgano interinsular de las provincias afectadas y por los Diputados y Senad...",
          quote := "El proyecto de Estatuto será elaborado por una asamblea compuesta por los miembros de la Diputación u órgano interinsular de las provincias afectadas y por los Diputados y Senadores elegidos en ellas y será elevado a las Cortes Generales para su tramitación como ley."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a146_ok : cov_a146.ok = true := by decide +kernel
theorem cov_a146_complete : cov_a146.complete = true := by decide +kernel

/-- Artículo 147 (`BOE-A-1978-31229/a147`) -/
noncomputable def cov_a147 : Coverage := {
  sec := CE.«a147»,
  items := [
    {
      loc := ⟨CE.«a147», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "Los Estatutos de Autonomía",
          what := "Dentro de los términos de la presente Constitución, los Estatutos serán la norma institucional básica de cada Comunidad Autónoma y el Estado los reconocerá y amparará como parte...",
          quote := "1. Dentro de los términos de la presente Constitución, los Estatutos serán la norma institucional básica de cada Comunidad Autónoma y el Estado los reconocerá y amparará como parte integrante de su ordenamiento jurídico."
        }
      ]
    },
    {
      loc := ⟨CE.«a147», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los Estatutos de Autonomía",
          what := "Los Estatutos de autonomía deberán contener:",
          quote := "2. Los Estatutos de autonomía deberán contener:"
        }
      ]
    },
    {
      loc := ⟨CE.«a147», "2/a", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los Estatutos de Autonomía",
          what := "La denominación de la Comunidad que mejor corresponda a su identidad histórica.",
          quote := "a) La denominación de la Comunidad que mejor corresponda a su identidad histórica."
        }
      ]
    },
    {
      loc := ⟨CE.«a147», "2/b", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los Estatutos de Autonomía",
          what := "La delimitación de su territorio.",
          quote := "b) La delimitación de su territorio."
        }
      ]
    },
    {
      loc := ⟨CE.«a147», "2/c", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los Estatutos de Autonomía",
          what := "La denominación, organización y sede de las instituciones autónomas propias.",
          quote := "c) La denominación, organización y sede de las instituciones autónomas propias."
        }
      ]
    },
    {
      loc := ⟨CE.«a147», "2/d", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los Estatutos de Autonomía",
          what := "Las competencias asumidas dentro del marco establecido en la Constitución y las bases para el traspaso de los servicios correspondientes a las mismas.",
          quote := "d) Las competencias asumidas dentro del marco establecido en la Constitución y las bases para el traspaso de los servicios correspondientes a las mismas."
        }
      ]
    },
    {
      loc := ⟨CE.«a147», "3", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los Estatutos de Autonomía",
          what := "La reforma de los Estatutos se ajustará al procedimiento establecido en los mismos y requerirá, en todo caso, la aprobación por las Cortes Generales, mediante ley orgánica.",
          quote := "3. La reforma de los Estatutos se ajustará al procedimiento establecido en los mismos y requerirá, en todo caso, la aprobación por las Cortes Generales, mediante ley orgánica."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6]
}
theorem cov_a147_ok : cov_a147.ok = true := by decide +kernel
theorem cov_a147_complete : cov_a147.complete = true := by decide +kernel

/-- Artículo 148 (`BOE-A-1978-31229/a148`) -/
noncomputable def cov_a148 : Coverage := {
  sec := CE.«a148»,
  items := [
    {
      loc := ⟨CE.«a148», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "Las Comunidades Autónomas podrán asumir competencias en las siguientes materias:",
          quote := "1. Las Comunidades Autónomas podrán asumir competencias en las siguientes materias:"
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/1ª", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Organización de sus instituciones de autogobierno.",
          quote := "1.ª Organización de sus instituciones de autogobierno."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/2ª", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Las alteraciones de los términos municipales comprendidos en su territorio y, en general, las funciones que correspondan a la Administración del Estado sobre las Corporaciones...",
          quote := "2.ª Las alteraciones de los términos municipales comprendidos en su territorio y, en general, las funciones que correspondan a la Administración del Estado sobre las Corporaciones locales y cuya transferencia autorice la legislación sobre Régimen Local."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/3ª", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Ordenación del territorio, urbanismo y vivienda.",
          quote := "3.ª Ordenación del territorio, urbanismo y vivienda."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/4ª", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Las obras públicas de interés de la Comunidad Autónoma en su propio territorio.",
          quote := "4.ª Las obras públicas de interés de la Comunidad Autónoma en su propio territorio."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/5ª", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Los ferrocarriles y carreteras cuyo itinerario se desarrolle íntegramente en el territorio de la Comunidad Autónoma y, en los mismos términos, el transporte desarrollado por e...",
          quote := "5.ª Los ferrocarriles y carreteras cuyo itinerario se desarrolle íntegramente en el territorio de la Comunidad Autónoma y, en los mismos términos, el transporte desarrollado por estos medios o por cable."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/6ª", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Los puertos de refugio, los puertos y aeropuertos deportivos y, en general, los que no desarrollen actividades comerciales.",
          quote := "6.ª Los puertos de refugio, los puertos y aeropuertos deportivos y, en general, los que no desarrollen actividades comerciales."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/7ª", some 7⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª La agricultura y ganadería, de acuerdo con la ordenación general de la economía.",
          quote := "7.ª La agricultura y ganadería, de acuerdo con la ordenación general de la economía."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/8ª", some 8⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Los montes y aprovechamientos forestales.",
          quote := "8.ª Los montes y aprovechamientos forestales."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/9ª", some 9⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª La gestión en materia de protección del medio ambiente.",
          quote := "9.ª La gestión en materia de protección del medio ambiente."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/10ª", some 10⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Los proyectos, construcción y explotación de los aprovechamientos hidráulicos, canales y regadíos de interés de la Comunidad Autónoma; las aguas minerales y termales.",
          quote := "10.ª Los proyectos, construcción y explotación de los aprovechamientos hidráulicos, canales y regadíos de interés de la Comunidad Autónoma; las aguas minerales y termales."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/11ª", some 11⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª La pesca en aguas interiores, el marisqueo y la acuicultura, la caza y la pesca fluvial.",
          quote := "11.ª La pesca en aguas interiores, el marisqueo y la acuicultura, la caza y la pesca fluvial."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/12ª", some 12⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Ferias interiores.",
          quote := "12.ª Ferias interiores."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/13ª", some 13⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª El fomento del desarrollo económico de la Comunidad Autónoma dentro de los objetivos marcados por la política económica nacional.",
          quote := "13.ª El fomento del desarrollo económico de la Comunidad Autónoma dentro de los objetivos marcados por la política económica nacional."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/14ª", some 14⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª La artesanía.",
          quote := "14.ª La artesanía."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/15ª", some 15⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Museos, bibliotecas y conservatorios de música de interés para la Comunidad Autónoma.",
          quote := "15.ª Museos, bibliotecas y conservatorios de música de interés para la Comunidad Autónoma."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/16ª", some 16⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Patrimonio monumental de interés de la Comunidad Autónoma.",
          quote := "16.ª Patrimonio monumental de interés de la Comunidad Autónoma."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/17ª", some 17⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª El fomento de la cultura, de la investigación y, en su caso, de la enseñanza de la lengua de la Comunidad Autónoma.",
          quote := "17.ª El fomento de la cultura, de la investigación y, en su caso, de la enseñanza de la lengua de la Comunidad Autónoma."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/18ª", some 18⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Promoción y ordenación del turismo en su ámbito territorial.",
          quote := "18.ª Promoción y ordenación del turismo en su ámbito territorial."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/19ª", some 19⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Promoción del deporte y de la adecuada utilización del ocio.",
          quote := "19.ª Promoción del deporte y de la adecuada utilización del ocio."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/20ª", some 20⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Asistencia social.",
          quote := "20.ª Asistencia social."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/21ª", some 21⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª Sanidad e higiene.",
          quote := "21.ª Sanidad e higiene."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "1/22ª", some 22⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "ª La vigilancia y protección de sus edificios e instalaciones. La coordinación y demás facultades en relación con las policías locales en los términos que establezca una ley org...",
          quote := "22.ª La vigilancia y protección de sus edificios e instalaciones. La coordinación y demás facultades en relación con las policías locales en los términos que establezca una ley orgánica."
        }
      ]
    },
    {
      loc := ⟨CE.«a148», "2", some 23⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Comunidades Autónomas",
          what := "Transcurridos cinco años, y mediante la reforma de sus Estatutos, las Comunidades Autónomas podrán ampliar sucesivamente sus competencias dentro del marco establecido en el artí...",
          refs := [⟨CE.«a149», "", none⟩],
          quote := "2. Transcurridos cinco años, y mediante la reforma de sus Estatutos, las Comunidades Autónomas podrán ampliar sucesivamente sus competencias dentro del marco establecido en el artículo 149."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9, some 10, some 11, some 12, some 13, some 14, some 15, some 16, some 17, some 18, some 19, some 20, some 21, some 22, some 23]
}
theorem cov_a148_ok : cov_a148.ok = true := by decide +kernel
theorem cov_a148_complete : cov_a148.complete = true := by decide +kernel

/-- Artículo 149 (`BOE-A-1978-31229/a149`) -/
noncomputable def cov_a149 : Coverage := {
  sec := CE.«a149»,
  items := [
    {
      loc := ⟨CE.«a149», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "El Estado tiene competencia exclusiva sobre las siguientes materias:",
          quote := "1. El Estado tiene competencia exclusiva sobre las siguientes materias:"
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/1ª", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª La regulación de las condiciones básicas que garanticen la igualdad de todos los españoles en el ejercicio de los derechos y en el cumplimiento de los deberes constitucionales.",
          quote := "1.ª La regulación de las condiciones básicas que garanticen la igualdad de todos los españoles en el ejercicio de los derechos y en el cumplimiento de los deberes constitucionales."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/2ª", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Nacionalidad, inmigración, emigración, extranjería y derecho de asilo.",
          quote := "2.ª Nacionalidad, inmigración, emigración, extranjería y derecho de asilo."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/3ª", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Relaciones internacionales.",
          quote := "3.ª Relaciones internacionales."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/4ª", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Defensa y Fuerzas Armadas.",
          quote := "4.ª Defensa y Fuerzas Armadas."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/5ª", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Administración de Justicia.",
          quote := "5.ª Administración de Justicia."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/6ª", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Legislación mercantil, penal y penitenciaria; legislación procesal, sin perjuicio de las necesarias especialidades que en este orden se deriven de las particularidades del der...",
          exc := ["sin perjuicio de las necesarias especialidades que en este orden se deriven de las particularidades del der"],
          quote := "6.ª Legislación mercantil, penal y penitenciaria; legislación procesal, sin perjuicio de las necesarias especialidades que en este orden se deriven de las particularidades del derecho sustantivo de las Comunidades Autónomas."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/7ª", some 7⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Legislación laboral; sin perjuicio de su ejecución por los órganos de las Comunidades Autónomas.",
          exc := ["sin perjuicio de su ejecución por los órganos de las Comunidades Autónomas"],
          quote := "7.ª Legislación laboral; sin perjuicio de su ejecución por los órganos de las Comunidades Autónomas."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/8ª", some 8⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Legislación civil, sin perjuicio de la conservación, modificación y desarrollo por las Comunidades Autónomas de los derechos civiles, forales o especiales, allí donde existan....",
          exc := ["sin perjuicio de la conservación, modificación y desarrollo por las Comunidades Autónomas de los derechos c"],
          quote := "8.ª Legislación civil, sin perjuicio de la conservación, modificación y desarrollo por las Comunidades Autónomas de los derechos civiles, forales o especiales, allí donde existan. En todo caso, las reglas relativas a la aplicación y eficacia de las normas jurídicas, relaciones jurídico-civiles relativas a las formas de matrimonio, ordenación de los registros e instrumentos públicos, bases de las obligaciones contractuales, normas para resolver los conflictos de leyes y determinación de las fuentes del Derecho, con respeto, en este último caso, a las normas de derecho foral o especial."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/9ª", some 9⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Legislación sobre propiedad intelectual e industrial.",
          quote := "9.ª Legislación sobre propiedad intelectual e industrial."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/10ª", some 10⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Régimen aduanero y arancelario; comercio exterior.",
          quote := "10.ª Régimen aduanero y arancelario; comercio exterior."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/11ª", some 11⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Sistema monetario: divisas, cambio y convertibilidad; bases de la ordenación de crédito, banca y seguros.",
          quote := "11.ª Sistema monetario: divisas, cambio y convertibilidad; bases de la ordenación de crédito, banca y seguros."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/12ª", some 12⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Legislación sobre pesas y medidas, determinación de la hora oficial.",
          quote := "12.ª Legislación sobre pesas y medidas, determinación de la hora oficial."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/13ª", some 13⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Bases y coordinación de la planificación general de la actividad económica.",
          quote := "13.ª Bases y coordinación de la planificación general de la actividad económica."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/14ª", some 14⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Hacienda general y Deuda del Estado.",
          quote := "14.ª Hacienda general y Deuda del Estado."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/15ª", some 15⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Fomento y coordinación general de la investigación científica y técnica.",
          quote := "15.ª Fomento y coordinación general de la investigación científica y técnica."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/16ª", some 16⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Sanidad exterior. Bases y coordinación general de la sanidad. Legislación sobre productos farmacéuticos.",
          quote := "16.ª Sanidad exterior. Bases y coordinación general de la sanidad. Legislación sobre productos farmacéuticos."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/17ª", some 17⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Legislación básica y régimen económico de la Seguridad Social, sin perjuicio de la ejecución de sus servicios por las Comunidades Autónomas.",
          exc := ["sin perjuicio de la ejecución de sus servicios por las Comunidades Autónomas"],
          quote := "17.ª Legislación básica y régimen económico de la Seguridad Social, sin perjuicio de la ejecución de sus servicios por las Comunidades Autónomas."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/18ª", some 18⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Las bases del régimen jurídico de las Administraciones públicas y del régimen estatutario de sus funcionarios que, en todo caso, garantizarán a los administrados un tratamient...",
          exc := ["sin perjuicio de las especialidades derivadas de la organización propia de las Comunidades Autónomas"],
          quote := "18.ª Las bases del régimen jurídico de las Administraciones públicas y del régimen estatutario de sus funcionarios que, en todo caso, garantizarán a los administrados un tratamiento común ante ellas; el procedimiento administrativo común, sin perjuicio de las especialidades derivadas de la organización propia de las Comunidades Autónomas; legislación sobre expropiación forzosa; legislación básica sobre contratos y concesiones administrativas y el sistema de responsabilidad de todas las Administraciones públicas."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/19ª", some 19⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Pesca marítima, sin perjuicio de las competencias que en la ordenación del sector se atribuyan a las Comunidades Autónomas.",
          exc := ["sin perjuicio de las competencias que en la ordenación del sector se atribuyan a las Comunidades Autónomas"],
          quote := "19.ª Pesca marítima, sin perjuicio de las competencias que en la ordenación del sector se atribuyan a las Comunidades Autónomas."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/20ª", some 20⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Marina mercante y abanderamiento de buques; iluminación de costas y señales marítimas; puertos de interés general; aeropuertos de interés general; control del espacio aéreo, t...",
          quote := "20.ª Marina mercante y abanderamiento de buques; iluminación de costas y señales marítimas; puertos de interés general; aeropuertos de interés general; control del espacio aéreo, tránsito y transporte aéreo, servicio meteorológico y matriculación de aeronaves."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/21ª", some 21⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Ferrocarriles y transportes terrestres que transcurran por el territorio de más de una Comunidad Autónoma; régimen general de comunicaciones; tráfico y circulación de vehículo...",
          quote := "21.ª Ferrocarriles y transportes terrestres que transcurran por el territorio de más de una Comunidad Autónoma; régimen general de comunicaciones; tráfico y circulación de vehículos a motor; correos y telecomunicaciones; cables aéreos, submarinos y radiocomunicación."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/22ª", some 22⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª La legislación, ordenación y concesión de recursos y aprovechamientos hidráulicos cuando las aguas discurran por más de una Comunidad Autónoma, y la autorización de las instal...",
          cond := ["cuando las aguas discurran por más de una Comunidad Autónoma", "cuando su aprovechamiento afecte a otra Comunidad o el transporte de energía salga de s"],
          quote := "22.ª La legislación, ordenación y concesión de recursos y aprovechamientos hidráulicos cuando las aguas discurran por más de una Comunidad Autónoma, y la autorización de las instalaciones eléctricas cuando su aprovechamiento afecte a otra Comunidad o el transporte de energía salga de su ámbito territorial."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/23ª", some 23⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Legislación básica sobre protección del medio ambiente, sin perjuicio de las facultades de las Comunidades Autónomas de establecer normas adicionales de protección. La legisla...",
          exc := ["sin perjuicio de las facultades de las Comunidades Autónomas de establecer normas adicionales de protección"],
          quote := "23.ª Legislación básica sobre protección del medio ambiente, sin perjuicio de las facultades de las Comunidades Autónomas de establecer normas adicionales de protección. La legislación básica sobre montes, aprovechamientos forestales y vías pecuarias."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/24ª", some 24⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Obras públicas de interés general o cuya realización afecte a más de una Comunidad Autónoma.",
          quote := "24.ª Obras públicas de interés general o cuya realización afecte a más de una Comunidad Autónoma."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/25ª", some 25⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Bases de régimen minero y energético.",
          quote := "25.ª Bases de régimen minero y energético."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/26ª", some 26⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Régimen de producción, comercio, tenencia y uso de armas y explosivos.",
          quote := "26.ª Régimen de producción, comercio, tenencia y uso de armas y explosivos."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/27ª", some 27⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Normas básicas del régimen de prensa, radio y televisión y, en general, de todos los medios de comunicación social, sin perjuicio de las facultades que en su desarrollo y ejec...",
          exc := ["sin perjuicio de las facultades que en su desarrollo y ejecución correspondan a las Comunidades Autónomas"],
          quote := "27.ª Normas básicas del régimen de prensa, radio y televisión y, en general, de todos los medios de comunicación social, sin perjuicio de las facultades que en su desarrollo y ejecución correspondan a las Comunidades Autónomas."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/28ª", some 28⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Defensa del patrimonio cultural, artístico y monumental español contra la exportación y la expoliación; museos, bibliotecas y archivos de titularidad estatal, sin perjuicio de...",
          exc := ["sin perjuicio de su gestión por parte de las Comunidades Autónomas"],
          quote := "28.ª Defensa del patrimonio cultural, artístico y monumental español contra la exportación y la expoliación; museos, bibliotecas y archivos de titularidad estatal, sin perjuicio de su gestión por parte de las Comunidades Autónomas."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/29ª", some 29⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Seguridad pública, sin perjuicio de la posibilidad de creación de policías por las Comunidades Autónomas en la forma que se establezca en los respectivos Estatutos en el marco...",
          exc := ["sin perjuicio de la posibilidad de creación de policías por las Comunidades Autónomas en la forma que se es"],
          quote := "29.ª Seguridad pública, sin perjuicio de la posibilidad de creación de policías por las Comunidades Autónomas en la forma que se establezca en los respectivos Estatutos en el marco de lo que disponga una ley orgánica."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/30ª", some 30⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Regulación de las condiciones de obtención, expedición y homologación de títulos académicos y profesionales y normas básicas para el desarrollo del artículo 27 de la Constituc...",
          refs := [⟨CE.«a27», "", none⟩],
          quote := "30.ª Regulación de las condiciones de obtención, expedición y homologación de títulos académicos y profesionales y normas básicas para el desarrollo del artículo 27 de la Constitución, a fin de garantizar el cumplimiento de las obligaciones de los poderes públicos en esta materia."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/31ª", some 31⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Estadística para fines estatales.",
          quote := "31.ª Estadística para fines estatales."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "1/32ª", some 32⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "ª Autorización para la convocatoria de consultas populares por vía de referéndum.",
          quote := "32.ª Autorización para la convocatoria de consultas populares por vía de referéndum."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "2", some 33⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Comunidades Autónomas",
          what := "Sin perjuicio de las competencias que podrán asumir las Comunidades Autónomas, el Estado considerará el servicio de la cultura como deber y atribución esencial y facilitará la c...",
          exc := ["Sin perjuicio de las competencias que podrán asumir las Comunidades Autónomas, el Estado considerará el ser"],
          quote := "2. Sin perjuicio de las competencias que podrán asumir las Comunidades Autónomas, el Estado considerará el servicio de la cultura como deber y atribución esencial y facilitará la comunicación cultural entre las Comunidades Autónomas, de acuerdo con ellas."
        }
      ]
    },
    {
      loc := ⟨CE.«a149», "3", some 34⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Las Comunidades Autónomas",
          what := "Las materias no atribuidas expresamente al Estado por esta Constitución podrán corresponder a las Comunidades Autónomas, en virtud de sus respectivos Estatutos. La competencia s...",
          cond := ["en caso de conflicto"],
          quote := "3. Las materias no atribuidas expresamente al Estado por esta Constitución podrán corresponder a las Comunidades Autónomas, en virtud de sus respectivos Estatutos. La competencia sobre las materias que no se hayan asumido por los Estatutos de Autonomía corresponderá al Estado, cuyas normas prevalecerán, en caso de conflicto, sobre las de las Comunidades Autónomas en todo lo que no esté atribuido a la exclusiva competencia de éstas. El derecho estatal será, en todo caso, supletorio del derecho de las Comunidades Autónomas."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7, some 8, some 9, some 10, some 11, some 12, some 13, some 14, some 15, some 16, some 17, some 18, some 19, some 20, some 21, some 22, some 23, some 24, some 25, some 26, some 27, some 28, some 29, some 30, some 31, some 32, some 33, some 34]
}
theorem cov_a149_ok : cov_a149.ok = true := by decide +kernel
theorem cov_a149_complete : cov_a149.complete = true := by decide +kernel

/-- Artículo 150 (`BOE-A-1978-31229/a150`) -/
noncomputable def cov_a150 : Coverage := {
  sec := CE.«a150»,
  items := [
    {
      loc := ⟨CE.«a150», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Cortes Generales",
          what := "Las Cortes Generales, en materias de competencia estatal, podrán atribuir a todas o a alguna de las Comunidades Autónomas la facultad de dictar, para sí mismas, normas legislati...",
          exc := ["Sin perjuicio de la competencia de los Tribunales, en cada ley marco se establecerá la modalidad del contro"],
          quote := "1. Las Cortes Generales, en materias de competencia estatal, podrán atribuir a todas o a alguna de las Comunidades Autónomas la facultad de dictar, para sí mismas, normas legislativas en el marco de los principios, bases y directrices fijados por una ley estatal. Sin perjuicio de la competencia de los Tribunales, en cada ley marco se establecerá la modalidad del control de las Cortes Generales sobre estas normas legislativas de las Comunidades Autónomas."
        }
      ]
    },
    {
      loc := ⟨CE.«a150», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "El Estado",
          what := "El Estado podrá transferir o delegar en las Comunidades Autónomas, mediante ley orgánica, facultades correspondientes a materia de titularidad estatal que por su propia naturale...",
          quote := "2. El Estado podrá transferir o delegar en las Comunidades Autónomas, mediante ley orgánica, facultades correspondientes a materia de titularidad estatal que por su propia naturaleza sean susceptibles de transferencia o delegación. La ley preverá en cada caso la correspondiente transferencia de medios financieros, así como las formas de control que se reserve el Estado."
        }
      ]
    },
    {
      loc := ⟨CE.«a150», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "El Estado",
          what := "El Estado podrá dictar leyes que establezcan los principios necesarios para armonizar las disposiciones normativas de las Comunidades Autónomas, aun en el caso de materias atrib...",
          cond := ["cuando así lo exija el interés general"],
          amt := "mayoría absoluta",
          quote := "3. El Estado podrá dictar leyes que establezcan los principios necesarios para armonizar las disposiciones normativas de las Comunidades Autónomas, aun en el caso de materias atribuidas a la competencia de éstas, cuando así lo exija el interés general. Corresponde a las Cortes Generales, por mayoría absoluta de cada Cámara, la apreciación de esta necesidad."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a150_ok : cov_a150.ok = true := by decide +kernel
theorem cov_a150_complete : cov_a150.complete = true := by decide +kernel

/-- Artículo 151 (`BOE-A-1978-31229/a151`) -/
noncomputable def cov_a151 : Coverage := {
  sec := CE.«a151»,
  items := [
    {
      loc := ⟨CE.«a151», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "Los municipios",
          what := "No será preciso dejar transcurrir el plazo de cinco años, a que se refiere el apartado 2 del artículo 148, cuando la iniciativa del proceso autonómico sea acordada dentro del pl...",
          cond := ["cuando la iniciativa del proceso autonómico sea acordada dentro del plazo del artículo"],
          amt := "mayoría absoluta",
          refs := [⟨CE.«a148», "2", some 23⟩, ⟨CE.«a143», "2", some 1⟩],
          quote := "1. No será preciso dejar transcurrir el plazo de cinco años, a que se refiere el apartado 2 del artículo 148, cuando la iniciativa del proceso autonómico sea acordada dentro del plazo del artículo 143.2, además de por las Diputaciones o los órganos interinsulares correspondientes, por las tres cuartas partes de los municipios de cada una de las provincias afectadas que representen, al menos, la mayoría del censo electoral de cada una de ellas y dicha iniciativa sea ratificada mediante referéndum por el voto afirmativo de la mayoría absoluta de los electores de cada provincia en los términos que establezca una ley orgánica."
        }
      ]
    },
    {
      loc := ⟨CE.«a151», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "",
          what := "En el supuesto previsto en el apartado anterior, el procedimiento para la elaboración del Estatuto será el siguiente:",
          quote := "2. En el supuesto previsto en el apartado anterior, el procedimiento para la elaboración del Estatuto será el siguiente:"
        }
      ]
    },
    {
      loc := ⟨CE.«a151», "2/1º", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "El Gobierno",
          what := "º El Gobierno convocará a todos los Diputados y Senadores elegidos en las circunscripciones comprendidas en el ámbito territorial que pretenda acceder al autogobierno, para que...",
          amt := "mayoría absoluta",
          quote := "1.º El Gobierno convocará a todos los Diputados y Senadores elegidos en las circunscripciones comprendidas en el ámbito territorial que pretenda acceder al autogobierno, para que se constituyan en Asamblea, a los solos efectos de elaborar el correspondiente proyecto de Estatuto de autonomía, mediante el acuerdo de la mayoría absoluta de sus miembros."
        }
      ]
    },
    {
      loc := ⟨CE.«a151», "2/2º", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "",
          what := "º Aprobado el proyecto de Estatuto por la Asamblea de Parlamentarios, se remitirá a la Comisión Constitucional del Congreso, la cual, dentro del plazo de dos meses, lo examinará...",
          quote := "2.º Aprobado el proyecto de Estatuto por la Asamblea de Parlamentarios, se remitirá a la Comisión Constitucional del Congreso, la cual, dentro del plazo de dos meses, lo examinará con el concurso y asistencia de una delegación de la Asamblea proponente para determinar de común acuerdo su formulación definitiva."
        }
      ]
    },
    {
      loc := ⟨CE.«a151», "2/3º", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "",
          what := "º Si se alcanzare dicho acuerdo, el texto resultante será sometido a referéndum del cuerpo electoral de las provincias comprendidas en el ámbito territorial del proyectado Estat...",
          quote := "3.º Si se alcanzare dicho acuerdo, el texto resultante será sometido a referéndum del cuerpo electoral de las provincias comprendidas en el ámbito territorial del proyectado Estatuto."
        }
      ]
    },
    {
      loc := ⟨CE.«a151», "2/4º", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "Las Cortes Generales",
          what := "º Si el proyecto de Estatuto es aprobado en cada provincia por la mayoría de los votos válidamente emitidos, será elevado a las Cortes Generales. Los plenos de ambas Cámaras dec...",
          quote := "4.º Si el proyecto de Estatuto es aprobado en cada provincia por la mayoría de los votos válidamente emitidos, será elevado a las Cortes Generales. Los plenos de ambas Cámaras decidirán sobre el texto mediante un voto de ratificación. Aprobado el Estatuto, el Rey lo sancionará y lo promulgará como ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a151», "2/5º", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "Las Cortes Generales",
          what := "º De no alcanzarse el acuerdo a que se refiere el apartado 2 de este número, el proyecto de Estatuto será tramitado como proyecto de ley ante las Cortes Generales. El texto apro...",
          cond := ["En caso de ser aprobado por la mayoría de los votos válidamente emitidos en cada provincia"],
          quote := "5.º De no alcanzarse el acuerdo a que se refiere el apartado 2 de este número, el proyecto de Estatuto será tramitado como proyecto de ley ante las Cortes Generales. El texto aprobado por éstas será sometido a referéndum del cuerpo electoral de las provincias comprendidas en el ámbito territorial del proyectado Estatuto. En caso de ser aprobado por la mayoría de los votos válidamente emitidos en cada provincia, procederá su promulgación en los términos del párrafo anterior."
        }
      ]
    },
    {
      loc := ⟨CE.«a151», "3", some 7⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "Cortes Generales (ley orgánica)",
          what := "En los casos de los párrafos 4.º y 5.º del apartado anterior, la no aprobación del proyecto de Estatuto por una o varias provincias no impedirá la constitución entre las restant...",
          quote := "3. En los casos de los párrafos 4.º y 5.º del apartado anterior, la no aprobación del proyecto de Estatuto por una o varias provincias no impedirá la constitución entre las restantes de la Comunidad Autónoma proyectada, en la forma que establezca la ley orgánica prevista en el apartado 1 de este artículo."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7]
}
theorem cov_a151_ok : cov_a151.ok = true := by decide +kernel
theorem cov_a151_complete : cov_a151.complete = true := by decide +kernel

/-- Artículo 152 (`BOE-A-1978-31229/a152`) -/
noncomputable def cov_a152 : Coverage := {
  sec := CE.«a152»,
  items := [
    {
      loc := ⟨CE.«a152», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Los Estatutos de Autonomía",
          what := "En los Estatutos aprobados por el procedimiento a que se refiere el artículo anterior, la organización institucional autonómica se basará en una Asamblea Legislativa, elegida po...",
          quote := "1. En los Estatutos aprobados por el procedimiento a que se refiere el artículo anterior, la organización institucional autonómica se basará en una Asamblea Legislativa, elegida por sufragio universal, con arreglo a un sistema de representación proporcional que asegure, además, la representación de las diversas zonas del territorio; un Consejo de Gobierno con funciones ejecutivas y administrativas y un Presidente, elegido por la Asamblea, de entre sus miembros, y nombrado por el Rey, al que corresponde la dirección del Consejo de Gobierno, la suprema representación de la respectiva Comunidad y la ordinaria del Estado en aquélla. El Presidente y los miembros del Consejo de Gobierno serán políticamente responsables ante la Asamblea."
        },
        {
          kind := .power,
          who := "Los Estatutos de Autonomía",
          what := "Un Tribunal Superior de Justicia, sin perjuicio de la jurisdicción que corresponde al Tribunal Supremo, culminará la organización judicial en el ámbito territorial de la Comunid...",
          exc := ["sin perjuicio de la jurisdicción que corresponde al Tribunal Supremo, culminará la organización judicial en"],
          quote := "Un Tribunal Superior de Justicia, sin perjuicio de la jurisdicción que corresponde al Tribunal Supremo, culminará la organización judicial en el ámbito territorial de la Comunidad Autónoma. En los Estatutos de las Comunidades Autónomas podrán establecerse los supuestos y las formas de participación de aquéllas en la organización de las demarcaciones judiciales del territorio. Todo ello de conformidad con lo previsto en la ley orgánica del poder judicial y dentro de la unidad e independencia de éste."
        },
        {
          kind := .other,
          who := "",
          what := "Sin perjuicio de lo dispuesto en el artículo 123, las sucesivas instancias procesales, en su caso, se agotarán ante órganos judiciales radicados en el mismo territorio de la Com...",
          exc := ["Sin perjuicio de lo dispuesto en el artículo 123, las sucesivas instancias procesales, en su caso, se agota"],
          refs := [⟨CE.«a123», "", none⟩],
          quote := "Sin perjuicio de lo dispuesto en el artículo 123, las sucesivas instancias procesales, en su caso, se agotarán ante órganos judiciales radicados en el mismo territorio de la Comunidad Autónoma en que esté el órgano competente en primera instancia."
        }
      ]
    },
    {
      loc := ⟨CE.«a152», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Una vez sancionados y promulgados los respectivos Estatutos, solamente podrán ser modificados mediante los procedimientos en ellos establecidos y con referéndum entre los electo...",
          quote := "2. Una vez sancionados y promulgados los respectivos Estatutos, solamente podrán ser modificados mediante los procedimientos en ellos establecidos y con referéndum entre los electores inscritos en los censos correspondientes."
        }
      ]
    },
    {
      loc := ⟨CE.«a152», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Los Estatutos de Autonomía",
          what := "Mediante la agrupación de municipios limítrofes, los Estatutos podrán establecer circunscripciones territoriales propias, que gozarán de plena personalidad jurídica.",
          quote := "3. Mediante la agrupación de municipios limítrofes, los Estatutos podrán establecer circunscripciones territoriales propias, que gozarán de plena personalidad jurídica."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a152_ok : cov_a152.ok = true := by decide +kernel
theorem cov_a152_complete : cov_a152.complete = true := by decide +kernel

/-- Artículo 153 (`BOE-A-1978-31229/a153`) -/
noncomputable def cov_a153 : Coverage := {
  sec := CE.«a153»,
  items := [
    {
      loc := ⟨CE.«a153», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "El control de la actividad de los órganos de las Comunidades Autónomas se ejercerá:",
          quote := "El control de la actividad de los órganos de las Comunidades Autónomas se ejercerá:"
        }
      ]
    },
    {
      loc := ⟨CE.«a153», "a", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "Por el Tribunal Constitucional, el relativo a la constitucionalidad de sus disposiciones normativas con fuerza de ley.",
          quote := "a) Por el Tribunal Constitucional, el relativo a la constitucionalidad de sus disposiciones normativas con fuerza de ley."
        }
      ]
    },
    {
      loc := ⟨CE.«a153», "b", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "Por el Gobierno, previo dictamen del Consejo de Estado, el del ejercicio de funciones delegadas a que se refiere el apartado 2 del artículo 150.",
          refs := [⟨CE.«a150», "2", some 1⟩],
          quote := "b) Por el Gobierno, previo dictamen del Consejo de Estado, el del ejercicio de funciones delegadas a que se refiere el apartado 2 del artículo 150."
        }
      ]
    },
    {
      loc := ⟨CE.«a153», "c", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "Por la jurisdicción contencioso-administrativa, el de la administración autónoma y sus normas reglamentarias.",
          quote := "c) Por la jurisdicción contencioso-administrativa, el de la administración autónoma y sus normas reglamentarias."
        }
      ]
    },
    {
      loc := ⟨CE.«a153», "d", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Las Comunidades Autónomas",
          what := "Por el Tribunal de Cuentas, el económico y presupuestario.",
          quote := "d) Por el Tribunal de Cuentas, el económico y presupuestario."
        }
      ]
    }
  ],
  worded := [none, some 0, some 1, some 2, some 3]
}
theorem cov_a153_ok : cov_a153.ok = true := by decide +kernel
theorem cov_a153_complete : cov_a153.complete = true := by decide +kernel

/-- Artículo 154 (`BOE-A-1978-31229/a154`) -/
noncomputable def cov_a154 : Coverage := {
  sec := CE.«a154»,
  items := [
    {
      loc := ⟨CE.«a154», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El Delegado del Gobierno",
          what := "Un Delegado nombrado por el Gobierno dirigirá la Administración del Estado en el territorio de la Comunidad Autónoma y la coordinará, cuando proceda, con la administración propi...",
          cond := ["cuando proceda"],
          quote := "Un Delegado nombrado por el Gobierno dirigirá la Administración del Estado en el territorio de la Comunidad Autónoma y la coordinará, cuando proceda, con la administración propia de la Comunidad."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a154_ok : cov_a154.ok = true := by decide +kernel
theorem cov_a154_complete : cov_a154.complete = true := by decide +kernel

/-- Artículo 155 (`BOE-A-1978-31229/a155`) -/
noncomputable def cov_a155 : Coverage := {
  sec := CE.«a155»,
  items := [
    {
      loc := ⟨CE.«a155», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "El Gobierno",
          what := "Si una Comunidad Autónoma no cumpliere las obligaciones que la Constitución u otras leyes le impongan, o actuare de forma que atente gravemente al interés general de España, el...",
          amt := "mayoría absoluta",
          quote := "1. Si una Comunidad Autónoma no cumpliere las obligaciones que la Constitución u otras leyes le impongan, o actuare de forma que atente gravemente al interés general de España, el Gobierno, previo requerimiento al Presidente de la Comunidad Autónoma y, en el caso de no ser atendido, con la aprobación por mayoría absoluta del Senado, podrá adoptar las medidas necesarias para obligar a aquélla al cumplimiento forzoso de dichas obligaciones o para la protección del mencionado interés general."
        }
      ]
    },
    {
      loc := ⟨CE.«a155», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "El Gobierno",
          what := "Para la ejecución de las medidas previstas en el apartado anterior, el Gobierno podrá dar instrucciones a todas las autoridades de las Comunidades Autónomas.",
          quote := "2. Para la ejecución de las medidas previstas en el apartado anterior, el Gobierno podrá dar instrucciones a todas las autoridades de las Comunidades Autónomas."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a155_ok : cov_a155.ok = true := by decide +kernel
theorem cov_a155_complete : cov_a155.complete = true := by decide +kernel

/-- Artículo 156 (`BOE-A-1978-31229/a156`) -/
noncomputable def cov_a156 : Coverage := {
  sec := CE.«a156»,
  items := [
    {
      loc := ⟨CE.«a156», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Las Comunidades Autónomas",
          what := "Las Comunidades Autónomas gozarán de autonomía financiera para el desarrollo y ejecución de sus competencias con arreglo a los principios de coordinación con la Hacienda estatal...",
          quote := "1. Las Comunidades Autónomas gozarán de autonomía financiera para el desarrollo y ejecución de sus competencias con arreglo a los principios de coordinación con la Hacienda estatal y de solidaridad entre todos los españoles."
        }
      ]
    },
    {
      loc := ⟨CE.«a156», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Comunidades Autónomas",
          what := "Las Comunidades Autónomas podrán actuar como delegados o colaboradores del Estado para la recaudación, la gestión y la liquidación de los recursos tributarios de aquél, de acuer...",
          quote := "2. Las Comunidades Autónomas podrán actuar como delegados o colaboradores del Estado para la recaudación, la gestión y la liquidación de los recursos tributarios de aquél, de acuerdo con las leyes y los Estatutos."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a156_ok : cov_a156.ok = true := by decide +kernel
theorem cov_a156_complete : cov_a156.complete = true := by decide +kernel

/-- Artículo 157 (`BOE-A-1978-31229/a157`) -/
noncomputable def cov_a157 : Coverage := {
  sec := CE.«a157»,
  items := [
    {
      loc := ⟨CE.«a157», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "Las Comunidades Autónomas",
          what := "Los recursos de las Comunidades Autónomas estarán constituidos por:",
          quote := "1. Los recursos de las Comunidades Autónomas estarán constituidos por:"
        }
      ]
    },
    {
      loc := ⟨CE.«a157», "1/a", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "Las Comunidades Autónomas",
          what := "Impuestos cedidos total o parcialmente por el Estado; recargos sobre impuestos estatales y otras participaciones en los ingresos del Estado.",
          quote := "a) Impuestos cedidos total o parcialmente por el Estado; recargos sobre impuestos estatales y otras participaciones en los ingresos del Estado."
        }
      ]
    },
    {
      loc := ⟨CE.«a157», "1/b", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "Las Comunidades Autónomas",
          what := "Sus propios impuestos, tasas y contribuciones especiales.",
          quote := "b) Sus propios impuestos, tasas y contribuciones especiales."
        }
      ]
    },
    {
      loc := ⟨CE.«a157», "1/c", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "Las Comunidades Autónomas",
          what := "Transferencias de un Fondo de Compensación interterritorial y otras asignaciones con cargo a los Presupuestos Generales del Estado.",
          quote := "c) Transferencias de un Fondo de Compensación interterritorial y otras asignaciones con cargo a los Presupuestos Generales del Estado."
        }
      ]
    },
    {
      loc := ⟨CE.«a157», "1/d", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "Las Comunidades Autónomas",
          what := "Rendimientos procedentes de su patrimonio e ingresos de derecho privado.",
          quote := "d) Rendimientos procedentes de su patrimonio e ingresos de derecho privado."
        }
      ]
    },
    {
      loc := ⟨CE.«a157», "1/e", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "Las Comunidades Autónomas",
          what := "El producto de las operaciones de crédito.",
          quote := "e) El producto de las operaciones de crédito."
        }
      ]
    },
    {
      loc := ⟨CE.«a157», "2", some 6⟩,
      basis := .auto,
      rules := [
        {
          kind := .prohibition,
          who := "Las Comunidades Autónomas",
          what := "Las Comunidades Autónomas no podrán en ningún caso adoptar medidas tributarias sobre bienes situados fuera de su territorio o que supongan obstáculo para la libre circulación de...",
          quote := "2. Las Comunidades Autónomas no podrán en ningún caso adoptar medidas tributarias sobre bienes situados fuera de su territorio o que supongan obstáculo para la libre circulación de mercancías o servicios."
        }
      ]
    },
    {
      loc := ⟨CE.«a157», "3", some 7⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Comunidades Autónomas",
          what := "Mediante ley orgánica podrá regularse el ejercicio de las competencias financieras enumeradas en el precedente apartado 1, las normas para resolver los conflictos que pudieran s...",
          quote := "3. Mediante ley orgánica podrá regularse el ejercicio de las competencias financieras enumeradas en el precedente apartado 1, las normas para resolver los conflictos que pudieran surgir y las posibles formas de colaboración financiera entre las Comunidades Autónomas y el Estado."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5, some 6, some 7]
}
theorem cov_a157_ok : cov_a157.ok = true := by decide +kernel
theorem cov_a157_complete : cov_a157.complete = true := by decide +kernel

/-- Artículo 158 (`BOE-A-1978-31229/a158`) -/
noncomputable def cov_a158 : Coverage := {
  sec := CE.«a158»,
  items := [
    {
      loc := ⟨CE.«a158», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Comunidades Autónomas",
          what := "En los Presupuestos Generales del Estado podrá establecerse una asignación a las Comunidades Autónomas en función del volumen de los servicios y actividades estatales que hayan...",
          quote := "1. En los Presupuestos Generales del Estado podrá establecerse una asignación a las Comunidades Autónomas en función del volumen de los servicios y actividades estatales que hayan asumido y de la garantía de un nivel mínimo en la prestación de los servicios públicos fundamentales en todo el territorio español."
        }
      ]
    },
    {
      loc := ⟨CE.«a158», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "Las Cortes Generales",
          what := "Con el fin de corregir desequilibrios económicos interterritoriales y hacer efectivo el principio de solidaridad, se constituirá un Fondo de Compensación con destino a gastos de...",
          quote := "2. Con el fin de corregir desequilibrios económicos interterritoriales y hacer efectivo el principio de solidaridad, se constituirá un Fondo de Compensación con destino a gastos de inversión, cuyos recursos serán distribuidos por las Cortes Generales entre las Comunidades Autónomas y provincias, en su caso."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a158_ok : cov_a158.ok = true := by decide +kernel
theorem cov_a158_complete : cov_a158.complete = true := by decide +kernel

/-- Artículo 159 (`BOE-A-1978-31229/a159`) -/
noncomputable def cov_a159 : Coverage := {
  sec := CE.«a159»,
  items := [
    {
      loc := ⟨CE.«a159», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .establishment,
          who := "El Tribunal Constitucional",
          what := "El Tribunal Constitucional se compone de 12 miembros nombrados por el Rey; de ellos, cuatro a propuesta del Congreso por mayoría de tres quintos de sus miembros; cuatro a propue...",
          amt := "mayoría de tres quintos",
          quote := "1. El Tribunal Constitucional se compone de 12 miembros nombrados por el Rey; de ellos, cuatro a propuesta del Congreso por mayoría de tres quintos de sus miembros; cuatro a propuesta del Senado, con idéntica mayoría; dos a propuesta del Gobierno, y dos a propuesta del Consejo General del Poder Judicial."
        }
      ]
    },
    {
      loc := ⟨CE.«a159», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "Los miembros del Tribunal Constitucional",
          what := "Los miembros del Tribunal Constitucional deberán ser nombrados entre Magistrados y Fiscales, Profesores de Universidad, funcionarios públicos y Abogados, todos ellos juristas de...",
          quote := "2. Los miembros del Tribunal Constitucional deberán ser nombrados entre Magistrados y Fiscales, Profesores de Universidad, funcionarios públicos y Abogados, todos ellos juristas de reconocida competencia con más de quince años de ejercicio profesional."
        }
      ]
    },
    {
      loc := ⟨CE.«a159», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "Los miembros del Tribunal Constitucional",
          what := "Los miembros del Tribunal Constitucional serán designados por un período de nueve años y se renovarán por terceras partes cada tres.",
          quote := "3. Los miembros del Tribunal Constitucional serán designados por un período de nueve años y se renovarán por terceras partes cada tres."
        }
      ]
    },
    {
      loc := ⟨CE.«a159», "4", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "",
          what := "La condición de miembro del Tribunal Constitucional es incompatible: con todo mandato representativo; con los cargos políticos o administrativos; con el desempeño de funciones d...",
          quote := "4. La condición de miembro del Tribunal Constitucional es incompatible: con todo mandato representativo; con los cargos políticos o administrativos; con el desempeño de funciones directivas en un partido político o en un sindicato y con el empleo al servicio de los mismos; con el ejercicio de las carreras judicial y fiscal, y con cualquier actividad profesional o mercantil."
        },
        {
          kind := .other,
          who := "Los miembros del Tribunal Constitucional",
          what := "En lo demás los miembros del Tribunal Constitucional tendrán las incompatibilidades propias de los miembros del poder judicial.",
          quote := "En lo demás los miembros del Tribunal Constitucional tendrán las incompatibilidades propias de los miembros del poder judicial."
        }
      ]
    },
    {
      loc := ⟨CE.«a159», "5", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .exemption,
          who := "Los miembros del Tribunal Constitucional",
          what := "Los miembros del Tribunal Constitucional serán independientes e inamovibles en el ejercicio de su mandato.",
          quote := "5. Los miembros del Tribunal Constitucional serán independientes e inamovibles en el ejercicio de su mandato."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4]
}
theorem cov_a159_ok : cov_a159.ok = true := by decide +kernel
theorem cov_a159_complete : cov_a159.complete = true := by decide +kernel

/-- Artículo 160 (`BOE-A-1978-31229/a160`) -/
noncomputable def cov_a160 : Coverage := {
  sec := CE.«a160»,
  items := [
    {
      loc := ⟨CE.«a160», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Rey",
          what := "El Presidente del Tribunal Constitucional será nombrado entre sus miembros por el Rey, a propuesta del mismo Tribunal en pleno y por un período de tres años.",
          quote := "El Presidente del Tribunal Constitucional será nombrado entre sus miembros por el Rey, a propuesta del mismo Tribunal en pleno y por un período de tres años."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a160_ok : cov_a160.ok = true := by decide +kernel
theorem cov_a160_complete : cov_a160.complete = true := by decide +kernel

/-- Artículo 161 (`BOE-A-1978-31229/a161`) -/
noncomputable def cov_a161 : Coverage := {
  sec := CE.«a161»,
  items := [
    {
      loc := ⟨CE.«a161», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Tribunal Constitucional",
          what := "El Tribunal Constitucional tiene jurisdicción en todo el territorio español y es competente para conocer:",
          quote := "1. El Tribunal Constitucional tiene jurisdicción en todo el territorio español y es competente para conocer:"
        }
      ]
    },
    {
      loc := ⟨CE.«a161», "1/a", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Tribunal Constitucional",
          what := "Del recurso de inconstitucionalidad contra leyes y disposiciones normativas con fuerza de ley. La declaración de inconstitucionalidad de una norma jurídica con rango de ley, int...",
          quote := "a) Del recurso de inconstitucionalidad contra leyes y disposiciones normativas con fuerza de ley. La declaración de inconstitucionalidad de una norma jurídica con rango de ley, interpretada por la jurisprudencia, afectará a ésta, si bien la sentencia o sentencias recaídas no perderán el valor de cosa juzgada."
        }
      ]
    },
    {
      loc := ⟨CE.«a161», "1/b", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Tribunal Constitucional",
          what := "Del recurso de amparo por violación de los derechos y libertades referidos en el artículo 53, 2, de esta Constitución, en los casos y formas que la ley establezca.",
          refs := [⟨CE.«a53», "", none⟩],
          quote := "b) Del recurso de amparo por violación de los derechos y libertades referidos en el artículo 53, 2, de esta Constitución, en los casos y formas que la ley establezca."
        }
      ]
    },
    {
      loc := ⟨CE.«a161», "1/c", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Tribunal Constitucional",
          what := "De los conflictos de competencia entre el Estado y las Comunidades Autónomas o de los de éstas entre sí.",
          quote := "c) De los conflictos de competencia entre el Estado y las Comunidades Autónomas o de los de éstas entre sí."
        }
      ]
    },
    {
      loc := ⟨CE.«a161», "1/d", some 4⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "El Tribunal Constitucional",
          what := "De las demás materias que le atribuyan la Constitución o las leyes orgánicas.",
          quote := "d) De las demás materias que le atribuyan la Constitución o las leyes orgánicas."
        }
      ]
    },
    {
      loc := ⟨CE.«a161», "2", some 5⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "El Gobierno",
          what := "El Gobierno podrá impugnar ante el Tribunal Constitucional las disposiciones y resoluciones adoptadas por los órganos de las Comunidades Autónomas. La impugnación producirá la s...",
          quote := "2. El Gobierno podrá impugnar ante el Tribunal Constitucional las disposiciones y resoluciones adoptadas por los órganos de las Comunidades Autónomas. La impugnación producirá la suspensión de la disposición o resolución recurrida, pero el Tribunal, en su caso, deberá ratificarla o levantarla en un plazo no superior a cinco meses."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3, some 4, some 5]
}
theorem cov_a161_ok : cov_a161.ok = true := by decide +kernel
theorem cov_a161_complete : cov_a161.complete = true := by decide +kernel

/-- Artículo 162 (`BOE-A-1978-31229/a162`) -/
noncomputable def cov_a162 : Coverage := {
  sec := CE.«a162»,
  items := [
    {
      loc := ⟨CE.«a162», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "Están legitimados:",
          quote := "1. Están legitimados:"
        }
      ]
    },
    {
      loc := ⟨CE.«a162», "1/a", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "El Presidente del Gobierno",
          what := "Para interponer el recurso de inconstitucionalidad, el Presidente del Gobierno, el Defensor del Pueblo, 50 Diputados, 50 Senadores, los órganos colegiados ejecutivos de las Comu...",
          quote := "a) Para interponer el recurso de inconstitucionalidad, el Presidente del Gobierno, el Defensor del Pueblo, 50 Diputados, 50 Senadores, los órganos colegiados ejecutivos de las Comunidades Autónomas y, en su caso, las Asambleas de las mismas."
        }
      ]
    },
    {
      loc := ⟨CE.«a162», "1/b", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "Todas las personas",
          what := "Para interponer el recurso de amparo, toda persona natural o jurídica que invoque un interés legítimo, así como el Defensor del Pueblo y el Ministerio Fiscal.",
          quote := "b) Para interponer el recurso de amparo, toda persona natural o jurídica que invoque un interés legítimo, así como el Defensor del Pueblo y el Ministerio Fiscal."
        }
      ]
    },
    {
      loc := ⟨CE.«a162», "2", some 3⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "En los demás casos, la ley orgánica determinará las personas y órganos legitimados.",
          quote := "2. En los demás casos, la ley orgánica determinará las personas y órganos legitimados."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2, some 3]
}
theorem cov_a162_ok : cov_a162.ok = true := by decide +kernel
theorem cov_a162_complete : cov_a162.complete = true := by decide +kernel

/-- Artículo 163 (`BOE-A-1978-31229/a163`) -/
noncomputable def cov_a163 : Coverage := {
  sec := CE.«a163»,
  items := [
    {
      loc := ⟨CE.«a163», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "El Tribunal Constitucional",
          what := "Cuando un órgano judicial considere, en algún proceso, que una norma con rango de ley, aplicable al caso, de cuya validez dependa el fallo, pueda ser contraria a la Constitución...",
          cond := ["Cuando un órgano judicial considere"],
          quote := "Cuando un órgano judicial considere, en algún proceso, que una norma con rango de ley, aplicable al caso, de cuya validez dependa el fallo, pueda ser contraria a la Constitución, planteará la cuestión ante el Tribunal Constitucional en los supuestos, en la forma y con los efectos que establezca la ley, que en ningún caso serán suspensivos."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a163_ok : cov_a163.ok = true := by decide +kernel
theorem cov_a163_complete : cov_a163.complete = true := by decide +kernel

/-- Artículo 164 (`BOE-A-1978-31229/a164`) -/
noncomputable def cov_a164 : Coverage := {
  sec := CE.«a164»,
  items := [
    {
      loc := ⟨CE.«a164», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "Todas las personas",
          what := "Las sentencias del Tribunal Constitucional se publicarán en el boletín oficial del Estado con los votos particulares, si los hubiere. Tienen el valor de cosa juzgada a partir de...",
          quote := "1. Las sentencias del Tribunal Constitucional se publicarán en el boletín oficial del Estado con los votos particulares, si los hubiere. Tienen el valor de cosa juzgada a partir del día siguiente de su publicación y no cabe recurso alguno contra ellas. Las que declaren la inconstitucionalidad de una ley o de una norma con fuerza de ley y todas las que no se limiten a la estimación subjetiva de un derecho, tienen plenos efectos frente a todos."
        }
      ]
    },
    {
      loc := ⟨CE.«a164», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "Salvo que en el fallo se disponga otra cosa, subsistirá la vigencia de la ley en la parte no afectada por la inconstitucionalidad.",
          exc := ["Salvo que en el fallo se disponga otra cosa, subsistirá la vigencia de la ley en la parte no afe"],
          quote := "2. Salvo que en el fallo se disponga otra cosa, subsistirá la vigencia de la ley en la parte no afectada por la inconstitucionalidad."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_a164_ok : cov_a164.ok = true := by decide +kernel
theorem cov_a164_complete : cov_a164.complete = true := by decide +kernel

/-- Artículo 165 (`BOE-A-1978-31229/a165`) -/
noncomputable def cov_a165 : Coverage := {
  sec := CE.«a165»,
  items := [
    {
      loc := ⟨CE.«a165», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .competence,
          who := "Cortes Generales (ley orgánica)",
          what := "Una ley orgánica regulará el funcionamiento del Tribunal Constitucional, el estatuto de sus miembros, el procedimiento ante el mismo y las condiciones para el ejercicio de las a...",
          quote := "Una ley orgánica regulará el funcionamiento del Tribunal Constitucional, el estatuto de sus miembros, el procedimiento ante el mismo y las condiciones para el ejercicio de las acciones."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a165_ok : cov_a165.ok = true := by decide +kernel
theorem cov_a165_complete : cov_a165.complete = true := by decide +kernel

/-- Artículo 166 (`BOE-A-1978-31229/a166`) [curated Hohfeldian rules] -/
noncomputable def cov_a166 : Coverage := {
  sec := CE.«a166»,
  items := [
    {
      loc := ⟨CE.«a166», "", none⟩,
      rules := [
        {
          kind := .power,
          who := "Gobierno, Congreso, Senado y Asambleas de las Comunidades Autónomas",
          what := "ejercen la iniciativa de reforma constitucional en los términos previstos en los apartados 1 y 2 del artículo 87",
          refs := [⟨CE.«a87», "1", some 0⟩, ⟨CE.«a87», "2", some 1⟩],
          quote := "La iniciativa de reforma constitucional se ejercerá en los términos previstos en los apartados 1 y 2 del artículo 87."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a166_ok : cov_a166.ok = true := by decide +kernel
theorem cov_a166_complete : cov_a166.complete = true := by decide +kernel

/-- Artículo 167 (`BOE-A-1978-31229/a167`) [curated Hohfeldian rules] -/
noncomputable def cov_a167 : Coverage := {
  sec := CE.«a167»,
  items := [
    {
      loc := ⟨CE.«a167», "1", some 0⟩,
      rules := [
        {
          kind := .procedure,
          who := "Congreso de los Diputados y Senado",
          what := "aprobarán los proyectos de reforma constitucional ordinaria por mayoría de tres quintos de cada Cámara; en defecto de acuerdo, mediante Comisión paritaria de Diputados y Senadores",
          amt := "mayoría de tres quintos de cada Cámara",
          scope := "reforma constitucional ordinaria",
          quote := "1. Los proyectos de reforma constitucional deberán ser aprobados por una mayoría de tres quintos de cada una de las Cámaras. Si no hubiera acuerdo entre ambas, se intentará obtenerlo mediante la creación de una Comisión de composición paritaria de Diputados y Senadores, que presentará un texto que será votado por el Congreso y el Senado."
        }
      ]
    },
    {
      loc := ⟨CE.«a167», "2", some 1⟩,
      rules := [
        {
          kind := .power,
          who := "Congreso de los Diputados",
          what := "podrá aprobar la reforma por mayoría de dos tercios si no se logra por el procedimiento del apartado 1 y el texto obtuvo mayoría absoluta en el Senado",
          cond := ["no haberse logrado la aprobación conforme al apartado 1", "voto favorable de la mayoría absoluta del Senado"],
          amt := "mayoría de dos tercios del Congreso y mayoría absoluta del Senado",
          refs := [⟨CE.«a167», "1", some 0⟩],
          quote := "2. De no lograrse la aprobación mediante el procedimiento del apartado anterior, y siempre que el texto hubiere obtenido el voto favorable de la mayoría absoluta del Senado, el Congreso, por mayoría de dos tercios, podrá aprobar la reforma."
        }
      ]
    },
    {
      loc := ⟨CE.«a167», "3", some 2⟩,
      rules := [
        {
          kind := .procedure,
          who := "Cortes Generales / cuerpo electoral",
          what := "someter la reforma aprobada a referéndum de ratificación cuando lo solicite una décima parte de los miembros de cualquiera de las Cámaras",
          cond := ["solicitud de una décima parte de los miembros de cualquiera de las Cámaras"],
          when := "dentro de los quince días siguientes a su aprobación",
          amt := "una décima parte de los miembros de cualquiera de las Cámaras",
          quote := "3. Aprobada la reforma por las Cortes Generales, será sometida a referéndum para su ratificación cuando así lo soliciten, dentro de los quince días siguientes a su aprobación, una décima parte de los miembros de cualquiera de las Cámaras."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a167_ok : cov_a167.ok = true := by decide +kernel
theorem cov_a167_complete : cov_a167.complete = true := by decide +kernel

/-- Artículo 168 (`BOE-A-1978-31229/a168`) [curated Hohfeldian rules] -/
noncomputable def cov_a168 : Coverage := {
  sec := CE.«a168»,
  items := [
    {
      loc := ⟨CE.«a168», "1", some 0⟩,
      rules := [
        {
          kind := .procedure,
          who := "Congreso de los Diputados y Senado",
          what := "aprobarán el principio de revisión total o parcial agravada (Título Preliminar, Cap. II Sec. 1.ª Título I, o Título II) por mayoría de dos tercios de cada Cámara y procederán a la disolución inmediata de las Cortes",
          cond := ["revisión total de la Constitución o parcial que afecte al Título Preliminar, Cap. II Sec. 1.ª del Título I, o Título II"],
          amt := "mayoría de dos tercios de cada Cámara",
          scope := "reforma constitucional agravada",
          quote := "1. Cuando se propusiere la revisión total de la Constitución o una parcial que afecte al Título preliminar, al Capítulo segundo, Sección primera del Título I, o al Título II, se procederá a la aprobación del principio por mayoría de dos tercios de cada Cámara, y a la disolución inmediata de las Cortes."
        }
      ]
    },
    {
      loc := ⟨CE.«a168», "2", some 1⟩,
      rules := [
        {
          kind := .procedure,
          who := "Las Cámaras elegidas",
          what := "deberán ratificar la decisión, estudiar el nuevo texto constitucional y aprobarlo por mayoría de dos tercios de ambas Cámaras",
          amt := "mayoría de dos tercios de ambas Cámaras",
          quote := "2. Las Cámaras elegidas deberán ratificar la decisión y proceder al estudio del nuevo texto constitucional, que deberá ser aprobado por mayoría de dos tercios de ambas Cámaras."
        }
      ]
    },
    {
      loc := ⟨CE.«a168», "3", some 2⟩,
      rules := [
        {
          kind := .procedure,
          who := "cuerpo electoral",
          what := "ratificará obligatoriamente mediante referéndum la reforma agravada aprobada por las Cortes Generales",
          scope := "referéndum preceptivo",
          quote := "3. Aprobada la reforma por las Cortes Generales, será sometida a referéndum para su ratificación."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_a168_ok : cov_a168.ok = true := by decide +kernel
theorem cov_a168_complete : cov_a168.complete = true := by decide +kernel

/-- Artículo 169 (`BOE-A-1978-31229/a169`) [curated Hohfeldian rules] -/
noncomputable def cov_a169 : Coverage := {
  sec := CE.«a169»,
  items := [
    {
      loc := ⟨CE.«a169», "", none⟩,
      rules := [
        {
          kind := .prohibition,
          who := "titulares de la iniciativa de reforma constitucional",
          what := "no podrá iniciarse la reforma constitucional en tiempo de guerra o de vigencia de alguno de los estados previstos en el artículo 116 (alarma, excepción o sitio)",
          cond := ["en tiempo de guerra o durante la vigencia de los estados del artículo 116"],
          refs := [⟨CE.«a116», "", none⟩],
          quote := "No podrá iniciarse la reforma constitucional en tiempo de guerra o de vigencia de alguno de los estados previstos en el artículo 116."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_a169_ok : cov_a169.ok = true := by decide +kernel
theorem cov_a169_complete : cov_a169.complete = true := by decide +kernel

/-- Disposición adicional primera (`BOE-A-1978-31229/da1`) -/
noncomputable def cov_da1 : Coverage := {
  sec := CE.«da1»,
  items := [
    {
      loc := ⟨CE.«da1», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .right,
          who := "",
          what := "La Constitución ampara y respeta los derechos históricos de los territorios forales.",
          quote := "La Constitución ampara y respeta los derechos históricos de los territorios forales."
        },
        {
          kind := .other,
          who := "Los Estatutos de Autonomía",
          what := "La actualización general de dicho régimen foral se llevará a cabo, en su caso, en el marco de la Constitución y de los Estatutos de Autonomía.",
          quote := "La actualización general de dicho régimen foral se llevará a cabo, en su caso, en el marco de la Constitución y de los Estatutos de Autonomía."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_da1_ok : cov_da1.ok = true := by decide +kernel
theorem cov_da1_complete : cov_da1.complete = true := by decide +kernel

/-- Disposición adicional segunda (`BOE-A-1978-31229/da2`) -/
noncomputable def cov_da2 : Coverage := {
  sec := CE.«da2»,
  items := [
    {
      loc := ⟨CE.«da2», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "",
          what := "La declaración de mayoría de edad contenida en el artículo 12 de esta Constitución no perjudica las situaciones amparadas por los derechos forales en el ámbito del Derecho privado.",
          refs := [⟨CE.«a12», "", none⟩],
          quote := "La declaración de mayoría de edad contenida en el artículo 12 de esta Constitución no perjudica las situaciones amparadas por los derechos forales en el ámbito del Derecho privado."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_da2_ok : cov_da2.ok = true := by decide +kernel
theorem cov_da2_complete : cov_da2.complete = true := by decide +kernel

/-- Disposición adicional tercera (`BOE-A-1978-31229/da3`) -/
noncomputable def cov_da3 : Coverage := {
  sec := CE.«da3»,
  items := [
    {
      loc := ⟨CE.«da3», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .duty,
          who := "",
          what := "La modificación del régimen económico y fiscal del archipiélago canario requerirá informe previo de la Comunidad Autónoma o, en su caso, del órgano provisional autonómico.",
          quote := "La modificación del régimen económico y fiscal del archipiélago canario requerirá informe previo de la Comunidad Autónoma o, en su caso, del órgano provisional autonómico."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_da3_ok : cov_da3.ok = true := by decide +kernel
theorem cov_da3_complete : cov_da3.complete = true := by decide +kernel

/-- Disposición adicional cuarta (`BOE-A-1978-31229/da4`) -/
noncomputable def cov_da4 : Coverage := {
  sec := CE.«da4»,
  items := [
    {
      loc := ⟨CE.«da4», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Comunidades Autónomas",
          what := "En las Comunidades Autónomas donde tengan su sede más de una Audiencia Territorial, los Estatutos de Autonomía respectivos podrán mantener las existentes, distribuyendo las comp...",
          quote := "En las Comunidades Autónomas donde tengan su sede más de una Audiencia Territorial, los Estatutos de Autonomía respectivos podrán mantener las existentes, distribuyendo las competencias entre ellas, siempre de conformidad con lo previsto en la ley orgánica del poder judicial y dentro de la unidad e independencia de éste."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_da4_ok : cov_da4.ok = true := by decide +kernel
theorem cov_da4_complete : cov_da4.complete = true := by decide +kernel

/-- Disposición transitoria primera (`BOE-A-1978-31229/dt1`) -/
noncomputable def cov_dt1 : Coverage := {
  sec := CE.«dt1»,
  items := [
    {
      loc := ⟨CE.«dt1», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "En los territorios dotados de un régimen provisional de autonomía, sus órganos colegiados superiores, mediante acuerdo adoptado por la mayoría absoluta de sus miembros, podrán s...",
          amt := "mayoría absoluta",
          refs := [⟨CE.«a143», "2", some 1⟩],
          quote := "En los territorios dotados de un régimen provisional de autonomía, sus órganos colegiados superiores, mediante acuerdo adoptado por la mayoría absoluta de sus miembros, podrán sustituir la iniciativa que en el apartado 2 del artículo 143 atribuye a las Diputaciones Provinciales o a los órganos interinsulares correspondientes."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_dt1_ok : cov_dt1.ok = true := by decide +kernel
theorem cov_dt1_complete : cov_dt1.complete = true := by decide +kernel

/-- Disposición transitoria segunda (`BOE-A-1978-31229/dt2`) -/
noncomputable def cov_dt2 : Coverage := {
  sec := CE.«dt2»,
  items := [
    {
      loc := ⟨CE.«dt2», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Los territorios que en el pasado hubiesen plebiscitado afirmativamente proyectos de Estatuto de autonomía y cuenten, al tiempo de promulgarse esta Constitución, con regímenes pr...",
          cond := ["cuando así lo acordaren"],
          amt := "mayoría absoluta",
          refs := [⟨CE.«a148», "2", some 23⟩, ⟨CE.«a151», "", none⟩],
          quote := "Los territorios que en el pasado hubiesen plebiscitado afirmativamente proyectos de Estatuto de autonomía y cuenten, al tiempo de promulgarse esta Constitución, con regímenes provisionales de autonomía podrán proceder inmediatamente en la forma que se prevé en el apartado 2 del artículo 148, cuando así lo acordaren, por mayoría absoluta, sus órganos preautonómicos colegiados superiores, comunicándolo al Gobierno. El proyecto de Estatuto será elaborado de acuerdo con lo establecido en el artículo 151, número 2, a convocatoria del órgano colegiado preautonómico."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_dt2_ok : cov_dt2.ok = true := by decide +kernel
theorem cov_dt2_complete : cov_dt2.complete = true := by decide +kernel

/-- Disposición transitoria tercera (`BOE-A-1978-31229/dt3`) -/
noncomputable def cov_dt3 : Coverage := {
  sec := CE.«dt3»,
  items := [
    {
      loc := ⟨CE.«dt3», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "Todas las personas",
          what := "La iniciativa del proceso autonómico por parte de las Corporaciones locales o de sus miembros, prevista en el apartado 2 del artículo 143, se entiende diferida, con todos sus ef...",
          refs := [⟨CE.«a143», "2", some 1⟩],
          quote := "La iniciativa del proceso autonómico por parte de las Corporaciones locales o de sus miembros, prevista en el apartado 2 del artículo 143, se entiende diferida, con todos sus efectos, hasta la celebración de las primeras elecciones locales una vez vigente la Constitución."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_dt3_ok : cov_dt3.ok = true := by decide +kernel
theorem cov_dt3_complete : cov_dt3.complete = true := by decide +kernel

/-- Disposición transitoria cuarta (`BOE-A-1978-31229/dt4`) -/
noncomputable def cov_dt4 : Coverage := {
  sec := CE.«dt4»,
  items := [
    {
      loc := ⟨CE.«dt4», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .power,
          who := "",
          what := "En el caso de Navarra, y a efectos de su incorporación al Consejo General Vasco o al régimen autonómico vasco que le sustituya, en lugar de lo que establece el artículo 143 de l...",
          refs := [⟨CE.«a143», "", none⟩],
          quote := "1. En el caso de Navarra, y a efectos de su incorporación al Consejo General Vasco o al régimen autonómico vasco que le sustituya, en lugar de lo que establece el artículo 143 de la Constitución, la iniciativa corresponde al Órgano Foral competente, el cual adoptará su decisión por mayoría de los miembros que lo componen. Para la validez de dicha iniciativa será preciso, además, que la decisión del Órgano Foral competente sea ratificada por referéndum expresamente convocado al efecto, y aprobado por mayoría de los votos válidos emitidos."
        }
      ]
    },
    {
      loc := ⟨CE.«dt4», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "",
          what := "Si la iniciativa no prosperase, solamente se podrá reproducir la misma en distinto período del mandato del Órgano Foral competente, y en todo caso, cuando haya transcurrido el p...",
          cond := ["cuando haya transcurrido el plazo mínimo que establece el artículo 143"],
          refs := [⟨CE.«a143», "", none⟩],
          quote := "2. Si la iniciativa no prosperase, solamente se podrá reproducir la misma en distinto período del mandato del Órgano Foral competente, y en todo caso, cuando haya transcurrido el plazo mínimo que establece el artículo 143."
        }
      ]
    }
  ],
  worded := [some 0, some 1]
}
theorem cov_dt4_ok : cov_dt4.ok = true := by decide +kernel
theorem cov_dt4_complete : cov_dt4.complete = true := by decide +kernel

/-- Disposición transitoria quinta (`BOE-A-1978-31229/dt5`) -/
noncomputable def cov_dt5 : Coverage := {
  sec := CE.«dt5»,
  items := [
    {
      loc := ⟨CE.«dt5», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .permission,
          who := "Las Cortes Generales",
          what := "Las ciudades de Ceuta y Melilla podrán constituirse en Comunidades Autónomas si así lo deciden sus respectivos Ayuntamientos, mediante acuerdo adoptado por la mayoría absoluta d...",
          amt := "mayoría absoluta",
          refs := [⟨CE.«a144», "", none⟩],
          quote := "Las ciudades de Ceuta y Melilla podrán constituirse en Comunidades Autónomas si así lo deciden sus respectivos Ayuntamientos, mediante acuerdo adoptado por la mayoría absoluta de sus miembros y así lo autorizan las Cortes Generales, mediante una ley orgánica, en los términos previstos en el artículo 144."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_dt5_ok : cov_dt5.ok = true := by decide +kernel
theorem cov_dt5_complete : cov_dt5.complete = true := by decide +kernel

/-- Disposición transitoria sexta (`BOE-A-1978-31229/dt6`) -/
noncomputable def cov_dt6 : Coverage := {
  sec := CE.«dt6»,
  items := [
    {
      loc := ⟨CE.«dt6», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "",
          what := "Cuando se remitieran a la Comisión Constitucional del Congreso varios proyectos de Estatuto, se dictaminarán por el orden de entrada en aquélla, y el plazo de dos meses a que se...",
          cond := ["Cuando se remitieran a la Comisión Constitucional del Congreso varios proyectos de Esta"],
          refs := [⟨CE.«a151», "", none⟩],
          quote := "Cuando se remitieran a la Comisión Constitucional del Congreso varios proyectos de Estatuto, se dictaminarán por el orden de entrada en aquélla, y el plazo de dos meses a que se refiere el artículo 151 empezará a contar desde que la Comisión termine el estudio del proyecto o proyectos de que sucesivamente haya conocido."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_dt6_ok : cov_dt6.ok = true := by decide +kernel
theorem cov_dt6_complete : cov_dt6.complete = true := by decide +kernel

/-- Disposición transitoria séptima (`BOE-A-1978-31229/dt7`) -/
noncomputable def cov_dt7 : Coverage := {
  sec := CE.«dt7»,
  items := [
    {
      loc := ⟨CE.«dt7», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "",
          what := "Los organismos provisionales autonómicos se considerarán disueltos en los siguientes casos:",
          quote := "Los organismos provisionales autonómicos se considerarán disueltos en los siguientes casos:"
        }
      ]
    },
    {
      loc := ⟨CE.«dt7», "a", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "Los Estatutos de Autonomía",
          what := "Una vez constituidos los órganos que establezcan los Estatutos de Autonomía aprobados conforme a esta Constitución.",
          quote := "a) Una vez constituidos los órganos que establezcan los Estatutos de Autonomía aprobados conforme a esta Constitución."
        }
      ]
    },
    {
      loc := ⟨CE.«dt7», "b", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "",
          what := "En el supuesto de que la iniciativa del proceso autonómico no llegara a prosperar por no cumplir los requisitos previstos en el artículo 143.",
          refs := [⟨CE.«a143», "", none⟩],
          quote := "b) En el supuesto de que la iniciativa del proceso autonómico no llegara a prosperar por no cumplir los requisitos previstos en el artículo 143."
        }
      ]
    },
    {
      loc := ⟨CE.«dt7», "c", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "",
          what := "Si el organismo no hubiera ejercido el derecho que le reconoce la disposición transitoria primera en el plazo de tres años.",
          when := "en el plazo de tres años",
          quote := "c) Si el organismo no hubiera ejercido el derecho que le reconoce la disposición transitoria primera en el plazo de tres años."
        }
      ]
    }
  ],
  worded := [none, some 0, some 1, some 2]
}
theorem cov_dt7_ok : cov_dt7.ok = true := by decide +kernel
theorem cov_dt7_complete : cov_dt7.complete = true := by decide +kernel

/-- Disposición transitoria octava (`BOE-A-1978-31229/dt8`) -/
noncomputable def cov_dt8 : Coverage := {
  sec := CE.«dt8»,
  items := [
    {
      loc := ⟨CE.«dt8», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .other,
          who := "Las Cámaras",
          what := "Las Cámaras que han aprobado la presente Constitución asumirán, tras la entrada en vigor de la misma, las funciones y competencias que en ella se señalan, respectivamente, para...",
          quote := "1. Las Cámaras que han aprobado la presente Constitución asumirán, tras la entrada en vigor de la misma, las funciones y competencias que en ella se señalan, respectivamente, para el Congreso y el Senado, sin que en ningún caso su mandato se extienda más allá del 15 de junio de 1981."
        }
      ]
    },
    {
      loc := ⟨CE.«dt8», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "",
          what := "A los efectos de lo establecido en el artículo 99, la promulgación de la Constitución se considerará como supuesto constitucional en el que procede su aplicación. A tal efecto,...",
          refs := [⟨CE.«a99», "", none⟩],
          quote := "2. A los efectos de lo establecido en el artículo 99, la promulgación de la Constitución se considerará como supuesto constitucional en el que procede su aplicación. A tal efecto, a partir de la citada promulgación se abrirá un período de treinta días para la aplicación de lo dispuesto en dicho artículo."
        },
        {
          kind := .permission,
          who := "",
          what := "Durante este período, el actual Presidente del Gobierno, que asumirá las funciones y competencias que para dicho cargo establece la Constitución, podrá optar por utilizar la fac...",
          refs := [⟨CE.«a101», "2", some 1⟩, ⟨CE.«a115», "", none⟩, ⟨CE.«a99», "", none⟩],
          quote := "Durante este período, el actual Presidente del Gobierno, que asumirá las funciones y competencias que para dicho cargo establece la Constitución, podrá optar por utilizar la facultad que le reconoce el artículo 115 o dar paso, mediante la dimisión, a la aplicación de lo establecido en el artículo 99, quedando en este último caso en la situación prevista en el apartado 2 del artículo 101."
        }
      ]
    },
    {
      loc := ⟨CE.«dt8», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .procedure,
          who := "",
          what := "En caso de disolución, de acuerdo con lo previsto en el artículo 115, y si no se hubiera desarrollado legalmente lo previsto en los artículos 68 y 69, serán de aplicación en las...",
          cond := ["En caso de disolución"],
          refs := [⟨CE.«a70», "1", some 0⟩, ⟨CE.«a68», "", none⟩, ⟨CE.«a69», "", none⟩, ⟨CE.«a115», "", none⟩],
          quote := "3. En caso de disolución, de acuerdo con lo previsto en el artículo 115, y si no se hubiera desarrollado legalmente lo previsto en los artículos 68 y 69, serán de aplicación en las elecciones las normas vigentes con anterioridad, con las solas excepciones de que en lo referente a inelegibilidades e incompatibilidades se aplicará directamente lo previsto en el inciso segundo de la letra b) del apartado 1 del artículo 70 de la Constitución, así como lo dispuesto en la misma respecto a la edad para el voto y lo establecido en el artículo 69,3."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_dt8_ok : cov_dt8.ok = true := by decide +kernel
theorem cov_dt8_complete : cov_dt8.complete = true := by decide +kernel

/-- Disposición transitoria novena (`BOE-A-1978-31229/dt9`) -/
noncomputable def cov_dt9 : Coverage := {
  sec := CE.«dt9»,
  items := [
    {
      loc := ⟨CE.«dt9», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .definition,
          who := "Los miembros del Tribunal Constitucional",
          what := "A los tres años de la elección por vez primera de los miembros del Tribunal Constitucional se procederá por sorteo para la designación de un grupo de cuatro miembros de la misma...",
          refs := [⟨CE.«a159», "", none⟩],
          quote := "A los tres años de la elección por vez primera de los miembros del Tribunal Constitucional se procederá por sorteo para la designación de un grupo de cuatro miembros de la misma procedencia electiva que haya de cesar y renovarse. A estos solos efectos se entenderán agrupados como miembros de la misma procedencia a los dos designados a propuesta del Gobierno y a los dos que proceden de la formulada por el Consejo General del Poder Judicial. Del mismo modo se procederá transcurridos otros tres años entre los dos grupos no afectados por el sorteo anterior. A partir de entonces se estará a lo establecido en el número 3 del artículo 159."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_dt9_ok : cov_dt9.ok = true := by decide +kernel
theorem cov_dt9_complete : cov_dt9.complete = true := by decide +kernel

/-- Disposición derogatoria (`BOE-A-1978-31229/dd`) -/
noncomputable def cov_dd : Coverage := {
  sec := CE.«dd»,
  items := [
    {
      loc := ⟨CE.«dd», "1", some 0⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "Queda derogada la Ley 1/1977, de 4 de enero, para la Reforma Política, así como, en tanto en cuanto no estuvieran ya derogadas por la anteriormente mencionada Ley, la de Princip...",
          quote := "1. Queda derogada la Ley 1/1977, de 4 de enero, para la Reforma Política, así como, en tanto en cuanto no estuvieran ya derogadas por la anteriormente mencionada Ley, la de Principios del Movimiento Nacional, de 17 de mayo de 1958; el Fuero de los Españoles, de 17 de julio de 1945; el del Trabajo, de 9 de marzo de 1938; la Ley Constitutiva de las Cortes, de 17 de julio de 1942; la Ley de Sucesión en la Jefatura del Estado, de 26 de julio de 1947, todas ellas modificadas por la Ley Orgánica del Estado, de 10 de enero de 1967, y en los mismos términos esta última y la de Referéndum Nacional de 22 de octubre de 1945."
        }
      ]
    },
    {
      loc := ⟨CE.«dd», "2", some 1⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "En tanto en cuanto pudiera conservar alguna vigencia, se considera definitivamente derogada la Ley de 25 de octubre de 1839 en lo que pudiera afectar a las provincias de Álava,...",
          quote := "2. En tanto en cuanto pudiera conservar alguna vigencia, se considera definitivamente derogada la Ley de 25 de octubre de 1839 en lo que pudiera afectar a las provincias de Álava, Guipúzcoa y Vizcaya."
        },
        {
          kind := .effect,
          who := "El legislador (la ley)",
          what := "En los mismos términos se considera definitivamente derogada la Ley de 21 de julio de 1876.",
          quote := "En los mismos términos se considera definitivamente derogada la Ley de 21 de julio de 1876."
        }
      ]
    },
    {
      loc := ⟨CE.«dd», "3", some 2⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "",
          what := "Asimismo quedan derogadas cuantas disposiciones se opongan a lo establecido en esta Constitución.",
          quote := "3. Asimismo quedan derogadas cuantas disposiciones se opongan a lo establecido en esta Constitución."
        }
      ]
    }
  ],
  worded := [some 0, some 1, some 2]
}
theorem cov_dd_ok : cov_dd.ok = true := by decide +kernel
theorem cov_dd_complete : cov_dd.complete = true := by decide +kernel

/-- Disposición final (`BOE-A-1978-31229/df`) -/
noncomputable def cov_df : Coverage := {
  sec := CE.«df»,
  items := [
    {
      loc := ⟨CE.«df», "", none⟩,
      basis := .auto,
      rules := [
        {
          kind := .effect,
          who := "",
          what := "Esta Constitución entrará en vigor el mismo día de la publicación de su texto oficial en el boletín oficial del Estado. Se publicará también en las demás lenguas de España.",
          quote := "Esta Constitución entrará en vigor el mismo día de la publicación de su texto oficial en el boletín oficial del Estado. Se publicará también en las demás lenguas de España."
        }
      ]
    }
  ],
  worded := [none]
}
theorem cov_df_ok : cov_df.ok = true := by decide +kernel
theorem cov_df_complete : cov_df.complete = true := by decide +kernel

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

noncomputable def coverages_2 : List Coverage := [cov_a61, cov_a62, cov_a63, cov_a64, cov_a65, cov_a66, cov_a67, cov_a68, cov_a69, cov_a70, cov_a71, cov_a72, cov_a73, cov_a74, cov_a75, cov_a76, cov_a77, cov_a78, cov_a79, cov_a80, cov_a81, cov_a82, cov_a83, cov_a84, cov_a85, cov_a86, cov_a87, cov_a88, cov_a89, cov_a90]
theorem coverages_2_ok : coverages_2.all Coverage.ok = true := by
  simp only [coverages_2, List.all_cons, List.all_nil, Bool.and_true, cov_a61_ok, cov_a62_ok, cov_a63_ok, cov_a64_ok, cov_a65_ok, cov_a66_ok, cov_a67_ok, cov_a68_ok, cov_a69_ok, cov_a70_ok, cov_a71_ok, cov_a72_ok, cov_a73_ok, cov_a74_ok, cov_a75_ok, cov_a76_ok, cov_a77_ok, cov_a78_ok, cov_a79_ok, cov_a80_ok, cov_a81_ok, cov_a82_ok, cov_a83_ok, cov_a84_ok, cov_a85_ok, cov_a86_ok, cov_a87_ok, cov_a88_ok, cov_a89_ok, cov_a90_ok]
theorem coverages_2_complete : coverages_2.all Coverage.complete = true := by
  simp only [coverages_2, List.all_cons, List.all_nil, Bool.and_true, cov_a61_complete, cov_a62_complete, cov_a63_complete, cov_a64_complete, cov_a65_complete, cov_a66_complete, cov_a67_complete, cov_a68_complete, cov_a69_complete, cov_a70_complete, cov_a71_complete, cov_a72_complete, cov_a73_complete, cov_a74_complete, cov_a75_complete, cov_a76_complete, cov_a77_complete, cov_a78_complete, cov_a79_complete, cov_a80_complete, cov_a81_complete, cov_a82_complete, cov_a83_complete, cov_a84_complete, cov_a85_complete, cov_a86_complete, cov_a87_complete, cov_a88_complete, cov_a89_complete, cov_a90_complete]

noncomputable def coverages_3 : List Coverage := [cov_a91, cov_a92, cov_a93, cov_a94, cov_a95, cov_a96, cov_a97, cov_a98, cov_a99, cov_a100, cov_a101, cov_a102, cov_a103, cov_a104, cov_a105, cov_a106, cov_a107, cov_a108, cov_a109, cov_a110, cov_a111, cov_a112, cov_a113, cov_a114, cov_a115, cov_a116, cov_a117, cov_a118, cov_a119, cov_a120]
theorem coverages_3_ok : coverages_3.all Coverage.ok = true := by
  simp only [coverages_3, List.all_cons, List.all_nil, Bool.and_true, cov_a91_ok, cov_a92_ok, cov_a93_ok, cov_a94_ok, cov_a95_ok, cov_a96_ok, cov_a97_ok, cov_a98_ok, cov_a99_ok, cov_a100_ok, cov_a101_ok, cov_a102_ok, cov_a103_ok, cov_a104_ok, cov_a105_ok, cov_a106_ok, cov_a107_ok, cov_a108_ok, cov_a109_ok, cov_a110_ok, cov_a111_ok, cov_a112_ok, cov_a113_ok, cov_a114_ok, cov_a115_ok, cov_a116_ok, cov_a117_ok, cov_a118_ok, cov_a119_ok, cov_a120_ok]
theorem coverages_3_complete : coverages_3.all Coverage.complete = true := by
  simp only [coverages_3, List.all_cons, List.all_nil, Bool.and_true, cov_a91_complete, cov_a92_complete, cov_a93_complete, cov_a94_complete, cov_a95_complete, cov_a96_complete, cov_a97_complete, cov_a98_complete, cov_a99_complete, cov_a100_complete, cov_a101_complete, cov_a102_complete, cov_a103_complete, cov_a104_complete, cov_a105_complete, cov_a106_complete, cov_a107_complete, cov_a108_complete, cov_a109_complete, cov_a110_complete, cov_a111_complete, cov_a112_complete, cov_a113_complete, cov_a114_complete, cov_a115_complete, cov_a116_complete, cov_a117_complete, cov_a118_complete, cov_a119_complete, cov_a120_complete]

noncomputable def coverages_4 : List Coverage := [cov_a121, cov_a122, cov_a123, cov_a124, cov_a125, cov_a126, cov_a127, cov_a128, cov_a129, cov_a130, cov_a131, cov_a132, cov_a133, cov_a134, cov_a135, cov_a136, cov_a137, cov_a138, cov_a139, cov_a140, cov_a141, cov_a142, cov_a143, cov_a144, cov_a145, cov_a146, cov_a147, cov_a148, cov_a149, cov_a150]
theorem coverages_4_ok : coverages_4.all Coverage.ok = true := by
  simp only [coverages_4, List.all_cons, List.all_nil, Bool.and_true, cov_a121_ok, cov_a122_ok, cov_a123_ok, cov_a124_ok, cov_a125_ok, cov_a126_ok, cov_a127_ok, cov_a128_ok, cov_a129_ok, cov_a130_ok, cov_a131_ok, cov_a132_ok, cov_a133_ok, cov_a134_ok, cov_a135_ok, cov_a136_ok, cov_a137_ok, cov_a138_ok, cov_a139_ok, cov_a140_ok, cov_a141_ok, cov_a142_ok, cov_a143_ok, cov_a144_ok, cov_a145_ok, cov_a146_ok, cov_a147_ok, cov_a148_ok, cov_a149_ok, cov_a150_ok]
theorem coverages_4_complete : coverages_4.all Coverage.complete = true := by
  simp only [coverages_4, List.all_cons, List.all_nil, Bool.and_true, cov_a121_complete, cov_a122_complete, cov_a123_complete, cov_a124_complete, cov_a125_complete, cov_a126_complete, cov_a127_complete, cov_a128_complete, cov_a129_complete, cov_a130_complete, cov_a131_complete, cov_a132_complete, cov_a133_complete, cov_a134_complete, cov_a135_complete, cov_a136_complete, cov_a137_complete, cov_a138_complete, cov_a139_complete, cov_a140_complete, cov_a141_complete, cov_a142_complete, cov_a143_complete, cov_a144_complete, cov_a145_complete, cov_a146_complete, cov_a147_complete, cov_a148_complete, cov_a149_complete, cov_a150_complete]

noncomputable def coverages_5 : List Coverage := [cov_a151, cov_a152, cov_a153, cov_a154, cov_a155, cov_a156, cov_a157, cov_a158, cov_a159, cov_a160, cov_a161, cov_a162, cov_a163, cov_a164, cov_a165, cov_a166, cov_a167, cov_a168, cov_a169, cov_da1, cov_da2, cov_da3, cov_da4, cov_dt1, cov_dt2, cov_dt3, cov_dt4, cov_dt5, cov_dt6, cov_dt7]
theorem coverages_5_ok : coverages_5.all Coverage.ok = true := by
  simp only [coverages_5, List.all_cons, List.all_nil, Bool.and_true, cov_a151_ok, cov_a152_ok, cov_a153_ok, cov_a154_ok, cov_a155_ok, cov_a156_ok, cov_a157_ok, cov_a158_ok, cov_a159_ok, cov_a160_ok, cov_a161_ok, cov_a162_ok, cov_a163_ok, cov_a164_ok, cov_a165_ok, cov_a166_ok, cov_a167_ok, cov_a168_ok, cov_a169_ok, cov_da1_ok, cov_da2_ok, cov_da3_ok, cov_da4_ok, cov_dt1_ok, cov_dt2_ok, cov_dt3_ok, cov_dt4_ok, cov_dt5_ok, cov_dt6_ok, cov_dt7_ok]
theorem coverages_5_complete : coverages_5.all Coverage.complete = true := by
  simp only [coverages_5, List.all_cons, List.all_nil, Bool.and_true, cov_a151_complete, cov_a152_complete, cov_a153_complete, cov_a154_complete, cov_a155_complete, cov_a156_complete, cov_a157_complete, cov_a158_complete, cov_a159_complete, cov_a160_complete, cov_a161_complete, cov_a162_complete, cov_a163_complete, cov_a164_complete, cov_a165_complete, cov_a166_complete, cov_a167_complete, cov_a168_complete, cov_a169_complete, cov_da1_complete, cov_da2_complete, cov_da3_complete, cov_da4_complete, cov_dt1_complete, cov_dt2_complete, cov_dt3_complete, cov_dt4_complete, cov_dt5_complete, cov_dt6_complete, cov_dt7_complete]

noncomputable def coverages_6 : List Coverage := [cov_dt8, cov_dt9, cov_dd, cov_df]
theorem coverages_6_ok : coverages_6.all Coverage.ok = true := by
  simp only [coverages_6, List.all_cons, List.all_nil, Bool.and_true, cov_dt8_ok, cov_dt9_ok, cov_dd_ok, cov_df_ok]
theorem coverages_6_complete : coverages_6.all Coverage.complete = true := by
  simp only [coverages_6, List.all_cons, List.all_nil, Bool.and_true, cov_dt8_complete, cov_dt9_complete, cov_dd_complete, cov_df_complete]

/-- Complete typed rule coverage for all 184 preceptos of the Constitución Española. -/
noncomputable def allCoverages : List Coverage := coverages_0 ++ coverages_1 ++ coverages_2 ++ coverages_3 ++ coverages_4 ++ coverages_5 ++ coverages_6

theorem allCoverages_count : allCoverages.length = 184 := by decide +kernel

theorem allCoverages_ok : allCoverages.all Coverage.ok = true := by
  simp only [allCoverages, List.all_append, Bool.and_true, coverages_0_ok, coverages_1_ok, coverages_2_ok, coverages_3_ok, coverages_4_ok, coverages_5_ok, coverages_6_ok]

theorem allCoverages_complete : allCoverages.all Coverage.complete = true := by
  simp only [allCoverages, List.all_append, Bool.and_true, coverages_0_complete, coverages_1_complete, coverages_2_complete, coverages_3_complete, coverages_4_complete, coverages_5_complete, coverages_6_complete]

/-- Items are exactly each provision's own text plus every official subdivision, in order. -/
theorem allCoverages_spans : allCoverages.all Coverage.spans = true := by decide +kernel

/-- Read items carry rules; unread items carry none. -/
theorem allCoverages_honest : allCoverages.all Coverage.honest = true := by decide +kernel

/-- Items whose rules a person wrote, items the keyword classifier wrote, and unread items. -/
theorem allCoverages_basis : Coverage.countItems allCoverages .curated = 43 ∧
    Coverage.countItems allCoverages .auto = 499 ∧
    Coverage.countUnread allCoverages = 0 := by decide +kernel

theorem allCoverages_match_ce :
    allCoverages.map (fun c => c.sec.id) = CE.all.map (fun s => s.id) := by decide +kernel

end EsLaw.Rules.CE
