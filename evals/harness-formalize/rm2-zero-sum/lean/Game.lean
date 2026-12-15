import Mathlib

namespace Game
noncomputable section

@[ext]
structure Mix where
  a : ℝ
  b : ℝ
  c : ℝ
  ha : 0 ≤ a
  hb : 0 ≤ b
  hc : 0 ≤ c
  total : a + b + c = 1

def payoff (x y : Mix) : ℝ :=
  x.a * (-y.b + 2*y.c) + x.b * (y.a - 3*y.c) +
    x.c * (-2*y.a + 3*y.b)

def star : Mix := ⟨1/2, 1/3, 1/6, by norm_num, by norm_num,
  by norm_num, by norm_num⟩

-- The six inequalities are exactly the inequalities against pure deviations.
def Nash (x y : Mix) : Prop :=
  -y.b + 2*y.c ≤ payoff x y ∧
  y.a - 3*y.c ≤ payoff x y ∧
  -2*y.a + 3*y.b ≤ payoff x y ∧
  payoff x y ≤ x.b - 2*x.c ∧
  payoff x y ≤ -x.a + 3*x.c ∧
  payoff x y ≤ 2*x.a - 3*x.b

theorem saddle (x y : Mix) : payoff x star = 0 ∧ payoff star y = 0 := by
  constructor <;> dsimp [payoff, star] <;> ring

theorem row_classification (x : Mix) :
    (0 ≤ x.b - 2*x.c ∧ 0 ≤ -x.a + 3*x.c ∧ 0 ≤ 2*x.a - 3*x.b)
      ↔ x = star := by
  constructor
  · rintro ⟨h1, h2, h3⟩
    have ht := x.total
    apply Mix.ext <;> dsimp [star] <;> linarith
  · rintro rfl
    norm_num [star]

theorem col_classification (y : Mix) :
    (-y.b + 2*y.c ≤ 0 ∧ y.a - 3*y.c ≤ 0 ∧ -2*y.a + 3*y.b ≤ 0)
      ↔ y = star := by
  constructor
  · rintro ⟨h1, h2, h3⟩
    have ht := y.total
    apply Mix.ext <;> dsimp [star] <;> linarith
  · rintro rfl
    norm_num [star]

theorem equilibrium_unique (x y : Mix) : Nash x y ↔ x = star ∧ y = star := by
  constructor
  · rintro ⟨h1,h2,h3,h4,h5,h6⟩
    have hv : payoff x y = 0 := by linarith
    constructor
    · apply (row_classification x).mp
      constructor
      · linarith
      constructor <;> linarith
    · apply (col_classification y).mp
      constructor
      · linarith
      constructor <;> linarith
  · rintro ⟨rfl,rfl⟩
    norm_num [Nash, payoff, star]

#print axioms equilibrium_unique
#print axioms saddle
#print axioms row_classification
#print axioms col_classification
end
end Game
