"""Packaging checks use generated miniature bundles, never live harness folders."""

from __future__ import annotations

import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))

from install_skills import install
from validate_skills import validate


def make_bundle(root: Path) -> None:
    for name in ("math-core", "math-proof"):
        skill = root / name
        skill.mkdir(parents=True)
        (skill / "SKILL.md").write_text(
            "---\n"
            + f"name: {name}\ndescription: {json.dumps('Solve a precise test problem.')}\n---\n\n"
            + "[Shared reference](../math-core/references/contract.md)\n",
            encoding="utf-8",
        )
    agents = root / "math-proof/agents"
    agents.mkdir()
    (agents / "openai.yaml").write_text("policy:\n  allow_implicit_invocation: false\n", encoding="utf-8")
    reference = root / "math-core/references/contract.md"
    reference.parent.mkdir()
    reference.write_text("# Contract\n\nState inputs and the promised property.\n", encoding="utf-8")


class PackagingTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        self.source = self.root / "source"
        self.destination = self.root / "harness/skills"
        make_bundle(self.source)

    def test_relocation_preserves_all_resources_and_sibling_links(self) -> None:
        self.assertEqual(validate(self.source), [])
        install(self.source, self.destination)
        shutil.rmtree(self.source)
        self.assertEqual(validate(self.destination), [])
        self.assertTrue((self.destination / "math-core/references/contract.md").is_file())

    def test_invocation_policy_requires_a_boolean(self) -> None:
        policy = self.source / "math-proof/agents/openai.yaml"
        for value in ('"false"', "no", "null", "false\n  allow_implicit_invocation: true"):
            with self.subTest(value=value):
                policy.write_text(f"policy:\n  allow_implicit_invocation: {value}\n", encoding="utf-8")
                self.assertIn("expected a boolean", "\n".join(validate(self.source)))

    def test_unlinked_metadata_outside_agents_is_rejected(self) -> None:
        misplaced = self.source / "math-core/openai.yaml"
        misplaced.write_text("policy:\n  allow_implicit_invocation: false\n", encoding="utf-8")
        self.assertIn("math-core/openai.yaml: resource is not reachable", "\n".join(validate(self.source)))

    def test_identical_install_is_idempotent(self) -> None:
        install(self.source, self.destination)
        before = {p.relative_to(self.destination): p.stat().st_mtime_ns for p in self.destination.rglob("*")}
        messages = install(self.source, self.destination)
        after = {p.relative_to(self.destination): p.stat().st_mtime_ns for p in self.destination.rglob("*")}
        self.assertEqual(before, after)
        self.assertTrue(all(message.startswith("Already identical:") for message in messages))

    def test_dry_run_has_no_side_effects(self) -> None:
        messages = install(self.source, self.destination, dry_run=True)
        self.assertEqual(len(messages), 2)
        self.assertFalse(self.destination.parent.exists())

    def test_collision_preserves_sentinel_and_installs_nothing(self) -> None:
        colliding = self.destination / "math-proof"
        colliding.mkdir(parents=True)
        sentinel = colliding / "keep.txt"
        sentinel.write_text("preserve", encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "collision"):
            install(self.source, self.destination)
        self.assertEqual(sentinel.read_text(), "preserve")
        self.assertFalse((self.destination / "math-core").exists())

    def test_broken_symlink_collision(self) -> None:
        self.destination.mkdir(parents=True)
        link = self.destination / "math-proof"
        link.symlink_to(self.root / "missing")
        with self.assertRaisesRegex(ValueError, "collision"):
            install(self.source, self.destination)
        self.assertTrue(link.is_symlink())
        self.assertFalse((self.destination / "math-core").exists())

    def test_overlap_rejected_in_both_directions(self) -> None:
        for destination in (self.source, self.source / "nested", self.root):
            with self.subTest(destination=destination), self.assertRaisesRegex(ValueError, "overlap"):
                install(self.source, destination)

    def test_dry_run_rejects_a_file_as_destination_parent(self) -> None:
        blocked = self.root / "blocked"
        blocked.write_text("preserve", encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "parent is not a directory"):
            install(self.source, blocked / "skills", dry_run=True)
        self.assertEqual(blocked.read_text(), "preserve")

    def test_copy_failure_rolls_back_new_paths_only(self) -> None:
        self.destination.mkdir(parents=True)
        sentinel = self.destination / "keep.txt"
        sentinel.write_text("preserve", encoding="utf-8")
        original_copy = shutil.copytree
        calls = 0

        def fail_second(source: Path, target: Path, *args: object, **kwargs: object) -> None:
            nonlocal calls
            if Path(source).parent == self.source.resolve():
                calls += 1
                if calls == 2:
                    (Path(target) / "partial.txt").write_text("partial", encoding="utf-8")
                    raise OSError("simulated copy error")
            original_copy(source, target, *args, **kwargs)

        with patch("install_skills.shutil.copytree", side_effect=fail_second):
            with self.assertRaisesRegex(OSError, "simulated"):
                install(self.source, self.destination)
        self.assertEqual(list(self.destination.iterdir()), [sentinel])
        self.assertEqual(sentinel.read_text(), "preserve")

    def test_copy_failure_removes_new_destination_parents(self) -> None:
        with patch("install_skills.shutil.copytree", side_effect=OSError("simulated")):
            with self.assertRaises(OSError):
                install(self.source, self.destination)
        self.assertFalse(self.destination.parent.exists())

    def test_bad_frontmatter_and_line_caps(self) -> None:
        skill = self.source / "math-proof/SKILL.md"
        skill.write_text("---\nname: different\ndescription: unquoted\n---\n" + "line\n" * 501, encoding="utf-8")
        errors = "\n".join(validate(self.source))
        self.assertIn("name must match", errors)
        self.assertIn("JSON-quoted", errors)
        self.assertIn("500-line cap", errors)

    def test_line_cap_also_covers_supporting_resources(self) -> None:
        resource = self.source / "math-proof/reference.md"
        resource.write_text("line\n" * 501, encoding="utf-8")
        self.assertIn("reference.md: 501 lines", "\n".join(validate(self.source)))

    def test_nested_entry_is_rejected(self) -> None:
        nested = self.source / "math-proof/methods/extra"
        nested.mkdir(parents=True)
        (nested / "SKILL.md").write_text(
            '---\nname: extra\ndescription: "An unintended entry."\n---\n', encoding="utf-8"
        )
        self.assertIn("extra discoverable skill", "\n".join(validate(self.source)))

    def test_unlinked_resources_rejected_and_navigation_cycles_allowed(self) -> None:
        reference = self.source / "math-core/references/extra.md"
        reference.write_text("[Contract](contract.md)\n", encoding="utf-8")
        self.assertIn("extra.md: resource is not reachable", "\n".join(validate(self.source)))
        contract = reference.with_name("contract.md")
        with contract.open("a", encoding="utf-8") as handle:
            handle.write("[Extra](extra.md)\n")
        self.assertEqual(validate(self.source), [])

    def test_fenced_example_link_does_not_make_a_resource_reachable(self) -> None:
        resource = self.source / "math-core/references/unused.md"
        resource.write_text("An unused guide.\n", encoding="utf-8")
        with (self.source / "math-core/SKILL.md").open("a", encoding="utf-8") as handle:
            handle.write("\n```text\n[Example](references/unused.md)\n```\n")
        self.assertIn("unused.md: resource is not reachable", "\n".join(validate(self.source)))

    def test_windows_device_names_are_rejected_with_extensions(self) -> None:
        for name in ("CON.md", "prn.txt", "AUX", "nul.json", "COM1.md", "LPT9.txt", "COM¹.md", "LPT².txt", "CON .md"):
            with self.subTest(name=name):
                resource = self.source / "math-proof" / name
                resource.write_text("Content\n", encoding="utf-8")
                self.assertIn("reserved device name", "\n".join(validate(self.source)))
                resource.unlink()

    def test_broken_and_escaping_links(self) -> None:
        skill = self.source / "math-proof/SKILL.md"
        with skill.open("a", encoding="utf-8") as handle:
            handle.write("[Missing](references/absent.md)\n[Outside](../../outside.md)\n")
        errors = "\n".join(validate(self.source))
        self.assertIn("broken link", errors)
        self.assertIn("escapes skills bundle", errors)

    def test_nonportable_resources_and_unclosed_fences(self) -> None:
        skill = self.source / "math-proof"
        (skill / "resource").symlink_to(self.root / "absent")
        (skill / "notes.md").write_text("```text\nunclosed\n", encoding="utf-8")
        errors = "\n".join(validate(self.source))
        self.assertIn("symlinks", errors)
        self.assertIn("unclosed code fence", errors)

    def test_script_syntax_scaffold_and_workstation_paths(self) -> None:
        skill = self.source / "math-proof"
        (skill / "bad.py").write_text("def broken(\n", encoding="utf-8")
        (skill / "notes.md").write_text("[TODO: replace]\n" + "/Users/" + "example/private\n", encoding="utf-8")
        errors = "\n".join(validate(self.source))
        self.assertIn("invalid Python", errors)
        self.assertIn("unfinished scaffold", errors)
        self.assertIn("workstation path", errors)


if __name__ == "__main__":
    unittest.main()
