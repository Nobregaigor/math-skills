"""Test adapter trust boundaries and benchmark semantics without native tools."""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "evals/tools"))
from run_code_runtime import candidate_from_json, indexed, scan


class CodeRuntimeTests(unittest.TestCase):
    def test_candidate_protocol_rejects_noninteger_and_malformed_data(self):
        self.assertEqual(candidate_from_json('{"candidate":3}'), 3)
        for text in ('null', '[]', '{}', '{"candidate":true}', '{"candidate":3.0}',
                     '{"candidate":"3"}', '{broken'):
            with self.subTest(text=text), self.assertRaises(ValueError):
                candidate_from_json(text)

    def test_index_preserves_the_selected_integer_membership_contract(self):
        for data in ((), (1,), (2, 1, 2), (-5, 0, 2**40)):
            queries = (-5, 0, 1, 2, 2**40, 99)
            expected = [any(key == item for item in data) for key in queries]
            self.assertEqual(scan(data, queries), expected)
            self.assertEqual(indexed(data, queries), expected)


if __name__ == "__main__":
    unittest.main()
