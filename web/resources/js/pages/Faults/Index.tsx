import { Head, Link, router } from '@inertiajs/react';
import { useEffect, useMemo, useRef, useState } from 'react';
import ExternalLink from '../../components/ExternalLink';
import Layout from '../../components/Layout';
import {
    boeActUrl,
    boeDocUrl,
    FAMILY_COLORS,
    formatInt,
    formatProvisionKey,
    labelForFamily,
    labelForKind,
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
            <Head title="Errores en el BOE · Derecho Español en Lean 4" />

            <header className="border-b border-[#E5E2DC] pb-8">
                <div className="flex flex-wrap items-end justify-between gap-4">
                    <div className="max-w-2xl">
                        <h1 className="font-serif text-4xl tracking-tight text-[#18181B] sm:text-5xl">
                            Errores en el BOE
                        </h1>
                        <p className="mt-2 text-base leading-relaxed text-[#57534E]">
                            {formatInt(summary.faults_proved_in_lean)} demostrados en Lean 4 y{' '}
                            {formatInt(summary.faults_recorded)} procedentes de metadatos del BOE y auditorías
                            semánticas.
                        </p>
                    </div>
                    <div role="status" aria-live="polite" className="card-surface px-4 py-2.5 text-right">
                        <p className="text-xs font-medium text-[#57534E]">Mostrando</p>
                        <p className="font-mono text-xl font-semibold text-[#18181B] tabular-nums">
                            {formatInt(filteredFaults.length)}
                            <span className="text-sm font-normal text-[#57534E]">
                                {' '}
                                / {formatInt(summary.faults_total)}
                            </span>
                        </p>
                    </div>
                </div>

                {/* Single Unified Family Distribution + Filter */}
                <div className="card-surface mt-6 p-4">
                    <div className="flex h-2.5 w-full overflow-hidden rounded-full bg-[#EFECE6]" aria-hidden="true">
                        {DISTRIBUTION_ORDER.map((fam) => {
                            const count = summary.by_family[fam] ?? 0;
                            if (count === 0) return null;
                            const pct = (count / totalByFamily) * 100;
                            const color = FAMILY_COLORS[fam]?.bar ?? 'bg-[#57534E]';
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
                                    ? 'border-[#991B1B] bg-[#991B1B] text-white'
                                    : 'border-[#D6D0C4] bg-[#FAF9F6] text-[#57534E] hover:border-[#9C958B] hover:text-[#18181B]'
                            }`}
                        >
                            <span>Todas</span>
                            <span className="font-mono tabular-nums">{summary.faults_total}</span>
                        </button>
                        {DISTRIBUTION_ORDER.map((fam) => {
                            const count = summary.by_family[fam] ?? 0;
                            const active = family === fam;
                            const dot = FAMILY_COLORS[fam]?.dot ?? 'bg-[#57534E]';
                            return (
                                <button
                                    key={fam}
                                    type="button"
                                    aria-pressed={active}
                                    onClick={() => setFamily(active ? 'all' : fam)}
                                    className={`pressable inline-flex min-h-9 items-center gap-1.5 rounded-full border px-3 py-1 text-xs font-medium ${
                                        active
                                            ? 'border-[#991B1B] bg-[#991B1B] text-white'
                                            : 'border-[#D6D0C4] bg-white text-[#57534E] hover:border-[#9C958B] hover:text-[#18181B]'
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
                        <label htmlFor="faults-search" className="block text-xs font-medium text-[#57534E]">
                            Buscar
                        </label>
                        <input
                            id="faults-search"
                            type="search"
                            value={q}
                            onChange={(e) => setQ(e.target.value)}
                            placeholder="Norma, artículo, cita o BOE-A-..."
                            className="mt-1 min-h-10 w-full rounded-lg border border-[#C8C2B8] bg-[#FAF9F6] px-3 py-2 text-sm text-[#18181B] placeholder:text-[#57534E] focus:bg-white"
                        />
                    </div>

                    <div className="md:col-span-3">
                        <label htmlFor="faults-kind" className="block text-xs font-medium text-[#57534E]">
                            Tipo
                        </label>
                        <select
                            id="faults-kind"
                            value={kind}
                            onChange={(e) => setKind(e.target.value)}
                            className="mt-1 min-h-10 w-full rounded-lg border border-[#C8C2B8] bg-white px-3 py-2 text-sm text-[#18181B]"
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
                        <label htmlFor="faults-law" className="block text-xs font-medium text-[#57534E]">
                            Norma
                        </label>
                        <select
                            id="faults-law"
                            value={law}
                            onChange={(e) => setLaw(e.target.value)}
                            className="mt-1 min-h-10 w-full rounded-lg border border-[#C8C2B8] bg-white px-3 py-2 text-sm text-[#18181B]"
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
                        <label htmlFor="faults-sort" className="block text-xs font-medium text-[#57534E]">
                            Ordenar
                        </label>
                        <select
                            id="faults-sort"
                            value={sortBy}
                            onChange={(e) => setSortBy(e.target.value as SortMode)}
                            className="mt-1 min-h-10 w-full rounded-lg border border-[#C8C2B8] bg-white px-3 py-2 text-sm text-[#18181B]"
                        >
                            <option value="proved_first">Probados primero</option>
                            <option value="law_asc">Norma (A–Z)</option>
                            <option value="family">Familia</option>
                            <option value="kind">Tipo</option>
                        </select>
                    </div>
                </div>

                <div className="mt-4 flex flex-wrap items-center justify-between gap-3 border-t border-[#E5E2DC] pt-3.5">
                    <div
                        role="group"
                        aria-label="Filtrar por tipo de verificación"
                        className="inline-flex rounded-lg border border-[#D6D0C4] bg-[#FAF9F6] p-1 text-xs"
                    >
                        {(
                            [
                                ['all', 'Todos'],
                                ['proved', 'Probados en Lean'],
                                ['recorded', 'Registro BOE'],
                            ] as const
                        ).map(([val, label]) => (
                            <button
                                key={val}
                                type="button"
                                aria-pressed={proved === val}
                                onClick={() => setProved(val)}
                                className={`min-h-8 rounded-md px-3 py-1 font-medium transition-colors ${
                                    proved === val
                                        ? 'bg-white text-[#18181B] shadow-[0_1px_2px_rgba(24,24,27,0.06)] ring-1 ring-[#D6D0C4]'
                                        : 'text-[#57534E] hover:text-[#18181B]'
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
                            className="pressable min-h-9 rounded-lg px-3 py-1.5 text-xs font-semibold text-[#991B1B] hover:bg-[#FEF2F2]"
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
                        badge: 'border-[#E5E2DC] bg-[#FAF9F6] text-[#57534E]',
                        bar: 'bg-[#57534E]',
                        dot: 'bg-[#57534E]',
                    };
                    return (
                        <article key={fault.id} className="card-surface p-5 sm:p-6">
                            <div className="flex flex-wrap items-center justify-between gap-2">
                                <div className="flex flex-wrap items-baseline gap-2">
                                    <Link
                                        href={`/errores/${fault.id}`}
                                        className="font-mono text-sm font-semibold text-[#991B1B] hover:underline"
                                    >
                                        {fault.site_code} · {formatProvisionKey(fault.site_key)}
                                        {fault.site_path ? `.${fault.site_path}` : ''}
                                    </Link>
                                    <span className="font-mono text-xs text-[#57534E]">{fault.site_boe}</span>
                                </div>

                                <div className="flex flex-wrap items-center gap-1.5">
                                    <span
                                        className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${
                                            fault.proved
                                                ? 'border-[#BBF7D0] bg-[#F0FDF4] text-[#166534]'
                                                : 'border-[#FDE68A] bg-[#FFFBEB] text-[#92400E]'
                                        }`}
                                    >
                                        {fault.proved ? 'Probado en Lean' : 'Registro BOE'}
                                    </span>
                                    <span
                                        className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-xs font-medium ${famStyle.badge}`}
                                    >
                                        {labelForFamily(fault.family)}
                                    </span>
                                </div>
                            </div>

                            <h2 className="mt-2.5 text-base leading-snug font-medium text-[#18181B]">
                                <Link href={`/errores/${fault.id}`} className="hover:text-[#991B1B]">
                                    {fault.note}
                                </Link>
                            </h2>

                            {fault.words && (
                                <blockquote className="mt-3 line-clamp-3 rounded-r-md border-l-2 border-[#D6D0C4] bg-[#FAF9F6] py-2 pr-3 pl-3.5 font-serif text-base leading-relaxed italic text-[#57534E]">
                                    «{fault.words}»
                                </blockquote>
                            )}

                            <div className="mt-4 flex flex-wrap items-center justify-between gap-3 border-t border-[#E5E2DC] pt-3 text-xs">
                                <div className="flex flex-wrap items-center gap-4">
                                    <Link
                                        href={`/errores/${fault.id}`}
                                        className="font-semibold text-[#991B1B] hover:text-[#7F1D1D] hover:underline"
                                    >
                                        Ver ficha →
                                    </Link>
                                    <ExternalLink
                                        href={boeActUrl(fault.site_boe, fault.site_key)}
                                        className="text-[#57534E] hover:text-[#18181B] hover:underline"
                                    >
                                        Texto en BOE
                                    </ExternalLink>
                                    {fault.introduced_by && (
                                        <ExternalLink
                                            href={boeDocUrl(fault.introduced_by)}
                                            className="font-mono text-[#57534E] hover:text-[#991B1B] hover:underline"
                                        >
                                            Origen: {fault.introduced_by}
                                        </ExternalLink>
                                    )}
                                </div>
                                <span className="text-[#57534E]">{labelForKind(fault.kind)}</span>
                            </div>
                        </article>
                    );
                })}

                {filteredFaults.length === 0 && (
                    <div className="card-surface p-10 text-center">
                        <p className="font-serif text-2xl text-[#18181B]">Sin coincidencias</p>
                        <p className="mt-1 text-sm text-[#57534E]">Ningún fallo coincide con los filtros activos.</p>
                        <button
                            type="button"
                            onClick={resetAll}
                            className="pressable mt-4 min-h-10 rounded-lg bg-[#18181B] px-4 py-2 text-sm font-medium text-white hover:bg-[#27272A]"
                        >
                            Restablecer filtros
                        </button>
                    </div>
                )}
            </section>
        </Layout>
    );
}
