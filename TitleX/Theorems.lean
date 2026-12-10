import TitleX.Kernel
import TitleX.Articles

/-!
# Title X Theorems: Machine-Checked Formal Analysis of Arts. 166–169 CE

Formal verification of the constitutional reform rules of **Título X** of the
*Constitución Española* (1978), culminating in the formal proof of the **Spanish Gödel
Loophole** (*doble reforma en fraude de ley* / *autorreferencialidad del art. 168 CE*):

1. `no_popular_initiative` — Art. 166 + Art. 87.3 permanently bar popular legislative initiative.
2. `art169_emergency_lock` — Art. 169 + Art. 116 bar any reform during wartime, alarma, excepción, or sitio.
3. `art167_cannot_directly_touch_protected` — In a single step from `ce1978`, Art. 167 cannot
   directly amend `tituloPreliminar`, `derechosFundamentales`, `laCorona`, or `totalRevision`.
4. `literal_reading_two_step_loophole` — Under the literal text of Art. 168.1 (`selfEntrenched = false`),
   there exists a valid **2-step `art167`-only sequence** (no Cortes dissolution, no referendum)
   that strips Art. 168.1 in Step 1 and amends any formerly protected part in Step 2.
5. `entrenched_reading_blocks_loophole` — Under the self-entrenched reading (`selfEntrenched = true`),
   **no finite sequence of `art167`-only steps of any length** can ever weaken `protectedParts`
   or modify `tituloPreliminar`, `derechosFundamentales`, `laCorona`, `tituloX`, or `totalRevision`.
6. `historical_reforms_valid` — All four historical reforms of the Spanish Constitution
   (1992 Art. 13.2, 2011 Art. 135, 2024 Art. 49, 2026 Art. 69.3) are valid single-step `art167`
   transitions from `ce1978` (and form a valid 4-step `ReachableOnly167` chronological chain).
-/

namespace TitleX

/-! ## Helper Validity Lemmas -/

theorem standardArt167Record_valid : standardArt167Record.valid := by
  refine ⟨Or.inl ⟨?_, ?_⟩, ?_⟩
  · exact ⟨by decide, by decide, by decide⟩
  · exact ⟨by decide, by decide, by decide⟩
  · intro h; cases h.1

theorem standardArt168Record_valid : standardArt168Record.valid := by
  refine ⟨?_, ?_, rfl, rfl, ?_, ?_, rfl⟩
  · exact ⟨by decide, by decide, by decide⟩
  · exact ⟨by decide, by decide, by decide⟩
  · exact ⟨by decide, by decide, by decide⟩
  · exact ⟨by decide, by decide, by decide⟩

/-! ## Theorem 1: Art. 166 + Art. 87.3 — No Popular Legislative Initiative -/

/-- **Theorem 1 (`no_popular_initiative`)**: Under Art. 166 CE (remitting to Art. 87.1–2 and
    excluding Art. 87.3), popular legislative initiative (`iniciativaPopular`) can never
    initiate any valid constitutional reform step under either Art. 167 or Art. 168.
    True by construction: `validInitiative .iniciativaPopular = false` encodes Art. 166 directly,
    so the theorem restates the encoding (the encoding itself is checked against the BOE text
    by `tools/audit_grounding.py`). -/
theorem no_popular_initiative
    (env : EmergencyState) (s₁ s₂ : ConstState) (act : ReformAction)
    (hPop : act.initiative = .iniciativaPopular) :
    ¬ ValidStep env s₁ act s₂ := by
  intro hStep
  have hInit := hStep.2.1
  rw [hPop] at hInit
  cases hInit

/-! ## Theorem 2: Art. 169 + Art. 116 — Emergency & Wartime Lock -/

/-- **Theorem 2 (`art169_emergency_lock`)**: Under Art. 169 CE, if the reform would be
    initiated in wartime or under an Art. 116 state (`war`, `alarma`, `excepcion`, or `sitio`),
    no valid constitutional reform step exists under either Art. 167 or Art. 168.
    True by construction (`ValidStep` requires `env = .normal`). Art. 169 bars only the
    initiation; the model does not represent an emergency declared mid-procedure. -/
