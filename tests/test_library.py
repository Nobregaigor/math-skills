"""Check the real library's discovery surface and navigable resource graph."""

import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))

from build_coverage import ENTRIES
from install_skills import install
from validate_skills import _markdown, validate

ROOT = Path(__file__).resolve().parents[1] / "skills"


def reachable(graph, start, excluded=frozenset()):
    pending = [start]
    reached = set()
    while pending:
        path = pending.pop()
        if path in reached or path in excluded:
            continue
        reached.add(path)
        pending.extend(graph.get(path, set()) - reached)
    return reached


class LibraryTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.graph = {}
        errors = []
        for path in ROOT.rglob("*.md"):
            cls.graph[path.resolve()] = _markdown(path, path.read_text(encoding="utf-8"), ROOT, errors)
        if errors:
            raise AssertionError(errors)

    def test_eight_installed_entries(self):
        self.assertEqual({p.parent.name for p in ROOT.rglob("SKILL.md")}, ENTRIES)
        self.assertEqual(len(list(ROOT.rglob("SKILL.md"))), 8)
        self.assertEqual(validate(ROOT), [])

    def test_only_math_allows_implicit_invocation(self):
        for name in ENTRIES:
            with self.subTest(entry=name):
                policy = (ROOT / name / "agents/openai.yaml").read_text(encoding="utf-8")
                expected = "true" if name == "math" else "false"
                self.assertEqual(policy, f"policy:\n  allow_implicit_invocation: {expected}\n")
                frontmatter = (ROOT / name / "SKILL.md").read_text(encoding="utf-8").split("---")[1]
                # Claude Code ignores agents/openai.yaml; its equivalent lives in frontmatter.
                self.assertEqual("\ndisable-model-invocation: true\n" in frontmatter, name != "math")

    def test_every_guide_and_asset_is_reachable_from_math(self):
        reached = reachable(self.graph, (ROOT / "math/SKILL.md").resolve())
        metadata = {ROOT / name / "agents/openai.yaml" for name in ENTRIES}
        resources = {p.resolve() for p in ROOT.rglob("*") if p.is_file() and p not in metadata}
        self.assertEqual(resources - reached, set(), "Resource has no context pointer from an entry")

    def test_workflow_entries_can_reach_each_other_without_shared_support_hubs(self):
        entries = {(ROOT / name / "SKILL.md").resolve() for name in ENTRIES - {"math"}}
        excluded = {(ROOT / "math-solve/references" / name).resolve() for name in ("contract.md", "provenance.md")}
        for entry in entries:
            with self.subTest(entry=entry.parent.name):
                self.assertLessEqual(entries, reachable(self.graph, entry, excluded))

    def test_obligation_boundaries_have_direct_routes(self):
        routes = {
            "math-solve/methods/formulate.md": ["math-code/methods/explore.md"],
            "math-solve/methods/review.md": ["math-code/methods/verify.md", "math-code/methods/optimize.md"],
            "math-solve/methods/counterexample.md": ["math-code/methods/debug.md"],
            "math-prove/methods/construct.md": ["math-code/methods/verify.md", "math-formalize/SKILL.md"],
            "math-prove/methods/bounds.md": ["math-code/methods/optimize.md"],
            "math-algorithms/methods/design.md": ["math-code/methods/explore.md", "math-code/methods/verify.md"],
            "math-algorithms/methods/analyze.md": ["math-code/methods/optimize.md"],
            "math-algorithms/methods/verify.md": ["math-code/methods/debug.md"],
            "math-algorithms/references/certificates.md": ["math-code/methods/verify.md"],
            "math-compute/methods/experiment.md": ["math-code/references/measurement.md", "math-code/methods/debug.md"],
            "math-compute/methods/model.md": ["math-code/methods/explore.md", "math-code/methods/verify.md"],
            "math-formalize/methods/lean.md": ["math-code/methods/verify.md", "math-algorithms/methods/verify.md"],
            "math-formalize/methods/existing-prover.md": [
                "math-code/methods/verify.md",
                "math-prove/methods/construct.md",
            ],
            "math-code/methods/explore.md": ["math-algorithms/methods/design.md", "math-compute/methods/experiment.md"],
            "math-code/methods/verify.md": ["math-algorithms/references/certificates.md", "math-formalize/SKILL.md"],
            "math-code/methods/debug.md": ["math-solve/methods/counterexample.md"],
            "math-code/methods/optimize.md": ["math-algorithms/methods/analyze.md", "math-code/methods/verify.md"],
        }
        for source, destinations in routes.items():
            for destination in destinations:
                with self.subTest(source=source, destination=destination):
                    self.assertIn((ROOT / destination).resolve(), self.graph[(ROOT / source).resolve()])

    def test_three_hierarchy_levels(self):
        for path in ROOT.rglob("*"):
            if not path.is_file():
                continue
            parts = path.relative_to(ROOT).parts
            if path.name == "SKILL.md":
                self.assertEqual(len(parts), 2)
            else:
                self.assertEqual(len(parts), 3, f"Unexpected extra hierarchy level: {path}")
                if parts[1] == "agents":
                    self.assertEqual(parts[2], "openai.yaml")
                else:
                    self.assertIn(parts[1], {"methods", "references", "assets"})

    def test_complete_bundle_installs_with_software_links(self):
        with tempfile.TemporaryDirectory() as directory:
            destination = Path(directory) / "skills"
            install(ROOT, destination)
            self.assertEqual(validate(destination), [])
            self.assertEqual({p.parent.name for p in destination.glob("*/SKILL.md")}, ENTRIES)
            for path in ROOT.rglob("*"):
                if path.is_file():
                    self.assertEqual(path.read_bytes(), (destination / path.relative_to(ROOT)).read_bytes())


if __name__ == "__main__":
    unittest.main()
