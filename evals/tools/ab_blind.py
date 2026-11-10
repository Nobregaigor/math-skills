#!/usr/bin/env python3
"""Pack each case's answers into a blind grading file with shuffled labels.

Writes <out>/blind/<case>.md (prompt, criteria, labeled answers plus any
created files and the commands each run executed) and <out>/blind/key.json
mapping labels back to arm and repetition. Graders must not read key.json.
"""

import json
import random
import string
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from run_ab import load_cases  # noqa: E402


def commands(run: Path) -> list[str]:
    out = []
    for line in (run / "events.jsonl").read_text().splitlines():
        try:
            e = json.loads(line)
        except json.JSONDecodeError:
            continue
        it = e.get("item", {})
        if e.get("type") == "item.completed" and it.get("type") == "command_execution":
            out.append(f"{it.get('command', '')[:300]}  -> exit {it.get('exit_code')}")
    return out


def main():
    out = Path(sys.argv[1])
    cases = load_cases()
    rng = random.Random(20261107)
    blind = out / "blind"
    blind.mkdir(exist_ok=True)
    key = {}
    by_case = {}
    for status in sorted(out.glob("*/*/*/status.json")):
        arm, case, rep = status.parent.relative_to(out).parts
        by_case.setdefault(case, []).append((arm, int(rep), status.parent))
    for case, runs in by_case.items():
        rng.shuffle(runs)
        c = cases[case]
        parts = [f"# Case {case}\n\n## Prompt given to the agent\n\n{c['prompt']}\n",
                 "## Assessment criteria\n\n" + "\n".join(f"{i+1}. {a}" for i, a in enumerate(c["assess"])) + "\n"]
        for label, (arm, rep, run) in zip(string.ascii_uppercase, runs):
            key[f"{case}/{label}"] = {"arm": arm, "rep": rep}
            answer = (run / "answer.txt").read_text() if (run / "answer.txt").exists() else "(no answer)"
            parts.append(f"---\n\n## Answer {label}\n\n{answer.strip()}\n")
            ws = run / "workspace"
            if ws.exists():
                for f in sorted(p for p in ws.rglob("*") if p.is_file()):
                    text = f.read_text(errors="replace")[:6000]
                    parts.append(f"### Answer {label} created file `{f.relative_to(ws)}`\n\n```\n{text}\n```\n")
            cmds = [c for c in commands(run) if ".agents/skills" not in c]
            if cmds:
                parts.append(f"### Answer {label} executed commands (skill reads omitted)\n\n```\n"
                             + "\n".join(cmds[:40]) + "\n```\n")
        (blind / f"{case}.md").write_text("\n".join(parts))
    (blind / "key.json").write_text(json.dumps(key, indent=2) + "\n")
    print(f"wrote {len(by_case)} blind files to {blind}")


if __name__ == "__main__":
    main()
