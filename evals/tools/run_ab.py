#!/usr/bin/env python3
"""Run eval cases against two skill revisions with repeated fresh Codex sessions.

Each run gets a fresh temporary project with the revision's skills installed
under .agents/skills, the case prompt prefixed by its explicit entry, and a
workspace-write sandbox confined to that project. Outputs land in
<out>/<arm>/<case>/<rep>/ with the prompt, answer, JSONL events, stderr,
status, and a copy of any files the agent created.
"""

import argparse
import concurrent.futures as cf
import io
import json
import shutil
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
from install_skills import install  # noqa: E402
sys.path.insert(0, str(ROOT / "evals/tools"))
from portable import portable, portable_file  # noqa: E402

# Small fixture files some cases refer to; keyed by case id.
FIXTURES = {
    "triage-routine-no-formal-artifact": {
        "helper.py": "total = sum(range(1, 11))\nmean = 550 / total\nprint(mean)\n",
    },
}


def load_cases():
    cases = {}
    for path in [ROOT / "evals/cases/cases.json", *sorted((ROOT / "evals/cases").glob("domain-*.json"))]:
        rows = json.loads(path.read_text())
        for row in rows if isinstance(rows, list) else []:
            if isinstance(row, dict) and "prompt" in row and "entry" in row:
                cases.setdefault(row["id"], row)
    return cases


def export_skills(rev: str, dest: Path) -> Path:
    if rev == "WORKTREE":  # current uncommitted skills
        shutil.copytree(ROOT / "skills", dest / "skills")
        return dest / "skills"
    data = subprocess.run(["git", "-C", str(ROOT), "archive", rev, "skills"],
                          check=True, capture_output=True).stdout
    with tarfile.open(fileobj=io.BytesIO(data)) as tar:
        tar.extractall(dest, filter="data")
    return dest / "skills"


def run_one(arm, skills, case, rep, out, timeout, implicit=False):
    target = out / arm / case["id"] / str(rep)
    if (target / "status.json").exists():
        return target, "skipped"
    target.mkdir(parents=True, exist_ok=True)
    project = Path(tempfile.mkdtemp(prefix="math-ab-"))
    install(skills, project / ".agents/skills")
    for name, text in FIXTURES.get(case["id"], {}).items():
        (project / name).write_text(text)
    before = {p for p in project.rglob("*") if p.is_file()}
    prompt = case["prompt"] if implicit else f"${case['entry']}\n\n{case['prompt']}"
    (target / "prompt.txt").write_text(prompt + "\n")
    command = ["codex", "exec", "--ignore-user-config", "--ephemeral",
               "--skip-git-repo-check", "--sandbox", "workspace-write", "--json",
               "-C", str(project), "-o", str(target / "answer.txt"), prompt]
    with (target / "events.jsonl").open("w") as ev, (target / "stderr.txt").open("w") as er:
        try:
            r = subprocess.run(command, stdin=subprocess.DEVNULL, stdout=ev, stderr=er,
                               timeout=timeout)
            status = {"exit_code": r.returncode, "timed_out": False}
        except subprocess.TimeoutExpired:
            status = {"exit_code": None, "timed_out": True}
    created = sorted(p for p in project.rglob("*") if p.is_file() and p not in before
                     and ".lake" not in p.parts and p.stat().st_size < 1_000_000)
    for p in created:
        dest = target / "workspace" / p.relative_to(project)
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, dest)
    for p in target.rglob("*"):
        if p.is_file():
            portable_file(p)
    status.update(arm=arm, case=case["id"], rep=rep, project=portable(str(project)), implicit=implicit,
                  created=[str(p.relative_to(project)) for p in created])
    (target / "status.json").write_text(json.dumps(status, indent=2) + "\n")
    shutil.rmtree(project, ignore_errors=True)
    return target, status["exit_code"]


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--arm", action="append", required=True, help="name=git-rev or name=WORKTREE, repeatable")
    ap.add_argument("--case", action="append", required=True)
    ap.add_argument("--reps", type=int, default=5)
    ap.add_argument("--jobs", type=int, default=6)
    ap.add_argument("--timeout", type=int, default=900)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--implicit", action="store_true",
                    help="omit the $entry prefix so the agent must find the skill itself")
    args = ap.parse_args()
    cases = load_cases()
    missing = [c for c in args.case if c not in cases]
    if missing:
        ap.error(f"unknown cases: {missing}")
    work = Path(tempfile.mkdtemp(prefix="math-ab-src-"))
    arms = {}
    for spec in args.arm:
        name, rev = spec.split("=", 1)
        arms[name] = export_skills(rev, work / name)
    args.out.mkdir(parents=True, exist_ok=True)
    (args.out / "config.json").write_text(json.dumps(
        {"arms": dict(s.split("=", 1) for s in args.arm), "cases": args.case, "reps": args.reps,
         "codex": subprocess.run(["codex", "--version"], capture_output=True, text=True).stdout.strip()},
        indent=2) + "\n")
    # Interleave arms so drift in the backend affects both equally.
    jobs = [(a, s, cases[c], r) for r in range(args.reps) for c in args.case for a, s in arms.items()]
    with cf.ThreadPoolExecutor(args.jobs) as pool:
        futures = [pool.submit(run_one, a, s, c, r, args.out, args.timeout, args.implicit) for a, s, c, r in jobs]
        for f in cf.as_completed(futures):
            target, code = f.result()
            print(f"{target.relative_to(args.out)} exit={code}", flush=True)
    shutil.rmtree(work, ignore_errors=True)


if __name__ == "__main__":
    main()
