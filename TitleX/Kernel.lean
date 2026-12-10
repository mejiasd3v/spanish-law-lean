/-!
# Title X Kernel: Formal State Machine for Spanish Constitutional Reform (Arts. 166–169 CE)

Pure Lean 4 formalization of **Título X (De la reforma constitucional)** of the
*Constitución Española* (1978, `BOE-A-1978-31229`), serving as the Spanish constitutional
counterpart to Kurt Gödel's 1947 self-amendment analysis of Article V of the US Constitution.

This module defines:
- Constitutional parts (`Part`) distinguished by Art. 168.1 CE;
- Normalcy and emergency states (`EmergencyState`) governing the Art. 169 lock (cross-referencing Art. 116);
- Constitutional reform initiative bodies (`Initiative`) under Art. 166 (cross-referencing Art. 87.1–2,
  excluding popular legislative initiative under Art. 87.3);
- Exact parliamentary voting thresholds (`ChamberVote`) and procedural records (`Art167Record`,
  `Art168Record`, `ProcedureProof`) for ordinary reform (Art. 167) and aggravated reform (Art. 168);
- The constitutional state machine (`ConstState`, `ReformEffect`, `ReformAction`, `ValidStep`),
  parameterized by `selfEntrenched : Bool` to capture both the literal reading of Art. 168.1
  and a self-entrenched doctrinal reading (Title X amendable only through Art. 168), which the
  text of Art. 168.1 does not state;
- Reflexive-transitive reachability (`Reachable`) and `art167`-only reachability (`ReachableOnly167`).
-/

namespace TitleX

/-- Parts of the *Constitución Española* (1978) distinguished by Art. 168.1 CE. -/
inductive Part where
  /-- Título preliminar (Arts. 1–9 CE). Explicitly protected by Art. 168.1. -/
  | tituloPreliminar
  /-- Título I, Capítulo II, Sección 1.ª: De los derechos fundamentales y de las
      libertades públicas (Arts. 15–29 CE). Explicitly protected by Art. 168.1. -/
  | derechosFundamentales
  /-- Título II: De la Corona (Arts. 56–65 CE). Explicitly protected by Art. 168.1. -/
  | laCorona
  /-- Título X: De la reforma constitucional (Arts. 166–169 CE).
      Notably NOT enumerated in the literal text of Art. 168.1 CE. -/
  | tituloX
  /-- Any other partial provision outside the Art. 168.1 list
      (e.g., Art. 13.2, Art. 49, Art. 69.3, Art. 135, Título III, Título VIII). -/
  | otherPart
  /-- Revisión total de la Constitución (Art. 168.1 CE). -/
  | totalRevision
  deriving DecidableEq, Repr, Inhabited

/-- Constitutional normalcy or emergency state governing Art. 169 CE:
    *"No podrá iniciarse la reforma constitucional en tiempo de guerra o de vigencia
    de alguno de los estados previstos en el artículo 116."* -/
inductive EmergencyState where
  /-- Normal constitutional time: neither war nor any Art. 116 emergency state. -/
  | normal
  /-- Tiempo de guerra (Art. 169 CE). -/
  | war
  /-- Estado de alarma (Art. 116.2 CE). -/
  | alarma
  /-- Estado de excepción (Art. 116.3 CE). -/
  | excepcion
  /-- Estado de sitio (Art. 116.4 CE). -/
  | sitio
  deriving DecidableEq, Repr, Inhabited

/-- Constitutional organ attempting to initiate a reform under Art. 166 CE
    (remitting to Art. 87.1 and 87.2, and thereby excluding Art. 87.3). -/
inductive Initiative where
  /-- El Gobierno (Art. 87.1 CE). -/
  | gobierno
  /-- El Congreso de los Diputados (Art. 87.1 CE). -/
  | congreso
  /-- El Senado (Art. 87.1 CE). -/
  | senado
  /-- Asamblea legislativa de una Comunidad Autónoma (Art. 87.2 CE). -/
  | asambleaCCAA
  /-- Iniciativa legislativa popular (Art. 87.3 CE) — excluded by Art. 166 CE. -/
  | iniciativaPopular
  deriving DecidableEq, Repr, Inhabited

