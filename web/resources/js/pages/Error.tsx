import { Head, Link } from '@inertiajs/react';

interface Props {
    error: {
        status: number;
        message: string;
    };
}

export default function Error({ error }: Props) {
    return (
        <>
            <Head title={`Error ${error.status} · Derecho Español en Lean 4`} />
            <main className="flex min-h-screen flex-col items-center justify-center bg-[#FAF9F6] px-6 text-[#18181B]">
                <div className="card-surface w-full max-w-md p-8">
                    <p className="font-mono text-xs font-semibold tracking-wider text-[#991B1B] uppercase">
                        HTTP {error.status}
                    </p>
                    <h1 className="mt-2 font-serif text-4xl tracking-tight text-[#18181B]">
                        {error.status === 404 ? 'Página no encontrada' : 'Ha ocurrido un error'}
                    </h1>
                    <p className="mt-3 text-sm leading-relaxed text-[#57534E]">{error.message}</p>
                    <div className="mt-6 flex flex-wrap items-center gap-3 border-t border-[#E5E2DC] pt-5">
                        <Link
                            href="/"
                            className="pressable inline-flex min-h-10 items-center rounded-lg bg-[#991B1B] px-4 py-2 text-sm font-semibold text-white hover:bg-[#7F1D1D]"
                        >
                            Ir al inicio
                        </Link>
                        <Link
                            href="/errores"
                            className="pressable inline-flex min-h-10 items-center rounded-lg border border-[#C8C2B8] bg-white px-4 py-2 text-sm font-medium text-[#18181B] hover:bg-[#FAF9F6]"
                        >
                            Ver errores
                        </Link>
                    </div>
                </div>
            </main>
        </>
    );
}