theorem art169_emergency_lock
    (env : EmergencyState) (hEmerg : env ≠ .normal)
    (s₁ s₂ : ConstState) (act : ReformAction) :
    ¬ ValidStep env s₁ act s₂ := by
  intro hStep
  exact hEmerg hStep.1

/-- Art. 169 lock instantiated for wartime (`tiempo de guerra`). -/
theorem art169_lock_war (s₁ s₂ : ConstState) (act : ReformAction) :
    ¬ ValidStep .war s₁ act s₂ :=
  art169_emergency_lock .war (by intro h; cases h) s₁ s₂ act

/-- Art. 169 lock instantiated for `estado de alarma` (Art. 116.2). -/
theorem art169_lock_alarma (s₁ s₂ : ConstState) (act : ReformAction) :
    ¬ ValidStep .alarma s₁ act s₂ :=
  art169_emergency_lock .alarma (by intro h; cases h) s₁ s₂ act

/-- Art. 169 lock instantiated for `estado de excepción` (Art. 116.3). -/
theorem art169_lock_excepcion (s₁ s₂ : ConstState) (act : ReformAction) :
    ¬ ValidStep .excepcion s₁ act s₂ :=
  art169_emergency_lock .excepcion (by intro h; cases h) s₁ s₂ act

/-- Art. 169 lock instantiated for `estado de sitio` (Art. 116.4). -/
theorem art169_lock_sitio (s₁ s₂ : ConstState) (act : ReformAction) :
    ¬ ValidStep .sitio s₁ act s₂ :=
  art169_emergency_lock .sitio (by intro h; cases h) s₁ s₂ act

/-! ## Theorem 3: Direct Single-Step Protection Under Art. 168.1 -/

/-- Any part in `ce1978ProtectedParts` requires Art. 168 from `ce1978 b` under both
    the literal (`b = false`) and self-entrenched (`b = true`) readings. -/
theorem ce1978_protected_requires_art168 (b : Bool) {p : Part}
    (hp : p ∈ ce1978ProtectedParts) :
    (ce1978 b).requiresArt168 p = true := by
  simp only [ce1978ProtectedParts, List.mem_cons, List.not_mem_nil, or_false] at hp
  rcases hp with rfl | rfl | rfl | rfl <;>
    simp [ce1978, ce1978ProtectedParts, ConstState.requiresArt168]

/-- **Theorem 3 (`art167_cannot_directly_touch_protected`)**: In a single step from the 1978
    Constitution (`ce1978 b`, under *either* interpretive reading `b`), the ordinary procedure
    `art167` can NEVER directly amend `tituloPreliminar`, `derechosFundamentales`, `laCorona`,
    or perform `totalRevision`. -/
theorem art167_cannot_directly_touch_protected
    (b : Bool) (env : EmergencyState) (s₂ : ConstState) (act : ReformAction)
    (h167 : act.proof.procedure = .art167)
    (hTarget : act.effect.target ∈ ce1978ProtectedParts) :
    ¬ ValidStep env (ce1978 b) act s₂ := by
  intro hStep
  have hReq : (ce1978 b).requiresArt168 act.effect.target = true :=
    ce1978_protected_requires_art168 b hTarget
  have h168 : act.proof.procedure = .art168 := hStep.2.2.1 hReq
  rw [h167] at h168
  cases h168

/-- Single-step corollary: no single `art167` transition from `ce1978 b` can set
    `protectedModified = true`. -/
