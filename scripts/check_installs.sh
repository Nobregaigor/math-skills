#!/usr/bin/env bash
# Install this checkout with every documented method, each into a throwaway home,
# and check that all skills arrive intact. Needs: claude, codex, npx, python3.
# Usage: scripts/check_installs.sh
#   SRC=Nobregaigor/math-skills scripts/check_installs.sh   # the exact README commands, from GitHub
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)  # expected skills and validation come from this checkout
src=${SRC:-$repo}                         # what the CLIs install from
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
expected=$(find "$repo/skills" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')

check() { # check <label> <installed skills dir>
  local found
  found=$(find "$2" -mindepth 2 -maxdepth 2 -name SKILL.md | wc -l | tr -d ' ')
  [ "$found" = "$expected" ] || { echo "FAIL $1: $found/$expected skills in $2"; exit 1; }
  (cd "$repo/scripts" && python3 -c 'import sys; from pathlib import Path; from validate_skills import validate; e = validate(Path(sys.argv[1])); print(*e, sep="\n"); sys.exit(bool(e))' "$2") \
    || { echo "FAIL $1: installed bundle does not validate"; exit 1; }
  echo "ok   $1 ($found skills)"
}

# Claude Code
export CLAUDE_CONFIG_DIR="$work/claude"
claude plugin validate "$repo"
claude plugin marketplace add "$src"
claude plugin install math-skills@nobregaigor
check "claude plugin" "$(echo "$CLAUDE_CONFIG_DIR"/plugins/cache/nobregaigor/math-skills/*/skills)"

# Codex
export CODEX_HOME="$work/codex"; mkdir -p "$CODEX_HOME"
codex plugin marketplace add "$src"
codex plugin add math-skills@nobregaigor
check "codex plugin" "$(echo "$CODEX_HOME"/plugins/cache/nobregaigor/math-skills/*/skills)"

# GitHub Copilot CLI: a GitHub install reports its skill count; a local one is loaded live, not copied.
(
  export HOME="$work/copilot"
  npx -y @github/copilot@latest plugin marketplace add "$src"
  out=$(npx -y @github/copilot@latest plugin install math-skills@nobregaigor 2>&1)
  echo "$out"
  case $out in
    *"Installed $expected skills"* | *"loaded live"*) echo "ok   copilot plugin" ;;
    *) echo "FAIL copilot plugin: unexpected install output"; exit 1 ;;
  esac
)

# skills CLI (Cursor, OpenCode, ...)
mkdir "$work/project"
(cd "$work/project" && npx -y skills@latest add "$src" --skill '*' -a cursor -y >/dev/null)
check "skills CLI" "$work/project/.agents/skills"

# Manual installer
python3 "$repo/scripts/install_skills.py" --dest "$work/manual/skills" >/dev/null
check "install_skills.py" "$work/manual/skills"
