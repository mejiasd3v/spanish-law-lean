import { Link } from '@inertiajs/react';
import { useEffect, useRef, useState } from 'react';
import ExternalLink from '../../components/ExternalLink';
import IrpfCurveChart from '../../components/IrpfCurveChart';
import Layout from '../../components/Layout';
import { boeActUrl, formatBps, formatCents, formatEuros } from '../../lib/format';
import type {
    CurvePoint,
    IrpfInput as IrpfInputBase,
    IrpfPreset as IrpfPresetBase,
    IrpfResult as IrpfResultBase,
    TheoremInfo,
} from '../../types';

type Disability = 'none' | 'moderate' | 'assistance' | 'severe';

// Fields added by web/irpf for the 2026 model (ascendants, disability, DA 61.ª).
interface IrpfInput extends IrpfInputBase {
    asc65: number;
    asc75: number;
    disability: Disability;
}

interface IrpfResult extends IrpfResultBase {
    da61AmountCents: number;
    da61LimitCents: number;
    da61DeductionCents: number;
    cuotaResultanteCents: number;
    effectiveRateResultanteBps: number;
    marginalResultanteBps: number;
}

interface IrpfPreset extends IrpfPresetBase {
    input: IrpfInput;
}

const DISABILITY_OPTIONS: Array<{ value: Disability; label: string }> = [
    { value: 'none', label: 'Sin discapacidad' },
    { value: 'moderate', label: 'Del 33 % al 64 %' },
    { value: 'assistance', label: 'Del 33 % al 64 %, con ayuda o movilidad reducida' },
    { value: 'severe', label: 'Del 65 % o más' },
];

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
        a.asc65 === b.asc65 &&
        a.asc75 === b.asc75 &&
        a.disability === b.disability &&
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
                asc65: String(input.asc65),
                asc75: String(input.asc75),
                disability: input.disability,
                payers: String(input.payers),
                secondPayer: String(input.secondPayer),
            });

            fetch(`/api/calculators/irpf?${params.toString()}`, {
                signal: controller.signal,
                headers: { Accept: 'application/json' },
            })
                .then(async (res) => {
                    if (!res.ok) throw new Error(`HTTP ${res.status}`);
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
                    setFetchError('No se pudo recalcular el IRPF. Comprueba los valores introducidos.');
                    setLoading(false);
                });
        }, 120);

        return () => {
            window.clearTimeout(timer);
            controller.abort();
        };
    }, [input]);

    const updateField = <K extends Exclude<keyof IrpfInput, 'disability'>>(field: K, raw: number) => {
        const value = Number.isFinite(raw) ? Math.max(0, Math.round(raw)) : 0;
        setInput((prev) => {
            const next = { ...prev, [field]: value };
            if (field === 'children' && next.under3 > value) {
                next.under3 = value;
            }
            if (field === 'under3' && value > next.children) {
                next.children = value;
            }
            if (field === 'asc65' && next.asc75 > value) {
                next.asc75 = value;
            }
            if (field === 'asc75' && value > next.asc65) {
                next.asc65 = value;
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
        const cappedGross = Math.min(input.salary, 58914);
        updateField('ss', Math.round(cappedGross * 0.0647));
    };

    const sliderMax = Math.max(100000, Math.ceil(input.salary / 50000) * 50000);
    const isHighMarginal = result.inArt20Taper || result.marginalResultanteBps >= 5000;
    const inDa61Taper = result.da61AmountCents > 0 && result.da61AmountCents < 59089;

    // Art. 19.2.a (SS capped at gross) + Art. 19.2.f (2.000 € plus any disability increase)
    const appliedSsCents = Math.min(result.grossWorkCents, result.socialSecurityCents);
    const otherArt19Cents = Math.max(0, result.art19ExpensesCents - appliedSsCents);

    const ledgerRows: Array<{
        article: string;
        anchor: string;
        label: string;
        detail?: string;
        amountCents: number;
        sign?: '+' | '-' | '=';
        highlight?: 'crimson' | 'bold';
    }> = [
        {
            article: 'Art. 17',
            anchor: 'a17',
            label: 'Rendimientos íntegros del trabajo',
            amountCents: result.grossWorkCents,
        },
        {
            article: 'Art. 19.2.a',
            anchor: 'a19',
            label: 'Seguridad Social',
            amountCents: appliedSsCents,
            sign: '-',
        },
        {
            article: 'Art. 19.2.f',
            anchor: 'a19',
            label: 'Otros gastos deducibles',
            detail: input.disability === 'none' ? '2.000 €' : '2.000 € más el incremento por discapacidad',
            amountCents: otherArt19Cents,
            sign: '-',
        },
        {
            article: 'Art. 20',
            anchor: 'a20',
            label: 'Reducción rendimientos del trabajo',
            detail: result.inArt20Taper ? 'En tramo de retirada progresiva' : undefined,
            amountCents: result.art20ReductionCents,
            sign: '-',
            highlight: result.inArt20Taper ? 'crimson' : undefined,
        },
        {
            article: 'Art. 45',
            anchor: 'a45',
            label: 'Otros rendimientos generales',
            amountCents: result.otherGeneralCents,
            sign: '+',
        },
        {
            article: 'Art. 50',
            anchor: 'a50',
            label: 'Base liquidable general',
            amountCents: result.baseGeneralCents,
            sign: '=',
            highlight: 'bold',
        },
        {
            article: 'Art. 50',
            anchor: 'a50',
            label: 'Base liquidable del ahorro',
            amountCents: result.baseSavingsCents,
            sign: '=',
        },
        {
            article: 'Arts. 57 a 60',
            anchor: 'a57',
            label: 'Mínimo personal y familiar',
            detail: `${formatCents(result.minimoGeneralCents)} general · ${formatCents(result.minimoSavingsCents)} ahorro`,
            amountCents: result.minimoTotalCents,
        },
        {
            article: 'Art. 63',
            anchor: 'a63',
            label: 'Cuota estatal general',
            amountCents: result.stateGeneralTaxCents,
            sign: '+',
        },
        {
            article: 'Art. 65',
            anchor: 'a65',
            label: 'Cuota autonómica general',
            detail: 'Escala del Art. 65 como referencia, no la de tu comunidad',
            amountCents: result.regionalGeneralTaxCents,
            sign: '+',
        },
        {
            article: 'Art. 66',
            anchor: 'a66',
            label: 'Cuota estatal del ahorro',
            amountCents: result.stateSavingsTaxCents,
            sign: '+',
        },
        {
            article: 'Art. 76',
            anchor: 'a76',
            label: 'Cuota autonómica del ahorro',
            amountCents: result.regionalSavingsTaxCents,
            sign: '+',
        },
        {
            article: 'Arts. 62 y 73',
            anchor: 'a62',
            label: 'Cuota íntegra total',
            amountCents: result.totalTaxCents,
            sign: '=',
        },
        {
            article: 'DA 61.ª',
            anchor: 'da-15',
            label: 'Deducción por rendimientos del trabajo',
            detail:
                result.da61AmountCents === 0
                    ? 'No aplica: trabajo desde 20.048,45 € o más de 6.500 € de otras rentas'
                    : result.da61DeductionCents < result.da61AmountCents
                      ? `${formatCents(result.da61AmountCents)}, limitada a la cuota que corresponde al trabajo`
                      : inDa61Taper
                        ? 'En tramo de retirada: baja 0,20 € por cada euro bruto'
                        : undefined,
            amountCents: result.da61DeductionCents,
            sign: '-',
        },
        {
            article: 'DA 61.ª',
            anchor: 'da-15',
            label: 'Cuota tras deducciones',
            detail: 'Antes de retenciones y de las deducciones que el modelo no incluye',
            amountCents: result.cuotaResultanteCents,
            sign: '=',
            highlight: 'bold',
        },
    ];

    return (
        <Layout>
            {/* Breadcrumb */}
            <nav aria-label="Ruta de navegación" className="flex items-center gap-1.5 text-xs text-[#4B5563]">
                <Link href="/" className="hover:text-[#1B3B6F] hover:underline">
                    Inicio
                </Link>
                <span aria-hidden="true">/</span>
                <Link href="/calculadoras" className="hover:text-[#1B3B6F] hover:underline">
                    Calculadoras
                </Link>
                <span aria-hidden="true">/</span>
                <span aria-current="page" className="font-mono font-medium text-[#111827]">
                    IRPF
                </span>
            </nav>

            {/* Header */}
            <header className="mt-3 border-b border-[#E4E4DF] pb-6">
                <div className="flex flex-wrap items-baseline justify-between gap-3">
                    <div>
                        <h1 className="font-serif text-4xl font-medium tracking-tight text-[#111827] sm:text-5xl">
                            Calculadora de IRPF
                        </h1>
                        <p className="mt-1.5 text-sm text-[#4B5563]">
                            <ExternalLink
                                href={boeActUrl(IRPF_BOE_ID)}
                                className="font-medium text-[#111827] underline decoration-[#CDD2DA] underline-offset-4 hover:text-[#1B3B6F]"
                            >
                                Ley 35/2006 (BOE)
                            </ExternalLink>{' '}
                            · Tributación individual, ejercicio 2026. Cálculo al céntimo contrastado con el modelo
                            verificado en Lean 4. Es una estimación: lee el alcance abajo.
                        </p>
                    </div>
                    <div role="status" aria-live="polite" className="min-h-6 font-mono text-xs text-[#4B5563]">
                        {loading ? 'Recalculando…' : ''}
                    </div>
                </div>

                {/* Presets */}
                <div className="mt-5">
                    <p id="presets-label" className="text-xs font-semibold text-[#4B5563]">
                        Escenarios rápidos
                    </p>
                    <div role="group" aria-labelledby="presets-label" className="mt-2 flex flex-wrap gap-2">
                        {presets.map((preset) => {
                            const active = inputsEqual(input, preset.input);
                            return (
                                <button
                                    key={preset.id}
                                    type="button"
                                    aria-pressed={active}
                                    onClick={() => setInput(preset.input)}
                                    className={`pressable min-h-10 rounded-lg border px-3 py-1.5 text-left text-xs ${
                                        active
                                            ? 'border-[#1B3B6F] bg-[#1B3B6F] text-white'
                                            : 'border-[#D5D8DE] bg-white text-[#111827] hover:border-[#1B3B6F]/50 hover:bg-[#F7F7F5]'
                                    }`}
                                >
                                    <span className="block font-semibold">{preset.label}</span>
                                </button>
                            );
                        })}
                    </div>
                </div>
            </header>

            {/* KPI Summary */}
            <section aria-label="Resumen de liquidación" className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
                <div className="card-surface p-4">
                    <p className="text-xs font-medium text-[#4B5563]">Cuota 2026</p>
                    <p className="mt-1 font-mono text-2xl font-semibold text-[#111827] tabular-nums">
                        {formatCents(result.cuotaResultanteCents)}
                    </p>
                    <p className="mt-1 font-mono text-xs text-[#4B5563] tabular-nums">
                        Íntegra: {formatCents(result.totalTaxCents)} · Neto:{' '}
                        <strong className="text-[#111827]">{formatCents(result.netIncomeCents)}</strong>
                    </p>
                </div>

                <div className="card-surface p-4">
                    <p className="text-xs font-medium text-[#4B5563]">Tipo efectivo</p>
                    <p className="mt-1 font-mono text-2xl font-semibold text-[#1B3B6F] tabular-nums">
                        {formatBps(result.effectiveRateResultanteBps)}
                    </p>
                    <p className="mt-1 font-mono text-xs text-[#4B5563] tabular-nums">Sobre ingresos brutos</p>
                </div>

                <div
                    className={`rounded-xl border p-4 transition-colors ${
                        isHighMarginal
                            ? 'border-[#A61C1C] bg-[#FCEAEA]'
                            : 'border-[#E4E4DF] bg-white shadow-[0_1px_2px_rgba(17,24,39,0.04)]'
                    }`}
                >
                    <div className="flex items-center justify-between gap-2">
                        <p
                            className={`text-xs font-medium ${isHighMarginal ? 'font-semibold text-[#A61C1C]' : 'text-[#4B5563]'}`}
                        >
                            Marginal (+100 €)
                        </p>
                        {result.inArt20Taper && (
                            <span className="rounded-full bg-[#A61C1C] px-2 py-0.5 font-mono text-xs font-semibold text-white">
                                Art. 20
                            </span>
                        )}
                    </div>
                    <p
                        className={`mt-1 font-mono text-2xl font-semibold tabular-nums ${
                            isHighMarginal ? 'text-[#A61C1C]' : 'text-[#111827]'
                        }`}
                    >
                        {formatBps(result.marginalResultanteBps)}
                    </p>
                    <p className={`mt-1 text-xs ${isHighMarginal ? 'text-[#7F1515]' : 'text-[#4B5563]'}`}>
                        {result.inArt20Taper || inDa61Taper
                            ? `Retirada de reducciones · sobre cuota íntegra: ${formatBps(result.marginalRateBps)}`
                            : 'Por cada 100 € adicionales'}
                    </p>
                </div>

                <div className="card-surface p-4">
                    <p className="text-xs font-medium text-[#4B5563]">Declaración (Art. 96)</p>
                    <p className="mt-1.5">
                        <span
                            className={`inline-flex items-center gap-1.5 rounded-full border px-2.5 py-0.5 text-xs font-semibold ${
                                result.mustFile
                                    ? 'border-[#F2D492] bg-[#FEF6E4] text-[#854D0E]'
                                    : 'border-[#B4DEC9] bg-[#E6F4EF] text-[#116149]'
                            }`}
                        >
                            <span aria-hidden="true">{result.mustFile ? '!' : '✓'}</span>
                            {result.mustFile ? 'Obligado' : 'Exento'}
                        </span>
                    </p>
                    <p className="mt-1.5 text-xs text-[#4B5563]">
                        {input.payers >= 2
                            ? `${input.payers} pagadores · 2.º: ${formatEuros(input.secondPayer)}`
                            : '1 pagador · umbral 22.000 €'}
                    </p>
                </div>
            </section>

            {fetchError && (
                <div
                    role="alert"
                    className="mt-4 rounded-lg border border-[#F5C2C2] bg-[#FCEAEA] px-4 py-3 text-sm text-[#A61C1C]"
                >
                    {fetchError}
                </div>
            )}

            {/* Main Grid */}
            <div className="mt-6 grid grid-cols-1 gap-6 lg:grid-cols-12">
                {/* Input Form */}
                <aside className="card-surface min-w-0 p-5 lg:col-span-4">
                    <h2 className="font-serif text-2xl font-medium text-[#111827]">Datos anuales</h2>

                    <form onSubmit={(e) => e.preventDefault()} className="mt-5 space-y-6">
                        <fieldset className="space-y-4">
                            <legend className="text-xs font-semibold tracking-wider text-[#4B5563] uppercase">
                                Ingresos y cotizaciones
                            </legend>

                            <div>
                                <div className="flex items-baseline justify-between gap-2">
                                    <label htmlFor="irpf-salary" className="text-sm font-medium text-[#111827]">
                                        Salario bruto (€)
                                    </label>
                                    <span className="font-mono text-sm font-semibold text-[#1B3B6F] tabular-nums">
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
                                    aria-label="Ajustar salario bruto anual"
                                    aria-valuetext={formatEuros(input.salary)}
                                    className="legal-slider mt-3 w-full"
                                />
                                <input
                                    id="irpf-salary"
                                    type="number"
                                    min={0}
                                    max={2000000}
                                    step={100}
                                    value={input.salary}
                                    onChange={(e) => updateField('salary', Number(e.target.value))}
                                    className="mt-2.5 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-3 py-2 font-mono text-sm text-[#111827] tabular-nums focus:bg-white"
                                />
                            </div>

                            <div>
                                <div className="flex items-center justify-between gap-2">
                                    <label htmlFor="irpf-ss" className="text-sm font-medium text-[#111827]">
                                        Seguridad Social (€)
                                    </label>
                                    <button
                                        type="button"
                                        onClick={estimateSs}
                                        title="Aproximación: 6,47 % del bruto hasta 58.914 €. Usa el importe de tu certificado de retenciones."
                                        className="rounded px-1.5 py-0.5 text-xs font-semibold text-[#1B3B6F] hover:bg-[#EEF3FA] hover:underline"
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
                                    className="mt-1.5 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-3 py-2 font-mono text-sm text-[#111827] tabular-nums focus:bg-white"
                                />
                            </div>

                            <div className="grid grid-cols-2 gap-3">
                                <div>
                                    <label htmlFor="irpf-other" className="block text-xs font-medium text-[#111827]">
                                        Otras rentas generales (€)
                                    </label>
                                    <input
                                        id="irpf-other"
                                        type="number"
                                        min={0}
                                        step={100}
                                        value={input.other}
                                        onChange={(e) => updateField('other', Number(e.target.value))}
                                        className="mt-1.5 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-3 py-2 font-mono text-sm text-[#111827] tabular-nums focus:bg-white"
                                    />
                                </div>
                                <div>
                                    <label htmlFor="irpf-savings" className="block text-xs font-medium text-[#111827]">
                                        Rentas del ahorro (€)
                                    </label>
                                    <input
                                        id="irpf-savings"
                                        type="number"
                                        min={0}
                                        step={100}
                                        value={input.savings}
                                        onChange={(e) => updateField('savings', Number(e.target.value))}
                                        className="mt-1.5 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-3 py-2 font-mono text-sm text-[#111827] tabular-nums focus:bg-white"
                                    />
                                </div>
                            </div>
                            <p className="text-xs text-[#4B5563]">
                                Importes netos: el modelo no resta gastos ni reducciones a otras rentas ni al ahorro.
                            </p>
                        </fieldset>

                        <fieldset className="border-t border-[#E4E4DF] pt-4">
                            <legend className="text-xs font-semibold tracking-wider text-[#4B5563] uppercase">
                                Situación personal
                            </legend>
                            <div className="mt-3 grid grid-cols-3 gap-2.5">
                                <div>
                                    <label htmlFor="irpf-age" className="block text-xs font-medium text-[#4B5563]">
                                        Edad
                                    </label>
                                    <input
                                        id="irpf-age"
                                        type="number"
                                        min={16}
                                        max={110}
                                        value={input.age}
                                        onChange={(e) => updateField('age', Number(e.target.value))}
                                        className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-2.5 py-1.5 font-mono text-sm text-[#111827] tabular-nums focus:bg-white"
                                    />
                                </div>
                                <div>
                                    <label htmlFor="irpf-children" className="block text-xs font-medium text-[#4B5563]">
                                        Hijos
                                    </label>
                                    <input
                                        id="irpf-children"
                                        type="number"
                                        min={0}
                                        max={12}
                                        value={input.children}
                                        onChange={(e) => updateField('children', Number(e.target.value))}
                                        className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-2.5 py-1.5 font-mono text-sm text-[#111827] tabular-nums focus:bg-white"
                                    />
                                </div>
                                <div>
                                    <label htmlFor="irpf-under3" className="block text-xs font-medium text-[#4B5563]">
                                        &lt; 3 años
                                    </label>
                                    <input
                                        id="irpf-under3"
                                        type="number"
                                        min={0}
                                        max={input.children}
                                        value={input.under3}
                                        onChange={(e) => updateField('under3', Number(e.target.value))}
                                        className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-2.5 py-1.5 font-mono text-sm text-[#111827] tabular-nums focus:bg-white"
                                    />
                                </div>
                            </div>
                            <p className="mt-1.5 text-xs text-[#4B5563]">
                                Hijos con derecho a mínimo. Si lo compartes con el otro progenitor, la ley lo reparte a
                                partes iguales (Art. 61) y aquí se aplica entero.
                            </p>
                            <div className="mt-3 grid grid-cols-2 gap-3">
                                <div>
                                    <label htmlFor="irpf-asc65" className="block text-xs font-medium text-[#4B5563]">
                                        Ascendientes &gt; 65 años
                                    </label>
                                    <input
                                        id="irpf-asc65"
                                        type="number"
                                        min={0}
                                        max={4}
                                        value={input.asc65}
                                        onChange={(e) => updateField('asc65', Number(e.target.value))}
                                        className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-2.5 py-1.5 font-mono text-sm text-[#111827] tabular-nums focus:bg-white"
                                    />
                                </div>
                                <div>
                                    <label htmlFor="irpf-asc75" className="block text-xs font-medium text-[#4B5563]">
                                        De ellos, &gt; 75 años
                                    </label>
                                    <input
                                        id="irpf-asc75"
                                        type="number"
                                        min={0}
                                        max={input.asc65}
                                        value={input.asc75}
                                        onChange={(e) => updateField('asc75', Number(e.target.value))}
                                        className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-2.5 py-1.5 font-mono text-sm text-[#111827] tabular-nums focus:bg-white"
                                    />
                                </div>
                            </div>
                            <div className="mt-3">
                                <label htmlFor="irpf-disability" className="block text-xs font-medium text-[#4B5563]">
                                    Tu grado de discapacidad
                                </label>
                                <select
                                    id="irpf-disability"
                                    value={input.disability}
                                    onChange={(e) =>
                                        setInput((prev) => ({ ...prev, disability: e.target.value as Disability }))
                                    }
                                    className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-2.5 py-1.5 text-sm text-[#111827] focus:bg-white"
                                >
                                    {DISABILITY_OPTIONS.map((opt) => (
                                        <option key={opt.value} value={opt.value}>
                                            {opt.label}
                                        </option>
                                    ))}
                                </select>
                            </div>
                        </fieldset>

                        <fieldset className="border-t border-[#E4E4DF] pt-4">
                            <legend className="text-xs font-semibold tracking-wider text-[#4B5563] uppercase">
                                Pagadores (Art. 96)
                            </legend>
                            <div className="mt-3 grid grid-cols-2 gap-3">
                                <div>
                                    <label htmlFor="irpf-payers" className="block text-xs font-medium text-[#4B5563]">
                                        N.º pagadores
                                    </label>
                                    <input
                                        id="irpf-payers"
                                        type="number"
                                        min={1}
                                        max={10}
                                        value={input.payers}
                                        onChange={(e) => updateField('payers', Number(e.target.value))}
                                        className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-2.5 py-1.5 font-mono text-sm text-[#111827] tabular-nums focus:bg-white"
                                    />
                                </div>
                                <div>
                                    <label
                                        htmlFor="irpf-second-payer"
                                        className="block text-xs font-medium text-[#4B5563]"
                                    >
                                        2.º y sig. (€)
                                    </label>
                                    <input
                                        id="irpf-second-payer"
                                        type="number"
                                        min={0}
                                        step={100}
                                        disabled={input.payers < 2}
                                        value={input.secondPayer}
                                        onChange={(e) => updateField('secondPayer', Number(e.target.value))}
                                        aria-describedby="second-payer-hint"
                                        className="mt-1 min-h-10 w-full rounded-lg border border-[#CDD2DA] bg-[#F7F7F5] px-2.5 py-1.5 font-mono text-sm text-[#111827] tabular-nums focus:bg-white disabled:cursor-not-allowed disabled:opacity-55"
                                    />
                                </div>
                            </div>
                            {input.payers < 2 && (
                                <p id="second-payer-hint" className="mt-1.5 text-xs text-[#4B5563]">
                                    Se activa a partir de 2 pagadores.
                                </p>
                            )}
                        </fieldset>
                    </form>
                </aside>

                {/* Chart + Article Breakdown */}
                <div className="min-w-0 space-y-6 lg:col-span-8">
                    <IrpfCurveChart
                        curve={curve}
                        currentSalary={input.salary}
                        inArt20Taper={result.inArt20Taper}
                        onSelectSalary={(euros) => updateField('salary', euros)}
                    />
                    <p className="-mt-3 text-xs text-[#4B5563]">
                        La curva muestra la cuota íntegra, antes de la deducción de la DA 61.ª. El recuadro de tipo
                        marginal sí la incluye.
                    </p>

                    {/* Article-by-Article Breakdown */}
                    <section className="card-surface overflow-hidden">
                        <div className="border-b border-[#E4E4DF] px-5 py-4">
                            <h2 className="font-serif text-2xl font-medium text-[#111827]">
                                Liquidación por artículos
                            </h2>
                        </div>

                        <div className="overflow-x-auto">
                            <table className="min-w-full divide-y divide-[#E4E4DF] text-sm">
                                <caption className="sr-only">
                                    Desglose paso a paso de la liquidación del IRPF según la Ley 35/2006
                                </caption>
                                <thead className="bg-[#F7F7F5] text-xs font-semibold text-[#4B5563]">
                                    <tr>
                                        <th scope="col" className="px-4 py-2.5 text-left">
                                            Precepto
                                        </th>
                                        <th scope="col" className="px-4 py-2.5 text-left">
                                            Concepto
                                        </th>
                                        <th scope="col" className="px-4 py-2.5 text-right">
                                            Importe
                                        </th>
                                    </tr>
                                </thead>
                                <tbody className="divide-y divide-[#E4E4DF]/70">
                                    {ledgerRows.map((row) => (
                                        <tr
                                            key={row.label}
                                            className={
                                                row.highlight === 'crimson'
                                                    ? 'bg-[#FCEAEA]/80'
                                                    : row.highlight === 'bold'
                                                      ? 'bg-[#F7F7F5] font-medium'
                                                      : ''
                                            }
                                        >
                                            <td className="px-4 py-2.5 whitespace-nowrap">
                                                <ExternalLink
                                                    href={boeActUrl(IRPF_BOE_ID, row.anchor)}
                                                    className="font-mono text-xs font-semibold text-[#1B3B6F] underline decoration-[#C7D7EE] underline-offset-4 hover:text-[#142C54]"
                                                >
                                                    {row.article}
                                                </ExternalLink>
                                            </td>
                                            <td className="px-4 py-2.5">
                                                <div className="text-sm text-[#111827]">{row.label}</div>
                                                {row.detail && (
                                                    <div className="text-xs text-[#4B5563]">{row.detail}</div>
                                                )}
                                            </td>
                                            <td
                                                className={`px-4 py-2.5 text-right font-mono text-sm whitespace-nowrap tabular-nums ${
                                                    row.highlight === 'crimson'
                                                        ? 'font-semibold text-[#A61C1C]'
                                                        : row.highlight === 'bold'
                                                          ? 'font-semibold text-[#111827]'
                                                          : 'text-[#111827]'
                                                }`}
                                            >
                                                {row.sign === '-' && row.amountCents > 0 ? '− ' : ''}
                                                {row.sign === '+' && row.amountCents > 0 ? '+ ' : ''}
                                                {formatCents(row.amountCents)}
                                            </td>
                                        </tr>
                                    ))}
                                </tbody>
                            </table>
                        </div>
                    </section>
                </div>
            </div>

            {/* Scope and limits */}
            <section aria-labelledby="irpf-scope" className="card-surface mt-8 p-6">
                <h2 id="irpf-scope" className="font-serif text-2xl font-medium text-[#111827]">
                    Qué calcula y qué no
                </h2>
                <div className="mt-4 grid gap-6 text-sm leading-relaxed text-[#4B5563] md:grid-cols-2">
                    <div>
                        <h3 className="font-semibold text-[#111827]">Incluye (ejercicio 2026)</h3>
                        <ul className="mt-2 list-disc space-y-1 pl-5">
                            <li>Tributación individual de un residente en territorio común.</li>
                            <li>
                                Rendimientos del trabajo: Seguridad Social, 2.000 € de otros gastos con el incremento
                                por discapacidad (Art. 19) y reducción del Art. 20.
                            </li>
                            <li>
                                Mínimo del contribuyente por edad, por descendientes y menores de 3 años, por
                                ascendientes y por tu propia discapacidad (Arts. 57 a 60).
                            </li>
                            <li>Escalas general estatal (Art. 63) y del ahorro (Arts. 66 y 76).</li>
                            <li>Deducción por rendimientos del trabajo de la DA 61.ª (hasta 590,89 €).</li>
                            <li>Umbrales de obligación de declarar del Art. 96.2 y 96.3.a.</li>
                        </ul>
                    </div>
                    <div>
                        <h3 className="font-semibold text-[#111827]">No incluye</h3>
                        <ul className="mt-2 list-disc space-y-1 pl-5">
                            <li>
                                La escala autonómica de tu comunidad: se usa la del Art. 65 (residentes en el
                                extranjero) como referencia. Tu cuota real puede ser mayor o menor.
                            </li>
                            <li>
                                Deducciones autonómicas, deducciones estatales del Art. 68 y deducciones por maternidad
                                y familia numerosa (Arts. 81 y 81 bis).
                            </li>
                            <li>Tributación conjunta (Arts. 82 a 84), País Vasco y Navarra.</li>
                            <li>
                                Aportaciones a planes de pensiones y otras reducciones de la base (Arts. 51 a 55), y
                                pensiones compensatorias o anualidades por alimentos.
                            </li>
                            <li>
                                Cálculo de rendimientos de capital, inmuebles, actividades económicas y ganancias: las
                                otras rentas y el ahorro se introducen ya netos.
                            </li>
                            <li>
                                El reparto del mínimo por descendientes entre progenitores (Art. 61), la discapacidad de
                                hijos o ascendientes y los límites de rentas de 8.000 € de los Arts. 58 y 59.
                            </li>
                            <li>
                                Retenciones e ingresos a cuenta: el resultado no es la cantidad a pagar o a devolver.
                            </li>
                        </ul>
                    </div>
                </div>
                <p className="mt-4 text-xs text-[#4B5563]">
                    La obligación de declarar supone que el ahorro tiene retención y que las otras rentas son del tipo
                    del Art. 96.2.c. Para tu declaración, usa los datos fiscales de la Agencia Tributaria.
                </p>
            </section>

            {/* Collapsible Formal Verification Summary */}
            <section aria-label="Verificación en Lean 4" className="mt-8">
                <details className="card-surface group overflow-hidden">
                    <summary className="flex cursor-pointer list-none items-center justify-between gap-4 px-6 py-4 hover:bg-[#F7F7F5]">
                        <div>
                            <h2 className="font-serif text-2xl font-medium text-[#111827]">
                                Verificación formal en Lean 4 ({theorems.length} teoremas)
                            </h2>
                            <p className="mt-0.5 text-sm text-[#4B5563]">
                                El motor de esta página coincide al céntimo con{' '}
                                <code className="font-mono text-xs text-[#111827]">TaxCalc</code> en un conjunto fijo de
                                casos generados por Lean.
                            </p>
                        </div>
                        <span
                            aria-hidden="true"
                            className="shrink-0 rounded-md border border-[#D5D8DE] bg-white px-2.5 py-1 text-xs font-medium text-[#4B5563] group-open:hidden"
                        >
                            Mostrar
                        </span>
                        <span
                            aria-hidden="true"
                            className="hidden shrink-0 rounded-md border border-[#D5D8DE] bg-white px-2.5 py-1 text-xs font-medium text-[#4B5563] group-open:inline"
                        >
                            Ocultar
                        </span>
                    </summary>

                    <div className="grid gap-3 border-t border-[#E4E4DF] p-6 md:grid-cols-2">
                        {theorems.map((thm) => (
                            <div key={thm.name} className="rounded-lg border border-[#E4E4DF] bg-[#F7F7F5] p-4">
                                <code className="font-mono text-xs font-semibold text-[#116149]">{thm.name}</code>
                                <p className="mt-1.5 text-sm leading-relaxed text-[#4B5563]">{thm.summary}</p>
                            </div>
                        ))}
                    </div>
                </details>
            </section>
        </Layout>
    );
}
