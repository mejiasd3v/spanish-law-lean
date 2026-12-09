import { Head, Link } from '@inertiajs/react';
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
    type: 'Tipo de evidencia',
    sec_boe: 'BOE de destino',
    sec_code: 'Norma de destino',
    sec_key: 'Precepto de destino',
    target_boe: 'BOE citado',
    target_code: 'Norma citada',
    num: 'Clave citada inexistente',
    path: 'Apartado / ruta',
    stc: 'Sentencia TC (BOE)',
    holding: 'Fallo del Tribunal Constitucional',
    quote: 'Cita literal',
    why: 'Justificación técnica',
    other_boe: 'Norma contrastada (BOE)',
    other_code: 'Código contrastado',
    other_key: 'Precepto contrastado',
    other_path: 'Apartado contrastado',
    term: 'Término definido',
};

function isBoeId(value: unknown): value is string {
    return typeof value === 'string' && /^BOE-[A-Z]-\d{4}-\d+$/.test(value);
}

export default function FaultShow({ fault, law, relatedFaults }: FaultShowProps) {
    const famStyle = FAMILY_COLORS[fault.family] ?? {
        badge: 'border-[#E5E2DC] bg-[#FAF9F6] text-[#52525B]',
        bar: 'bg-[#52525B]',
        dot: 'bg-[#52525B]',
    };

    const provisionLabel = formatProvisionKey(fault.site_key);
    const evidenceEntries = Object.entries(fault.evidence ?? {}).filter(
        ([, val]) => val !== null && val !== undefined && val !== '',
    );

    return (
        <Layout>
            <Head title={`${fault.site_code} ${provisionLabel} · Errores BOE`} />

            {/* Breadcrumb */}
            <nav aria-label="Ruta de navegación" className="flex flex-wrap items-center gap-1.5 text-xs text-[#71717A]">
                <Link href="/" className="hover:text-[#991B1B]">
                    Inicio
                </Link>
                <span>/</span>
                <Link href="/errores" className="hover:text-[#991B1B]">
                    Errores
                </Link>
                <span>/</span>
                <span className="font-mono text-[#18181B]">
                    {fault.site_code} {provisionLabel}
                </span>
            </nav>

            {/* Header */}
            <header className="mt-4 border-b border-[#E5E2DC] pb-7">
                <div className="flex flex-wrap items-center gap-2">
                    {fault.proved ? (
                        <span className="inline-flex items-center gap-1.5 rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-3 py-0.5 font-mono text-xs font-semibold text-[#15803D]">
                            <span className="h-1.5 w-1.5 rounded-full bg-[#15803D]" />
                            Probado en Lean 4 (decide +kernel)
                        </span>
                    ) : (
                        <span className="inline-flex items-center gap-1.5 rounded-full border border-[#FDE68A] bg-[#FFFBEB] px-3 py-0.5 font-mono text-xs font-semibold text-[#B45309]">
                            <span className="h-1.5 w-1.5 rounded-full bg-[#B45309]" />
                            Registro oficial BOE / auditoría semántica
                        </span>
                    )}
                    <span
                        className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${famStyle.badge}`}
                    >
                        {labelForFamily(fault.family)}
                    </span>
                    <span className="rounded-full border border-[#E5E2DC] bg-white px-2.5 py-0.5 font-mono text-xs text-[#52525B]">
                        {labelForKind(fault.kind)}
                    </span>
                </div>

                <h1 className="mt-4 font-serif text-4xl tracking-tight text-[#18181B] sm:text-5xl">
                    {fault.site_code} · {provisionLabel}
                    {fault.site_path ? ` (apdo. ${fault.site_path})` : ''}
                </h1>
                {law && <p className="mt-1 text-base text-[#52525B]">{law.name}</p>}
                <p className="mt-4 max-w-3xl text-base font-medium leading-relaxed text-[#18181B]">{fault.note}</p>
            </header>

            <div className="mt-8 grid gap-8 lg:grid-cols-12">
                {/* Main column */}
                <div className="space-y-6 lg:col-span-8">
                    {/* Epistemic Proof Card */}
                    <section
                        className={`rounded-lg border p-6 ${
                            fault.proved ? 'border-[#BBF7D0] bg-[#F0FDF4]/60' : 'border-[#FDE68A] bg-[#FFFBEB]/60'
                        }`}
                    >
                        <p
                            className={`font-mono text-[11px] font-semibold tracking-wider uppercase ${
                                fault.proved ? 'text-[#15803D]' : 'text-[#B45309]'
                            }`}
                        >
                            Estatuto epistémico de la verificación
                        </p>
                        <h2 className="mt-1 font-serif text-2xl text-[#18181B]">
                            {fault.proved
                                ? 'Demostración mecánica en el núcleo de Lean 4'
                                : 'Registro oficial del BOE o contraste doctrinal estructurado'}
                        </h2>
                        <p className="mt-2 text-sm leading-relaxed text-[#52525B]">
                            {fault.proved ? (
                                <>
                                    Este fallo está verificado mediante reducción decidible{' '}
                                    <code className="rounded bg-white/80 px-1.5 py-0.5 font-mono text-xs text-[#15803D]">
                                        decide +kernel
                                    </code>{' '}
                                    sobre la representación formal del XML consolidado del BOE en{' '}
                                    <code className="rounded bg-white/80 px-1.5 py-0.5 font-mono text-xs text-[#18181B]">
                                        EsLaw
                                    </code>
                                    . La demostración no introduce axiomas adicionales ni depende de heurísticas
                                    probabilísticas: el comprobador de tipos certifica que la referencia o numeración
                                    infringe la invariante estructural del corpus.
                                </>
                            ) : (
                                <>
                                    Este hallazgo procede de metadatos jurídicos oficiales del BOE (p. ej., sentencias
                                    del Tribunal Constitucional en la ficha{' '}
                                    <code className="font-mono text-xs">&lt;analisis&gt;</code>) o de auditorías
                                    semánticas reproducibles (órganos judiciales extintos, plazos legales ya vencidos en
                                    preceptos vigentes o definiciones divergentes entre leyes). Se distingue
                                    explícitamente de los teoremas estructurales probados por el núcleo Lean.
                                </>
                            )}
                        </p>
                    </section>

                    {/* Full Verbatim BOE Quote */}
                    <section className="rounded-lg border border-[#E5E2DC] bg-white p-6">
                        <div className="flex flex-wrap items-center justify-between gap-2">
                            <h2 className="font-serif text-2xl text-[#18181B]">Cita literal del BOE</h2>
                            <span className="font-mono text-xs text-[#71717A]">
                                {fault.site_boe} · clave <code className="text-[#18181B]">{fault.site_key}</code>
                                {fault.site_idx !== null ? ` · índice ${fault.site_idx}` : ''}
                            </span>
                        </div>

                        <blockquote className="mt-4 rounded-md border-l-4 border-[#991B1B] bg-[#FAF9F6] p-4 font-serif text-lg leading-relaxed italic text-[#18181B]">
                            «{fault.words || 'Extracto no disponible en el registro.'}»
                        </blockquote>
                    </section>

                    {/* Structured Evidence Box */}
                    <section className="rounded-lg border border-[#E5E2DC] bg-white p-6">
                        <h2 className="font-serif text-2xl text-[#18181B]">Evidencia estructurada</h2>
                        <p className="mt-1 text-xs text-[#71717A]">
                            Testigo formal extraído del registro <code className="font-mono">faults.jsonl</code>.
                        </p>

                        {evidenceEntries.length > 0 ? (
                            <dl className="mt-4 divide-y divide-[#E5E2DC]/80 rounded-md border border-[#E5E2DC]">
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
                                            <dt className="font-mono text-xs font-medium text-[#52525B] sm:col-span-4">
                                                {label}
                                            </dt>
                                            <dd className="text-sm text-[#18181B] sm:col-span-8">
                                                {isBoeId(value) ? (
                                                    <a
                                                        href={boeDocUrl(value)}
                                                        target="_blank"
                                                        rel="noreferrer"
                                                        className="font-mono text-xs font-medium text-[#991B1B] underline underline-offset-4 hover:text-[#7F1D1D]"
                                                    >
                                                        {value} ↗
                                                    </a>
                                                ) : key === 'sec_key' || key === 'other_key' || key === 'num' ? (
                                                    <span className="font-mono text-xs">
                                                        {formatProvisionKey(text)}{' '}
                                                        <span className="text-[#71717A]">({text})</span>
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
                        ) : (
                            <p className="mt-4 text-sm text-[#71717A]">Sin campos de evidencia adicionales.</p>
                        )}
                    </section>
                </div>

                {/* Metadata & BOE Links Sidebar */}
                <aside className="space-y-5 lg:col-span-4">
                    <div className="rounded-lg border border-[#E5E2DC] bg-white p-5">
                        <h2 className="font-mono text-[11px] font-semibold tracking-wider text-[#52525B] uppercase">
                            Ficha normativa
                        </h2>
                        <dl className="mt-4 space-y-3 text-xs">
                            <div className="flex justify-between gap-2 border-b border-[#E5E2DC]/60 pb-2">
                                <dt className="text-[#71717A]">Identificador</dt>
                                <dd className="font-mono font-medium text-[#18181B]">{fault.id}</dd>
                            </div>
                            <div className="flex justify-between gap-2 border-b border-[#E5E2DC]/60 pb-2">
                                <dt className="text-[#71717A]">Norma</dt>
                                <dd className="font-mono font-semibold text-[#991B1B]">{fault.site_code}</dd>
                            </div>
                            <div className="flex justify-between gap-2 border-b border-[#E5E2DC]/60 pb-2">
                                <dt className="text-[#71717A]">Precepto</dt>
                                <dd className="font-mono text-[#18181B]">{provisionLabel}</dd>
                            </div>
                            <div className="flex justify-between gap-2 border-b border-[#E5E2DC]/60 pb-2">
                                <dt className="text-[#71717A]">BOE consolidado</dt>
                                <dd className="font-mono text-[#18181B]">{fault.site_boe}</dd>
                            </div>
                            {law && (
                                <>
                                    <div className="flex justify-between gap-2 border-b border-[#E5E2DC]/60 pb-2">
                                        <dt className="text-[#71717A]">Categoría</dt>
                                        <dd className="text-[#18181B]">{labelForCategory(law.category)}</dd>
                                    </div>
                                    <div className="flex justify-between gap-2 border-b border-[#E5E2DC]/60 pb-2">
                                        <dt className="text-[#71717A]">Preceptos en vigor</dt>
                                        <dd className="font-mono text-[#18181B] tabular-nums">
                                            {formatInt(law.provisions_in_force)} / {formatInt(law.provisions)}
                                        </dd>
                                    </div>
                                    <div className="flex justify-between gap-2 pb-1">
                                        <dt className="text-[#71717A]">Refs. probadas</dt>
                                        <dd className="font-mono text-[#15803D] tabular-nums">
                                            {formatInt(law.refs_proved)}
                                        </dd>
                                    </div>
                                </>
                            )}
                        </dl>

                        <div className="mt-5 flex flex-col gap-2">
                            <a
                                href={boeActUrl(fault.site_boe, fault.site_key)}
                                target="_blank"
                                rel="noreferrer"
                                className="inline-flex items-center justify-center gap-1.5 rounded-md bg-[#991B1B] px-3.5 py-2 text-xs font-medium text-white transition hover:bg-[#7F1D1D]"
                            >
                                Abrir texto consolidado en BOE ↗
                            </a>

                            {fault.introduced_by && (
                                <a
                                    href={boeDocUrl(fault.introduced_by)}
                                    target="_blank"
                                    rel="noreferrer"
                                    className="inline-flex items-center justify-center gap-1.5 rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-3.5 py-2 font-mono text-xs font-medium text-[#18181B] transition hover:border-[#991B1B]/40 hover:text-[#991B1B]"
                                >
                                    Norma modificadora: {fault.introduced_by} ↗
                                </a>
                            )}

                            {law?.url_eli && (
                                <a
                                    href={law.url_eli}
                                    target="_blank"
                                    rel="noreferrer"
                                    className="inline-flex items-center justify-center gap-1.5 rounded-md border border-[#E5E2DC] bg-white px-3.5 py-2 text-xs font-medium text-[#52525B] transition hover:text-[#18181B]"
                                >
                                    Enlace permanente ELI ↗
                                </a>
                            )}

                            <Link
                                href={`/errores?law=${encodeURIComponent(fault.site_code)}`}
                                className="inline-flex items-center justify-center rounded-md border border-[#E5E2DC] bg-white px-3.5 py-2 text-xs font-medium text-[#18181B] transition hover:bg-[#FAF9F6]"
                            >
                                Ver todos los fallos de {fault.site_code}
                            </Link>
                        </div>
                    </div>
                </aside>
            </div>

            {/* Related Faults */}
            {relatedFaults.length > 0 && (
                <section className="mt-12 border-t border-[#E5E2DC] pt-8">
                    <h2 className="font-serif text-3xl text-[#18181B]">Otros hallazgos en {fault.site_code}</h2>
                    <div className="mt-4 grid gap-4 md:grid-cols-2 lg:grid-cols-3">
                        {relatedFaults.map((rf) => (
                            <Link
                                key={rf.id}
                                href={`/errores/${rf.id}`}
                                className="group rounded-lg border border-[#E5E2DC] bg-white p-4 transition hover:border-[#991B1B]/40"
                            >
                                <div className="flex items-center justify-between gap-2">
                                    <span className="font-mono text-xs font-semibold text-[#991B1B]">
                                        {rf.site_code} · {formatProvisionKey(rf.site_key)}
                                    </span>
                                    <span
                                        className={`font-mono text-[10px] font-medium ${
                                            rf.proved ? 'text-[#15803D]' : 'text-[#B45309]'
                                        }`}
                                    >
                                        {rf.proved ? 'Lean' : 'Registro'}
                                    </span>
                                </div>
                                <p className="mt-2 line-clamp-2 text-sm text-[#18181B] group-hover:text-[#991B1B]">
                                    {rf.note}
                                </p>
                                <p className="mt-2 font-mono text-[11px] text-[#71717A]">{labelForKind(rf.kind)}</p>
                            </Link>
                        ))}
                    </div>
                </section>
            )}
        </Layout>
    );
}
