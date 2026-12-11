import { Link } from '@inertiajs/react';
import ExternalLink from '../../components/ExternalLink';
import Layout from '../../components/Layout';
import {
    boeActUrl,
    boeDocUrl,
    FAMILY_COLORS,
    faultSummary,
    formatInt,
    formatProvisionKey,
    labelForCategory,
    labelForFamily,
    labelForKind,
    proofLabel,
    recordedSource,
} from '../../lib/format';
import type { CorpusLaw, Fault } from '../../types';

interface FaultShowProps {
    fault: Fault;
    law: CorpusLaw | null;
    relatedFaults: Fault[];
}

const EVIDENCE_LABELS: Record<string, string> = {
    type: 'Tipo',
    sec_boe: 'BOE de destino',
    sec_code: 'Norma de destino',
    sec_key: 'Precepto de destino',
    target_boe: 'BOE citado',
    target_code: 'Norma citada',
    num: 'Clave inexistente',
    path: 'Apartado',
    stc: 'Sentencia TC',
    holding: 'Fallo del TC',
    quote: 'Cita literal',
    why: 'Motivo',
    other_boe: 'Norma contrastada',
    other_code: 'Código contrastado',
    other_key: 'Precepto contrastado',
    other_path: 'Apartado contrastado',
    term: 'Término',
};

function isBoeId(value: unknown): value is string {
    return typeof value === 'string' && /^BOE-[A-Z]-\d{4}-\d+$/.test(value);
}

