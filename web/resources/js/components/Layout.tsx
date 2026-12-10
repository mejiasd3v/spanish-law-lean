import { Link, usePage } from '@inertiajs/react';
import { type ReactNode, useEffect, useState } from 'react';
import { describeSnapshot } from '../lib/format';
import type { SharedProps } from '../types';
import ExternalLink from './ExternalLink';

interface LayoutProps {
    children: ReactNode;
}

interface NavItem {
    href: string;
    label: string;
    match: (url: string) => boolean;
}

const NAV_ITEMS: NavItem[] = [
    { href: '/', label: 'Inicio', match: (url) => url === '/' || url.startsWith('/?') },
    { href: '/errores', label: 'Errores', match: (url) => url.startsWith('/errores') },
    { href: '/calculadoras', label: 'Calculadoras', match: (url) => url.startsWith('/calculadoras') },
    { href: '/deber-tributario', label: 'Deber Fiscal', match: (url) => url.startsWith('/deber-tributario') },
    { href: '/titulo-x', label: 'Título X', match: (url) => url.startsWith('/titulo-x') },
    { href: '/linter', label: 'BillLint', match: (url) => url.startsWith('/linter') },
];

export default function Layout({ children }: LayoutProps) {
    const { url, props } = usePage<SharedProps>();
    const snapshotText = describeSnapshot(props.boeSnapshot);
    const [mobileOpen, setMobileOpen] = useState(false);

    useEffect(() => {
        if (!mobileOpen) return;
        const onKeyDown = (e: KeyboardEvent) => {
            if (e.key === 'Escape') setMobileOpen(false);
        };
        window.addEventListener('keydown', onKeyDown);
        return () => window.removeEventListener('keydown', onKeyDown);
    }, [mobileOpen]);

    return (
        <div className="flex min-h-screen flex-col bg-[#F7F7F5] text-[#111827]">
            <a
                href="#contenido-principal"
                className="sr-only focus:not-sr-only focus:fixed focus:top-3 focus:left-3 focus:z-50 focus:rounded-lg focus:bg-[#1B3B6F] focus:px-4 focus:py-2.5 focus:text-sm focus:font-semibold focus:text-white focus:shadow-md"
            >
                Saltar al contenido principal
            </a>

            <header className="sticky top-0 z-40 border-b border-[#E4E4DF] bg-[#F7F7F5]/95 backdrop-blur-sm">
                <div className="mx-auto flex h-16 max-w-5xl items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
                    <Link
                        href="/"
                        className="group flex items-center gap-2.5 rounded-lg py-1 pr-2 transition-colors hover:text-[#1B3B6F]"
                    >
                        <span
                            aria-hidden="true"
                            className="flex h-8 w-8 items-center justify-center rounded-md bg-[#1B3B6F] font-serif text-lg leading-none text-white transition-colors group-hover:bg-[#142C54]"
                        >
                            §
                        </span>
                        <span className="font-serif text-xl font-medium tracking-tight text-[#111827]">
                            Ley Probada
                        </span>
                    </Link>

                    <nav aria-label="Navegación principal" className="hidden items-center gap-1 md:flex">
                        {NAV_ITEMS.map((item) => {
                            const active = item.match(url);
                            return (
                                <Link
                                    key={item.href}
                                    href={item.href}
                                    aria-current={active ? 'page' : undefined}
                                    className={`relative rounded-lg px-3.5 py-2 text-sm font-medium transition-colors ${
                                        active
                                            ? 'bg-white text-[#1B3B6F] shadow-[0_1px_2px_rgba(17,24,39,0.05),0_0_0_1px_rgba(27,59,111,0.16)]'
                                            : 'text-[#4B5563] hover:bg-white/80 hover:text-[#111827]'
                                    }`}
                                >
                                    {item.label}
                                </Link>
                            );
                        })}
                    </nav>

                    <button
                        type="button"
                        onClick={() => setMobileOpen((prev) => !prev)}
                        aria-expanded={mobileOpen}
                        aria-controls="navegacion-movil"
                        aria-label={mobileOpen ? 'Cerrar menú de navegación' : 'Abrir menú de navegación'}
                        className="pressable inline-flex min-h-10 min-w-10 items-center justify-center rounded-lg border border-[#CDD2DA] bg-white p-2 text-[#111827] hover:bg-[#EFEEEA] md:hidden"
                    >
                        <svg
                            aria-hidden="true"
                            className="h-5 w-5"
                            fill="none"
                            viewBox="0 0 24 24"
                            stroke="currentColor"
                            strokeWidth={1.75}
                        >
                            {mobileOpen ? (
                                <path strokeLinecap="round" strokeLinejoin="round" d="M6 18L18 6M6 6l12 12" />
                            ) : (
                                <path strokeLinecap="round" strokeLinejoin="round" d="M4 6h16M4 12h16M4 18h16" />
                            )}
                        </svg>
                    </button>
                </div>

                {mobileOpen && (
                    <div id="navegacion-movil" className="border-t border-[#E4E4DF] bg-white px-4 py-3 md:hidden">
                        <nav aria-label="Navegación móvil" className="flex flex-col gap-1">
                            {NAV_ITEMS.map((item) => {
                                const active = item.match(url);
                                return (
                                    <Link
                                        key={item.href}
                                        href={item.href}
                                        aria-current={active ? 'page' : undefined}
                                        onClick={() => setMobileOpen(false)}
                                        className={`rounded-lg px-3.5 py-2.5 text-sm font-medium transition-colors ${
                                            active
                                                ? 'bg-[#EEF3FA] text-[#1B3B6F]'
                                                : 'text-[#4B5563] hover:bg-[#F7F7F5] hover:text-[#111827]'
                                        }`}
                                    >
                                        {item.label}
                                    </Link>
                                );
                            })}
                        </nav>
                    </div>
                )}
            </header>

            <main
                id="contenido-principal"
                tabIndex={-1}
                className="mx-auto w-full max-w-5xl flex-1 px-4 py-10 outline-none sm:px-6 sm:py-12 lg:px-8"
            >
                {children}
            </main>

            <footer className="mt-16 border-t border-[#E4E4DF] bg-white">
                <div className="mx-auto max-w-5xl px-4 py-10 sm:px-6 lg:px-8">
                    <div className="flex flex-col justify-between gap-8 md:flex-row md:items-start">
                        <div className="max-w-md">
                            <p className="font-serif text-lg font-medium text-[#111827]">Ley Probada</p>
                            <p className="mt-2 text-sm leading-relaxed text-[#4B5563]">
                                Basado en datos de la{' '}
                                <ExternalLink
                                    href="https://www.boe.es"
                                    className="underline decoration-[#CDD2DA] underline-offset-4 hover:text-[#1B3B6F]"
                                >
                                    Agencia Estatal Boletín Oficial del Estado
                                </ExternalLink>
                                .{snapshotText ? ` ${snapshotText}` : ''}
                            </p>
                            <p className="mt-2 text-sm leading-relaxed text-[#4B5563]">
                                Los textos consolidados tienen carácter meramente informativo. Ley Probada no es una
                                fuente oficial y no está vinculada a la Agencia Estatal BOE: solo la edición oficial del
                                BOE tiene validez jurídica. No constituye asesoramiento legal ni fiscal.
                            </p>
                        </div>

                        <div className="flex flex-wrap gap-10 text-sm">
                            <div>
                                <h2 className="text-xs font-semibold tracking-wider text-[#111827] uppercase">
                                    Secciones
                                </h2>
                                <ul className="mt-3 space-y-2 text-[#4B5563]">
                                    <li>
                                        <Link href="/errores" className="hover:text-[#1B3B6F] hover:underline">
                                            Errores del BOE
                                        </Link>
                                    </li>
                                    <li>
                                        <Link
                                            href="/calculadoras/irpf"
                                            className="hover:text-[#1B3B6F] hover:underline"
                                        >
                                            Calculadora IRPF
                                        </Link>
                                    </li>
                                    <li>
                                        <Link href="/deber-tributario" className="hover:text-[#1B3B6F] hover:underline">
                                            Deber Tributario
                                        </Link>
                                    </li>
                                    <li>
                                        <Link href="/titulo-x" className="hover:text-[#1B3B6F] hover:underline">
                                            Título X CE
                                        </Link>
                                    </li>
                                    <li>
                                        <Link href="/linter" className="hover:text-[#1B3B6F] hover:underline">
                                            BillLint
                                        </Link>
                                    </li>
                                    <li>
                                        <Link href="/metodo" className="hover:text-[#1B3B6F] hover:underline">
                                            Método y fuentes
                                        </Link>
                                    </li>
                                </ul>
                            </div>

                            <div>
                                <h2 className="text-xs font-semibold tracking-wider text-[#111827] uppercase">
                                    Fuentes
                                </h2>
                                <ul className="mt-3 space-y-2 text-[#4B5563]">
                                    <li>
                                        <ExternalLink
                                            href="https://www.boe.es/datosabiertos/"
                                            className="hover:text-[#1B3B6F] hover:underline"
                                        >
                                            BOE Datos Abiertos
                                        </ExternalLink>
                                    </li>
                                    <li>
                                        <ExternalLink
                                            href="https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229"
                                            className="hover:text-[#1B3B6F] hover:underline"
                                        >
                                            Constitución Española
                                        </ExternalLink>
                                    </li>
                                    <li>
                                        <ExternalLink
                                            href="https://www.boe.es/buscar/act.php?id=BOE-A-2006-20764"
                                            className="hover:text-[#1B3B6F] hover:underline"
                                        >
                                            Ley 35/2006 (IRPF)
                                        </ExternalLink>
                                    </li>
                                    <li>
                                        <ExternalLink
                                            href="https://www.senado.es/web/relacionesciudadanos/datosabiertos/index.html"
                                            className="hover:text-[#1B3B6F] hover:underline"
                                        >
                                            Senado Open Data
                                        </ExternalLink>
                                    </li>
                                </ul>
                            </div>
                        </div>
                    </div>
                </div>
            </footer>
        </div>
    );
}
