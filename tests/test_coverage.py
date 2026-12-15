"""Coverage integrity checks reject false routing, source, or evaluation claims."""

import copy
import hashlib
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))

from build_coverage import outputs, records, source_coverage, validate_records


class CoverageTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        method = self.root / "skills/math-prove/methods/test.md"
        reference = self.root / "skills/math-prove/references/test.md"
        method.parent.mkdir(parents=True)
        reference.parent.mkdir()
        method.write_text("[Choose this method](../references/test.md)\n", encoding="utf-8")
        reference.write_text("A scoped proof procedure.\n", encoding="utf-8")
        (self.root / "docs/coverage/inputs").mkdir(parents=True)
        inventory = {
            "skills": [
                {"snapshot": "math-skills-main", "path": "research-set-theory/SKILL.md", "sha256": "a"},
                {"snapshot": "math-skills-main", "path": "research-real-analysis/SKILL.md", "sha256": "b"},
            ]
        }
        (self.root / "docs/coverage/inputs/source-inventory.json").write_text(json.dumps(inventory), encoding="utf-8")
        ledger = [{"collection": "math-skills-main", "resource": "research-set-theory/SKILL.md", "sha256": "1" * 64}]
        (self.root / "docs/coverage/domain-source-evidence.json").write_text(json.dumps(ledger), encoding="utf-8")
        self.domains = [
            {
                "id": "sets",
                "title": "Sets",
                "entry": "math-prove",
                "method": "skills/math-prove/methods/test.md",
                "reference": "skills/math-prove/references/test.md",
                "scope": "One cardinal construction",
                "limits": "No forcing",
                "sources": [
                    {
                        "collection": "math-skills-main",
                        "skill": "research-set-theory",
                        "resources": ["research-set-theory/SKILL.md"],
                    }
                ],
                "evaluations": ["case-sets"],
            }
        ]
        self.cases = [
            {
                "id": "case-sets",
                "entry": "math-prove",
                "prompt": "Construct the stated map.",
                "references": ["skills/math-prove/references/test.md"],
                "assess": ["Checks both map laws"],
            }
        ]

    def test_prepared_case_is_not_execution_evidence(self):
        validate_records(self.root, self.domains, self.cases, [])
        rendered = outputs(self.root, self.domains, self.cases, [])
        matrix = rendered[self.root / "docs/coverage/domain-coverage.md"]
        self.assertIn("0 cases have recorded results", matrix)
        self.assertIn("case-sets: not run", matrix)

    def test_uncovered_source_remains_an_explicit_gap(self):
        rows = source_coverage(self.root, self.domains)
        self.assertEqual(len(rows), 2)
        self.assertEqual(rows[0]["disposition"], "scoped-domain")
        self.assertEqual(rows[1]["disposition"], "gap")
        self.assertEqual(rows[1]["guides"], [])

    def test_software_case_uses_existing_evidence_rules(self):
        cases = copy.deepcopy(self.cases)
        cases[0]["entry"] = "math-code"
        validate_records(self.root, self.domains, cases, [])
        matrix = outputs(self.root, self.domains, cases, [])[self.root / "docs/coverage/domain-coverage.md"]
        self.assertIn("Software connection evaluations", matrix)
        self.assertIn("| case-sets |", matrix)
        self.assertIn("not run", matrix)
        cases[0]["references"].append("skills/math-code/references/missing.md")
        with self.assertRaisesRegex(ValueError, "missing or escaping"):
            validate_records(self.root, self.domains, cases, [])

    def test_navigation_cases_stay_separate_from_software_case_results(self):
        cases = copy.deepcopy(self.cases)
        cases[0].update(id="graph-case-sets", entry="math-code")
        domains = copy.deepcopy(self.domains)
        domains[0]["evaluations"] = ["graph-case-sets"]
        validate_records(self.root, domains, cases, [])
        matrix = outputs(self.root, domains, cases, [])[self.root / "docs/coverage/domain-coverage.md"]
        self.assertIn("Cross-skill navigation evaluations", matrix)
        self.assertNotIn("Software connection evaluations", matrix)
        self.assertIn("| graph-case-sets |", matrix)
        self.assertIn("not run", matrix)

    def test_method_cannot_claim_an_unlinked_leaf(self):
        (self.root / self.domains[0]["method"]).write_text("No selected leaf.\n", encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "directly select"):
            validate_records(self.root, self.domains, self.cases, [])

    def test_unknown_source_and_duplicate_cases_rejected(self):
        invalid = copy.deepcopy(self.domains)
        invalid[0]["sources"][0]["skill"] = "invented-source"
        with self.assertRaisesRegex(ValueError, "unknown source"):
            validate_records(self.root, invalid, self.cases, [])
        with self.assertRaisesRegex(ValueError, "duplicate case"):
            validate_records(self.root, self.domains, self.cases * 2, [])

    def test_recorded_result_requires_actual_artifact(self):
        result = [
            {
                "case_id": "case-sets",
                "result": "pass",
                "verification": "deductive-review",
                "artifact": "evals/missing.md",
            }
        ]
        with self.assertRaisesRegex(ValueError, "missing or escaping"):
            validate_records(self.root, self.domains, self.cases, result)
        result[0]["artifact"] = self.domains[0]["reference"]
        result[0]["case_id"] = "invented-case"
        with self.assertRaisesRegex(ValueError, "invalid result"):
            validate_records(self.root, self.domains, self.cases, result)

    def test_source_resource_requires_owned_digest_evidence(self):
        invalid = copy.deepcopy(self.domains)
        invalid[0]["sources"][0]["resources"] = ["research-set-theory/nonexistent.md"]
        with self.assertRaisesRegex(ValueError, "lacks recorded evidence"):
            validate_records(self.root, invalid, self.cases, [])
        invalid[0]["sources"][0]["resources"] = ["another-skill/SKILL.md"]
        with self.assertRaisesRegex(ValueError, "outside source skill"):
            validate_records(self.root, invalid, self.cases, [])

    def test_passing_result_is_bound_to_case_and_run_bytes(self):
        artifact = self.root / "README.md"
        artifact.write_text("## case-sets\nA supposed answer.\n", encoding="utf-8")
        result = [
            {
                "case_id": "case-sets",
                "result": "pass",
                "verification": "deductive-review",
                "assessment": "Both inverse laws checked.",
                "artifact": "README.md",
                "artifact_sha256": hashlib.sha256(artifact.read_bytes()).hexdigest(),
            }
        ]
        with self.assertRaisesRegex(ValueError, "dedicated evaluation run"):
            validate_records(self.root, self.domains, self.cases, result)
        run = self.root / "evals/runs/sets.md"
        run.parent.mkdir(parents=True)
        run.write_text("## case-other\nAn unrelated answer.\n", encoding="utf-8")
        result[0]["artifact"] = "evals/runs/sets.md"
        result[0]["artifact_sha256"] = hashlib.sha256(run.read_bytes()).hexdigest()
        with self.assertRaisesRegex(ValueError, "no case response"):
            validate_records(self.root, self.domains, self.cases, result)
        run.write_text("## case-sets\nA checked construction with both inverse laws.\n", encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "digest mismatch"):
            validate_records(self.root, self.domains, self.cases, result)
        result[0]["artifact_sha256"] = hashlib.sha256(run.read_bytes()).hexdigest()
        validate_records(self.root, self.domains, self.cases, result)

    def test_real_registry_and_generated_matrices(self):
        root = Path(__file__).resolve().parents[1]
        domains, cases, results = records(root)
        validate_records(root, domains, cases, results)
        for path, content in outputs(root, domains, cases, results).items():
            self.assertTrue(path.exists(), f"Run build_coverage.py: {path}")
            self.assertEqual(path.read_text(encoding="utf-8"), content)


if __name__ == "__main__":
    unittest.main()
