import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "evals/tools"))
from portable import portable  # noqa: E402

WORKSTATION = re.compile(r"/Users/[A-Za-z]|/home/[A-Za-z]|/private/tmp|/var/folders|-(?:Users|home)-[A-Za-z]")
INTENTIONAL = {"evals/tools/portable.py", "tests/test_portable.py"}


class PortableTest(unittest.TestCase):
    def test_rewrites_repo_home_and_tmp(self):
        text = f"{ROOT}/skills {Path.home()}/.elan {tempfile.gettempdir()}/run"
        self.assertEqual(portable(text), "$REPO/skills ~/.elan $TMPDIR/run")

    def test_rewrites_slugged_home_directory_names(self):
        self.assertEqual(portable("$TMPDIR/s/-Users-someone--cache-run/x"), "$TMPDIR/s/$SLUG/x")

    def test_tracked_files_have_no_workstation_paths(self):
        listed = subprocess.run(["git", "ls-files"], cwd=ROOT, capture_output=True, text=True)
        if listed.returncode:
            self.skipTest("not a git checkout")
        leaks = []
        for name in set(listed.stdout.splitlines()) - INTENTIONAL:
            try:
                text = (ROOT / name).read_text(encoding="utf-8")
            except (UnicodeDecodeError, FileNotFoundError):
                continue
            leaks += [f"{name}:{n}" for n, line in enumerate(text.splitlines(), 1) if WORKSTATION.search(line)]
        self.assertEqual(leaks, [])


if __name__ == "__main__":
    unittest.main()
