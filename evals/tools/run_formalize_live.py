#!/usr/bin/env python3
"""Run math-formalize (or the math router) live on one domain case, then regrade its Lean.

The agent's own compile report is not trusted: every .lean file it leaves in the
project is copied out and recompiled here with --trust=0 plus an axiom audit.
"""

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "evals/tools"))
from install_skills import install
from portable import portable, portable_file

LEAN_BIN = Path.home() / ".elan/toolchains/leanprover--lean4---v4.35.0/bin"
STANDARD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
# Appended to each agent file: prints the axioms of every declaration the file itself defines.
AUDIT = """
open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  for (n, _) in env.constants.map₂.toList do
    unless n.isInternal do
      let axs ← liftCoreM (collectAxioms n)
      logInfo m!"AXIOMS {n} := {axs.toList}"
"""
ENVIRONMENT = (
    "Lean 4.35.0 is installed and on PATH as `lean` (bundled Std only; Mathlib is not "
    "available). Python 3 is available. Do not install or download anything; there is no "
    "network. Write any files inside this project directory.\n")


def find_case(case_id):
    for path in sorted((ROOT / "evals/cases").glob("domain-*.json")):
        data = json.loads(path.read_text())
        for case in data["cases"] if isinstance(data, dict) else data:
            if case["id"] == case_id:
                return case
    raise SystemExit(f"unknown case: {case_id}")


def regrade(lean_file):
    """Recompile one agent file with --trust=0 and audit its declarations' axioms."""
    source = lean_file.read_text()
    lean = [str(LEAN_BIN / "lean"), "--trust=0", "--stdin"]
    result = subprocess.run(lean, input=source, capture_output=True, text=True, timeout=600)
    output = result.stdout + result.stderr
    # The audit needs `import Lean`; a second pass keeps the graded compile on the file's own bytes.
    audit = subprocess.run(lean, input="import Lean\n" + source + AUDIT,
                           capture_output=True, text=True, timeout=600)
    axioms = dict(re.findall(r"AXIOMS (\S+) := \[(.*?)\]", audit.stdout + audit.stderr))
    nonstandard = {n: a for n, a in axioms.items()
                   if set(filter(None, (x.strip() for x in a.split(",")))) - STANDARD_AXIOMS}
    errors = [l for l in output.splitlines() if ": error" in l]
    return {"file": lean_file.name, "exit_code": result.returncode, "errors": errors[:20],
            "sorry_in_source": bool(re.search(r"\bsorry\b|\badmit\b", source)),
            "declarations": len(axioms), "nonstandard_axioms": nonstandard}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--case", required=True)
    parser.add_argument("--arm", choices=("formalize", "router"), required=True)
    parser.add_argument("--label", required=True)
    parser.add_argument("--timeout", type=int, default=2700)
    args = parser.parse_args()
    if not re.fullmatch(r"[a-z0-9-]+", args.label):
        parser.error("label must use lowercase letters, digits, and hyphens")
    output = ROOT / "evals/harness-formalize" / args.label
    if output.exists():
        parser.error("label already has artifacts; choose a fresh label")
    output.mkdir(parents=True)
    case = find_case(args.case)
    paths = {name: output / f"{name}.{suffix}" for name, suffix in
             (("prompt", "txt"), ("answer", "txt"), ("events", "jsonl"), ("stderr", "txt"),
              ("status", "json"), ("manifest", "json"), ("regrade", "json"))}

    project = Path(tempfile.mkdtemp(prefix="math-formalize-live-"))
    install(ROOT / "skills", project / ".agents/skills")
    (project / "AGENTS.md").write_text(ENVIRONMENT)
    if args.arm == "formalize":
        prompt = f"$math-formalize\n\n{case['prompt']}\n\nAnswer the question and machine-check the answer in Lean."
    else:
        prompt = f"$math\n\n{case['prompt']}"
    paths["prompt"].write_text(prompt + "\n")
    manifest = {str(p.relative_to(project)): hashlib.sha256(p.read_bytes()).hexdigest()
                for p in sorted(project.rglob("*")) if p.is_file()}
    paths["manifest"].write_text(json.dumps(manifest, indent=2) + "\n")

    env = dict(os.environ, PATH=f"{LEAN_BIN}{os.pathsep}{os.environ['PATH']}")
    command = ["rtk", "proxy", "codex", "exec", "--ignore-user-config", "--ephemeral",
               "--skip-git-repo-check", "--sandbox", "workspace-write", "--json", "-C", str(project),
               "-o", str(paths["answer"]), prompt]
    with paths["events"].open("w") as events, paths["stderr"].open("w") as stderr:
        try:
            result = subprocess.run(command, stdin=subprocess.DEVNULL, stdout=events, stderr=stderr,
                                    env=env, timeout=args.timeout)
            status = {"exit_code": result.returncode, "timed_out": False}
        except subprocess.TimeoutExpired:
            status = {"exit_code": None, "timed_out": True}

    lean_out = output / "lean"
    agent_files = [p for p in sorted(project.rglob("*.lean")) if ".agents" not in p.parts]
    for p in agent_files:
        target = lean_out / p.relative_to(project)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, target)
    regrades = [regrade(lean_out / p.relative_to(project)) for p in agent_files]
    for p in [paths["answer"], paths["events"], paths["stderr"], *lean_out.rglob("*.lean")]:
        portable_file(p)
    paths["regrade"].write_text(json.dumps(regrades, indent=2) + "\n")
    status.update(case=args.case, arm=args.arm, project=portable(str(project)),
                  command=[portable(c) for c in command], lean_files=len(agent_files),
                  cli_version=subprocess.run(["rtk", "proxy", "codex", "--version"],
                                             capture_output=True, text=True).stdout.strip())
    paths["status"].write_text(json.dumps(status, indent=2) + "\n")
    print(json.dumps({"label": args.label, "exit_code": status["exit_code"], "regrade": regrades}))
    return 0 if status["exit_code"] == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
