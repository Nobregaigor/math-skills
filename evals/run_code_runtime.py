#!/usr/bin/env python3
"""Execute language fixtures, a Lean certificate bridge, and a scoped benchmark.

Uses existing tools only. Native binaries live in a temporary directory. Results
are finite integration evidence, not verified source translation or a benchmark
of skill effectiveness. TypeScript executes with Node's native type stripping;
this runner does not claim static type checking.
"""

import argparse
import gc
import hashlib
import json
from pathlib import Path
import platform
import shutil
import statistics
import subprocess
import sys
import tempfile
import time
import tracemalloc

sys.path.insert(0, str(Path(__file__).resolve().parent))
from portable import portable  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
SOURCES = ROOT / "evals/runtime"


def candidate_from_json(text):
    value = json.loads(text)
    if not isinstance(value, dict) or type(value.get("candidate")) is not int:
        raise ValueError("producer must return an integer candidate in an object")
    return value["candidate"]


def scan(data, queries):
    return [key in data for key in queries]


def indexed(data, queries):
    index = set(data)
    return [key in index for key in queries]


def benchmark(n=20000, repeats=9):
    data = tuple(range(n))
    output = []
    for count in (1, 200):
        queries = tuple(n - 1 if i % 2 == 0 else -1 for i in range(count))
        expected = [i % 2 == 0 for i in range(count)]
        functions = {"scan": scan, "indexed": indexed}
        timings = {name: [] for name in functions}
        for function in functions.values():
            assert function(data, queries) == expected
        for trial in range(repeats):
            order = list(functions) if trial % 2 == 0 else list(reversed(functions))
            for name in order:
                gc.collect()
                start = time.perf_counter_ns()
                result = functions[name](data, queries)
                elapsed = time.perf_counter_ns() - start
                assert result == expected
                timings[name].append(elapsed / 1e6)
        peaks = {}
        for name, function in functions.items():
            gc.collect()
            tracemalloc.start()
            try:
                result = function(data, queries)
                _, peaks[name] = tracemalloc.get_traced_memory()
                assert result == expected
            finally:
                tracemalloc.stop()
        output.append({"n": n, "queries": count,
                       "query_rule": "alternate last-element hits and missing -1, starting with a hit",
                       "repeats": repeats, "raw_ms": timings,
                       "median_ms": {name: statistics.median(values) for name, values in timings.items()},
                       "peak_traced_python_bytes": peaks})
    return {"scope": "one local process; fixed integer membership workloads; no mutation",
            "included": "set construction and result list inside every indexed invocation",
            "excluded": "shared input/query construction, process startup, and external services",
            "method": "one warm-up each; alternating order; GC before timing; memory sampled separately",
            "memory_scope": "peak traced Python allocations during call, not RSS or cumulative allocated bytes",
            "workloads": output}


def execute(lean, report):
    def run(command, expected=0, stdin=None):
        result = subprocess.run(["rtk", "proxy", *map(str, command)], input=stdin,
                                capture_output=True, text=True, timeout=60)
        row = {"command": list(map(str, command)), "exit_code": result.returncode,
               "expected_exit_code": expected,
               "stdout": result.stdout, "stderr": result.stderr}
        report["commands"].append(row)
        if result.returncode != expected:
            raise RuntimeError(f"expected exit {expected}, got {result.returncode}: {command}")
        return result.stdout

    report["tools"] = {"python": sys.version, "platform": platform.platform(),
                       "rustc": run(["rustc", "--version"]).strip(),
                       "clang++": run(["clang++", "--version"]).strip(),
                       "node": run(["node", "--version"]).strip(),
                       "lean": run([lean, "--version"]).strip()}
    source = SOURCES / "CertificateBridge.lean"
    run([lean, "--trust=0", "--stdin"], stdin=source.read_text() +
        "\n#print axioms CertificateBridge.accepts_iff\n#print axioms CertificateBridge.accepted_sound\n")
    report["adapters"] = []
    with tempfile.TemporaryDirectory(prefix="math-code-runtime-") as directory:
        temporary = Path(directory)
        rust = temporary / "producer-rust"
        cpp = temporary / "producer-cpp"
        run(["rustc", "--edition=2021", "-O", SOURCES / "producer.rs", "-o", rust])
        run(["clang++", "-std=c++17", "-O2", "-fno-fast-math", "-ffp-contract=off",
             SOURCES / "producer.cpp", "-o", cpp])
        producers = {"python": [sys.executable, SOURCES / "producer.py"],
                     "rust": [rust], "cpp": [cpp], "typescript": ["node", SOURCES / "producer.ts"]}
        for language, command in producers.items():
            text = run(command)
            proposal = candidate_from_json(text)
            values = json.loads(text)
            assert values["increment"] == 0 and values["reassociated"] == [1, 0]
            if language == "typescript":
                assert values["converted"] == [0, 1]
            # The request comes from the caller, never from producer-supplied instance fields.
            accepted = run([lean, "--trust=0", "--run", source, "2", "6", str(proposal)])
            rejected = run([lean, "--trust=0", "--run", source, "2", "8", str(proposal)], expected=1)
            assert accepted.strip() == "accepted" and rejected.strip() == "rejected"
            report["adapters"].append({"language": language, "producer": values,
                                       "original_instance": [2, 6], "accepted": True,
                                       "changed_instance": [2, 8], "changed_rejected": True})
    run([lean, "--trust=0", "--run", source, "2", "6", "3.0"], expected=2)
    run([lean, "--trust=0", "--run", source, "2", "6"], expected=2)
    assert run([lean, "--trust=0", "--run", source, "0", "0", str(10**40)]).strip() == "accepted"
    report["benchmark"] = benchmark()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lean", default=shutil.which("lean"), help="Existing compatible Lean executable")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    if args.output.exists():
        parser.error("output exists; preserve the old run and choose a new file")
    if not args.lean:
        parser.error("Lean is unavailable; no installation is attempted")
    report = {"result": "inconclusive", "commands": [],
              "source_sha256": {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
                                for p in [*sorted(SOURCES.iterdir()), Path(__file__).resolve()] if p.is_file()},
              "scope": "four concrete adapters to a Lean checker; finite native probes; local benchmark"}
    try:
        execute(args.lean, report)
        report["result"] = "pass"
    except (OSError, ValueError, RuntimeError, AssertionError, subprocess.TimeoutExpired) as error:
        report["result"] = "fail"
        report["error"] = str(error)
    args.output.write_text(portable(json.dumps(report, indent=2)) + "\n")
    print(json.dumps({"result": report["result"], "output": str(args.output)}))
    return 0 if report["result"] == "pass" else 1


if __name__ == "__main__":
    raise SystemExit(main())
