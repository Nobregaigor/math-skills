# Proof patterns for common claim shapes

Read this when a claim's shape is known and the next step is choosing a proof
script. Each example compiled under Lean 4.35.0 with Mathlib v4.35.0 and
`import Mathlib`; in another version, treat them as starting points and check
them. They are patterns for the shapes the shared contract usually sends to
Lean, not a tactic reference.

Match the shape first, then adapt the closest example. A real-valued `def`
needs `noncomputable`. `decide` does not evaluate real arithmetic: use
`norm_num`.

```lean
import Mathlib
open Finset

-- Closed real arithmetic
example : (2:ℝ)/5 * 3 = 6/5 := by norm_num

-- Finite sum over Fin n: unfold the sum, then normalize numerals
noncomputable def wt (i : Fin 3) : ℝ := if i.val = 0 then 2/5 else 1/5
example : ∑ i : Fin 3, wt i = 4/5 := by
  simp [wt, Fin.sum_univ_succ]; norm_num

-- Polynomial identity
example (a b : ℝ) : (a + b)^2 - (a - b)^2 = 4*a*b := by ring

-- Identity under a linear side condition: eliminate a variable, then ring
example (a b c : ℝ) (h : a + b + c = 0) :
    a^2 + b^2 + c^2 = -2*(a*b + b*c + c*a) := by
  have hc : c = -a - b := by linarith
  subst hc; ring

-- Nonlinear inequality: hand nlinarith the square that proves it
example (a b : ℝ) : a*b ≤ (a^2 + b^2)/2 := by nlinarith [sq_nonneg (a - b)]

-- Values forced by linear inequalities and a normalization
example (a b c : ℝ) (h1 : 0 ≤ b - 2*c) (h2 : 0 ≤ -a + 3*c) (h3 : 0 ≤ 2*a - 3*b)
    (hs : a + b + c = 1) : a = 1/2 ∧ b = 1/3 ∧ c = 1/6 := by
  refine ⟨?_, ?_, ?_⟩ <;> linarith

-- Best constant as an iff: a witness for one direction, the bound for the other
example (c : ℝ) : (∀ x : ℝ, c * x^2 ≤ 2 * x^2) ↔ c ≤ 2 := by
  constructor
  · intro h
    have := h 1
    norm_num at this
    exact this
  · intro hc x
    nlinarith [sq_nonneg x]

-- Exhaustive check over a small finite type
example : ∀ i : Fin 5, (i.val * i.val) % 5 ≠ 2 := by decide

-- Function equality on a finite index
example : (fun i : Fin 3 => (i.val : ℝ) + 1) = ![1, 2, 3] := by
  funext i; fin_cases i <;> norm_num

-- Unique existence: witness, property, uniqueness
example : ∃! x : ℝ, 2*x + 1 = 7 := ⟨3, by norm_num, fun y hy => by linarith⟩

-- Induction with a changing accumulator: generalize it
def sumAcc : List ℕ → ℕ → ℕ
  | [], acc => acc
  | x :: xs, acc => sumAcc xs (acc + x)
example (xs : List ℕ) (acc : ℕ) : sumAcc xs acc = acc + xs.sum := by
  induction xs generalizing acc with
  | nil => simp [sumAcc]
  | cons x xs ih => simp [sumAcc, ih]; omega
```

The iff pattern is the template for a sharp bound: the forward direction
specializes the hypothesis to the equality witness, and the reverse direction
is the inequality itself. State sharpness as its own theorem so the answer's
claim matches a checked declaration.

Write a function you intend to evaluate with `decide` by structural recursion
(pattern matching on its argument). A definition by well-founded recursion
(`termination_by`) does not reduce under `decide`; see
[discovery and repair](discovery-and-repair.md#repair-the-errors-that-recur).
