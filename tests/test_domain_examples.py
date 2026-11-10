"""Execute exact example oracles and challenge their finite verification seams."""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "evals/tools"))

from check_domain_examples import CHECKS, combine_crt, rank_f2, valid_flow


class DomainExampleTests(unittest.TestCase):
    def test_exact_domain_oracles(self):
        for check in CHECKS:
            with self.subTest(check=check.__name__):
                check()

    def test_flow_checker_rejects_capacity_and_conservation_failures(self):
        capacities = {("s", "a"): 2, ("a", "t"): 2}
        self.assertTrue(valid_flow(capacities, {("s", "a"): 1, ("a", "t"): 1}, "s", "t"))
        self.assertFalse(valid_flow(capacities, {("s", "a"): 3, ("a", "t"): 3}, "s", "t"))
        self.assertFalse(valid_flow(capacities, {("s", "a"): 1}, "s", "t"))
        self.assertFalse(valid_flow(capacities, {("s", "a"): -1, ("a", "t"): -1}, "s", "t"))

    def test_crt_normalizes_signed_residues(self):
        self.assertEqual(combine_crt(-2, 6, -2, 8), (22, 24))
        with self.assertRaises(ValueError):
            combine_crt(0, -2, 0, 3)

    def test_binary_rank_is_invariant_under_elementary_row_addition(self):
        original = [[1, 1, 0, 1], [0, 1, 1, 0], [1, 0, 1, 1]]
        altered = [row[:] for row in original]
        altered[2] = [(a + b) % 2 for a, b in zip(altered[2], altered[0])]
        self.assertEqual(rank_f2(original), rank_f2(altered))
        self.assertEqual(rank_f2([]), 0)


if __name__ == "__main__":
    unittest.main()
