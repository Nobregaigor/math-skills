#!/usr/bin/env python3
"""Lexical trust audit for Lean 4 source files.

Usage: python3 audit_lean.py FILE.lean [FILE.lean ...]

Prints findings as `file:line: LEVEL code: text` and exits 1 if any finding is
BLOCK, else 0. BLOCK means the file cannot support an unconditional
checked-proof claim as written. REVIEW means a human-meaning question the
compiler cannot answer; each one needs a written justification.

This is a scan of source text. It complements, and does not replace, compiling
the file, `#print axioms`, and reading the statements. A clean scan says
nothing about whether a statement means what was intended.
"""

import re
import sys
from pathlib import Path

BLOCK = [
    ("sorry", r"\b(?:sorry|admit)\b", "proof hole"),
    ("axiom", r"^\s*(?:private\s+|protected\s+)?axiom\b", "declared axiom"),
    (
        "native",
        r"\bnative_decide\b|\bdecide\s*\+native\b|\bbv_decide\b|\bofReduceBool\b",
        "native evaluation: trusts the compiler, not the kernel",
    ),
    ("kernel", r"debug\.skipKernelTC", "kernel check disabled"),
    ("unsafe", r"\bunsafe\b|@\[\s*(?:implemented_by|extern)\b", "unsafe or replaced implementation"),
]
REVIEW = [
    (
        "syntax",
        r"^\s*(?:local\s+|scoped\s+)?(?:notation|infixl?|infixr|prefix|postfix|macro|macro_rules|syntax|elab)\b",
        "custom syntax: confirm it means what the statement reader expects",
    ),
    (
        "option",
        r"^\s*set_option\b(?!\s+(?:maxHeartbeats|maxRecDepth|linter\.|pp\.|autoImplicit\s+false))",
        "set_option: confirm it does not weaken checking",
    ),
    ("autoimplicit", r"set_option\s+autoImplicit\s+true", "autoImplicit: a misspelled name becomes a fresh variable"),
]
STATEMENT = re.compile(r"^\s*(?:private\s+|protected\s+)?(?:theorem|lemma|example)\b")
NATURAL = re.compile(r"ℕ|\bNat\b|\bFin\b")
JUNK = [
    # A nonzero numeric literal denominator is safe; anything else needs a look.
    ("division", r"/(?!\s*\(?\s*0*[1-9])|⁻¹", "x / 0 = 0 and 0⁻¹ = 0: is the denominator nonzero by hypothesis?"),
    ("modulo", r"%(?!\s*\(?\s*0*[1-9])", "x % 0 = x on ℕ: is the modulus nonzero?"),
    (
        "partial-function",
        r"\b(?:Real\.)?(?:sqrt|log|arcsin|arccos)\b|\btoNat\b|\bdiv\b|\bsInf\b|\bsSup\b|\bderiv\b",
        "total function with a junk value outside its natural domain",
    ),
]
SUBTRACTION = (r"(?<![<←→(,-])\s-(?![->])|\w-\w", "natural-number subtraction truncates at 0: is b ≤ a known?")


def strip_comments(text: str) -> str:
    """Blank out comments and string literals, keeping line structure."""
    out, i, depth, n = [], 0, 0, len(text)
    while i < n:
        two = text[i : i + 2]
        if depth:
            if two == "/-":
                depth += 1
                out.append("  ")
                i += 2
            elif two == "-/":
                depth -= 1
                out.append("  ")
                i += 2
            else:
                out.append("\n" if text[i] == "\n" else " ")
                i += 1
        elif two == "/-":
            depth = 1
            out.append("  ")
            i += 2
        elif two == "--":
            while i < n and text[i] != "\n":
                out.append(" ")
                i += 1
        elif text[i] == '"':
            out.append(" ")
            i += 1
            while i < n and text[i] != '"':
                if text[i] == "\\":
                    out.append(" ")
                    i += 1
                    if i >= n:
                        break
                out.append("\n" if text[i] == "\n" else " ")
                i += 1
            out.append(" ")
            i += 1
        else:
            out.append(text[i])
            i += 1
    return "".join(out)


def statements(lines):
    """Yield (first_line_number, statement_text) for each theorem, lemma, or example."""
    i = 0
    while i < len(lines):
        if STATEMENT.match(lines[i]):
            start, parts = i, []
            while i < len(lines):
                head, sep, _ = lines[i].partition(":=")
                parts.append(head)
                if sep or (i > start and re.match(r"^\s*(?:\||where\b)", lines[i])):
                    break
                i += 1
            yield start + 1, " ".join(parts)
        i += 1


def audit(text: str):
    """Return a list of (line, level, code, message)."""
    clean = strip_comments(text)
    lines = clean.splitlines()
    found = []
    for number, line in enumerate(lines, 1):
        for level, table in (("BLOCK", BLOCK), ("REVIEW", REVIEW)):
            for code, pattern, message in table:
                if re.search(pattern, line):
                    found.append((number, level, code, message))
    for number, statement in statements(lines):
        signature = statement.split(":", 1)[1] if ":" in statement else statement
        if re.search(r":\s*True\s*$", statement):
            found.append((number, "BLOCK", "trivial", "conclusion is True"))
        for code, pattern, message in JUNK:
            if re.search(pattern, signature):
                found.append((number, "REVIEW", code, message))
        # Subtraction is only suspicious when a natural-number type is in play.
        if NATURAL.search(statement) and re.search(SUBTRACTION[0], signature):
            found.append((number, "REVIEW", "subtraction", SUBTRACTION[1]))
    return sorted(found)


def main(argv) -> int:
    if len(argv) < 2:
        print(__doc__)
        return 2
    blocked = False
    for name in argv[1:]:
        for number, level, code, message in audit(Path(name).read_text(encoding="utf-8")):
            blocked |= level == "BLOCK"
            print(f"{name}:{number}: {level} {code}: {message}")
    print("BLOCKED" if blocked else "no blocking findings (REVIEW items still need answers)")
    return 1 if blocked else 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
