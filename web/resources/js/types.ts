export interface Fault {
    id: string;
    kind: string;
    family: string;
    proved: boolean;
    site_boe: string;
    site_code: string;
    site_key: string;
    site_path: string;
    site_idx: number | null;
    words: string;
    evidence: Record<string, unknown>;
    note: string;
    introduced_by: string;
}

export interface Summary {
    laws_modelled: number;
    laws_in_scope: number;
    provisions_total: number;
    provisions_in_force: number;
    subdivisions_total: number;
    valid_refs_proved: number;
    faults_total: number;
    faults_proved_in_lean: number;
    faults_recorded: number;
    by_family: Record<string, number>;
    by_kind: Record<string, number>;
    by_law: Record<string, number>;
    snapshot?: BoeSnapshot | null;
}

export interface BoeSnapshot {
    oldest_boe_update: string;
    newest_boe_update: string;
}

export interface SharedProps {
    name: string;
    boeSnapshot: BoeSnapshot | null;
    [key: string]: unknown;
}

export interface CorpusLaw {
    code: string;
    boe_id: string;
    name: string;
    category: string;
    in_scope: boolean;
    url_eli: string;
    provisions: number;
    provisions_in_force: number;
    subdivisions: number;
    refs_proved: number;
    faults: number;
    boe_last_update?: string;
}

export interface CalculatorMeta {
    slug: string;
    name: string;
    lawCode: string;
    lawRef: string;
    boeId: string;
    status: string;
    description: string;
    href: string;
    highlights: string[];
}

export interface IrpfInput {
    salary: number;
    ss: number;
    other: number;
    savings: number;
    children: number;
    under3: number;
    age: number;
    payers: number;
    secondPayer: number;
}

export interface IrpfResult {
    grossWorkCents: number;
    otherGeneralCents: number;
    savingsCents: number;
    socialSecurityCents: number;
    art19ExpensesCents: number;
    art20ReductionCents: number;
    baseGeneralCents: number;
    baseSavingsCents: number;
    minimoTotalCents: number;
    minimoGeneralCents: number;
    minimoSavingsCents: number;
    stateGeneralTaxCents: number;
    regionalGeneralTaxCents: number;
    stateSavingsTaxCents: number;
    regionalSavingsTaxCents: number;
    totalTaxCents: number;
    netIncomeCents: number;
    effectiveRateGrossBps: number;
    effectiveRateBasesBps: number;
    marginalRateBps: number;
    mustFile: boolean;
    inArt20Taper: boolean;
}

export interface CurvePoint {
    grossEuros: number;
    totalTaxCents: number;
    effectiveRateBps: number;
    marginalRateBps: number;
}

export interface IrpfPreset {
    id: string;
    label: string;
    subtitle: string;
    input: IrpfInput;
}

export interface TheoremInfo {
    name: string;
    module: string;
    axioms: string;
    summary: string;
}

export interface FaultFilters {
    q: string;
    family: string;
    kind: string;
    law: string;
    proved: string;
}

export interface ConstitutionalReform {
    year: number;
    article: string;
    boeId: string;
    summary: string;
    procedure: string;
}

export interface ProtectedPart {
    id: string;
    title: string;
    articles: string;
    protectedBy168: boolean;
}

export interface BillLintFault {
    kind: string;
    site: string;
    target: string;
    message: string;
    fix: string;
}
