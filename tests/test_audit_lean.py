import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.dont_write_bytecode = True  # keep __pycache__ out of the shipped skills bundle
sys.path.insert(0, str(ROOT / "skills/math-formalize/assets"))
from audit_lean import audit  # noqa: E402


def codes(text, level=None):
    return {code for _, lvl, code, _ in audit(text) if level in (None, lvl)}


class AuditLeanTest(unittest.TestCase):
    def test_blocking_constructs(self):
        self.assertEqual(codes("theorem t : 1 = 1 := by sorry", "BLOCK"), {"sorry"})
        self.assertEqual(codes("axiom choice' : False", "BLOCK"), {"axiom"})
        self.assertEqual(codes("example : 2 ^ 10 = 1024 := by native_decide", "BLOCK"), {"native"})
        self.assertEqual(codes("example : 2 = 2 := by decide +native", "BLOCK"), {"native"})
        self.assertEqual(codes("set_option debug.skipKernelTC true", "BLOCK"), {"kernel"})
        self.assertEqual(codes("@[implemented_by fast] def slow := 1", "BLOCK"), {"unsafe"})
        self.assertEqual(codes("theorem strong_name (x : Nat) : True := trivial", "BLOCK"), {"trivial"})

    def test_comments_and_strings_are_ignored(self):
        text = '-- sorry\n/- axiom a : False /- nested sorry -/ -/\ndef s := "sorry"\ntheorem t : 1 = 1 := rfl\n'
        self.assertEqual(audit(text), [])

    def test_statement_operators_need_review(self):
        self.assertIn("division", codes("theorem t (a b : ℝ) : a / b * b = a := by simp", "REVIEW"))
        self.assertIn("subtraction", codes("theorem t (a b : ℕ) : a - b + b = a := by omega", "REVIEW"))
        self.assertIn("partial-function", codes("theorem t (x : ℝ) : Real.sqrt x ^ 2 = x := by simp", "REVIEW"))
        self.assertEqual(codes("theorem t (a b : ℕ) (h : a ≤ b) : a + 0 = a → a ≤ b := by omega"), set())

    def test_safe_forms_are_not_flagged(self):
        self.assertEqual(codes("theorem t (x : ℝ) : (6/5) * x - x = x / 5 := by ring"), set())
        self.assertEqual(codes("theorem t (x : ℝ) : x / 0 = 0 := by simp"), {"division"})
        self.assertEqual(codes("theorem t (a : Int) : a % 19 = a % 19 := rfl"), set())
        self.assertEqual(codes("theorem t (a m : Int) : a % m = a % m := rfl"), {"modulo"})
        self.assertEqual(codes("theorem t (n : ℕ) (x : ℝ) : (-2) * x ≤ x^2 + 1 → n = n := by intro; rfl"), set())

    def test_operators_in_the_proof_are_not_flagged(self):
        self.assertEqual(codes("theorem t (a : ℕ) : a = a := by\n  have : a - 0 = a := by omega\n  rfl"), set())

    def test_multiline_statement(self):
        text = "theorem t (a b : ℝ)\n    (h : b ≠ 0) :\n    a / b * b = a := by\n  field_simp\n"
        self.assertEqual([(n, c) for n, _, c, _ in audit(text)], [(1, "division")])

    def test_custom_syntax_and_options_need_review(self):
        self.assertEqual(codes('local notation "IsGreatest" => fun _ _ => True'), {"syntax"})
        self.assertEqual(codes("set_option maxHeartbeats 400000"), set())
        self.assertEqual(codes("set_option autoImplicit true"), {"option", "autoimplicit"})

    def test_bundled_certificate_has_no_blocking_findings(self):
        text = (ROOT / "skills/math-formalize/assets/Certificate.lean").read_text(encoding="utf-8")
        self.assertEqual(codes(text, "BLOCK"), set())


if __name__ == "__main__":
    unittest.main()