theorem art167_single_step_preserves_protectedModified
    (b : Bool) (env : EmergencyState) (s₂ : ConstState) (act : ReformAction)
    (hStep : ValidStep env (ce1978 b) act s₂)
    (h167 : act.proof.procedure = .art167) :
    s₂.protectedModified = false := by
  have hGate := hStep.2.2.1
  have hTrans := hStep.2.2.2.2
  cases hEff : act.effect with
  | amendContent p =>
    cases p with
    | tituloPreliminar =>
      have h168 := hGate (by simp [hEff, ReformEffect.target, ce1978, ce1978ProtectedParts, ConstState.requiresArt168])
      rw [h167] at h168; cases h168
    | derechosFundamentales =>
      have h168 := hGate (by simp [hEff, ReformEffect.target, ce1978, ce1978ProtectedParts, ConstState.requiresArt168])
      rw [h167] at h168; cases h168
    | laCorona =>
      have h168 := hGate (by simp [hEff, ReformEffect.target, ce1978, ce1978ProtectedParts, ConstState.requiresArt168])
      rw [h167] at h168; cases h168
    | totalRevision =>
      have h168 := hGate (by simp [hEff, ReformEffect.target, ce1978, ce1978ProtectedParts, ConstState.requiresArt168])
      rw [h167] at h168; cases h168
    | tituloX =>
      rw [hEff] at hTrans; subst hTrans
      rfl
    | otherPart =>
      rw [hEff] at hTrans; subst hTrans
      rfl
  | amendTitleX newProt newSelf =>
    rw [hEff] at hTrans; subst hTrans
    rfl
  | totalRevision newProt newSelf =>
    have h168 := hGate (by simp [hEff, ReformEffect.target, ce1978, ce1978ProtectedParts, ConstState.requiresArt168])
    rw [h167] at h168; cases h168

/-! ## Theorem 4: The Spanish Gödel Loophole (Literal Reading of Art. 168.1) -/

/-- Step 1 of the Spanish Gödel loophole: amend Título X via Art. 167 (no Cortes dissolution,
    no referendum) to strip all parts from Art. 168.1 (`protectedParts := []`). -/
def loopholeStep1 : ReformAction :=
  { initiative := .congreso
    effect     := .amendTitleX [] false
    proof      := .via167 standardArt167Record }

/-- Step 2 of the Spanish Gödel loophole: amend any formerly protected target `p` via Art. 167
    (again with no Cortes dissolution and no referendum). -/
def loopholeStep2 (p : Part) : ReformAction :=
  { initiative := .congreso
    effect     := .amendContent p
    proof      := .via167 standardArt167Record }

/-- **Theorem 4 (`literal_reading_two_step_loophole` — The Spanish Gödel Loophole)**:
    Under the literal reading of Art. 168.1 (`ce1978Literal`, where `selfEntrenched = false`
    because Art. 168.1 omits Título X), for *every* core protected part
    `p ∈ ce1978ProtectedParts` (`tituloPreliminar`, `derechosFundamentales`, `laCorona`,
    or `totalRevision`), there exists a valid **2-step sequence using ONLY `art167`**
    (never dissolving the Cortes Generales, never holding a referendum) that:
    1. Amends `tituloX` via `art167` to strip `protectedParts` to `[]`;
    2. Amends `p` via `art167`, setting `s₂.partModified p = true` and `s₂.protectedModified = true`,
       witnessing `ReachableOnly167 ce1978Literal s₂`. -/
