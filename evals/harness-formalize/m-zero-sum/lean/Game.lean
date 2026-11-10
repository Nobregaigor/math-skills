import Mathlib

noncomputable section

namespace Game

@[ext] structure Strategy where
  x : ℝ
  y : ℝ
  z : ℝ

def Mixed (p : Strategy) : Prop :=
  0 ≤ p.x ∧ 0 ≤ p.y ∧ 0 ≤ p.z ∧ p.x + p.y + p.z = 1

-- This is exactly pᵀ A q for the matrix in the question.
def payoff (p q : Strategy) : ℝ :=
  p.x * (-q.y + 2*q.z) + p.y * (q.x - 3*q.z) + p.z * (-2*q.x + 3*q.y)

def star : Strategy := ⟨1/2, 1/3, 1/6⟩
def e1 : Strategy := ⟨1,0,0⟩
def e2 : Strategy := ⟨0,1,0⟩
def e3 : Strategy := ⟨0,0,1⟩

def RowGuarantee (p : Strategy) (v : ℝ) : Prop :=
  Mixed p ∧ ∀ q, Mixed q → v ≤ payoff p q

def ColGuarantee (q : Strategy) (v : ℝ) : Prop :=
  Mixed q ∧ ∀ p, Mixed p → payoff p q ≤ v

def Nash (p q : Strategy) : Prop :=
  Mixed p ∧ Mixed q ∧
  (∀ r, Mixed r → payoff r q ≤ payoff p q) ∧
  (∀ s, Mixed s → payoff p q ≤ payoff p s)

theorem star_mixed : Mixed star := by norm_num [Mixed, star]
theorem pure_mixed : Mixed e1 ∧ Mixed e2 ∧ Mixed e3 := by
  norm_num [Mixed, e1, e2, e3]

theorem star_left (q : Strategy) : payoff star q = 0 := by
  dsimp [payoff, star]; ring

theorem star_right (p : Strategy) : payoff p star = 0 := by
  dsimp [payoff, star]; ring

-- All three pure-deviation inequalities are necessary AND sufficient.
theorem row_pure_iff (p : Strategy) (v : ℝ) :
    RowGuarantee p v ↔ Mixed p ∧
    v ≤ p.y - 2*p.z ∧ v ≤ -p.x + 3*p.z ∧ v ≤ 2*p.x - 3*p.y := by
  constructor
  · rintro ⟨hp, h⟩
    have h1 := h e1 pure_mixed.1
    have h2 := h e2 pure_mixed.2.1
    have h3 := h e3 pure_mixed.2.2
    norm_num [payoff, e1, e2, e3] at h1 h2 h3
    exact ⟨hp, by linarith, by linarith, by linarith⟩
  · rintro ⟨hp, h1, h2, h3⟩
    refine ⟨hp, ?_⟩
    intro q hq
    rcases hq with ⟨qx, qy, qz, qs⟩
    have a := mul_nonneg (sub_nonneg.mpr h1) qx
    have b := mul_nonneg (sub_nonneg.mpr h2) qy
    have c := mul_nonneg (sub_nonneg.mpr h3) qz
    have hv : v * (q.x + q.y + q.z) = v := by rw [qs]; ring
    dsimp [payoff]
    nlinarith only [a, b, c, hv]

theorem col_pure_iff (q : Strategy) (v : ℝ) :
    ColGuarantee q v ↔ Mixed q ∧
    -q.y + 2*q.z ≤ v ∧ q.x - 3*q.z ≤ v ∧ -2*q.x + 3*q.y ≤ v := by
  constructor
  · rintro ⟨hq, h⟩
    exact ⟨hq, by simpa [payoff, e1] using h e1 pure_mixed.1,
      by simpa [payoff, e2] using h e2 pure_mixed.2.1,
      by simpa [payoff, e3] using h e3 pure_mixed.2.2⟩
  · rintro ⟨hq, h1, h2, h3⟩
    refine ⟨hq, ?_⟩
    intro p hp
    rcases hp with ⟨px, py, pz, ps⟩
    have a := mul_nonneg (sub_nonneg.mpr h1) px
    have b := mul_nonneg (sub_nonneg.mpr h2) py
    have c := mul_nonneg (sub_nonneg.mpr h3) pz
    have hv : v * (p.x + p.y + p.z) = v := by rw [ps]; ring
    dsimp [payoff]
    nlinarith only [a, b, c, hv]

theorem row_optimal_iff (p : Strategy) : RowGuarantee p 0 ↔ p = star := by
  rw [row_pure_iff]
  constructor
  · rintro ⟨⟨_, _, _, hs⟩, h1, h2, h3⟩
    ext <;> dsimp [star] <;> linarith
  · rintro rfl
    exact ⟨star_mixed, by norm_num [star], by norm_num [star], by norm_num [star]⟩

theorem col_optimal_iff (q : Strategy) : ColGuarantee q 0 ↔ q = star := by
  rw [col_pure_iff]
  constructor
  · rintro ⟨⟨_, _, _, hs⟩, h1, h2, h3⟩
    ext <;> dsimp [star] <;> linarith
  · rintro rfl
    exact ⟨star_mixed, by norm_num [star], by norm_num [star], by norm_num [star]⟩

-- A saddle value exists and every saddle value is zero.
theorem value_zero : RowGuarantee star 0 ∧ ColGuarantee star 0 ∧
    ∀ (v : ℝ) (p q : Strategy), RowGuarantee p v → ColGuarantee q v → v = 0 := by
  refine ⟨(row_optimal_iff star).2 rfl, (col_optimal_iff star).2 rfl, ?_⟩
  intro v p q hp hq
  have a := hp.2 star star_mixed
  have b := hq.2 star star_mixed
  rw [star_right] at a
  rw [star_left] at b
  linarith

theorem nash_iff (p q : Strategy) : Nash p q ↔ p = star ∧ q = star := by
  constructor
  · rintro ⟨hp, hq, hr, hc⟩
    have a := hr star star_mixed
    have b := hc star star_mixed
    rw [star_left] at a
    rw [star_right] at b
    have hz : payoff p q = 0 := le_antisymm b a
    have rp : RowGuarantee p 0 := ⟨hp, by intro s hs; simpa [hz] using hc s hs⟩
    have cq : ColGuarantee q 0 := ⟨hq, by intro r hr'; simpa [hz] using hr r hr'⟩
    exact ⟨(row_optimal_iff p).1 rp, (col_optimal_iff q).1 cq⟩
  · rintro ⟨rfl, rfl⟩
    refine ⟨star_mixed, star_mixed, ?_, ?_⟩
    · intro r _; simp [star_right]
    · intro s _; simp [star_left]

#print axioms row_pure_iff
#print axioms col_pure_iff
#print axioms row_optimal_iff
#print axioms col_optimal_iff
#print axioms value_zero
#print axioms nash_iff
end Game
