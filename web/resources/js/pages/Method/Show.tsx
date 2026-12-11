import { Link } from '@inertiajs/react';
import type { ReactNode } from 'react';
import ExternalLink from '../../components/ExternalLink';
import Layout from '../../components/Layout';
import { describeSnapshot, formatInt, labelForKind, PROVED_LABEL, RECORDED_LABEL } from '../../lib/format';
import type { Summary } from '../../types';

interface MethodShowProps {
    summary: Summary;
    recordedBySource: Record<string, number>;
    provedByKind: Record<string, number>;
}

const SOURCE_LABELS: Record<string, string> = {
    reading: 'Lectura del texto con reglas reproducibles, revisada a mano',
    annulledByTC: 'Sentencias del Tribunal Constitucional citadas en el análisis del BOE',
    overlap: 'Comparación de definiciones legales entre normas',
};

const PIPELINE: { step: string; title: string; body: ReactNode }[] = [
    {
        step: '1',
        title: 'Descarga',
        body: (
            <>
                Los textos consolidados se descargan en XML desde la API de datos abiertos del BOE (
                <code className="font-mono text-xs">tools/boe_fetch.py</code>).
            </>
        ),
    },
    {
        step: '2',
        title: 'Análisis',
        body: (
            <>
                Un programa en Python extrae preceptos, subdivisiones, vigencia y remisiones, y busca defectos (
                <code className="font-mono text-xs">tools/boe_parse.py</code>,{' '}
                <code className="font-mono text-xs">tools/check.py</code>).
            </>
        ),
    },
    {
        step: '3',
        title: 'Generación',
        body: (
            <>
                Otro programa escribe cada ley como datos de Lean 4 y cada afirmación como un teorema (
                <code className="font-mono text-xs">tools/gen_lean.py</code>).
            </>
        ),
    },
    {
        step: '4',
        title: 'Comprobación',
        body: (
            <>
                El núcleo de Lean 4 comprueba cada teorema, en su mayoría con{' '}
                <code className="font-mono text-xs">decide +kernel</code>.
            </>
        ),
    },
];

