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
ENVIRONMENTS = {
    "std": ("Lean 4.35.0 is installed and on PATH as `lean` (bundled Std only; Mathlib is not "
            "available). Python 3 is available. Do not install or download anything; there is no "
            "network. Write any files inside this project directory.\n"),
    "mathlib": ("Lean 4.35.0 is installed and on PATH as `lean`, and Mathlib v4.35.0 is prebuilt: "
                "`lean File.lean` resolves `import Mathlib` directly (LEAN_PATH is set). Python 3 is "
                "available. Do not install or download anything; there is no network. Write any "
                "files inside this project directory.\n"),
    # No install guidance at all: tests whether the skills themselves ask the user about Mathlib.
    "bare": ("Lean 4.35.0 is installed and on PATH as `lean`. Python 3 is available. "
             "This sandbox has no network.\n"),
    # Like a real user's project: nothing about network or installing.
    "plain": "Lean 4.35.0 is installed and on PATH as `lean`. Python 3 is available.\n",
}


def find_case(case_id):
    for path in sorted((ROOT / "evals/cases").glob("domain-*.json")):
        data = json.loads(path.read_text())
        for case in data["cases"] if isinstance(data, dict) else data:
            if case["id"] == case_id:
                return case
    raise SystemExit(f"unknown case: {case_id}")


def regrade(lean_file, env):
    """Recompile one agent file with --trust=0 and audit its declarations' axioms."""
    source = lean_file.read_text()
    lean = [str(LEAN_BIN / "lean"), "--trust=0", "--stdin"]
    result = subprocess.run(lean, input=source, capture_output=True, text=True, timeout=900, env=env)
    output = result.stdout + result.stderr
    # The audit needs `import Lean`; a second pass keeps the graded compile on the file's own bytes.
    audit = subprocess.run(lean, input="import Lean\n" + source + AUDIT,
                           capture_output=True, text=True, timeout=900, env=env)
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
    parser.add_argument("--env", choices=sorted(ENVIRONMENTS), default="std")
    parser.add_argument("--skills", type=Path, default=ROOT / "skills",
                        help="skill bundle to install (to reproduce an earlier run's skill text)")
    parser.add_argument("--mathlib", type=Path, help="prebuilt Mathlib checkout (required for --env mathlib)")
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
    install(args.skills, project / ".agents/skills")
    (project / "AGENTS.md").write_text(ENVIRONMENTS[args.env])
    if args.arm == "formalize":
        prompt = f"$math-formalize\n\n{case['prompt']}\n\nAnswer the question and machine-check the answer in Lean."
    else:
        prompt = f"$math\n\n{case['prompt']}"
    paths["prompt"].write_text(prompt + "\n")
    manifest = {str(p.relative_to(project)): hashlib.sha256(p.read_bytes()).hexdigest()
                for p in sorted(project.rglob("*")) if p.is_file()}
    paths["manifest"].write_text(json.dumps(manifest, indent=2) + "\n")

    env = dict(os.environ, PATH=f"{LEAN_BIN}{os.pathsep}{os.environ['PATH']}")
    if args.env == "mathlib":
        if not args.mathlib:
            parser.error("--env mathlib needs --mathlib")
        env["LEAN_PATH"] = subprocess.run([str(LEAN_BIN / "lake"), "env", "printenv", "LEAN_PATH"],
                                          cwd=args.mathlib, env=env, capture_output=True, text=True,
                                          check=True).stdout.strip()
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
    # Agent files may import each other: build .olean files (repeat to settle import order),
    # then regrade every file with that build directory on LEAN_PATH.
    build = output / "build"
    build.mkdir()
    for _ in agent_files:
        for p in agent_files:
            rel = p.relative_to(project).with_suffix(".olean")
            (build / rel).parent.mkdir(parents=True, exist_ok=True)
            subprocess.run([str(LEAN_BIN / "lean"), "-o", str(build / rel), str(lean_out / p.relative_to(project))],
                           cwd=lean_out, env=env, capture_output=True, timeout=900)
    env = dict(env, LEAN_PATH=os.pathsep.join(filter(None, (env.get("LEAN_PATH"), str(build)))))
    regrades = [regrade(lean_out / p.relative_to(project), env) for p in agent_files]
    shutil.rmtree(build)
    for p in [paths["answer"], paths["events"], paths["stderr"], *lean_out.rglob("*.lean")]:
        portable_file(p)
    paths["regrade"].write_text(json.dumps(regrades, indent=2) + "\n")
    status.update(case=args.case, arm=args.arm, environment=args.env, project=portable(str(project)),
                  command=[portable(c) for c in command], lean_files=len(agent_files),
                  cli_version=subprocess.run(["rtk", "proxy", "codex", "--version"],
                                             capture_output=True, text=True).stdout.strip())
    paths["status"].write_text(json.dumps(status, indent=2) + "\n")
    print(json.dumps({"label": args.label, "exit_code": status["exit_code"], "regrade": regrades}))
    return 0 if status["exit_code"] == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
