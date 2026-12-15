import Spectrum

example (t : Fin 7 → ℝ) :
    K34.L.mulVec (K34.coords t) = K34.coords (fun i => K34.vals i * t i) :=
  K34.diagonalization t

example : K34.L.charpoly = Polynomial.X * (Polynomial.X - Polynomial.C (8/5 : ℝ))^2 *
    (Polynomial.X - Polynomial.C (6/5 : ℝ))^3 * (Polynomial.X - Polynomial.C (14/5 : ℝ)) :=
  K34.spectrum

example : IsGreatest {c : ℝ | ∀ x : Fin 7 → ℝ, (∑ i, x i) = 0 →
    c * (∑ i, x i ^ 2) ≤ ∑ i, ∑ j, if i < j then K34.A i j * (x i - x j)^2 else 0}
    (6/5) := K34.best

example (x : Fin 7 → ℝ) (h : ∑ i, x i = 0) :
    K34.energy x = 6/5 * K34.mass x ↔
    x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0 ∧ x 3 + x 4 + x 5 + x 6 = 0 :=
  K34.equality x h

example : ¬ ∀ x : K34.V, (∑ i, x i) = 0 → 7/5 * K34.mass x ≤ K34.energy x := by
  intro h
  have hw := h K34.witness K34.attained.1
  rw [K34.attained.2.1, K34.attained.2.2] at hw
  norm_num at hw

example : K34.L.charpoly ≠ Polynomial.X * (Polynomial.X - Polynomial.C (8/5 : ℝ))^3 *
    (Polynomial.X - Polynomial.C (6/5 : ℝ))^2 * (Polynomial.X - Polynomial.C (14/5 : ℝ)) := by
  rw [K34.spectrum]
  intro h
  have hh := congrArg (Polynomial.eval (1 : ℝ)) h
  norm_num at hh

example : ∃ x : K34.V, (∑ i, x i) = 0 ∧ 6/5 * K34.mass x < K34.energy x := by
  refine ⟨![1,-1,0,0,0,0,0], ?_⟩
  norm_num [K34.energy, K34.mass, K34.A, Fin.sum_univ_succ]

#print axioms K34.coords
#print axioms K34.diagonalization
#print axioms K34.spectrum
#print axioms K34.gap
#print axioms K34.bound
#print axioms K34.equality
#print axioms K34.attained
#print axioms K34.best
