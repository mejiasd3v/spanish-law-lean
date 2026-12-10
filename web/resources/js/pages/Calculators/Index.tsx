import { Link } from '@inertiajs/react';
import ExternalLink from '../../components/ExternalLink';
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
            <header className="border-b border-[#E4E4DF] pb-8">
                <h1 className="font-serif text-4xl font-medium tracking-tight text-[#111827] sm:text-5xl">
                    Calculadoras verificadas
                </h1>
                <p className="mt-2 max-w-2xl text-base leading-relaxed text-[#4B5563]">
                    Aritmética exacta al céntimo en Go, que coincide con{' '}
                    <code className="font-mono text-sm text-[#111827]">TaxCalc</code> en Lean 4 en un conjunto fijo de
                    casos de prueba.
                </p>
            </header>

            {/* Live Calculators */}
            <section aria-label="Calculadoras disponibles" className="mt-8 space-y-5">
                {liveCalculators.map((calc) => (
                    <div key={calc.slug} className="card-surface overflow-hidden p-6 sm:p-8">
                        <div className="grid gap-6 lg:grid-cols-12 lg:items-center">
                            <div className="lg:col-span-8">
                                <div className="flex flex-wrap items-center gap-2.5 text-xs">
                                    <span className="inline-flex items-center gap-1.5 rounded-full border border-[#B4DEC9] bg-[#E6F4EF] px-2.5 py-0.5 font-semibold text-[#116149]">
                                        <span aria-hidden="true" className="h-1.5 w-1.5 rounded-full bg-[#116149]" />
                                        Disponible
                                    </span>
                                    <span className="font-mono font-semibold text-[#1B3B6F]">
                                        {calc.lawCode} · {calc.lawRef}
                                    </span>
                                    <ExternalLink
                                        href={boeActUrl(calc.boeId)}
                                        className="font-mono text-[#4B5563] underline decoration-[#CDD2DA] underline-offset-4 hover:text-[#1B3B6F]"
                                    >
                                        {calc.boeId}
                                    </ExternalLink>
                                </div>

                                <h2 className="mt-3 font-serif text-3xl font-medium text-[#111827]">{calc.name}</h2>
                                <p className="mt-2 max-w-xl text-sm leading-relaxed text-[#4B5563] sm:text-base">
                                    {calc.description}
                                </p>
                            </div>

                            <div className="flex flex-col gap-3 border-t border-[#E4E4DF] pt-5 lg:col-span-4 lg:border-t-0 lg:border-l lg:pt-0 lg:pl-6">
                                <div className="rounded-lg border border-[#F5C2C2] bg-[#FCEAEA] p-4">
                                    <p className="text-xs font-semibold text-[#A61C1C]">Art. 20 y DA 61.ª</p>
                                    <p className="mt-1 font-mono text-2xl font-semibold text-[#A61C1C] tabular-nums">
                                        86,00 %
                                    </p>
                                    <p className="mt-0.5 text-xs text-[#7F1515]">
                                        Tipo marginal en 2026 de 18.400 € a 18.500 € brutos, con 1.000 € de Seguridad
                                        Social.
                                    </p>
                                </div>
                                <Link
                                    href={calc.href || `/calculadoras/${calc.slug}`}
                                    className="pressable inline-flex min-h-11 items-center justify-center gap-2 rounded-lg bg-[#1B3B6F] px-5 py-2.5 text-sm font-semibold text-white hover:bg-[#142C54]"
                                >
                                    Abrir calculadora IRPF
                                    <span aria-hidden="true">→</span>
                                </Link>
                            </div>
                        </div>
                    </div>
                ))}
            </section>

            {/* Planned Calculators */}
            {plannedCalculators.length > 0 && (
                <section aria-labelledby="sec-proximas" className="mt-12">
                    <h2 id="sec-proximas" className="font-serif text-3xl font-medium text-[#111827]">
                        Próximas calculadoras
                    </h2>
                    <p className="mt-1 text-sm text-[#4B5563]">
                        Misma arquitectura en aritmética entera y verificación en Lean 4.
                    </p>

                    <div className="mt-5 grid gap-4 md:grid-cols-2">
                        {plannedCalculators.map((calc) => (
                            <div key={calc.slug} className="card-surface flex flex-col justify-between p-5">
                                <div>
                                    <div className="flex items-center justify-between gap-2 text-xs">
                                        <span className="font-mono font-semibold text-[#4B5563]">
                                            {calc.lawCode} · {calc.lawRef}
                                        </span>
                                        <span className="rounded-full border border-[#D5D8DE] bg-[#F7F7F5] px-2.5 py-0.5 font-medium text-[#4B5563]">
                                            Planificada
                                        </span>
                                    </div>

                                    <h3 className="mt-2.5 font-serif text-2xl font-medium text-[#111827]">
                                        {calc.name}
                                    </h3>
                                    <p className="mt-1.5 text-sm leading-relaxed text-[#4B5563]">{calc.description}</p>
                                </div>

                                {calc.boeId && (
                                    <div className="mt-4 border-t border-[#E4E4DF] pt-3">
                                        <ExternalLink
                                            href={boeActUrl(calc.boeId)}
                                            className="font-mono text-xs text-[#4B5563] underline decoration-[#CDD2DA] underline-offset-4 hover:text-[#1B3B6F]"
                                        >
                                            {calc.boeId}
                                        </ExternalLink>
                                    </div>
                                )}
                            </div>
                        ))}
                    </div>
                </section>
            )}
        </Layout>
    );
}