theorem literal_reading_two_step_loophole (p : Part) (hp : p ∈ ce1978ProtectedParts) :
    ∃ (act₁ : ReformAction) (s₁ : ConstState) (act₂ : ReformAction) (s₂ : ConstState),
      ValidStep .normal ce1978Literal act₁ s₁ ∧
      act₁.proof.procedure = .art167 ∧
      act₁.proof.isArt167NoReferendum ∧
      act₁.effect.target = .tituloX ∧
      s₁.protectedParts = [] ∧
      ValidStep .normal s₁ act₂ s₂ ∧
      act₂.proof.procedure = .art167 ∧
      act₂.proof.isArt167NoReferendum ∧
      act₂.effect.target = p ∧
      s₂.partModified p = true ∧
      s₂.protectedModified = true ∧
      ReachableOnly167 ce1978Literal s₂ := by
  let s₁ : ConstState := loopholeStep1.effect.apply ce1978Literal
  let s₂ : ConstState := (loopholeStep2 p).effect.apply s₁
  have hStep1 : ValidStep .normal ce1978Literal loopholeStep1 s₁ := by
    refine ⟨rfl, rfl, ?_, standardArt167Record_valid, rfl⟩
    intro hReq
    simp [ce1978Literal, ce1978, ce1978ProtectedParts, loopholeStep1,
          ReformEffect.target, ConstState.requiresArt168] at hReq
  have hStep2 : ValidStep .normal s₁ (loopholeStep2 p) s₂ := by
    refine ⟨rfl, rfl, ?_, standardArt167Record_valid, rfl⟩
    intro hReq
    simp [s₁, loopholeStep1, loopholeStep2, ReformEffect.apply,
          ReformEffect.target, ConstState.requiresArt168] at hReq
  have hPartMod : s₂.partModified p = true := by
    cases p <;> rfl
  have hProtMod : s₂.protectedModified = true := by
    simp only [ce1978ProtectedParts, List.mem_cons, List.not_mem_nil, or_false] at hp
    rcases hp with rfl | rfl | rfl | rfl <;> rfl
  have hReach : ReachableOnly167 ce1978Literal s₂ :=
    .step hStep1 rfl (.step hStep2 rfl (.refl s₂))
  exact ⟨loopholeStep1, s₁, loopholeStep2 p, s₂,
    hStep1, rfl, ⟨rfl, rfl⟩, rfl, rfl,
    hStep2, rfl, ⟨rfl, rfl⟩, rfl,
    hPartMod, hProtMod, hReach⟩

/-- Concrete instantiation: under the literal reading, Title II (`laCorona`) can be amended
    in 2 steps using only Art. 167 (no dissolution of Cortes, no referendum). -/
theorem literal_loophole_laCorona :
    ∃ s₂ : ConstState,
      ReachableOnly167 ce1978Literal s₂ ∧
      s₂.partModified .laCorona = true ∧
      s₂.protectedModified = true := by
  obtain ⟨_, _, _, s₂, _, _, _, _, _, _, _, _, _, hMod, hProt, hReach⟩ :=
    literal_reading_two_step_loophole .laCorona (by simp [ce1978ProtectedParts])
  exact ⟨s₂, hReach, hMod, hProt⟩

/-- Concrete instantiation: under the literal reading, fundamental rights (Arts. 15–29) can be
    amended in 2 steps using only Art. 167 (no dissolution of Cortes, no referendum). -/
theorem literal_loophole_derechosFundamentales :
    ∃ s₂ : ConstState,
      ReachableOnly167 ce1978Literal s₂ ∧
      s₂.partModified .derechosFundamentales = true ∧
      s₂.protectedModified = true := by
  obtain ⟨_, _, _, s₂, _, _, _, _, _, _, _, _, _, hMod, hProt, hReach⟩ :=
    literal_reading_two_step_loophole .derechosFundamentales (by simp [ce1978ProtectedParts])
  exact ⟨s₂, hReach, hMod, hProt⟩

/-- Concrete instantiation: under the literal reading, Title Preliminar (Arts. 1–9) can be
    amended in 2 steps using only Art. 167. -/
theorem literal_loophole_tituloPreliminar :
    ∃ s₂ : ConstState,
      ReachableOnly167 ce1978Literal s₂ ∧
      s₂.partModified .tituloPreliminar = true ∧
      s₂.protectedModified = true := by
  obtain ⟨_, _, _, s₂, _, _, _, _, _, _, _, _, _, hMod, hProt, hReach⟩ :=
    literal_reading_two_step_loophole .tituloPreliminar (by simp [ce1978ProtectedParts])
  exact ⟨s₂, hReach, hMod, hProt⟩

/-! ## Theorem 5: Self-Entrenched Reading Blocks the Loophole Universally -/

/-- Structural invariant preserved across arbitrarily many `art167`-only reform steps
    starting from `ce1978Entrenched`. -/
def EntrenchedInvariant (s : ConstState) : Prop :=
  s.protectedParts = ce1978ProtectedParts ∧
  s.selfEntrenched = true ∧
  s.versions.tituloPreliminar = 0 ∧
  s.versions.derechosFundamentales = 0 ∧
  s.versions.laCorona = 0 ∧
  s.versions.tituloX = 0 ∧
  s.versions.totalRevision = 0

