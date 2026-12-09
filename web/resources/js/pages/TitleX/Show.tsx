import { Head } from '@inertiajs/react';
import { useState } from 'react';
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

    const initiationBlocked = activeEmergencies.length > 0;

    return (
        <Layout>
            <Head title="Título X de la Constitución (Arts. 166–169) · Derecho Español en Lean 4" />

            {/* Editorial Header */}
            <header className="border-b border-[#E5E2DC] pb-8">
                <div className="flex flex-wrap items-center gap-2">
                    <span className="rounded-full border border-[#FECACA] bg-[#FEF2F2] px-3 py-0.5 font-mono text-[11px] font-semibold tracking-wider text-[#991B1B] uppercase">
                        Constitución Española · Título X
                    </span>
                    <a
                        href={boeActUrl(CE_BOE_ID, 'tx')}
                        target="_blank"
                        rel="noreferrer"
                        className="font-mono text-xs text-[#52525B] underline decoration-[#E5E2DC] underline-offset-4 hover:text-[#991B1B]"
                    >
                        Arts. 166–169 CE ({CE_BOE_ID}) ↗
                    </a>
                </div>

                <h1 className="mt-3 font-serif text-4xl tracking-tight text-[#18181B] sm:text-5xl">
                    La laguna de Gödel de la Constitución Española
                </h1>
                <p className="mt-3 max-w-3xl text-base leading-relaxed text-[#52525B]">
                    El artículo 168 CE protege mediante procedimiento agravado el Título Preliminar, los Derechos
                    Fundamentales (Cap. II, Sec. 1.ª del Título I) y la Corona (Título II), pero{' '}
                    <strong className="font-semibold text-[#18181B]">no se menciona expresamente a sí mismo</strong>.
                    Formalizamos ambas lecturas jurídicas en Lean 4 con cero axiomas adicionales.
                </p>
            </header>

            {/* Interactive Reading Mode Toggle */}
            <section className="mt-8">
                <div className="grid gap-3 md:grid-cols-2">
                    <button
                        type="button"
                        onClick={() => setSelfEntrenched(false)}
                        className={`rounded-lg border p-5 text-left transition ${
                            !selfEntrenched
                                ? 'border-[#991B1B] bg-[#FEF2F2] ring-1 ring-[#991B1B]'
                                : 'border-[#E5E2DC] bg-white hover:border-[#D4D0C8]'
                        }`}
                    >
                        <div className="flex items-center justify-between gap-2">
                            <span className="font-mono text-xs font-semibold text-[#991B1B]">
                                selfEntrenched = false
                            </span>
                            <span className="rounded-full border border-[#FECACA] bg-white px-2.5 py-0.5 font-mono text-[10px] font-semibold text-[#991B1B]">
                                Rodeo en 2 pasos
                            </span>
                        </div>
                        <h2 className="mt-2 font-serif text-2xl text-[#18181B]">Lectura literal</h2>
                        <p className="mt-1 text-xs leading-relaxed text-[#52525B]">
                            El Art. 168 solo blinda literalmente los títulos que enumera. Al no auto-protegerse, el Art.
                            168 es reformable por la vía ordinaria del Art. 167.
                        </p>
                    </button>

                    <button
                        type="button"
                        onClick={() => setSelfEntrenched(true)}
                        className={`rounded-lg border p-5 text-left transition ${
                            selfEntrenched
                                ? 'border-[#15803D] bg-[#F0FDF4] ring-1 ring-[#15803D]'
                                : 'border-[#E5E2DC] bg-white hover:border-[#D4D0C8]'
                        }`}
                    >
                        <div className="flex items-center justify-between gap-2">
                            <span className="font-mono text-xs font-semibold text-[#15803D]">
                                selfEntrenched = true
                            </span>
                            <span className="rounded-full border border-[#BBF7D0] bg-white px-2.5 py-0.5 font-mono text-[10px] font-semibold text-[#15803D]">
                                Teorema universal
                            </span>
                        </div>
                        <h2 className="mt-2 font-serif text-2xl text-[#18181B]">Lectura autorreferencial</h2>
                        <p className="mt-1 text-xs leading-relaxed text-[#52525B]">
                            El Art. 168 se considera implícitamente protegido por sí mismo (doctrina constitucional
                            mayoritaria). Ninguna cadena finita de reformas por Art. 167 puede eludirlo.
                        </p>
                    </button>
                </div>

                {/* Live Formal Proof Visualization */}
                <div
                    className={`mt-5 rounded-lg border p-6 ${
                        !selfEntrenched ? 'border-[#FECACA] bg-white' : 'border-[#BBF7D0] bg-white'
                    }`}
                >
                    {!selfEntrenched ? (
                        <div>
                            <div className="flex flex-wrap items-center justify-between gap-2">
                                <div>
                                    <p className="font-mono text-[11px] font-semibold tracking-wider text-[#991B1B] uppercase">
                                        Demostración constructiva · Rodeo en dos pasos
                                    </p>
                                    <h3 className="mt-1 font-serif text-2xl text-[#18181B]">
                                        Cadena válida de reformas por Art. 167 sin disolución ni referéndum obligatorio
                                    </h3>
                                </div>
                                <code className="rounded bg-[#FEF2F2] px-2.5 py-1 font-mono text-xs text-[#991B1B]">
                                    twoStepBypass_valid
                                </code>
                            </div>

                            <div className="mt-5 grid gap-4 md:grid-cols-2">
                                <div className="rounded-md border border-[#FECACA] bg-[#FEF2F2]/50 p-4">
                                    <span className="font-mono text-[11px] font-semibold text-[#991B1B] uppercase">
                                        Paso 1 · Art. 167 (ordinario)
                                    </span>
                                    <h4 className="mt-1.5 font-serif text-xl text-[#18181B]">
                                        Reformar el propio artículo 168 CE
                                    </h4>
                                    <p className="mt-1.5 text-xs leading-relaxed text-[#52525B]">
                                        Dado que el Art. 168 no figura en su propia lista de materias protegidas, se
                                        modifica mediante mayoría de 3/5 del Congreso y Senado (o 2/3 Congreso + mayoría
                                        absoluta Senado), suprimiendo el blindaje del título objetivo.
                                    </p>
                                    <div className="mt-3 flex flex-wrap gap-1.5 font-mono text-[10px] text-[#991B1B]">
                                        <span className="rounded bg-white px-2 py-0.5 ring-1 ring-[#FECACA]">
                                            Sin disolución de Cortes
                                        </span>
                                        <span className="rounded bg-white px-2 py-0.5 ring-1 ring-[#FECACA]">
                                            Referéndum solo si lo pide 1/10
                                        </span>
                                    </div>
                                </div>

                                <div className="rounded-md border border-[#FECACA] bg-[#FEF2F2]/50 p-4">
                                    <span className="font-mono text-[11px] font-semibold text-[#991B1B] uppercase">
                                        Paso 2 · Art. 167 (ordinario)
                                    </span>
                                    <h4 className="mt-1.5 font-serif text-xl text-[#18181B]">
                                        Reformar Título Preliminar, Derechos o Corona
                                    </h4>
                                    <p className="mt-1.5 text-xs leading-relaxed text-[#52525B]">
                                        Una vez desactivada la cláusula de agravación en el Paso 1, cualquier reforma
                                        sobre los títulos antes blindados pasa a tramitarse por el cauce ordinario del
                                        Art. 167, evitando la doble aprobación por 2/3, las elecciones y el referéndum
                                        preceptivo.
                                    </p>
                                    <div className="mt-3 flex flex-wrap gap-1.5 font-mono text-[10px] text-[#991B1B]">
                                        <span className="rounded bg-white px-2 py-0.5 ring-1 ring-[#FECACA]">
                                            Bypass formalmente válido en Lean
                                        </span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    ) : (
                        <div>
                            <div className="flex flex-wrap items-center justify-between gap-2">
                                <div>
                                    <p className="font-mono text-[11px] font-semibold tracking-wider text-[#15803D] uppercase">
                                        Teorema universal · Inducción sobre cadenas arbitrarias
                                    </p>
                                    <h3 className="mt-1 font-serif text-2xl text-[#18181B]">
                                        Imposibilidad absoluta de eludir el Art. 168 por cualquier cadena Art. 167
                                    </h3>
                                </div>
                                <code className="rounded bg-[#F0FDF4] px-2.5 py-1 font-mono text-xs text-[#15803D]">
                                    no_art167_chain_bypasses_168
                                </code>
                            </div>

                            <div className="mt-4 rounded-md border border-[#BBF7D0] bg-[#F0FDF4]/60 p-4 text-sm leading-relaxed text-[#18181B]">
                                <p>
                                    Bajo <code className="font-mono text-xs text-[#15803D]">selfEntrenched = true</code>
                                    , el predicado de autorización exige el procedimiento agravado del Art. 168 para
                                    modificar tanto las materias enumeradas como el propio Art. 168. Por inducción sobre
                                    la longitud de cualquier secuencia finita de reformas{' '}
                                    <code className="font-mono text-xs">r₁, r₂, …, rₙ</code>:
                                </p>
                                <ul className="mt-3 space-y-1.5 text-xs text-[#52525B]">
                                    <li>
                                        • <strong>Invariante de estado:</strong> toda reforma válida vía Art. 167
                                        preserva intacta la cláusula de protección del Art. 168.
                                    </li>
                                    <li>
                                        • <strong>Clausura universal:</strong> ninguna cadena de 2, 10 ni <em>n</em>{' '}
                                        pasos vía Art. 167 puede alcanzar Título Preliminar, Derechos Fundamentales ni
                                        la Corona.
                                    </li>
                                    <li>
                                        • <strong>Verificación sin axiomas:</strong> comprobado directamente en el
                                        núcleo de Lean 4 (<code className="font-mono">0 sorry</code>).
                                    </li>
                                </ul>
                            </div>
                        </div>
                    )}

                    {/* Protected Parts Matrix */}
                    <div className="mt-6 border-t border-[#E5E2DC] pt-5">
                        <h4 className="font-mono text-[11px] font-semibold tracking-wider text-[#52525B] uppercase">
                            Estado de blindaje por bloque constitucional
                        </h4>
                        <div className="mt-3 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
                            {protectedParts.map((part) => {
                                const reachableByTwoStep = !selfEntrenched && part.protectedBy168;
                                return (
                                    <div
                                        key={part.id}
                                        className="rounded-md border border-[#E5E2DC] bg-[#FAF9F6] p-3.5"
                                    >
                                        <div className="flex items-start justify-between gap-2">
                                            <span className="text-sm font-semibold text-[#18181B]">{part.title}</span>
                                            {part.protectedBy168 ? (
                                                reachableByTwoStep ? (
                                                    <span className="shrink-0 rounded-full border border-[#FECACA] bg-[#FEF2F2] px-2 py-0.5 font-mono text-[10px] font-semibold text-[#991B1B]">
                                                        Bypass 2 pasos
                                                    </span>
                                                ) : (
                                                    <span className="shrink-0 rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-2 py-0.5 font-mono text-[10px] font-semibold text-[#15803D]">
                                                        Blindado 168
                                                    </span>
                                                )
                                            ) : (
                                                <span className="shrink-0 rounded-full border border-[#E5E2DC] bg-white px-2 py-0.5 font-mono text-[10px] text-[#52525B]">
                                                    Art. 167
                                                </span>
                                            )}
                                        </div>
                                        <p className="mt-1 font-mono text-[11px] text-[#71717A]">{part.articles}</p>
                                    </div>
                                );
                            })}
                        </div>
                    </div>
                </div>
            </section>

            {/* Art. 169 Emergency Lock & Art. 166 Initiative */}
            <section className="mt-8 grid gap-6 lg:grid-cols-12">
                <div className="rounded-lg border border-[#E5E2DC] bg-white p-6 lg:col-span-7">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                        <div>
                            <p className="font-mono text-[11px] font-semibold tracking-wider text-[#991B1B] uppercase">
                                Cláusula de bloqueo · Art. 169 CE
                            </p>
                            <h2 className="mt-1 font-serif text-2xl text-[#18181B]">
                                Prohibición de iniciar reforma en estados excepcionales
                            </h2>
                        </div>
                        <span
                            className={`rounded-full border px-3 py-1 font-mono text-xs font-semibold ${
                                initiationBlocked
                                    ? 'border-[#FECACA] bg-[#FEF2F2] text-[#991B1B]'
                                    : 'border-[#BBF7D0] bg-[#F0FDF4] text-[#15803D]'
                            }`}
                        >
                            {initiationBlocked ? 'Iniciativa BLOQUEADA' : 'Iniciativa permitida'}
                        </span>
                    </div>

                    <p className="mt-2 text-xs leading-relaxed text-[#52525B]">
                        «No podrá iniciarse la reforma constitucional en tiempo de guerra o de vigencia de alguno de los
                        estados previstos en el artículo 116.» Activa cualquiera de los estados para verificar la guarda
                        formal:
                    </p>

                    <div className="mt-4 grid gap-2.5 sm:grid-cols-2">
                        {EMERGENCY_STATES.map((st) => {
                            const active = activeEmergencies.includes(st.id);
                            return (
                                <button
                                    key={st.id}
                                    type="button"
                                    onClick={() => toggleEmergency(st.id)}
                                    className={`flex items-center justify-between rounded-md border px-3.5 py-2.5 text-left text-xs transition ${
                                        active
                                            ? 'border-[#991B1B] bg-[#FEF2F2] font-semibold text-[#991B1B]'
                                            : 'border-[#E5E2DC] bg-[#FAF9F6] text-[#18181B] hover:border-[#D4D0C8]'
                                    }`}
                                >
                                    <span>{st.label}</span>
                                    <span className="font-mono text-[10px] opacity-80">{st.ref}</span>
                                </button>
                            );
                        })}
                    </div>
                </div>

                <div className="rounded-lg border border-[#E5E2DC] bg-white p-6 lg:col-span-5">
                    <p className="font-mono text-[11px] font-semibold tracking-wider text-[#1E3A5F] uppercase">
                        Legitimación activa · Art. 166 CE
                    </p>
                    <h2 className="mt-1 font-serif text-2xl text-[#18181B]">
                        Exclusión de la iniciativa legislativa popular
                    </h2>
                    <p className="mt-2 text-xs leading-relaxed text-[#52525B]">
                        El artículo 166 remite únicamente a los apartados 1 y 2 del artículo 87 CE, excluyendo
                        expresamente el apartado 3 (iniciativa popular con 500.000 firmas).
                    </p>
                    <ul className="mt-4 space-y-2 text-xs">
                        <li className="flex items-center justify-between rounded bg-[#F0FDF4] px-3 py-1.5 text-[#15803D]">
                            <span>Gobierno, Congreso y Senado</span>
                            <span className="font-mono font-semibold">Art. 87.1 · Sí</span>
                        </li>
                        <li className="flex items-center justify-between rounded bg-[#F0FDF4] px-3 py-1.5 text-[#15803D]">
                            <span>Asambleas de CC.AA.</span>
                            <span className="font-mono font-semibold">Art. 87.2 · Sí</span>
                        </li>
                        <li className="flex items-center justify-between rounded bg-[#FEF2F2] px-3 py-1.5 text-[#991B1B]">
                            <span>Iniciativa legislativa popular</span>
                            <span className="font-mono font-semibold">Art. 87.3 · Excluida</span>
                        </li>
                    </ul>
                </div>
            </section>

            {/* Enacted Constitutional Reforms Timeline */}
            <section className="mt-10 rounded-lg border border-[#E5E2DC] bg-white p-6">
                <p className="font-mono text-[11px] tracking-wider text-[#991B1B] uppercase">
                    Historia constitucional · 1978–2026
                </p>
                <h2 className="mt-1 font-serif text-3xl text-[#18181B]">
                    Las {reforms.length} reformas constitucionales promulgadas
                </h2>
                <p className="mt-1 text-sm text-[#52525B]">
                    Todas se tramitaron por el procedimiento ordinario del artículo 167 CE; el artículo 168 nunca ha
                    sido activado.
                </p>

                <div className="mt-6 grid gap-4 md:grid-cols-2 lg:grid-cols-4">
                    {reforms.map((reform) => (
                        <div
                            key={`${reform.year}-${reform.article}`}
                            className="flex flex-col justify-between rounded-md border border-[#E5E2DC] bg-[#FAF9F6] p-4"
                        >
                            <div>
                                <div className="flex items-center justify-between gap-2">
                                    <span className="font-mono text-2xl font-semibold text-[#991B1B] tabular-nums">
                                        {reform.year}
                                    </span>
                                    <span className="rounded-full border border-[#E5E2DC] bg-white px-2 py-0.5 font-mono text-[10px] font-medium text-[#52525B]">
                                        {reform.procedure}
                                    </span>
                                </div>
                                <p className="mt-2 font-mono text-xs font-semibold text-[#18181B]">{reform.article}</p>
                                <p className="mt-1.5 text-xs leading-relaxed text-[#52525B]">{reform.summary}</p>
                            </div>
                            <div className="mt-4 border-t border-[#E5E2DC]/80 pt-2.5">
                                <a
                                    href={boeDocUrl(reform.boeId)}
                                    target="_blank"
                                    rel="noreferrer"
                                    className="font-mono text-[11px] font-medium text-[#991B1B] hover:underline"
                                >
                                    {reform.boeId} ↗
                                </a>
                            </div>
                        </div>
                    ))}
                </div>
            </section>

            {/* Lean Theorems */}
            <section className="mt-10 rounded-lg border border-[#E5E2DC] bg-white p-6">
                <p className="font-mono text-[11px] font-semibold tracking-wider text-[#15803D] uppercase">
                    Teoremas formales · Módulo TitleX
                </p>
                <h2 className="mt-1 font-serif text-3xl text-[#18181B]">Pruebas verificadas en Lean 4</h2>
                <div className="mt-5 grid gap-4 md:grid-cols-2">
                    {theorems.map((thm) => (
                        <div key={thm.name} className="rounded-md border border-[#E5E2DC] bg-[#FAF9F6] p-4">
                            <div className="flex flex-wrap items-center justify-between gap-2">
                                <code className="font-mono text-xs font-semibold text-[#18181B]">{thm.name}</code>
                                <span className="rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-2 py-0.5 font-mono text-[10px] font-medium text-[#15803D]">
                                    {thm.axioms}
                                </span>
                            </div>
                            <p className="mt-1 font-mono text-[11px] text-[#71717A]">{thm.module}</p>
                            <p className="mt-2 text-xs leading-relaxed text-[#52525B]">{thm.summary}</p>
                        </div>
                    ))}
                </div>
            </section>
        </Layout>
    );
}
