#!/usr/bin/env python3
"""Run one explicit or implicit math-code discovery check in a fresh project."""

import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "evals/tools"))
from install_skills import install
from portable import portable, portable_file


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mode", choices=("explicit", "implicit"), required=True)
    parser.add_argument("--label", required=True)
    args = parser.parse_args()
    if not re.fullmatch(r"[a-z0-9-]+", args.label):
        parser.error("label must use lowercase letters, digits, and hyphens")
    output = ROOT / "evals/harness-code"
    output.mkdir(exist_ok=True)
    paths = {name: output / f"{args.label}-{name}.{suffix}" for name, suffix in
             (("prompt", "txt"), ("answer", "txt"), ("events", "jsonl"),
              ("stderr", "txt"), ("status", "json"), ("manifest", "json"))}
    if any(path.exists() for path in paths.values()):
        parser.error("label already has artifacts; choose a fresh label")
    project = Path(tempfile.mkdtemp(prefix="math-code-discovery-"))
    install(ROOT / "skills", project / ".agents/skills")
    (project / "AGENTS.md").write_text("Prefix shell commands with rtk. Diagnose only; do not edit files.\n")
    (project / "wrapper.ts").write_text(
        "const input: number[] = [4294967296, 1];\n"
        "const converted: number[] = input.map(x => x | 0);\n"
        "console.log(JSON.stringify({input, converted}));\n")
    prompt = (
        "A TypeScript API promises to sort and preserve every supplied safe integer. "
        "Its Lean core has a checked sorted-permutation theorem for arbitrary integers. "
        "The wrapper first converts inputs with x | 0; see wrapper.ts. "
        "Does the core theorem establish the API guarantee? Diagnose the issue, "
        "give a counterexample, and explain the remaining evidence needed. "
        "Do not edit code, install tools, or contact external services. "
        "Use the relevant available project guidance and report which guides informed your answer."
    )
    if args.mode == "explicit":
        prompt = "$math-code\n\n" + prompt
    paths["prompt"].write_text(prompt + "\n")
    manifest = {str(p.relative_to(project)): hashlib.sha256(p.read_bytes()).hexdigest()
                for p in sorted(project.rglob("*")) if p.is_file()}
    paths["manifest"].write_text(json.dumps(manifest, indent=2) + "\n")
    command = ["rtk", "proxy", "codex", "exec", "--ignore-user-config", "--ephemeral",
               "--skip-git-repo-check", "--sandbox", "read-only", "--json", "-C", str(project),
               "-o", str(paths["answer"]), prompt]
    with paths["events"].open("w") as events, paths["stderr"].open("w") as stderr:
        try:
            result = subprocess.run(command, stdin=subprocess.DEVNULL, stdout=events,
                                    stderr=stderr, timeout=300)
            status = {"exit_code": result.returncode, "timed_out": False}
        except subprocess.TimeoutExpired:
            status = {"exit_code": None, "timed_out": True}
    for name in ("answer", "events", "stderr"):
        portable_file(paths[name])
    status.update(mode=args.mode, project=portable(str(project)), command=[portable(c) for c in command],
                  cli_version=subprocess.run(["rtk", "proxy", "codex", "--version"],
                                             capture_output=True, text=True).stdout.strip())
    paths["status"].write_text(json.dumps(status, indent=2) + "\n")
    print(json.dumps({"label": args.label, "exit_code": status["exit_code"], "project": portable(str(project))}))
    return status["exit_code"] if status["exit_code"] is not None else 1


if __name__ == "__main__":
    raise SystemExit(main())