export default function FaultShow({ fault, law, relatedFaults }: FaultShowProps) {
    const famStyle = FAMILY_COLORS[fault.family] ?? {
        badge: 'border-[#E4E4DF] bg-[#F7F7F5] text-[#4B5563]',
        bar: 'bg-[#4B5563]',
        dot: 'bg-[#4B5563]',
    };

    const provisionLabel = formatProvisionKey(fault.site_key);
    const evidenceEntries = Object.entries(fault.evidence ?? {}).filter(
        ([, val]) => val !== null && val !== undefined && val !== '',
    );
    const fromTCAnalysis = fault.evidence?.type === 'annulledByTC';

    return (
        <Layout>
            {/* Breadcrumb */}
            <nav aria-label="Ruta de navegación" className="flex flex-wrap items-center gap-1.5 text-xs text-[#4B5563]">
                <Link href="/" className="hover:text-[#1B3B6F] hover:underline">
                    Inicio
                </Link>
                <span aria-hidden="true">/</span>
                <Link href="/errores" className="hover:text-[#1B3B6F] hover:underline">
                    Errores
                </Link>
                <span aria-hidden="true">/</span>
                <span aria-current="page" className="font-mono font-medium text-[#111827]">
                    {fault.site_code} {provisionLabel}
                </span>
            </nav>

            {/* Header */}
            <header className="mt-4 border-b border-[#E4E4DF] pb-7">
                <div className="flex flex-wrap items-center gap-2">
                    <span
                        className={`inline-flex items-center rounded-full border px-3 py-0.5 text-xs font-semibold ${
                            fault.proved
                                ? 'border-[#B4DEC9] bg-[#E6F4EF] text-[#116149]'
                                : 'border-[#F2D492] bg-[#FEF6E4] text-[#854D0E]'
                        }`}
                    >
                        {proofLabel(fault)}
                    </span>
                    <span
                        className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${famStyle.badge}`}
                    >
                        {labelForFamily(fault.family)}
                    </span>
                    <span className="rounded-full border border-[#D5D8DE] bg-white px-2.5 py-0.5 text-xs text-[#4B5563]">
                        {labelForKind(fault.kind)}
                    </span>
                </div>

                <h1 className="mt-4 font-serif text-4xl font-medium tracking-tight text-[#111827] sm:text-5xl">
                    {fault.site_code} · {provisionLabel}
                    {fault.site_path ? ` (apdo. ${fault.site_path})` : ''}
                </h1>
                {law && <p className="mt-1 text-base text-[#4B5563]">{law.name}</p>}
                <p className="mt-4 max-w-2xl text-base leading-relaxed font-medium text-[#111827]">
                    {faultSummary(fault)}
                </p>
            </header>

            <div className="mt-8 grid gap-8 lg:grid-cols-12">
                {/* Main column */}
                <div className="space-y-6 lg:col-span-8">
                    {/* Verbatim BOE Quote first */}
                    <section className="card-surface p-6">
                        <div className="flex flex-wrap items-baseline justify-between gap-2">
                            <h2 className="font-serif text-2xl font-medium text-[#111827]">
                                {fromTCAnalysis ? 'Extracto del análisis del BOE' : 'Texto literal en el BOE'}
                            </h2>
                            <span className="font-mono text-xs text-[#4B5563]">
                                {fault.site_boe} · {fault.site_key}
                            </span>
                        </div>

                        <blockquote className="mt-4 rounded-r-lg border-l-4 border-[#1B3B6F] bg-[#F7F7F5] p-4 font-serif text-lg leading-relaxed italic text-[#111827]">
                            «{fault.words || 'Extracto no disponible.'}»
                        </blockquote>
                    </section>

                    {/* Structured Evidence */}
                    {evidenceEntries.length > 0 && (
                        <section className="card-surface p-6">
                            <h2 className="font-serif text-2xl font-medium text-[#111827]">Evidencia</h2>

                            <dl className="mt-4 divide-y divide-[#E4E4DF] rounded-lg border border-[#E4E4DF]">
                                {evidenceEntries.map(([key, value]) => {
                                    const label = EVIDENCE_LABELS[key] ?? key;
                                    const text =
                                        typeof value === 'string' || typeof value === 'number'
                                            ? String(value)
                                            : JSON.stringify(value);
                                    return (
                                        <div
                                            key={key}
                                            className="grid gap-1 px-4 py-3 sm:grid-cols-12 sm:items-baseline sm:gap-4"
                                        >
                                            <dt className="text-xs font-semibold text-[#4B5563] sm:col-span-4">
                                                {label}
                                            </dt>
                                            <dd className="text-sm text-[#111827] sm:col-span-8">
                                                {isBoeId(value) ? (
                                                    <ExternalLink
                                                        href={boeDocUrl(value)}
                                                        className="font-mono text-xs font-semibold text-[#1B3B6F] underline underline-offset-4 hover:text-[#142C54]"
                                                    >
                                                        {value}
                                                    </ExternalLink>
                                                ) : key === 'sec_key' || key === 'other_key' || key === 'num' ? (
                                                    <span className="font-mono text-xs">
                                                        {formatProvisionKey(text)}{' '}
                                                        <span className="text-[#4B5563]">({text})</span>
                                                    </span>
                                                ) : key === 'why' ? (
                                                    <span lang="en">{text}</span>
                                                ) : (
                                                    <span className={key === 'type' ? 'font-mono text-xs' : ''}>
                                                        {text}
                                                    </span>
                                                )}
                                            </dd>
                                        </div>
                                    );
                                })}
                            </dl>
                        </section>
                    )}

                    {/* Concise Verification Note */}
                    <section
                        className={`rounded-xl border p-5 ${
                            fault.proved ? 'border-[#B4DEC9] bg-[#E6F4EF]' : 'border-[#F2D492] bg-[#FEF6E4]'
                        }`}
                    >
                        <h2 className={`text-sm font-semibold ${fault.proved ? 'text-[#116149]' : 'text-[#854D0E]'}`}>
                            {fault.proved ? 'Probado por el núcleo de Lean 4' : 'Registrado, sin prueba en Lean'}
                        </h2>
                        <p className="mt-1.5 text-sm leading-relaxed text-[#111827]">
                            {fault.proved ? (
                                <>
                                    El núcleo de Lean comprueba el defecto con{' '}
                                    <code className="rounded bg-white/80 px-1.5 py-0.5 font-mono text-xs text-[#116149]">
                                        decide +kernel
                                    </code>{' '}
                                    sobre el modelo del texto consolidado que el proyecto genera a partir del XML del
                                    BOE. Teorema en <code className="font-mono text-xs">EsLaw/Faults.lean</code>.
                                </>
                            ) : (
                                <>
                                    Fuente: {recordedSource(fault)} Lean solo comprueba que el registro está bien
                                    formado, no que el defecto exista.
                                </>
                            )}
                        </p>
                        {fault.note && (
                            <p className="mt-3 border-t border-black/10 pt-3 text-xs leading-relaxed text-[#4B5563]">
                                Nota original del análisis, en inglés: <span lang="en">{fault.note}</span>
                            </p>
                        )}
                    </section>
                </div>

                {/* Metadata Sidebar */}
                <aside className="lg:col-span-4">
                    <div className="card-surface p-5">
                        <h2 className="text-xs font-semibold tracking-wider text-[#4B5563] uppercase">
                            Ficha normativa
                        </h2>
                        <dl className="mt-4 space-y-2.5 text-sm">
                            <div className="flex justify-between gap-2 border-b border-[#E4E4DF] pb-2">
                                <dt className="text-[#4B5563]">Norma</dt>
                                <dd className="font-mono font-semibold text-[#1B3B6F]">{fault.site_code}</dd>
                            </div>
                            <div className="flex justify-between gap-2 border-b border-[#E4E4DF] pb-2">
                                <dt className="text-[#4B5563]">Precepto</dt>
                                <dd className="font-mono text-[#111827]">{provisionLabel}</dd>
                            </div>
                            <div className="flex justify-between gap-2 border-b border-[#E4E4DF] pb-2">
                                <dt className="text-[#4B5563]">BOE</dt>
                                <dd className="font-mono text-[#111827]">{fault.site_boe}</dd>
                            </div>
                            {law && (
                                <>
                                    <div className="flex justify-between gap-2 border-b border-[#E4E4DF] pb-2">
                                        <dt className="text-[#4B5563]">Categoría</dt>
                                        <dd className="text-[#111827]">{labelForCategory(law.category)}</dd>
                                    </div>
                                    <div className="flex justify-between gap-2 border-b border-[#E4E4DF] pb-2">
                                        <dt className="text-[#4B5563]">Preceptos</dt>
                                        <dd className="font-mono text-[#111827] tabular-nums">
                                            {formatInt(law.provisions_in_force)} / {formatInt(law.provisions)}
                                        </dd>
                                    </div>
                                </>
                            )}
                            <div className="flex justify-between gap-2">
                                <dt className="text-[#4B5563]">ID</dt>
                                <dd className="font-mono text-xs text-[#4B5563]">{fault.id}</dd>
                            </div>
                        </dl>

                        <div className="mt-5 flex flex-col gap-2.5">
                            <ExternalLink
                                href={boeActUrl(fault.site_boe, fault.site_key)}
                                className="pressable inline-flex min-h-10 items-center justify-center rounded-lg bg-[#1B3B6F] px-4 py-2 text-sm font-semibold text-white hover:bg-[#142C54]"
                            >
                                Abrir en BOE
                            </ExternalLink>

                            {fault.introduced_by && (
                                <ExternalLink
                                    href={boeDocUrl(fault.introduced_by)}
                                    className="pressable inline-flex min-h-10 items-center justify-center rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-4 py-2 font-mono text-xs font-medium text-[#111827] hover:border-[#1B3B6F] hover:text-[#1B3B6F]"
                                >
                                    Última redacción: {fault.introduced_by}
                                </ExternalLink>
                            )}

                            {law?.url_eli && (
                                <ExternalLink
                                    href={law.url_eli}
                                    className="pressable inline-flex min-h-10 items-center justify-center rounded-lg border border-[#CDD2DA] bg-white px-4 py-2 text-xs font-medium text-[#4B5563] hover:text-[#111827]"
                                >
                                    Enlace ELI
                                </ExternalLink>
                            )}

                            <Link
                                href={`/errores?law=${encodeURIComponent(fault.site_code)}`}
                                className="pressable inline-flex min-h-10 items-center justify-center rounded-lg border border-[#CDD2DA] bg-white px-4 py-2 text-xs font-medium text-[#111827] hover:bg-[#F7F7F5]"
                            >
                                Todos los fallos de {fault.site_code}
                            </Link>
                        </div>
                    </div>
                </aside>
            </div>

            {/* Related Faults */}
            {relatedFaults.length > 0 && (
                <section aria-labelledby="sec-relacionados" className="mt-12 border-t border-[#E4E4DF] pt-8">
                    <h2 id="sec-relacionados" className="font-serif text-3xl font-medium text-[#111827]">
                        Hallazgos relacionados
                    </h2>
                    <div className="mt-4 grid gap-4 md:grid-cols-2">
                        {relatedFaults.slice(0, 4).map((rf) => (
                            <Link key={rf.id} href={`/errores/${rf.id}`} className="card-interactive group p-5">
                                <div className="flex items-center justify-between gap-2">
                                    <span className="font-mono text-xs font-semibold text-[#1B3B6F]">
                                        {rf.site_code} · {formatProvisionKey(rf.site_key)}
                                    </span>
                                    <span
                                        className={`text-xs font-medium ${
                                            rf.proved ? 'text-[#116149]' : 'text-[#854D0E]'
                                        }`}
                                    >
                                        {proofLabel(rf)}
                                    </span>
                                </div>
                                <p className="mt-2 line-clamp-2 text-sm text-[#111827] group-hover:text-[#1B3B6F]">
                                    {faultSummary(rf)}
                                </p>
                                <p className="mt-2 text-xs text-[#4B5563]">{labelForKind(rf.kind)}</p>
                            </Link>
                        ))}
                    </div>
                </section>
            )}
        </Layout>
    );
}
