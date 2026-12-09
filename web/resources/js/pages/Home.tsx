import { Head, Link } from '@inertiajs/react';
import { useMemo, useState } from 'react';
import ExternalLink from '../components/ExternalLink';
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

export default function Home({ summary, corpus, featuredFaults }: HomeProps) {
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

    const topFaults = featuredFaults.slice(0, 4);

    return (
        <Layout>
            <Head title="Derecho Español en Lean 4" />

            {/* Hero */}
            <section className="border-b border-[#E5E2DC] pb-10">
                <p className="font-mono text-xs font-semibold tracking-wider text-[#991B1B] uppercase">
                    BOE Open Data · Lean 4
                </p>

                <div className="mt-3 max-w-3xl">
                    <h1 className="font-serif text-4xl leading-[1.08] tracking-tight text-[#18181B] sm:text-5xl">
                        El Derecho español, verificado formalmente.
                    </h1>
                    <p className="mt-4 max-w-2xl text-base leading-relaxed text-[#57534E] sm:text-lg">
                        Auditamos {formatInt(summary.laws_modelled)} leyes del BOE con pruebas mecánicas en Lean 4:
                        remisiones rotas, calculadora de IRPF y reforma constitucional.
                    </p>
                </div>

                <div className="mt-6 flex flex-wrap gap-3">
                    <Link
                        href="/errores"
                        className="pressable inline-flex min-h-11 items-center gap-2 rounded-lg bg-[#991B1B] px-5 py-2.5 text-sm font-semibold text-white hover:bg-[#7F1D1D]"
                    >
                        Explorar {formatInt(summary.faults_total)} errores
                        <span aria-hidden="true">→</span>
                    </Link>
                    <Link
                        href="/calculadoras/irpf"
                        className="pressable inline-flex min-h-11 items-center gap-2 rounded-lg border border-[#C8C2B8] bg-white px-5 py-2.5 text-sm font-semibold text-[#18181B] hover:border-[#9C958B] hover:bg-[#FAF9F6]"
                    >
                        Calculadora IRPF
                    </Link>
                </div>

                {/* Balanced 4-Metric Strip */}
                <dl className="card-surface mt-10 grid grid-cols-2 divide-y divide-[#E5E2DC] overflow-hidden sm:grid-cols-4 sm:divide-x sm:divide-y-0">
                    <div className="p-5">
                        <dt className="text-xs font-medium text-[#57534E]">Leyes modeladas</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#18181B] tabular-nums">
                            {formatInt(summary.laws_modelled)}
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#57534E]">{formatInt(summary.laws_in_scope)} en vigor</dd>
                    </div>

                    <div className="p-5">
                        <dt className="text-xs font-medium text-[#57534E]">Referencias válidas</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#166534] tabular-nums">
                            {formatInt(summary.valid_refs_proved)}
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#57534E]">
                            {formatInt(summary.provisions_total)} preceptos
                        </dd>
                    </div>

                    <div className="p-5">
                        <dt className="text-xs font-medium text-[#57534E]">Errores detectados</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#991B1B] tabular-nums">
                            {formatInt(summary.faults_total)}
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#57534E]">
                            {formatInt(summary.faults_proved_in_lean)} probados en Lean
                        </dd>
                    </div>

                    <div className="p-5">
                        <dt className="text-xs font-medium text-[#57534E]">Pruebas formales</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#18181B] tabular-nums">
                            0 <span className="text-sm font-medium text-[#166534]">sorry</span>
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#57534E]">90 módulos Lean 4</dd>
                    </div>
                </dl>
            </section>

            {/* Interactive Tools */}
            <section aria-labelledby="sec-herramientas" className="mt-12">
                <div className="flex flex-wrap items-baseline justify-between gap-4">
                    <h2 id="sec-herramientas" className="font-serif text-3xl text-[#18181B]">
                        Herramientas
                    </h2>
                    <Link
                        href="/calculadoras"
                        className="text-sm font-medium text-[#991B1B] hover:text-[#7F1D1D] hover:underline"
                    >
                        Ver calculadoras →
                    </Link>
                </div>

                <div className="mt-5 grid gap-5 md:grid-cols-2">
                    <Link
                        href="/calculadoras/irpf"
                        className="card-interactive group flex flex-col justify-between p-6"
                    >
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <span className="font-mono text-xs font-semibold text-[#991B1B]">Ley 35/2006</span>
                                <span className="rounded-full bg-[#FEF2F2] px-2.5 py-0.5 font-mono text-xs font-semibold text-[#991B1B] tabular-nums">
                                    Salto 66 %
                                </span>
                            </div>
                            <h3 className="mt-3 font-serif text-2xl text-[#18181B] group-hover:text-[#991B1B]">
                                Calculadora de IRPF
                            </h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#57534E]">
                                Cálculo al céntimo y curva del tipo marginal con el pico del artículo 20.
                            </p>
                        </div>
                        <span className="mt-5 inline-flex items-center gap-1 text-sm font-medium text-[#991B1B]">
                            Abrir simulador <span aria-hidden="true">→</span>
                        </span>
                    </Link>

                    <Link href="/deber-tributario" className="card-interactive group flex flex-col justify-between p-6">
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <span className="font-mono text-xs font-semibold text-[#166534]">Art. 31 CE · LGT</span>
                                <span className="rounded-full bg-[#F0FDF4] px-2.5 py-0.5 font-mono text-xs font-medium text-[#166534]">
                                    110 preceptos
                                </span>
                            </div>
                            <h3 className="mt-3 font-serif text-2xl text-[#18181B] group-hover:text-[#991B1B]">
                                Deber tributario
                            </h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#57534E]">
                                Cadena normativa del pago de impuestos y sus fronteras sobre residencia, SMI y reserva
                                de ley.
                            </p>
                        </div>
                        <span className="mt-5 inline-flex items-center gap-1 text-sm font-medium text-[#991B1B]">
                            Explorar casos <span aria-hidden="true">→</span>
                        </span>
                    </Link>

                    <Link href="/titulo-x" className="card-interactive group flex flex-col justify-between p-6">
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <span className="font-mono text-xs font-semibold text-[#1E3A5F]">
                                    CE · Arts. 166–169
                                </span>
                                <span className="rounded-full bg-[#F0FDF4] px-2.5 py-0.5 font-mono text-xs font-medium text-[#166534]">
                                    0 axiomas
                                </span>
                            </div>
                            <h3 className="mt-3 font-serif text-2xl text-[#18181B] group-hover:text-[#991B1B]">
                                Reforma del Título X
                            </h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#57534E]">
                                Compara la lectura literal del artículo 168 con la doctrina de autoprotección.
                            </p>
                        </div>
                        <span className="mt-5 inline-flex items-center gap-1 text-sm font-medium text-[#991B1B]">
                            Explorar análisis <span aria-hidden="true">→</span>
                        </span>
                    </Link>

                    <Link href="/linter" className="card-interactive group flex flex-col justify-between p-6">
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <span className="font-mono text-xs font-semibold text-[#92400E]">XV Legislatura</span>
                                <span className="rounded-full bg-[#FAF9F6] px-2.5 py-0.5 font-mono text-xs font-medium text-[#57534E] ring-1 ring-[#E5E2DC]">
                                    7 → 0 fallos
                                </span>
                            </div>
                            <h3 className="mt-3 font-serif text-2xl text-[#18181B] group-hover:text-[#991B1B]">
                                BillLint legislativo
                            </h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#57534E]">
                                Detecta remisiones rotas, saltos y contradicciones en proyectos de ley.
                            </p>
                        </div>
                        <span className="mt-5 inline-flex items-center gap-1 text-sm font-medium text-[#991B1B]">
                            Ver linter <span aria-hidden="true">→</span>
                        </span>
                    </Link>
                </div>
            </section>

            {/* Featured Faults */}
            <section aria-labelledby="sec-hallazgos" className="mt-14">
                <div className="flex flex-wrap items-baseline justify-between gap-4">
                    <h2 id="sec-hallazgos" className="font-serif text-3xl text-[#18181B]">
                        Hallazgos destacados
                    </h2>
                    <Link
                        href="/errores"
                        className="text-sm font-medium text-[#991B1B] hover:text-[#7F1D1D] hover:underline"
                    >
                        Ver los {formatInt(summary.faults_total)} fallos →
                    </Link>
                </div>

                <div className="mt-5 grid gap-5 md:grid-cols-2">
                    {topFaults.map((fault) => {
                        const famStyle = FAMILY_COLORS[fault.family] ?? {
                            badge: 'border-[#E5E2DC] bg-[#FAF9F6] text-[#57534E]',
                            bar: 'bg-[#57534E]',
                            dot: 'bg-[#57534E]',
                        };
                        return (
                            <Link
                                key={fault.id}
                                href={`/errores/${fault.id}`}
                                className="card-interactive group flex flex-col justify-between p-6"
                            >
                                <div>
                                    <div className="flex flex-wrap items-center justify-between gap-2">
                                        <span className="font-mono text-sm font-semibold text-[#991B1B]">
                                            {fault.site_code} · {formatProvisionKey(fault.site_key)}
                                        </span>
                                        <div className="flex items-center gap-1.5">
                                            <span
                                                className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${
                                                    fault.proved
                                                        ? 'border-[#BBF7D0] bg-[#F0FDF4] text-[#166534]'
                                                        : 'border-[#FDE68A] bg-[#FFFBEB] text-[#92400E]'
                                                }`}
                                            >
                                                {fault.proved ? 'Lean 4' : 'BOE'}
                                            </span>
                                            <span
                                                className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${famStyle.badge}`}
                                            >
                                                {labelForFamily(fault.family)}
                                            </span>
                                        </div>
                                    </div>

                                    <p className="mt-3 text-base leading-snug font-medium text-[#18181B] group-hover:text-[#991B1B]">
                                        {fault.note}
                                    </p>

                                    {fault.words && (
                                        <blockquote className="mt-3 line-clamp-2 border-l-2 border-[#D6D0C4] pl-3 font-serif text-base leading-relaxed italic text-[#57534E]">
                                            «{fault.words}»
                                        </blockquote>
                                    )}
                                </div>

                                <div className="mt-4 flex items-center justify-between border-t border-[#E5E2DC] pt-3 text-xs text-[#57534E]">
                                    <span>{labelForKind(fault.kind)}</span>
                                    <span className="font-medium text-[#991B1B]">Ver ficha →</span>
                                </div>
                            </Link>
                        );
                    })}
                </div>
            </section>

            {/* Full 32-Law Corpus Table */}
            <section aria-labelledby="sec-corpus" className="mt-14">
                <div className="flex flex-wrap items-end justify-between gap-4">
                    <div>
                        <h2 id="sec-corpus" className="font-serif text-3xl text-[#18181B]">
                            Corpus verificado ({formatInt(corpus.length)} leyes)
                        </h2>
                        <p className="mt-1 text-sm text-[#57534E]">
                            Textos consolidados descargados de la API del BOE.
                        </p>
                    </div>

                    <div className="w-full sm:w-72">
                        <label htmlFor="corpus-search" className="sr-only">
                            Filtrar leyes del corpus
                        </label>
                        <input
                            id="corpus-search"
                            type="search"
                            value={corpusQuery}
                            onChange={(e) => setCorpusQuery(e.target.value)}
                            placeholder="Buscar norma o BOE-A-..."
                            className="min-h-10 w-full rounded-lg border border-[#C8C2B8] bg-white px-3.5 py-2 text-sm text-[#18181B] placeholder:text-[#57534E]"
                        />
                    </div>
                </div>

                <div className="mt-4 flex flex-wrap gap-2" role="group" aria-label="Filtrar corpus por categoría">
                    {CATEGORIES.map((cat) => {
                        const active = activeCategory === cat;
                        return (
                            <button
                                key={cat}
                                type="button"
                                aria-pressed={active}
                                onClick={() => setActiveCategory(cat)}
                                className={`pressable inline-flex min-h-9 items-center gap-1.5 rounded-full border px-3.5 py-1.5 text-xs font-medium ${
                                    active
                                        ? 'border-[#991B1B] bg-[#991B1B] text-white'
                                        : 'border-[#D6D0C4] bg-white text-[#57534E] hover:border-[#9C958B] hover:text-[#18181B]'
                                }`}
                            >
                                <span>{labelForCategory(cat)}</span>
                                <span
                                    className={`font-mono tabular-nums ${active ? 'text-white/90' : 'text-[#57534E]'}`}
                                >
                                    {categoryCounts[cat] ?? 0}
                                </span>
                            </button>
                        );
                    })}
                </div>

                <div className="card-surface mt-4 overflow-hidden">
                    <div className="overflow-x-auto">
                        <table className="min-w-full divide-y divide-[#E5E2DC] text-left text-sm">
                            <caption className="sr-only">
                                Lista de {filteredCorpus.length} leyes del BOE modeladas en Lean 4
                            </caption>
                            <thead className="bg-[#FAF9F6] text-xs font-semibold text-[#57534E]">
                                <tr>
                                    <th scope="col" className="px-4 py-3">
                                        Norma
                                    </th>
                                    <th scope="col" className="px-4 py-3">
                                        Categoría
                                    </th>
                                    <th scope="col" className="px-4 py-3 text-right">
                                        Preceptos
                                    </th>
                                    <th scope="col" className="px-4 py-3 text-right">
                                        Refs.
                                    </th>
                                    <th scope="col" className="px-4 py-3 text-right">
                                        Errores
                                    </th>
                                    <th scope="col" className="px-4 py-3 text-right">
                                        BOE
                                    </th>
                                </tr>
                            </thead>
                            <tbody className="divide-y divide-[#E5E2DC]">
                                {filteredCorpus.map((law) => (
                                    <tr key={law.code} className="transition-colors hover:bg-[#FAF9F6]">
                                        <td className="px-4 py-3.5">
                                            <div className="flex flex-wrap items-baseline gap-2">
                                                <span className="font-mono text-xs font-semibold text-[#991B1B]">
                                                    {law.code}
                                                </span>
                                                <span className="font-medium text-[#18181B]">{law.name}</span>
                                                {!law.in_scope && (
                                                    <span className="rounded bg-[#F4F1EA] px-2 py-0.5 text-xs text-[#57534E]">
                                                        Derogada
                                                    </span>
                                                )}
                                            </div>
                                            <div className="mt-0.5 font-mono text-xs text-[#57534E]">{law.boe_id}</div>
                                        </td>
                                        <td className="px-4 py-3.5 text-xs whitespace-nowrap text-[#57534E]">
                                            {labelForCategory(law.category)}
                                        </td>
                                        <td className="px-4 py-3.5 text-right font-mono text-xs whitespace-nowrap text-[#18181B] tabular-nums">
                                            {formatInt(law.provisions_in_force)}
                                            <span className="text-[#57534E]"> / {formatInt(law.provisions)}</span>
                                        </td>
                                        <td className="px-4 py-3.5 text-right font-mono text-xs whitespace-nowrap text-[#166534] tabular-nums">
                                            {formatInt(law.refs_proved)}
                                        </td>
                                        <td className="px-4 py-3.5 text-right font-mono text-xs whitespace-nowrap tabular-nums">
                                            {law.faults > 0 ? (
                                                <Link
                                                    href={`/errores?law=${encodeURIComponent(law.code)}`}
                                                    aria-label={`Ver ${law.faults} errores de ${law.code}`}
                                                    className="inline-flex min-h-7 items-center rounded-full border border-[#FECACA] bg-[#FEF2F2] px-2.5 py-0.5 font-semibold text-[#991B1B] transition-colors hover:bg-[#FEE2E2]"
                                                >
                                                    {formatInt(law.faults)}
                                                </Link>
                                            ) : (
                                                <span className="text-[#57534E]">0</span>
                                            )}
                                        </td>
                                        <td className="px-4 py-3.5 text-right font-mono text-xs whitespace-nowrap">
                                            <ExternalLink
                                                href={law.url_eli || boeActUrl(law.boe_id)}
                                                className="text-[#57534E] underline decoration-[#C8C2B8] underline-offset-4 hover:text-[#991B1B] hover:decoration-[#991B1B]"
                                            >
                                                BOE
                                            </ExternalLink>
                                        </td>
                                    </tr>
                                ))}
                                {filteredCorpus.length === 0 && (
                                    <tr>
                                        <td colSpan={6} className="px-4 py-8 text-center text-sm text-[#57534E]">
                                            Sin resultados para «{corpusQuery}».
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
