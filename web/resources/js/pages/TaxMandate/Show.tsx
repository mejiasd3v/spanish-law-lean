import { Head, Link } from '@inertiajs/react';
import { type ReactNode, useState } from 'react';
import Layout from '../../components/Layout';
import { boeActUrl } from '../../lib/format';
import type { TheoremInfo } from '../../types';

interface NormativeTier {
    tier: number;
    title: string;
    statute: string;
    boeId: string;
    anchor: string;
    locCount: number;
    provisions: string;
    role: string;
    quote: string;
}

interface ProfileScenario {
    id: string;
    group: string;
    label: string;
    subtitle: string;
    territory: string;
    spanishNational: boolean;
    daysInSpain: number;
    grossSalaryEuros: number;
    consumptionEuros: number;
    vatRateLabel: string;
    irpfCents: number;
    irpfFormatted: string;
    ivaCents: number;
    ivaFormatted: string;
    isContribuyente: boolean;
    mustFile: boolean;
    mustWithhold: boolean;
    hasIrpfDirect: boolean;
    hasIrpfFiling: boolean;
    hasIva: boolean;
    hasBindingMandate: boolean;
    enforcementLabel: string;
    theoremName: string;
    verdict: string;
    explanation: string;
}

interface Stats {
    locsInForce: number;
    refsSound: number;
    statutes: number;
    theoremsCount: number;
}

interface TaxMandateProps {
    tiers: NormativeTier[];
    scenarios: ProfileScenario[];
    theorems: TheoremInfo[];
    stats: Stats;
}

const DEFENSE_CLAIMS = [
    {
        id: 'ignorance',
        label: 'Alegar ignorancia de la ley',
        ref: 'Art. 6.1 CC',
        reason: '«La ignorancia de las leyes no excusa de su cumplimiento.»',
    },
    {
        id: 'optOut',
        label: 'Renuncia unilateral / «ciudadano soberano»',
        ref: 'Art. 9.1 CE · Art. 6.2 CC · Art. 18 LGT',
        reason: 'La sujeción al ordenamiento y la indisponibilidad del crédito tributario impiden la exclusión unilateral.',
    },
    {
        id: 'privateContract',
        label: 'Pacto privado excluyendo impuestos',
        ref: 'Art. 17.5 LGT · Art. 88.Uno LIVA',
        reason: 'Los convenios entre particulares no alteran la obligación tributaria ni impiden la repercusión del IVA.',
    },
] as const;

function BoeLink({ href, className, children }: { href: string; className?: string; children: ReactNode }) {
    return (
        <a href={href} target="_blank" rel="noopener noreferrer" className={className}>
            {children}
            <span aria-hidden="true" className="ml-0.5 inline-block">
                ↗
            </span>
            <span className="sr-only"> (abre en una pestaña nueva)</span>
        </a>
    );
}

