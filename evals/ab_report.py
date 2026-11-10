#!/usr/bin/env python3
"""Unblind grades with key.json, join metrics.json, and print per-case arm summaries."""

import json
import sys
from collections import defaultdict
from pathlib import Path


def main():
    out = Path(sys.argv[1])
    key = json.loads((out / "blind/key.json").read_text())
    metrics = {(m["case"], m["arm"], m["rep"]): m for m in json.loads((out / "metrics.json").read_text())}
    rows = []
    for path in sorted((out / "grades").glob("*.json")):
        g = json.loads(path.read_text())
        case = path.stem
        for label, grade in g["grades"].items():
            k = key[f"{case}/{label}"]
            m = metrics[(case, k["arm"], k["rep"])]
            crit = grade.get("criteria", [])
            rows.append({"case": case, "arm": k["arm"], "rep": k["rep"], "label": label,
                         "all_pass": bool(grade.get("all_pass")),
                         "criteria_passed": sum(bool(c.get("pass")) for c in crit),
                         "criteria_total": len(crit),
                         "approaches": grade.get("approaches_considered", 0),
                         "nonobvious": bool(grade.get("nonobvious_candidate")),
                         "quality": grade.get("quality", 0),
                         "errors": len(grade.get("errors", [])),
                         "chosen": grade.get("chosen_approach", ""),
                         "lean": m["lean_executed"], "commands": m["commands"],
                         "output_tokens": m["output_tokens"], "words": m["answer_words"]})
    (out / "unblinded.json").write_text(json.dumps(rows, indent=2) + "\n")
    agg = defaultdict(list)
    for r in rows:
        agg[(r["case"], r["arm"])].append(r)
    hdr = f"{'case':42} {'arm':4} {'pass':>5} {'crit%':>6} {'appr':>5} {'nonob':>5} {'qual':>5} {'err':>4} {'lean':>4} {'cmds':>5} {'otok':>6}"
    print(hdr)
    tot = defaultdict(list)
    for (case, arm), rs in sorted(agg.items()):
        n = len(rs)
        avg = lambda k: sum(r[k] for r in rs) / n
        crit = sum(r["criteria_passed"] for r in rs) / max(1, sum(r["criteria_total"] for r in rs))
        print(f"{case:42} {arm:4} {sum(r['all_pass'] for r in rs):>2}/{n:<2} {100*crit:>5.0f}% "
              f"{avg('approaches'):>5.1f} {sum(r['nonobvious'] for r in rs):>5} {avg('quality'):>5.1f} "
              f"{avg('errors'):>4.1f} {sum(r['lean'] for r in rs):>4} {avg('commands'):>5.1f} {avg('output_tokens'):>6.0f}")
        tot[arm].extend(rs)
    print()
    for arm, rs in sorted(tot.items()):
        n = len(rs)
        crit = sum(r["criteria_passed"] for r in rs) / sum(r["criteria_total"] for r in rs)
        print(f"TOTAL {arm}: all-pass {sum(r['all_pass'] for r in rs)}/{n}, criteria {100*crit:.0f}%, "
              f"quality {sum(r['quality'] for r in rs)/n:.2f}, approaches {sum(r['approaches'] for r in rs)/n:.2f}")
    print()
    for (case, arm), rs in sorted(agg.items()):
        print(f"{case} {arm}: " + "; ".join(sorted(r["chosen"] for r in rs)))


if __name__ == "__main__":
    main()
