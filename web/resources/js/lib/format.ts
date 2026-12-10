import type { BoeSnapshot, Fault } from '../types';

// es-ES omits the separator in 4-digit numbers by default; 'always' keeps 4.538 next to 29.678.
const INT_FORMATTER = new Intl.NumberFormat('es-ES', {
    maximumFractionDigits: 0,
    useGrouping: 'always',
});

const CURRENCY_FORMATTER = new Intl.NumberFormat('es-ES', {
    style: 'currency',
    currency: 'EUR',
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
});

const EURO_INT_FORMATTER = new Intl.NumberFormat('es-ES', {
    style: 'currency',
    currency: 'EUR',
    minimumFractionDigits: 0,
    maximumFractionDigits: 0,
});

const DATE_FORMATTER = new Intl.DateTimeFormat('es-ES', {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
    timeZone: 'UTC',
});

const PCT_FORMATTER = new Intl.NumberFormat('es-ES', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
});

export function formatInt(value: number): string {
    return INT_FORMATTER.format(value);
}

/** Formats an ISO date (YYYY-MM-DD) as a Spanish long date, or returns '' when invalid. */
export function formatDate(iso: string | undefined | null): string {
    if (!iso || !/^\d{4}-\d{2}-\d{2}$/.test(iso)) return '';
    const date = new Date(`${iso}T00:00:00Z`);
    return Number.isNaN(date.getTime()) ? '' : DATE_FORMATTER.format(date);
}

/** Sentence with the BOE update dates of the corpus, or '' when the pipeline did not export them. */
export function describeSnapshot(snapshot: BoeSnapshot | null | undefined): string {
    const oldest = formatDate(snapshot?.oldest_boe_update);
    const newest = formatDate(snapshot?.newest_boe_update);
    if (!oldest || !newest) return '';
    if (oldest === newest) return `Textos consolidados según su actualización en el BOE del ${newest}.`;
    return `Textos consolidados según sus actualizaciones en el BOE entre el ${oldest} y el ${newest}.`;
}

export function formatCents(cents: number): string {
    return CURRENCY_FORMATTER.format(cents / 100);
}

export function formatEuros(euros: number): string {
    return EURO_INT_FORMATTER.format(euros);
}

export function formatBps(bps: number): string {
    return `${PCT_FORMATTER.format(bps / 100)} %`;
}

export function boeActUrl(boeId: string, anchor?: string): string {
    const base = `https://www.boe.es/buscar/act.php?id=${encodeURIComponent(boeId)}`;
    return anchor ? `${base}#${encodeURIComponent(anchor)}` : base;
}

export function boeDocUrl(boeId: string): string {
    return `https://www.boe.es/buscar/doc.php?id=${encodeURIComponent(boeId)}`;
}

export function formatProvisionKey(key: string): string {
    if (!key) return 'Precepto';
    if (key === 'an' || key.startsWith('an')) {
        const suffix = key.slice(2);
        return suffix ? `Anexo ${suffix.toUpperCase()}` : 'Anexo';
    }
    if (key === 'dd' || key === 'ddu') return 'D.D. única';
    const artMatch = /^a(\d+)([a-z]+)?$/i.exec(key);
    if (artMatch) {
        const num = artMatch[1];
        const suffix = artMatch[2] ? ` ${artMatch[2]}` : '';
        return `Art. ${num}${suffix}`;
    }
    const dispMatch = /^(da|dt|df|dd)(\d+)?([a-z]+)?$/i.exec(key);
    if (dispMatch) {
        const prefixMap: Record<string, string> = {
            da: 'D.A.',
            dt: 'D.T.',
            df: 'D.F.',
            dd: 'D.D.',
        };
        const prefix = prefixMap[dispMatch[1].toLowerCase()] ?? dispMatch[1].toUpperCase();
        const num = dispMatch[2] ? ` ${dispMatch[2]}.ª` : '';
        const suffix = dispMatch[3] ? ` ${dispMatch[3]}` : '';
        return `${prefix}${num}${suffix}`;
    }
    return key;
}

export const FAMILY_LABELS: Record<string, string> = {
    all: 'Todas',
    reference: 'Remisiones',
    numbering: 'Numeración',
    wording: 'Redacción',
    logic: 'Lógica',
    outdated: 'Desactualización',
};

export const FAMILY_COLORS: Record<string, { bar: string; badge: string; dot: string }> = {
    reference: {
        bar: 'bg-[#A61C1C]',
        badge: 'border-[#F5C2C2] bg-[#FCEAEA] text-[#A61C1C]',
        dot: 'bg-[#A61C1C]',
    },
    numbering: {
        bar: 'bg-[#B45309]',
        badge: 'border-[#F5D3A8] bg-[#FEF4E6] text-[#9A3412]',
        dot: 'bg-[#B45309]',
    },
    wording: {
        bar: 'bg-[#1B3B6F]',
        badge: 'border-[#C7D7EE] bg-[#EEF3FA] text-[#1B3B6F]',
        dot: 'bg-[#1B3B6F]',
    },
    logic: {
        bar: 'bg-[#0F5C6E]',
        badge: 'border-[#B8DCE4] bg-[#EDF7F9] text-[#0F5C6E]',
        dot: 'bg-[#0F5C6E]',
    },
    outdated: {
        bar: 'bg-[#92621A]',
        badge: 'border-[#F2D492] bg-[#FEF6E4] text-[#854D0E]',
        dot: 'bg-[#92621A]',
    },
};

