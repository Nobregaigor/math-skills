import Std
abbrev State := Nat × Nat × Nat
def step (s : State) : State :=
  let (r, b, e) := s
  (if e % 2 = 1 then r * b % 31 else r, b * b % 31, e / 2)
def value (s : State) : Nat := s.1 * s.2.1 ^ s.2.2 % 31

theorem step_preserves (r b e : Nat) : value (step (r, b, e)) = value (r, b, e) := by
  simp only [value, step]
  have he : e = 2 * (e / 2) + e % 2 := (Nat.div_add_mod e 2).symm
  have hb : b ^ e = (b * b) ^ (e / 2) * b ^ (e % 2) := by
    conv => lhs; rw [he]
    rw [Nat.pow_add, Nat.pow_mul, Nat.pow_two]
  have hp : ∀ x, x * ((b * b % 31) ^ (e / 2)) % 31 = x * (b * b) ^ (e / 2) % 31 := by
    intro x; rw [Nat.mul_mod, Nat.pow_mod, Nat.mod_mod, ← Nat.pow_mod, ← Nat.mul_mod]
  rw [hb, hp]
  rcases Nat.mod_two_eq_zero_or_one e with h | h
  · simp [h]
  · simp only [h, ite_true, Nat.pow_one, Nat.mod_mul_mod]
    rw [Nat.mul_assoc, Nat.mul_comm ((b * b) ^ (e / 2)) b]

theorem invariant_holds (s : State) (n : Nat) : value (Nat.repeat step n s) = value s := by
  induction n generalizing s with
  | zero => rfl
  | succ n ih =>
    simp only [Nat.repeat]; rw [← ih s]
    generalize Nat.repeat step n s = t; obtain ⟨r, b, e⟩ := t; exact step_preserves r b e
