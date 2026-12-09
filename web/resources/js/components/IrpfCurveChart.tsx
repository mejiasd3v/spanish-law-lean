import { type KeyboardEvent, type MouseEvent, useMemo, useState } from 'react';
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
const HEIGHT = 300;
const PAD = { top: 22, right: 20, bottom: 38, left: 48 };
const PLOT_W = WIDTH - PAD.left - PAD.right;
const PLOT_H = HEIGHT - PAD.top - PAD.bottom;

export default function IrpfCurveChart({ curve, currentSalary, inArt20Taper, onSelectSalary }: IrpfCurveChartProps) {
    const [zoom, setZoom] = useState<ZoomMode>(() => (currentSalary > 65000 ? 'full' : 'taper'));
    const [activeIdx, setActiveIdx] = useState<number | null>(null);

    const maxX = zoom === 'taper' ? 65000 : 350000;

    const visiblePoints = useMemo(() => {
        const sorted = [...curve].sort((a, b) => a.grossEuros - b.grossEuros);
        const within = sorted.filter((p) => p.grossEuros <= maxX);
        return within.length >= 2 ? within : sorted;
    }, [curve, maxX]);

    const maxRatePct = useMemo(() => {
        const peakBps = visiblePoints.reduce((acc, p) => Math.max(acc, p.marginalRateBps, p.effectiveRateBps), 6600);
        return Math.max(70, Math.ceil(peakBps / 1000) * 10);
    }, [visiblePoints]);

    const xOf = (euros: number) => PAD.left + (Math.min(Math.max(euros, 0), maxX) / maxX) * PLOT_W;
    const yOf = (bps: number) =>
        PAD.top + PLOT_H - (Math.min(Math.max(bps / 100, 0), maxRatePct) / maxRatePct) * PLOT_H;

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

    const currentIdx = useMemo(() => {
        if (visiblePoints.length === 0) return 0;
        let bestIdx = 0;
        let bestDiff = Infinity;
        for (let i = 0; i < visiblePoints.length; i++) {
            const diff = Math.abs(visiblePoints[i].grossEuros - currentSalary);
            if (diff < bestDiff) {
                bestDiff = diff;
                bestIdx = i;
            }
        }
        return bestIdx;
    }, [visiblePoints, currentSalary]);

    const currentPoint = visiblePoints[currentIdx] ?? null;
    const hoverPoint = activeIdx !== null ? (visiblePoints[activeIdx] ?? null) : null;
    const activeReadout = hoverPoint ?? currentPoint;

    const handlePointerMove = (e: MouseEvent<SVGSVGElement>) => {
        if (visiblePoints.length === 0) return;
        const rect = e.currentTarget.getBoundingClientRect();
        const svgX = ((e.clientX - rect.left) / rect.width) * WIDTH;
        const clamped = Math.min(Math.max(svgX - PAD.left, 0), PLOT_W);
        const euros = (clamped / PLOT_W) * maxX;
        let bestIdx = 0;
        let bestDiff = Infinity;
        for (let i = 0; i < visiblePoints.length; i++) {
            const diff = Math.abs(visiblePoints[i].grossEuros - euros);
            if (diff < bestDiff) {
                bestDiff = diff;
                bestIdx = i;
            }
        }
        setActiveIdx(bestIdx);
    };

    const handleKeyDown = (e: KeyboardEvent<SVGSVGElement>) => {
        if (visiblePoints.length === 0) return;
        const baseIdx = activeIdx ?? currentIdx;
        if (e.key === 'ArrowRight') {
            e.preventDefault();
            setActiveIdx(Math.min(visiblePoints.length - 1, baseIdx + 1));
        } else if (e.key === 'ArrowLeft') {
            e.preventDefault();
            setActiveIdx(Math.max(0, baseIdx - 1));
        } else if (e.key === 'Home') {
            e.preventDefault();
            setActiveIdx(0);
        } else if (e.key === 'End') {
            e.preventDefault();
            setActiveIdx(visiblePoints.length - 1);
        } else if ((e.key === 'Enter' || e.key === ' ') && hoverPoint && onSelectSalary) {
            e.preventDefault();
            onSelectSalary(hoverPoint.grossEuros);
        }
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

    const summaryRows = useMemo(() => {
        const targets =
            zoom === 'taper'
                ? [15876, 18400, 22000, 35000, 50000, 65000]
                : [18400, 35000, 60000, 100000, 200000, 350000];
        return targets
            .map((t) =>
                visiblePoints.reduce((best, p) =>
                    Math.abs(p.grossEuros - t) < Math.abs(best.grossEuros - t) ? p : best,
                ),
            )
            .filter((p, idx, arr) => p && arr.findIndex((x) => x.grossEuros === p.grossEuros) === idx);
    }, [visiblePoints, zoom]);

    const showPin = currentSalary >= 0 && currentSalary <= maxX;
    const pinX = xOf(currentSalary);

    return (
        <figure className="card-surface p-5">
            <div className="flex flex-wrap items-center justify-between gap-3">
                <h2 className="font-serif text-2xl font-medium text-[#111827]">Tipo marginal frente a tipo efectivo</h2>

                <div
                    role="group"
                    aria-label="Rango del gráfico"
                    className="inline-flex rounded-lg border border-[#D5D8DE] bg-[#F7F7F5] p-1 text-xs"
                >
                    <button
                        type="button"
                        aria-pressed={zoom === 'taper'}
                        onClick={() => {
                            setZoom('taper');
                            setActiveIdx(null);
                        }}
                        className={`min-h-8 rounded-md px-3 py-1 font-medium transition-colors ${
                            zoom === 'taper'
                                ? 'bg-white text-[#1B3B6F] shadow-[0_1px_2px_rgba(17,24,39,0.06)] ring-1 ring-[#C7D7EE]'
                                : 'text-[#4B5563] hover:text-[#111827]'
                        }`}
                    >
                        0–65k €
                    </button>
                    <button
                        type="button"
                        aria-pressed={zoom === 'full'}
                        onClick={() => {
                            setZoom('full');
                            setActiveIdx(null);
                        }}
                        className={`min-h-8 rounded-md px-3 py-1 font-medium transition-colors ${
                            zoom === 'full'
                                ? 'bg-white text-[#1B3B6F] shadow-[0_1px_2px_rgba(17,24,39,0.06)] ring-1 ring-[#C7D7EE]'
                                : 'text-[#4B5563] hover:text-[#111827]'
                        }`}
                    >
                        0–350k €
                    </button>
                </div>
            </div>

            <div className="mt-3 flex flex-wrap items-center justify-between gap-3 rounded-lg border border-[#E4E4DF] bg-[#F7F7F5] px-3.5 py-2 text-xs">
                <div className="flex flex-wrap items-center gap-4">
                    <span className="inline-flex items-center gap-2 font-medium text-[#111827]">
                        <svg aria-hidden="true" width="18" height="4" viewBox="0 0 18 4">
                            <line x1="0" y1="2" x2="18" y2="2" stroke="#A61C1C" strokeWidth="2.5" />
                        </svg>
                        Marginal (+100 €)
                    </span>
                    <span className="inline-flex items-center gap-2 font-medium text-[#111827]">
                        <svg aria-hidden="true" width="18" height="4" viewBox="0 0 18 4">
                            <line
                                x1="0"
                                y1="2"
                                x2="18"
                                y2="2"
                                stroke="#1B3B6F"
                                strokeWidth="2.2"
                                strokeDasharray="5 3"
                            />
                        </svg>
                        Efectivo
                    </span>
                    <span className="inline-flex items-center gap-1.5 text-[#A61C1C]">
                        <span
                            aria-hidden="true"
                            className="h-2.5 w-2.5 rounded-xs border border-[#F5C2C2] bg-[#FCEAEA]"
                        />
                        Retirada Art. 20
                    </span>
                </div>

                {activeReadout && (
                    <div
                        aria-live="polite"
                        className="flex flex-wrap items-center gap-3 font-mono text-xs tabular-nums"
                    >
                        <span className="text-[#4B5563]">
                            {hoverPoint ? 'Punto' : 'Salario'}:{' '}
                            <strong className="text-[#111827]">{formatEuros(activeReadout.grossEuros)}</strong>
                        </span>
                        <span className="text-[#A61C1C]">
                            Marg: <strong>{formatBps(activeReadout.marginalRateBps)}</strong>
                        </span>
                        <span className="text-[#1B3B6F]">
                            Efec: <strong>{formatBps(activeReadout.effectiveRateBps)}</strong>
                        </span>
                    </div>
                )}
            </div>

            <div className="mt-3 overflow-hidden">
                <svg
                    viewBox={`0 0 ${WIDTH} ${HEIGHT}`}
                    tabIndex={0}
                    role="application"
                    aria-label="Gráfico interactivo de tipo marginal y efectivo del IRPF. Usa las flechas izquierda y derecha para recorrer salarios y Enter para seleccionar."
                    className="h-auto w-full cursor-crosshair rounded-md select-none"
                    onMouseMove={handlePointerMove}
                    onMouseLeave={() => setActiveIdx(null)}
                    onBlur={() => setActiveIdx(null)}
                    onKeyDown={handleKeyDown}
                    onClick={handleClick}
                >
                    <defs>
                        <linearGradient id="irpfEffectiveFill" x1="0" y1="0" x2="0" y2="1">
                            <stop offset="0%" stopColor="#1B3B6F" stopOpacity="0.11" />
                            <stop offset="100%" stopColor="#1B3B6F" stopOpacity="0.01" />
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
                                fill="#FCEAEA"
                                fillOpacity={inArt20Taper ? 0.85 : 0.6}
                            />
                            <text
                                x={xOf((taperBand.start + Math.min(taperBand.end, maxX)) / 2)}
                                y={PAD.top + 14}
                                textAnchor="middle"
                                className="fill-[#A61C1C] font-mono text-[11px] font-semibold"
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
                                    stroke={pct === 0 ? '#CDD2DA' : '#EAEAE5'}
                                    strokeWidth={1}
                                />
                                <text
                                    x={PAD.left - 8}
                                    y={y + 4}
                                    textAnchor="end"
                                    className="fill-[#4B5563] font-mono text-[11px]"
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
                                <line x1={x} x2={x} y1={PAD.top + PLOT_H} y2={PAD.top + PLOT_H + 5} stroke="#CDD2DA" />
                                <text
                                    x={x}
                                    y={HEIGHT - 10}
                                    textAnchor="middle"
                                    className="fill-[#4B5563] font-mono text-[11px]"
                                >
                                    {euros === 0 ? '0 €' : `${euros / 1000}k €`}
                                </text>
                            </g>
                        );
                    })}

                    {/* Effective rate fill + dashed line */}
                    {effectiveArea && <path d={effectiveArea} fill="url(#irpfEffectiveFill)" />}
                    {effectivePath && (
                        <path
                            d={effectivePath}
                            fill="none"
                            stroke="#1B3B6F"
                            strokeWidth={2.2}
                            strokeDasharray="6 4"
                            strokeLinejoin="round"
                        />
                    )}

                    {/* Marginal rate solid line */}
                    {marginalPath && (
                        <path d={marginalPath} fill="none" stroke="#A61C1C" strokeWidth={2.4} strokeLinejoin="round" />
                    )}

                    {/* Hover / keyboard focus hairline */}
                    {hoverPoint && (
                        <g>
                            <line
                                x1={xOf(hoverPoint.grossEuros)}
                                x2={xOf(hoverPoint.grossEuros)}
                                y1={PAD.top}
                                y2={PAD.top + PLOT_H}
                                stroke="#4B5563"
                                strokeWidth={1.25}
                                strokeDasharray="3 3"
                            />
                            <circle
                                cx={xOf(hoverPoint.grossEuros)}
                                cy={yOf(hoverPoint.marginalRateBps)}
                                r={4.5}
                                fill="#A61C1C"
                                stroke="#FFFFFF"
                                strokeWidth={1.5}
                            />
                            <circle
                                cx={xOf(hoverPoint.grossEuros)}
                                cy={yOf(hoverPoint.effectiveRateBps)}
                                r={4}
                                fill="#1B3B6F"
                                stroke="#FFFFFF"
                                strokeWidth={1.5}
                            />
                        </g>
                    )}

                    {/* Pin for current salary */}
                    {showPin && currentPoint && (
                        <g>
                            <line
                                x1={pinX}
                                x2={pinX}
                                y1={PAD.top}
                                y2={PAD.top + PLOT_H}
                                stroke="#111827"
                                strokeWidth={1.5}
                            />
                            <circle
                                cx={pinX}
                                cy={yOf(currentPoint.marginalRateBps)}
                                r={5}
                                fill="#A61C1C"
                                stroke="#FFFFFF"
                                strokeWidth={2}
                            />
                            <circle
                                cx={pinX}
                                cy={yOf(currentPoint.effectiveRateBps)}
                                r={4.5}
                                fill="#1B3B6F"
                                stroke="#FFFFFF"
                                strokeWidth={2}
                            />
                            <rect
                                x={Math.min(Math.max(pinX - 42, PAD.left), WIDTH - PAD.right - 84)}
                                y={PAD.top + PLOT_H - 24}
                                width={84}
                                height={20}
                                rx={4}
                                fill="#111827"
                            />
                            <text
                                x={Math.min(Math.max(pinX, PAD.left + 42), WIDTH - PAD.right - 42)}
                                y={PAD.top + PLOT_H - 10}
                                textAnchor="middle"
                                className="fill-white font-mono text-[11px] font-medium"
                            >
                                {formatEuros(currentSalary)}
                            </text>
                        </g>
                    )}
                </svg>
            </div>

            <figcaption className="mt-2 flex flex-wrap items-center justify-between gap-2 text-xs text-[#4B5563]">
                <span>Haz clic en la gráfica (o usa las flechas y Enter) para fijar un salario.</span>
            </figcaption>

            <details className="mt-3 border-t border-[#E4E4DF] pt-3">
                <summary className="cursor-pointer text-xs font-medium text-[#4B5563] hover:text-[#111827]">
                    Ver valores de la curva en tabla
                </summary>
                <div className="mt-2 overflow-x-auto">
                    <table className="min-w-full divide-y divide-[#E4E4DF] text-xs">
                        <caption className="sr-only">Puntos representativos de la curva del IRPF</caption>
                        <thead className="bg-[#F7F7F5] font-semibold text-[#4B5563]">
                            <tr>
                                <th scope="col" className="px-3 py-2 text-left">
                                    Salario bruto
                                </th>
                                <th scope="col" className="px-3 py-2 text-right">
                                    Cuota
                                </th>
                                <th scope="col" className="px-3 py-2 text-right">
                                    Efectivo
                                </th>
                                <th scope="col" className="px-3 py-2 text-right">
                                    Marginal
                                </th>
                            </tr>
                        </thead>
                        <tbody className="divide-y divide-[#E4E4DF]/70 font-mono tabular-nums">
                            {summaryRows.map((p) => (
                                <tr key={p.grossEuros}>
                                    <td className="px-3 py-2 text-[#111827]">{formatEuros(p.grossEuros)}</td>
                                    <td className="px-3 py-2 text-right text-[#111827]">
                                        {formatCents(p.totalTaxCents)}
                                    </td>
                                    <td className="px-3 py-2 text-right text-[#1B3B6F]">
                                        {formatBps(p.effectiveRateBps)}
                                    </td>
                                    <td className="px-3 py-2 text-right font-semibold text-[#A61C1C]">
                                        {formatBps(p.marginalRateBps)}
                                    </td>
                                </tr>
                            ))}
                        </tbody>
                    </table>
                </div>
            </details>
        </figure>
    );
}
