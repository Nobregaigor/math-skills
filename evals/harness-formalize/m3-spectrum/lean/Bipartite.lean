import Mathlib

namespace Bipartite
noncomputable section
abbrev V := Fin 7 → ℝ
def sa (x : V) := x 0 + x 1 + x 2
def sb (x : V) := x 3 + x 4 + x 5 + x 6
def weight (i j : Fin 7) : ℝ := if (i < 3 ∧ 3 ≤ j) ∨ (j < 3 ∧ 3 ≤ i) then 2/5 else 0
def lap (x : V) (i : Fin 7) : ℝ := ∑ j, weight i j * (x i - x j)
def energy (x : V) : ℝ := ∑ i, ∑ j, if i < j then weight i j * (x i - x j)^2 else 0
def normSq (x : V) : ℝ := ∑ i, (x i)^2
def form (x : V) : V := ![8/5*x 0-2/5*sb x, 8/5*x 1-2/5*sb x,
  8/5*x 2-2/5*sb x, 6/5*x 3-2/5*sa x, 6/5*x 4-2/5*sa x,
  6/5*x 5-2/5*sa x, 6/5*x 6-2/5*sa x]

theorem lap_formula (x : V) : lap x = form x := by
  funext i; fin_cases i <;>
    norm_num [lap, weight, form, sa, sb, Fin.sum_univ_succ] <;> ring

def synth (t : V) : V :=
  ![t 0+t 1+t 2+4*t 6, t 0-t 1+4*t 6, t 0-t 2+4*t 6,
    t 0+t 3+t 4+t 5-3*t 6, t 0-t 3-3*t 6,
    t 0-t 4-3*t 6, t 0-t 5-3*t 6]
def coords (x : V) : V :=
  let a := (sa x + sb x)/7
  let g := (4*sa x-3*sb x)/84
  ![a, a+4*g-x 1, a+4*g-x 2, a-3*g-x 4,
    a-3*g-x 5, a-3*g-x 6, g]
def eigenvalues : V := ![0, 8/5, 8/5, 6/5, 6/5, 6/5, 14/5]

theorem reconstruction (x : V) : synth (coords x) = x := by
  funext i; fin_cases i <;> norm_num [synth, coords, sa, sb] <;> ring
theorem coordinates_unique (t : V) : coords (synth t) = t := by
  funext i; fin_cases i <;> norm_num [synth, coords, sa, sb] <;> ring
theorem diagonalization (t : V) :
    lap (synth t) = synth (fun i => eigenvalues i * t i) := by
  rw [lap_formula]
  funext i; fin_cases i <;> norm_num [form, synth, eigenvalues, sa, sb] <;> ring

theorem synth_scalar (a : ℝ) (t : V) :
    synth (fun i => a*t i) = fun i => a*synth t i := by
  funext i; fin_cases i <;> norm_num [synth] <;> ring

theorem synth_injective : Function.Injective synth := by
  intro s t h
  have := congrArg coords h
  simpa only [coordinates_unique] using this

def changeCoordinates : V ≃ₗ[ℝ] V where
  toFun := synth
  invFun := coords
  left_inv := coordinates_unique
  right_inv := reconstruction
  map_add' := by
    intro s t
    funext i; fin_cases i <;> norm_num [synth] <;> ring
  map_smul' := by
    intro a t
    exact synth_scalar a t

-- A genuine seven-element basis, obtained from the standard coordinate basis.
def eigenbasis : Module.Basis (Fin 7) ℝ V :=
  (Pi.basisFun ℝ (Fin 7)).map changeCoordinates

theorem eigenbasis_eigen (i : Fin 7) :
    lap (eigenbasis i) = fun j => eigenvalues i * eigenbasis i j := by
  simp only [eigenbasis, Module.Basis.map_apply, Pi.basisFun_apply]
  change lap (synth (Pi.single i 1)) =
    fun j => eigenvalues i * synth (Pi.single i 1) j
  rw [diagonalization, ← synth_scalar]
  congr 1
  funext j
  by_cases h : i = j
  · subst j; simp
  · simp [Pi.single_apply, h, Ne.symm h]

-- Every eigenspace is exactly the coordinate space supported on its eigenvalue.
theorem eigenspace_coordinates (a : ℝ) (t : V) :
    lap (synth t) = (fun i => a*synth t i) ↔
      ∀ i, (eigenvalues i - a)*t i = 0 := by
  rw [diagonalization, ← synth_scalar]
  constructor
  · intro h i
    have hi := congrFun (synth_injective h) i
    nlinarith
  · intro h
    congr 1
    funext i
    have hi := h i
    nlinarith

