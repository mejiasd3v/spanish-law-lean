import { Head, Link } from '@inertiajs/react';
import { useEffect, useRef, useState } from 'react';
import IrpfCurveChart from '../../components/IrpfCurveChart';
import Layout from '../../components/Layout';
import { boeActUrl, formatBps, formatCents, formatEuros } from '../../lib/format';
import type { CurvePoint, IrpfInput, IrpfPreset, IrpfResult, TheoremInfo } from '../../types';

interface IrpfPageProps {
    initialInput: IrpfInput;
    initialResult: IrpfResult;
    curve: CurvePoint[];
    presets: IrpfPreset[];
    theorems: TheoremInfo[];
}

interface IrpfApiPayload {
    result?: IrpfResult;
    curve?: CurvePoint[];
    totalTaxCents?: number;
}

const IRPF_BOE_ID = 'BOE-A-2006-20764';

function inputsEqual(a: IrpfInput, b: IrpfInput): boolean {
    return (
        a.salary === b.salary &&
        a.ss === b.ss &&
        a.other === b.other &&
        a.savings === b.savings &&
        a.children === b.children &&
        a.under3 === b.under3 &&
        a.age === b.age &&
        a.payers === b.payers &&
        a.secondPayer === b.secondPayer
    );
}

export default function IrpfCalculator({
    initialInput,
    initialResult,
    curve: initialCurve,
    presets,
    theorems,
}: IrpfPageProps) {
    const [input, setInput] = useState<IrpfInput>(initialInput);
    const [result, setResult] = useState<IrpfResult>(initialResult);
    const [curve, setCurve] = useState<CurvePoint[]>(initialCurve);
    const [loading, setLoading] = useState(false);
    const [fetchError, setFetchError] = useState<string | null>(null);

    const isFirstRender = useRef(true);

    useEffect(() => {
        if (isFirstRender.current) {
            isFirstRender.current = false;
            return;
        }

        const controller = new AbortController();
        const timer = window.setTimeout(() => {
            setLoading(true);
            setFetchError(null);

            const params = new URLSearchParams({
                salary: String(input.salary),
                ss: String(input.ss),
                other: String(input.other),
                savings: String(input.savings),
                children: String(input.children),
                under3: String(input.under3),
                age: String(input.age),
                payers: String(input.payers),
                secondPayer: String(input.secondPayer),
            });

            fetch(`/api/calculators/irpf?${params.toString()}`, {
                signal: controller.signal,
                headers: { Accept: 'application/json' },
            })
                .then(async (res) => {
                    if (!res.ok) {
                        throw new Error(`HTTP ${res.status}`);
                    }
                    return (await res.json()) as IrpfApiPayload;
                })
                .then((data) => {
                    if (data.result) {
                        setResult(data.result);
                    } else if (typeof data.totalTaxCents === 'number') {
                        setResult(data as unknown as IrpfResult);
                    }
                    if (Array.isArray(data.curve)) {
                        setCurve(data.curve);
                    }
                    setLoading(false);
                })
                .catch((err: unknown) => {
                    if (err instanceof Error && err.name === 'AbortError') return;
                    setFetchError('No se pudo recalcular el IRPF. Comprueba los parámetros.');
                    setLoading(false);
                });
        }, 120);

        return () => {
            window.clearTimeout(timer);
            controller.abort();
        };
    }, [input]);

    const updateField = <K extends keyof IrpfInput>(field: K, raw: number) => {
        const value = Number.isFinite(raw) ? Math.max(0, Math.round(raw)) : 0;
        setInput((prev) => {
            const next = { ...prev, [field]: value };
            if (field === 'children' && next.under3 > value) {
                next.under3 = value;
            }
            if (field === 'under3' && value > next.children) {
                next.children = value;
            }
            if (field === 'payers' && value < 1) {
                next.payers = 1;
            }
            if (field === 'payers' && value <= 1) {
                next.secondPayer = 0;
            }
            return next;
        });
    };

    const estimateSs = () => {
        // Approximate 6.47% worker Social Security contribution capped around maximum base
        const cappedGross = Math.min(input.salary, 58914);
        updateField('ss', Math.round(cappedGross * 0.0647));
    };

    const sliderMax = Math.max(100000, Math.ceil(input.salary / 50000) * 50000);
    const isHighMarginal = result.inArt20Taper || result.marginalRateBps >= 5000;

    const ledgerRows: Array<{
        article: string;
        anchor: string;
        label: string;
        detail: string;
        amountCents: number;
        sign?: '+' | '-' | '=';
        highlight?: 'crimson' | 'bold';
    }> = [
        {
            article: 'Art. 17',
            anchor: 'a17',
            label: 'Rendimientos íntegros del trabajo',
            detail: 'Salario bruto anual declarado',
            amountCents: result.grossWorkCents,
        },
        {
            article: 'Art. 19.2.a',
            anchor: 'a19',
            label: 'Cotizaciones a la Seguridad Social',
            detail: 'Gasto deducible del trabajador',
            amountCents: result.socialSecurityCents,
            sign: '-',
        },
        {
            article: 'Art. 19.2.f',
            anchor: 'a19',
            label: 'Otros gastos deducibles del trabajo',
            detail: 'Gasto general (2.000 €, limitado al rendimiento neto previo)',
            amountCents: result.art19ExpensesCents,
            sign: '-',
        },
        {
            article: 'Art. 20',
            anchor: 'a20',
            label: 'Reducción por obtención de rendimientos del trabajo',
            detail: result.inArt20Taper
                ? 'En tramo de retirada progresiva (pendiente 1,15 · dispara el marginal)'
                : 'Reducción vigente sobre rendimientos netos del trabajo bajos',
            amountCents: result.art20ReductionCents,
            sign: '-',
            highlight: result.inArt20Taper ? 'crimson' : undefined,
        },
        {
            article: 'Art. 45',
            anchor: 'a45',
            label: 'Otros rendimientos de la base general',
            detail: 'Actividades económicas, capital inmobiliario u otros',
            amountCents: result.otherGeneralCents,
            sign: '+',
        },
        {
            article: 'Art. 50',
            anchor: 'a50',
            label: 'Base liquidable general',
            detail: 'Base sujeta a las escalas estatal (Art. 63) y autonómica (Art. 74)',
            amountCents: result.baseGeneralCents,
            sign: '=',
            highlight: 'bold',
        },
        {
            article: 'Art. 46 / 50',
            anchor: 'a46',
            label: 'Base liquidable del ahorro',
            detail: 'Dividendos, intereses y ganancias patrimoniales',
            amountCents: result.baseSavingsCents,
            sign: '=',
        },
        {
            article: 'Arts. 57–60',
            anchor: 'a57',
            label: 'Mínimo personal y familiar total',
            detail: `Aplicado: ${formatCents(result.minimoGeneralCents)} general · ${formatCents(result.minimoSavingsCents)} ahorro`,
            amountCents: result.minimoTotalCents,
        },
        {
            article: 'Art. 63',
            anchor: 'a63',
            label: 'Cuota íntegra estatal general',
            detail: 'Escala general estatal descontando el mínimo personal y familiar',
            amountCents: result.stateGeneralTaxCents,
            sign: '+',
        },
        {
            article: 'Art. 74',
            anchor: 'a74',
            label: 'Cuota íntegra autonómica general (referencia)',
            detail: 'Escala autonómica supletoria / estatal de referencia',
            amountCents: result.regionalGeneralTaxCents,
            sign: '+',
        },
        {
            article: 'Art. 66',
            anchor: 'a66',
            label: 'Cuota íntegra estatal del ahorro',
            detail: 'Tramos progresivos del ahorro (parte estatal)',
            amountCents: result.stateSavingsTaxCents,
            sign: '+',
        },
        {
            article: 'Art. 76',
            anchor: 'a76',
            label: 'Cuota íntegra autonómica del ahorro',
            detail: 'Tramos progresivos del ahorro (parte autonómica)',
            amountCents: result.regionalSavingsTaxCents,
            sign: '+',
        },
        {
            article: 'Arts. 62 y 73',
            anchor: 'a62',
            label: 'Cuota íntegra total del IRPF',
            detail: 'Suma exacta de cuota estatal y autonómica (general + ahorro)',
            amountCents: result.totalTaxCents,
            sign: '=',
            highlight: 'bold',
        },
    ];

    return (
        <Layout>
            <Head title="Calculadora IRPF (Ley 35/2006) · Derecho Español en Lean 4" />

            {/* Breadcrumb */}
            <nav aria-label="Ruta de navegación" className="flex items-center gap-1.5 text-xs text-[#71717A]">
                <Link href="/" className="hover:text-[#991B1B]">
                    Inicio
                </Link>
                <span>/</span>
                <Link href="/calculadoras" className="hover:text-[#991B1B]">
                    Calculadoras
                </Link>
                <span>/</span>
                <span className="font-mono text-[#18181B]">IRPF · Ley 35/2006</span>
            </nav>

            {/* Editorial Header */}
            <header className="mt-3 border-b border-[#E5E2DC] pb-6">
                <div className="flex flex-wrap items-center justify-between gap-3">
                    <div>
                        <div className="flex flex-wrap items-center gap-2">
                            <span className="rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-2.5 py-0.5 font-mono text-[11px] font-semibold text-[#15803D]">
                                Verificado al céntimo en Lean 4
                            </span>
                            <a
                                href={boeActUrl(IRPF_BOE_ID)}
                                target="_blank"
                                rel="noreferrer"
                                className="font-mono text-xs text-[#52525B] underline decoration-[#E5E2DC] underline-offset-4 hover:text-[#991B1B]"
                            >
                                Ley 35/2006 ({IRPF_BOE_ID}) ↗
                            </a>
                        </div>
                        <h1 className="mt-2 font-serif text-4xl tracking-tight text-[#18181B] sm:text-5xl">
                            Calculadora del IRPF
                        </h1>
                    </div>
                    {loading && (
                        <span className="rounded-full border border-[#E5E2DC] bg-white px-3 py-1 font-mono text-[11px] text-[#52525B]">
                            Recalculando…
                        </span>
                    )}
                </div>

                {/* Quick Presets */}
                <div className="mt-5">
                    <p className="font-mono text-[10px] font-semibold tracking-wider text-[#71717A] uppercase">
                        Escenarios rápidos
                    </p>
                    <div className="mt-2 flex flex-wrap gap-2">
                        {presets.map((preset) => {
                            const active = inputsEqual(input, preset.input);
                            return (
                                <button
                                    key={preset.id}
                                    type="button"
                                    onClick={() => setInput(preset.input)}
                                    className={`rounded-md border px-3 py-1.5 text-left transition ${
                                        active
                                            ? 'border-[#991B1B] bg-[#991B1B] text-white'
                                            : 'border-[#E5E2DC] bg-white text-[#18181B] hover:border-[#991B1B]/40 hover:bg-[#FAF9F6]'
                                    }`}
                                >
                                    <span className="block text-xs font-semibold">{preset.label}</span>
                                    <span
                                        className={`block text-[10px] ${active ? 'text-white/80' : 'text-[#71717A]'}`}
                                    >
                                        {preset.subtitle}
                                    </span>
                                </button>
                            );
                        })}
                    </div>
                </div>
            </header>

            {/* Summary KPI Strip */}
            <section className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
                <div className="rounded-lg border border-[#E5E2DC] bg-white p-4">
                    <p className="font-mono text-[11px] tracking-wider text-[#52525B] uppercase">Cuota íntegra total</p>
                    <p className="mt-1.5 font-mono text-2xl font-semibold text-[#18181B] tabular-nums">
                        {formatCents(result.totalTaxCents)}
                    </p>
                    <p className="mt-1 font-mono text-xs text-[#71717A] tabular-nums">
                        Neto estimado: <strong className="text-[#18181B]">{formatCents(result.netIncomeCents)}</strong>
                    </p>
                </div>

                <div className="rounded-lg border border-[#E5E2DC] bg-white p-4">
                    <p className="font-mono text-[11px] tracking-wider text-[#52525B] uppercase">
                        Tipo efectivo sobre bruto
                    </p>
                    <p className="mt-1.5 font-mono text-2xl font-semibold text-[#1E3A5F] tabular-nums">
                        {formatBps(result.effectiveRateGrossBps)}
                    </p>
                    <p className="mt-1 font-mono text-xs text-[#71717A] tabular-nums">
                        Sobre bases: {formatBps(result.effectiveRateBasesBps)}
                    </p>
                </div>

                <div
                    className={`rounded-lg border p-4 transition ${
                        isHighMarginal ? 'border-[#B91C1C] bg-[#FEF2F2]' : 'border-[#E5E2DC] bg-white'
                    }`}
                >
                    <div className="flex items-center justify-between gap-2">
                        <p
                            className={`font-mono text-[11px] tracking-wider uppercase ${
                                isHighMarginal ? 'font-semibold text-[#991B1B]' : 'text-[#52525B]'
                            }`}
                        >
                            Tipo marginal real (+100 €)
                        </p>
                        {result.inArt20Taper && (
                            <span className="rounded-full bg-[#B91C1C] px-2 py-0.5 font-mono text-[10px] font-semibold text-white">
                                Art. 20
                            </span>
                        )}
                    </div>
                    <p
                        className={`mt-1.5 font-mono text-2xl font-semibold tabular-nums ${
                            isHighMarginal ? 'text-[#B91C1C]' : 'text-[#18181B]'
                        }`}
                    >
                        {formatBps(result.marginalRateBps)}
                    </p>
                    <p className={`mt-1 text-xs ${isHighMarginal ? 'text-[#7F1D1D]' : 'text-[#71717A]'}`}>
                        {result.inArt20Taper
                            ? 'Alerta: retirada Art. 20 (salto hasta el 66 %)'
                            : 'Incremento de cuota por cada 100 € extra'}
                    </p>
                </div>

                <div className="rounded-lg border border-[#E5E2DC] bg-white p-4">
                    <p className="font-mono text-[11px] tracking-wider text-[#52525B] uppercase">
                        Declaración (Art. 96)
                    </p>
                    <div className="mt-2 flex items-center gap-2">
                        <span
                            className={`inline-flex items-center gap-1.5 rounded-full border px-2.5 py-0.5 text-xs font-semibold ${
                                result.mustFile
                                    ? 'border-[#FDE68A] bg-[#FFFBEB] text-[#B45309]'
                                    : 'border-[#BBF7D0] bg-[#F0FDF4] text-[#15803D]'
                            }`}
                        >
                            <span
                                className={`h-1.5 w-1.5 rounded-full ${
                                    result.mustFile ? 'bg-[#B45309]' : 'bg-[#15803D]'
                                }`}
                            />
                            {result.mustFile ? 'Obligado a declarar' : 'No obligado a declarar'}
                        </span>
                    </div>
                    <p className="mt-2 text-xs text-[#71717A]">
                        {input.payers >= 2
                            ? `${input.payers} pagadores · 2.º y sig.: ${formatEuros(input.secondPayer)}`
                            : '1 pagador · umbrales Art. 96 LIRPF'}
                    </p>
                </div>
            </section>

            {fetchError && (
                <div className="mt-4 rounded-md border border-[#FECACA] bg-[#FEF2F2] px-4 py-2.5 text-xs text-[#991B1B]">
                    {fetchError}
                </div>
            )}

            {/* Main Interactive Grid */}
            <div className="mt-6 grid gap-6 lg:grid-cols-12">
                {/* Input Form */}
                <aside className="rounded-lg border border-[#E5E2DC] bg-white p-5 lg:col-span-4">
                    <h2 className="font-serif text-2xl text-[#18181B]">Parámetros del contribuyente</h2>
                    <p className="mt-1 text-xs text-[#71717A]">Todos los importes en euros íntegros anuales.</p>

                    <div className="mt-5 space-y-5">
                        {/* Salary slider + number */}
                        <div>
                            <div className="flex items-baseline justify-between gap-2">
                                <label htmlFor="irpf-salary" className="text-xs font-semibold text-[#18181B]">
                                    Salario bruto anual (€)
                                </label>
                                <span className="font-mono text-sm font-semibold text-[#991B1B] tabular-nums">
                                    {formatEuros(input.salary)}
                                </span>
                            </div>
                            <input
                                type="range"
                                min={0}
                                max={sliderMax}
                                step={100}
                                value={Math.min(input.salary, sliderMax)}
                                onChange={(e) => updateField('salary', Number(e.target.value))}
                                aria-label="Deslizador de salario bruto anual"
                                className="legal-slider mt-2.5 w-full"
                            />
                            <div className="mt-2 flex items-center gap-2">
                                <input
                                    id="irpf-salary"
                                    type="number"
                                    min={0}
                                    max={2000000}
                                    step={100}
                                    value={input.salary}
                                    onChange={(e) => updateField('salary', Number(e.target.value))}
                                    className="w-full rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-3 py-1.5 font-mono text-sm text-[#18181B] tabular-nums focus:border-[#991B1B] focus:bg-white focus:outline-none"
                                />
                            </div>
                        </div>

                        {/* Social security */}
                        <div>
                            <div className="flex items-center justify-between gap-2">
                                <label htmlFor="irpf-ss" className="text-xs font-semibold text-[#18181B]">
                                    Seguridad Social (€)
                                </label>
                                <button
                                    type="button"
                                    onClick={estimateSs}
                                    className="font-mono text-[10px] font-medium text-[#991B1B] hover:underline"
                                >
                                    Estimar 6,47 %
                                </button>
                            </div>
                            <input
                                id="irpf-ss"
                                type="number"
                                min={0}
                                step={50}
                                value={input.ss}
                                onChange={(e) => updateField('ss', Number(e.target.value))}
                                className="mt-1.5 w-full rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-3 py-1.5 font-mono text-sm text-[#18181B] tabular-nums focus:border-[#991B1B] focus:bg-white focus:outline-none"
                            />
                        </div>

                        {/* Other general + Savings */}
                        <div className="grid grid-cols-2 gap-3">
                            <div>
                                <label htmlFor="irpf-other" className="block text-xs font-semibold text-[#18181B]">
                                    Otros base general (€)
                                </label>
                                <input
                                    id="irpf-other"
                                    type="number"
                                    min={0}
                                    step={100}
                                    value={input.other}
                                    onChange={(e) => updateField('other', Number(e.target.value))}
                                    className="mt-1.5 w-full rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-3 py-1.5 font-mono text-sm text-[#18181B] tabular-nums focus:border-[#991B1B] focus:bg-white focus:outline-none"
                                />
                            </div>
                            <div>
                                <label htmlFor="irpf-savings" className="block text-xs font-semibold text-[#18181B]">
                                    Base del ahorro (€)
                                </label>
                                <input
                                    id="irpf-savings"
                                    type="number"
                                    min={0}
                                    step={100}
                                    value={input.savings}
                                    onChange={(e) => updateField('savings', Number(e.target.value))}
                                    className="mt-1.5 w-full rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-3 py-1.5 font-mono text-sm text-[#18181B] tabular-nums focus:border-[#991B1B] focus:bg-white focus:outline-none"
                                />
                            </div>
                        </div>

                        {/* Personal & family */}
                        <div className="border-t border-[#E5E2DC] pt-4">
                            <p className="font-mono text-[10px] font-semibold tracking-wider text-[#71717A] uppercase">
                                Mínimo personal y familiar (Arts. 57–58)
                            </p>
                            <div className="mt-3 grid grid-cols-3 gap-2.5">
                                <div>
                                    <label htmlFor="irpf-age" className="block text-xs font-medium text-[#52525B]">
                                        Edad
                                    </label>
                                    <input
                                        id="irpf-age"
                                        type="number"
                                        min={16}
                                        max={110}
                                        value={input.age}
                                        onChange={(e) => updateField('age', Number(e.target.value))}
                                        className="mt-1 w-full rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-2.5 py-1.5 font-mono text-sm text-[#18181B] tabular-nums focus:border-[#991B1B] focus:bg-white focus:outline-none"
                                    />
                                </div>
                                <div>
                                    <label htmlFor="irpf-children" className="block text-xs font-medium text-[#52525B]">
                                        Hijos
                                    </label>
                                    <input
                                        id="irpf-children"
                                        type="number"
                                        min={0}
                                        max={12}
                                        value={input.children}
                                        onChange={(e) => updateField('children', Number(e.target.value))}
                                        className="mt-1 w-full rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-2.5 py-1.5 font-mono text-sm text-[#18181B] tabular-nums focus:border-[#991B1B] focus:bg-white focus:outline-none"
                                    />
                                </div>
                                <div>
                                    <label htmlFor="irpf-under3" className="block text-xs font-medium text-[#52525B]">
                                        &lt; 3 años
                                    </label>
                                    <input
                                        id="irpf-under3"
                                        type="number"
                                        min={0}
                                        max={input.children}
                                        value={input.under3}
                                        onChange={(e) => updateField('under3', Number(e.target.value))}
                                        className="mt-1 w-full rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-2.5 py-1.5 font-mono text-sm text-[#18181B] tabular-nums focus:border-[#991B1B] focus:bg-white focus:outline-none"
                                    />
                                </div>
                            </div>
                        </div>

                        {/* Payers */}
                        <div className="border-t border-[#E5E2DC] pt-4">
                            <p className="font-mono text-[10px] font-semibold tracking-wider text-[#71717A] uppercase">
                                Pagadores (Art. 96)
                            </p>
                            <div className="mt-3 grid grid-cols-2 gap-3">
                                <div>
                                    <label htmlFor="irpf-payers" className="block text-xs font-medium text-[#52525B]">
                                        N.º de pagadores
                                    </label>
                                    <input
                                        id="irpf-payers"
                                        type="number"
                                        min={1}
                                        max={10}
                                        value={input.payers}
                                        onChange={(e) => updateField('payers', Number(e.target.value))}
                                        className="mt-1 w-full rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-2.5 py-1.5 font-mono text-sm text-[#18181B] tabular-nums focus:border-[#991B1B] focus:bg-white focus:outline-none"
                                    />
                                </div>
                                <div>
                                    <label
                                        htmlFor="irpf-second-payer"
                                        className="block text-xs font-medium text-[#52525B]"
                                    >
                                        2.º pagador y sig. (€)
                                    </label>
                                    <input
                                        id="irpf-second-payer"
                                        type="number"
                                        min={0}
                                        step={100}
                                        disabled={input.payers < 2}
                                        value={input.secondPayer}
                                        onChange={(e) => updateField('secondPayer', Number(e.target.value))}
                                        className="mt-1 w-full rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-2.5 py-1.5 font-mono text-sm text-[#18181B] tabular-nums focus:border-[#991B1B] focus:bg-white focus:outline-none disabled:cursor-not-allowed disabled:opacity-50"
                                    />
                                </div>
                            </div>
                        </div>
                    </div>
                </aside>

                {/* Chart + Article Breakdown */}
                <div className="space-y-6 lg:col-span-8">
                    <IrpfCurveChart
                        curve={curve}
                        currentSalary={input.salary}
                        inArt20Taper={result.inArt20Taper}
                        onSelectSalary={(euros) => updateField('salary', euros)}
                    />

                    {/* Article-by-Article Breakdown */}
                    <section className="overflow-hidden rounded-lg border border-[#E5E2DC] bg-white">
                        <div className="border-b border-[#E5E2DC] px-5 py-4">
                            <p className="font-mono text-[11px] tracking-wider text-[#991B1B] uppercase">
                                Liquidación detallada · Ley 35/2006
                            </p>
                            <h2 className="mt-0.5 font-serif text-2xl text-[#18181B]">
                                Desglose artículo por artículo
                            </h2>
                        </div>

                        <div className="overflow-x-auto">
                            <table className="min-w-full divide-y divide-[#E5E2DC]/80 text-sm">
                                <thead className="bg-[#FAF9F6] font-mono text-[10px] tracking-wider text-[#52525B] uppercase">
                                    <tr>
                                        <th className="px-4 py-2.5 text-left font-semibold">Precepto</th>
                                        <th className="px-4 py-2.5 text-left font-semibold">Concepto</th>
                                        <th className="px-4 py-2.5 text-right font-semibold">Importe</th>
                                    </tr>
                                </thead>
                                <tbody className="divide-y divide-[#E5E2DC]/60">
                                    {ledgerRows.map((row) => (
                                        <tr
                                            key={row.label}
                                            className={
                                                row.highlight === 'crimson'
                                                    ? 'bg-[#FEF2F2]/80'
                                                    : row.highlight === 'bold'
                                                      ? 'bg-[#FAF9F6]/90 font-medium'
                                                      : ''
                                            }
                                        >
                                            <td className="px-4 py-2.5 whitespace-nowrap">
                                                <a
                                                    href={boeActUrl(IRPF_BOE_ID, row.anchor)}
                                                    target="_blank"
                                                    rel="noreferrer"
                                                    className="font-mono text-xs font-medium text-[#991B1B] underline decoration-[#FECACA] underline-offset-4 hover:text-[#7F1D1D]"
                                                >
                                                    {row.article} ↗
                                                </a>
                                            </td>
                                            <td className="px-4 py-2.5">
                                                <div className="text-sm text-[#18181B]">{row.label}</div>
                                                <div className="text-xs text-[#71717A]">{row.detail}</div>
                                            </td>
                                            <td
                                                className={`px-4 py-2.5 text-right font-mono text-xs whitespace-nowrap tabular-nums ${
                                                    row.highlight === 'crimson'
                                                        ? 'font-semibold text-[#B91C1C]'
                                                        : row.highlight === 'bold'
                                                          ? 'text-sm font-semibold text-[#18181B]'
                                                          : 'text-[#18181B]'
                                                }`}
                                            >
                                                {row.sign === '-' && row.amountCents > 0 ? '− ' : ''}
                                                {row.sign === '+' && row.amountCents > 0 ? '+ ' : ''}
                                                {formatCents(row.amountCents)}
                                            </td>
                                        </tr>
                                    ))}
                                    <tr className="bg-[#FAF9F6]">
                                        <td className="px-4 py-2.5 whitespace-nowrap">
                                            <a
                                                href={boeActUrl(IRPF_BOE_ID, 'a96')}
                                                target="_blank"
                                                rel="noreferrer"
                                                className="font-mono text-xs font-medium text-[#991B1B] underline decoration-[#FECACA] underline-offset-4 hover:text-[#7F1D1D]"
                                            >
                                                Art. 96 ↗
                                            </a>
                                        </td>
                                        <td className="px-4 py-2.5">
                                            <div className="text-sm font-medium text-[#18181B]">
                                                Obligación de presentar declaración
                                            </div>
                                            <div className="text-xs text-[#71717A]">
                                                Regla general de 22.000 € (1 pagador) o 15.876 € (2 o más pagadores &gt;
                                                1.500 €)
                                            </div>
                                        </td>
                                        <td className="px-4 py-2.5 text-right font-mono text-xs whitespace-nowrap">
                                            <span
                                                className={
                                                    result.mustFile
                                                        ? 'font-semibold text-[#B45309]'
                                                        : 'font-semibold text-[#15803D]'
                                                }
                                            >
                                                {result.mustFile ? 'Sí, obligado' : 'Exento'}
                                            </span>
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </section>
                </div>
            </div>

            {/* Verified in Lean 4 Card */}
            <section className="mt-10 rounded-lg border border-[#BBF7D0] bg-white p-6">
                <div className="flex flex-wrap items-start justify-between gap-4 border-b border-[#E5E2DC] pb-4">
                    <div>
                        <p className="font-mono text-[11px] font-semibold tracking-wider text-[#15803D] uppercase">
                            Verificado en Lean 4 · TaxCalc.Theorems
                        </p>
                        <h2 className="mt-1 font-serif text-3xl text-[#18181B]">
                            Propiedades demostradas y comprobación diferencial al céntimo
                        </h2>
                        <p className="mt-1.5 max-w-3xl text-sm text-[#52525B]">
                            El motor Go que atiende esta calculadora reproduce exactamente la aritmética entera en
                            céntimos formalizada en Lean 4 y se valida mediante pruebas diferenciales contra el binario
                            nativo <code className="font-mono text-xs text-[#18181B]">lake exe taxcalc</code>.
                        </p>
                    </div>
                    <span className="inline-flex items-center gap-1.5 rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-3 py-1 font-mono text-xs font-semibold text-[#15803D]">
                        0 sorry · Exactitud al céntimo
                    </span>
                </div>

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
