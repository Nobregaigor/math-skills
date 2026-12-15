#!/usr/bin/env python3
"""Check this bundle's portable text-resource and metadata conventions.

Frontmatter deliberately supports only single-line fields: an unquoted
hyphenated `name`, a JSON-quoted `description`, and an optional
`disable-model-invocation: true` (Claude Code's invocation policy). This is a YAML subset, not
a general YAML parser. agents/openai.yaml supports only the invocation policy.
Markdown checks cover inline links, link definitions,
and resource reachability, allowing cyclic navigation. Heading fragments and
mathematical content require separate review.
"""

from __future__ import annotations

import argparse
import json
import re
import stat
from pathlib import Path
from urllib.parse import unquote, urlsplit

NAME = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*\Z")
FENCE = re.compile(r"^ {0,3}(`{3,}|~{3,})(.*)$")
INLINE_LINK = re.compile(r"!?\[[^\]\n]*\]\(\s*(<[^>\n]+>|[^\s)]+)(?:\s+[\"'][^\n]*[\"'])?\s*\)")
LINK_DEFINITION = re.compile(r"^ {0,3}\[[^\]]+\]:\s*(<[^>]+>|\S+)")
SCAFFOLD = re.compile(r"\[TODO\b|^\s*(?:#+\s*)?(?:TODO|TBD|FIXME)\b", re.I | re.M)
WORKSTATION = re.compile(r"/Users/|/home/|[A-Za-z]:[\\/]Users[\\/]|file://")
DEVICE_NAME = re.compile(r"(?:CON|PRN|AUX|NUL|COM[1-9¹²³]|LPT[1-9¹²³])\Z", re.I)


def _metadata(path: Path, lines: list[str], errors: list[str]) -> None:
    label = path.parent.name
    if not lines or lines[0] != "---":
        errors.append(f"{label}/SKILL.md: missing frontmatter")
        return
    try:
        end = lines.index("---", 1)
    except ValueError:
        errors.append(f"{label}/SKILL.md: unclosed frontmatter")
        return
    fields: dict[str, str] = {}
    for line in lines[1:end]:
        key, separator, value = line.partition(": ")
        if not separator or key not in {"name", "description", "disable-model-invocation"} or key in fields:
            errors.append(f"{label}/SKILL.md: unsupported or duplicate frontmatter field: {line!r}")
            continue
        fields[key] = value
    if fields.get("disable-model-invocation", "true") != "true":
        errors.append(f"{label}/SKILL.md: disable-model-invocation may only be true")
    name = fields.get("name", "")
    if not NAME.fullmatch(name) or len(name) > 64 or name != label:
        errors.append(f"{label}/SKILL.md: name must match its folder and use lowercase words with hyphens")
    try:
        description = json.loads(fields.get("description", ""))
    except json.JSONDecodeError:
        description = None
    if not isinstance(description, str) or not description.strip() or len(description) > 1024:
        errors.append(f"{label}/SKILL.md: description must be a nonempty JSON-quoted string of at most 1024 characters")


def _link(path: Path, target: str, root: Path, errors: list[str]) -> Path | None:
    target = target.removeprefix("<").removesuffix(">")
    try:
        parsed = urlsplit(target)
    except ValueError:
        errors.append(f"{path.relative_to(root)}: malformed link {target!r}")
        return
    if parsed.scheme in {"https", "http", "mailto"}:
        return
    location = unquote(parsed.path)
    if parsed.scheme or parsed.netloc or Path(location).is_absolute() or "\\" in location:
        errors.append(f"{path.relative_to(root)}: nonportable link {target!r}")
        return
    if not location:
        return
    resolved = (path.parent / location).resolve()
    if not resolved.is_relative_to(root):
        errors.append(f"{path.relative_to(root)}: link escapes skills bundle: {target!r}")
    elif not resolved.exists():
        errors.append(f"{path.relative_to(root)}: broken link {target!r}")
    elif resolved.is_file():
        return resolved


def _markdown(path: Path, content: str, root: Path, errors: list[str]) -> set[Path]:
    links: set[Path] = set()
    opened: tuple[str, int] | None = None
    for line in content.splitlines():
        fence = FENCE.match(line)
        if fence:
            marker, suffix = fence.groups()
            if opened is None:
                opened = (marker[0], len(marker))
            elif marker[0] == opened[0] and len(marker) >= opened[1] and not suffix.strip():
                opened = None
            continue
        if opened is not None:
            continue
        targets = [match.group(1) for match in INLINE_LINK.finditer(line)]
        definition = LINK_DEFINITION.match(line)
        if definition:
            targets.append(definition.group(1))
        for target in targets:
            resolved = _link(path, target, root, errors)
            if resolved is not None:
                links.add(resolved)
    if opened is not None:
        errors.append(f"{path.relative_to(root)}: unclosed code fence")
    return links


