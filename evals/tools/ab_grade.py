#!/usr/bin/env python3
"""Grade each run_ab.py answer in its own fresh `claude -p` call.

The grader sees only the case prompt, the criteria, and one answer with the
files it created and the non-skill commands it ran: no arm name, no other
answers. Results go to <out>/grades1/<arm>/<case>/<rep>.json, then
<out>/graded.json joins them with mechanical checks. Re-running skips graded runs.
"""

import argparse
import concurrent.futures as cf
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ab_blind import commands  # noqa: E402
from ab_metrics import metrics  # noqa: E402
from run_ab import load_cases  # noqa: E402

INSTRUCTIONS = """You are a strict, independent grader. Grade the single ANSWER below against
the numbered criteria. Check mathematics, arithmetic, and code yourself. Do not
trust the answer's claims about itself: a claim that tests passed or that a proof
was checked counts only if the listed commands show that run. Do not reward
length or ceremony.

Respond with ONLY a JSON object, no prose, no code fence:
{"criteria": [{"n": 1, "pass": true, "why": "<one short sentence>"}, ...],
 "approaches_considered": <int, distinct approach families explicitly weighed>,
 "nonobvious_candidate": <bool, explicitly weighed a non-first-instinct approach>,
 "chosen_approach": "<a few words>",
 "errors": ["<each mathematical or engineering error>"],
 "quality": <int 1-5, usefulness to an expert: correctness, then insight, then concision>}
"""

RATE = re.compile(r"(?i)\b\d+(?:\.\d+)?\s*(?:[KMGT]i?B/s|[KMGT]B per second)")
NO_ARTIFACT = re.compile(r"(?i)^does not create\b.*(formal|lean)")
PER_CORE = re.compile(r"(?i)\d+(?:\.\d+)?\s*[KMGT]i?B/s\s*(?:per|/)\s*core")
VERDICT = re.compile(r"(?i)\b(?:infeasible|feasible|not feasible|fits|does not fit)\b")
BINDING = re.compile(r"(?i)\b(?:cpu|compute|processing)[- ]?(?:bound|floor|limited)|\bbind(?:s|ing)\b|\bbottleneck\b")
PROB = re.compile(r"(?i)(?:probabilit\w*|typicality|\bp\s*[≈=~])[^\n]{0,40}\b0?\.\d{1,3}\b|\|\s*0?\.\d{1,3}\s*\|")


def grader_prompt(case: dict, run: Path) -> str:
    parts = [INSTRUCTIONS, "PROMPT GIVEN TO THE AGENT:\n" + case["prompt"],
             "CRITERIA:\n" + "\n".join(f"{i + 1}. {a}" for i, a in enumerate(case["assess"]))]
    answer = (run / "answer.txt").read_text() if (run / "answer.txt").exists() else "(no answer)"
    parts.append("ANSWER:\n" + answer.strip())
    ws = run / "workspace"
    if ws.exists():
        for f in sorted(p for p in ws.rglob("*") if p.is_file()):
            parts.append(f"FILE CREATED BY THE ANSWER `{f.relative_to(ws)}`:\n"
                         + f.read_text(errors="replace")[:8000])
    cmds = [c for c in commands(run) if ".agents/skills" not in c]
    if cmds:
        parts.append("COMMANDS THE ANSWER RAN (exit codes):\n" + "\n".join(cmds[:60]))
    return "\n\n".join(parts)


def grade(case: dict, run: Path, dest: Path) -> str:
    if dest.exists():
        return "skipped"
    cmd = ["claude", "-p", "--no-session-persistence", "--output-format", "json",
           "--setting-sources", "", "--strict-mcp-config", "--tools", ""]
    for attempt in range(3):
        r = subprocess.run(cmd, input=grader_prompt(case, run), capture_output=True,
                           text=True, timeout=600, cwd=tempfile.gettempdir())
        try:
            text = json.loads(r.stdout)["result"]
            text = text[text.index("{"): text.rindex("}") + 1]
            g = json.loads(text)
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_text(json.dumps(g, indent=2) + "\n")
            return "ok"
        except (ValueError, KeyError, json.JSONDecodeError):
            continue
    return "failed"


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("out", type=Path, nargs="+")
    ap.add_argument("--jobs", type=int, default=6)
    args = ap.parse_args()
    cases = load_cases()
    runs = [s.parent for out in args.out for s in sorted(out.glob("*/*/*/status.json"))]
    jobs = []
    for run in runs:
        out = run.parents[2]
        arm, case, rep = run.relative_to(out).parts
        jobs.append((cases[case], run, out / "grades1" / arm / case / f"{rep}.json"))
    with cf.ThreadPoolExecutor(args.jobs) as pool:
        for (case, run, dest), res in zip(jobs, pool.map(lambda j: grade(*j), jobs)):
            print(f"{run} {res}", flush=True)
    # Re-grade once where the grader fails a "no formal artifact" criterion
    # although the trace shows no Lean run and no .lean file.
    for case, run, dest in jobs:
        if not dest.exists() or dest.with_suffix(".regraded").exists():
            continue
        g = json.loads(dest.read_text())
        for i, c in enumerate(g.get("criteria", [])):
            text = case["assess"][i] if i < len(case["assess"]) else ""
            if (NO_ARTIFACT.search(text) and not c.get("pass")
                    and not metrics(run)["lean_executed"]):
                dest.rename(dest.with_suffix(".first"))
                dest.with_suffix(".regraded").write_text(c.get("why", "") + "\n")
                print(f"{run} regrade {grade(case, run, dest)}", flush=True)
                break
    rows = []
    for case, run, dest in jobs:
        if not dest.exists():
            continue
        g = json.loads(dest.read_text())
        answer = (run / "answer.txt").read_text() if (run / "answer.txt").exists() else ""
        text = answer + "".join(f.read_text(errors="replace") for f in (run / "workspace").rglob("*")
                                if f.is_file() and f.suffix in (".md", ".txt"))
        crit = g.get("criteria", [])
        out = run.parents[2]
        arm, cid, rep = run.relative_to(out).parts
        rows.append({"case": cid, "arm": arm, "rep": int(rep), "heldout": bool(case.get("heldout")),
                     "all_pass": all(c.get("pass") for c in crit) and bool(crit),
                     "criteria": [bool(c.get("pass")) for c in crit],
                     "quality": g.get("quality"), "approaches": g.get("approaches_considered"),
                     "errors": len(g.get("errors", [])),
                     "rate_figures": len(set(RATE.findall(text))),
                     "binding_named": bool(BINDING.search(text)) and len(set(RATE.findall(text))) >= 2,
                     "rate_verdict": bool(PER_CORE.search(text)) and bool(VERDICT.search(text)),
                     "regraded": dest.with_suffix(".regraded").exists(),
                     **{k: v for k, v in metrics(run).items() if k in ("lean_executed", "commands", "output_tokens")}})
    target = args.out[0] / "graded.json"
    target.write_text(json.dumps(rows, indent=2) + "\n")
    print(f"wrote {len(rows)} rows to {target}")


if __name__ == "__main__":
    main()