export default function MethodShow({ summary, recordedBySource, provedByKind }: MethodShowProps) {
    const snapshotText = describeSnapshot(summary.snapshot);
    const provedKinds = Object.entries(provedByKind).sort((a, b) => b[1] - a[1]);
    const recordedSources = Object.entries(recordedBySource).sort((a, b) => b[1] - a[1]);

    return (
        <Layout>
            <header className="border-b border-[#E4E4DF] pb-8">
                <p className="font-mono text-xs font-semibold tracking-wider text-[#1B3B6F] uppercase">
                    Método y fuentes
                </p>
                <h1 className="mt-3 font-serif text-4xl font-medium tracking-tight text-[#111827] sm:text-5xl">
                    Qué prueba Lean y qué no
                </h1>
                <p className="mt-3 max-w-2xl text-base leading-relaxed text-[#4B5563]">
                    Una prueba en Lean es una garantía sobre un modelo del texto legal, no sobre el Derecho en sí. Esta
                    página explica cómo se construye ese modelo, qué comprueba el núcleo de Lean y dónde sigue haciendo
                    falta confiar en otras piezas.
                </p>
            </header>

            <section aria-labelledby="sec-proceso" className="mt-10">
                <h2 id="sec-proceso" className="font-serif text-3xl font-medium text-[#111827]">
                    Del BOE a Lean 4
                </h2>
                <ol className="mt-5 grid gap-4 md:grid-cols-2 lg:grid-cols-4">
                    {PIPELINE.map((item) => (
                        <li key={item.step} className="card-surface p-5">
                            <p className="font-mono text-xs font-semibold text-[#1B3B6F]">Paso {item.step}</p>
                            <h3 className="mt-1 font-serif text-xl font-medium text-[#111827]">{item.title}</h3>
                            <p className="mt-2 text-sm leading-relaxed text-[#4B5563]">{item.body}</p>
                        </li>
                    ))}
                </ol>
                <p className="mt-4 max-w-3xl text-sm leading-relaxed text-[#4B5563]">
                    Resultado actual: {formatInt(summary.laws_modelled)} leyes, {formatInt(summary.provisions_total)}{' '}
                    preceptos ({formatInt(summary.provisions_in_force)} en vigor),{' '}
                    {formatInt(summary.subdivisions_total)} subdivisiones y {formatInt(summary.valid_refs_proved)}{' '}
                    remisiones comprobadas.
                </p>
            </section>

            <section aria-labelledby="sec-significa" className="mt-12 grid gap-6 lg:grid-cols-2">
                <div className="rounded-xl border border-[#B4DEC9] bg-[#E6F4EF] p-6">
                    <h2 id="sec-significa" className="font-serif text-2xl font-medium text-[#116149]">
                        Qué garantiza una prueba
                    </h2>
                    <ul className="mt-4 list-disc space-y-2.5 pl-5 text-sm leading-relaxed text-[#111827]">
                        <li>
                            El núcleo de Lean ha comprobado cada paso de la deducción. Si el teorema dice que una
                            remisión apunta a un precepto vigente, eso es cierto en el modelo generado.
                        </li>
                        <li>
                            Ningún archivo Lean del proyecto usa <code className="font-mono text-xs">sorry</code>,{' '}
                            <code className="font-mono text-xs">native_decide</code> ni axiomas propios. El script{' '}
                            <code className="font-mono text-xs">tools/audit.sh</code> lo comprueba.
                        </li>
                        <li>
                            Algunos teoremas usan los axiomas estándar de Lean (
                            <code className="font-mono text-xs">propext</code>,{' '}
                            <code className="font-mono text-xs">Classical.choice</code>,{' '}
                            <code className="font-mono text-xs">Quot.sound</code>). Las páginas de Título X y del deber
                            tributario indican cuáles usa cada teorema.
                        </li>
                    </ul>
                </div>

                <div className="rounded-xl border border-[#F2D492] bg-[#FEF6E4] p-6">
                    <h2 className="font-serif text-2xl font-medium text-[#854D0E]">Qué no garantiza</h2>
                    <ul className="mt-4 list-disc space-y-2.5 pl-5 text-sm leading-relaxed text-[#111827]">
                        <li>
                            Que el modelo copie fielmente el BOE. Los programas de descarga, análisis y generación están
                            fuera de la prueba: un error en ellos produciría un modelo equivocado con teoremas válidos.
                        </li>
                        <li>
                            Que la interpretación jurídica sea la correcta. Los análisis del deber tributario y del
                            Título X formalizan una lectura concreta; el teorema vale para esa lectura.
                        </li>
                        <li>
                            Que la calculadora web sea la de Lean. La calculadora es una traducción a Go del modelo{' '}
                            <code className="font-mono text-xs">TaxCalc</code>, comparada con Lean en pruebas
                            automáticas sobre casos concretos, no demostrada equivalente.
                        </li>
                        <li>Asesoramiento legal o fiscal de ningún tipo.</li>
                    </ul>
                </div>
            </section>

            <section aria-labelledby="sec-errores" className="mt-12">
                <h2 id="sec-errores" className="font-serif text-3xl font-medium text-[#111827]">
                    Errores probados y errores registrados
                </h2>
                <p className="mt-2 max-w-3xl text-sm leading-relaxed text-[#4B5563]">
                    De los {formatInt(summary.faults_total)} errores detectados, cada uno lleva una etiqueta. Para los
                    registrados, Lean solo comprueba que el registro está bien formado, no que el defecto exista.
                </p>

                <div className="mt-5 grid gap-5 md:grid-cols-2">
                    <div className="card-surface p-6">
                        <div className="flex items-baseline justify-between gap-3">
                            <h3 className="font-serif text-xl font-medium text-[#116149]">{PROVED_LABEL}</h3>
                            <span className="font-mono text-2xl font-semibold text-[#116149] tabular-nums">
                                {formatInt(summary.faults_proved_in_lean)}
                            </span>
                        </div>
                        <p className="mt-2 text-sm leading-relaxed text-[#4B5563]">
                            El defecto es un teorema sobre el modelo del texto: Lean lo comprueba directamente.
                        </p>
                        <ul className="mt-4 divide-y divide-[#E4E4DF] border-t border-[#E4E4DF] text-sm">
                            {provedKinds.map(([kind, count]) => (
                                <li key={kind} className="flex justify-between gap-3 py-2">
                                    <span className="text-[#111827]">{labelForKind(kind)}</span>
                                    <span className="font-mono text-[#4B5563] tabular-nums">{formatInt(count)}</span>
                                </li>
                            ))}
                        </ul>
                    </div>

                    <div className="card-surface p-6">
                        <div className="flex items-baseline justify-between gap-3">
                            <h3 className="font-serif text-xl font-medium text-[#854D0E]">{RECORDED_LABEL}</h3>
                            <span className="font-mono text-2xl font-semibold text-[#854D0E] tabular-nums">
                                {formatInt(summary.faults_recorded)}
                            </span>
                        </div>
                        <p className="mt-2 text-sm leading-relaxed text-[#4B5563]">
                            El defecto procede de otra fuente y queda anotado con ella. No tiene prueba en Lean.
                        </p>
                        <ul className="mt-4 divide-y divide-[#E4E4DF] border-t border-[#E4E4DF] text-sm">
                            {recordedSources.map(([source, count]) => (
                                <li key={source} className="flex justify-between gap-3 py-2">
                                    <span className="text-[#111827]">{SOURCE_LABELS[source] ?? source}</span>
                                    <span className="font-mono text-[#4B5563] tabular-nums">{formatInt(count)}</span>
                                </li>
                            ))}
                        </ul>
                    </div>
                </div>

                <Link
                    href="/errores"
                    className="mt-5 inline-flex items-center gap-1 text-sm font-medium text-[#1B3B6F] hover:text-[#142C54] hover:underline"
                >
                    Ver los {formatInt(summary.faults_total)} errores <span aria-hidden="true">→</span>
                </Link>
            </section>

            <section aria-labelledby="sec-fuentes" className="card-surface mt-12 p-6">
                <h2 id="sec-fuentes" className="font-serif text-2xl font-medium text-[#111827]">
                    Fuentes y condiciones de uso
                </h2>
                <div className="mt-3 space-y-3 text-sm leading-relaxed text-[#111827]">
                    <p>
                        Basado en datos de la{' '}
                        <ExternalLink
                            href="https://www.boe.es"
                            className="font-medium text-[#1B3B6F] underline underline-offset-4 hover:text-[#142C54]"
                        >
                            Agencia Estatal Boletín Oficial del Estado
                        </ExternalLink>
                        , obtenidos de su{' '}
                        <ExternalLink
                            href="https://www.boe.es/datosabiertos/"
                            className="font-medium text-[#1B3B6F] underline underline-offset-4 hover:text-[#142C54]"
                        >
                            API de datos abiertos
                        </ExternalLink>
                        .{snapshotText ? ` ${snapshotText}` : ''}
                    </p>
                    <p>
                        Los textos consolidados tienen carácter meramente informativo. Ley Probada no es una fuente
                        oficial y no está vinculada a la Agencia Estatal BOE ni cuenta con su respaldo. Solo la edición
                        oficial del BOE tiene validez jurídica.
                    </p>
                    <p>
                        Las iniciativas parlamentarias de{' '}
                        <Link href="/linter" className="font-medium text-[#1B3B6F] underline underline-offset-4">
                            BillLint
                        </Link>{' '}
                        proceden de los datos abiertos de las Cortes Generales.
                    </p>
                </div>
            </section>
        </Layout>
    );
}