export const KIND_LABELS: Record<string, string> = {
    danglingRef: 'Remisión inexistente',
    refToInactive: 'Remisión a precepto derogado',
    duplicateDesignation: 'Numeración duplicada',
    designationGap: 'Salto de numeración',
    extraWord: 'Palabra duplicada',
    missingWord: 'Palabra omitida',
    punctuation: 'Puntuación desequilibrada',
    heldUnconstitutional: 'Inconstitucional (TC)',
    staleName: 'Denominación obsoleta',
    expired: 'Plazo vencido',
    conflictingDefinition: 'Definición divergente',
    contradiction: 'Contradicción interna',
    wrongReference: 'Remisión errónea',
};

export const CATEGORY_LABELS: Record<string, string> = {
    all: 'Todas',
    constitucion: 'Constitución',
    codigos: 'Códigos y leyes',
    fiscal: 'Fiscal',
    derogado: 'Derogadas',
};

export function labelForFamily(family: string): string {
    return FAMILY_LABELS[family] ?? family;
}

export function labelForKind(kind: string): string {
    return KIND_LABELS[kind] ?? kind;
}

export function labelForCategory(category: string): string {
    return CATEGORY_LABELS[category] ?? category;
}

export const PROVED_LABEL = 'Probado en Lean';
export const RECORDED_LABEL = 'Registrado';

export function proofLabel(fault: Fault): string {
    return fault.proved ? PROVED_LABEL : RECORDED_LABEL;
}

const INACTIVE_STATUS: Record<string, string> = {
    repealed: 'derogado',
    suppressed: 'suprimido',
    annulledTC: 'anulado por el Tribunal Constitucional',
};

function evidenceText(fault: Fault, key: string): string {
    const value = fault.evidence?.[key];
    return typeof value === 'string' ? value : '';
}

// Pipeline notes are English; the quoted fragments inside them are Spanish BOE text.
function quotedInNote(fault: Fault, after: string): string {
    const match = new RegExp(`${after} '([^']+)'?`).exec(fault.note);
    return match ? match[1] : '';
}

function citedProvision(code: string, key: string, path = ''): string {
    const label = `${code} ${formatProvisionKey(key)}`.trim();
    return path ? `${label}, apdo. ${path}` : label;
}

/** One Spanish sentence describing the fault, built from its structured fields. */
export function faultSummary(fault: Fault): string {
    switch (fault.kind) {
        case 'danglingRef': {
            const code = evidenceText(fault, 'target_code');
            const num = evidenceText(fault, 'num');
            const missing = quotedInNote(fault, 'apartado');
            if (code && num) return `Remite a ${citedProvision(code, num)}, que no existe.`;
            if (missing) return `Remite al apartado «${missing}» de otro precepto, que no existe.`;
            return 'Remite a un precepto que no existe.';
        }
        case 'refToInactive': {
            const target = citedProvision(
                evidenceText(fault, 'sec_code'),
                evidenceText(fault, 'sec_key'),
                evidenceText(fault, 'path'),
            );
            const status = INACTIVE_STATUS[/status: (\w+)/.exec(fault.note)?.[1] ?? ''] ?? 'sin vigencia';
            return `Remite a ${target}, precepto ${status}.`;
        }
        case 'duplicateDesignation': {
            const path = evidenceText(fault, 'path');
            return path
                ? `Dos subdivisiones llevan la misma designación «${path}».`
                : 'Dos subdivisiones llevan la misma designación.';
        }
        case 'extraWord':
            return 'Palabra repetida en el encabezado oficial.';
        case 'punctuation':
            return 'Paréntesis abierto que no se cierra.';
        case 'heldUnconstitutional':
            return 'El Tribunal Constitucional declaró inconstitucional o nula parte de este precepto, que sigue en el texto consolidado.';
        case 'staleName': {
            const term = quotedInNote(fault, 'defunct');
            return term ? `Usa una denominación obsoleta: «${term}».` : 'Usa una denominación obsoleta.';
        }
        case 'expired': {
            const deadline = quotedInNote(fault, 'deadline');
            return deadline
                ? `Impone una obligación vigente con un plazo ya vencido: «${deadline}».`
                : 'Impone una obligación vigente con un plazo ya vencido.';
        }
        case 'conflictingDefinition': {
            const term = evidenceText(fault, 'term');
            const other = citedProvision(evidenceText(fault, 'other_code'), evidenceText(fault, 'other_key'));
            return term
                ? `Define «${term}» de forma distinta que ${other}.`
                : `Define un término de forma distinta que ${other}.`;
        }
        default:
            return labelForKind(fault.kind);
    }
}

/** Where a recorded (unproved) fault comes from, by evidence type. */
export function recordedSource(fault: Fault): string {
    switch (evidenceText(fault, 'type')) {
        case 'annulledByTC':
            return 'Sentencia del Tribunal Constitucional citada en el análisis del BOE.';
        case 'overlap':
            return 'Comparación automática de definiciones legales, revisada a mano.';
        case 'reading':
            return 'Lectura del texto con reglas reproducibles, revisada a mano.';
        default:
            return 'Registro del análisis, sin prueba en Lean.';
    }
}
