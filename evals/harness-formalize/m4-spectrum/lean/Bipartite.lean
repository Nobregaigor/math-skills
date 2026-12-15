import Mathlib
namespace Bipartite
noncomputable section
abbrev V := Fin 7 → ℝ
-- Vertices 0,1,2 form the first part; 3,4,5,6 form the second.
def weight (i j : Fin 7) : ℝ := if (i.val < 3 ∧ 3 ≤ j.val) ∨ (j.val < 3 ∧ 3 ≤ i.val) then 2/5 else 0
def lap (x : V) (i : Fin 7) : ℝ := ∑ j, weight i j * (x i - x j)
def energy (x : V) : ℝ := ∑ i, ∑ j, if i < j then weight i j * (x i - x j)^2 else 0
def normSq (x : V) : ℝ := ∑ i, (x i)^2
def total (x : V) : ℝ := ∑ i, x i
-- Columns are one constant vector, three B contrasts, two A contrasts,
-- and the contrast between parts.
def decode (a : V) : V := ![
 a 0 + a 4 + a 5 + 4*a 6,
 a 0 - a 4 + a 5 + 4*a 6,
 a 0 - 2*a 5 + 4*a 6,
 a 0 + a 1 + a 2 + a 3 - 3*a 6,
 a 0 - a 1 + a 2 + a 3 - 3*a 6,
 a 0 - 2*a 2 + a 3 - 3*a 6,
 a 0 - 3*a 3 - 3*a 6]
def encode (x : V) : V := ![
 (x 0+x 1+x 2+x 3+x 4+x 5+x 6)/7,
 (x 3-x 4)/2,
 (x 3+x 4-2*x 5)/6,
 (x 3+x 4+x 5-3*x 6)/12,
 (x 0-x 1)/2,
 (x 0+x 1-2*x 2)/6,
 (4*(x 0+x 1+x 2)-3*(x 3+x 4+x 5+x 6))/84]
