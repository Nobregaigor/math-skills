#!/usr/bin/env python3
"""Validate domain/source/evaluation records and render the coverage matrices.

The docs/coverage/inputs/domain-*.json files are authored scope records. Evaluation results are
separate evidence, never inferred from the existence of a prompt or guide.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ENTRIES = {
    "math",
    "math-solve",
    "math-prove",
    "math-algorithms",
    "math-compute",
    "math-formalize",
    "math-code",
    "math-explain",
}
LINK = re.compile(r"\[[^\]]*\]\(([^\s)]+)\)")

# These mappings describe retained workflow guidance, not full domain migration.
WORKFLOWS = {
    "skills/math-solve/methods/formulate.md": "formulate-math-problem build-math-definitions manage-math-research generate-math-conjectures generalize-math-results",
    "skills/math-solve/methods/review.md": "review-math-proofs check-math-equivalence compare-math-theorems review-mathematical-manuscripts",
    "skills/math-solve/methods/counterexample.md": "find-math-counterexamples",
    "skills/math-solve/methods/literature.md": "survey-math-literature",
    "skills/math-prove/methods/construct.md": "construct-math-proofs discover-math-invariants",
    "skills/math-prove/methods/bounds.md": "find-sharp-math-bounds prove-with-duality prove-with-energy-methods prove-with-fixed-points prove-with-probabilistic-method",
    "skills/math-compute/methods/experiment.md": "conduct-computational-math-experiments design-math-experiments run-math-python compute-high-precision",
    "skills/math-compute/methods/model.md": "build-mathematical-models validate-mathematical-models analyze-model-identifiability analyze-model-sensitivity quantify-model-uncertainty select-identifying-measurements nondimensionalize-models",
    "skills/math-algorithms/references/certificates.md": "certify-math-computations design-computer-assisted-proofs verify-proof-certificates",
    "skills/math-formalize/methods/lean.md": "prove-with-lean4 lean-proof lean-proof-patterns lean-workflow setup-lean4-projects",
    "skills/math-formalize/references/discovery-and-repair.md": "debug-lean4-proofs search-mathlib lean-search-discovery",
    "skills/math-formalize/references/project-structure.md": "analyze-lean4-code improve-lean4-code check-lean4-idiomaticity lean-project-architecture lean-naming-style mathlib-review",
    "skills/math-formalize/references/elaboration-and-regressions.md": "test-lean4-code lean-elaboration-test",
}
EXCLUDED = {
    "lean-public-release": "Publication and release operations are outside mathematical solving.",
    "lean-pr": "Compiler contribution and external collaboration are separate tasks.",
    "mathlib-pr": "Upstream contribution workflow is not a domain-solving procedure.",
    "nightly-testing": "Nightly integration infrastructure is not bundled.",
    "lean-setup": "Compiler-source build/global toolchain setup is not bundled.",
    "contribute-to-mathlib": "Upstream contribution procedures remain project-specific.",
    "migrate-lean4-projects": "Coordinated dependency migration is outside this expansion.",
    "metaprogram-lean4": "Custom elaborator implementation is not supplied; audit guidance only.",
    "teach-mathematics": "Pedagogical delivery is outside the solving scope.",
    "design-math-exercises": "Exercise authoring is outside the solving scope.",
    "write-mathematical-papers": "Manuscript production is outside the domain layer.",
    "visualize-math-results": "Artifact visualization has no dedicated implementation here.",
    "build-math-evaluation-sets": "Evaluation data practices inform this repo; the source helper is not ported.",
    "evaluate-math-agents": "Matched benchmark runner is not implemented; prepared and observed cases stay separate.",
}


def read_json(path: Path):
    return json.loads(path.read_text(encoding="utf-8"))


def local_file(root: Path, value: str) -> Path:
    path = (root / value).resolve()
    if not path.is_relative_to(root.resolve()) or not path.is_file():
        raise ValueError(f"missing or escaping local file: {value}")
    return path


def records(root: Path) -> tuple[list[dict], list[dict], list[dict]]:
    domains = [row for path in sorted((root / "docs/coverage/inputs").glob("domain-*.json")) for row in read_json(path)]
    cases = [row for path in sorted((root / "evals/cases").glob("domain-*.json")) for row in read_json(path)]
    results_path = root / "evals/results/domain-results.json"
    results = read_json(results_path) if results_path.exists() else []
    return domains, cases, results


def verification_records(root: Path, cases: list[dict]) -> list[dict]:
    """Bind additional checks to retained bytes without upgrading their scope."""
    path = root / "evals/results/verification-results.json"
    rows = read_json(path) if path.exists() else []
    known_cases = {c["id"] for c in cases}
    seen = set()
    for row in rows:
        identity = row["id"]
        if identity in seen or not re.fullmatch(r"[a-z0-9-]+", identity):
            raise ValueError(f"invalid or duplicate verification ID: {identity}")
        seen.add(identity)
        if row["kind"] not in {"lean", "harness", "runtime"} or row["result"] not in {"pass", "fail", "inconclusive"}:
            raise ValueError(f"invalid verification kind/result: {identity}")
        scopes = {
            "lean": {"full-case", "partial-case"},
            "harness": {"entry-smoke"},
            "runtime": {"fixture-integration"},
        }[row["kind"]]
        if row["scope"] not in scopes or not set(row["case_ids"]) <= known_cases:
            raise ValueError(f"invalid verification scope/cases: {identity}")
        if not row["entries"] or not set(row["entries"]) <= ENTRIES:
            raise ValueError(f"invalid verification entries: {identity}")
        if row["kind"] == "lean" and not row["case_ids"]:
            raise ValueError(f"Lean verification needs a case: {identity}")
        if any(not row[key].strip() for key in ("checked", "remaining", "tool", "command")):
            raise ValueError(f"missing verification description: {identity}")
        if row["result"] == "pass" and row["exit_code"] != 0:
            raise ValueError(f"passing verification has failed exit: {identity}")
        report = local_file(root, row["report"])
        if report.parent != (root / "evals/runs").resolve() or report.suffix != ".md":
            raise ValueError(f"verification report must be a dedicated run: {identity}")
        if not re.search(r"^## " + re.escape(identity) + r"\s*$", report.read_text(encoding="utf-8"), re.M):
            raise ValueError(f"verification report lacks section: {identity}")
        if row["report"] not in row["files"]:
            raise ValueError(f"verification report is not digest-bound: {identity}")
        suffix = {"lean": ".lean", "harness": ".jsonl", "runtime": ".json"}[row["kind"]]
        if not any(name.endswith(suffix) for name in row["files"]):
            raise ValueError(f"verification lacks {suffix} evidence: {identity}")
        for name, digest in row["files"].items():
            artifact = local_file(root, name)
            if not artifact.is_relative_to((root / "evals").resolve()):
                raise ValueError(f"verification evidence outside evals: {name}")
            if hashlib.sha256(artifact.read_bytes()).hexdigest() != digest:
                raise ValueError(f"verification evidence digest mismatch: {name}")
        if row["kind"] == "harness" and row["result"] == "pass":
            events = [
                json.loads(line)
                for name in row["files"]
                if name.endswith(".jsonl")
                for line in local_file(root, name).read_text(encoding="utf-8").splitlines()
                if line.strip()
            ]
            kinds = {event.get("type") for event in events}
            if "turn.completed" not in kinds or kinds & {"turn.failed", "error"}:
                raise ValueError(f"harness verification has no successful turn: {identity}")
        if row["kind"] == "runtime":
            log_name = row.get("execution_log")
            if log_name not in row["files"]:
                raise ValueError(f"runtime execution log is not digest-bound: {identity}")
            log = read_json(local_file(root, log_name))
            if row["result"] == "pass" and (
                log.get("result") != "pass"
                or not log.get("commands")
                or any(command["exit_code"] != command["expected_exit_code"] for command in log["commands"])
            ):
                raise ValueError(f"runtime verification lacks successful checks: {identity}")
            if not log.get("source_sha256"):
                raise ValueError(f"runtime verification lacks source identity: {identity}")
            for name, digest in log["source_sha256"].items():
                if row["files"].get(name) != digest:
                    raise ValueError(f"runtime source identity mismatch: {name}")
    return rows


def validate_records(
    root: Path, domains: list[dict], cases: list[dict], results: list[dict], evidence: list[dict] | None = None
) -> None:
    sources = read_json(root / "docs/coverage/inputs/source-inventory.json")["skills"]
    known = {(r["snapshot"], Path(r["path"]).parent.name): Path(r["path"]).parent for r in sources}
    if evidence is None:
        evidence = read_json(root / "docs/coverage/domain-source-evidence.json")
    ledger = {(r["collection"], r["resource"]): r["sha256"] for r in evidence}
    if len(ledger) != len(evidence) or any(not re.fullmatch(r"[0-9a-f]{64}", digest) for digest in ledger.values()):
        raise ValueError("invalid or duplicate source resource digests")
    for name, rows, key in (("domain", domains, "id"), ("case", cases, "id"), ("result", results, "case_id")):
        values = [r[key] for r in rows]
        if len(values) != len(set(values)):
            raise ValueError(f"duplicate {name} IDs")
    case_map = {c["id"]: c for c in cases}
    for case in cases:
        if case["entry"] not in ENTRIES or not case["prompt"].strip() or not case["assess"]:
            raise ValueError(f"invalid evaluation: {case['id']}")
        for target in case["references"]:
            local_file(root, target)
    for row in domains:
        if row["entry"] not in ENTRIES or not row["scope"].strip() or not row["limits"].strip():
            raise ValueError(f"invalid scope: {row['id']}")
        method = local_file(root, row["method"])
        reference = local_file(root, row["reference"])
        expected = (root / "skills" / row["entry"]).resolve()
        if method.parent != expected / "methods" or reference.parent != expected / "references":
            raise ValueError(f"invalid hierarchy: {row['id']}")
        links = {
            (method.parent / value.split("#")[0]).resolve()
            for value in LINK.findall(method.read_text(encoding="utf-8"))
            if not value.startswith(("https:", "http:", "#"))
        }
        if reference.resolve() not in links:
            raise ValueError(f"method does not directly select reference: {row['id']}")
        if not row["sources"] or not row["evaluations"]:
            raise ValueError(f"missing source or evaluation: {row['id']}")
        for source in row["sources"]:
            identity = (source["collection"], source["skill"])
            if identity not in known or not source["resources"]:
                raise ValueError(f"unknown source: {row['id']} {source}")
            for resource in source["resources"]:
                if Path(resource).is_absolute() or ".." in Path(resource).parts:
                    raise ValueError(f"nonrelative source resource: {resource}")
                if not Path(resource).is_relative_to(known[identity]):
                    raise ValueError(f"resource outside source skill: {resource}")
                if (source["collection"], resource) not in ledger:
                    raise ValueError(f"source resource lacks recorded evidence: {resource}")
        for case_id in row["evaluations"]:
            if case_id not in case_map or row["reference"] not in case_map[case_id]["references"]:
                raise ValueError(f"missing/mismatched evaluation {case_id} for {row['id']}")
    for result in results:
        if result["case_id"] not in case_map or result["result"] not in {"pass", "fail", "inconclusive"}:
            raise ValueError(f"invalid result: {result}")
        artifact = local_file(root, result["artifact"])
        if artifact.parent != (root / "evals/runs").resolve() or artifact.suffix != ".md":
            raise ValueError(f"result artifact must be a dedicated evaluation run: {result['case_id']}")
        if hashlib.sha256(artifact.read_bytes()).hexdigest() != result.get("artifact_sha256"):
            raise ValueError(f"result artifact digest mismatch: {result['case_id']}")
        text = artifact.read_text(encoding="utf-8")
        section = re.search(r"^## " + re.escape(result["case_id"]) + r"\s*$", text, re.M)
        if section is None or not text[section.end() :].split("\n## ", 1)[0].strip():
            raise ValueError(f"result artifact has no case response: {result['case_id']}")
        if not result["verification"].strip():
            raise ValueError(f"missing verification mode: {result['case_id']}")
        if not result.get("assessment", "").strip():
            raise ValueError(f"missing mathematical assessment: {result['case_id']}")
    verification_records(root, cases)


def source_coverage(root: Path, domains: list[dict]) -> list[dict]:
    output = []
    for original in read_json(root / "docs/coverage/inputs/source-inventory.json")["skills"]:
        collection, path = original["snapshot"], original["path"]
        skill = Path(path).parent.name
        matches = [
            d for d in domains if any(s["collection"] == collection and s["skill"] == skill for s in d["sources"])
        ]
        targets = sorted({d["reference"] for d in matches})
        if matches:
            disposition, note = "scoped-domain", "Specific methods retained; see each domain row for limits."
        elif skill in EXCLUDED:
            disposition, note = "not-ported", EXCLUDED[skill]
        else:
            targets = [p for p, names in WORKFLOWS.items() if skill in names.split()]
            disposition = "workflow" if targets else "gap"
            note = (
                "Shared workflow retained; not a dedicated domain implementation."
                if targets
                else "No specific migrated method is claimed."
            )
        for target in targets:
            local_file(root, target)
        output.append(
            {
                "collection": collection,
                "source": path,
                "source_sha256": original["sha256"],
                "disposition": disposition,
                "guides": targets,
                "note": note,
            }
        )
    return output


def cell(value: str) -> str:
    return value.replace("|", "\\|").replace("\n", " ")


def outputs(root: Path, domains: list[dict], cases: list[dict], results: list[dict]) -> dict[Path, str]:
    source_rows = source_coverage(root, domains)
    result_map = {r["case_id"]: r for r in results}
    verifications = verification_records(root, cases)

    def verification_cell(kind: str, case_ids: list[str], entry: str) -> str:
        selected = [
            v
            for v in verifications
            if v["kind"] == kind
            and (bool(set(v["case_ids"]) & set(case_ids)) if kind == "lean" else entry in v["entries"])
        ]
        return (
            "; ".join(
                f"[{v['id']}](../../{v['report']}#{v['id']}): {v['result']}, {v['scope']} — {v['checked']}"
                for v in selected
            )
            or "Not checked"
        )

    lines = [
        "# Domain coverage matrix",
        "",
        "Generated by `python3 scripts/build_coverage.py` from the authored `inputs/domain-*.json` records.",
        "",
        "A scoped guide is implemented guidance, not validation of an entire field. A prepared prompt is not a completed evaluation.",
        "",
        f"{len(ENTRIES)} installed entries (only math is implicitly discoverable in Codex); {len(domains)} expanded domain leaves; {len(cases)} evaluation cases prepared; {len(results)} cases have recorded results.",
        "",
        f"Supplemental evidence: {sum(v['kind'] == 'lean' for v in verifications)} scoped Lean records; {sum(v['kind'] == 'harness' for v in verifications)} live entry runs; {sum(v['kind'] == 'runtime' for v in verifications)} runtime integration records. Unchecked and partial obligations remain explicit.",
        "",
        "Lean subclaims retain their exact scope; a passing partial check does not formally close the original case. Live entry smoke tests establish the observed entry behavior, not every domain below it.",
        "",
        "| Domain | Direct method → leaf | Implemented scope | Evaluation evidence | Lean evidence | Live entry evidence | Remaining scope |",
        "| --- | --- | --- | --- | --- | --- | --- |",
    ]
    for d in sorted(domains, key=lambda x: (x["entry"], x["title"])):
        evidence = "; ".join(
            f"{case_id}: {result_map[case_id]['result']} ({result_map[case_id]['verification']})"
            if case_id in result_map
            else f"{case_id}: not run"
            for case_id in d["evaluations"]
        )
        route = (
            f"[{Path(d['method']).stem}](../../{d['method']}) → [{Path(d['reference']).stem}](../../{d['reference']})"
        )
        lines.append(
            "| "
            + " | ".join(
                map(
                    cell,
                    (
                        d["title"],
                        route,
                        d["scope"],
                        evidence,
                        verification_cell("lean", d["evaluations"], d["entry"]),
                        verification_cell("harness", d["evaluations"], d["entry"]),
                        d["limits"],
                    ),
                )
            )
            + " |"
        )
    groups = [
        (
            "Software connection evaluations",
            [case for case in cases if case["entry"] == "math-code" and not case["id"].startswith("graph-")],
            "These original cases assess software reasoning; they do not claim migration of additional source domains.",
        ),
        (
            "Cross-skill navigation evaluations",
            [case for case in cases if case["id"].startswith("graph-")],
            "These cases start inside methods across all six entries and assess conditional handoffs and returned evidence.",
        ),
    ]
    for title, selected_cases, description in groups:
        if not selected_cases:
            continue
        lines += [
            "",
            f"## {title}",
            "",
            description,
            "",
            "| Case | Selected resources | Evaluation evidence |",
            "| --- | --- | --- |",
        ]
        for case in selected_cases:
            result = result_map.get(case["id"])
            status = f"{result['result']} ({result['verification']})" if result else "not run"
            resources = ", ".join(f"[{Path(p).stem}](../../{p})" for p in case["references"])
            evidence = f"[{status}](../../{result['artifact']}#{case['id']})" if result else status
            lines.append("| " + " | ".join(map(cell, (case["id"], resources, evidence))) + " |")
    counts = Counter(r["disposition"] for r in source_rows)
    lines += [
        "",
        "## Source accounting",
        "",
        f"All {len(source_rows)} source entry points are accounted for: "
        + ", ".join(f"{n} {label}" for label, n in sorted(counts.items()))
        + ".",
        "",
        "See [source mapping](source-coverage.md) for every source entry, and the authored JSON records for exact supporting-resource locators.",
        "",
        "`scoped-domain` means a named method was developed within explicit limits. `workflow` means shared process guidance. `not-ported` is a deliberate scope exclusion. `gap` is an uncovered source capability.",
        "",
        "Evaluation results are acceptance checks with their stated verification mode; they are not a baseline comparison or a general performance estimate.",
        "",
        "## Entry verification",
        "",
        "| Entry | Live harness evidence |",
        "| --- | --- |",
    ]
    lines += [f"| {entry} | {verification_cell('harness', [], entry)} |" for entry in sorted(ENTRIES)]
    runtime_rows = [v for v in verifications if v["kind"] == "runtime"]
    if runtime_rows:
        lines += [
            "",
            "## Runtime integration and measurement",
            "",
            "These are concrete fixture checks and local workload measurements, not general source translation or skill-effectiveness benchmarks.",
            "",
            "| Record | Result and scope | Checked | Remaining |",
            "| --- | --- | --- | --- |",
        ]
        for row in runtime_rows:
            lines.append(
                "| "
                + " | ".join(
                    map(
                        cell,
                        (
                            f"[{row['id']}](../../{row['report']}#{row['id']})",
                            f"{row['result']}, {row['scope']}",
                            row["checked"],
                            row["remaining"],
                        ),
                    )
                )
                + " |"
            )
    lines += (
        [
            "",
            "See [verification results](../../evals/results/verification-results.json) for digest-bound proof sources, command logs, exact scope and remaining obligations.",
            "",
        ]
        if verifications
        else [""]
    )
    source_lines = [
        "# Source-entry coverage",
        "",
        "Generated from the inspected snapshot inventory and scoped domain records. Snapshot hashes identify local inputs, not upstream commits.",
        "",
        "| Collection | Source entry | Disposition | Local guides / scope note |",
        "| --- | --- | --- | --- |",
    ]
    for row in source_rows:
        guides = ", ".join(f"[{Path(p).stem}](../../{p})" for p in row["guides"])
        source_lines.append(
            "| "
            + " | ".join(
                map(
                    cell,
                    (
                        row["collection"],
                        row["source"],
                        row["disposition"],
                        (guides + "; " if guides else "") + row["note"],
                    ),
                )
            )
            + " |"
        )
    encoded = "[\n" + ",\n".join("  " + json.dumps(row, ensure_ascii=False) for row in source_rows) + "\n]\n"
    return {
        root / "docs/coverage/domain-coverage.md": "\n".join(lines),
        root / "docs/coverage/source-coverage.md": "\n".join(source_lines) + "\n",
        root / "docs/coverage/source-coverage.json": encoded,
    }


def source_evidence(root: Path, domains: list[dict], source_root: Path) -> str:
    for original in read_json(root / "docs/coverage/inputs/source-inventory.json")["skills"]:
        path = local_file(source_root, f"{original['snapshot']}/{original['path']}")
        if hashlib.sha256(path.read_bytes()).hexdigest() != original["sha256"]:
            raise ValueError(f"source entry differs from inspected snapshot: {original['snapshot']}/{original['path']}")
    resources = sorted({(s["collection"], p) for d in domains for s in d["sources"] for p in s["resources"]})
    rows = []
    for collection, resource in resources:
        path = local_file(source_root, f"{collection}/{resource}")
        rows.append(
            {"collection": collection, "resource": resource, "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}
        )
    return "[\n" + ",\n".join("  " + json.dumps(row) for row in rows) + "\n]\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--check", action="store_true", help="Validate and reject stale generated matrices without writing"
    )
    parser.add_argument(
        "--sources-root",
        type=Path,
        help="Parent of the three supplied snapshots; optionally record/check resource digests",
    )
    args = parser.parse_args()
    try:
        domains, cases, results = records(ROOT)
        evidence_text = source_evidence(ROOT, domains, args.sources_root) if args.sources_root else None
        validate_records(ROOT, domains, cases, results, json.loads(evidence_text) if evidence_text else None)
        generated = outputs(ROOT, domains, cases, results)
        if evidence_text is not None:
            generated[ROOT / "docs/coverage/domain-source-evidence.json"] = evidence_text
        for path, content in generated.items():
            if args.check:
                if not path.exists() or path.read_text(encoding="utf-8") != content:
                    raise ValueError(f"stale or missing generated file: {path.relative_to(ROOT)}")
            else:
                path.write_text(content, encoding="utf-8")
        print(f"Coverage valid: {len(domains)} domain leaves, {len(cases)} cases, {len(results)} recorded results.")
    except (OSError, ValueError, KeyError, TypeError) as error:
        print(f"ERROR: {error}")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