/-- Art. 166 CE initiative eligibility: permits the organs listed in Art. 87.1–2
    and excludes popular legislative initiative (Art. 87.3). -/
def validInitiative : Initiative → Bool
  | .gobierno          => true
  | .congreso          => true
  | .senado            => true
  | .asambleaCCAA      => true
  | .iniciativaPopular => false

/-- The two constitutional reform procedures established in Title X CE. -/
inductive Procedure where
  /-- Reforma ordinaria (Art. 167 CE). -/
  | art167
  /-- Reforma agravada (Art. 168 CE). -/
  | art168
  deriving DecidableEq, Repr, Inhabited

/-- Parliamentary vote tally: `yes` affirmative votes out of `total` members of a Chamber. -/
structure ChamberVote where
  yes   : Nat
  total : Nat
  deriving DecidableEq, Repr, Inhabited

namespace ChamberVote

/-- Absolute majority (> 1/2 of the Chamber's members, Art. 167.2 Senado fallback). -/
def absMajority (v : ChamberVote) : Prop :=
  v.total > 0 ∧ v.yes ≤ v.total ∧ 2 * v.yes > v.total

/-- Three-fifths supermajority (≥ 3/5 of the Chamber's members, Art. 167.1). -/
def threeFifths (v : ChamberVote) : Prop :=
  v.total > 0 ∧ v.yes ≤ v.total ∧ 5 * v.yes ≥ 3 * v.total

/-- Two-thirds supermajority (≥ 2/3 of the Chamber's members, Arts. 167.2 and 168.1–2). -/
def twoThirds (v : ChamberVote) : Prop :=
  v.total > 0 ∧ v.yes ≤ v.total ∧ 3 * v.yes ≥ 2 * v.total

/-- One-tenth threshold (≥ 1/10 of a Chamber's members requesting a referendum, Art. 167.3). -/
def oneTenth (v : ChamberVote) : Prop :=
  v.total > 0 ∧ v.yes ≤ v.total ∧ 10 * v.yes ≥ v.total

theorem twoThirds_implies_threeFifths {v : ChamberVote} (h : v.twoThirds) : v.threeFifths := by
  obtain ⟨ht, hle, h23⟩ := h
  exact ⟨ht, hle, by omega⟩

theorem threeFifths_implies_absMajority {v : ChamberVote} (h : v.threeFifths) : v.absMajority := by
  obtain ⟨ht, hle, h35⟩ := h
  exact ⟨ht, hle, by omega⟩

end ChamberVote

/-- Procedural record for an ordinary constitutional reform under Art. 167 CE. -/
structure Art167Record where
  /-- Approval tally in the Congreso de los Diputados (Art. 167.1–2). -/
  congresoVote        : ChamberVote
  /-- Approval tally in the Senado (Art. 167.1–2). -/
  senadoVote          : ChamberVote
  /-- Whether at least 1/10 of the members of either Chamber requested a referendum
      (Art. 167.3). The model takes this as a given `Bool`: the 1/10 head count is not
      connected to `ChamberVote.oneTenth`. -/
  referendumRequested : Bool
  /-- Whether any referendum request was filed within 15 days of Cortes approval (Art. 167.3). -/
  requestWithin15Days : Bool
  /-- Whether a ratifying referendum was held and passed (Art. 167.3). -/
  referendumRatified  : Bool
  deriving DecidableEq, Repr, Inhabited

/-- Procedural validity under Art. 167 CE:
    - Primary track (Art. 167.1): 3/5 of Congreso AND 3/5 of Senado; OR
    - Fallback track (Art. 167.2): absolute majority of Senado AND 2/3 of Congreso. The model
      does not require that the Art. 167.1 joint-commission attempt failed first;
    - Referendum (Art. 167.3): optional, becoming mandatory iff requested by ≥ 1/10 of
      either Chamber within 15 days of approval. -/
def Art167Record.valid (r : Art167Record) : Prop :=
  ((r.congresoVote.threeFifths ∧ r.senadoVote.threeFifths) ∨
   (r.senadoVote.absMajority ∧ r.congresoVote.twoThirds)) ∧
  ((r.referendumRequested = true ∧ r.requestWithin15Days = true) →
    r.referendumRatified = true)

/-- Procedural record for an aggravated constitutional reform under Art. 168 CE. -/
structure Art168Record where
  /-- Initial approval of the principle in the outgoing Congreso (Art. 168.1: 2/3). -/
  initialCongreso    : ChamberVote
  /-- Initial approval of the principle in the outgoing Senado (Art. 168.1: 2/3). -/
  initialSenado      : ChamberVote
  /-- Immediate dissolution of the Cortes Generales (Art. 168.1). -/
  cortesDissolved    : Bool
  /-- Ratification of the decision by the newly elected Chambers (Art. 168.2). -/
  newCortesRatified  : Bool
  /-- Final approval of the new constitutional text in the new Congreso (Art. 168.2: 2/3). -/
  finalCongreso      : ChamberVote
  /-- Final approval of the new constitutional text in the new Senado (Art. 168.2: 2/3). -/
  finalSenado        : ChamberVote
  /-- Mandatory binding referendum for ratification (Art. 168.3). -/
  referendumRatified : Bool
  deriving DecidableEq, Repr, Inhabited

/-- Procedural validity under Art. 168 CE:
    - Art. 168.1: 2/3 Congreso AND 2/3 Senado AND immediate dissolution of Cortes;
    - Art. 168.2: newly elected Chambers ratify decision AND approve new text by 2/3 each;
    - Art. 168.3: mandatory binding referendum ratified. -/
def Art168Record.valid (r : Art168Record) : Prop :=
  r.initialCongreso.twoThirds ∧
  r.initialSenado.twoThirds ∧
  r.cortesDissolved = true ∧
  r.newCortesRatified = true ∧
  r.finalCongreso.twoThirds ∧
  r.finalSenado.twoThirds ∧
  r.referendumRatified = true

/-- Combined procedural witness carrying the chosen procedure and its constitutional record. -/
inductive ProcedureProof where
  | via167 (rec : Art167Record)
  | via168 (rec : Art168Record)
  deriving DecidableEq, Repr

/-- Procedure tag (`art167` or `art168`) of a `ProcedureProof`. -/
def ProcedureProof.procedure : ProcedureProof → Procedure
  | .via167 _ => .art167
  | .via168 _ => .art168

/-- Procedural validity of a `ProcedureProof`. -/
def ProcedureProof.valid : ProcedureProof → Prop
  | .via167 r => r.valid
  | .via168 r => r.valid

/-- Whether a `ProcedureProof` executes Art. 167 without triggering a referendum
    (and, as Art. 167, without dissolving the Cortes Generales). -/
def ProcedureProof.isArt167NoReferendum : ProcedureProof → Prop
  | .via167 r => r.referendumRequested = false ∧ r.referendumRatified = false
  | .via168 _ => False

/-- Revision counters tracking substantive amendments to each constitutional `Part`.
    All counters start at `0` in the original 1978 Constitution. -/
structure PartVersions where
  tituloPreliminar      : Nat := 0
  derechosFundamentales : Nat := 0
  laCorona              : Nat := 0
  tituloX               : Nat := 0
  otherPart             : Nat := 0
  totalRevision         : Nat := 0
  deriving DecidableEq, Repr, Inhabited

namespace PartVersions

/-- Read the revision counter for part `p`. -/
def get (v : PartVersions) : Part → Nat
  | .tituloPreliminar      => v.tituloPreliminar
  | .derechosFundamentales => v.derechosFundamentales
  | .laCorona              => v.laCorona
  | .tituloX               => v.tituloX
  | .otherPart             => v.otherPart
  | .totalRevision         => v.totalRevision

/-- Increment the revision counter for part `p`. -/
def bump (v : PartVersions) : Part → PartVersions
  | .tituloPreliminar      => { v with tituloPreliminar := v.tituloPreliminar + 1 }
  | .derechosFundamentales => { v with derechosFundamentales := v.derechosFundamentales + 1 }
  | .laCorona              => { v with laCorona := v.laCorona + 1 }
  | .tituloX               => { v with tituloX := v.tituloX + 1 }
  | .otherPart             => { v with otherPart := v.otherPart + 1 }
  | .totalRevision         => { v with totalRevision := v.totalRevision + 1 }

theorem get_bump_same (v : PartVersions) (p : Part) :
    (v.bump p).get p = v.get p + 1 := by
  cases p <;> rfl

theorem get_bump_other (v : PartVersions) {p q : Part} (h : p ≠ q) :
    (v.bump p).get q = v.get q := by
  cases p <;> cases q <;> first | exact absurd rfl h | rfl

end PartVersions

/-- State of the Spanish constitutional order with respect to Title X reform rules. -/
structure ConstState where
  /-- Parts whose amendment currently triggers Art. 168 (`reforma agravada`). -/
  protectedParts : List Part
  /-- Whether Art. 168 is interpreted (or amended) to protect Title X itself:
      - `false`: literal reading of Art. 168.1 (Title X is not listed in Art. 168.1);
      - `true`: self-entrenched reading (a doctrinal position, not stated in the text of
        Art. 168.1, that bars *fraude constitucional* via two-step self-amendment). -/
  selfEntrenched : Bool
  /-- Substantive revision counters for each constitutional `Part`. -/
  versions       : PartVersions := {}
  deriving DecidableEq, Repr, Inhabited

namespace ConstState

/-- Whether amending `p` in constitutional state `s` requires Art. 168 (`reforma agravada`).
    Under `selfEntrenched = false`, only parts listed in `s.protectedParts` require Art. 168.
    Under `selfEntrenched = true`, `Part.tituloX` also requires Art. 168. -/
def requiresArt168 (s : ConstState) (p : Part) : Bool :=
  s.protectedParts.contains p || (s.selfEntrenched && p == .tituloX)

/-- Whether `p` has been substantively amended at least once relative to 1978. -/
def partModified (s : ConstState) (p : Part) : Bool :=
  s.versions.get p != 0

/-- Whether any of the four core parts protected by the 1978 Art. 168.1
    (`tituloPreliminar`, `derechosFundamentales`, `laCorona`, or `totalRevision`)
    has been substantively modified. -/
def protectedModified (s : ConstState) : Bool :=
  s.partModified .tituloPreliminar ||
  s.partModified .derechosFundamentales ||
  s.partModified .laCorona ||
  s.partModified .totalRevision

end ConstState

/-- Substantive effect of a constitutional reform step. -/
inductive ReformEffect where
  /-- Amend the substantive provisions of `target` without altering Title X's protection list. -/
  | amendContent (target : Part)
  /-- Amend Title X (Art. 168.1), replacing `protectedParts` and `selfEntrenched`.
      Targets `Part.tituloX`. -/
  | amendTitleX (newProtected : List Part) (newSelfEntrenched : Bool)
  /-- Total revision of the Constitution (Art. 168.1), replacing constitutional text and
      Title X protection rules. Targets `Part.totalRevision`. -/
  | totalRevision (newProtected : List Part) (newSelfEntrenched : Bool)
  deriving DecidableEq, Repr

/-- The constitutional `Part` targeted by a `ReformEffect`. -/
def ReformEffect.target : ReformEffect → Part
  | .amendContent p    => p
  | .amendTitleX _ _   => .tituloX
  | .totalRevision _ _ => .totalRevision

/-- Apply a `ReformEffect` to produce the successor `ConstState`. -/
def ReformEffect.apply (s : ConstState) : ReformEffect → ConstState
  | .amendContent p =>
      { s with versions := s.versions.bump p }
  | .amendTitleX newProt newSelf =>
      { protectedParts := newProt
        selfEntrenched := newSelf
        versions       := s.versions.bump .tituloX }
  | .totalRevision newProt newSelf =>
      { protectedParts := newProt
        selfEntrenched := newSelf
        versions       := s.versions.bump .totalRevision }

/-- A proposed constitutional reform action under Title X CE. -/
structure ReformAction where
  /-- Organ exercising reform initiative (Art. 166 / Art. 87.1–2 CE). -/
  initiative : Initiative
  /-- Substantive constitutional change proposed. -/
  effect     : ReformEffect
  /-- Procedural witness (Art. 167 or Art. 168) for enactment. -/
  proof      : ProcedureProof
  deriving DecidableEq, Repr

/-- Single-step validity predicate for constitutional reform under Arts. 166–169 CE.
    One step is one whole reform procedure, and `env` is the situation when the reform is
    initiated (Art. 169 bars only the *initiation*). A war or Art. 116 state declared while a
    reform is already in progress is not represented.
    1. **Art. 169**: `env = .normal` (no reform may be initiated in wartime or under Art. 116 states);
    2. **Art. 166**: `validInitiative act.initiative = true` (excludes Art. 87.3 popular initiative);
    3. **Art. 167 / 168 gate**: if `s₁.requiresArt168 act.effect.target = true`, then
       `act.proof.procedure = .art168`;
    4. **Procedural validity**: the voting, dissolution, and referendum conditions of
       Art. 167 or Art. 168 are satisfied (`act.proof.valid`);
    5. **State transition**: `s₂ = act.effect.apply s₁`. -/
def ValidStep (env : EmergencyState) (s₁ : ConstState) (act : ReformAction) (s₂ : ConstState) : Prop :=
  env = .normal ∧
  validInitiative act.initiative = true ∧
  (s₁.requiresArt168 act.effect.target = true → act.proof.procedure = .art168) ∧
  act.proof.valid ∧
  s₂ = act.effect.apply s₁

/-- Multi-step constitutional reachability: reflexive-transitive closure of `ValidStep`. -/
inductive Reachable : ConstState → ConstState → Prop where
  | refl (s : ConstState) : Reachable s s
  | step {env : EmergencyState} {s₁ s₂ s₃ : ConstState} {act : ReformAction}
      (hStep : ValidStep env s₁ act s₂)
      (hRest : Reachable s₂ s₃) :
      Reachable s₁ s₃

/-- Multi-step reachability restricted exclusively to the ordinary procedure (`Procedure.art167`),
    never invoking Art. 168 (hence never dissolving the Cortes Generales nor triggering
    Art. 168.3's mandatory referendum). -/
inductive ReachableOnly167 : ConstState → ConstState → Prop where
  | refl (s : ConstState) : ReachableOnly167 s s
  | step {env : EmergencyState} {s₁ s₂ s₃ : ConstState} {act : ReformAction}
      (hStep : ValidStep env s₁ act s₂)
      (h167  : act.proof.procedure = .art167)
      (hRest : ReachableOnly167 s₂ s₃) :
      ReachableOnly167 s₁ s₃

theorem Reachable.trans {s₁ s₂ s₃ : ConstState}
    (h₁ : Reachable s₁ s₂) (h₂ : Reachable s₂ s₃) : Reachable s₁ s₃ := by
  induction h₁ with
  | refl _ => exact h₂
  | step hStep _ ih => exact .step hStep (ih h₂)

theorem ReachableOnly167.trans {s₁ s₂ s₃ : ConstState}
    (h₁ : ReachableOnly167 s₁ s₂) (h₂ : ReachableOnly167 s₂ s₃) : ReachableOnly167 s₁ s₃ := by
  induction h₁ with
  | refl _ => exact h₂
  | step hStep h167 _ ih => exact .step hStep h167 (ih h₂)

theorem ReachableOnly167.toReachable {s₁ s₂ : ConstState}
    (h : ReachableOnly167 s₁ s₂) : Reachable s₁ s₂ := by
  induction h with
  | refl s => exact .refl s
  | step hStep _ _ ih => exact .step hStep ih

end TitleX