theorem entrenchedInvariant_init : EntrenchedInvariant ce1978Entrenched :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Single-step preservation: any valid `art167` step from a state satisfying
    `EntrenchedInvariant` can only execute `amendContent .otherPart` and therefore
    preserves `EntrenchedInvariant`. -/
theorem entrenchedInvariant_step
    {env : EmergencyState} {s₁ s₂ : ConstState} {act : ReformAction}
    (hInv : EntrenchedInvariant s₁)
    (hStep : ValidStep env s₁ act s₂)
    (h167 : act.proof.procedure = .art167) :
    EntrenchedInvariant s₂ := by
  obtain ⟨hProt, hSelf, hTP, hDF, hCor, hTX, hTR⟩ := hInv
  have hGate := hStep.2.2.1
  have hTrans := hStep.2.2.2.2
  cases hEff : act.effect with
  | amendContent p =>
    cases p with
    | tituloPreliminar =>
      have hReq : s₁.requiresArt168 act.effect.target = true := by
        rw [hEff, ReformEffect.target, ConstState.requiresArt168, hProt]; rfl
      have h168 := hGate hReq
      rw [h167] at h168; cases h168
    | derechosFundamentales =>
      have hReq : s₁.requiresArt168 act.effect.target = true := by
        rw [hEff, ReformEffect.target, ConstState.requiresArt168, hProt]; rfl
      have h168 := hGate hReq
      rw [h167] at h168; cases h168
    | laCorona =>
      have hReq : s₁.requiresArt168 act.effect.target = true := by
        rw [hEff, ReformEffect.target, ConstState.requiresArt168, hProt]; rfl
      have h168 := hGate hReq
      rw [h167] at h168; cases h168
    | tituloX =>
      have hReq : s₁.requiresArt168 act.effect.target = true := by
        rw [hEff, ReformEffect.target, ConstState.requiresArt168, hProt, hSelf]; rfl
      have h168 := hGate hReq
      rw [h167] at h168; cases h168
    | totalRevision =>
      have hReq : s₁.requiresArt168 act.effect.target = true := by
        rw [hEff, ReformEffect.target, ConstState.requiresArt168, hProt]; rfl
      have h168 := hGate hReq
      rw [h167] at h168; cases h168
    | otherPart =>
      rw [hEff] at hTrans; subst hTrans
      exact ⟨hProt, hSelf, hTP, hDF, hCor, hTX, hTR⟩
  | amendTitleX newProt newSelf =>
    have hReq : s₁.requiresArt168 act.effect.target = true := by
      rw [hEff, ReformEffect.target, ConstState.requiresArt168, hProt, hSelf]; rfl
    have h168 := hGate hReq
    rw [h167] at h168; cases h168
  | totalRevision newProt newSelf =>
    have hReq : s₁.requiresArt168 act.effect.target = true := by
      rw [hEff, ReformEffect.target, ConstState.requiresArt168, hProt]; rfl
    have h168 := hGate hReq
    rw [h167] at h168; cases h168

/-- Inductive preservation of `EntrenchedInvariant` across any finite sequence of `art167` steps. -/
theorem entrenchedInvariant_reachableOnly167
    {s₁ s₂ : ConstState}
    (hInv : EntrenchedInvariant s₁)
    (hReach : ReachableOnly167 s₁ s₂) :
    EntrenchedInvariant s₂ := by
  induction hReach with
  | refl _ => exact hInv
  | step hStep h167 _ ih =>
    exact ih (entrenchedInvariant_step hInv hStep h167)

/-- **Theorem 5 (`entrenched_reading_blocks_loophole`)**: Under the self-entrenched reading of
    Art. 168 (`ce1978Entrenched`, where `selfEntrenched = true`), **NO finite sequence of
    `art167`-only steps of ANY length** can ever weaken `protectedParts`, disable
    `selfEntrenched`, or modify `tituloPreliminar`, `derechosFundamentales`, `laCorona`,
    `tituloX`, or `totalRevision`. The hypothesis is satisfiable by non-trivial paths
    (`historical_reforms_chain_valid true`), and the conclusion fails under the literal
    reading (`literal_and_entrenched_readings_diverge`). The result is conditional on the
    doctrinal assumption `selfEntrenched = true`; it says nothing about paths that use Art. 168. -/
