"""Finite diagnostics for software evaluation examples, not source-level proofs."""

from collections import Counter
import unittest


class CodeExampleTests(unittest.TestCase):
    def test_wrapping_increment_refutes_unbounded_model(self):
        violations = [x for x in range(256) if (x + 1) % 256 <= x]
        self.assertEqual(violations, [255])

    def test_order_alone_does_not_specify_sorting(self):
        original, candidate = [2, 1, 2], [1, 2]
        self.assertEqual(candidate, sorted(candidate))
        self.assertNotEqual(Counter(original), Counter(candidate))

    def test_certificate_cannot_change_instance(self):
        self.assertEqual(2 * 3, 6)
        self.assertNotEqual(2 * 3, 8)

    def test_cache_key_must_preserve_currency(self):
        prices = {("item", "USD"): 100, ("item", "EUR"): 90}
        for complete_key in (False, True):
            cache = {}
            answers = []
            for currency in ("USD", "EUR", "USD"):
                key = ("item", currency) if complete_key else "item"
                if key not in cache:
                    cache[key] = prices[("item", currency)]
                answers.append(cache[key])
            self.assertEqual(answers, [100, 90, 100] if complete_key else [100, 100, 100])

    def test_index_build_changes_break_even(self):
        winning_counts = [q for q in range(1, 101) if 200 + q < 20 * q]
        self.assertEqual(min(winning_counts), 11)
        self.assertEqual(200 + 1, 201)

    def test_binary64_reassociation_changes_result(self):
        a, b, c = 1e16, -1e16, 1.0
        self.assertEqual((a + b) + c, 1.0)
        self.assertEqual(a + (b + c), 0.0)


if __name__ == "__main__":
    unittest.main()
