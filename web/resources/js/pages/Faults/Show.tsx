import { Head, Link } from '@inertiajs/react';
import ExternalLink from '../../components/ExternalLink';
import Layout from '../../components/Layout';
import {
    boeActUrl,
    boeDocUrl,
    FAMILY_COLORS,
    formatInt,
    formatProvisionKey,
    labelForCategory,
    labelForFamily,
    labelForKind,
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
        badge: 'border-[#E5E2DC] bg-[#FAF9F6] text-[#57534E]',
        bar: 'bg-[#57534E]',
        dot: 'bg-[#57534E]',
    };

    const provisionLabel = formatProvisionKey(fault.site_key);
    const evidenceEntries = Object.entries(fault.evidence ?? {}).filter(
        ([, val]) => val !== null && val !== undefined && val !== '',
    );

    return (
        <Layout>
            <Head title={`${fault.site_code} ${provisionLabel} · Errores BOE`} />

            {/* Breadcrumb */}
            <nav aria-label="Ruta de navegación" className="flex flex-wrap items-center gap-1.5 text-xs text-[#57534E]">
                <Link href="/" className="hover:text-[#991B1B] hover:underline">
                    Inicio
                </Link>
                <span aria-hidden="true">/</span>
                <Link href="/errores" className="hover:text-[#991B1B] hover:underline">
                    Errores
                </Link>
                <span aria-hidden="true">/</span>
                <span aria-current="page" className="font-mono font-medium text-[#18181B]">
                    {fault.site_code} {provisionLabel}
                </span>
            </nav>

            {/* Header */}
            <header className="mt-4 border-b border-[#E5E2DC] pb-7">
                <div className="flex flex-wrap items-center gap-2">
                    <span
                        className={`inline-flex items-center rounded-full border px-3 py-0.5 text-xs font-semibold ${
                            fault.proved
                                ? 'border-[#BBF7D0] bg-[#F0FDF4] text-[#166534]'
                                : 'border-[#FDE68A] bg-[#FFFBEB] text-[#92400E]'
                        }`}
                    >
                        {fault.proved ? 'Probado en Lean 4' : 'Registro BOE / semántico'}
                    </span>
                    <span
                        className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${famStyle.badge}`}
                    >
                        {labelForFamily(fault.family)}
                    </span>
                    <span className="rounded-full border border-[#D6D0C4] bg-white px-2.5 py-0.5 text-xs text-[#57534E]">
                        {labelForKind(fault.kind)}
                    </span>
                </div>

                <h1 className="mt-4 font-serif text-4xl tracking-tight text-[#18181B] sm:text-5xl">
                    {fault.site_code} · {provisionLabel}
                    {fault.site_path ? ` (apdo. ${fault.site_path})` : ''}
                </h1>
                {law && <p className="mt-1 text-base text-[#57534E]">{law.name}</p>}
                <p className="mt-4 max-w-2xl text-base leading-relaxed font-medium text-[#18181B]">{fault.note}</p>
            </header>

            <div className="mt-8 grid gap-8 lg:grid-cols-12">
                {/* Main column */}
                <div className="space-y-6 lg:col-span-8">
                    {/* Verbatim BOE Quote first */}
                    <section className="card-surface p-6">
                        <div className="flex flex-wrap items-baseline justify-between gap-2">
                            <h2 className="font-serif text-2xl text-[#18181B]">Texto literal en el BOE</h2>
                            <span className="font-mono text-xs text-[#57534E]">
                                {fault.site_boe} · {fault.site_key}
                            </span>
                        </div>

                        <blockquote className="mt-4 rounded-r-lg border-l-4 border-[#991B1B] bg-[#FAF9F6] p-4 font-serif text-lg leading-relaxed italic text-[#18181B]">
                            «{fault.words || 'Extracto no disponible.'}»
                        </blockquote>
                    </section>

                    {/* Structured Evidence */}
                    {evidenceEntries.length > 0 && (
                        <section className="card-surface p-6">
                            <h2 className="font-serif text-2xl text-[#18181B]">Evidencia</h2>

                            <dl className="mt-4 divide-y divide-[#E5E2DC] rounded-lg border border-[#E5E2DC]">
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
                                            <dt className="text-xs font-semibold text-[#57534E] sm:col-span-4">
                                                {label}
                                            </dt>
                                            <dd className="text-sm text-[#18181B] sm:col-span-8">
                                                {isBoeId(value) ? (
                                                    <ExternalLink
                                                        href={boeDocUrl(value)}
                                                        className="font-mono text-xs font-semibold text-[#991B1B] underline underline-offset-4 hover:text-[#7F1D1D]"
                                                    >
                                                        {value}
                                                    </ExternalLink>
                                                ) : key === 'sec_key' || key === 'other_key' || key === 'num' ? (
                                                    <span className="font-mono text-xs">
                                                        {formatProvisionKey(text)}{' '}
                                                        <span className="text-[#57534E]">({text})</span>
                                                    </span>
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
                            fault.proved ? 'border-[#BBF7D0] bg-[#F0FDF4]' : 'border-[#FDE68A] bg-[#FFFBEB]'
                        }`}
                    >
                        <h2 className={`text-sm font-semibold ${fault.proved ? 'text-[#166534]' : 'text-[#92400E]'}`}>
                            {fault.proved ? 'Verificado mecánicamente en Lean 4' : 'Registro oficial o semántico'}
                        </h2>
                        <p className="mt-1.5 text-sm leading-relaxed text-[#18181B]">
                            {fault.proved ? (
                                <>
                                    Demostrado sin axiomas extra mediante{' '}
                                    <code className="rounded bg-white/80 px-1.5 py-0.5 font-mono text-xs text-[#166534]">
                                        decide +kernel
                                    </code>{' '}
                                    sobre el XML consolidado del BOE.
                                </>
                            ) : (
                                <>
                                    Procede de metadatos oficiales del BOE (p. ej. sentencias del Tribunal
                                    Constitucional) o de reglas semánticas reproducibles, separado de los teoremas del
                                    núcleo Lean.
                                </>
                            )}
                        </p>
                    </section>
                </div>

                {/* Metadata Sidebar */}
                <aside className="lg:col-span-4">
                    <div className="card-surface p-5">
                        <h2 className="text-xs font-semibold tracking-wider text-[#57534E] uppercase">
                            Ficha normativa
                        </h2>
                        <dl className="mt-4 space-y-2.5 text-sm">
                            <div className="flex justify-between gap-2 border-b border-[#E5E2DC] pb-2">
                                <dt className="text-[#57534E]">Norma</dt>
                                <dd className="font-mono font-semibold text-[#991B1B]">{fault.site_code}</dd>
                            </div>
                            <div className="flex justify-between gap-2 border-b border-[#E5E2DC] pb-2">
                                <dt className="text-[#57534E]">Precepto</dt>
                                <dd className="font-mono text-[#18181B]">{provisionLabel}</dd>
                            </div>
                            <div className="flex justify-between gap-2 border-b border-[#E5E2DC] pb-2">
                                <dt className="text-[#57534E]">BOE</dt>
                                <dd className="font-mono text-[#18181B]">{fault.site_boe}</dd>
                            </div>
                            {law && (
                                <>
                                    <div className="flex justify-between gap-2 border-b border-[#E5E2DC] pb-2">
                                        <dt className="text-[#57534E]">Categoría</dt>
                                        <dd className="text-[#18181B]">{labelForCategory(law.category)}</dd>
                                    </div>
                                    <div className="flex justify-between gap-2 border-b border-[#E5E2DC] pb-2">
                                        <dt className="text-[#57534E]">Preceptos</dt>
                                        <dd className="font-mono text-[#18181B] tabular-nums">
                                            {formatInt(law.provisions_in_force)} / {formatInt(law.provisions)}
                                        </dd>
                                    </div>
                                </>
                            )}
                            <div className="flex justify-between gap-2">
                                <dt className="text-[#57534E]">ID</dt>
                                <dd className="font-mono text-xs text-[#57534E]">{fault.id}</dd>
                            </div>
                        </dl>

                        <div className="mt-5 flex flex-col gap-2.5">
                            <ExternalLink
                                href={boeActUrl(fault.site_boe, fault.site_key)}
                                className="pressable inline-flex min-h-10 items-center justify-center rounded-lg bg-[#991B1B] px-4 py-2 text-sm font-semibold text-white hover:bg-[#7F1D1D]"
                            >
                                Abrir en BOE
                            </ExternalLink>

                            {fault.introduced_by && (
                                <ExternalLink
                                    href={boeDocUrl(fault.introduced_by)}
                                    className="pressable inline-flex min-h-10 items-center justify-center rounded-lg border border-[#C8C2B8] bg-[#FAF9F6] px-4 py-2 font-mono text-xs font-medium text-[#18181B] hover:border-[#991B1B] hover:text-[#991B1B]"
                                >
                                    Origen: {fault.introduced_by}
                                </ExternalLink>
                            )}

                            {law?.url_eli && (
                                <ExternalLink
                                    href={law.url_eli}
                                    className="pressable inline-flex min-h-10 items-center justify-center rounded-lg border border-[#C8C2B8] bg-white px-4 py-2 text-xs font-medium text-[#57534E] hover:text-[#18181B]"
                                >
                                    Enlace ELI
                                </ExternalLink>
                            )}

                            <Link
                                href={`/errores?law=${encodeURIComponent(fault.site_code)}`}
                                className="pressable inline-flex min-h-10 items-center justify-center rounded-lg border border-[#C8C2B8] bg-white px-4 py-2 text-xs font-medium text-[#18181B] hover:bg-[#FAF9F6]"
                            >
                                Todos los fallos de {fault.site_code}
                            </Link>
                        </div>
                    </div>
                </aside>
            </div>

            {/* Related Faults */}
            {relatedFaults.length > 0 && (
                <section aria-labelledby="sec-relacionados" className="mt-12 border-t border-[#E5E2DC] pt-8">
                    <h2 id="sec-relacionados" className="font-serif text-3xl text-[#18181B]">
                        Más hallazgos en {fault.site_code}
                    </h2>
                    <div className="mt-4 grid gap-4 md:grid-cols-2">
                        {relatedFaults.slice(0, 4).map((rf) => (
                            <Link key={rf.id} href={`/errores/${rf.id}`} className="card-interactive group p-5">
                                <div className="flex items-center justify-between gap-2">
                                    <span className="font-mono text-xs font-semibold text-[#991B1B]">
                                        {rf.site_code} · {formatProvisionKey(rf.site_key)}
                                    </span>
                                    <span
                                        className={`text-xs font-medium ${
                                            rf.proved ? 'text-[#166534]' : 'text-[#92400E]'
                                        }`}
                                    >
                                        {rf.proved ? 'Lean 4' : 'BOE'}
                                    </span>
                                </div>
                                <p className="mt-2 line-clamp-2 text-sm text-[#18181B] group-hover:text-[#991B1B]">
                                    {rf.note}
                                </p>
                                <p className="mt-2 text-xs text-[#57534E]">{labelForKind(rf.kind)}</p>
                            </Link>
                        ))}
                    </div>
                </section>
            )}
        </Layout>
    );
}
