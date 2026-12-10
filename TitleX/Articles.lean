import TitleX.Kernel

/-!
# Title X Articles & Historical Reforms of the Constitución Española (1978)

Encodes the concrete constitutional parameters from the official BOE consolidated text of
the *Constitución Española* (`BOE-A-1978-31229`):
- **Art. 166 CE**: Reform initiative remitted to Art. 87.1 and 87.2 (excluding Art. 87.3).
- **Art. 167 CE**: Ordinary reform procedure (3/5 each Chamber, or absolute majority Senado +
  2/3 Congreso; optional referendum if requested by 1/10 of either Chamber within 15 days).
- **Art. 168 CE**: Aggravated reform procedure (total revision, or partial revision affecting
  Título preliminar [Arts. 1–9], Título I Cap. II Sec. 1.ª [Arts. 15–29], or Título II [Arts. 56–65]).
  Notably omits Título X (Arts. 166–169) from its literal enumeration.
- **Art. 169 CE**: Prohibition of initiating constitutional reform in wartime or during the
  vigency of any state of Art. 116 (alarma, excepción, sitio).
- **Spain's four enacted constitutional reforms**:
  1. **1992** (`BOE-A-1992-20403`, 27 August 1992) — Art. 13.2 CE (Maastricht passive municipal suffrage);
  2. **2011** (`BOE-A-2011-15210`, 27 September 2011) — Art. 135 CE (budgetary stability);
  3. **2024** (`BOE-A-2024-3099`, 15 February 2024) — Art. 49 CE (rights of persons with disabilities);
  4. **2026** (`BOE-A-2026-10881`, 19 May 2026) — Art. 69.3 CE (separate Senate constituency for Formentera).
-/

namespace TitleX

/-- Metadata linking a formal Title X rule to its canonical BOE provision identifier. -/
structure ArticleSpec where
  boeId     : String
  number    : Nat
  title     : String
  crossRefs : List String
  deriving DecidableEq, Repr

/-- Art. 166 CE: *"La iniciativa de reforma constitucional se ejercerá en los términos
    previstos en los apartados 1 y 2 del artículo 87."* -/
def art166Spec : ArticleSpec :=
  { boeId     := "BOE-A-1978-31229/a166"
    number    := 166
    title     := "Iniciativa de reforma constitucional"
    crossRefs := ["BOE-A-1978-31229/a87#1", "BOE-A-1978-31229/a87#2"] }

/-- Art. 167 CE: Ordinary reform procedure (*reforma ordinaria*). -/
def art167Spec : ArticleSpec :=
  { boeId     := "BOE-A-1978-31229/a167"
    number    := 167
    title     := "Procedimiento ordinario de reforma constitucional"
    crossRefs := [] }

/-- Art. 168 CE: Aggravated reform procedure (*reforma agravada*). -/
def art168Spec : ArticleSpec :=
  { boeId     := "BOE-A-1978-31229/a168"
    number    := 168
    title     := "Procedimiento agravado de reforma constitucional"
    crossRefs := [] }

/-- Art. 169 CE: *"No podrá iniciarse la reforma constitucional en tiempo de guerra o de
    vigencia de alguno de los estados previstos en el artículo 116."* -/
def art169Spec : ArticleSpec :=
  { boeId     := "BOE-A-1978-31229/a169"
    number    := 169
    title     := "Límites temporales de la reforma constitucional"
    crossRefs := ["BOE-A-1978-31229/a116"] }

/-- All four articles of Título X CE. -/
def titleXArticles : List ArticleSpec :=
  [art166Spec, art167Spec, art168Spec, art169Spec]

/-- Classify any numbered article (`1..169`) of the 1978 *Constitución Española*
    into its Title X `Part`:
    - Arts. 1–9: `tituloPreliminar` (protected by Art. 168.1);
    - Arts. 15–29: `derechosFundamentales` — Título I, Cap. II, Sec. 1.ª (protected by Art. 168.1);
    - Arts. 56–65: `laCorona` — Título II (protected by Art. 168.1);
    - Arts. 166–169: `tituloX` — Título X (omitted from the literal text of Art. 168.1);
    - All other articles (10–14, 30–55, 66–165): `otherPart` (ordinary Art. 167 reform). -/
