import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

noncomputable section
@[ext] structure Mix where
  a : ℝ
  b : ℝ
  c : ℝ
  ha : 0 ≤ a
  hb : 0 ≤ b
  hc : 0 ≤ c
  total : a + b + c = 1

def s : Mix := ⟨1/2,1/3,1/6,by norm_num,by norm_num,by norm_num,by norm_num⟩
def e₁ : Mix := ⟨1,0,0,by norm_num,by norm_num,by norm_num,by norm_num⟩
def e₂ : Mix := ⟨0,1,0,by norm_num,by norm_num,by norm_num,by norm_num⟩
def e₃ : Mix := ⟨0,0,1,by norm_num,by norm_num,by norm_num,by norm_num⟩

def u (p q : Mix) : ℝ :=
  p.a * (-q.b + 2*q.c) + p.b * (q.a - 3*q.c) + p.c * (-2*q.a + 3*q.b)

def Nash (p q : Mix) : Prop :=
  (∀ x, u x q ≤ u p q) ∧ (∀ y, u p q ≤ u p y)

theorem solution :
    (∀ x, u s x = 0 ∧ u x s = 0) ∧
    (∀ p, (∀ y, 0 ≤ u p y) ↔ p = s) ∧
    (∀ q, (∀ x, u x q ≤ 0) ↔ q = s) ∧
    (∀ p q, Nash p q ↔ p = s ∧ q = s) := by
  have zero : ∀ x, u s x = 0 ∧ u x s = 0 := by
    intro x
    constructor <;> unfold u s <;> dsimp <;> ring
  have row : ∀ p, (∀ y, 0 ≤ u p y) ↔ p = s := by
    intro p
    constructor
    · intro h
      have h1 := h e₁
      have h2 := h e₂
      have h3 := h e₃
      norm_num [u,e₁,e₂,e₃] at h1 h2 h3
      apply Mix.ext <;> dsimp [s] <;> linarith [p.total]
    · rintro rfl y
      exact (zero y).1.ge
  have col : ∀ q, (∀ x, u x q ≤ 0) ↔ q = s := by
    intro q
    constructor
    · intro h
      apply (row q).mp
      intro y
      have skew : u q y = -u y q := by unfold u; ring
      rw [skew]
      exact neg_nonneg.mpr (h y)
    · rintro rfl x
      exact (zero x).2.le
  refine ⟨zero, row, col, ?_⟩
  intro p q
  constructor
  · rintro ⟨hp,hq⟩
    have lo : 0 ≤ u p q := (zero q).1 ▸ hp s
    have hi : u p q ≤ 0 := (zero p).2 ▸ hq s
    exact ⟨(row p).mp (fun y => lo.trans (hq y)), (col q).mp (fun x => (hp x).trans hi)⟩
  · rintro ⟨rfl,rfl⟩
    constructor <;> intro x <;> simp only [(zero x).1, (zero x).2, (zero s).1, le_refl]

example : u e₁ e₂ = -1 ∧ u e₂ e₁ = 1 := by norm_num [u,e₁,e₂]
