import { Head, Link } from '@inertiajs/react';
import { useMemo, useState } from 'react';
import Layout from '../components/Layout';
import {
    boeActUrl,
    FAMILY_COLORS,
    formatInt,
    formatProvisionKey,
    labelForCategory,
    labelForFamily,
    labelForKind,
} from '../lib/format';
import type { CalculatorMeta, CorpusLaw, Fault, Summary } from '../types';

interface HomeProps {
    summary: Summary;
    corpus: CorpusLaw[];
    featuredFaults: Fault[];
    calculators: CalculatorMeta[];
}

const CATEGORIES = ['all', 'constitucion', 'codigos', 'fiscal', 'derogado'] as const;

export default function Home({ summary, corpus, featuredFaults, calculators }: HomeProps) {
    const [activeCategory, setActiveCategory] = useState<string>('all');
    const [corpusQuery, setCorpusQuery] = useState('');

    const categoryCounts = useMemo(() => {
        const counts: Record<string, number> = { all: corpus.length };
        for (const law of corpus) {
            counts[law.category] = (counts[law.category] ?? 0) + 1;
        }
        return counts;
    }, [corpus]);

    const filteredCorpus = useMemo(() => {
        const q = corpusQuery.trim().toLowerCase();
        return corpus.filter((law) => {
            if (activeCategory !== 'all' && law.category !== activeCategory) return false;
            if (!q) return true;
            return (
                law.code.toLowerCase().includes(q) ||
                law.name.toLowerCase().includes(q) ||
                law.boe_id.toLowerCase().includes(q)
            );
        });
    }, [corpus, activeCategory, corpusQuery]);

    const liveCalcCount = useMemo(() => calculators.filter((c) => c.status === 'live').length, [calculators]);

    return (
        <Layout>
            <Head title="Derecho Español en Lean 4 — Verificación formal del BOE" />

            {/* Editorial Hero */}
            <section className="border-b border-[#E5E2DC] pb-10">
                <div className="flex flex-wrap items-center gap-2">
                    <span className="inline-flex items-center rounded-full border border-[#FECACA] bg-[#FEF2F2] px-3 py-0.5 font-mono text-[11px] font-semibold tracking-wider text-[#991B1B] uppercase">
                        Investigación formal · BOE Open Data
                    </span>
                    <span className="inline-flex items-center rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-3 py-0.5 font-mono text-[11px] font-medium text-[#15803D]">
                        86 archivos Lean · 0 sorry
                    </span>
                </div>

                <div className="mt-5 grid gap-8 lg:grid-cols-12 lg:items-end">
                    <div className="lg:col-span-8">
                        <h1 className="font-serif text-4xl leading-[1.08] tracking-tight text-[#18181B] sm:text-5xl lg:text-[3.5rem]">
                            El ordenamiento jurídico español, verificado por el núcleo de{' '}
                            <span className="italic text-[#991B1B]">Lean 4</span>.
                        </h1>
                        <p className="mt-4 max-w-2xl text-base leading-relaxed text-[#52525B] sm:text-lg">
                            Formalización íntegra de 32 normas troncales y tributarias del Boletín Oficial del Estado:
                            auditoría mecánica de remisiones rotas, numeraciones duplicadas, normas anuladas por el
                            Tribunal Constitucional, aritmética del IRPF verificada al céntimo y análisis constitucional
                            del Título X.
                        </p>
                    </div>

                    <div className="flex flex-wrap gap-3 lg:col-span-4 lg:justify-end">
                        <Link
                            href="/errores"
                            className="inline-flex items-center gap-2 rounded-md bg-[#991B1B] px-4 py-2.5 text-sm font-medium text-white shadow-2xs transition hover:bg-[#7F1D1D]"
                        >
                            Explorar {formatInt(summary.faults_total)} fallos
                            <span aria-hidden="true">→</span>
                        </Link>
                        <Link
                            href="/calculadoras/irpf"
                            className="inline-flex items-center gap-2 rounded-md border border-[#E5E2DC] bg-white px-4 py-2.5 text-sm font-medium text-[#18181B] transition hover:border-[#D4D0C8] hover:bg-[#F4F1EA]/60"
                        >
                            Calculadora IRPF
                        </Link>
                    </div>
                </div>

                {/* Verified KPI Strip */}
                <div className="mt-8 grid grid-cols-2 divide-y divide-[#E5E2DC] overflow-hidden rounded-lg border border-[#E5E2DC] bg-white sm:grid-cols-3 lg:grid-cols-5 lg:divide-x lg:divide-y-0">
                    <div className="p-4 sm:p-5">
                        <p className="font-mono text-[11px] tracking-wider text-[#52525B] uppercase">Leyes modeladas</p>
                        <p className="mt-1.5 font-mono text-2xl font-semibold text-[#18181B] tabular-nums">
                            {formatInt(summary.laws_modelled)}
                        </p>
                        <p className="mt-1 text-xs text-[#71717A]">
                            {formatInt(summary.laws_in_scope)} en vigor ·{' '}
                            {summary.laws_modelled - summary.laws_in_scope} derogadas
                        </p>
                    </div>

                    <div className="p-4 sm:p-5">
                        <p className="font-mono text-[11px] tracking-wider text-[#52525B] uppercase">Preceptos</p>
                        <p className="mt-1.5 font-mono text-2xl font-semibold text-[#18181B] tabular-nums">
                            {formatInt(summary.provisions_total)}
                        </p>
                        <p className="mt-1 text-xs text-[#71717A]">
                            {formatInt(summary.subdivisions_total)} subdivisiones
                        </p>
                    </div>

                    <div className="p-4 sm:p-5">
                        <p className="font-mono text-[11px] tracking-wider text-[#52525B] uppercase">Refs. probadas</p>
                        <p className="mt-1.5 font-mono text-2xl font-semibold text-[#15803D] tabular-nums">
                            {formatInt(summary.valid_refs_proved)}
                        </p>
                        <p className="mt-1 text-xs text-[#71717A]">Resolución verificada en BOE</p>
                    </div>

                    <div className="p-4 sm:p-5">
                        <p className="font-mono text-[11px] tracking-wider text-[#52525B] uppercase">
                            Fallos catalogados
                        </p>
                        <p className="mt-1.5 font-mono text-2xl font-semibold text-[#991B1B] tabular-nums">
                            {formatInt(summary.faults_total)}
                        </p>
                        <p className="mt-1 text-xs text-[#71717A]">
                            {formatInt(summary.faults_proved_in_lean)} en Lean · {formatInt(summary.faults_recorded)}{' '}
                            registro
                        </p>
                    </div>

                    <div className="col-span-2 p-4 sm:col-span-1 sm:p-5">
                        <p className="font-mono text-[11px] tracking-wider text-[#52525B] uppercase">Núcleo formal</p>
                        <p className="mt-1.5 font-mono text-2xl font-semibold text-[#18181B] tabular-nums">
                            86 <span className="text-sm font-normal text-[#15803D]">· 0 sorry</span>
                        </p>
                        <p className="mt-1 text-xs text-[#71717A]">Archivos Lean 4 compilados</p>
                    </div>
                </div>
            </section>

            {/* Interactive Feature Instruments */}
            <section className="mt-10">
                <div className="flex flex-wrap items-end justify-between gap-4">
                    <div>
                        <p className="font-mono text-[11px] tracking-wider text-[#991B1B] uppercase">
                            Instrumentos verificados
                        </p>
                        <h2 className="mt-1 font-serif text-3xl text-[#18181B]">
                            Tres demostraciones interactivas sobre legislación vigente
                        </h2>
                    </div>
                    <Link href="/calculadoras" className="text-sm font-medium text-[#991B1B] hover:text-[#7F1D1D]">
                        Ver registro de calculadoras ({liveCalcCount}/{calculators.length}) →
                    </Link>
                </div>

                <div className="mt-5 grid gap-5 md:grid-cols-3">
                    <Link
                        href="/calculadoras/irpf"
                        className="group flex flex-col justify-between rounded-lg border border-[#E5E2DC] bg-white p-6 transition hover:border-[#991B1B]/40 hover:shadow-xs"
                    >
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <span className="font-mono text-[11px] font-semibold tracking-wider text-[#991B1B] uppercase">
                                    Ley 35/2006 · IRPF
                                </span>
                                <span className="rounded-full border border-[#FECACA] bg-[#FEF2F2] px-2.5 py-0.5 font-mono text-[11px] font-semibold text-[#991B1B] tabular-nums">
                                    Salto 66 %
                                </span>
                            </div>
                            <h3 className="mt-3 font-serif text-2xl text-[#18181B] group-hover:text-[#991B1B]">
                                Calculadora IRPF y precipicio del Art. 20
                            </h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#52525B]">
                                Simulación al céntimo verificada contra{' '}
                                <code className="font-mono text-xs">TaxCalc</code> en Lean 4. Visualiza cómo la retirada
                                de la reducción del trabajo eleva el tipo marginal real hasta el 66 % en salarios
                                modestos.
                            </p>
                        </div>
                        <div className="mt-5 flex items-center justify-between border-t border-[#E5E2DC] pt-3 text-xs font-medium text-[#18181B]">
                            <span>Abrir simulador interactivo</span>
                            <span className="text-[#991B1B] transition group-hover:translate-x-0.5">→</span>
                        </div>
                    </Link>

                    <Link
                        href="/titulo-x"
                        className="group flex flex-col justify-between rounded-lg border border-[#E5E2DC] bg-white p-6 transition hover:border-[#991B1B]/40 hover:shadow-xs"
                    >
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <span className="font-mono text-[11px] font-semibold tracking-wider text-[#1E3A5F] uppercase">
                                    CE · Arts. 166–169
                                </span>
                                <span className="rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-2.5 py-0.5 font-mono text-[11px] font-medium text-[#15803D]">
                                    0 axiomas
                                </span>
                            </div>
                            <h3 className="mt-3 font-serif text-2xl text-[#18181B] group-hover:text-[#991B1B]">
                                La laguna de Gödel del Título X
                            </h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#52525B]">
                                Compara en vivo la lectura literal (
                                <code className="font-mono text-xs">selfEntrenched = false</code>, rodeo en 2 pasos vía
                                Art. 167) con la lectura autorreferencial y su teorema universal de blindaje
                                constitucional.
                            </p>
                        </div>
                        <div className="mt-5 flex items-center justify-between border-t border-[#E5E2DC] pt-3 text-xs font-medium text-[#18181B]">
                            <span>Explorar reforma constitucional</span>
                            <span className="text-[#991B1B] transition group-hover:translate-x-0.5">→</span>
                        </div>
                    </Link>

                    <Link
                        href="/linter"
                        className="group flex flex-col justify-between rounded-lg border border-[#E5E2DC] bg-white p-6 transition hover:border-[#991B1B]/40 hover:shadow-xs"
                    >
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <span className="font-mono text-[11px] font-semibold tracking-wider text-[#B45309] uppercase">
                                    BillLint · XV Legislatura
                                </span>
                                <span className="rounded-full border border-[#E5E2DC] bg-[#FAF9F6] px-2.5 py-0.5 font-mono text-[11px] font-medium text-[#52525B]">
                                    7 → 0 fallos
                                </span>
                            </div>
                            <h3 className="mt-3 font-serif text-2xl text-[#18181B] group-hover:text-[#991B1B]">
                                Linter legislativo previo al BOE
                            </h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#52525B]">
                                Comprobación formal de proyectos de ley antes de su promulgación: detecta numeraciones
                                duplicadas, remisiones rotas y contradicciones, junto con los 22 Proyectos de Ley de la
                                XV Legislatura.
                            </p>
                        </div>
                        <div className="mt-5 flex items-center justify-between border-t border-[#E5E2DC] pt-3 text-xs font-medium text-[#18181B]">
                            <span>Inspeccionar BillLint y proyectos</span>
                            <span className="text-[#991B1B] transition group-hover:translate-x-0.5">→</span>
                        </div>
                    </Link>
                </div>
            </section>

            {/* Featured Faults */}
            <section className="mt-12">
                <div className="flex flex-wrap items-end justify-between gap-4">
                    <div>
                        <p className="font-mono text-[11px] tracking-wider text-[#991B1B] uppercase">
                            Auditoría del BOE vigente
                        </p>
                        <h2 className="mt-1 font-serif text-3xl text-[#18181B]">Hallazgos destacados</h2>
                    </div>
                    <Link href="/errores" className="text-sm font-medium text-[#991B1B] hover:text-[#7F1D1D]">
                        Ver catálogo completo ({formatInt(summary.faults_total)}) →
                    </Link>
                </div>

                <div className="mt-5 grid gap-4 md:grid-cols-2 lg:grid-cols-3">
                    {featuredFaults.map((fault) => {
                        const famStyle = FAMILY_COLORS[fault.family] ?? {
                            badge: 'border-[#E5E2DC] bg-[#FAF9F6] text-[#52525B]',
                            bar: 'bg-[#52525B]',
                            dot: 'bg-[#52525B]',
                        };
                        return (
                            <Link
                                key={fault.id}
                                href={`/errores/${fault.id}`}
                                className="group flex flex-col justify-between rounded-lg border border-[#E5E2DC] bg-white p-5 transition hover:border-[#991B1B]/40 hover:shadow-xs"
                            >
                                <div>
                                    <div className="flex flex-wrap items-center gap-1.5">
                                        {fault.proved ? (
                                            <span className="inline-flex items-center gap-1 rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-2 py-0.5 font-mono text-[10px] font-semibold text-[#15803D]">
                                                <span className="h-1.5 w-1.5 rounded-full bg-[#15803D]" />
                                                Probado en Lean
                                            </span>
                                        ) : (
                                            <span className="inline-flex items-center gap-1 rounded-full border border-[#FDE68A] bg-[#FFFBEB] px-2 py-0.5 font-mono text-[10px] font-semibold text-[#B45309]">
                                                <span className="h-1.5 w-1.5 rounded-full bg-[#B45309]" />
                                                Registro oficial
                                            </span>
                                        )}
                                        <span
                                            className={`inline-flex items-center rounded-full border px-2 py-0.5 text-[10px] font-medium ${famStyle.badge}`}
                                        >
                                            {labelForFamily(fault.family)}
                                        </span>
                                    </div>

                                    <div className="mt-3 flex items-baseline gap-2">
                                        <span className="font-mono text-sm font-semibold text-[#991B1B]">
                                            {fault.site_code}
                                        </span>
                                        <span className="font-mono text-xs text-[#52525B]">
                                            {formatProvisionKey(fault.site_key)}
                                        </span>
                                        <span className="ml-auto font-mono text-[10px] text-[#71717A]">
                                            {labelForKind(fault.kind)}
                                        </span>
                                    </div>

                                    <p className="mt-2 line-clamp-2 text-sm font-medium text-[#18181B] group-hover:text-[#991B1B]">
                                        {fault.note}
                                    </p>

                                    {fault.words && (
                                        <blockquote className="mt-3 line-clamp-3 border-l-2 border-[#E5E2DC] pl-3 font-serif text-sm italic text-[#52525B]">
                                            «{fault.words}»
                                        </blockquote>
                                    )}
                                </div>

                                <div className="mt-4 flex items-center justify-between border-t border-[#E5E2DC]/80 pt-3 font-mono text-[11px] text-[#71717A]">
                                    <span>{fault.site_boe}</span>
                                    <span className="font-sans text-xs font-medium text-[#991B1B]">Ver prueba →</span>
                                </div>
                            </Link>
                        );
                    })}
                </div>
            </section>

            {/* Full 32-Law Corpus Table */}
            <section className="mt-14">
                <div className="flex flex-wrap items-end justify-between gap-4">
                    <div>
                        <p className="font-mono text-[11px] tracking-wider text-[#991B1B] uppercase">
                            Índice normativo completo
                        </p>
                        <h2 className="mt-1 font-serif text-3xl text-[#18181B]">
                            Corpus verificado ({formatInt(corpus.length)} normas del BOE)
                        </h2>
                    </div>

                    <div className="w-full sm:w-64">
                        <input
                            type="search"
                            value={corpusQuery}
                            onChange={(e) => setCorpusQuery(e.target.value)}
                            placeholder="Filtrar norma o BOE-A-..."
                            aria-label="Filtrar normas del corpus"
                            className="w-full rounded-md border border-[#E5E2DC] bg-white px-3 py-1.5 text-sm text-[#18181B] placeholder:text-[#71717A] focus:border-[#991B1B] focus:outline-none"
                        />
                    </div>
                </div>

                <div className="mt-4 flex flex-wrap gap-2">
                    {CATEGORIES.map((cat) => {
                        const active = activeCategory === cat;
                        return (
                            <button
                                key={cat}
                                type="button"
                                onClick={() => setActiveCategory(cat)}
                                className={`inline-flex items-center gap-1.5 rounded-full border px-3 py-1 text-xs font-medium transition ${
                                    active
                                        ? 'border-[#991B1B] bg-[#991B1B] text-white'
                                        : 'border-[#E5E2DC] bg-white text-[#52525B] hover:border-[#D4D0C8] hover:text-[#18181B]'
                                }`}
                            >
                                <span>{labelForCategory(cat)}</span>
                                <span
                                    className={`font-mono text-[11px] tabular-nums ${
                                        active ? 'text-white/85' : 'text-[#71717A]'
                                    }`}
                                >
                                    {categoryCounts[cat] ?? 0}
                                </span>
                            </button>
                        );
                    })}
                </div>

                <div className="mt-4 overflow-hidden rounded-lg border border-[#E5E2DC] bg-white">
                    <div className="overflow-x-auto">
                        <table className="min-w-full divide-y divide-[#E5E2DC] text-left text-sm">
                            <thead className="bg-[#FAF9F6] font-mono text-[11px] tracking-wider text-[#52525B] uppercase">
                                <tr>
                                    <th className="px-4 py-3 font-semibold">Norma</th>
                                    <th className="px-4 py-3 font-semibold">Categoría</th>
                                    <th className="px-4 py-3 text-right font-semibold">Preceptos</th>
                                    <th className="px-4 py-3 text-right font-semibold">Refs. probadas</th>
                                    <th className="px-4 py-3 text-right font-semibold">Fallos</th>
                                    <th className="px-4 py-3 text-right font-semibold">BOE</th>
                                </tr>
                            </thead>
                            <tbody className="divide-y divide-[#E5E2DC]/80">
                                {filteredCorpus.map((law) => (
                                    <tr key={law.code} className="transition hover:bg-[#FAF9F6]/80">
                                        <td className="px-4 py-3">
                                            <div className="flex items-baseline gap-2">
                                                <span className="font-mono text-xs font-semibold text-[#991B1B]">
                                                    {law.code}
                                                </span>
                                                <span className="font-medium text-[#18181B]">{law.name}</span>
                                            </div>
                                            <div className="mt-0.5 font-mono text-[11px] text-[#71717A]">
                                                {law.boe_id}
                                                {!law.in_scope && (
                                                    <span className="ml-2 rounded bg-[#F4F1EA] px-1.5 py-0.5 text-[10px] text-[#52525B]">
                                                        Referencia derogada
                                                    </span>
                                                )}
                                            </div>
                                        </td>
                                        <td className="px-4 py-3 text-xs whitespace-nowrap text-[#52525B]">
                                            {labelForCategory(law.category)}
                                        </td>
                                        <td className="px-4 py-3 text-right font-mono text-xs whitespace-nowrap text-[#18181B] tabular-nums">
                                            {formatInt(law.provisions_in_force)}
                                            <span className="text-[#71717A]"> / {formatInt(law.provisions)}</span>
                                        </td>
                                        <td className="px-4 py-3 text-right font-mono text-xs whitespace-nowrap text-[#15803D] tabular-nums">
                                            {formatInt(law.refs_proved)}
                                        </td>
                                        <td className="px-4 py-3 text-right font-mono text-xs whitespace-nowrap tabular-nums">
                                            {law.faults > 0 ? (
                                                <Link
                                                    href={`/errores?law=${encodeURIComponent(law.code)}`}
                                                    className="inline-flex items-center rounded-full border border-[#FECACA] bg-[#FEF2F2] px-2.5 py-0.5 font-semibold text-[#991B1B] transition hover:bg-[#FEE2E2]"
                                                >
                                                    {formatInt(law.faults)}
                                                </Link>
                                            ) : (
                                                <span className="text-[#71717A]">0</span>
                                            )}
                                        </td>
                                        <td className="px-4 py-3 text-right font-mono text-xs whitespace-nowrap">
                                            <a
                                                href={law.url_eli || boeActUrl(law.boe_id)}
                                                target="_blank"
                                                rel="noreferrer"
                                                className="text-[#52525B] underline decoration-[#E5E2DC] underline-offset-4 hover:text-[#991B1B] hover:decoration-[#991B1B]"
                                            >
                                                BOE ↗
                                            </a>
                                        </td>
                                    </tr>
                                ))}
                                {filteredCorpus.length === 0 && (
                                    <tr>
                                        <td colSpan={6} className="px-4 py-8 text-center text-sm text-[#71717A]">
                                            No hay normas que coincidan con «{corpusQuery}».
                                        </td>
                                    </tr>
                                )}
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </Layout>
    );
}
