import { Head } from '@inertiajs/react';
import { useMemo, useState } from 'react';
import Layout from '../../components/Layout';
import { formatInt, labelForKind } from '../../lib/format';
import type { BillLintFault } from '../../types';

interface BillLintProps {
    originalFaults: BillLintFault[];
    revisedFaults: unknown[];
    bills: Array<Record<string, unknown>>;
}

function readString(obj: Record<string, unknown>, key: string): string {
    const val = obj[key];
    return typeof val === 'string' ? val : '';
}

export default function BillLintShow({ originalFaults, revisedFaults, bills }: BillLintProps) {
    const [mode, setMode] = useState<'original' | 'revised'>('original');
    const [billQuery, setBillQuery] = useState('');
    const [procFilter, setProcFilter] = useState('all');

    const normalizedBills = useMemo(() => {
        return bills.map((b, idx) => ({
            key: readString(b, 'expediente') || String(idx),
            expediente: readString(b, 'expediente'),
            tipo: readString(b, 'tipo'),
            titulo: readString(b, 'titulo'),
            situacion: readString(b, 'situacion'),
            fecha: readString(b, 'fecha_presentacion'),
            comision: readString(b, 'comision'),
            procedimiento: readString(b, 'procedimiento'),
            url: readString(b, 'url'),
            xmlUrl: readString(b, 'xml_url'),
        }));
    }, [bills]);

    const filteredBills = useMemo(() => {
        const q = billQuery.trim().toLowerCase();
        return normalizedBills.filter((b) => {
            if (procFilter === 'urgente' && !b.procedimiento.toLowerCase().includes('urgente')) return false;
            if (procFilter === 'ordinario' && !b.procedimiento.toLowerCase().includes('ordinario')) return false;
            if (procFilter === 'lectura' && !b.procedimiento.toLowerCase().includes('lectura')) return false;
            if (procFilter === 'veto' && !b.situacion.toLowerCase().includes('veto')) return false;
            if (!q) return true;
            return (
                b.expediente.toLowerCase().includes(q) ||
                b.titulo.toLowerCase().includes(q) ||
                b.comision.toLowerCase().includes(q) ||
                b.situacion.toLowerCase().includes(q)
            );
        });
    }, [normalizedBills, billQuery, procFilter]);

    return (
        <Layout>
            <Head title="BillLint · Linter legislativo en Lean 4" />

            {/* Editorial Header */}
            <header className="border-b border-[#E5E2DC] pb-8">
                <div className="flex flex-wrap items-center gap-2">
                    <span className="rounded-full border border-[#FDE68A] bg-[#FFFBEB] px-3 py-0.5 font-mono text-[11px] font-semibold tracking-wider text-[#B45309] uppercase">
                        BillLint · Técnica normativa verificada
                    </span>
                    <span className="rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-3 py-0.5 font-mono text-[11px] font-medium text-[#15803D]">
                        theorem revised_passes
                    </span>
                </div>
                <h1 className="mt-3 font-serif text-4xl tracking-tight text-[#18181B] sm:text-5xl">
                    Linter legislativo previo al BOE
                </h1>
                <p className="mt-3 max-w-3xl text-base leading-relaxed text-[#52525B]">
                    Comprobador formal escrito en Lean 4 para detectar defectos de técnica normativa en Proyectos de Ley
                    antes de su publicación: numeraciones duplicadas, saltos de apartados, remisiones inexistentes,
                    referencias a preceptos derogados, palabras omitidas y contradicciones internas.
                </p>
            </header>

            {/* Interactive Draft Comparison Toggle */}
            <section className="mt-8">
                <div className="grid gap-3 md:grid-cols-2">
                    <button
                        type="button"
                        onClick={() => setMode('original')}
                        className={`rounded-lg border p-5 text-left transition ${
                            mode === 'original'
                                ? 'border-[#991B1B] bg-[#FEF2F2] ring-1 ring-[#991B1B]'
                                : 'border-[#E5E2DC] bg-white hover:border-[#D4D0C8]'
                        }`}
                    >
                        <div className="flex items-center justify-between gap-2">
                            <span className="font-mono text-xs font-semibold text-[#991B1B]">Borrador Original</span>
                            <span className="rounded-full border border-[#FECACA] bg-white px-2.5 py-0.5 font-mono text-[11px] font-semibold text-[#991B1B] tabular-nums">
                                {originalFaults.length} defectos probados en Lean
                            </span>
                        </div>
                        <p className="mt-2 text-xs leading-relaxed text-[#52525B]">
                            Texto de anteproyecto con las siete familias de defectos reales observadas en el corpus
                            histórico del BOE, demostrados mecánicamente antes de su enmienda.
                        </p>
                    </button>

                    <button
                        type="button"
                        onClick={() => setMode('revised')}
                        className={`rounded-lg border p-5 text-left transition ${
                            mode === 'revised'
                                ? 'border-[#15803D] bg-[#F0FDF4] ring-1 ring-[#15803D]'
                                : 'border-[#E5E2DC] bg-white hover:border-[#D4D0C8]'
                        }`}
                    >
                        <div className="flex items-center justify-between gap-2">
                            <span className="font-mono text-xs font-semibold text-[#15803D]">Texto Revisado</span>
                            <span className="rounded-full border border-[#BBF7D0] bg-white px-2.5 py-0.5 font-mono text-[11px] font-semibold text-[#15803D] tabular-nums">
                                {revisedFaults.length} defectos · revised_passes
                            </span>
                        </div>
                        <p className="mt-2 text-xs leading-relaxed text-[#52525B]">
                            Tras aplicar las enmiendas técnicas sugeridas, el núcleo de Lean demuestra que la lista de
                            incidencias del borrador revisado es exactamente vacía.
                        </p>
                    </button>
                </div>

                {mode === 'original' ? (
                    <div className="mt-5 space-y-3">
                        {originalFaults.map((fault, idx) => (
                            <article
                                key={`${fault.kind}-${fault.site}-${idx}`}
                                className="rounded-lg border border-[#E5E2DC] bg-white p-5"
                            >
                                <div className="flex flex-wrap items-center justify-between gap-2">
                                    <div className="flex flex-wrap items-center gap-2">
                                        <span className="inline-flex h-6 w-6 items-center justify-center rounded-full bg-[#FEF2F2] font-mono text-xs font-semibold text-[#991B1B]">
                                            {idx + 1}
                                        </span>
                                        <span className="rounded-full border border-[#FECACA] bg-[#FEF2F2] px-2.5 py-0.5 font-mono text-[11px] font-semibold text-[#991B1B]">
                                            {fault.kind}
                                        </span>
                                        <span className="text-xs font-medium text-[#52525B]">
                                            {labelForKind(fault.kind)}
                                        </span>
                                    </div>
                                    <div className="flex items-center gap-2 font-mono text-xs text-[#52525B]">
                                        <span>
                                            Sitio: <strong className="text-[#18181B]">{fault.site}</strong>
                                        </span>
                                        {fault.target && (
                                            <span>
                                                · Objetivo: <strong className="text-[#991B1B]">{fault.target}</strong>
                                            </span>
                                        )}
                                    </div>
                                </div>

                                <p className="mt-3 text-sm font-medium text-[#18181B]">{fault.message}</p>

                                <div className="mt-3 rounded-md border border-[#BBF7D0] bg-[#F0FDF4]/60 px-3.5 py-2.5 text-xs text-[#15803D]">
                                    <span className="font-mono font-semibold uppercase">Enmienda técnica: </span>
                                    <span className="text-[#18181B]">{fault.fix}</span>
                                </div>
                            </article>
                        ))}
                    </div>
                ) : (
                    <div className="mt-5 rounded-lg border border-[#BBF7D0] bg-white p-8">
                        <div className="flex flex-wrap items-center justify-between gap-4">
                            <div>
                                <span className="inline-flex items-center gap-1.5 rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-3 py-1 font-mono text-xs font-semibold text-[#15803D]">
                                    <span className="h-2 w-2 rounded-full bg-[#15803D]" />0 defectos detectados
                                </span>
                                <h2 className="mt-3 font-serif text-3xl text-[#18181B]">
                                    Texto listo para tramitación parlamentaria
                                </h2>
                                <p className="mt-2 max-w-2xl text-sm leading-relaxed text-[#52525B]">
                                    Todas las remisiones internas y externas resuelven a preceptos activos del corpus
                                    BOE, la numeración es estrictamente correlativa y sin duplicados, y no subsisten
                                    contradicciones ni omisiones léxicas.
                                </p>
                            </div>
                        </div>

                        <pre className="mt-5 overflow-x-auto rounded-md border border-[#E5E2DC] bg-[#FAF9F6] p-4 font-mono text-xs leading-relaxed text-[#18181B]">
                            <code>{`theorem revised_passes : BillLint.lint corpus revisedBill = [] := by\n  decide +kernel`}</code>
                        </pre>
                    </div>
                )}
            </section>

            {/* XV Legislatura Proyectos de Ley Table */}
            <section className="mt-12">
                <div className="flex flex-wrap items-end justify-between gap-4">
                    <div>
                        <p className="font-mono text-[11px] tracking-wider text-[#991B1B] uppercase">
                            Cortes Generales / Senado Open Data · XV Legislatura
                        </p>
                        <h2 className="mt-1 font-serif text-3xl text-[#18181B]">
                            Proyectos de Ley ({formatInt(bills.length)} iniciativas)
                        </h2>
                    </div>

                    <div className="w-full sm:w-72">
                        <input
                            type="search"
                            value={billQuery}
                            onChange={(e) => setBillQuery(e.target.value)}
                            placeholder="Buscar expediente, título o comisión…"
                            aria-label="Buscar proyectos de ley"
                            className="w-full rounded-md border border-[#E5E2DC] bg-white px-3 py-1.5 text-sm text-[#18181B] placeholder:text-[#71717A] focus:border-[#991B1B] focus:outline-none"
                        />
                    </div>
                </div>

                <div className="mt-4 flex flex-wrap gap-2">
                    {(
                        [
                            ['all', 'Todos'],
                            ['urgente', 'Procedimiento urgente'],
                            ['ordinario', 'Ordinario'],
                            ['lectura', 'Lectura única'],
                            ['veto', 'Veto del Senado'],
                        ] as const
                    ).map(([val, label]) => (
                        <button
                            key={val}
                            type="button"
                            onClick={() => setProcFilter(val)}
                            className={`rounded-full border px-3 py-1 text-xs font-medium transition ${
                                procFilter === val
                                    ? 'border-[#991B1B] bg-[#991B1B] text-white'
                                    : 'border-[#E5E2DC] bg-white text-[#52525B] hover:border-[#D4D0C8] hover:text-[#18181B]'
                            }`}
                        >
                            {label}
                        </button>
                    ))}
                </div>

                <div className="mt-4 overflow-hidden rounded-lg border border-[#E5E2DC] bg-white">
                    <div className="overflow-x-auto">
                        <table className="min-w-full divide-y divide-[#E5E2DC] text-left text-sm">
                            <thead className="bg-[#FAF9F6] font-mono text-[11px] tracking-wider text-[#52525B] uppercase">
                                <tr>
                                    <th className="px-4 py-3 font-semibold">Expediente</th>
                                    <th className="px-4 py-3 font-semibold">Proyecto de Ley y comisión</th>
                                    <th className="px-4 py-3 font-semibold">Procedimiento / Estado</th>
                                    <th className="px-4 py-3 text-right font-semibold">Fecha</th>
                                    <th className="px-4 py-3 text-right font-semibold">Fuentes</th>
                                </tr>
                            </thead>
                            <tbody className="divide-y divide-[#E5E2DC]/80">
                                {filteredBills.map((bill) => {
                                    const isVeto = bill.situacion.toLowerCase().includes('veto');
                                    return (
                                        <tr key={bill.key} className="transition hover:bg-[#FAF9F6]/80">
                                            <td className="px-4 py-3 align-top font-mono text-xs font-semibold whitespace-nowrap text-[#991B1B]">
                                                {bill.expediente}
                                            </td>
                                            <td className="px-4 py-3 align-top">
                                                <p className="text-sm font-medium leading-snug text-[#18181B]">
                                                    {bill.titulo}
                                                </p>
                                                {bill.comision && (
                                                    <p className="mt-1 text-xs text-[#71717A]">{bill.comision}</p>
                                                )}
                                            </td>
                                            <td className="px-4 py-3 align-top">
                                                <div className="flex flex-col items-start gap-1">
                                                    {bill.procedimiento && (
                                                        <span className="rounded border border-[#E5E2DC] bg-[#FAF9F6] px-2 py-0.5 font-mono text-[10px] text-[#52525B]">
                                                            {bill.procedimiento}
                                                        </span>
                                                    )}
                                                    <span
                                                        className={`rounded-full border px-2 py-0.5 text-[11px] font-medium ${
                                                            isVeto
                                                                ? 'border-[#FECACA] bg-[#FEF2F2] text-[#991B1B]'
                                                                : 'border-[#E5E2DC] bg-white text-[#52525B]'
                                                        }`}
                                                    >
                                                        {bill.situacion}
                                                    </span>
                                                </div>
                                            </td>
                                            <td className="px-4 py-3 text-right align-top font-mono text-xs whitespace-nowrap text-[#52525B] tabular-nums">
                                                {bill.fecha}
                                            </td>
                                            <td className="px-4 py-3 text-right align-top font-mono text-xs whitespace-nowrap">
                                                <div className="flex flex-col items-end gap-1">
                                                    {bill.url && (
                                                        <a
                                                            href={bill.url}
                                                            target="_blank"
                                                            rel="noreferrer"
                                                            className="text-[#991B1B] hover:underline"
                                                        >
                                                            Ficha ↗
                                                        </a>
                                                    )}
                                                    {bill.xmlUrl && (
                                                        <a
                                                            href={bill.xmlUrl}
                                                            target="_blank"
                                                            rel="noreferrer"
                                                            className="text-[#71717A] hover:text-[#18181B]"
                                                        >
                                                            XML ↗
                                                        </a>
                                                    )}
                                                </div>
                                            </td>
                                        </tr>
                                    );
                                })}
                                {filteredBills.length === 0 && (
                                    <tr>
                                        <td colSpan={5} className="px-4 py-8 text-center text-sm text-[#71717A]">
                                            No hay proyectos de ley que coincidan con los filtros seleccionados.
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
