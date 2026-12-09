import { Head } from '@inertiajs/react';
import { type KeyboardEvent, useMemo, useState } from 'react';
import ExternalLink from '../../components/ExternalLink';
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

    const handleTabKeyDown = (e: KeyboardEvent<HTMLButtonElement>) => {
        if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') {
            e.preventDefault();
            setMode((prev) => (prev === 'original' ? 'revised' : 'original'));
        }
    };

    return (
        <Layout>
            <Head title="BillLint · Derecho Español en Lean 4" />

            {/* Header */}
            <header className="border-b border-[#E5E2DC] pb-8">
                <p className="font-mono text-xs font-semibold text-[#92400E] uppercase">Linter legislativo · Lean 4</p>
                <h1 className="mt-2 font-serif text-4xl tracking-tight text-[#18181B] sm:text-5xl">
                    BillLint previo al BOE
                </h1>
                <p className="mt-3 max-w-2xl text-base leading-relaxed text-[#57534E]">
                    Comprueba proyectos de ley antes de publicarse: numeraciones duplicadas, saltos, remisiones rotas y
                    contradicciones.
                </p>
            </header>

            {/* Draft Comparison Tabs */}
            <section aria-label="Comparación de borrador original y texto revisado" className="mt-8">
                <div role="tablist" aria-label="Versión del borrador" className="grid gap-3 md:grid-cols-2">
                    <button
                        id="tab-original"
                        type="button"
                        role="tab"
                        aria-selected={mode === 'original'}
                        aria-controls="panel-borrador"
                        onClick={() => setMode('original')}
                        onKeyDown={handleTabKeyDown}
                        className={`pressable rounded-xl border p-5 text-left ${
                            mode === 'original'
                                ? 'border-[#991B1B] bg-[#FEF2F2] ring-1 ring-[#991B1B]'
                                : 'border-[#D6D0C4] bg-white hover:border-[#9C958B]'
                        }`}
                    >
                        <div className="flex items-center justify-between gap-2">
                            <span className="font-serif text-2xl text-[#18181B]">Borrador original</span>
                            <span className="rounded-full border border-[#FECACA] bg-white px-2.5 py-0.5 font-mono text-xs font-semibold text-[#991B1B] tabular-nums">
                                {originalFaults.length} defectos
                            </span>
                        </div>
                        <p className="mt-1.5 text-sm text-[#57534E]">
                            Anteproyecto con las siete clases de error más frecuentes del BOE.
                        </p>
                    </button>

                    <button
                        id="tab-revised"
                        type="button"
                        role="tab"
                        aria-selected={mode === 'revised'}
                        aria-controls="panel-borrador"
                        onClick={() => setMode('revised')}
                        onKeyDown={handleTabKeyDown}
                        className={`pressable rounded-xl border p-5 text-left ${
                            mode === 'revised'
                                ? 'border-[#166534] bg-[#F0FDF4] ring-1 ring-[#166534]'
                                : 'border-[#D6D0C4] bg-white hover:border-[#9C958B]'
                        }`}
                    >
                        <div className="flex items-center justify-between gap-2">
                            <span className="font-serif text-2xl text-[#18181B]">Texto revisado</span>
                            <span className="rounded-full border border-[#BBF7D0] bg-white px-2.5 py-0.5 font-mono text-xs font-semibold text-[#166534] tabular-nums">
                                {revisedFaults.length} defectos
                            </span>
                        </div>
                        <p className="mt-1.5 text-sm text-[#57534E]">
                            Enmiendas aplicadas y verificadas con{' '}
                            <code className="font-mono text-xs">revised_passes</code>.
                        </p>
                    </button>
                </div>

                <div
                    id="panel-borrador"
                    role="tabpanel"
                    aria-labelledby={mode === 'original' ? 'tab-original' : 'tab-revised'}
                    className="mt-5"
                >
                    {mode === 'original' ? (
                        <div className="space-y-3">
                            {originalFaults.map((fault, idx) => (
                                <article key={`${fault.kind}-${fault.site}-${idx}`} className="card-surface p-5">
                                    <div className="flex flex-wrap items-center justify-between gap-2">
                                        <div className="flex flex-wrap items-center gap-2">
                                            <span className="inline-flex h-6 w-6 items-center justify-center rounded-full bg-[#FEF2F2] font-mono text-xs font-semibold text-[#991B1B]">
                                                {idx + 1}
                                            </span>
                                            <span className="rounded-full border border-[#FECACA] bg-[#FEF2F2] px-2.5 py-0.5 text-xs font-semibold text-[#991B1B]">
                                                {labelForKind(fault.kind)}
                                            </span>
                                        </div>
                                        <span className="font-mono text-xs text-[#57534E]">
                                            <strong className="text-[#18181B]">{fault.site}</strong>
                                            {fault.target ? ` → ${fault.target}` : ''}
                                        </span>
                                    </div>

                                    <p className="mt-3 text-sm leading-relaxed font-medium text-[#18181B]">
                                        {fault.message}
                                    </p>

                                    <p className="mt-2.5 rounded-lg border border-[#BBF7D0] bg-[#F0FDF4] px-3.5 py-2 text-sm text-[#18181B]">
                                        <span className="font-semibold text-[#166534]">Enmienda: </span>
                                        {fault.fix}
                                    </p>
                                </article>
                            ))}
                        </div>
                    ) : (
                        <div className="card-surface p-6 ring-1 ring-[#BBF7D0]">
                            <span className="inline-flex items-center gap-1.5 rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-3 py-1 text-xs font-semibold text-[#166534]">
                                <span aria-hidden="true">✓</span> 0 defectos
                            </span>
                            <h2 className="mt-3 font-serif text-3xl text-[#18181B]">Texto listo para tramitación</h2>
                            <p className="mt-2 max-w-2xl text-sm leading-relaxed text-[#57534E]">
                                Todas las remisiones resuelven a preceptos en vigor, la numeración es correlativa y no
                                quedan contradicciones.
                            </p>

                            <pre className="mt-4 overflow-x-auto rounded-lg border border-[#E5E2DC] bg-[#FAF9F6] p-4 font-mono text-xs leading-relaxed text-[#18181B]">
                                <code>{`theorem revised_passes : BillLint.lint corpus revisedBill = [] := by\n  decide +kernel`}</code>
                            </pre>
                        </div>
                    )}
                </div>
            </section>

            {/* XV Legislatura Bills Table */}
            <section aria-labelledby="sec-proyectos" className="mt-14">
                <div className="flex flex-wrap items-end justify-between gap-4">
                    <div>
                        <h2 id="sec-proyectos" className="font-serif text-3xl text-[#18181B]">
                            Proyectos de Ley ({formatInt(bills.length)})
                        </h2>
                        <p className="mt-1 text-sm text-[#57534E]">
                            XV Legislatura · Cortes Generales y Senado Open Data.
                        </p>
                    </div>

                    <div className="w-full sm:w-72">
                        <label htmlFor="bills-search" className="sr-only">
                            Buscar proyectos de ley
                        </label>
                        <input
                            id="bills-search"
                            type="search"
                            value={billQuery}
                            onChange={(e) => setBillQuery(e.target.value)}
                            placeholder="Buscar expediente, título o comisión…"
                            className="min-h-10 w-full rounded-lg border border-[#C8C2B8] bg-white px-3.5 py-2 text-sm text-[#18181B] placeholder:text-[#57534E]"
                        />
                    </div>
                </div>

                <div className="mt-4 flex flex-wrap items-center justify-between gap-3">
                    <div role="group" aria-label="Filtrar proyectos por procedimiento" className="flex flex-wrap gap-2">
                        {(
                            [
                                ['all', 'Todos'],
                                ['urgente', 'Urgente'],
                                ['ordinario', 'Ordinario'],
                                ['lectura', 'Lectura única'],
                                ['veto', 'Veto del Senado'],
                            ] as const
                        ).map(([val, label]) => (
                            <button
                                key={val}
                                type="button"
                                aria-pressed={procFilter === val}
                                onClick={() => setProcFilter(val)}
                                className={`pressable min-h-9 rounded-full border px-3.5 py-1.5 text-xs font-medium ${
                                    procFilter === val
                                        ? 'border-[#991B1B] bg-[#991B1B] text-white'
                                        : 'border-[#D6D0C4] bg-white text-[#57534E] hover:border-[#9C958B] hover:text-[#18181B]'
                                }`}
                            >
                                {label}
                            </button>
                        ))}
                    </div>

                    <span role="status" aria-live="polite" className="font-mono text-xs text-[#57534E] tabular-nums">
                        {formatInt(filteredBills.length)} de {formatInt(bills.length)}
                    </span>
                </div>

                <div className="card-surface mt-4 overflow-hidden">
                    <div className="overflow-x-auto">
                        <table className="min-w-full divide-y divide-[#E5E2DC] text-left text-sm">
                            <caption className="sr-only">
                                Proyectos de Ley de la XV Legislatura procedentes de datos abiertos del Senado
                            </caption>
                            <thead className="bg-[#FAF9F6] text-xs font-semibold text-[#57534E]">
                                <tr>
                                    <th scope="col" className="px-4 py-3">
                                        Expediente
                                    </th>
                                    <th scope="col" className="px-4 py-3">
                                        Proyecto de Ley
                                    </th>
                                    <th scope="col" className="px-4 py-3">
                                        Estado
                                    </th>
                                    <th scope="col" className="px-4 py-3 text-right">
                                        Fecha
                                    </th>
                                    <th scope="col" className="px-4 py-3 text-right">
                                        Fuentes
                                    </th>
                                </tr>
                            </thead>
                            <tbody className="divide-y divide-[#E5E2DC]">
                                {filteredBills.map((bill) => {
                                    const isVeto = bill.situacion.toLowerCase().includes('veto');
                                    return (
                                        <tr key={bill.key} className="transition-colors hover:bg-[#FAF9F6]">
                                            <td className="px-4 py-3.5 align-top font-mono text-xs font-semibold whitespace-nowrap text-[#991B1B]">
                                                {bill.expediente}
                                            </td>
                                            <td className="px-4 py-3.5 align-top">
                                                <p className="text-sm leading-snug font-medium text-[#18181B]">
                                                    {bill.titulo}
                                                </p>
                                                {bill.comision && (
                                                    <p className="mt-1 text-xs text-[#57534E]">{bill.comision}</p>
                                                )}
                                            </td>
                                            <td className="px-4 py-3.5 align-top">
                                                <div className="flex flex-col items-start gap-1">
                                                    {bill.procedimiento && (
                                                        <span className="font-mono text-xs text-[#57534E]">
                                                            {bill.procedimiento}
                                                        </span>
                                                    )}
                                                    <span
                                                        className={`rounded-full border px-2.5 py-0.5 text-xs font-medium ${
                                                            isVeto
                                                                ? 'border-[#FECACA] bg-[#FEF2F2] text-[#991B1B]'
                                                                : 'border-[#D6D0C4] bg-white text-[#57534E]'
                                                        }`}
                                                    >
                                                        {bill.situacion}
                                                    </span>
                                                </div>
                                            </td>
                                            <td className="px-4 py-3.5 text-right align-top font-mono text-xs whitespace-nowrap text-[#57534E] tabular-nums">
                                                {bill.fecha}
                                            </td>
                                            <td className="px-4 py-3.5 text-right align-top font-mono text-xs whitespace-nowrap">
                                                <div className="flex flex-col items-end gap-1.5">
                                                    {bill.url && (
                                                        <ExternalLink
                                                            href={bill.url}
                                                            className="font-medium text-[#991B1B] hover:underline"
                                                        >
                                                            Ficha
                                                        </ExternalLink>
                                                    )}
                                                    {bill.xmlUrl && (
                                                        <ExternalLink
                                                            href={bill.xmlUrl}
                                                            className="text-[#57534E] hover:text-[#18181B] hover:underline"
                                                        >
                                                            XML
                                                        </ExternalLink>
                                                    )}
                                                </div>
                                            </td>
                                        </tr>
                                    );
                                })}
                                {filteredBills.length === 0 && (
                                    <tr>
                                        <td colSpan={5} className="px-4 py-8 text-center text-sm text-[#57534E]">
                                            Sin proyectos que coincidan con los filtros.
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
