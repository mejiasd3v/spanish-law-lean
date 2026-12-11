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
            {/* Header */}
            <header className="border-b border-[#E4E4DF] pb-8">
                <div className="flex flex-wrap items-center gap-3 text-xs">
                    <span className="font-mono font-semibold text-[#1B3B6F] uppercase">
                        Constitución Española · Título X
                    </span>
                    <ExternalLink
                        href={boeActUrl(CE_BOE_ID, 'tx')}
                        className="font-mono text-[#4B5563] underline decoration-[#CDD2DA] underline-offset-4 hover:text-[#1B3B6F]"
                    >
                        Arts. 166-169 CE
                    </ExternalLink>
                </div>

                <h1 className="mt-3 font-serif text-4xl font-medium tracking-tight text-[#111827] sm:text-5xl">
                    La laguna de Gödel del Título X
                </h1>
                <p className="mt-3 max-w-2xl text-base leading-relaxed text-[#4B5563]">
                    El artículo 168 exige el procedimiento agravado para blindar ciertos títulos, pero{' '}
                    <strong className="font-semibold text-[#111827]">no se menciona a sí mismo</strong>. Compara ambas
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
                                ? 'border-[#A61C1C] bg-[#FCEAEA] ring-1 ring-[#A61C1C]'
                                : 'border-[#D5D8DE] bg-white hover:border-[#9CA3AF]'
                        }`}
                    >
                        <div className="flex items-center justify-between gap-2">
                            <span className="font-serif text-2xl font-medium text-[#111827]">Lectura literal</span>
                            <span className="rounded-full border border-[#F5C2C2] bg-white px-2.5 py-0.5 font-mono text-xs font-semibold text-[#A61C1C]">
                                Bypass 2 pasos
                            </span>
                        </div>
                        <p className="mt-1.5 text-sm leading-relaxed text-[#4B5563]">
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
                                ? 'border-[#116149] bg-[#E6F4EF] ring-1 ring-[#116149]'
                                : 'border-[#D5D8DE] bg-white hover:border-[#9CA3AF]'
                        }`}
                    >
                        <div className="flex items-center justify-between gap-2">
                            <span className="font-serif text-2xl font-medium text-[#111827]">
                                Lectura autorreferencial
                            </span>
                            <span className="rounded-full border border-[#B4DEC9] bg-white px-2.5 py-0.5 font-mono text-xs font-semibold text-[#116149]">
                                Blindaje total
                            </span>
                        </div>
                        <p className="mt-1.5 text-sm leading-relaxed text-[#4B5563]">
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
                        !selfEntrenched ? 'ring-1 ring-[#F5C2C2]' : 'ring-1 ring-[#B4DEC9]'
                    }`}
                >
                    {!selfEntrenched ? (
                        <div>
                            <div className="flex flex-wrap items-baseline justify-between gap-2">
                                <h2 className="font-serif text-2xl font-medium text-[#111827]">
                                    Rodeo válido en 2 pasos solo por Art. 167
                                </h2>
                                <code className="rounded bg-[#FCEAEA] px-2.5 py-1 font-mono text-xs font-semibold text-[#A61C1C]">
                                    literal_reading_two_step_loophole
                                </code>
                            </div>

                            <div className="mt-4 grid gap-4 md:grid-cols-2">
                                <div className="rounded-lg border border-[#F5C2C2] bg-[#FCEAEA]/60 p-4">
                                    <p className="font-mono text-xs font-semibold text-[#A61C1C]">Paso 1 · Art. 167</p>
                                    <h3 className="mt-1 font-serif text-xl font-medium text-[#111827]">
                                        Reformar el artículo 168
                                    </h3>
                                    <p className="mt-1.5 text-sm leading-relaxed text-[#4B5563]">
                                        Al no figurar en su propia lista, el Art. 168 se reforma por 3/5 (sin disolución
                                        ni referéndum obligatorio) para quitar el blindaje.
                                    </p>
                                </div>

                                <div className="rounded-lg border border-[#F5C2C2] bg-[#FCEAEA]/60 p-4">
                                    <p className="font-mono text-xs font-semibold text-[#A61C1C]">Paso 2 · Art. 167</p>
                                    <h3 className="mt-1 font-serif text-xl font-medium text-[#111827]">
                                        Reformar la materia antes blindada
                                    </h3>
                                    <p className="mt-1.5 text-sm leading-relaxed text-[#4B5563]">
                                        Desactivada la protección, Título Preliminar, Derechos Fundamentales o Corona se
                                        modifican por la vía ordinaria.
                                    </p>
                                </div>
                            </div>
                        </div>
                    ) : (
                        <div>
                            <div className="flex flex-wrap items-baseline justify-between gap-2">
                                <h2 className="font-serif text-2xl font-medium text-[#111827]">
                                    Ninguna cadena Art. 167 elude el Art. 168
                                </h2>
                                <code className="rounded bg-[#E6F4EF] px-2.5 py-1 font-mono text-xs font-semibold text-[#116149]">
                                    entrenched_reading_blocks_loophole
                                </code>
                            </div>

                            <ul className="mt-4 space-y-2 rounded-lg border border-[#B4DEC9] bg-[#E6F4EF]/60 p-4 text-sm leading-relaxed text-[#111827]">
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
                    <div className="mt-6 border-t border-[#E4E4DF] pt-5">
                        <h3 className="text-xs font-semibold tracking-wider text-[#4B5563] uppercase">
                            Protección por bloque constitucional
                        </h3>
                        <div className="mt-3 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
                            {protectedParts.map((part) => {
                                const reachableByTwoStep = !selfEntrenched && part.protectedBy168;
                                return (
                                    <div
                                        key={part.id}
                                        className="rounded-lg border border-[#E4E4DF] bg-[#F7F7F5] p-3.5"
                                    >
                                        <div className="flex items-start justify-between gap-2">
                                            <span className="text-sm font-semibold text-[#111827]">{part.title}</span>
                                            {part.protectedBy168 ? (
                                                reachableByTwoStep ? (
                                                    <span className="shrink-0 rounded-full border border-[#F5C2C2] bg-[#FCEAEA] px-2 py-0.5 text-xs font-semibold text-[#A61C1C]">
                                                        Bypass
                                                    </span>
                                                ) : (
                                                    <span className="shrink-0 rounded-full border border-[#B4DEC9] bg-[#E6F4EF] px-2 py-0.5 text-xs font-semibold text-[#116149]">
                                                        Blindado
                                                    </span>
                                                )
                                            ) : (
                                                <span className="shrink-0 rounded-full border border-[#D5D8DE] bg-white px-2 py-0.5 text-xs text-[#4B5563]">
                                                    Art. 167
                                                </span>
                                            )}
                                        </div>
                                        <p className="mt-1 font-mono text-xs text-[#4B5563]">{part.articles}</p>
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
                        <h2 className="font-serif text-2xl font-medium text-[#111827]">
                            Bloqueo de emergencia (Art. 169)
                        </h2>
                        <span
                            role="status"
                            aria-live="polite"
                            className={`rounded-full border px-3 py-1 text-xs font-semibold ${
                                initiationBlocked
                                    ? 'border-[#F5C2C2] bg-[#FCEAEA] text-[#A61C1C]'
                                    : 'border-[#B4DEC9] bg-[#E6F4EF] text-[#116149]'
                            }`}
                        >
                            {initiationBlocked ? '✕ Bloqueada' : '✓ Permitida'}
                        </span>
                    </div>

                    <p className="mt-2 text-sm text-[#4B5563]">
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
                                            ? 'border-[#A61C1C] bg-[#FCEAEA] font-semibold text-[#A61C1C]'
                                            : 'border-[#D5D8DE] bg-[#F7F7F5] text-[#111827] hover:border-[#9CA3AF]'
                                    }`}
                                >
                                    <span>{st.label}</span>
                                    <span className="font-mono text-xs text-[#4B5563]">{st.ref}</span>
                                </button>
                            );
                        })}
                    </div>
                </div>

                <div className="card-surface p-6 lg:col-span-5">
                    <h2 className="font-serif text-2xl font-medium text-[#111827]">Iniciativa (Art. 166)</h2>
                    <p className="mt-2 text-sm text-[#4B5563]">
                        Remite al Art. 87.1 y 87.2, excluyendo la iniciativa legislativa popular (87.3).
                    </p>
                    <ul className="mt-4 space-y-2 text-sm">
                        <li className="flex items-center justify-between rounded-lg bg-[#E6F4EF] px-3.5 py-2 text-[#116149]">
                            <span>Gobierno, Congreso y Senado</span>
                            <span className="font-mono text-xs font-semibold">✓ 87.1</span>
                        </li>
                        <li className="flex items-center justify-between rounded-lg bg-[#E6F4EF] px-3.5 py-2 text-[#116149]">
                            <span>Asambleas autonómicas</span>
                            <span className="font-mono text-xs font-semibold">✓ 87.2</span>
                        </li>
                        <li className="flex items-center justify-between rounded-lg bg-[#FCEAEA] px-3.5 py-2 text-[#A61C1C]">
                            <span>Iniciativa popular</span>
                            <span className="font-mono text-xs font-semibold">✕ 87.3</span>
                        </li>
                    </ul>
                </div>
            </section>

            {/* Enacted Constitutional Reforms */}
            <section aria-labelledby="sec-reformas" className="card-surface mt-8 p-6">
                <h2 id="sec-reformas" className="font-serif text-3xl font-medium text-[#111827]">
                    {reforms.length} reformas promulgadas (1978-2026)
                </h2>
                <p className="mt-1 text-sm text-[#4B5563]">
                    Todas se tramitaron por el artículo 167; el artículo 168 nunca se ha aplicado.
                </p>

                <div className="mt-5 grid gap-4 md:grid-cols-2 lg:grid-cols-4">
                    {reforms.map((reform) => (
                        <div
                            key={`${reform.year}-${reform.article}`}
                            className="flex flex-col justify-between rounded-lg border border-[#E4E4DF] bg-[#F7F7F5] p-4"
                        >
                            <div>
                                <div className="flex items-baseline justify-between gap-2">
                                    <span className="font-mono text-2xl font-semibold text-[#1B3B6F] tabular-nums">
                                        {reform.year}
                                    </span>
                                    <span className="font-mono text-xs text-[#4B5563]">{reform.procedure}</span>
                                </div>
                                <p className="mt-1.5 font-mono text-xs font-semibold text-[#111827]">
                                    {reform.article}
                                </p>
                                <p className="mt-1.5 text-sm leading-relaxed text-[#4B5563]">{reform.summary}</p>
                            </div>
                            <div className="mt-4 border-t border-[#E4E4DF] pt-2.5">
                                <ExternalLink
                                    href={boeDocUrl(reform.boeId)}
                                    className="font-mono text-xs font-medium text-[#1B3B6F] hover:underline"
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
                    <summary className="flex cursor-pointer list-none items-center justify-between gap-4 px-6 py-4 hover:bg-[#F7F7F5]">
                        <div>
                            <h2 className="font-serif text-2xl font-medium text-[#111827]">
                                Teoremas verificados ({theorems.length})
                            </h2>
                            <p className="mt-0.5 text-sm text-[#4B5563]">
                                Módulo <code className="font-mono text-xs text-[#111827]">TitleX.Theorems</code> · sin{' '}
                                <code className="font-mono text-xs">sorry</code> ni axiomas propios.
                            </p>
                        </div>
                        <span
                            aria-hidden="true"
                            className="shrink-0 rounded-md border border-[#D5D8DE] bg-white px-2.5 py-1 text-xs font-medium text-[#4B5563] group-open:hidden"
                        >
                            Mostrar
                        </span>
                        <span
                            aria-hidden="true"
                            className="hidden shrink-0 rounded-md border border-[#D5D8DE] bg-white px-2.5 py-1 text-xs font-medium text-[#4B5563] group-open:inline"
                        >
                            Ocultar
                        </span>
                    </summary>

                    <div className="grid gap-3 border-t border-[#E4E4DF] p-6 md:grid-cols-2">
                        {theorems.map((thm) => (
                            <div key={thm.name} className="rounded-lg border border-[#E4E4DF] bg-[#F7F7F5] p-4">
                                <code className="font-mono text-xs font-semibold text-[#116149]">{thm.name}</code>
                                <p className="mt-1.5 text-sm leading-relaxed text-[#4B5563]">{thm.summary}</p>
                                <p className="mt-2 text-xs text-[#4B5563]">
                                    Axiomas: <span className="font-mono">{thm.axioms}</span>
                                </p>
                            </div>
                        ))}
                    </div>
                </details>
            </section>
        </Layout>
    );
}
