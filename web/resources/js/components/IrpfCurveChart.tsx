import { type MouseEvent, useMemo, useState } from 'react';
import { formatBps, formatCents, formatEuros } from '../lib/format';
import type { CurvePoint } from '../types';

interface IrpfCurveChartProps {
    curve: CurvePoint[];
    currentSalary: number;
    inArt20Taper: boolean;
    onSelectSalary?: (euros: number) => void;
}

type ZoomMode = 'taper' | 'full';

const WIDTH = 760;
const HEIGHT = 310;
const PAD = { top: 20, right: 20, bottom: 40, left: 50 };
const PLOT_W = WIDTH - PAD.left - PAD.right;
const PLOT_H = HEIGHT - PAD.top - PAD.bottom;

export default function IrpfCurveChart({ curve, currentSalary, inArt20Taper, onSelectSalary }: IrpfCurveChartProps) {
    const [zoom, setZoom] = useState<ZoomMode>(() => (currentSalary > 65000 ? 'full' : 'taper'));
    const [hoverPoint, setHoverPoint] = useState<CurvePoint | null>(null);

    const maxX = zoom === 'taper' ? 65000 : 350000;

    const visiblePoints = useMemo(() => {
        const sorted = [...curve].sort((a, b) => a.grossEuros - b.grossEuros);
        const within = sorted.filter((p) => p.grossEuros <= maxX);
        if (within.length >= 2) return within;
        return sorted;
    }, [curve, maxX]);

    const maxRatePct = useMemo(() => {
        const peakBps = visiblePoints.reduce((acc, p) => Math.max(acc, p.marginalRateBps, p.effectiveRateBps), 6600);
        return Math.max(70, Math.ceil(peakBps / 1000) * 10);
    }, [visiblePoints]);

    const xOf = (euros: number) => PAD.left + (Math.min(Math.max(euros, 0), maxX) / maxX) * PLOT_W;
    const yOf = (bps: number) =>
        PAD.top + PLOT_H - (Math.min(Math.max(bps / 100, 0), maxRatePct) / maxRatePct) * PLOT_H;

    // Detect the Art. 20 taper spike band dynamically from the curve (with sensible fallback)
    const taperBand = useMemo(() => {
        const spikePoints = visiblePoints.filter(
            (p) => p.grossEuros >= 12000 && p.grossEuros <= 32000 && p.marginalRateBps >= 3600,
        );
        if (spikePoints.length >= 2) {
            return {
                start: spikePoints[0].grossEuros,
                end: spikePoints[spikePoints.length - 1].grossEuros,
                peakBps: spikePoints.reduce((m, p) => Math.max(m, p.marginalRateBps), 0),
            };
        }
        return { start: 16825, end: 21750, peakBps: 6600 };
    }, [visiblePoints]);

    const marginalPath = useMemo(() => {
        if (visiblePoints.length === 0) return '';
        return visiblePoints
            .map((p, i) => `${i === 0 ? 'M' : 'L'}${xOf(p.grossEuros).toFixed(1)},${yOf(p.marginalRateBps).toFixed(1)}`)
            .join(' ');
    }, [visiblePoints, maxX, maxRatePct]);

    const effectivePath = useMemo(() => {
        if (visiblePoints.length === 0) return '';
        return visiblePoints
            .map(
                (p, i) => `${i === 0 ? 'M' : 'L'}${xOf(p.grossEuros).toFixed(1)},${yOf(p.effectiveRateBps).toFixed(1)}`,
            )
            .join(' ');
    }, [visiblePoints, maxX, maxRatePct]);

    const effectiveArea = useMemo(() => {
        if (visiblePoints.length < 2) return '';
        const first = visiblePoints[0];
        const last = visiblePoints[visiblePoints.length - 1];
        const baseY = (PAD.top + PLOT_H).toFixed(1);
        return `${effectivePath} L${xOf(last.grossEuros).toFixed(1)},${baseY} L${xOf(first.grossEuros).toFixed(1)},${baseY} Z`;
    }, [effectivePath, visiblePoints, maxX]);

    const currentPoint = useMemo(() => {
        if (visiblePoints.length === 0) return null;
        return visiblePoints.reduce((best, p) =>
            Math.abs(p.grossEuros - currentSalary) < Math.abs(best.grossEuros - currentSalary) ? p : best,
        );
    }, [visiblePoints, currentSalary]);

    const activeReadout = hoverPoint ?? currentPoint;

    const handlePointerMove = (e: MouseEvent<SVGSVGElement>) => {
        if (visiblePoints.length === 0) return;
        const rect = e.currentTarget.getBoundingClientRect();
        const svgX = ((e.clientX - rect.left) / rect.width) * WIDTH;
        const clamped = Math.min(Math.max(svgX - PAD.left, 0), PLOT_W);
        const euros = (clamped / PLOT_W) * maxX;
        const nearest = visiblePoints.reduce((best, p) =>
            Math.abs(p.grossEuros - euros) < Math.abs(best.grossEuros - euros) ? p : best,
        );
        setHoverPoint(nearest);
    };

    const handleClick = () => {
        if (hoverPoint && onSelectSalary) {
            onSelectSalary(hoverPoint.grossEuros);
        }
    };

    const yTicks = useMemo(() => {
        const ticks: number[] = [];
        const step = maxRatePct > 70 ? 20 : 10;
        for (let v = 0; v <= maxRatePct; v += step) {
            ticks.push(v);
        }
        return ticks;
    }, [maxRatePct]);

    const xTicks = useMemo(() => {
        return zoom === 'taper'
            ? [0, 10000, 20000, 30000, 40000, 50000, 65000]
            : [0, 50000, 100000, 150000, 200000, 250000, 300000, 350000];
    }, [zoom]);

    const showPin = currentSalary >= 0 && currentSalary <= maxX;
    const pinX = xOf(currentSalary);

    return (
        <div className="rounded-lg border border-[#E5E2DC] bg-white p-5">
            <div className="flex flex-wrap items-start justify-between gap-3">
                <div>
                    <p className="font-mono text-[11px] tracking-wider text-[#991B1B] uppercase">
                        Curva de progresividad real · Ley 35/2006
                    </p>
                    <h2 className="mt-0.5 font-serif text-2xl text-[#18181B]">
                        Tipo marginal real frente a tipo efectivo
                    </h2>
                </div>

                <div className="inline-flex rounded-md border border-[#E5E2DC] bg-[#FAF9F6] p-0.5 text-xs">
                    <button
                        type="button"
                        onClick={() => setZoom('taper')}
                        className={`rounded px-2.5 py-1 font-medium transition ${
                            zoom === 'taper'
                                ? 'bg-white text-[#991B1B] shadow-2xs ring-1 ring-[#E5E2DC]'
                                : 'text-[#52525B] hover:text-[#18181B]'
                        }`}
                    >
                        0–65k € (Art. 20)
                    </button>
                    <button
                        type="button"
                        onClick={() => setZoom('full')}
                        className={`rounded px-2.5 py-1 font-medium transition ${
                            zoom === 'full'
                                ? 'bg-white text-[#991B1B] shadow-2xs ring-1 ring-[#E5E2DC]'
                                : 'text-[#52525B] hover:text-[#18181B]'
                        }`}
                    >
                        0–350k € (Completa)
                    </button>
                </div>
            </div>

            <div className="mt-4 flex flex-wrap items-center justify-between gap-3 rounded-md border border-[#E5E2DC] bg-[#FAF9F6] px-3.5 py-2 text-xs">
                <div className="flex flex-wrap items-center gap-4">
                    <span className="inline-flex items-center gap-1.5 font-medium text-[#18181B]">
                        <span className="h-0.5 w-4 rounded bg-[#B91C1C]" />
                        Tipo marginal (+100 €)
                    </span>
                    <span className="inline-flex items-center gap-1.5 font-medium text-[#18181B]">
                        <span className="h-0.5 w-4 rounded bg-[#1E3A5F]" />
                        Tipo efectivo sobre bruto
                    </span>
                    <span className="inline-flex items-center gap-1.5 text-[#991B1B]">
                        <span className="h-2.5 w-2.5 rounded-xs border border-[#FECACA] bg-[#FEE2E2]" />
                        Banda retirada Art. 20
                    </span>
                </div>

                {activeReadout && (
                    <div className="flex flex-wrap items-center gap-3 font-mono text-[11px] tabular-nums">
                        <span className="text-[#52525B]">
                            {hoverPoint ? 'Cursor' : 'Tu salario'}:{' '}
                            <strong className="text-[#18181B]">{formatEuros(activeReadout.grossEuros)}</strong>
                        </span>
                        <span className="text-[#B91C1C]">
                            Marg: <strong>{formatBps(activeReadout.marginalRateBps)}</strong>
                        </span>
                        <span className="text-[#1E3A5F]">
                            Efec: <strong>{formatBps(activeReadout.effectiveRateBps)}</strong>
                        </span>
                        <span className="hidden text-[#52525B] sm:inline">
                            Cuota:{' '}
                            <strong className="text-[#18181B]">{formatCents(activeReadout.totalTaxCents)}</strong>
                        </span>
                    </div>
                )}
            </div>

            <div className="mt-3 overflow-hidden">
                <svg
                    viewBox={`0 0 ${WIDTH} ${HEIGHT}`}
                    className="h-auto w-full cursor-crosshair select-none"
                    role="img"
                    aria-label="Gráfico de tipo marginal y tipo efectivo del IRPF por salario bruto"
                    onMouseMove={handlePointerMove}
                    onMouseLeave={() => setHoverPoint(null)}
                    onClick={handleClick}
                >
                    <defs>
                        <linearGradient id="irpfEffectiveFill" x1="0" y1="0" x2="0" y2="1">
                            <stop offset="0%" stopColor="#1E3A5F" stopOpacity="0.12" />
                            <stop offset="100%" stopColor="#1E3A5F" stopOpacity="0.01" />
                        </linearGradient>
                    </defs>

                    {/* Art. 20 taper highlight zone */}
                    {taperBand.start < maxX && (
                        <g>
                            <rect
                                x={xOf(taperBand.start)}
                                y={PAD.top}
                                width={Math.max(4, xOf(Math.min(taperBand.end, maxX)) - xOf(taperBand.start))}
                                height={PLOT_H}
                                fill="#FEE2E2"
                                fillOpacity={inArt20Taper ? 0.65 : 0.42}
                            />
                            <text
                                x={xOf((taperBand.start + Math.min(taperBand.end, maxX)) / 2)}
                                y={PAD.top + 13}
                                textAnchor="middle"
                                className="fill-[#991B1B] font-mono text-[10px] font-semibold"
                            >
                                Art. 20 ({Math.round(taperBand.peakBps / 100)}%)
                            </text>
                        </g>
                    )}

                    {/* Horizontal gridlines */}
                    {yTicks.map((pct) => {
                        const y = yOf(pct * 100);
                        return (
                            <g key={pct}>
                                <line
                                    x1={PAD.left}
                                    x2={WIDTH - PAD.right}
                                    y1={y}
                                    y2={y}
                                    stroke={pct === 0 ? '#D4D0C8' : '#EFECE6'}
                                    strokeWidth={1}
                                />
                                <text
                                    x={PAD.left - 8}
                                    y={y + 3.5}
                                    textAnchor="end"
                                    className="fill-[#71717A] font-mono text-[10px]"
                                >
                                    {pct}%
                                </text>
                            </g>
                        );
                    })}

                    {/* X axis ticks */}
                    {xTicks.map((euros) => {
                        const x = xOf(euros);
                        return (
                            <g key={euros}>
                                <line x1={x} x2={x} y1={PAD.top + PLOT_H} y2={PAD.top + PLOT_H + 5} stroke="#D4D0C8" />
                                <text
                                    x={x}
                                    y={HEIGHT - 12}
                                    textAnchor="middle"
                                    className="fill-[#71717A] font-mono text-[10px]"
                                >
                                    {euros === 0 ? '0 €' : `${euros / 1000}k €`}
                                </text>
                            </g>
                        );
                    })}

                    {/* Effective rate fill + line */}
                    {effectiveArea && <path d={effectiveArea} fill="url(#irpfEffectiveFill)" />}
                    {effectivePath && (
                        <path d={effectivePath} fill="none" stroke="#1E3A5F" strokeWidth={2} strokeLinejoin="round" />
                    )}

                    {/* Marginal rate line */}
                    {marginalPath && (
                        <path d={marginalPath} fill="none" stroke="#B91C1C" strokeWidth={2.25} strokeLinejoin="round" />
                    )}

                    {/* Hover hairline */}
                    {hoverPoint && (
                        <g>
                            <line
                                x1={xOf(hoverPoint.grossEuros)}
                                x2={xOf(hoverPoint.grossEuros)}
                                y1={PAD.top}
                                y2={PAD.top + PLOT_H}
                                stroke="#71717A"
                                strokeWidth={1}
                                strokeDasharray="3 3"
                            />
                            <circle
                                cx={xOf(hoverPoint.grossEuros)}
                                cy={yOf(hoverPoint.marginalRateBps)}
                                r={4}
                                fill="#B91C1C"
                                stroke="#FFFFFF"
                                strokeWidth={1.5}
                            />
                            <circle
                                cx={xOf(hoverPoint.grossEuros)}
                                cy={yOf(hoverPoint.effectiveRateBps)}
                                r={3.5}
                                fill="#1E3A5F"
                                stroke="#FFFFFF"
                                strokeWidth={1.5}
                            />
                        </g>
                    )}

                    {/* Live pin for user's current salary */}
                    {showPin && currentPoint && (
                        <g>
                            <line
                                x1={pinX}
                                x2={pinX}
                                y1={PAD.top}
                                y2={PAD.top + PLOT_H}
                                stroke="#18181B"
                                strokeWidth={1.5}
                            />
                            <circle
                                cx={pinX}
                                cy={yOf(currentPoint.marginalRateBps)}
                                r={5}
                                fill="#991B1B"
                                stroke="#FFFFFF"
                                strokeWidth={2}
                            />
                            <circle
                                cx={pinX}
                                cy={yOf(currentPoint.effectiveRateBps)}
                                r={4.5}
                                fill="#1E3A5F"
                                stroke="#FFFFFF"
                                strokeWidth={2}
                            />
                            <rect
                                x={Math.min(Math.max(pinX - 38, PAD.left), WIDTH - PAD.right - 76)}
                                y={PAD.top + PLOT_H - 22}
                                width={76}
                                height={18}
                                rx={3}
                                fill="#18181B"
                            />
                            <text
                                x={Math.min(Math.max(pinX, PAD.left + 38), WIDTH - PAD.right - 38)}
                                y={PAD.top + PLOT_H - 10}
                                textAnchor="middle"
                                className="fill-white font-mono text-[10px] font-medium"
                            >
                                {formatEuros(currentSalary)}
                            </text>
                        </g>
                    )}
                </svg>
            </div>

            <p className="mt-2 text-[11px] text-[#71717A]">
                Haz clic en cualquier punto del gráfico para fijar ese salario bruto. El pico de la zona sombreada
                corresponde a la retirada progresiva de la reducción del artículo 20 LIRPF (pendiente 1,15 sobre el
                rendimiento neto del trabajo).
            </p>
        </div>
    );
}
