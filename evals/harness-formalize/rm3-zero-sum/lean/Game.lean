import Mathlib

namespace Game

def Simplex (a b c : ℝ) : Prop := 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ a+b+c=1
def U (a b c d e f : ℝ) : ℝ := a*(-e+2*f)+b*(d-3*f)+c*(-2*d+3*e)

theorem row_classification (a b c : ℝ) (h : Simplex a b c) :
    (0 ≤ b-2*c ∧ 0 ≤ -a+3*c ∧ 0 ≤ 2*a-3*b) ↔
    (a=1/2 ∧ b=1/3 ∧ c=1/6) := by
  dsimp [Simplex] at h
  constructor
  · rintro ⟨h₁,h₂,h₃⟩
    exact ⟨by linarith [h.2.2.2], by linarith [h.2.2.2], by linarith [h.2.2.2]⟩
  · rintro ⟨rfl,rfl,rfl⟩; norm_num

theorem column_classification (d e f : ℝ) (h : Simplex d e f) :
    (-e+2*f ≤ 0 ∧ d-3*f ≤ 0 ∧ -2*d+3*e ≤ 0) ↔
    (d=1/2 ∧ e=1/3 ∧ f=1/6) := by
  dsimp [Simplex] at h
  constructor
  · rintro ⟨h₁,h₂,h₃⟩
    exact ⟨by linarith [h.2.2.2], by linarith [h.2.2.2], by linarith [h.2.2.2]⟩
  · rintro ⟨rfl,rfl,rfl⟩; norm_num

theorem mixed_bounds (a b c d e f : ℝ)
    (hx : Simplex a b c) (hy : Simplex d e f)
    (hr : 0 ≤ b-2*c ∧ 0 ≤ -a+3*c ∧ 0 ≤ 2*a-3*b)
    (hc : -e+2*f ≤ 0 ∧ d-3*f ≤ 0 ∧ -2*d+3*e ≤ 0) :
    0 ≤ U a b c d e f ∧ U a b c d e f ≤ 0 := by
  dsimp [Simplex] at hx hy
  dsimp [U]
  constructor
  · nlinarith [mul_nonneg hy.1 hr.1, mul_nonneg hy.2.1 hr.2.1,
      mul_nonneg hy.2.2.1 hr.2.2]
  · nlinarith [mul_nonpos_of_nonneg_of_nonpos hx.1 hc.1,
      mul_nonpos_of_nonneg_of_nonpos hx.2.1 hc.2.1,
      mul_nonpos_of_nonneg_of_nonpos hx.2.2.1 hc.2.2]

theorem candidate_value (a b c : ℝ) :
    Simplex (1/2 : ℝ) (1/3) (1/6) ∧
    U a b c (1/2) (1/3) (1/6) = 0 ∧
    U (1/2) (1/3) (1/6) a b c = 0 := by
  dsimp [Simplex, U]
  constructor
  · norm_num
  · constructor <;> ring

-- Nash inequalities against each pure deviation, with arbitrary payoff t.
theorem nash_unique (a b c d e f t : ℝ)
    (hx : Simplex a b c) (hy : Simplex d e f)
    (h₁ : -e+2*f ≤ t) (h₂ : d-3*f ≤ t) (h₃ : -2*d+3*e ≤ t)
    (h₄ : t ≤ b-2*c) (h₅ : t ≤ -a+3*c) (h₆ : t ≤ 2*a-3*b) :
    t=0 ∧ (a=1/2 ∧ b=1/3 ∧ c=1/6) ∧ (d=1/2 ∧ e=1/3 ∧ f=1/6) := by
  have ht : t=0 := by linarith
  subst t
  exact ⟨rfl, (row_classification a b c hx).mp ⟨h₄,h₅,h₆⟩,
    (column_classification d e f hy).mp ⟨h₁,h₂,h₃⟩⟩

end Game

#print axioms Game.nash_unique
#print axioms Game.mixed_bounds
