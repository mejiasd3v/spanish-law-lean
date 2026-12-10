import { Link } from '@inertiajs/react';

interface Props {
    error: {
        status: number;
        message: string;
    };
}

const MESSAGES: Record<number, string> = {
    404: 'La dirección no corresponde a ninguna página ni a ningún error registrado.',
    405: 'Esta dirección no admite ese tipo de petición.',
    419: 'La sesión ha caducado. Recarga la página e inténtalo de nuevo.',
    429: 'Demasiadas peticiones seguidas. Espera un momento e inténtalo de nuevo.',
    503: 'El servicio no está disponible ahora mismo. Inténtalo de nuevo en unos minutos.',
};

export default function Error({ error }: Props) {
    return (
        <>
            <main className="flex min-h-screen flex-col items-center justify-center bg-[#F7F7F5] px-6 text-[#111827]">
                <div className="card-surface w-full max-w-md p-8">
                    <p className="font-mono text-xs font-semibold tracking-wider text-[#A61C1C] uppercase">
                        HTTP {error.status}
                    </p>
                    <h1 className="mt-2 font-serif text-4xl font-medium tracking-tight text-[#111827]">
                        {error.status === 404 ? 'Página no encontrada' : 'Ha ocurrido un error'}
                    </h1>
                    <p className="mt-3 text-sm leading-relaxed text-[#4B5563]">
                        {MESSAGES[error.status] ??
                            (error.status >= 500
                                ? 'Error interno del servidor. Inténtalo de nuevo más tarde.'
                                : 'No se puede atender esta petición.')}
                    </p>
                    <div className="mt-6 flex flex-wrap items-center gap-3 border-t border-[#E4E4DF] pt-5">
                        <Link
                            href="/"
                            className="pressable inline-flex min-h-10 items-center rounded-lg bg-[#1B3B6F] px-4 py-2 text-sm font-semibold text-white hover:bg-[#142C54]"
                        >
                            Ir al inicio
                        </Link>
                        <Link
                            href="/errores"
                            className="pressable inline-flex min-h-10 items-center rounded-lg border border-[#CDD2DA] bg-white px-4 py-2 text-sm font-medium text-[#111827] hover:bg-[#F7F7F5]"
                        >
                            Ver errores
                        </Link>
                    </div>
                </div>
            </main>
        </>
    );
}
