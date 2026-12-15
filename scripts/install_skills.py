#!/usr/bin/env python3
"""Copy the complete sibling skill bundle into an explicit harness directory.

No downloads, harness configuration edits, symlinks, or overwrites. Existing
byte-identical skill directories are left in place. Ordinary copy failures
roll back only directories created by this invocation. This is not a transaction
against process termination, source changes, or concurrent destination writers.
"""

from __future__ import annotations

import argparse
import shutil
from pathlib import Path

from validate_skills import validate


def _same_directory(source: Path, destination: Path) -> bool:
    if destination.is_symlink() or not destination.is_dir():
        return False
    source_paths = {path.relative_to(source): path for path in source.rglob("*")}
    destination_paths = {path.relative_to(destination): path for path in destination.rglob("*")}
    if source_paths.keys() != destination_paths.keys():
        return False
    for relative, original in source_paths.items():
        existing = destination_paths[relative]
        if existing.is_symlink() or original.is_dir() != existing.is_dir():
            return False
        if original.is_file() and (not existing.is_file() or original.read_bytes() != existing.read_bytes()):
            return False
    return True


def install(source: Path, destination: Path, *, dry_run: bool = False) -> list[str]:
    """Validate and install all skills, refusing conflicting destination paths."""
    errors = validate(source)
    if errors:
        raise ValueError("invalid source bundle:\n" + "\n".join(errors))
    source = source.resolve()
    if destination.is_symlink():
        raise ValueError(f"destination is a symlink: {destination}")
    destination = destination.resolve()
    if source.is_relative_to(destination) or destination.is_relative_to(source):
        raise ValueError("source and destination paths overlap")
    if destination.exists() and not destination.is_dir():
        raise ValueError(f"destination is not a directory: {destination}")
    sources = sorted(source.iterdir())
    pending: list[tuple[Path, Path]] = []
    messages: list[str] = []
    for original in sources:
        target = destination / original.name
        if target.exists() or target.is_symlink():
            if not _same_directory(original, target):
                raise ValueError(f"destination collision; nothing overwritten: {target}")
            messages.append(f"Already identical: {target}")
        else:
            pending.append((original, target))
            messages.append(f"{'Would install' if dry_run else 'Installed'}: {target}")
    missing_parents: list[Path] = []
    current = destination
    while not current.exists():
        missing_parents.append(current)
        current = current.parent
    if not current.is_dir():
        raise ValueError(f"destination parent is not a directory: {current}")
    if dry_run:
        return messages
    created_parents: list[Path] = []
    created_skills: list[Path] = []
    try:
        for parent in reversed(missing_parents):
            parent.mkdir()
            created_parents.append(parent)
        for original, target in pending:
            target.mkdir()
            created_skills.append(target)
            shutil.copytree(original, target, dirs_exist_ok=True)
    except Exception:
        for target in reversed(created_skills):
            shutil.rmtree(target)
        for parent in reversed(created_parents):
            parent.rmdir()
        raise
    return messages


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--dest", required=True, type=Path, help="Harness skill directory; the complete bundle is installed here"
    )
    parser.add_argument("--dry-run", action="store_true", help="Validate and check collisions without writing")
    args = parser.parse_args()
    source = Path(__file__).resolve().parents[1] / "skills"
    try:
        for message in install(source, args.dest, dry_run=args.dry_run):
            print(message)
    except (OSError, ValueError) as error:
        print(f"ERROR: {error}")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
