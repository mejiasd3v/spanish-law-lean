import { Head } from '@inertiajs/react';
import { type KeyboardEvent, useState } from 'react';
import ExternalLink from '../../components/ExternalLink';
import Layout from '../../components/Layout';
import { boeActUrl, boeDocUrl } from '../../lib/format';
import type { ConstitutionalReform, ProtectedPart, TheoremInfo } from '../../types';

interface TitleXProps {
    reforms: ConstitutionalReform[];
    theorems: TheoremInfo[];
    protectedParts: ProtectedPart[];
}

const CE_BOE_ID = 'BOE-A-1978-31229';

const EMERGENCY_STATES = [
    { id: 'guerra', label: 'Tiempo de guerra', ref: 'Art. 169 CE' },
    { id: 'alarma', label: 'Estado de alarma', ref: 'Art. 116.2 CE' },
    { id: 'excepcion', label: 'Estado de excepción', ref: 'Art. 116.3 CE' },
    { id: 'sitio', label: 'Estado de sitio', ref: 'Art. 116.4 CE' },
] as const;

export default function TitleXShow({ reforms, theorems, protectedParts }: TitleXProps) {
    const [selfEntrenched, setSelfEntrenched] = useState(false);
    const [activeEmergencies, setActiveEmergencies] = useState<string[]>([]);

    const toggleEmergency = (id: string) => {
        setActiveEmergencies((prev) => (prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id]));
    };

    const handleTabKeyDown = (e: KeyboardEvent<HTMLButtonElement>) => {
        if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') {
            e.preventDefault();
            setSelfEntrenched((prev) => !prev);
        }
    };

    const initiationBlocked = activeEmergencies.length > 0;

    return (
        <Layout>
            <Head title="Título X CE · Derecho Español en Lean 4" />

            {/* Header */}
            <header className="border-b border-[#E5E2DC] pb-8">
                <div className="flex flex-wrap items-center gap-3 text-xs">
                    <span className="font-mono font-semibold text-[#991B1B] uppercase">
                        Constitución Española · Título X
                    </span>
                    <ExternalLink
                        href={boeActUrl(CE_BOE_ID, 'tx')}
                        className="font-mono text-[#57534E] underline decoration-[#C8C2B8] underline-offset-4 hover:text-[#991B1B]"
                    >
                        Arts. 166–169 CE
                    </ExternalLink>
                </div>

                <h1 className="mt-3 font-serif text-4xl tracking-tight text-[#18181B] sm:text-5xl">
                    La laguna de Gödel del Título X
                </h1>
                <p className="mt-3 max-w-2xl text-base leading-relaxed text-[#57534E]">
                    El artículo 168 exige el procedimiento agravado para blindar ciertos títulos, pero{' '}
                    <strong className="font-semibold text-[#18181B]">no se menciona a sí mismo</strong>. Compara ambas
                    interpretaciones formalizadas en Lean 4.
                </p>
            </header>

            {/* Reading Mode Tabs */}
            <section aria-label="Comparación de lecturas del artículo 168" className="mt-8">
                <div role="tablist" aria-label="Interpretación del Art. 168 CE" className="grid gap-3 md:grid-cols-2">
                    <button
                        id="tab-literal"
                        type="button"
                        role="tab"
                        aria-selected={!selfEntrenched}
                        aria-controls="panel-lectura"
                        onClick={() => setSelfEntrenched(false)}
                        onKeyDown={handleTabKeyDown}
                        className={`pressable rounded-xl border p-5 text-left ${
                            !selfEntrenched
                                ? 'border-[#991B1B] bg-[#FEF2F2] ring-1 ring-[#991B1B]'
                                : 'border-[#D6D0C4] bg-white hover:border-[#9C958B]'
                        }`}
                    >
                        <div className="flex items-center justify-between gap-2">
                            <span className="font-serif text-2xl text-[#18181B]">Lectura literal</span>
                            <span className="rounded-full border border-[#FECACA] bg-white px-2.5 py-0.5 font-mono text-xs font-semibold text-[#991B1B]">
                                Bypass 2 pasos
                            </span>
                        </div>
                        <p className="mt-1.5 text-sm leading-relaxed text-[#57534E]">
                            El Art. 168 solo protege lo que enumera y puede modificarse por vía ordinaria (Art. 167).
                        </p>
                    </button>

                    <button
                        id="tab-entrenched"
                        type="button"
                        role="tab"
                        aria-selected={selfEntrenched}
                        aria-controls="panel-lectura"
                        onClick={() => setSelfEntrenched(true)}
                        onKeyDown={handleTabKeyDown}
                        className={`pressable rounded-xl border p-5 text-left ${
                            selfEntrenched
                                ? 'border-[#166534] bg-[#F0FDF4] ring-1 ring-[#166534]'
                                : 'border-[#D6D0C4] bg-white hover:border-[#9C958B]'
                        }`}
                    >
                        <div className="flex items-center justify-between gap-2">
                            <span className="font-serif text-2xl text-[#18181B]">Lectura autorreferencial</span>
                            <span className="rounded-full border border-[#BBF7D0] bg-white px-2.5 py-0.5 font-mono text-xs font-semibold text-[#166534]">
                                Blindaje total
                            </span>
                        </div>
                        <p className="mt-1.5 text-sm leading-relaxed text-[#57534E]">
                            El Art. 168 se autoprotege: ninguna cadena por Art. 167 puede eludirlo.
                        </p>
                    </button>
                </div>

                {/* Live Formal Proof Panel */}
                <div
                    id="panel-lectura"
                    role="tabpanel"
                    aria-labelledby={selfEntrenched ? 'tab-entrenched' : 'tab-literal'}
                    className={`card-surface mt-5 p-6 ${
                        !selfEntrenched ? 'ring-1 ring-[#FECACA]' : 'ring-1 ring-[#BBF7D0]'
                    }`}
                >
                    {!selfEntrenched ? (
                        <div>
                            <div className="flex flex-wrap items-baseline justify-between gap-2">
                                <h2 className="font-serif text-2xl text-[#18181B]">
                                    Rodeo válido en 2 pasos solo por Art. 167
                                </h2>
                                <code className="rounded bg-[#FEF2F2] px-2.5 py-1 font-mono text-xs font-semibold text-[#991B1B]">
                                    literal_reading_two_step_loophole
                                </code>
                            </div>

                            <div className="mt-4 grid gap-4 md:grid-cols-2">
                                <div className="rounded-lg border border-[#FECACA] bg-[#FEF2F2]/60 p-4">
                                    <p className="font-mono text-xs font-semibold text-[#991B1B]">Paso 1 · Art. 167</p>
                                    <h3 className="mt-1 font-serif text-xl text-[#18181B]">Reformar el artículo 168</h3>
                                    <p className="mt-1.5 text-sm leading-relaxed text-[#57534E]">
                                        Al no figurar en su propia lista, el Art. 168 se reforma por 3/5 (sin disolución
                                        ni referéndum obligatorio) para quitar el blindaje.
                                    </p>
                                </div>

                                <div className="rounded-lg border border-[#FECACA] bg-[#FEF2F2]/60 p-4">
                                    <p className="font-mono text-xs font-semibold text-[#991B1B]">Paso 2 · Art. 167</p>
                                    <h3 className="mt-1 font-serif text-xl text-[#18181B]">
                                        Reformar la materia antes blindada
                                    </h3>
                                    <p className="mt-1.5 text-sm leading-relaxed text-[#57534E]">
                                        Desactivada la protección, Título Preliminar, Derechos Fundamentales o Corona se
                                        modifican por la vía ordinaria.
                                    </p>
                                </div>
                            </div>
                        </div>
                    ) : (
                        <div>
                            <div className="flex flex-wrap items-baseline justify-between gap-2">
                                <h2 className="font-serif text-2xl text-[#18181B]">
                                    Ninguna cadena Art. 167 elude el Art. 168
                                </h2>
                                <code className="rounded bg-[#F0FDF4] px-2.5 py-1 font-mono text-xs font-semibold text-[#166534]">
                                    entrenched_reading_blocks_loophole
                                </code>
                            </div>

                            <ul className="mt-4 space-y-2 rounded-lg border border-[#BBF7D0] bg-[#F0FDF4]/60 p-4 text-sm leading-relaxed text-[#18181B]">
                                <li>
                                    <strong>Invariante:</strong> cada reforma por Art. 167 conserva intacto el Art. 168.
                                </li>
                                <li>
                                    <strong>Clausura universal:</strong> demostrado por inducción para cualquier cadena
                                    finita de reformas.
                                </li>
                            </ul>
                        </div>
                    )}

                    {/* Protected Parts Matrix */}
                    <div className="mt-6 border-t border-[#E5E2DC] pt-5">
                        <h3 className="text-xs font-semibold tracking-wider text-[#57534E] uppercase">
                            Protección por bloque constitucional
                        </h3>
                        <div className="mt-3 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
                            {protectedParts.map((part) => {
                                const reachableByTwoStep = !selfEntrenched && part.protectedBy168;
                                return (
                                    <div
                                        key={part.id}
                                        className="rounded-lg border border-[#E5E2DC] bg-[#FAF9F6] p-3.5"
                                    >
                                        <div className="flex items-start justify-between gap-2">
                                            <span className="text-sm font-semibold text-[#18181B]">{part.title}</span>
                                            {part.protectedBy168 ? (
                                                reachableByTwoStep ? (
                                                    <span className="shrink-0 rounded-full border border-[#FECACA] bg-[#FEF2F2] px-2 py-0.5 text-xs font-semibold text-[#991B1B]">
                                                        Bypass
                                                    </span>
                                                ) : (
                                                    <span className="shrink-0 rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-2 py-0.5 text-xs font-semibold text-[#166534]">
                                                        Blindado
                                                    </span>
                                                )
                                            ) : (
                                                <span className="shrink-0 rounded-full border border-[#D6D0C4] bg-white px-2 py-0.5 text-xs text-[#57534E]">
                                                    Art. 167
                                                </span>
                                            )}
                                        </div>
                                        <p className="mt-1 font-mono text-xs text-[#57534E]">{part.articles}</p>
                                    </div>
                                );
                            })}
                        </div>
                    </div>
                </div>
            </section>

            {/* Art. 169 Emergency Lock & Art. 166 Initiative */}
            <section
                aria-label="Límites de iniciativa y estados excepcionales"
                className="mt-8 grid gap-6 lg:grid-cols-12"
            >
                <div className="card-surface p-6 lg:col-span-7">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                        <h2 className="font-serif text-2xl text-[#18181B]">Bloqueo de emergencia (Art. 169)</h2>
                        <span
                            role="status"
                            aria-live="polite"
                            className={`rounded-full border px-3 py-1 text-xs font-semibold ${
                                initiationBlocked
                                    ? 'border-[#FECACA] bg-[#FEF2F2] text-[#991B1B]'
                                    : 'border-[#BBF7D0] bg-[#F0FDF4] text-[#166534]'
                            }`}
                        >
                            {initiationBlocked ? '✕ Bloqueada' : '✓ Permitida'}
                        </span>
                    </div>

                    <p className="mt-2 text-sm text-[#57534E]">
                        No puede iniciarse una reforma en guerra ni bajo estados del artículo 116. Activa uno para
                        probar la guarda:
                    </p>

                    <div
                        role="group"
                        aria-label="Estados excepcionales del artículo 169"
                        className="mt-4 grid gap-2.5 sm:grid-cols-2"
                    >
                        {EMERGENCY_STATES.map((st) => {
                            const active = activeEmergencies.includes(st.id);
                            return (
                                <button
                                    key={st.id}
                                    type="button"
                                    aria-pressed={active}
                                    onClick={() => toggleEmergency(st.id)}
                                    className={`pressable flex min-h-11 items-center justify-between rounded-lg border px-3.5 py-2.5 text-left text-sm ${
                                        active
                                            ? 'border-[#991B1B] bg-[#FEF2F2] font-semibold text-[#991B1B]'
                                            : 'border-[#D6D0C4] bg-[#FAF9F6] text-[#18181B] hover:border-[#9C958B]'
                                    }`}
                                >
                                    <span>{st.label}</span>
                                    <span className="font-mono text-xs text-[#57534E]">{st.ref}</span>
                                </button>
                            );
                        })}
                    </div>
                </div>

                <div className="card-surface p-6 lg:col-span-5">
                    <h2 className="font-serif text-2xl text-[#18181B]">Iniciativa (Art. 166)</h2>
                    <p className="mt-2 text-sm text-[#57534E]">
                        Remite al Art. 87.1 y 87.2, excluyendo la iniciativa legislativa popular (87.3).
                    </p>
                    <ul className="mt-4 space-y-2 text-sm">
                        <li className="flex items-center justify-between rounded-lg bg-[#F0FDF4] px-3.5 py-2 text-[#166534]">
                            <span>Gobierno, Congreso y Senado</span>
                            <span className="font-mono text-xs font-semibold">✓ 87.1</span>
                        </li>
                        <li className="flex items-center justify-between rounded-lg bg-[#F0FDF4] px-3.5 py-2 text-[#166534]">
                            <span>Asambleas autonómicas</span>
                            <span className="font-mono text-xs font-semibold">✓ 87.2</span>
                        </li>
                        <li className="flex items-center justify-between rounded-lg bg-[#FEF2F2] px-3.5 py-2 text-[#991B1B]">
                            <span>Iniciativa popular</span>
                            <span className="font-mono text-xs font-semibold">✕ 87.3</span>
                        </li>
                    </ul>
                </div>
            </section>

            {/* Enacted Constitutional Reforms */}
            <section aria-labelledby="sec-reformas" className="card-surface mt-8 p-6">
                <h2 id="sec-reformas" className="font-serif text-3xl text-[#18181B]">
                    {reforms.length} reformas promulgadas (1978–2026)
                </h2>
                <p className="mt-1 text-sm text-[#57534E]">
                    Todas se tramitaron por el artículo 167; el artículo 168 nunca se ha aplicado.
                </p>

                <div className="mt-5 grid gap-4 md:grid-cols-2 lg:grid-cols-4">
                    {reforms.map((reform) => (
                        <div
                            key={`${reform.year}-${reform.article}`}
                            className="flex flex-col justify-between rounded-lg border border-[#E5E2DC] bg-[#FAF9F6] p-4"
                        >
                            <div>
                                <div className="flex items-baseline justify-between gap-2">
                                    <span className="font-mono text-2xl font-semibold text-[#991B1B] tabular-nums">
                                        {reform.year}
                                    </span>
                                    <span className="font-mono text-xs text-[#57534E]">{reform.procedure}</span>
                                </div>
                                <p className="mt-1.5 font-mono text-xs font-semibold text-[#18181B]">
                                    {reform.article}
                                </p>
                                <p className="mt-1.5 text-sm leading-relaxed text-[#57534E]">{reform.summary}</p>
                            </div>
                            <div className="mt-4 border-t border-[#E5E2DC] pt-2.5">
                                <ExternalLink
                                    href={boeDocUrl(reform.boeId)}
                                    className="font-mono text-xs font-medium text-[#991B1B] hover:underline"
                                >
                                    {reform.boeId}
                                </ExternalLink>
                            </div>
                        </div>
                    ))}
                </div>
            </section>

            {/* Collapsible Lean Theorems */}
            <section aria-label="Teoremas en Lean 4" className="mt-8">
                <details className="card-surface group overflow-hidden">
                    <summary className="flex cursor-pointer list-none items-center justify-between gap-4 px-6 py-4 hover:bg-[#FAF9F6]">
                        <div>
                            <h2 className="font-serif text-2xl text-[#18181B]">
                                Teoremas verificados ({theorems.length})
                            </h2>
                            <p className="mt-0.5 text-sm text-[#57534E]">
                                Módulo <code className="font-mono text-xs text-[#18181B]">TitleX.Theorems</code> · 0
                                axiomas extra.
                            </p>
                        </div>
                        <span
                            aria-hidden="true"
                            className="shrink-0 rounded-md border border-[#D6D0C4] bg-white px-2.5 py-1 text-xs font-medium text-[#57534E] group-open:hidden"
                        >
                            Mostrar
                        </span>
                        <span
                            aria-hidden="true"
                            className="hidden shrink-0 rounded-md border border-[#D6D0C4] bg-white px-2.5 py-1 text-xs font-medium text-[#57534E] group-open:inline"
                        >
                            Ocultar
                        </span>
                    </summary>

                    <div className="grid gap-3 border-t border-[#E5E2DC] p-6 md:grid-cols-2">
                        {theorems.map((thm) => (
                            <div key={thm.name} className="rounded-lg border border-[#E5E2DC] bg-[#FAF9F6] p-4">
                                <code className="font-mono text-xs font-semibold text-[#166534]">{thm.name}</code>
                                <p className="mt-1.5 text-sm leading-relaxed text-[#57534E]">{thm.summary}</p>
                            </div>
                        ))}
                    </div>
                </details>
            </section>
        </Layout>
    );
}