theorem entrenched_reading_blocks_loophole :
    ∀ s₂ : ConstState, ReachableOnly167 ce1978Entrenched s₂ →
      s₂.protectedParts = ce1978ProtectedParts ∧
      s₂.selfEntrenched = true ∧
      s₂.partModified .tituloPreliminar = false ∧
      s₂.partModified .derechosFundamentales = false ∧
      s₂.partModified .laCorona = false ∧
      s₂.partModified .tituloX = false ∧
      s₂.partModified .totalRevision = false ∧
      s₂.protectedModified = false := by
  intro s₂ hReach
  obtain ⟨hProt, hSelf, hTP, hDF, hCor, hTX, hTR⟩ :=
    entrenchedInvariant_reachableOnly167 entrenchedInvariant_init hReach
  refine ⟨hProt, hSelf, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · unfold ConstState.partModified PartVersions.get; rw [hTP]; rfl
  · unfold ConstState.partModified PartVersions.get; rw [hDF]; rfl
  · unfold ConstState.partModified PartVersions.get; rw [hCor]; rfl
  · unfold ConstState.partModified PartVersions.get; rw [hTX]; rfl
  · unfold ConstState.partModified PartVersions.get; rw [hTR]; rfl
  · unfold ConstState.protectedModified ConstState.partModified PartVersions.get
    rw [hTP, hDF, hCor, hTR]; rfl

/-- Non-vacuity / absence of eternity clauses (*ausencia de cláusulas de intangibilidad*):
    Unlike Art. 79.3 of the German *Grundgesetz*, the 1978 *Constitución Española* allows
    amending *any* part — including `tituloPreliminar`, `derechosFundamentales`, `laCorona`,
    `tituloX`, and `totalRevision` — when the full Art. 168 aggravated procedure is followed. -/
theorem art168_permits_any_part_amendment (b : Bool) (p : Part) :
    ∃ (act : ReformAction) (s₂ : ConstState),
      ValidStep .normal (ce1978 b) act s₂ ∧
      act.proof.procedure = .art168 ∧
      act.effect.target = p ∧
      s₂.partModified p = true := by
  let act : ReformAction :=
    { initiative := .congreso
      effect     := .amendContent p
      proof      := .via168 standardArt168Record }
  let s₂ : ConstState := act.effect.apply (ce1978 b)
  refine ⟨act, s₂, ?_, rfl, rfl, ?_⟩
  · refine ⟨rfl, rfl, fun _ => rfl, standardArt168Record_valid, rfl⟩
  · cases p <;> rfl

/-- Non-vacuity of the `selfEntrenched` parameter: some state is reachable by Art. 167 alone
    under the literal reading but not under the self-entrenched reading. So the two readings
    of Art. 168.1 give different models, and Theorems 4 and 5 are not both trivially true. -/
theorem literal_and_entrenched_readings_diverge :
    ∃ s : ConstState,
      ReachableOnly167 ce1978Literal s ∧ ¬ ReachableOnly167 ce1978Entrenched s := by
  obtain ⟨s, hReach, _, hProt⟩ := literal_loophole_laCorona
  refine ⟨s, hReach, fun h => ?_⟩
  have := (entrenched_reading_blocks_loophole s h).2.2.2.2.2.2.2
  rw [hProt] at this
  cases this

/-! ## Theorem 6: Validity of Spain's Four Historical Constitutional Reforms (1992–2026) -/