def articlePart (artNum : Nat) : Part :=
  if 1 ≤ artNum && artNum ≤ 9 then .tituloPreliminar
  else if 15 ≤ artNum && artNum ≤ 29 then .derechosFundamentales
  else if 56 ≤ artNum && artNum ≤ 65 then .laCorona
  else if 166 ≤ artNum && artNum ≤ 169 then .tituloX
  else .otherPart

/-- The four constitutional targets explicitly protected by the literal text of Art. 168.1 CE (1978):
    *"Cuando se propusiere la revisión total de la Constitución o una parcial que afecte al
    Título preliminar, al Capítulo segundo, Sección primera del Título I, o al Título II..."*
    `Part.tituloX` is absent from this list. -/
def ce1978ProtectedParts : List Part :=
  [.tituloPreliminar, .derechosFundamentales, .laCorona, .totalRevision]

/-- Initial state of the 1978 *Constitución Española*, parameterized by the interpretive
    semantics of Title X (`selfEntrenched = false` for the literal reading of Art. 168.1;
    `selfEntrenched = true` for the self-entrenched reading against *fraude constitucional*). -/
def ce1978 (selfEntrenched : Bool) : ConstState :=
  { protectedParts := ce1978ProtectedParts
    selfEntrenched := selfEntrenched
    versions       := {} }

/-- Literal reading of the 1978 Constitution (`selfEntrenched = false`):
    Art. 168.1 protects only the four targets it explicitly enumerates, omitting Title X. -/
def ce1978Literal : ConstState := ce1978 false

/-- Self-entrenched reading of the 1978 Constitution (`selfEntrenched = true`):
    the doctrinal position that Title X itself cannot be weakened through the ordinary
    Art. 167 procedure. The text of Art. 168.1 does not say this; it is an interpretive
    assumption of the model. -/
def ce1978Entrenched : ConstState := ce1978 true

/-- Standard parliamentary seat count of the Congreso de los Diputados (LOREG Art. 162.1). -/
def congresoSeats : Nat := 350

/-- Representative parliamentary seat count of the Senado (XV Legislatura, 266 seats). -/
def senadoSeats : Nat := 266

/-- Minimal valid Art. 167.1 supermajority record without referendum request:
    210/350 (exact 3/5) in Congreso and 160/266 (> 3/5) in Senado. -/
def standardArt167Record : Art167Record :=
  { congresoVote        := ⟨210, congresoSeats⟩
    senadoVote          := ⟨160, senadoSeats⟩
    referendumRequested := false
    requestWithin15Days := false
    referendumRatified  := false }

/-- Minimal valid Art. 168 aggravated reform record:
    234/350 (> 2/3) Congreso and 178/266 (> 2/3) Senado in both legislatures,
    immediate dissolution of the Cortes, ratification by the new Cortes, and mandatory referendum. -/
def standardArt168Record : Art168Record :=
  { initialCongreso    := ⟨234, congresoSeats⟩
    initialSenado      := ⟨178, senadoSeats⟩
    cortesDissolved    := true
    newCortesRatified  := true
    finalCongreso      := ⟨234, congresoSeats⟩
    finalSenado        := ⟨178, senadoSeats⟩
    referendumRatified := true }

/-- Record of an enacted historical reform of the *Constitución Española*.
    `boeId` and `articleNum` are checked against the BOE amendment record of the consolidated
    Constitution by `tools/audit_grounding.py`. The chamber vote tallies are NOT in the BOE
    corpus and are not verified; only the fact that they clear the Art. 167 thresholds matters
    to the theorems. -/
structure HistoricalReform where
  year       : Nat
  boeId      : String
  articleNum : Nat
  summary    : String
  action     : ReformAction
  deriving DecidableEq, Repr

