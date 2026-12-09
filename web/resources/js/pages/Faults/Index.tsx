import { Head, Link, router } from '@inertiajs/react';
import { useEffect, useMemo, useRef, useState } from 'react';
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

const FAMILIES = ['all', 'reference', 'numbering', 'wording', 'logic', 'outdated'] as const;
const DISTRIBUTION_ORDER = ['outdated', 'reference', 'numbering', 'logic', 'wording'] as const;

type SortMode = 'proved_first' | 'law_asc' | 'family' | 'kind';

export default function FaultsIndex({ faults, summary, corpus, filters }: FaultsIndexProps) {
    const [q, setQ] = useState(filters.q ?? '');
    const [family, setFamily] = useState(filters.family || 'all');
    const [kind, setKind] = useState(filters.kind || 'all');
    const [law, setLaw] = useState(filters.law || 'all');
    const [proved, setProved] = useState(filters.proved || 'all');
    const [sortBy, setSortBy] = useState<SortMode>('proved_first');

    const isFirstRender = useRef(true);

    // Sync filter state to server/URL so both server-filtered and full-list backends work seamlessly
    const syncFilters = (next: { q: string; family: string; kind: string; law: string; proved: string }) => {
        const params: Record<string, string> = {};
        if (next.q.trim()) params.q = next.q.trim();
        if (next.family && next.family !== 'all') params.family = next.family;
        if (next.kind && next.kind !== 'all') params.kind = next.kind;
        if (next.law && next.law !== 'all') params.law = next.law;
        if (next.proved && next.proved !== 'all') params.proved = next.proved;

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
            <Head title="Catálogo de errores del BOE · Derecho Español en Lean 4" />

            <section className="border-b border-[#E5E2DC] pb-8">
                <p className="font-mono text-[11px] tracking-wider text-[#991B1B] uppercase">
                    Catálogo formal y registral · {formatInt(summary.laws_modelled)} normas
                </p>
                <div className="mt-2 flex flex-wrap items-end justify-between gap-4">
                    <div>
                        <h1 className="font-serif text-4xl tracking-tight text-[#18181B] sm:text-5xl">
                            Errores en la legislación consolidada
                        </h1>
                        <p className="mt-2 max-w-2xl text-sm leading-relaxed text-[#52525B] sm:text-base">
                            {formatInt(summary.faults_proved_in_lean)} defectos estructurales demostrados mecánicamente
                            en Lean 4 (<code className="font-mono text-xs text-[#15803D]">decide +kernel</code>) y{' '}
                            {formatInt(summary.faults_recorded)} hallazgos registrales o semánticos trazados al BOE.
                        </p>
                    </div>
                    <div className="rounded-lg border border-[#E5E2DC] bg-white px-4 py-2.5 text-right">
                        <p className="font-mono text-[10px] tracking-wider text-[#71717A] uppercase">Mostrando</p>
                        <p className="font-mono text-xl font-semibold text-[#18181B] tabular-nums">
                            {formatInt(filteredFaults.length)}{' '}
                            <span className="text-sm font-normal text-[#71717A]">
                                / {formatInt(summary.faults_total)}
                            </span>
                        </p>
                    </div>
                </div>

                {/* Family Distribution Bar */}
                <div className="mt-6 rounded-lg border border-[#E5E2DC] bg-white p-4">
                    <div className="flex items-center justify-between text-xs">
                        <span className="font-medium text-[#18181B]">Distribución por familia de fallo</span>
                        <span className="font-mono text-[11px] text-[#71717A]">
                            Haz clic en una familia para filtrar
                        </span>
                    </div>
                    <div className="mt-2.5 flex h-2.5 w-full overflow-hidden rounded-full bg-[#F4F1EA]">
                        {DISTRIBUTION_ORDER.map((fam) => {
                            const count = summary.by_family[fam] ?? 0;
                            if (count === 0) return null;
                            const pct = (count / totalByFamily) * 100;
                            const color = FAMILY_COLORS[fam]?.bar ?? 'bg-[#52525B]';
                            return (
                                <button
                                    key={fam}
                                    type="button"
                                    title={`${labelForFamily(fam)}: ${count}`}
                                    onClick={() => setFamily(family === fam ? 'all' : fam)}
                                    style={{ width: `${Math.max(pct, 1.5)}%` }}
                                    className={`${color} h-full transition-opacity hover:opacity-80 ${
                                        family !== 'all' && family !== fam ? 'opacity-30' : 'opacity-100'
                                    }`}
                                />
                            );
                        })}
                    </div>
                    <div className="mt-3 flex flex-wrap gap-x-5 gap-y-1.5 text-xs">
                        {DISTRIBUTION_ORDER.map((fam) => {
                            const count = summary.by_family[fam] ?? 0;
                            const dot = FAMILY_COLORS[fam]?.dot ?? 'bg-[#52525B]';
                            return (
                                <button
                                    key={fam}
                                    type="button"
                                    onClick={() => setFamily(family === fam ? 'all' : fam)}
                                    className={`inline-flex items-center gap-1.5 transition ${
                                        family === fam
                                            ? 'font-semibold text-[#991B1B]'
                                            : 'text-[#52525B] hover:text-[#18181B]'
                                    }`}
                                >
                                    <span className={`h-2 w-2 rounded-full ${dot}`} />
                                    <span>{labelForFamily(fam)}</span>
                                    <span className="font-mono text-[11px] text-[#71717A] tabular-nums">({count})</span>
                                </button>
                            );
                        })}
                    </div>
                </div>
            </section>

            {/* Filter & Search Bar */}
            <section className="mt-6 rounded-lg border border-[#E5E2DC] bg-white p-4 sm:p-5">
                <div className="grid gap-3 md:grid-cols-12">
                    <div className="md:col-span-5">
                        <label htmlFor="faults-search" className="sr-only">
                            Buscar fallos
                        </label>
                        <input
                            id="faults-search"
                            type="search"
                            value={q}
                            onChange={(e) => setQ(e.target.value)}
                            placeholder="Buscar por norma, artículo, cita del BOE, nota o BOE-A-..."
                            className="w-full rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-3 py-2 text-sm text-[#18181B] placeholder:text-[#71717A] focus:border-[#991B1B] focus:bg-white focus:outline-none"
                        />
                    </div>

                    <div className="md:col-span-3">
                        <label htmlFor="faults-kind" className="sr-only">
                            Filtrar por tipo
                        </label>
                        <select
                            id="faults-kind"
                            value={kind}
                            onChange={(e) => setKind(e.target.value)}
                            className="w-full rounded-md border border-[#E5E2DC] bg-white px-3 py-2 text-sm text-[#18181B] focus:border-[#991B1B] focus:outline-none"
                        >
                            <option value="all">Todos los tipos ({kindsList.length})</option>
                            {kindsList.map(([k, count]) => (
                                <option key={k} value={k}>
                                    {labelForKind(k)} ({count})
                                </option>
                            ))}
                        </select>
                    </div>

                    <div className="md:col-span-2">
                        <label htmlFor="faults-law" className="sr-only">
                            Filtrar por ley
                        </label>
                        <select
                            id="faults-law"
                            value={law}
                            onChange={(e) => setLaw(e.target.value)}
                            className="w-full rounded-md border border-[#E5E2DC] bg-white px-3 py-2 text-sm text-[#18181B] focus:border-[#991B1B] focus:outline-none"
                        >
                            <option value="all">Todas las leyes</option>
                            {lawsWithFaults.map((c) => (
                                <option key={c.code} value={c.code}>
                                    {c.code} ({summary.by_law[c.code] ?? c.faults})
                                </option>
                            ))}
                        </select>
                    </div>

                    <div className="md:col-span-2">
                        <label htmlFor="faults-sort" className="sr-only">
                            Ordenar resultados
                        </label>
                        <select
                            id="faults-sort"
                            value={sortBy}
                            onChange={(e) => setSortBy(e.target.value as SortMode)}
                            className="w-full rounded-md border border-[#E5E2DC] bg-white px-3 py-2 text-sm text-[#18181B] focus:border-[#991B1B] focus:outline-none"
                        >
                            <option value="proved_first">Probados primero</option>
                            <option value="law_asc">Por norma (A–Z)</option>
                            <option value="family">Por familia</option>
                            <option value="kind">Por tipo</option>
                        </select>
                    </div>
                </div>

                <div className="mt-4 flex flex-wrap items-center justify-between gap-3 border-t border-[#E5E2DC]/80 pt-3.5">
                    {/* Family pills */}
                    <div className="flex flex-wrap gap-1.5">
                        {FAMILIES.map((fam) => {
                            const active = family === fam;
                            const count = fam === 'all' ? summary.faults_total : (summary.by_family[fam] ?? 0);
                            return (
                                <button
                                    key={fam}
                                    type="button"
                                    onClick={() => setFamily(fam)}
                                    className={`inline-flex items-center gap-1.5 rounded-full border px-3 py-1 text-xs font-medium transition ${
                                        active
                                            ? 'border-[#991B1B] bg-[#991B1B] text-white'
                                            : 'border-[#E5E2DC] bg-[#FAF9F6] text-[#52525B] hover:border-[#D4D0C8] hover:text-[#18181B]'
                                    }`}
                                >
                                    <span>{labelForFamily(fam)}</span>
                                    <span
                                        className={`font-mono text-[10px] tabular-nums ${
                                            active ? 'text-white/80' : 'text-[#71717A]'
                                        }`}
                                    >
                                        {count}
                                    </span>
                                </button>
                            );
                        })}
                    </div>

                    {/* Basis toggle */}
                    <div className="flex flex-wrap items-center gap-2">
                        <div className="inline-flex rounded-md border border-[#E5E2DC] bg-[#FAF9F6] p-0.5 text-xs">
                            {(
                                [
                                    ['all', 'Todos'],
                                    ['proved', 'Probados en Lean'],
                                    ['recorded', 'Registro oficial'],
                                ] as const
                            ).map(([val, label]) => (
                                <button
                                    key={val}
                                    type="button"
                                    onClick={() => setProved(val)}
                                    className={`rounded px-2.5 py-1 font-medium transition ${
                                        proved === val
                                            ? 'bg-white text-[#18181B] shadow-2xs ring-1 ring-[#E5E2DC]'
                                            : 'text-[#52525B] hover:text-[#18181B]'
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
                                className="rounded-md px-2.5 py-1 text-xs font-medium text-[#991B1B] hover:bg-[#FEF2F2]"
                            >
                                Limpiar filtros
                            </button>
                        )}
                    </div>
                </div>
            </section>

            {/* Fault List */}
            <section className="mt-6 space-y-3">
                {filteredFaults.map((fault) => {
                    const famStyle = FAMILY_COLORS[fault.family] ?? {
                        badge: 'border-[#E5E2DC] bg-[#FAF9F6] text-[#52525B]',
                        bar: 'bg-[#52525B]',
                        dot: 'bg-[#52525B]',
                    };
                    return (
                        <article
                            key={fault.id}
                            className="rounded-lg border border-[#E5E2DC] bg-white p-5 transition hover:border-[#D4D0C8]"
                        >
                            <div className="flex flex-wrap items-center justify-between gap-2">
                                <div className="flex flex-wrap items-center gap-2">
                                    {fault.proved ? (
                                        <span className="inline-flex items-center gap-1 rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-2.5 py-0.5 font-mono text-[11px] font-semibold text-[#15803D]">
                                            <span className="h-1.5 w-1.5 rounded-full bg-[#15803D]" />
                                            Probado en Lean
                                        </span>
                                    ) : (
                                        <span className="inline-flex items-center gap-1 rounded-full border border-[#FDE68A] bg-[#FFFBEB] px-2.5 py-0.5 font-mono text-[11px] font-semibold text-[#B45309]">
                                            <span className="h-1.5 w-1.5 rounded-full bg-[#B45309]" />
                                            Registro oficial / semántico
                                        </span>
                                    )}
                                    <span
                                        className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-[11px] font-medium ${famStyle.badge}`}
                                    >
                                        {labelForFamily(fault.family)}
                                    </span>
                                    <span className="rounded-full border border-[#E5E2DC] bg-[#FAF9F6] px-2.5 py-0.5 font-mono text-[11px] text-[#52525B]">
                                        {labelForKind(fault.kind)}
                                    </span>
                                </div>

                                {fault.introduced_by && (
                                    <a
                                        href={boeDocUrl(fault.introduced_by)}
                                        target="_blank"
                                        rel="noreferrer"
                                        className="rounded border border-[#E5E2DC] bg-[#FAF9F6] px-2 py-0.5 font-mono text-[11px] text-[#52525B] transition hover:border-[#991B1B]/40 hover:text-[#991B1B]"
                                        title="Norma que introdujo la redacción afectada"
                                    >
                                        Introducido: {fault.introduced_by} ↗
                                    </a>
                                )}
                            </div>

                            <div className="mt-3 flex flex-wrap items-baseline gap-x-2.5 gap-y-1">
                                <Link
                                    href={`/errores/${fault.id}`}
                                    className="font-mono text-sm font-semibold text-[#991B1B] hover:underline"
                                >
                                    {fault.site_code} · {formatProvisionKey(fault.site_key)}
                                    {fault.site_path ? `.${fault.site_path}` : ''}
                                </Link>
                                <span className="font-mono text-xs text-[#71717A]">{fault.site_boe}</span>
                            </div>

                            <p className="mt-1.5 text-sm font-medium text-[#18181B]">
                                <Link href={`/errores/${fault.id}`} className="hover:text-[#991B1B]">
                                    {fault.note}
                                </Link>
                            </p>

                            {fault.words && (
                                <blockquote className="mt-3 border-l-2 border-[#E5E2DC] bg-[#FAF9F6]/70 py-2 pr-3 pl-3.5 font-serif text-[15px] leading-relaxed italic text-[#52525B]">
                                    «{fault.words}»
                                </blockquote>
                            )}

                            <div className="mt-4 flex flex-wrap items-center justify-between gap-3 border-t border-[#E5E2DC]/70 pt-3 text-xs">
                                <div className="flex items-center gap-4">
                                    <Link
                                        href={`/errores/${fault.id}`}
                                        className="font-medium text-[#991B1B] hover:text-[#7F1D1D]"
                                    >
                                        Ver ficha técnica y evidencia →
                                    </Link>
                                    <a
                                        href={boeActUrl(fault.site_boe, fault.site_key)}
                                        target="_blank"
                                        rel="noreferrer"
                                        className="text-[#52525B] hover:text-[#18181B]"
                                    >
                                        Texto consolidado en BOE ↗
                                    </a>
                                </div>
                                <span className="font-mono text-[11px] text-[#71717A]">ID {fault.id}</span>
                            </div>
                        </article>
                    );
                })}

                {filteredFaults.length === 0 && (
                    <div className="rounded-lg border border-[#E5E2DC] bg-white p-10 text-center">
                        <p className="font-serif text-2xl text-[#18181B]">Sin coincidencias</p>
                        <p className="mt-1 text-sm text-[#52525B]">
                            Ningún hallazgo cumple los criterios de búsqueda seleccionados.
                        </p>
                        <button
                            type="button"
                            onClick={resetAll}
                            className="mt-4 rounded-md bg-[#18181B] px-4 py-2 text-xs font-medium text-white hover:bg-[#27272A]"
                        >
                            Restablecer filtros
                        </button>
                    </div>
                )}
            </section>
        </Layout>
    );
}
