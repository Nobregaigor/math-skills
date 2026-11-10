import Mathlib

namespace MatrixGame

structure Mix where
  a : ℝ
  b : ℝ
  c : ℝ

def Simplex (p : Mix) : Prop :=
  0 ≤ p.a ∧ 0 ≤ p.b ∧ 0 ≤ p.c ∧ p.a + p.b + p.c = 1

def payoff (p q : Mix) : ℝ :=
  p.a * (-q.b + 2*q.c) + p.b * (q.a - 3*q.c) + p.c * (-2*q.a + 3*q.b)

noncomputable def star : Mix := ⟨1/2, 1/3, 1/6⟩

-- The three column deviations and three row deviations at value zero.
def RowOptimal (p : Mix) : Prop :=
  Simplex p ∧ 0 ≤ p.b - 2*p.c ∧ 0 ≤ -p.a + 3*p.c ∧ 0 ≤ 2*p.a - 3*p.b

def ColOptimal (q : Mix) : Prop :=
  Simplex q ∧ -q.b + 2*q.c ≤ 0 ∧ q.a - 3*q.c ≤ 0 ∧ -2*q.a + 3*q.b ≤ 0

theorem row_classification (p : Mix) : RowOptimal p ↔ p = star := by
  constructor
  · rintro ⟨⟨ha, hb, hc, hs⟩, h1, h2, h3⟩
    have ea : p.a = 1/2 := by linarith
    have eb : p.b = 1/3 := by linarith
    have ec : p.c = 1/6 := by linarith
    cases p
    simp_all [star]
  · rintro rfl
    norm_num [RowOptimal, Simplex, star]

theorem col_classification (q : Mix) : ColOptimal q ↔ q = star := by
  constructor
  · rintro ⟨⟨ha, hb, hc, hs⟩, h1, h2, h3⟩
    have ea : q.a = 1/2 := by linarith
    have eb : q.b = 1/3 := by linarith
    have ec : q.c = 1/6 := by linarith
    cases q
    simp_all [star]
  · rintro rfl
    norm_num [ColOptimal, Simplex, star]

theorem zero_certificates (p q : Mix) : payoff star q = 0 ∧ payoff p star = 0 := by
  dsimp [payoff, star]
  constructor <;> ring

def Nash (p q : Mix) : Prop :=
  Simplex p ∧ Simplex q ∧
  (∀ r, Simplex r → payoff r q ≤ payoff p q) ∧
  (∀ s, Simplex s → payoff p q ≤ payoff p s)

theorem unique_nash (p q : Mix) : Nash p q ↔ p = star ∧ q = star := by
  constructor
  · rintro ⟨hp, hq, hr, hc⟩
    have hs : Simplex star := by norm_num [Simplex, star]
    have hz : payoff p q = 0 := by
      have h1 := hr star hs
      have h2 := hc star hs
      obtain ⟨z1, z2⟩ := zero_certificates p q
      linarith
    have e1 : Simplex ⟨1,0,0⟩ := by norm_num [Simplex]
    have e2 : Simplex ⟨0,1,0⟩ := by norm_num [Simplex]
    have e3 : Simplex ⟨0,0,1⟩ := by norm_num [Simplex]
    have r1 := hr _ e1
    have r2 := hr _ e2
    have r3 := hr _ e3
    have c1 := hc _ e1
    have c2 := hc _ e2
    have c3 := hc _ e3
    simp only [payoff, zero_mul, one_mul, mul_zero, mul_one, zero_add, add_zero] at r1 r2 r3 c1 c2 c3
    constructor
    · apply (row_classification p).mp
      exact ⟨hp, by linarith, by linarith, by linarith⟩
    · apply (col_classification q).mp
      exact ⟨hq, by linarith, by linarith, by linarith⟩
  · rintro ⟨rfl, rfl⟩
    have hs : Simplex star := by norm_num [Simplex, star]
    refine ⟨hs, hs, ?_, ?_⟩
    · intro r _
      rw [(zero_certificates r star).2, (zero_certificates star star).1]
    · intro s _
      rw [(zero_certificates star s).1, (zero_certificates star star).1]

end MatrixGame

#print axioms MatrixGame.row_classification
#print axioms MatrixGame.col_classification
#print axioms MatrixGame.zero_certificates
#print axioms MatrixGame.unique_nash
