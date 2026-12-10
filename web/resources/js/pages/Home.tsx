import { Link } from '@inertiajs/react';
import { useMemo, useState } from 'react';
import ExternalLink from '../components/ExternalLink';
import Layout from '../components/Layout';
import {
    boeActUrl,
    FAMILY_COLORS,
    faultSummary,
    formatInt,
    formatProvisionKey,
    labelForCategory,
    labelForFamily,
    labelForKind,
    proofLabel,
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
            {/* Hero */}
            <section className="border-b border-[#E4E4DF] pb-10">
                <p className="font-mono text-xs font-semibold tracking-wider text-[#1B3B6F] uppercase">
                    BOE Open Data · Lean 4
                </p>

                <div className="mt-3 max-w-3xl">
                    <h1 className="font-serif text-4xl leading-[1.06] font-medium tracking-tight text-[#111827] sm:text-5xl">
                        Leyes del BOE, revisadas con pruebas formales.
                    </h1>
                    <p className="mt-4 max-w-2xl text-base leading-relaxed text-[#4B5563] sm:text-lg">
                        Modelamos {formatInt(summary.laws_modelled)} leyes del BOE en Lean 4. El núcleo de Lean
                        comprueba {formatInt(summary.valid_refs_proved)} remisiones y{' '}
                        {formatInt(summary.faults_proved_in_lean)} de los {formatInt(summary.faults_total)} errores
                        detectados; el resto queda registrado con su fuente.
                    </p>
                </div>

                <div className="mt-6 flex flex-wrap gap-3">
                    <Link
                        href="/errores"
                        className="pressable inline-flex min-h-11 items-center gap-2 rounded-lg bg-[#1B3B6F] px-5 py-2.5 text-sm font-semibold text-white hover:bg-[#142C54]"
                    >
                        Explorar {formatInt(summary.faults_total)} errores
                        <span aria-hidden="true">→</span>
                    </Link>
                    <Link
                        href="/calculadoras/irpf"
                        className="pressable inline-flex min-h-11 items-center gap-2 rounded-lg border border-[#CDD2DA] bg-white px-5 py-2.5 text-sm font-semibold text-[#111827] hover:border-[#9CA3AF] hover:bg-[#F7F7F5]"
                    >
                        Calculadora IRPF
                    </Link>
                    <Link
                        href="/metodo"
                        className="inline-flex min-h-11 items-center gap-1 px-2 text-sm font-medium text-[#1B3B6F] hover:text-[#142C54] hover:underline"
                    >
                        Qué prueba Lean y qué no <span aria-hidden="true">→</span>
                    </Link>
                </div>

                {/* Balanced 4-Metric Strip */}
                <dl className="card-surface mt-10 grid grid-cols-2 divide-y divide-[#E4E4DF] overflow-hidden sm:grid-cols-4 sm:divide-x sm:divide-y-0">
                    <div className="p-5">
                        <dt className="text-xs font-medium text-[#4B5563]">Leyes modeladas</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#111827] tabular-nums">
                            {formatInt(summary.laws_modelled)}
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#4B5563]">{formatInt(summary.laws_in_scope)} en vigor</dd>
                    </div>

                    <div className="p-5">
                        <dt className="text-xs font-medium text-[#4B5563]">Remisiones probadas</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#116149] tabular-nums">
                            {formatInt(summary.valid_refs_proved)}
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#4B5563]">
                            {formatInt(summary.provisions_total)} preceptos
                        </dd>
                    </div>

                    <div className="p-5">
                        <dt className="text-xs font-medium text-[#4B5563]">Errores detectados</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#A61C1C] tabular-nums">
                            {formatInt(summary.faults_total)}
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#4B5563]">
                            {formatInt(summary.faults_proved_in_lean)} probados en Lean
                        </dd>
                    </div>

                    <div className="p-5">
                        <dt className="text-xs font-medium text-[#4B5563]">Preceptos en vigor</dt>
                        <dd className="mt-1 font-mono text-2xl font-semibold text-[#111827] tabular-nums">
                            {formatInt(summary.provisions_in_force)}
                        </dd>
                        <dd className="mt-0.5 text-xs text-[#4B5563]">
                            {formatInt(summary.subdivisions_total)} subdivisiones
                        </dd>
                    </div>
                </dl>
            </section>

            {/* Interactive Tools */}
            <section aria-labelledby="sec-herramientas" className="mt-12">
                <div className="flex flex-wrap items-baseline justify-between gap-4">
                    <h2 id="sec-herramientas" className="font-serif text-3xl font-medium text-[#111827]">
                        Herramientas
                    </h2>
                    <Link
                        href="/calculadoras"
                        className="text-sm font-medium text-[#1B3B6F] hover:text-[#142C54] hover:underline"
                    >
                        Ver calculadoras →
                    </Link>
                </div>

                <div className="mt-5 grid gap-5 md:grid-cols-2 lg:grid-cols-4">
                    <Link
                        href="/calculadoras/irpf"
                        className="card-interactive group flex flex-col justify-between p-6"
                    >
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <span className="font-mono text-xs font-semibold text-[#1B3B6F]">Ley 35/2006</span>
                                <span className="rounded-full bg-[#FCEAEA] px-2.5 py-0.5 font-mono text-xs font-semibold text-[#A61C1C] tabular-nums">
                                    Salto 66 %
                                </span>
                            </div>
                            <h3 className="mt-3 font-serif text-2xl font-medium text-[#111827] group-hover:text-[#1B3B6F]">
                                Calculadora de IRPF
                            </h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#4B5563]">
                                Cálculo al céntimo y curva del tipo marginal con el pico del artículo 20.
                            </p>
                        </div>
                        <span className="mt-5 inline-flex items-center gap-1 text-sm font-medium text-[#1B3B6F]">
                            Abrir simulador <span aria-hidden="true">→</span>
                        </span>
                    </Link>

                    <Link href="/deber-tributario" className="card-interactive group flex flex-col justify-between p-6">
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <span className="font-mono text-xs font-semibold text-[#1B3B6F]">Art. 31 CE · LGT</span>
                                <span className="rounded-full bg-[#E6F4EF] px-2.5 py-0.5 font-mono text-xs font-medium text-[#116149]">
                                    110 preceptos
                                </span>
                            </div>
                            <h3 className="mt-3 font-serif text-2xl font-medium text-[#111827] group-hover:text-[#1B3B6F]">
                                Deber tributario
                            </h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#4B5563]">
                                Prueba formal de la obligación fiscal, mitos de los 22.000 € y reserva de ley.
                            </p>
                        </div>
                        <span className="mt-5 inline-flex items-center gap-1 text-sm font-medium text-[#1B3B6F]">
                            Explorar mandato <span aria-hidden="true">→</span>
                        </span>
                    </Link>

                    <Link href="/titulo-x" className="card-interactive group flex flex-col justify-between p-6">
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <span className="font-mono text-xs font-semibold text-[#1B3B6F]">
                                    CE · Arts. 166 a 169
                                </span>
                                <span className="rounded-full bg-[#E6F4EF] px-2.5 py-0.5 font-mono text-xs font-medium text-[#116149]">
                                    Sin axiomas propios
                                </span>
                            </div>
                            <h3 className="mt-3 font-serif text-2xl font-medium text-[#111827] group-hover:text-[#1B3B6F]">
                                Reforma del Título X
                            </h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#4B5563]">
                                Compara la lectura literal del artículo 168 con la doctrina de autoprotección.
                            </p>
                        </div>
                        <span className="mt-5 inline-flex items-center gap-1 text-sm font-medium text-[#1B3B6F]">
                            Explorar análisis <span aria-hidden="true">→</span>
                        </span>
                    </Link>

                    <Link href="/linter" className="card-interactive group flex flex-col justify-between p-6">
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <span className="font-mono text-xs font-semibold text-[#854D0E]">XV Legislatura</span>
                                <span className="rounded-full bg-[#EFEEEA] px-2.5 py-0.5 font-mono text-xs font-medium text-[#4B5563]">
                                    7 → 0 fallos
                                </span>
                            </div>
                            <h3 className="mt-3 font-serif text-2xl font-medium text-[#111827] group-hover:text-[#1B3B6F]">
                                BillLint legislativo
                            </h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#4B5563]">
                                Detecta remisiones rotas, saltos y contradicciones en proyectos de ley.
                            </p>
                        </div>
                        <span className="mt-5 inline-flex items-center gap-1 text-sm font-medium text-[#1B3B6F]">
                            Ver linter <span aria-hidden="true">→</span>
                        </span>
                    </Link>
                </div>
            </section>

            {/* Featured Faults */}
            <section aria-labelledby="sec-hallazgos" className="mt-14">
                <div className="flex flex-wrap items-baseline justify-between gap-4">
                    <h2 id="sec-hallazgos" className="font-serif text-3xl font-medium text-[#111827]">
                        Hallazgos destacados
                    </h2>
                    <Link
                        href="/errores"
                        className="text-sm font-medium text-[#1B3B6F] hover:text-[#142C54] hover:underline"
                    >
                        Ver los {formatInt(summary.faults_total)} fallos →
                    </Link>
                </div>

                <div className="mt-5 grid gap-5 md:grid-cols-2">
                    {topFaults.map((fault) => {
                        const famStyle = FAMILY_COLORS[fault.family] ?? {
                            badge: 'border-[#E4E4DF] bg-[#F7F7F5] text-[#4B5563]',
                            bar: 'bg-[#4B5563]',
                            dot: 'bg-[#4B5563]',
                        };
                        return (
                            <Link
                                key={fault.id}
                                href={`/errores/${fault.id}`}
                                className="card-interactive group flex flex-col justify-between p-6"
                            >
                                <div>
                                    <div className="flex flex-wrap items-center justify-between gap-2">
                                        <span className="font-mono text-sm font-semibold text-[#1B3B6F]">
                                            {fault.site_code} · {formatProvisionKey(fault.site_key)}
                                        </span>
                                        <div className="flex items-center gap-1.5">
                                            <span
                                                className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${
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
                                        </div>
                                    </div>

                                    <p className="mt-3 text-base leading-snug font-medium text-[#111827] group-hover:text-[#1B3B6F]">
                                        {faultSummary(fault)}
                                    </p>

                                    {fault.words && (
                                        <blockquote className="mt-3 line-clamp-2 border-l-2 border-[#C7D7EE] pl-3 font-serif text-base leading-relaxed italic text-[#4B5563]">
                                            «{fault.words}»
                                        </blockquote>
                                    )}
                                </div>

                                <div className="mt-4 flex items-center justify-between border-t border-[#E4E4DF] pt-3 text-xs text-[#4B5563]">
                                    <span>{labelForKind(fault.kind)}</span>
                                    <span className="font-medium text-[#1B3B6F]">Ver ficha →</span>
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
                        <h2 id="sec-corpus" className="font-serif text-3xl font-medium text-[#111827]">
                            Corpus ({formatInt(corpus.length)} leyes)
                        </h2>
                        <p className="mt-1 text-sm text-[#4B5563]">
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
                            className="min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-white px-3.5 py-2 text-sm text-[#111827] placeholder:text-[#4B5563]"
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
                                        ? 'border-[#1B3B6F] bg-[#1B3B6F] text-white'
                                        : 'border-[#D5D8DE] bg-white text-[#4B5563] hover:border-[#9CA3AF] hover:text-[#111827]'
                                }`}
                            >
                                <span>{labelForCategory(cat)}</span>
                                <span
                                    className={`font-mono tabular-nums ${active ? 'text-white/90' : 'text-[#4B5563]'}`}
                                >
                                    {categoryCounts[cat] ?? 0}
                                </span>
                            </button>
                        );
                    })}
                </div>

                <div className="card-surface mt-4 overflow-hidden">
                    <div className="overflow-x-auto">
                        <table className="min-w-full divide-y divide-[#E4E4DF] text-left text-sm">
                            <caption className="sr-only">
                                Lista de {filteredCorpus.length} leyes del BOE modeladas en Lean 4
                            </caption>
                            <thead className="bg-[#F7F7F5] text-xs font-semibold text-[#4B5563]">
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
                            <tbody className="divide-y divide-[#E4E4DF]">
                                {filteredCorpus.map((law) => (
                                    <tr key={law.code} className="transition-colors hover:bg-[#F7F7F5]">
                                        <td className="px-4 py-3.5">
                                            <div className="flex flex-wrap items-baseline gap-2">
                                                <span className="font-mono text-xs font-semibold text-[#1B3B6F]">
                                                    {law.code}
                                                </span>
                                                <span className="font-medium text-[#111827]">{law.name}</span>
                                                {!law.in_scope && (
                                                    <span className="rounded bg-[#EFEEEA] px-2 py-0.5 text-xs text-[#4B5563]">
                                                        Derogada
                                                    </span>
                                                )}
                                            </div>
                                            <div className="mt-0.5 font-mono text-xs text-[#4B5563]">{law.boe_id}</div>
                                        </td>
                                        <td className="px-4 py-3.5 text-xs whitespace-nowrap text-[#4B5563]">
                                            {labelForCategory(law.category)}
                                        </td>
                                        <td className="px-4 py-3.5 text-right font-mono text-xs whitespace-nowrap text-[#111827] tabular-nums">
                                            {formatInt(law.provisions_in_force)}
                                            <span className="text-[#4B5563]"> / {formatInt(law.provisions)}</span>
                                        </td>
                                        <td className="px-4 py-3.5 text-right font-mono text-xs whitespace-nowrap text-[#116149] tabular-nums">
                                            {formatInt(law.refs_proved)}
                                        </td>
                                        <td className="px-4 py-3.5 text-right font-mono text-xs whitespace-nowrap tabular-nums">
                                            {law.faults > 0 ? (
                                                <Link
                                                    href={`/errores?law=${encodeURIComponent(law.code)}`}
                                                    aria-label={`Ver ${law.faults} errores de ${law.code}`}
                                                    className="inline-flex min-h-7 items-center rounded-full border border-[#F5C2C2] bg-[#FCEAEA] px-2.5 py-0.5 font-semibold text-[#A61C1C] transition-colors hover:bg-[#FAD6D6]"
                                                >
                                                    {formatInt(law.faults)}
                                                </Link>
                                            ) : (
                                                <span className="text-[#4B5563]">0</span>
                                            )}
                                        </td>
                                        <td className="px-4 py-3.5 text-right font-mono text-xs whitespace-nowrap">
                                            <ExternalLink
                                                href={law.url_eli || boeActUrl(law.boe_id)}
                                                className="text-[#4B5563] underline decoration-[#CDD2DA] underline-offset-4 hover:text-[#1B3B6F] hover:decoration-[#1B3B6F]"
                                            >
                                                BOE
                                            </ExternalLink>
                                        </td>
                                    </tr>
                                ))}
                                {filteredCorpus.length === 0 && (
                                    <tr>
                                        <td colSpan={6} className="px-4 py-8 text-center text-sm text-[#4B5563]">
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