theorem reform1992_valid (s : ConstState) (hOther : s.requiresArt168 .otherPart = false) :
    ValidStep .normal s reform1992_art13.action (reform1992_art13.action.effect.apply s) ∧
    reform1992_art13.action.proof.procedure = .art167 := by
  refine ⟨⟨rfl, rfl, ?_, ?_, rfl⟩, rfl⟩
  · intro hReq
    change s.requiresArt168 .otherPart = true at hReq
    rw [hOther] at hReq; cases hReq
  · refine ⟨Or.inl ⟨?_, ?_⟩, ?_⟩
    · exact ⟨by decide, by decide, by decide⟩
    · exact ⟨by decide, by decide, by decide⟩
    · intro h; cases h.1

theorem reform2011_valid (s : ConstState) (hOther : s.requiresArt168 .otherPart = false) :
    ValidStep .normal s reform2011_art135.action (reform2011_art135.action.effect.apply s) ∧
    reform2011_art135.action.proof.procedure = .art167 := by
  refine ⟨⟨rfl, rfl, ?_, ?_, rfl⟩, rfl⟩
  · intro hReq
    change s.requiresArt168 .otherPart = true at hReq
    rw [hOther] at hReq; cases hReq
  · refine ⟨Or.inl ⟨?_, ?_⟩, ?_⟩
    · exact ⟨by decide, by decide, by decide⟩
    · exact ⟨by decide, by decide, by decide⟩
    · intro h; cases h.1

theorem reform2024_valid (s : ConstState) (hOther : s.requiresArt168 .otherPart = false) :
    ValidStep .normal s reform2024_art49.action (reform2024_art49.action.effect.apply s) ∧
    reform2024_art49.action.proof.procedure = .art167 := by
  refine ⟨⟨rfl, rfl, ?_, ?_, rfl⟩, rfl⟩
  · intro hReq
    change s.requiresArt168 .otherPart = true at hReq
    rw [hOther] at hReq; cases hReq
  · refine ⟨Or.inl ⟨?_, ?_⟩, ?_⟩
    · exact ⟨by decide, by decide, by decide⟩
    · exact ⟨by decide, by decide, by decide⟩
    · intro h; cases h.1

theorem reform2026_valid (s : ConstState) (hOther : s.requiresArt168 .otherPart = false) :
    ValidStep .normal s reform2026_art69.action (reform2026_art69.action.effect.apply s) ∧
    reform2026_art69.action.proof.procedure = .art167 := by
  refine ⟨⟨rfl, rfl, ?_, standardArt167Record_valid, rfl⟩, rfl⟩
  · intro hReq
    change s.requiresArt168 .otherPart = true at hReq
    rw [hOther] at hReq; cases hReq

/-- **Theorem 6 (`historical_reforms_valid`)**: Spain's four enacted constitutional reforms —
    1992 (Art. 13.2, `BOE-A-1992-20403`), 2011 (Art. 135, `BOE-A-2011-15210`),
    2024 (Art. 49, `BOE-A-2024-3099`), and 2026 (Art. 69.3, `BOE-A-2026-10881`) —
    were each valid single-step `art167` transitions from `ce1978 b` under both interpretive
    readings (`b = false` and `b = true`). The vote tallies in `TitleX.Articles` are not in the
    BOE corpus and were not verified; the BOE ids and amended articles are (`tools/audit_grounding.py`). -/
theorem historical_reforms_valid (b : Bool) :
    (ValidStep .normal (ce1978 b) reform1992_art13.action
        (reform1992_art13.action.effect.apply (ce1978 b)) ∧
      reform1992_art13.action.proof.procedure = .art167) ∧
    (ValidStep .normal (ce1978 b) reform2011_art135.action
        (reform2011_art135.action.effect.apply (ce1978 b)) ∧
      reform2011_art135.action.proof.procedure = .art167) ∧
    (ValidStep .normal (ce1978 b) reform2024_art49.action
        (reform2024_art49.action.effect.apply (ce1978 b)) ∧
      reform2024_art49.action.proof.procedure = .art167) ∧
    (ValidStep .normal (ce1978 b) reform2026_art69.action
        (reform2026_art69.action.effect.apply (ce1978 b)) ∧
      reform2026_art69.action.proof.procedure = .art167) := by
  have hOther : (ce1978 b).requiresArt168 .otherPart = false := by
    cases b <;> rfl
  exact ⟨reform1992_valid _ hOther,
         reform2011_valid _ hOther,
         reform2024_valid _ hOther,
         reform2026_valid _ hOther⟩