theorem multiplicity_counts :
    (Finset.univ.filter (fun i => eigenvalues i = 0)).card = 1 ∧
    (Finset.univ.filter (fun i => eigenvalues i = 6/5)).card = 3 ∧
    (Finset.univ.filter (fun i => eigenvalues i = 8/5)).card = 2 ∧
    (Finset.univ.filter (fun i => eigenvalues i = 14/5)).card = 1 := by
  have h0 : Finset.univ.filter (fun i => eigenvalues i = 0) = {0} := by
    ext i; fin_cases i <;> norm_num [eigenvalues]
  have h6 : Finset.univ.filter (fun i => eigenvalues i = 6/5) = {3,4,5} := by
    ext i; fin_cases i <;> norm_num [eigenvalues]
  have h8 : Finset.univ.filter (fun i => eigenvalues i = 8/5) = {1,2} := by
    ext i; fin_cases i <;> norm_num [eigenvalues]
  have h14 : Finset.univ.filter (fun i => eigenvalues i = 14/5) = {6} := by
    ext i; fin_cases i <;> norm_num [eigenvalues]
  rw [h0, h6, h8, h14]
  norm_num

theorem energy_identity (x : V) :
    energy x = 8/5*((x 0)^2+(x 1)^2+(x 2)^2) +
      6/5*((x 3)^2+(x 4)^2+(x 5)^2+(x 6)^2) - 4/5*sa x*sb x := by
  norm_num [energy, weight, sa, sb, Fin.sum_univ_succ]
  ring

theorem energy_lap (x : V) : energy x = ∑ i, x i * lap x i := by
  rw [energy_identity, lap_formula]
  norm_num [form, sa, sb, Fin.sum_univ_succ]
  ring

theorem gap_identity (x : V) (h : ∑ i, x i = 0) :
    energy x - 6/5*normSq x =
      2/5*((x 0)^2+(x 1)^2+(x 2)^2) + 4/5*(sa x)^2 := by
  have hs : sb x = -sa x := by
    norm_num [Fin.sum_univ_succ] at h
    dsimp [sa, sb]
    linarith
  rw [energy_identity, hs]
  norm_num [normSq, sa, Fin.sum_univ_succ]
  ring

theorem sharp_bound (x : V) (h : ∑ i, x i = 0) :
    6/5*normSq x ≤ energy x := by
  have hi := gap_identity x h
  nlinarith [sq_nonneg (x 0), sq_nonneg (x 1), sq_nonneg (x 2), sq_nonneg (sa x)]

theorem equality_iff (x : V) (h : ∑ i, x i = 0) :
    energy x = 6/5*normSq x ↔ x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0 := by
  have hi := gap_identity x h
  constructor
  · intro he
    have h0 := sq_nonneg (x 0)
    have h1 := sq_nonneg (x 1)
    have h2 := sq_nonneg (x 2)
    have hs := sq_nonneg (sa x)
    have hz : (x 0)^2+(x 1)^2+(x 2)^2 = 0 := by nlinarith
    exact ⟨by nlinarith, by nlinarith, by nlinarith⟩
  · rintro ⟨h0, h1, h2⟩
    simp [sa, h0, h1, h2] at hi
    linarith

theorem equality_vectors (p q r : ℝ) :
    let x : V := ![0,0,0,p,q,r,-p-q-r]
    (∑ i, x i = 0) ∧ energy x = 6/5*normSq x := by
  dsimp
  have hz : (∑ i : Fin 7, (![0,0,0,p,q,r,-p-q-r] : V) i) = 0 := by
    simp [Fin.sum_univ_succ]
  exact ⟨hz, (equality_iff _ hz).2 (by simp)⟩

def witness : V := ![0,0,0,1,-1,0,0]
theorem witness_properties : (∑ i, witness i = 0) ∧ normSq witness = 2 ∧
    energy witness = 12/5 := by
  norm_num [witness, normSq, energy, weight, Fin.sum_univ_succ]

theorem best_constant (c : ℝ)
    (hc : ∀ x : V, (∑ i, x i = 0) → c*normSq x ≤ energy x) : c ≤ 6/5 := by
  obtain ⟨hz, hn, he⟩ := witness_properties
  have hh := hc witness hz
  rw [hn, he] at hh
  linarith

end
end Bipartite

#print axioms Bipartite.eigenbasis_eigen
#print axioms Bipartite.reconstruction
#print axioms Bipartite.coordinates_unique
#print axioms Bipartite.eigenspace_coordinates
#print axioms Bipartite.multiplicity_counts
#print axioms Bipartite.energy_lap
#print axioms Bipartite.sharp_bound
#print axioms Bipartite.equality_iff
#print axioms Bipartite.equality_vectors
#print axioms Bipartite.best_constant
