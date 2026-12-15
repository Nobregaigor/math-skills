#!/usr/bin/env python3
"""Check the twelve chapters and compile their ordered Lean fences with Std."""

import argparse
import hashlib
import json
import re
import shutil
import subprocess
import tempfile
from pathlib import Path


def extract(text):
    blocks = []
    language = None
    body = []
    for line in text.splitlines():
        if line.startswith("```"):
            if language is None:
                language = line[3:].strip()
                body = []
            else:
                if line.strip() != "```":
                    raise ValueError("nested or malformed code fence")
                if language == "lean":
                    blocks.append("\n".join(body))
                language = None
        elif language is not None:
            body.append(line)
    if language is not None:
        raise ValueError("unclosed code fence")
    return blocks


def self_test():
    assert extract("```lean\n#check Nat\n```\n```text\nskip\n```\n") == ["#check Nat"]
    assert extract("plain prose") == []
    try:
        extract("```lean\n#check Nat\n")
    except ValueError:
        pass
    else:
        raise AssertionError("unclosed fence accepted")
    print("PASS checker self-test")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lean", default=shutil.which("lean"))
    parser.add_argument("--report", type=Path)
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        self_test()
        return
    if not args.lean:
        parser.error("Lean not found; pass --lean /absolute/path/to/lean")
    lean = str(Path(args.lean).resolve())
    version = subprocess.run([lean, "--version"], capture_output=True, text=True, check=True)
    if "version 4.35.0," not in version.stdout:
        parser.error("this guide requires Lean 4.35.0")
    root = Path(__file__).resolve().parent
    chapters = sorted(root.glob("[0-9][0-9]-*.md"))
    if [p.name[:2] for p in chapters] != [f"{i:02}" for i in range(1, 13)]:
        raise ValueError("expected chapters 01 through 12 exactly once")
    records = []
    with tempfile.TemporaryDirectory(prefix="lean-guide-") as directory:
        for chapter in chapters:
            text = chapter.read_text()
            lines = len(text.splitlines())
            if not 500 <= lines <= 800:
                raise ValueError(f"{chapter.name}: {lines} lines; expected 500–800")
            blocks = extract(text)
            if not blocks:
                raise ValueError(f"{chapter.name}: no Lean examples")
            code = "\n\n".join(blocks)
            if re.search(r"\b(?:sorry|admit|axiom)\b", code):
                raise ValueError(f"{chapter.name}: unfinished proof or added axiom")
            namespace = "Chapter" + chapter.name[:2]
            source = f"import Std\nnamespace {namespace}\n\n{code}\n\nend {namespace}\n"
            target = Path(directory) / f"{namespace}.lean"
            target.write_text(source)
            result = subprocess.run([lean, str(target)], capture_output=True, text=True, timeout=120)
            if result.returncode:
                raise RuntimeError(f"{chapter.name}:\n{result.stdout}{result.stderr}")
            if "warning:" in result.stdout or "warning:" in result.stderr:
                raise RuntimeError(f"{chapter.name}: unexpected warning:\n{result.stdout}{result.stderr}")
            records.append(
                {
                    "chapter": chapter.name,
                    "lines": lines,
                    "lean_blocks": len(blocks),
                    "markdown_sha256": hashlib.sha256(text.encode()).hexdigest(),
                    "lean_source_sha256": hashlib.sha256(source.encode()).hexdigest(),
                    "status": "passed",
                }
            )
            print(f"PASS {chapter.name}: {lines} lines, {len(blocks)} Lean blocks", flush=True)
    report = {
        "lean_version": version.stdout.strip(),
        "lean_sha256": hashlib.sha256(Path(lean).read_bytes()).hexdigest(),
        "contract": "ordered Lean fences per chapter, import Std, namespace ChapterNN",
        "chapters": records,
    }
    if args.report:
        args.report.write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS {len(records)} chapters, {sum(r['lean_blocks'] for r in records)} Lean blocks")


if __name__ == "__main__":
    main()
