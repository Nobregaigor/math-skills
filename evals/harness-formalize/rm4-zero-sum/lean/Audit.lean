import Game
#print axioms solution
#check solution
example : (∀ x, u s x = 0 ∧ u x s = 0) ∧
    (∀ p, (∀ y, 0 ≤ u p y) ↔ p = s) ∧
    (∀ q, (∀ x, u x q ≤ 0) ↔ q = s) ∧
    (∀ p q, ((∀ x, u x q ≤ u p q) ∧ (∀ y, u p q ≤ u p y)) ↔ p = s ∧ q = s) := solution
example : Nash s s := (solution.2.2.2 s s).mpr ⟨rfl,rfl⟩
example : ¬ Nash e₁ e₁ := by
  intro h
  have := h.1 e₂
  norm_num [e₁,e₂,u] at this
example : ¬ (∀ y, 0 ≤ u e₁ y) ∧ ¬ (∀ x, u x e₁ ≤ 0) := by
  constructor <;> intro h <;> have := h e₂ <;> norm_num [e₁,e₂,u] at this