def eigenvalues : V := ![0, 6/5, 6/5, 6/5, 8/5, 8/5, 14/5]

 theorem decode_encode (x : V) : decode (encode x) = x := by
  funext i
  fin_cases i <;> simp [decode, encode] <;> ring
 theorem encode_decode (a : V) : encode (decode a) = a := by
  funext i
  fin_cases i <;> simp [decode, encode] <;> ring
 theorem diagonalization (a : V) : lap (decode a) = decode (fun i => eigenvalues i * a i) := by
  funext i
  fin_cases i <;> norm_num [lap, weight, decode, eigenvalues, Fin.sum_univ_succ] <;> ring
 theorem total_decode (a : V) : total (decode a) = 7*a 0 := by
  simp [total, decode, Fin.sum_univ_succ]
  ring
 theorem norm_decode (a : V) : normSq (decode a) =
    7*(a 0)^2+2*(a 1)^2+6*(a 2)^2+12*(a 3)^2+2*(a 4)^2+6*(a 5)^2+84*(a 6)^2 := by
  simp [normSq, decode, Fin.sum_univ_succ]
  ring
 theorem energy_decode (a : V) : energy (decode a) =
    (12/5)*(a 1)^2+(36/5)*(a 2)^2+(72/5)*(a 3)^2+(16/5)*(a 4)^2+(48/5)*(a 5)^2+(1176/5)*(a 6)^2 := by
  norm_num [energy, weight, decode, Fin.sum_univ_succ]
  ring
 theorem dirichlet_identity (x : V) : energy x = ∑ i, x i * lap x i := by
  norm_num [energy, lap, weight, Fin.sum_univ_succ]
  ring
 theorem sharp_bound (x : V) (h : total x = 0) : (6/5)*normSq x ≤ energy x := by
  let a := encode x
  have hx : decode a = x := decode_encode x
  have h0 : a 0 = 0 := by
    have := total_decode a
    rw [hx, h] at this
    linarith
  rw [← hx, norm_decode, energy_decode, h0]
  nlinarith [sq_nonneg (a 4), sq_nonneg (a 5), sq_nonneg (a 6)]
 theorem equality_coordinates (x : V) (h : total x = 0) :
    energy x = (6/5)*normSq x ↔ (encode x) 4 = 0 ∧ (encode x) 5 = 0 ∧ (encode x) 6 = 0 := by
  let a := encode x
  have hx : decode a = x := decode_encode x
  have h0 : a 0 = 0 := by
    have := total_decode a
    rw [hx, h] at this
    linarith
  change energy x = (6/5)*normSq x ↔ a 4 = 0 ∧ a 5 = 0 ∧ a 6 = 0
  rw [← hx, energy_decode, norm_decode, h0]
  constructor
  · intro he
    have h4 : (a 4)^2 = 0 := by nlinarith [sq_nonneg (a 4), sq_nonneg (a 5), sq_nonneg (a 6)]
    have h5 : (a 5)^2 = 0 := by nlinarith [sq_nonneg (a 4), sq_nonneg (a 5), sq_nonneg (a 6)]
    have h6 : (a 6)^2 = 0 := by nlinarith [sq_nonneg (a 4), sq_nonneg (a 5), sq_nonneg (a 6)]
    exact ⟨by nlinarith [sq_nonneg (a 4)], by nlinarith [sq_nonneg (a 5)], by nlinarith [sq_nonneg (a 6)]⟩
  · rintro ⟨h4,h5,h6⟩
    rw [h4,h5,h6]
    ring
 theorem equality_vectors (x : V) (h : total x = 0) :
    energy x = (6/5)*normSq x ↔ x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0 ∧ x 3+x 4+x 5+x 6 = 0 := by
  rw [equality_coordinates x h]
  simp [encode]
  have ht : x 0+x 1+x 2+x 3+x 4+x 5+x 6 = 0 := by
    simpa [total, Fin.sum_univ_succ, ← add_assoc] using h
  constructor
  · rintro ⟨h4,h5,h6⟩
    refine ⟨?_,?_,?_,?_⟩ <;> linarith
  · rintro ⟨h0,h1,h2,hb⟩
    refine ⟨?_,?_,?_⟩ <;> simp [h0,h1,h2,hb]
 def witness : V := ![0,0,0,1,-1,0,0]
 theorem witness_properties : total witness = 0 ∧ normSq witness = 2 ∧ energy witness = 12/5 := by
  norm_num [total, normSq, energy, weight, witness, Fin.sum_univ_succ]
 theorem best_constant (c : ℝ) :
    (∀ x : V, total x = 0 → c*normSq x ≤ energy x) ↔ c ≤ 6/5 := by
  constructor
  · intro hc
    have hw := witness_properties
    have hh := hc witness hw.1
    rw [hw.2.1, hw.2.2] at hh
    linarith
  · intro hc x hx
    have hn : 0 ≤ normSq x := Finset.sum_nonneg (fun i _ => sq_nonneg (x i))
    exact le_trans (mul_le_mul_of_nonneg_right hc hn) (sharp_bound x hx)
theorem complete_decomposition (x : V) : ∃! a : V, decode a = x := by
  refine ⟨encode x, decode_encode x, ?_⟩
  intro a ha
  have := congrArg encode ha
  simpa only [encode_decode] using this

theorem decode_smul (c : ℝ) (a : V) : decode (fun i => c*a i) = fun i => c*decode a i := by
  funext i
  fin_cases i <;> simp [decode] <;> ring

theorem eigen_equation_iff (x : V) (r : ℝ) :
    lap x = (fun i => r*x i) ↔ ∀ i, (eigenvalues i-r)*(encode x i) = 0 := by
  have hinj : Function.Injective decode := by
    intro a b hab
    have := congrArg encode hab
    simpa only [encode_decode] using this
  have hx := decode_encode x
  conv_lhs => rw [← hx, diagonalization, ← decode_smul]
  rw [hinj.eq_iff]
  constructor
  · intro h i
    have hi := congrFun h i
    nlinarith
  · intro h
    funext i
    have := h i
    nlinarith