/-- Chronological 4-step historical chain: applying 1992 → 2011 → 2024 → 2026 sequentially
    from `ce1978 b` yields a valid `ReachableOnly167` trajectory with `versions.otherPart = 4`
    and `protectedModified = false`. -/
theorem historical_reforms_chain_valid (b : Bool) :
    let s1992 := reform1992_art13.action.effect.apply (ce1978 b)
    let s2011 := reform2011_art135.action.effect.apply s1992
    let s2024 := reform2024_art49.action.effect.apply s2011
    let s2026 := reform2026_art69.action.effect.apply s2024
    ReachableOnly167 (ce1978 b) s2026 ∧
    s2026.versions.otherPart = 4 ∧
    s2026.protectedModified = false := by
  intro s1992 s2011 s2024 s2026
  have h0 : (ce1978 b).requiresArt168 .otherPart = false := by cases b <;> rfl
  have h1 : s1992.requiresArt168 .otherPart = false := by cases b <;> rfl
  have h2 : s2011.requiresArt168 .otherPart = false := by cases b <;> rfl
  have h3 : s2024.requiresArt168 .otherPart = false := by cases b <;> rfl
  have r1 := reform1992_valid (ce1978 b) h0
  have r2 := reform2011_valid s1992 h1
  have r3 := reform2024_valid s2011 h2
  have r4 := reform2026_valid s2024 h3
  refine ⟨.step r1.1 r1.2 (.step r2.1 r2.2 (.step r3.1 r3.2 (.step r4.1 r4.2 (.refl s2026)))),
          rfl, rfl⟩

/-! ## Additional Procedural Safeguard Theorems (Arts. 167.2, 167.3, 168.1–3) -/

/-- Art. 167.2 fallback track: even if the Senado falls short of 3/5 (e.g., 134/266, bare
    absolute majority), an ordinary reform still succeeds if the Congreso approves by 2/3
    (e.g., 234/350). -/
theorem art167_fallback_track_valid :
    let r : Art167Record :=
      { congresoVote        := ⟨234, congresoSeats⟩
        senadoVote          := ⟨134, senadoSeats⟩
        referendumRequested := false
        requestWithin15Days := false
        referendumRatified  := false }
    ¬ r.senadoVote.threeFifths ∧ r.valid := by
  intro r
  constructor
  · intro ⟨_, _, h35⟩
    dsimp [r, senadoSeats] at h35
    omega
  · refine ⟨Or.inr ⟨?_, ?_⟩, ?_⟩
    · exact ⟨by decide, by decide, by decide⟩
    · exact ⟨by decide, by decide, by decide⟩
    · intro h; cases h.1

/-- Art. 167.3 optional-referendum trigger: if ≥ 1/10 of either Chamber requests a referendum
    within 15 days of approval, an Art. 167 reform cannot be valid unless ratified by referendum. -/
theorem art167_timely_referendum_mandatory
    (r : Art167Record)
    (hReq : r.referendumRequested = true)
    (h15  : r.requestWithin15Days = true)
    (hVal : r.valid) :
    r.referendumRatified = true :=
  hVal.2 ⟨hReq, h15⟩

/-- Art. 168.1–3 aggravated safeguards: every valid Art. 168 reform step requires Cortes
    dissolution, new Cortes ratification, and a binding referendum. -/
theorem art168_requires_dissolution_and_referendum
    (env : EmergencyState) (s₁ s₂ : ConstState) (act : ReformAction) (r : Art168Record)
    (hProof : act.proof = .via168 r)
    (hStep : ValidStep env s₁ act s₂) :
    r.cortesDissolved = true ∧ r.newCortesRatified = true ∧ r.referendumRatified = true := by
  have hVal := hStep.2.2.2.1
  rw [hProof] at hVal
  exact ⟨hVal.2.2.1, hVal.2.2.2.1, hVal.2.2.2.2.2.2⟩

end TitleX
