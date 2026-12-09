import { Head, Link } from '@inertiajs/react';
import Layout from '../../components/Layout';
import { boeActUrl } from '../../lib/format';
import type { CalculatorMeta } from '../../types';

interface CalculatorsIndexProps {
    calculators: CalculatorMeta[];
}

export default function CalculatorsIndex({ calculators }: CalculatorsIndexProps) {
    const liveCalculators = calculators.filter((c) => c.status === 'live');
    const plannedCalculators = calculators.filter((c) => c.status !== 'live');

    return (
        <Layout>
            <Head title="Calculadoras legales verificadas · Derecho Español en Lean 4" />

            <section className="border-b border-[#E5E2DC] pb-8">
                <p className="font-mono text-[11px] tracking-wider text-[#991B1B] uppercase">
                    Aritmética normativa verificada · TaxCalc
                </p>
                <h1 className="mt-2 font-serif text-4xl tracking-tight text-[#18181B] sm:text-5xl">
                    Calculadoras verificadas en Lean 4
                </h1>
                <p className="mt-3 max-w-2xl text-base leading-relaxed text-[#52525B]">
                    Cada calculadora traduce artículo por artículo la norma vigente del BOE a aritmética entera en
                    céntimos de euro, demuestra propiedades formales en Lean 4 y valida el motor web al céntimo mediante
                    pruebas diferenciales contra{' '}
                    <code className="font-mono text-xs text-[#18181B]">lake exe taxcalc</code>.
                </p>
            </section>

            {/* Live Featured Calculators */}
            <section className="mt-8 space-y-5">
                {liveCalculators.map((calc) => (
                    <div
                        key={calc.slug}
                        className="overflow-hidden rounded-lg border border-[#E5E2DC] bg-white shadow-2xs"
                    >
                        <div className="grid gap-6 p-6 sm:p-8 lg:grid-cols-12 lg:items-center">
                            <div className="lg:col-span-8">
                                <div className="flex flex-wrap items-center gap-2">
                                    <span className="inline-flex items-center gap-1.5 rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-3 py-0.5 font-mono text-[11px] font-semibold text-[#15803D]">
                                        <span className="h-1.5 w-1.5 rounded-full bg-[#15803D]" />
                                        En producción · Verificada
                                    </span>
                                    <span className="font-mono text-xs font-semibold text-[#991B1B]">
                                        {calc.lawCode} · {calc.lawRef}
                                    </span>
                                    <a
                                        href={boeActUrl(calc.boeId)}
                                        target="_blank"
                                        rel="noreferrer"
                                        className="font-mono text-xs text-[#71717A] underline decoration-[#E5E2DC] underline-offset-4 hover:text-[#991B1B]"
                                    >
                                        {calc.boeId} ↗
                                    </a>
                                </div>

                                <h2 className="mt-3 font-serif text-3xl text-[#18181B] sm:text-4xl">{calc.name}</h2>
                                <p className="mt-2 max-w-2xl text-sm leading-relaxed text-[#52525B] sm:text-base">
                                    {calc.description}
                                </p>

                                {calc.highlights && calc.highlights.length > 0 && (
                                    <ul className="mt-4 grid gap-2 sm:grid-cols-2">
                                        {calc.highlights.map((item) => (
                                            <li key={item} className="flex items-start gap-2 text-xs text-[#18181B]">
                                                <span className="mt-1 h-1.5 w-1.5 shrink-0 rounded-full bg-[#991B1B]" />
                                                <span>{item}</span>
                                            </li>
                                        ))}
                                    </ul>
                                )}
                            </div>

                            <div className="flex flex-col gap-3 border-t border-[#E5E2DC] pt-5 lg:col-span-4 lg:border-t-0 lg:border-l lg:pt-0 lg:pl-6">
                                <div className="rounded-md border border-[#FECACA] bg-[#FEF2F2] p-3.5">
                                    <p className="font-mono text-[10px] font-semibold tracking-wider text-[#991B1B] uppercase">
                                        Hallazgo cuantitativo
                                    </p>
                                    <p className="mt-1 font-mono text-xl font-semibold text-[#991B1B] tabular-nums">
                                        66,00 % marginal
                                    </p>
                                    <p className="mt-0.5 text-xs text-[#7F1D1D]">
                                        Pico real en el tramo de retirada de la reducción del Art. 20 LIRPF.
                                    </p>
                                </div>
                                <Link
                                    href={calc.href || `/calculadoras/${calc.slug}`}
                                    className="inline-flex items-center justify-center gap-2 rounded-md bg-[#991B1B] px-5 py-3 text-sm font-medium text-white shadow-2xs transition hover:bg-[#7F1D1D]"
                                >
                                    Abrir calculadora IRPF
                                    <span aria-hidden="true">→</span>
                                </Link>
                            </div>
                        </div>
                    </div>
                ))}
            </section>

            {/* Planned Calculators Registry */}
            {plannedCalculators.length > 0 && (
                <section className="mt-12">
                    <div className="flex flex-wrap items-end justify-between gap-2">
                        <div>
                            <p className="font-mono text-[11px] tracking-wider text-[#52525B] uppercase">
                                Hoja de ruta modular
                            </p>
                            <h2 className="mt-1 font-serif text-3xl text-[#18181B]">
                                Próximas calculadoras verificadas
                            </h2>
                        </div>
                        <span className="font-mono text-xs text-[#71717A]">
                            Misma arquitectura Lean 4 + verificación diferencial Go
                        </span>
                    </div>

                    <div className="mt-5 grid gap-5 md:grid-cols-2">
                        {plannedCalculators.map((calc) => (
                            <div
                                key={calc.slug}
                                className="flex flex-col justify-between rounded-lg border border-[#E5E2DC] bg-white/80 p-6"
                            >
                                <div>
                                    <div className="flex flex-wrap items-center justify-between gap-2">
                                        <span className="font-mono text-xs font-semibold text-[#52525B]">
                                            {calc.lawCode} · {calc.lawRef}
                                        </span>
                                        <span className="rounded-full border border-[#E5E2DC] bg-[#FAF9F6] px-2.5 py-0.5 font-mono text-[10px] font-medium text-[#71717A] uppercase">
                                            Planificada
                                        </span>
                                    </div>

                                    <h3 className="mt-3 font-serif text-2xl text-[#18181B]">{calc.name}</h3>
                                    <p className="mt-2 text-sm leading-relaxed text-[#52525B]">{calc.description}</p>

                                    {calc.highlights && calc.highlights.length > 0 && (
                                        <ul className="mt-4 space-y-1.5 border-t border-[#E5E2DC]/70 pt-3">
                                            {calc.highlights.map((h) => (
                                                <li key={h} className="flex items-start gap-2 text-xs text-[#52525B]">
                                                    <span className="mt-1.5 h-1 w-1 shrink-0 rounded-full bg-[#71717A]" />
                                                    <span>{h}</span>
                                                </li>
                                            ))}
                                        </ul>
                                    )}
                                </div>

                                <div className="mt-5 flex items-center justify-between border-t border-[#E5E2DC]/70 pt-3 text-xs">
                                    {calc.boeId ? (
                                        <a
                                            href={boeActUrl(calc.boeId)}
                                            target="_blank"
                                            rel="noreferrer"
                                            className="font-mono text-[#52525B] hover:text-[#991B1B]"
                                        >
                                            {calc.boeId} ↗
                                        </a>
                                    ) : (
                                        <span className="font-mono text-[#71717A]">BOE pendiente</span>
                                    )}
                                    <span className="font-mono text-[11px] text-[#71717A]">TaxCalc · Roadmap</span>
                                </div>
                            </div>
                        ))}
                    </div>
                </section>
            )}
        </Layout>
    );
}
