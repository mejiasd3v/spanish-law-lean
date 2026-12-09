const INT_FORMATTER = new Intl.NumberFormat('es-ES', {
    maximumFractionDigits: 0,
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

const PCT_FORMATTER = new Intl.NumberFormat('es-ES', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
});

export function formatInt(value: number): string {
    return INT_FORMATTER.format(value);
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
    logic: 'Coherencia lógica',
    outdated: 'Desactualización',
};

export const FAMILY_COLORS: Record<string, { bar: string; badge: string; dot: string }> = {
    reference: {
        bar: 'bg-[#991B1B]',
        badge: 'border-[#FECACA] bg-[#FEF2F2] text-[#991B1B]',
        dot: 'bg-[#991B1B]',
    },
    numbering: {
        bar: 'bg-[#C2410C]',
        badge: 'border-[#FED7AA] bg-[#FFF7ED] text-[#9A3412]',
        dot: 'bg-[#C2410C]',
    },
    wording: {
        bar: 'bg-[#1E3A5F]',
        badge: 'border-[#BFDBFE] bg-[#EFF6FF] text-[#1E3A5F]',
        dot: 'bg-[#1E3A5F]',
    },
    logic: {
        bar: 'bg-[#6D28D9]',
        badge: 'border-[#DDD6FE] bg-[#F5F3FF] text-[#5B21B6]',
        dot: 'bg-[#6D28D9]',
    },
    outdated: {
        bar: 'bg-[#B45309]',
        badge: 'border-[#FDE68A] bg-[#FFFBEB] text-[#92400E]',
        dot: 'bg-[#B45309]',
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
    staleName: 'Órgano o término extinto',
    expired: 'Plazo vencido vigente',
    conflictingDefinition: 'Definición divergente',
    contradiction: 'Contradicción interna',
    wrongReference: 'Remisión errónea',
};

export const CATEGORY_LABELS: Record<string, string> = {
    all: 'Todas las normas',
    constitucion: 'Constitución',
    codigos: 'Códigos y leyes troncales',
    fiscal: 'Sistema tributario',
    derogado: 'Derogadas (referencia)',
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
