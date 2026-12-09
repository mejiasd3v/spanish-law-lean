import { Link, usePage } from '@inertiajs/react';
import { type ReactNode, useState } from 'react';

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
    { href: '/titulo-x', label: 'Título X CE', match: (url) => url.startsWith('/titulo-x') },
    { href: '/linter', label: 'BillLint', match: (url) => url.startsWith('/linter') },
];

export default function Layout({ children }: LayoutProps) {
    const { url } = usePage();
    const [mobileOpen, setMobileOpen] = useState(false);

    return (
        <div className="flex min-h-screen flex-col bg-[#FAF9F6] text-[#18181B]">
            <header className="sticky top-0 z-40 border-b border-[#E5E2DC] bg-[#FAF9F6]/95 backdrop-blur-sm">
                <div className="mx-auto flex h-16 max-w-6xl items-center justify-between px-4 sm:px-6 lg:px-8">
                    <Link href="/" className="group flex items-center gap-3">
                        <span className="flex h-9 w-9 items-center justify-center rounded-md border border-[#991B1B]/25 bg-[#991B1B] font-serif text-xl leading-none text-white shadow-2xs transition group-hover:bg-[#7F1D1D]">
                            §
                        </span>
                        <div className="flex flex-col">
                            <span className="font-serif text-lg leading-tight tracking-tight text-[#18181B]">
                                Derecho Español en Lean 4
                            </span>
                            <span className="font-mono text-[10px] tracking-wider text-[#52525B] uppercase">
                                Verificación formal · BOE Open Data
                            </span>
                        </div>
                    </Link>

                    <nav aria-label="Navegación principal" className="hidden items-center gap-1 md:flex">
                        {NAV_ITEMS.map((item) => {
                            const active = item.match(url);
                            return (
                                <Link
                                    key={item.href}
                                    href={item.href}
                                    className={`relative rounded-md px-3 py-2 text-sm font-medium transition ${
                                        active
                                            ? 'bg-white text-[#991B1B] ring-1 ring-[#E5E2DC]'
                                            : 'text-[#52525B] hover:bg-white/70 hover:text-[#18181B]'
                                    }`}
                                >
                                    {item.label}
                                    {active && (
                                        <span className="absolute right-3 -bottom-[13px] left-3 h-0.5 rounded-full bg-[#991B1B]" />
                                    )}
                                </Link>
                            );
                        })}
                    </nav>

                    <div className="hidden items-center gap-2 lg:flex">
                        <span className="inline-flex items-center gap-1.5 rounded-full border border-[#BBF7D0] bg-[#F0FDF4] px-2.5 py-1 font-mono text-[11px] font-medium text-[#15803D]">
                            <span className="h-1.5 w-1.5 rounded-full bg-[#15803D]" />0 sorry · Lean 4
                        </span>
                    </div>

                    <button
                        type="button"
                        onClick={() => setMobileOpen((prev) => !prev)}
                        aria-expanded={mobileOpen}
                        aria-label="Abrir menú de navegación"
                        className="inline-flex items-center justify-center rounded-md border border-[#E5E2DC] bg-white p-2 text-[#18181B] transition hover:bg-[#F4F1EA] md:hidden"
                    >
                        <svg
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
                    <div className="border-t border-[#E5E2DC] bg-white px-4 py-3 md:hidden">
                        <nav className="flex flex-col gap-1">
                            {NAV_ITEMS.map((item) => {
                                const active = item.match(url);
                                return (
                                    <Link
                                        key={item.href}
                                        href={item.href}
                                        onClick={() => setMobileOpen(false)}
                                        className={`rounded-md px-3 py-2 text-sm font-medium ${
                                            active
                                                ? 'bg-[#FEF2F2] text-[#991B1B]'
                                                : 'text-[#52525B] hover:bg-[#FAF9F6] hover:text-[#18181B]'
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

            <main className="mx-auto w-full max-w-6xl flex-1 px-4 py-8 sm:px-6 sm:py-10 lg:px-8">{children}</main>

            <footer className="mt-16 border-t border-[#E5E2DC] bg-white">
                <div className="mx-auto max-w-6xl px-4 py-10 sm:px-6 lg:px-8">
                    <div className="grid gap-8 md:grid-cols-12">
                        <div className="md:col-span-7">
                            <div className="flex items-center gap-2.5">
                                <span className="flex h-7 w-7 items-center justify-center rounded bg-[#991B1B] font-serif text-base text-white">
                                    §
                                </span>
                                <span className="font-serif text-lg text-[#18181B]">Derecho Español en Lean 4</span>
                            </div>
                            <p className="mt-3 max-w-2xl text-xs leading-relaxed text-[#52525B]">
                                Textos consolidados procedentes de la Agencia Estatal Boletín Oficial del Estado (BOE) —
                                carácter meramente informativo; calculadoras orientativas, no constituyen asesoramiento
                                fiscal ni jurídico vinculante.
                            </p>
                            <p className="mt-2 font-mono text-[11px] text-[#71717A]">
                                Datos abiertos: API Legislación Consolidada BOE · Cortes Generales / Senado Open Data ·
                                Pruebas verificadas con Lean 4 (<code className="text-[#15803D]">decide +kernel</code>).
                            </p>
                        </div>

                        <div className="grid grid-cols-2 gap-6 text-xs md:col-span-5">
                            <div>
                                <h3 className="font-mono text-[11px] font-semibold tracking-wider text-[#18181B] uppercase">
                                    Instrumentos
                                </h3>
                                <ul className="mt-3 space-y-2 text-[#52525B]">
                                    <li>
                                        <Link href="/errores" className="hover:text-[#991B1B]">
                                            Catálogo de fallos (243)
                                        </Link>
                                    </li>
                                    <li>
                                        <Link href="/calculadoras/irpf" className="hover:text-[#991B1B]">
                                            Calculadora IRPF · Ley 35/2006
                                        </Link>
                                    </li>
                                    <li>
                                        <Link href="/titulo-x" className="hover:text-[#991B1B]">
                                            Título X CE · Art. 166–169
                                        </Link>
                                    </li>
                                    <li>
                                        <Link href="/linter" className="hover:text-[#991B1B]">
                                            BillLint · Proyectos de Ley
                                        </Link>
                                    </li>
                                </ul>
                            </div>

                            <div>
                                <h3 className="font-mono text-[11px] font-semibold tracking-wider text-[#18181B] uppercase">
                                    Fuentes oficiales
                                </h3>
                                <ul className="mt-3 space-y-2 text-[#52525B]">
                                    <li>
                                        <a
                                            href="https://www.boe.es/datosabiertos/"
                                            target="_blank"
                                            rel="noreferrer"
                                            className="hover:text-[#991B1B]"
                                        >
                                            BOE Datos Abiertos ↗
                                        </a>
                                    </li>
                                    <li>
                                        <a
                                            href="https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229"
                                            target="_blank"
                                            rel="noreferrer"
                                            className="hover:text-[#991B1B]"
                                        >
                                            Constitución Española ↗
                                        </a>
                                    </li>
                                    <li>
                                        <a
                                            href="https://www.boe.es/buscar/act.php?id=BOE-A-2006-20764"
                                            target="_blank"
                                            rel="noreferrer"
                                            className="hover:text-[#991B1B]"
                                        >
                                            Ley 35/2006 (IRPF) ↗
                                        </a>
                                    </li>
                                    <li>
                                        <a
                                            href="https://www.senado.es/web/relacionesciudadanos/datosabiertos/index.html"
                                            target="_blank"
                                            rel="noreferrer"
                                            className="hover:text-[#991B1B]"
                                        >
                                            Senado Open Data ↗
                                        </a>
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
