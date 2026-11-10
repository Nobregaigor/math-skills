"""Strip workstation-specific path prefixes from evaluation artifacts before they are kept."""

import os
from pathlib import Path
import re
import tempfile

ROOT = Path(__file__).resolve().parents[2]


def _prefixes():
    pairs = {str(ROOT): "$REPO", os.path.realpath(ROOT): "$REPO", str(Path.home()): "~"}
    for tmp in (tempfile.gettempdir(), "/private/tmp", "/tmp"):
        pairs.setdefault(tmp, "$TMPDIR")
        pairs.setdefault(os.path.realpath(tmp), "$TMPDIR")
    # Longest first so the repository wins over the home directory that contains it.
    return [(re.compile(r"(?<![\w.-])" + re.escape(p) + r"(?![\w.-])"), r)
            for p, r in sorted(pairs.items(), key=lambda item: -len(item[0]))]


PREFIXES = _prefixes()


def portable(text: str) -> str:
    for pattern, replacement in PREFIXES:
        text = pattern.sub(replacement, text)
    return text


def portable_file(path: Path) -> None:
    try:
        text = path.read_text(encoding="utf-8")
    except (UnicodeDecodeError, FileNotFoundError):
        return
    cleaned = portable(text)
    if cleaned != text:
        path.write_text(cleaned, encoding="utf-8")


if __name__ == "__main__":
    home = str(Path.home())
    sample = f"{ROOT}/skills {home}/.elan/bin/lean {tempfile.gettempdir()}/x /tmp/y {ROOT}/evals/tmp/z /tmpfile"
    out = portable(sample)
    assert out.startswith("$REPO/skills ~/.elan/bin/lean $TMPDIR/x $TMPDIR/y $REPO/evals/tmp/z /tmpfile"), out
    assert home not in out
    print("ok")