-- The dimensions of the coordinate eigenspaces in this complete diagonalization.
theorem multiplicities :
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 0)).card = 1 ∧
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 6/5)).card = 3 ∧
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 8/5)).card = 2 ∧
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 14/5)).card = 1 := by
  have h0 (i : Fin 7) : eigenvalues i = 0 ↔ i = 0 := by
    fin_cases i <;> norm_num [eigenvalues]
  have h6 (i : Fin 7) : eigenvalues i = 6/5 ↔ i = 1 ∨ i = 2 ∨ i = 3 := by
    fin_cases i <;> norm_num [eigenvalues]
  have h8 (i : Fin 7) : eigenvalues i = 8/5 ↔ i = 4 ∨ i = 5 := by
    fin_cases i <;> norm_num [eigenvalues]
  have h14 (i : Fin 7) : eigenvalues i = 14/5 ↔ i = 6 := by
    fin_cases i <;> norm_num [eigenvalues]
  simp_rw [h0, h6, h8, h14]
  decide

 theorem no_other_eigenvalues (x : V) (r : ℝ) (hx : x ≠ 0)
    (he : lap x = fun i => r*x i) : r = 0 ∨ r = 6/5 ∨ r = 8/5 ∨ r = 14/5 := by
  have ha : encode x ≠ 0 := by
    intro h
    have hh := decode_encode x
    rw [h] at hh
    have hz : decode 0 = 0 := by ext i; fin_cases i <;> norm_num [decode]
    exact hx (hh.symm.trans hz)
  have hi : ∃ i, encode x i ≠ 0 := by
    by_contra hn
    push Not at hn
    exact ha (funext hn)
  obtain ⟨i,hi⟩ := hi
  have hh := (eigen_equation_iff x r).mp he i
  have hr : r = eigenvalues i := by
    have := (mul_eq_zero.mp hh).resolve_right hi
    linarith
  rw [hr]
  fin_cases i <;> norm_num [eigenvalues]
theorem degree_values (i : Fin 7) :
    (∑ j, weight i j) = if i.val < 3 then (8/5 : ℝ) else 6/5 := by
  fin_cases i <;> norm_num [weight, Fin.sum_univ_succ]

theorem lap_D_sub_A (x : V) (i : Fin 7) :
    lap x i = (∑ j, weight i j)*x i - ∑ j, weight i j*x j := by
  unfold lap
  simp_rw [mul_sub]
  rw [Finset.sum_sub_distrib, Finset.sum_mul]

def basisVector (i : Fin 7) : V := decode (Pi.single i 1)
theorem synthesis (a : V) : decode a = fun k => ∑ i, a i*basisVector i k := by
  funext k
  fin_cases k <;> norm_num [basisVector, decode, Fin.sum_univ_succ, Pi.single_apply] <;> ring

theorem complete_eigenbasis (x : V) :
    ∃! a : V, x = fun k => ∑ i, a i*basisVector i k := by
  simpa only [← synthesis, eq_comm] using complete_decomposition x

theorem basis_eigenvector (i : Fin 7) :
    lap (basisVector i) = fun k => eigenvalues i * basisVector i k := by
  unfold basisVector
  rw [diagonalization, ← decode_smul]
  congr 1
  funext j
  by_cases h : j = i
  · subst j; simp
  · simp [h]

theorem inner_decode (a b : V) :
    (∑ k, decode a k * decode b k) =
    7*a 0*b 0+2*a 1*b 1+6*a 2*b 2+12*a 3*b 3+
      2*a 4*b 4+6*a 5*b 5+84*a 6*b 6 := by
  simp [decode, Fin.sum_univ_succ]
  ring

#print axioms complete_eigenbasis
#print axioms diagonalization
#print axioms multiplicities
#print axioms eigen_equation_iff
#print axioms no_other_eigenvalues
#print axioms best_constant
#print axioms equality_vectors
#print axioms lap_D_sub_A
#print axioms dirichlet_identity
end
end Bipartite


