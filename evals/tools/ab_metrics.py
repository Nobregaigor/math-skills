#!/usr/bin/env python3
"""Extract mechanical metrics from an run_ab.py output tree into metrics.json."""

import json
import re
import sys
from collections import defaultdict
from pathlib import Path

LEAN = re.compile(r"(^|[\s/'\"])(lean|lake)(\s|$)|\.lean\b")


def metrics(run: Path) -> dict:
    cmds, usage = [], {}
    for line in (run / "events.jsonl").read_text().splitlines():
        try:
            e = json.loads(line)
        except json.JSONDecodeError:
            continue
        item = e.get("item", {})
        if e.get("type") == "item.completed" and item.get("type") == "command_execution":
            cmds.append(item.get("command", ""))
        if e.get("type") == "turn.completed":
            usage = e.get("usage", {})
    status = json.loads((run / "status.json").read_text())
    answer = (run / "answer.txt").read_text() if (run / "answer.txt").exists() else ""
    reads = sorted({m for c in cmds for m in re.findall(r"\.agents/skills/([\w./-]+\.md)", c)})
    lean_run = any(LEAN.search(c) and "SKILL.md" not in c and "lean.md" not in c
                   and "which lean" not in c for c in cmds)
    return {
        "ok": status.get("exit_code") == 0,
        "timed_out": status.get("timed_out", False),
        "lean_executed": lean_run or any(p.endswith(".lean") for p in status.get("created", [])),
        "lean_guide_read": any("lean.md" in r for r in reads),
        "commands": len(cmds),
        "skill_files_read": reads,
        "output_tokens": usage.get("output_tokens"),
        "input_tokens": usage.get("input_tokens"),
        "answer_words": len(answer.split()),
    }


def main():
    out = Path(sys.argv[1])
    rows = []
    for status in sorted(out.glob("*/*/*/status.json")):
        run = status.parent
        arm, case, rep = run.relative_to(out).parts
        rows.append({"arm": arm, "case": case, "rep": int(rep), **metrics(run)})
    (out / "metrics.json").write_text(json.dumps(rows, indent=2) + "\n")
    agg = defaultdict(list)
    for r in rows:
        agg[(r["case"], r["arm"])].append(r)
    print(f"{'case':45} {'arm':4} {'n':>2} {'ok':>3} {'lean':>4} {'cmds':>5} {'outtok':>7} {'words':>6}")
    for (case, arm), rs in sorted(agg.items()):
        n = len(rs)
        mean = lambda k: sum((r[k] or 0) for r in rs) / n
        print(f"{case:45} {arm:4} {n:>2} {sum(r['ok'] for r in rs):>3} "
              f"{sum(r['lean_executed'] for r in rs):>4} {mean('commands'):>5.1f} "
              f"{mean('output_tokens'):>7.0f} {mean('answer_words'):>6.0f}")


if __name__ == "__main__":
    main()
