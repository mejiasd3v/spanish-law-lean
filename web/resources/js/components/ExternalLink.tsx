import type { AnchorHTMLAttributes, ReactNode } from 'react';

interface ExternalLinkProps extends Omit<AnchorHTMLAttributes<HTMLAnchorElement>, 'target' | 'rel'> {
    href: string;
    children: ReactNode;
    hideArrow?: boolean;
}

export default function ExternalLink({ href, children, hideArrow = false, className, ...props }: ExternalLinkProps) {
    return (
        // `relative` keeps the absolutely positioned sr-only hint inside scroll containers.
        <a
            href={href}
            target="_blank"
            rel="noopener noreferrer"
            className={className ? `relative ${className}` : 'relative'}
            {...props}
        >
            {children}
            {!hideArrow && (
                <span aria-hidden="true" className="ml-0.5 inline-block">
                    ↗
                </span>
            )}
            <span className="sr-only"> (abre en una pestaña nueva)</span>
        </a>
    );
}