export default function TaxMandateShow({ tiers, scenarios, theorems, stats }: TaxMandateProps) {
    const [selectedId, setSelectedId] = useState<string>(scenarios[0]?.id ?? 'typical_median');
    const [activeClaims, setActiveClaims] = useState<string[]>([]);
    const [withoutFormalLaw, setWithoutFormalLaw] = useState(false);

    const scenario = scenarios.find((s) => s.id === selectedId) ?? scenarios[0];

    const toggleClaim = (id: string) => {
        setActiveClaims((prev) => (prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id]));
    };

    const effectiveMandate = !withoutFormalLaw && scenario.hasBindingMandate;

    return (
        <Layout>
            <Head title="Deber Tributario en Lean 4 · Derecho Español en Lean 4" />

            {/* Editorial Header */}
            <header className="border-b border-[#E5E2DC] pb-8">
                <div className="flex flex-wrap items-center gap-2">
                    <span className="rounded-full border border-[#FECACA] bg-[#FEF2F2] px-3 py-0.5 font-mono text-xs font-semibold tracking-wider text-[#991B1B] uppercase">
                        Mandato Fiscal · TaxMandate
                    </span>
                    <span className="rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-3 py-0.5 font-mono text-xs font-medium text-[#166534]">
                        {stats.locsInForce} preceptos .inForce · {stats.refsSound} remisiones probadas
                    </span>
                    <BoeLink
                        href={boeActUrl('BOE-A-1978-31229', 'a31')}
                        className="font-mono text-xs text-[#57534E] underline decoration-[#C8C2B8] underline-offset-4 hover:text-[#991B1B]"
                    >
                        Art. 31 CE (BOE-A-1978-31229)
                    </BoeLink>
                </div>

                <h1 className="mt-3 font-serif text-4xl tracking-tight text-[#18181B] sm:text-5xl">
                    ¿Existe un mandato legal que obligue al español típico a pagar impuestos?
                </h1>
                <p className="mt-3 max-w-3xl text-base leading-relaxed text-[#57534E]">
                    <strong className="font-semibold text-[#18181B]">Veredicto probado en Lean 4: SÍ</strong> — mediante
                    una cadena normativa ininterrumpida de {stats.locsInForce} preceptos vigentes en {stats.statutes}{' '}
                    leyes del BOE (CE → CC → LGT → LIRPF/RIRPF y LIVA → apremio, sanciones y delito fiscal), pero con{' '}
                    <strong className="font-semibold text-[#18181B]">límites jurídicos nítidos</strong> que refutan
                    tanto la tesis «ciudadano soberano» como los mitos sobre ciudadanía, SMI y umbral de 22.000 €.
                </p>

                <dl className="mt-6 grid grid-cols-2 divide-y divide-[#E5E2DC] overflow-hidden rounded-xl border border-[#E5E2DC] bg-white shadow-[0_1px_2px_rgba(24,24,27,0.04)] sm:grid-cols-4 sm:divide-x sm:divide-y-0">
                    <div className="p-4">
                        <dt className="text-xs font-medium text-[#57534E]">Preceptos BOE</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#166534] tabular-nums">
                            {stats.locsInForce}
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#57534E]">Verificados .inForce en núcleo</dd>
                    </div>
                    <div className="p-4">
                        <dt className="text-xs font-medium text-[#57534E]">Remisiones</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#18181B] tabular-nums">
                            {stats.refsSound}
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#57534E]">Ref.all_sound en {stats.statutes} leyes</dd>
                    </div>
                    <div className="p-4">
                        <dt className="text-xs font-medium text-[#57534E]">Español mediano</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#991B1B] tabular-nums">
                            3.085,56 €
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#57534E]">IRPF + 2.100,00 € IVA</dd>
                    </div>
                    <div className="p-4">
                        <dt className="text-xs font-medium text-[#57534E]">Fronteras probadas</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#18181B] tabular-nums">
                            {scenarios.length}
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#57534E]">Casos positivos y disproofs</dd>
                    </div>
                </dl>
            </header>

            {/* Interactive Scenario Explorer */}
            <section aria-labelledby="sec-supuestos" className="mt-10">
                <div className="flex flex-wrap items-end justify-between gap-4">
                    <div>
                        <p className="font-mono text-xs font-semibold tracking-wider text-[#991B1B] uppercase">
                            Explorador interactivo de supuestos probados
                        </p>
                        <h2 id="sec-supuestos" className="mt-1 font-serif text-3xl text-[#18181B]">
                            Pruebas de existencia, mitos fiscales y contraejemplos
                        </h2>
                    </div>
                    <Link
                        href="/calculadoras/irpf"
                        className="text-sm font-medium text-[#991B1B] hover:text-[#7F1D1D] hover:underline"
                    >
                        Abrir calculadora IRPF al céntimo →
                    </Link>
                </div>

                <div
                    className="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-3"
                    role="group"
                    aria-label="Perfiles fiscales"
                >
                    {scenarios.map((item) => {
                        const active = item.id === scenario.id;
                        return (
                            <button
                                key={item.id}
                                type="button"
                                aria-pressed={active}
                                onClick={() => setSelectedId(item.id)}
                                className={`rounded-lg border p-4 text-left transition active:scale-[0.99] ${
                                    active
                                        ? item.hasBindingMandate
                                            ? 'border-[#991B1B] bg-[#FEF2F2] ring-1 ring-[#991B1B]'
                                            : 'border-[#1E3A5F] bg-[#EFF6FF] ring-1 ring-[#1E3A5F]'
                                        : 'border-[#D6D0C4] bg-white hover:border-[#9C958B]'
                                }`}
                            >
                                <div className="flex items-center justify-between gap-2">
                                    <span className="text-sm font-semibold text-[#18181B]">{item.label}</span>
                                    <span
                                        className={`shrink-0 rounded-full border px-2 py-0.5 font-mono text-[11px] font-semibold ${
                                            item.hasBindingMandate
                                                ? 'border-[#FECACA] bg-white text-[#991B1B]'
                                                : 'border-[#BFDBFE] bg-white text-[#1E3A5F]'
                                        }`}
                                    >
                                        {item.hasBindingMandate ? 'Mandato SÍ' : 'Mandato NO'}
                                    </span>
                                </div>
                                <p className="mt-1 text-xs leading-relaxed text-[#57534E]">{item.subtitle}</p>
                            </button>
                        );
                    })}
                </div>

                {/* Selected Scenario Verdict + Defense & Reserva-de-Ley Guards */}
                <div className="mt-5 grid gap-6 lg:grid-cols-12">
                    <div className="rounded-xl border border-[#E5E2DC] bg-white p-6 shadow-[0_1px_2px_rgba(24,24,27,0.04)] lg:col-span-7">
                        <div className="flex flex-wrap items-start justify-between gap-3">
                            <div>
                                <p className="font-mono text-xs font-semibold tracking-wider text-[#57534E] uppercase">
                                    Perfil analizado · {scenario.territory}
                                </p>
                                <h3 className="mt-1 font-serif text-2xl text-[#18181B]">{scenario.label}</h3>
                            </div>
                            <span
                                className={`rounded-full border px-3 py-1 font-mono text-xs font-semibold ${
                                    withoutFormalLaw
                                        ? 'border-[#FDE68A] bg-[#FFFBEB] text-[#92400E]'
                                        : effectiveMandate
                                          ? 'border-[#FECACA] bg-[#FEF2F2] text-[#991B1B]'
                                          : 'border-[#BFDBFE] bg-[#EFF6FF] text-[#1E3A5F]'
                                }`}
                            >
                                {withoutFormalLaw ? 'NULO · SIN RESERVA DE LEY' : scenario.verdict}
                            </span>
                        </div>

                        <p className="mt-3 text-sm leading-relaxed text-[#57534E]">
                            {withoutFormalLaw
                                ? 'Sin ley formal aprobada por las Cortes (Arts. 31.3 y 133.1 CE; Art. 8 LGT), el teorema no_tax_without_formal_law prueba que ninguna exigencia administrativa crea un mandato tributario válido.'
                                : scenario.explanation}
                        </p>

                        <div className="mt-5 grid gap-3 sm:grid-cols-2">
                            <div className="rounded-lg border border-[#E5E2DC] bg-[#FAF9F6] p-3.5">
                                <p className="font-mono text-[11px] tracking-wider text-[#57534E] uppercase">
                                    Cuota IRPF (Ley 35/2006)
                                </p>
                                <p className="mt-1 font-mono text-lg font-semibold text-[#18181B] tabular-nums">
                                    {withoutFormalLaw ? '0,00 € (inválido)' : scenario.irpfFormatted}
                                </p>
                                <p className="mt-1 text-xs text-[#57534E]">
                                    Contribuyente: {scenario.isContribuyente ? 'Sí' : 'No'} · Declarar (Art. 96):{' '}
                                    {scenario.mustFile ? 'Sí' : 'No'} · Retención (Art. 99):{' '}
                                    {scenario.mustWithhold ? 'Sí' : 'No'}
                                </p>
                            </div>

                            <div className="rounded-lg border border-[#E5E2DC] bg-[#FAF9F6] p-3.5">
                                <p className="font-mono text-[11px] tracking-wider text-[#57534E] uppercase">
                                    IVA soportado (Art. 88.Uno LIVA)
                                </p>
                                <p className="mt-1 font-mono text-lg font-semibold text-[#18181B] tabular-nums">
                                    {withoutFormalLaw ? '0,00 € (inválido)' : scenario.ivaFormatted}
                                </p>
                                <p className="mt-1 text-xs text-[#57534E]">{scenario.vatRateLabel}</p>
                            </div>
                        </div>

                        <dl className="mt-4 space-y-2 border-t border-[#E5E2DC] pt-4 text-xs">
                            <div className="flex flex-wrap items-center justify-between gap-2">
                                <dt className="text-[#57534E]">Nacionalidad / días en España</dt>
                                <dd className="font-mono text-[#18181B]">
                                    {scenario.spanishNational ? 'Española' : 'Extranjera'} · {scenario.daysInSpain}{' '}
                                    días/año
                                </dd>
                            </div>
                            <div className="flex flex-wrap items-center justify-between gap-2">
                                <dt className="text-[#57534E]">Coacción / exigibilidad</dt>
                                <dd className="font-mono text-[#18181B]">
                                    {withoutFormalLaw
                                        ? 'Bloqueada por Arts. 31.3 y 133.1 CE'
                                        : scenario.enforcementLabel}
                                </dd>
                            </div>
                            <div className="flex flex-wrap items-center justify-between gap-2">
                                <dt className="text-[#57534E]">Testigo formal en Lean 4</dt>
                                <dd>
                                    <code className="rounded bg-[#F0FDF4] px-2 py-0.5 font-mono text-xs font-semibold text-[#166534]">
                                        {withoutFormalLaw ? 'no_tax_without_formal_law' : scenario.theoremName}
                                    </code>
                                </dd>
                            </div>
                        </dl>
                    </div>

                    {/* Interactive Anti-Opt-Out & Reserva de Ley Controls */}
                    <div className="rounded-xl border border-[#E5E2DC] bg-white p-6 shadow-[0_1px_2px_rgba(24,24,27,0.04)] lg:col-span-5">
                        <p className="font-mono text-xs font-semibold tracking-wider text-[#1E3A5F] uppercase">
                            Prueba de defensas y reserva de ley
                        </p>
                        <h3 className="mt-1 font-serif text-2xl text-[#18181B]">
                            ¿Puede el particular desactivar el mandato?
                        </h3>
                        <p className="mt-2 text-xs leading-relaxed text-[#57534E]">
                            Activa las objeciones habituales (invarianza probada en{' '}
                            <code className="font-mono">sovereign_citizen_defenses_ineffective</code>) y compáralas con
                            la única guarda constitucional real (<code className="font-mono">reserva de ley</code>):
                        </p>

                        <div className="mt-4 space-y-2">
                            {DEFENSE_CLAIMS.map((claim) => {
                                const active = activeClaims.includes(claim.id);
                                return (
                                    <button
                                        key={claim.id}
                                        type="button"
                                        aria-pressed={active}
                                        onClick={() => toggleClaim(claim.id)}
                                        className={`w-full rounded-lg border px-3.5 py-2.5 text-left transition active:scale-[0.99] ${
                                            active
                                                ? 'border-[#991B1B] bg-[#FEF2F2]'
                                                : 'border-[#D6D0C4] bg-[#FAF9F6] hover:border-[#9C958B]'
                                        }`}
                                    >
                                        <div className="flex items-center justify-between gap-2 text-xs">
                                            <span className="font-semibold text-[#18181B]">{claim.label}</span>
                                            <span className="font-mono text-[11px] text-[#991B1B]">
                                                {active ? 'Ineficaz' : claim.ref}
                                            </span>
                                        </div>
                                        {active && (
                                            <p className="mt-1 text-xs leading-relaxed text-[#57534E]">
                                                {claim.reason} ({claim.ref})
                                            </p>
                                        )}
                                    </button>
                                );
                            })}
                        </div>

                        {activeClaims.length > 0 && !withoutFormalLaw && (
                            <div className="mt-3 rounded-lg border border-[#FECACA] bg-[#FEF2F2]/70 p-3 text-xs text-[#991B1B]">
                                <strong>Invarianza probada:</strong> las {activeClaims.length} alegaciones activas no
                                alteran el resultado legal del perfil seleccionado (
                                <code className="font-mono">HasBindingTaxMandate</code> permanece idéntico).
                            </div>
                        )}

                        <div className="mt-4 border-t border-[#E5E2DC] pt-4">
                            <button
                                type="button"
                                aria-pressed={withoutFormalLaw}
                                onClick={() => setWithoutFormalLaw((prev) => !prev)}
                                className={`flex w-full items-center justify-between rounded-lg border px-3.5 py-2.5 text-left text-xs transition active:scale-[0.99] ${
                                    withoutFormalLaw
                                        ? 'border-[#92400E] bg-[#FFFBEB] font-semibold text-[#92400E]'
                                        : 'border-[#D6D0C4] bg-[#FAF9F6] text-[#18181B] hover:border-[#9C958B]'
                                }`}
                            >
                                <span>Simular exigencia sin ley formal (sin reserva de ley)</span>
                                <span className="font-mono text-[11px]">Arts. 31.3 & 133.1 CE</span>
                            </button>
                        </div>
                    </div>
                </div>
            </section>

            {/* 6-Tier BOE Normative Chain */}
            <section
                aria-labelledby="sec-cadena"
                className="mt-10 rounded-xl border border-[#E5E2DC] bg-white p-6 shadow-[0_1px_2px_rgba(24,24,27,0.04)]"
            >
                <p className="font-mono text-xs font-semibold tracking-wider text-[#991B1B] uppercase">
                    Cadena normativa verificada · {stats.locsInForce} preceptos del BOE 2026
                </p>
                <h2 id="sec-cadena" className="mt-1 font-serif text-3xl text-[#18181B]">
                    De la Constitución a la ejecución forzosa en 6 escalones
                </h2>
                <p className="mt-1 text-sm text-[#57534E]">
                    <code className="font-mono text-xs">spain2026Order</code> evalúa directamente{' '}
                    <code className="font-mono text-xs">EsLaw.Loc.inForce</code> sobre los registros oficiales del BOE:
                    si se derogara o anulara un solo precepto de la cadena, la prueba dejaría de compilar.
                </p>

                <div className="mt-6 grid gap-4 md:grid-cols-2">
                    {tiers.map((tier) => (
                        <div
                            key={tier.tier}
                            className="flex flex-col justify-between rounded-lg border border-[#E5E2DC] bg-[#FAF9F6] p-4"
                        >
                            <div>
                                <div className="flex items-center justify-between gap-2">
                                    <span className="font-mono text-xs font-semibold text-[#991B1B] uppercase">
                                        Nivel {tier.tier} · {tier.statute}
                                    </span>
                                    <span className="rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-2 py-0.5 font-mono text-[11px] font-semibold text-[#166534]">
                                        {tier.locCount} .inForce
                                    </span>
                                </div>
                                <h3 className="mt-1.5 font-serif text-xl text-[#18181B]">{tier.title}</h3>
                                <p className="mt-1 font-mono text-xs text-[#57534E]">{tier.provisions}</p>
                                <p className="mt-2 text-xs leading-relaxed text-[#57534E]">{tier.role}</p>
                                <blockquote className="mt-3 border-l-2 border-[#D6D0C4] pl-3 font-serif text-sm italic text-[#57534E]">
                                    «{tier.quote}»
                                </blockquote>
                            </div>
                            <div className="mt-4 border-t border-[#E5E2DC] pt-2.5">
                                <BoeLink
                                    href={boeActUrl(tier.boeId, tier.anchor)}
                                    className="font-mono text-xs font-medium text-[#991B1B] hover:underline"
                                >
                                    {tier.boeId} (texto consolidado BOE)
                                </BoeLink>
                            </div>
                        </div>
                    ))}
                </div>
            </section>

            {/* Lean Theorems */}
            <section
                aria-labelledby="sec-teoremas"
                className="mt-10 rounded-xl border border-[#E5E2DC] bg-white p-6 shadow-[0_1px_2px_rgba(24,24,27,0.04)]"
            >
                <p className="font-mono text-xs font-semibold tracking-wider text-[#166534] uppercase">
                    Teoremas formales · Módulo TaxMandate
                </p>
                <h2 id="sec-teoremas" className="mt-1 font-serif text-3xl text-[#18181B]">
                    Pruebas verificadas en Lean 4
                </h2>
                <div className="mt-5 grid gap-4 md:grid-cols-2">
                    {theorems.map((thm) => (
                        <div key={thm.name} className="rounded-lg border border-[#E5E2DC] bg-[#FAF9F6] p-4">
                            <div className="flex flex-wrap items-center justify-between gap-2">
                                <code className="font-mono text-xs font-semibold text-[#18181B]">{thm.name}</code>
                                <span className="rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-2 py-0.5 font-mono text-[11px] font-medium text-[#166534]">
                                    {thm.axioms}
                                </span>
                            </div>
                            <p className="mt-1 font-mono text-xs text-[#57534E]">{thm.module}</p>
                            <p className="mt-2 text-xs leading-relaxed text-[#57534E]">{thm.summary}</p>
                        </div>
                    ))}
                </div>
            </section>
        </Layout>
    );
}