/-- **1992 Constitutional Reform (`BOE-A-1992-20403`, 27 August 1992) — Art. 13.2 CE.**
    Added passive municipal suffrage for EU citizens to enable ratification of the Treaty of
    Maastricht. Tribunal Constitucional Declaration **DTC 1/1992** confirmed that Art. 13
    (Título I, Cap. I) lies outside Art. 168.1 and therefore follows Art. 167.
    Passed in Congreso (332/350) and Senado (243/254) with no referendum requested. -/
def reform1992_art13 : HistoricalReform :=
  { year       := 1992
    boeId      := "BOE-A-1992-20403"
    articleNum := 13
    summary    := "Art. 13.2 CE: sufragio pasivo en elecciones municipales (Tratado de Maastricht)"
    action     :=
      { initiative := .congreso
        effect     := .amendContent (articlePart 13)
        proof      := .via167
          { congresoVote        := ⟨332, 350⟩
            senadoVote          := ⟨243, 254⟩
            referendumRequested := false
            requestWithin15Days := false
            referendumRatified  := false } } }

/-- **2011 Constitutional Reform (`BOE-A-2011-15210`, 27 September 2011) — Art. 135 CE.**
    Introduced the principle of budgetary stability (*estabilidad presupuestaria*) and absolute
    priority of public debt service in Título VII (*Economía y Hacienda*).
    Passed in Congreso (316/350) and Senado (233/263); referendum requests fell short of 1/10. -/
def reform2011_art135 : HistoricalReform :=
  { year       := 2011
    boeId      := "BOE-A-2011-15210"
    articleNum := 135
    summary    := "Art. 135 CE: principio de estabilidad presupuestaria"
    action     :=
      { initiative := .congreso
        effect     := .amendContent (articlePart 135)
        proof      := .via167
          { congresoVote        := ⟨316, 350⟩
            senadoVote          := ⟨233, 263⟩
            referendumRequested := false
            requestWithin15Days := false
            referendumRatified  := false } } }

/-- **2024 Constitutional Reform (`BOE-A-2024-3099`, 15 February 2024) — Art. 49 CE.**
    Replaced *"disminuidos"* with *"personas con discapacidad"* and updated social protection
    mandates in Título I, Cap. III (*Principios rectores de la política social y económica*).
    Passed in Congreso (312/350) and Senado (254/266) with no referendum requested. -/
def reform2024_art49 : HistoricalReform :=
  { year       := 2024
    boeId      := "BOE-A-2024-3099"
    articleNum := 49
    summary    := "Art. 49 CE: derechos de las personas con discapacidad"
    action     :=
      { initiative := .congreso
        effect     := .amendContent (articlePart 49)
        proof      := .via167
          { congresoVote        := ⟨312, 350⟩
            senadoVote          := ⟨254, 266⟩
            referendumRequested := false
            requestWithin15Days := false
            referendumRatified  := false } } }

/-- **2026 Constitutional Reform (`BOE-A-2026-10881`, 19 May 2026) — Art. 69.3 CE.**
    Created separate island Senate constituencies for Ibiza and Formentera in Título III
    (*De las Cortes Generales*), initiated by the *Parlamento de las Illes Balears* under
    Art. 166 / Art. 87.2 CE and approved under Art. 167.1 (≥ 3/5 of both Chambers, modeled
    here at the exact Art. 167.1 supermajority threshold without referendum). -/
def reform2026_art69 : HistoricalReform :=
  { year       := 2026
    boeId      := "BOE-A-2026-10881"
    articleNum := 69
    summary    := "Art. 69.3 CE: circunscripciones senatoriales independientes de Ibiza y Formentera"
    action     :=
      { initiative := .asambleaCCAA
        effect     := .amendContent (articlePart 69)
        proof      := .via167 standardArt167Record } }

/-- All four enacted historical reforms of the *Constitución Española* (1978–2026). -/
def allHistoricalReforms : List HistoricalReform :=
  [reform1992_art13, reform2011_art135, reform2024_art49, reform2026_art69]

end TitleX
