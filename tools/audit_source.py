#!/usr/bin/env python3
"""Source scan for constructs that the trust-base policy forbids in project Lean files.

Comments (`--`, nested `/- ... -/`, docstrings) and string literals are removed first, so prose
that mentions `sorry` or `axiom` does not trigger and code cannot hide a construct in a
line that only *looks* like a comment. Exit code 1 if any forbidden token is found.

The semantic check is `tools/audit_axioms.lean` (axiom closure of every declaration); this scan
adds policy checks that the axiom closure cannot see (for example `set_option debug.skipKernelTC`,
which would let an unchecked declaration into the `.olean`).
"""
import re
import sys
from pathlib import Path

# (regex on code with comments/strings removed, description)
FORBIDDEN = [
    (r"\bsorry\b|\bsorryAx\b|\badmit\b", "sorry / sorryAx / admit"),
    (r"\bnative_decide\b|\+native\b|\bnative\s*:=\s*true", "native_decide / decide +native"),
    (r"\bofReduceBool\b|\bofReduceNat\b|\breduceBool\b|\btrustCompiler\b", "Lean.ofReduceBool / Lean.trustCompiler"),
    (r"(^|[\s\]])axiom\s", "axiom declaration"),
    (r"\bimplemented_by\b|@\[\s*extern\b|\bextern\b", "implemented_by / extern"),
    (r"\bunsafe\b", "unsafe"),
    (r"\bpartial\s+def\b|\bopaque\b", "partial def / opaque"),
    (r"\bskipKernelTC\b|\baddDeclWithoutChecking\b|\bdebug\.", "kernel-check bypass option"),
    (r"\bset_option\b[^\n]*\b(maxRecDepth|maxHeartbeats)\b\s+0\b", "unbounded set_option"),
]

ROOTS = ["EsLaw", "BillLint", "TitleX", "TaxCalc", "TaxMandate"]


def strip(src: str) -> str:
    """Replace comments and string/char literals with spaces, keeping line structure."""
    out, i, n, depth = [], 0, len(src), 0
    while i < n:
        c = src[i]
        if depth:
            if src.startswith("/-", i):
                depth += 1; out.append("  "); i += 2
            elif src.startswith("-/", i):
                depth -= 1; out.append("  "); i += 2
            else:
                out.append("\n" if c == "\n" else " "); i += 1
        elif src.startswith("/-", i):
            depth = 1; out.append("  "); i += 2
        elif src.startswith("--", i):
            j = src.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif c == '"':
            j = i + 1
            while j < n and src[j] != '"':
                j += 2 if src[j] == "\\" else 1
            seg = src[i:j + 1]
            out.append("".join("\n" if ch == "\n" else " " for ch in seg)); i = j + 1
        elif c == "'" and i + 2 < n and (src[i + 2] == "'" or (src[i + 1] == "\\" and src.find("'", i + 2) - i <= 8)):
            j = src.find("'", i + 2 if src[i + 1] != "\\" else i + 3)
            out.append(" " * (j - i + 1)); i = j + 1
        else:
            out.append(c); i += 1
    return "".join(out)


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    files = [root / f"{r}.lean" for r in ROOTS]
    for r in ROOTS:
        files += sorted((root / r).rglob("*.lean"))
    bad = 0
    for f in files:
        code = strip(f.read_text(encoding="utf-8"))
        for pat, what in FORBIDDEN:
            for m in re.finditer(pat, code, flags=re.M):
                line = code.count("\n", 0, m.start()) + 1
                print(f"FAIL: {what}: {f.relative_to(root)}:{line}")
                bad += 1
    if bad:
        return 1
    print(f"OK: source scan clean ({len(files)} Lean files, comments and strings excluded)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
