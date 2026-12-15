"""Supplemental evidence must stay byte-bound and distinct from full proofs."""

import hashlib
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from build_coverage import verification_records


class VerificationTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.report = self.root / "evals/runs/check.md"
        self.report.parent.mkdir(parents=True)
        self.report.write_text("## proof-check\nExact subclaim and remaining scope.\n")
        self.proof = self.root / "evals/Proof.lean"
        self.proof.write_text("example : True := True.intro\n")
        self.row = dict(
            id="proof-check",
            kind="lean",
            result="pass",
            scope="partial-case",
            case_ids=["case-test"],
            entries=["math-prove"],
            checked="One exact lemma",
            remaining="The general case",
            tool="Lean",
            command="lean Proof.lean",
            exit_code=0,
            report="evals/runs/check.md",
            files={},
        )
        self.cases = [{"id": "case-test"}]

    def save(self, evidence=None):
        evidence = evidence or [self.report, self.proof]
        self.row["files"] = {
            str(p.relative_to(self.root)): hashlib.sha256(p.read_bytes()).hexdigest() for p in evidence
        }
        ledger = self.root / "evals/results/verification-results.json"
        ledger.parent.mkdir(exist_ok=True)
        ledger.write_text(json.dumps([self.row]))

    def test_partial_scope_is_retained_and_changed_source_rejected(self):
        self.save()
        self.assertEqual(verification_records(self.root, self.cases)[0]["scope"], "partial-case")
        self.proof.write_text("example : False := by contradiction\n")
        with self.assertRaisesRegex(ValueError, "digest mismatch"):
            verification_records(self.root, self.cases)

    def test_case_scope_and_failed_exit_cannot_masquerade_as_pass(self):
        for field, value, error in (
            ("case_ids", ["invented"], "scope/cases"),
            ("scope", "entry-smoke", "scope/cases"),
            ("exit_code", 1, "failed exit"),
        ):
            original = self.row[field]
            self.row[field] = value
            self.save()
            with self.assertRaisesRegex(ValueError, error):
                verification_records(self.root, self.cases)
            self.row[field] = original

    def test_harness_requires_native_completed_trace(self):
        trace = self.root / "evals/trace.jsonl"
        self.row.update(kind="harness", scope="entry-smoke")
        for content, valid in (("", False), ('{"type":"turn.failed"}\n', False), ('{"type":"turn.completed"}\n', True)):
            trace.write_text(content)
            self.save([self.report, trace])
            if valid:
                self.assertEqual(len(verification_records(self.root, self.cases)), 1)
            else:
                with self.assertRaisesRegex(ValueError, "successful turn"):
                    verification_records(self.root, self.cases)

    def test_report_section_and_digest_are_required(self):
        self.report.write_text("## other-check\nUnrelated evidence.\n")
        self.save()
        with self.assertRaisesRegex(ValueError, "lacks section"):
            verification_records(self.root, self.cases)

    def test_runtime_checks_bind_sources_and_expected_rejections(self):
        log = self.root / "evals/runtime.json"
        self.row.update(kind="runtime", scope="fixture-integration", execution_log="evals/runtime.json")
        data = {
            "result": "pass",
            "commands": [{"exit_code": 1, "expected_exit_code": 1}],
            "source_sha256": {"evals/Proof.lean": hashlib.sha256(self.proof.read_bytes()).hexdigest()},
        }
        log.write_text(json.dumps(data))
        self.save([self.report, self.proof, log])
        self.assertEqual(verification_records(self.root, self.cases)[0]["scope"], "fixture-integration")
        data["commands"][0]["exit_code"] = 0
        log.write_text(json.dumps(data))
        self.save([self.report, self.proof, log])
        with self.assertRaisesRegex(ValueError, "successful checks"):
            verification_records(self.root, self.cases)
        data["commands"][0]["exit_code"] = 1
        data["source_sha256"]["evals/Proof.lean"] = "0" * 64
        log.write_text(json.dumps(data))
        self.save([self.report, self.proof, log])
        with self.assertRaisesRegex(ValueError, "source identity mismatch"):
            verification_records(self.root, self.cases)


if __name__ == "__main__":
    unittest.main()
