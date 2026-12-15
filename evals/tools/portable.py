"""Strip workstation-specific path prefixes from evaluation artifacts before they are kept."""

import json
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
    # A path may follow a JSON escape such as \n, whose letter would otherwise block the match.
    return [(re.compile(r"(?:(?<![\w.-])|(?<=\\[ntr]))" + re.escape(p) + r"(?![\w.-])"), r)
            for p, r in sorted(pairs.items(), key=lambda item: -len(item[0]))]


PREFIXES = _prefixes()


# Some tools name directories after a path with every separator and dot turned into "-",
# e.g. /Users/name/.cache/x -> -Users-name--cache-x. Drop the whole component.
SLUGGED = re.compile(r"-(?:Users|home)-[A-Za-z0-9_]+[\w.-]*")


def portable(text: str) -> str:
    for pattern, replacement in PREFIXES:
        text = pattern.sub(replacement, text)
    return SLUGGED.sub("$SLUG", text)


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
    escaped = portable(json.dumps(f"ok\n{home}/.elan/x"))
    assert home not in escaped and "\\n~/.elan/x" in escaped, escaped
    assert portable("/x/-Users-someone--cache-dir/y") == "/x/$SLUG/y"
    print("ok")
