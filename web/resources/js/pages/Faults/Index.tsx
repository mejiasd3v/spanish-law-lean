import { Link, router } from '@inertiajs/react';
import { useEffect, useMemo, useRef, useState } from 'react';
import ExternalLink from '../../components/ExternalLink';
import Layout from '../../components/Layout';
import {
    boeActUrl,
    boeDocUrl,
    FAMILY_COLORS,
    faultSummary,
    formatInt,
    formatProvisionKey,
    labelForFamily,
    labelForKind,
    PROVED_LABEL,
    proofLabel,
    RECORDED_LABEL,
} from '../../lib/format';
import type { CorpusLaw, Fault, FaultFilters, Summary } from '../../types';

interface FaultsIndexProps {
    faults: Fault[];
    summary: Summary;
    corpus: CorpusLaw[];
    filters: FaultFilters;
}

const DISTRIBUTION_ORDER = ['outdated', 'reference', 'numbering', 'logic', 'wording'] as const;

type SortMode = 'proved_first' | 'law_asc' | 'family' | 'kind';

function normalizeProvedFilter(raw: string | undefined): string {
    const val = (raw ?? '').trim().toLowerCase();
    if (val === 'true' || val === '1' || val === 'proved') return 'proved';
    if (val === 'false' || val === '0' || val === 'recorded') return 'recorded';
    return 'all';
}