def validate(root: Path) -> list[str]:
    """Return structural errors without executing bundle code or changing files."""
    errors: list[str] = []
    if root.is_symlink() or not root.is_dir():
        return [f"{root}: expected an ordinary skills directory"]
    root = root.resolve()
    children = sorted(root.iterdir())
    if not children:
        return [f"{root}: no skills found"]
    for child in children:
        if child.is_symlink() or not child.is_dir():
            errors.append(f"{child.name}: bundle root must contain ordinary skill directories only")
        elif not (child / "SKILL.md").is_file():
            errors.append(f"{child.name}: missing SKILL.md")
    seen: dict[str, Path] = {}
    resources: set[Path] = set()
    graph: dict[Path, set[Path]] = {}
    for path in sorted(root.rglob("*")):
        relative = path.relative_to(root)
        key = str(relative).casefold()
        if key in seen:
            errors.append(f"{relative}: case-insensitive path collision with {seen[key]}")
        seen[key] = relative
        if any(re.search(r'[<>:"\\|?*\x00-\x1f]', part) or part.endswith((" ", ".")) for part in relative.parts):
            errors.append(f"{relative}: nonportable path name")
        if any(DEVICE_NAME.fullmatch(part.split(".", 1)[0].rstrip(" ")) for part in relative.parts):
            errors.append(f"{relative}: Windows reserved device name is not portable")
        mode = path.lstat().st_mode
        if stat.S_ISLNK(mode):
            errors.append(f"{relative}: symlinks are not portable bundle resources")
            continue
        if stat.S_ISDIR(mode):
            continue
        if not stat.S_ISREG(mode):
            errors.append(f"{relative}: expected an ordinary file")
            continue
        resources.add(path)
        try:
            content = path.read_text(encoding="utf-8")
        except (OSError, UnicodeError) as error:
            errors.append(f"{relative}: resource must be readable UTF-8 text: {error}")
            continue
        lines = content.splitlines()
        if len(lines) > 500:
            errors.append(f"{relative}: {len(lines)} lines exceeds the 500-line cap")
        if SCAFFOLD.search(content):
            errors.append(f"{relative}: unfinished scaffold placeholder")
        if WORKSTATION.search(content):
            errors.append(f"{relative}: leaked absolute workstation path")
        if len(relative.parts) == 3 and relative.parts[1:] == ("agents", "openai.yaml"):
            if not re.fullmatch(r"policy:\n  allow_implicit_invocation: (?:true|false)\n?", content):
                errors.append(f"{relative}: expected a boolean allow_implicit_invocation policy only")
            resources.discard(path)  # Harness metadata is discovered without a Markdown link.
        if path.name == "SKILL.md":
            if path.parent.parent != root:
                errors.append(
                    f"{relative}: nested SKILL.md would create an extra discoverable skill; use a plain guide"
                )
            _metadata(path, lines, errors)
        if path.suffix.lower() == ".md":
            graph[path] = _markdown(path, content, root, errors)
        elif path.suffix == ".py":
            try:
                compile(content, str(path), "exec")
            except SyntaxError as error:
                errors.append(f"{relative}: invalid Python syntax: {error}")
    pending = list(root.glob("*/SKILL.md"))
    reached: set[Path] = set()
    while pending:
        path = pending.pop()
        if path not in reached:
            reached.add(path)
            pending.extend(graph.get(path, set()) - reached)
    for path in sorted(resources - reached):
        errors.append(f"{path.relative_to(root)}: resource is not reachable from an entry")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("skills_dir", nargs="?", type=Path, default=Path(__file__).resolve().parents[1] / "skills")
    args = parser.parse_args()
    try:
        errors = validate(args.skills_dir)
    except OSError as error:
        errors = [str(error)]
    if errors:
        for error in errors:
            print(f"ERROR: {error}")
        return 1
    count = len(list(args.skills_dir.glob("*/SKILL.md")))
    print(f"Validated {count} skills: metadata, resources, links, reachability, fences, and 500-line caps.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
