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
            <div className="flex min-h-screen flex-col items-center justify-center bg-[#FAF9F6] px-6 text-[#18181B]">
                <div className="w-full max-w-md rounded-lg border border-[#E5E2DC] bg-white p-8 shadow-xs">
                    <p className="font-mono text-xs font-medium tracking-widest text-[#991B1B] uppercase">
                        Incidencia de ruta · HTTP {error.status}
                    </p>
                    <h1 className="mt-2 font-serif text-4xl tracking-tight text-[#18181B]">
                        {error.status === 404 ? 'Página no encontrada' : 'Se ha producido un error'}
                    </h1>
                    <p className="mt-3 text-sm leading-relaxed text-[#52525B]">{error.message}</p>
                    <div className="mt-6 flex items-center gap-3 border-t border-[#E5E2DC] pt-5">
                        <Link
                            href="/"
                            className="inline-flex items-center rounded-md bg-[#18181B] px-4 py-2 text-sm font-medium text-white transition hover:bg-[#27272A]"
                        >
                            Volver al inicio
                        </Link>
                        <Link
                            href="/errores"
                            className="inline-flex items-center rounded-md border border-[#E5E2DC] bg-white px-4 py-2 text-sm font-medium text-[#18181B] transition hover:bg-[#FAF9F6]"
                        >
                            Explorar errores
                        </Link>
                    </div>
                </div>
            </div>
        </>
    );
}