export default function FaultsIndex({ faults, summary, corpus, filters }: FaultsIndexProps) {
    const [q, setQ] = useState(filters.q ?? '');
    const [family, setFamily] = useState(filters.family || 'all');
    const [kind, setKind] = useState(filters.kind || 'all');
    const [law, setLaw] = useState(filters.law || 'all');
    const [proved, setProved] = useState(() => normalizeProvedFilter(filters.proved));
    const [sortBy, setSortBy] = useState<SortMode>('proved_first');

    const isFirstRender = useRef(true);

    const syncFilters = (next: { q: string; family: string; kind: string; law: string; proved: string }) => {
        const params: Record<string, string> = {};
        if (next.q.trim()) params.q = next.q.trim();
        if (next.family && next.family !== 'all') params.family = next.family;
        if (next.kind && next.kind !== 'all') params.kind = next.kind;
        if (next.law && next.law !== 'all') params.law = next.law;
        if (next.proved === 'proved') params.proved = 'true';
        if (next.proved === 'recorded') params.proved = 'false';

        router.get('/errores', params, {
            preserveState: true,
            preserveScroll: true,
            replace: true,
        });
    };

    useEffect(() => {
        if (isFirstRender.current) {
            isFirstRender.current = false;
            return;
        }
        const timer = window.setTimeout(() => {
            syncFilters({ q, family, kind, law, proved });
        }, 160);
        return () => window.clearTimeout(timer);
    }, [q, family, kind, law, proved]);

    const lawsWithFaults = useMemo(() => {
        return corpus
            .filter((c) => c.faults > 0 || (summary.by_law[c.code] ?? 0) > 0)
            .sort((a, b) => (summary.by_law[b.code] ?? b.faults) - (summary.by_law[a.code] ?? a.faults));
    }, [corpus, summary.by_law]);

    const kindsList = useMemo(() => {
        return Object.entries(summary.by_kind).sort((a, b) => b[1] - a[1]);
    }, [summary.by_kind]);

    const filteredFaults = useMemo(() => {
        const query = q.trim().toLowerCase();
        const list = faults.filter((f) => {
            if (family !== 'all' && f.family !== family) return false;
            if (kind !== 'all' && f.kind !== kind) return false;
            if (law !== 'all' && f.site_code !== law) return false;
            if (proved === 'proved' && !f.proved) return false;
            if (proved === 'recorded' && f.proved) return false;
            if (!query) return true;
            return (
                f.site_code.toLowerCase().includes(query) ||
                f.site_key.toLowerCase().includes(query) ||
                f.site_boe.toLowerCase().includes(query) ||
                f.note.toLowerCase().includes(query) ||
                faultSummary(f).toLowerCase().includes(query) ||
                f.words.toLowerCase().includes(query) ||
                f.introduced_by.toLowerCase().includes(query) ||
                f.id.toLowerCase().includes(query) ||
                labelForKind(f.kind).toLowerCase().includes(query)
            );
        });

        const sorted = [...list];
        sorted.sort((a, b) => {
            if (sortBy === 'proved_first') {
                if (a.proved !== b.proved) return a.proved ? -1 : 1;
                return a.site_code.localeCompare(b.site_code) || a.site_key.localeCompare(b.site_key);
            }
            if (sortBy === 'law_asc') {
                return a.site_code.localeCompare(b.site_code) || a.site_key.localeCompare(b.site_key);
            }
            if (sortBy === 'family') {
                return a.family.localeCompare(b.family) || a.site_code.localeCompare(b.site_code);
            }
            return a.kind.localeCompare(b.kind) || a.site_code.localeCompare(b.site_code);
        });
        return sorted;
    }, [faults, q, family, kind, law, proved, sortBy]);

    const hasActiveFilters = q.trim() !== '' || family !== 'all' || kind !== 'all' || law !== 'all' || proved !== 'all';

    const resetAll = () => {
        setQ('');
        setFamily('all');
        setKind('all');
        setLaw('all');
        setProved('all');
    };

    const totalByFamily = summary.faults_total || 1;

    return (
        <Layout>
            <header className="border-b border-[#E4E4DF] pb-8">
                <div className="flex flex-wrap items-end justify-between gap-4">
                    <div className="max-w-2xl">
                        <h1 className="font-serif text-4xl font-medium tracking-tight text-[#111827] sm:text-5xl">
                            Errores en el BOE
                        </h1>
                        <p className="mt-2 text-base leading-relaxed text-[#4B5563]">
                            {formatInt(summary.faults_proved_in_lean)} probados por el núcleo de Lean 4 y{' '}
                            {formatInt(summary.faults_recorded)} registrados sin prueba: sentencias del Tribunal
                            Constitucional citadas en el BOE y lecturas del texto revisadas a mano.
                        </p>
                    </div>
                    <div role="status" aria-live="polite" className="card-surface px-4 py-2.5 text-right">
                        <p className="text-xs font-medium text-[#4B5563]">Mostrando</p>
                        <p className="font-mono text-xl font-semibold text-[#111827] tabular-nums">
                            {formatInt(filteredFaults.length)}
                            <span className="text-sm font-normal text-[#4B5563]">
                                {' '}
                                / {formatInt(summary.faults_total)}
                            </span>
                        </p>
                    </div>
                </div>

                {/* Single Unified Family Distribution + Filter */}
                <div className="card-surface mt-6 p-4">
                    <div className="flex h-2.5 w-full overflow-hidden rounded-full bg-[#EFEEEA]" aria-hidden="true">
                        {DISTRIBUTION_ORDER.map((fam) => {
                            const count = summary.by_family[fam] ?? 0;
                            if (count === 0) return null;
                            const pct = (count / totalByFamily) * 100;
                            const color = FAMILY_COLORS[fam]?.bar ?? 'bg-[#4B5563]';
                            return (
                                <div
                                    key={fam}
                                    style={{ width: `${Math.max(pct, 1.5)}%` }}
                                    className={`${color} h-full transition-opacity ${
                                        family !== 'all' && family !== fam ? 'opacity-25' : 'opacity-100'
                                    }`}
                                />
                            );
                        })}
                    </div>

                    <div
                        className="mt-3.5 flex flex-wrap items-center gap-2"
                        role="group"
                        aria-label="Filtrar por familia de error"
                    >
                        <button
                            type="button"
                            aria-pressed={family === 'all'}
                            onClick={() => setFamily('all')}
                            className={`pressable inline-flex min-h-9 items-center gap-1.5 rounded-full border px-3 py-1 text-xs font-medium ${
                                family === 'all'
                                    ? 'border-[#1B3B6F] bg-[#1B3B6F] text-white'
                                    : 'border-[#D5D8DE] bg-[#F7F7F5] text-[#4B5563] hover:border-[#9CA3AF] hover:text-[#111827]'
                            }`}
                        >
                            <span>Todas</span>
                            <span className="font-mono tabular-nums">{summary.faults_total}</span>
                        </button>
                        {DISTRIBUTION_ORDER.map((fam) => {
                            const count = summary.by_family[fam] ?? 0;
                            const active = family === fam;
                            const dot = FAMILY_COLORS[fam]?.dot ?? 'bg-[#4B5563]';
                            return (
                                <button
                                    key={fam}
                                    type="button"
                                    aria-pressed={active}
                                    onClick={() => setFamily(active ? 'all' : fam)}
                                    className={`pressable inline-flex min-h-9 items-center gap-1.5 rounded-full border px-3 py-1 text-xs font-medium ${
                                        active
                                            ? 'border-[#1B3B6F] bg-[#1B3B6F] text-white'
                                            : 'border-[#D5D8DE] bg-white text-[#4B5563] hover:border-[#9CA3AF] hover:text-[#111827]'
                                    }`}
                                >
                                    <span
                                        aria-hidden="true"
                                        className={`h-2 w-2 rounded-full ${active ? 'bg-white' : dot}`}
                                    />
                                    <span>{labelForFamily(fam)}</span>
                                    <span className="font-mono tabular-nums">{count}</span>
                                </button>
                            );
                        })}
                    </div>
                </div>
            </header>

            {/* Filter & Search Bar */}
            <section aria-label="Filtros de búsqueda" className="card-surface mt-6 p-4 sm:p-5">
                <div className="grid gap-3 md:grid-cols-12">
                    <div className="md:col-span-5">
                        <label htmlFor="faults-search" className="block text-xs font-medium text-[#4B5563]">
                            Buscar
                        </label>
                        <input
                            id="faults-search"
                            type="search"
                            value={q}
                            onChange={(e) => setQ(e.target.value)}
                            placeholder="Norma, artículo, cita o BOE-A-..."
                            className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-3 py-2 text-sm text-[#111827] placeholder:text-[#4B5563] focus:bg-white"
                        />
                    </div>

                    <div className="md:col-span-3">
                        <label htmlFor="faults-kind" className="block text-xs font-medium text-[#4B5563]">
                            Tipo
                        </label>
                        <select
                            id="faults-kind"
                            value={kind}
                            onChange={(e) => setKind(e.target.value)}
                            className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-white px-3 py-2 text-sm text-[#111827]"
                        >
                            <option value="all">Todos ({kindsList.length})</option>
                            {kindsList.map(([k, count]) => (
                                <option key={k} value={k}>
                                    {labelForKind(k)} ({count})
                                </option>
                            ))}
                        </select>
                    </div>

                    <div className="md:col-span-2">
                        <label htmlFor="faults-law" className="block text-xs font-medium text-[#4B5563]">
                            Norma
                        </label>
                        <select
                            id="faults-law"
                            value={law}
                            onChange={(e) => setLaw(e.target.value)}
                            className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-white px-3 py-2 text-sm text-[#111827]"
                        >
                            <option value="all">Todas</option>
                            {lawsWithFaults.map((c) => (
                                <option key={c.code} value={c.code}>
                                    {c.code} ({summary.by_law[c.code] ?? c.faults})
                                </option>
                            ))}
                        </select>
                    </div>

                    <div className="md:col-span-2">
                        <label htmlFor="faults-sort" className="block text-xs font-medium text-[#4B5563]">
                            Ordenar
                        </label>
                        <select
                            id="faults-sort"
                            value={sortBy}
                            onChange={(e) => setSortBy(e.target.value as SortMode)}
                            className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-white px-3 py-2 text-sm text-[#111827]"
                        >
                            <option value="proved_first">Probados primero</option>
                            <option value="law_asc">Norma (A a Z)</option>
                            <option value="family">Familia</option>
                            <option value="kind">Tipo</option>
                        </select>
                    </div>
                </div>

                <div className="mt-4 flex flex-wrap items-center justify-between gap-3 border-t border-[#E4E4DF] pt-3.5">
                    <div
                        role="group"
                        aria-label="Filtrar por tipo de verificación"
                        className="inline-flex rounded-lg border border-[#D5D8DE] bg-[#F7F7F5] p-1 text-xs"
                    >
                        {(
                            [
                                ['all', 'Todos'],
                                ['proved', `${PROVED_LABEL} (${formatInt(summary.faults_proved_in_lean)})`],
                                ['recorded', `${RECORDED_LABEL} (${formatInt(summary.faults_recorded)})`],
                            ] as const
                        ).map(([val, label]) => (
                            <button
                                key={val}
                                type="button"
                                aria-pressed={proved === val}
                                onClick={() => setProved(val)}
                                className={`min-h-8 rounded-md px-3 py-1 font-medium transition-colors ${
                                    proved === val
                                        ? 'bg-white text-[#1B3B6F] shadow-[0_1px_2px_rgba(17,24,39,0.06)] ring-1 ring-[#C7D7EE]'
                                        : 'text-[#4B5563] hover:text-[#111827]'
                                }`}
                            >
                                {label}
                            </button>
                        ))}
                    </div>

                    {hasActiveFilters && (
                        <button
                            type="button"
                            onClick={resetAll}
                            className="pressable min-h-9 rounded-lg px-3 py-1.5 text-xs font-semibold text-[#1B3B6F] hover:bg-[#EEF3FA]"
                        >
                            Limpiar filtros
                        </button>
                    )}
                </div>
            </section>

            {/* Fault List */}
            <section aria-label="Resultados de errores" className="mt-6 space-y-4">
                {filteredFaults.map((fault) => {
                    const famStyle = FAMILY_COLORS[fault.family] ?? {
                        badge: 'border-[#E4E4DF] bg-[#F7F7F5] text-[#4B5563]',
                        bar: 'bg-[#4B5563]',
                        dot: 'bg-[#4B5563]',
                    };
                    return (
                        <article key={fault.id} className="card-surface p-5 sm:p-6">
                            <div className="flex flex-wrap items-center justify-between gap-2">
                                <div className="flex flex-wrap items-baseline gap-2">
                                    <Link
                                        href={`/errores/${fault.id}`}
                                        className="font-mono text-sm font-semibold text-[#1B3B6F] hover:underline"
                                    >
                                        {fault.site_code} · {formatProvisionKey(fault.site_key)}
                                        {fault.site_path ? `.${fault.site_path}` : ''}
                                    </Link>
                                    <span className="font-mono text-xs text-[#4B5563]">{fault.site_boe}</span>
                                </div>

                                <div className="flex flex-wrap items-center gap-1.5">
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

                            <h2 className="mt-2.5 text-base leading-snug font-medium text-[#111827]">
                                <Link href={`/errores/${fault.id}`} className="hover:text-[#1B3B6F]">
                                    {faultSummary(fault)}
                                </Link>
                            </h2>

                            {fault.words && (
                                <blockquote className="mt-3 line-clamp-3 rounded-r-md border-l-2 border-[#C7D7EE] bg-[#F7F7F5] py-2 pr-3 pl-3.5 font-serif text-base leading-relaxed italic text-[#374151]">
                                    «{fault.words}»
                                </blockquote>
                            )}

                            <div className="mt-4 flex flex-wrap items-center justify-between gap-3 border-t border-[#E4E4DF] pt-3 text-xs">
                                <div className="flex flex-wrap items-center gap-4">
                                    <Link
                                        href={`/errores/${fault.id}`}
                                        className="font-semibold text-[#1B3B6F] hover:text-[#142C54] hover:underline"
                                    >
                                        Ver ficha →
                                    </Link>
                                    <ExternalLink
                                        href={boeActUrl(fault.site_boe, fault.site_key)}
                                        className="text-[#4B5563] hover:text-[#111827] hover:underline"
                                    >
                                        Texto en BOE
                                    </ExternalLink>
                                    {fault.introduced_by && (
                                        <ExternalLink
                                            href={boeDocUrl(fault.introduced_by)}
                                            className="font-mono text-[#4B5563] hover:text-[#1B3B6F] hover:underline"
                                        >
                                            Última redacción: {fault.introduced_by}
                                        </ExternalLink>
                                    )}
                                </div>
                                <span className="text-[#4B5563]">{labelForKind(fault.kind)}</span>
                            </div>
                        </article>
                    );
                })}

                {filteredFaults.length === 0 && (
                    <div className="card-surface p-10 text-center">
                        <p className="font-serif text-2xl font-medium text-[#111827]">Sin coincidencias</p>
                        <p className="mt-1 text-sm text-[#4B5563]">Ningún fallo coincide con los filtros activos.</p>
                        <button
                            type="button"
                            onClick={resetAll}
                            className="pressable mt-4 min-h-10 rounded-lg bg-[#1B3B6F] px-4 py-2 text-sm font-medium text-white hover:bg-[#142C54]"
                        >
                            Restablecer filtros
                        </button>
                    </div>
                )}
            </section>
        </Layout>
    );
}
