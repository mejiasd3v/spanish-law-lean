import { Link, usePage } from '@inertiajs/react';
import { type ReactNode, useEffect, useState } from 'react';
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
    const { url } = usePage();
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
        <div className="flex min-h-screen flex-col bg-[#FAF9F6] text-[#18181B]">
            <a
                href="#contenido-principal"
                className="sr-only focus:not-sr-only focus:fixed focus:top-3 focus:left-3 focus:z-50 focus:rounded-lg focus:bg-[#991B1B] focus:px-4 focus:py-2.5 focus:text-sm focus:font-semibold focus:text-white focus:shadow-md"
            >
                Saltar al contenido principal
            </a>

            <header className="sticky top-0 z-40 border-b border-[#E5E2DC] bg-[#FAF9F6]/95 backdrop-blur-sm">
                <div className="mx-auto flex h-16 max-w-5xl items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
                    <Link
                        href="/"
                        className="group flex items-center gap-2.5 rounded-lg py-1 pr-2 transition-colors hover:text-[#991B1B]"
                    >
                        <span
                            aria-hidden="true"
                            className="flex h-8 w-8 items-center justify-center rounded-md bg-[#991B1B] font-serif text-lg leading-none text-white transition-colors group-hover:bg-[#7F1D1D]"
                        >
                            §
                        </span>
                        <span className="font-serif text-xl tracking-tight text-[#18181B]">
                            Derecho Español <span className="text-[#991B1B]">· Lean 4</span>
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
                                            ? 'bg-white text-[#991B1B] shadow-[0_1px_2px_rgba(24,24,27,0.05),0_0_0_1px_rgba(24,24,27,0.08)]'
                                            : 'text-[#57534E] hover:bg-white/75 hover:text-[#18181B]'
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
                        className="pressable inline-flex min-h-10 min-w-10 items-center justify-center rounded-lg border border-[#D6D0C4] bg-white p-2 text-[#18181B] hover:bg-[#F4F1EA] md:hidden"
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
                    <div id="navegacion-movil" className="border-t border-[#E5E2DC] bg-white px-4 py-3 md:hidden">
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
                                                ? 'bg-[#FEF2F2] text-[#991B1B]'
                                                : 'text-[#57534E] hover:bg-[#FAF9F6] hover:text-[#18181B]'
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

            <footer className="mt-16 border-t border-[#E5E2DC] bg-white">
                <div className="mx-auto max-w-5xl px-4 py-10 sm:px-6 lg:px-8">
                    <div className="flex flex-col justify-between gap-8 md:flex-row md:items-start">
                        <div className="max-w-md">
                            <p className="font-serif text-lg text-[#18181B]">Derecho Español · Lean 4</p>
                            <p className="mt-2 text-sm leading-relaxed text-[#57534E]">
                                Uso informativo a partir de textos consolidados del BOE y datos abiertos del Senado. No
                                constituye asesoramiento legal ni fiscal.
                            </p>
                        </div>

                        <div className="flex flex-wrap gap-10 text-sm">
                            <div>
                                <h2 className="text-xs font-semibold tracking-wider text-[#18181B] uppercase">
                                    Secciones
                                </h2>
                                <ul className="mt-3 space-y-2 text-[#57534E]">
                                    <li>
                                        <Link href="/errores" className="hover:text-[#991B1B] hover:underline">
                                            Errores del BOE
                                        </Link>
                                    </li>
                                    <li>
                                        <Link
                                            href="/calculadoras/irpf"
                                            className="hover:text-[#991B1B] hover:underline"
                                        >
                                            Calculadora IRPF
                                        </Link>
                                    </li>
                                    <li>
                                        <Link href="/deber-tributario" className="hover:text-[#991B1B] hover:underline">
                                            Deber Tributario
                                        </Link>
                                    </li>
                                    <li>
                                        <Link href="/titulo-x" className="hover:text-[#991B1B] hover:underline">
                                            Título X CE
                                        </Link>
                                    </li>
                                    <li>
                                        <Link href="/linter" className="hover:text-[#991B1B] hover:underline">
                                            BillLint
                                        </Link>
                                    </li>
                                </ul>
                            </div>

                            <div>
                                <h2 className="text-xs font-semibold tracking-wider text-[#18181B] uppercase">
                                    Fuentes
                                </h2>
                                <ul className="mt-3 space-y-2 text-[#57534E]">
                                    <li>
                                        <ExternalLink
                                            href="https://www.boe.es/datosabiertos/"
                                            className="hover:text-[#991B1B] hover:underline"
                                        >
                                            BOE Datos Abiertos
                                        </ExternalLink>
                                    </li>
                                    <li>
                                        <ExternalLink
                                            href="https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229"
                                            className="hover:text-[#991B1B] hover:underline"
                                        >
                                            Constitución Española
                                        </ExternalLink>
                                    </li>
                                    <li>
                                        <ExternalLink
                                            href="https://www.boe.es/buscar/act.php?id=BOE-A-2006-20764"
                                            className="hover:text-[#991B1B] hover:underline"
                                        >
                                            Ley 35/2006 (IRPF)
                                        </ExternalLink>
                                    </li>
                                    <li>
                                        <ExternalLink
                                            href="https://www.senado.es/web/relacionesciudadanos/datosabiertos/index.html"
                                            className="hover:text-[#991B1B] hover:underline"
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
