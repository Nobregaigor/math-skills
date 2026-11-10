import Mathlib
noncomputable section
namespace Bipartite
abbrev V := Fin 7 → ℝ
-- Vertices 0,1,2 form the first part.
def weight (i j : Fin 7) : ℝ := if (i.val < 3 ∧ ¬ j.val < 3) ∨ (j.val < 3 ∧ ¬ i.val < 3) then 2/5 else 0
def lap (x : V) (i : Fin 7) : ℝ := ∑ j, weight i j * (x i - x j)
def energy (x : V) : ℝ := ∑ i, ∑ j, if i < j then weight i j * (x i - x j)^2 else 0
def normSq (x : V) : ℝ := ∑ i, (x i)^2
def total (x : V) : ℝ := ∑ i, x i
def synth (c : V) : V := ![c 0+c 1+4*c 6, c 0+c 2+4*c 6,
  c 0-c 1-c 2+4*c 6, c 0+c 3-3*c 6, c 0+c 4-3*c 6,
  c 0+c 5-3*c 6, c 0-c 3-c 4-c 5-3*c 6]
def coords (x : V) : V :=
  let a := (x 0+x 1+x 2)/3
  let b := (x 3+x 4+x 5+x 6)/4
  ![(3*a+4*b)/7, x 0-a, x 1-a, x 3-b, x 4-b, x 5-b, (a-b)/7]
def eigenvalues : V := ![0, 8/5, 8/5, 6/5, 6/5, 6/5, 14/5]

 theorem coords_synth (c : V) : coords (synth c) = c := by
  ext i; fin_cases i <;> simp [coords, synth] <;> ring
 theorem synth_coords (x : V) : synth (coords x) = x := by
  ext i; fin_cases i <;> simp [coords, synth] <;> ring

 def decomposition : V ≃ₗ[ℝ] V where
  toFun := synth
  invFun := coords
  left_inv := coords_synth
  right_inv := synth_coords
  map_add' c d := by ext i; fin_cases i <;> simp [synth] <;> ring
  map_smul' r c := by ext i; fin_cases i <;> simp [synth] <;> ring

 theorem diagonalization (c : V) : lap (synth c) = synth (fun i => eigenvalues i * c i) := by
  ext i; fin_cases i <;> norm_num [lap, weight, synth, eigenvalues, Fin.sum_univ_succ] <;> ring

 theorem eigenvector_iff (x : V) (μ : ℝ) :
    lap x = (fun i => μ * x i) ↔ ∀ i, (eigenvalues i - μ) * coords x i = 0 := by
  have hx := synth_coords x
  constructor
  · intro h
    have hh : synth (fun i => eigenvalues i * coords x i) = synth (fun i => μ * coords x i) := by
      rw [← diagonalization, hx]
      change lap x = decomposition (μ • coords x)
      rw [decomposition.map_smul]
      change lap x = μ • synth (coords x)
      rw [hx]
      exact h
    have hi := congrArg coords hh
    simp only [coords_synth] at hi
    intro i
    have := congrFun hi i
    nlinarith
  · intro h
    rw [← hx, diagonalization]
    have hi : (fun i => eigenvalues i * coords x i) = μ • coords x := by
      ext i
      have := h i
      change eigenvalues i * coords x i = μ * coords x i
      nlinarith
    rw [hi]
    change decomposition (μ • coords x) = _
    rw [decomposition.map_smul]
    rfl

 theorem total_synth (c : V) : total (synth c) = 7*c 0 := by
  simp [total, synth, Fin.sum_univ_succ]; ring
 theorem gap (c : V) : energy (synth c) - (6/5)*normSq (synth c) =
    (2/5)*((c 1)^2+(c 2)^2+(c 1+c 2)^2) + (672/5)*(c 6)^2 - (42/5)*(c 0)^2 := by
  norm_num [energy, normSq, weight, synth, Fin.sum_univ_succ]
  ring

 theorem bound (x : V) (h : total x = 0) : (6/5)*normSq x ≤ energy x := by
  have ht := total_synth (coords x)
  rw [synth_coords, h] at ht
  have hg := gap (coords x)
  rw [synth_coords] at hg
  have h0 : coords x 0 = 0 := by linarith
  rw [h0] at hg
  nlinarith [sq_nonneg (coords x 1), sq_nonneg (coords x 2),
    sq_nonneg (coords x 1+coords x 2), sq_nonneg (coords x 6)]

 theorem equality_iff (x : V) (h : total x = 0) :
    energy x = (6/5)*normSq x ↔ x 0=0 ∧ x 1=0 ∧ x 2=0 ∧ x 3+x 4+x 5+x 6=0 := by
  have ht := total_synth (coords x)
  rw [synth_coords, h] at ht
  have h0 : coords x 0 = 0 := by linarith
  have hg := gap (coords x)
  rw [synth_coords, h0] at hg
  constructor
  · intro he
    have hz : coords x 1=0 ∧ coords x 2=0 ∧ coords x 6=0 := by
      have h1 := sq_nonneg (coords x 1)
      have h2 := sq_nonneg (coords x 2)
      have h3 := sq_nonneg (coords x 1+coords x 2)
      have h6 := sq_nonneg (coords x 6)
      have : (coords x 1)^2=0 ∧ (coords x 2)^2=0 ∧ (coords x 6)^2=0 := by
        constructor <;> [nlinarith; constructor <;> nlinarith]
      exact ⟨(sq_eq_zero_iff).mp this.1, (sq_eq_zero_iff).mp this.2.1, (sq_eq_zero_iff).mp this.2.2⟩
    have hx := synth_coords x
    have hh0 := congrFun hx 0
    have hh1 := congrFun hx 1
    have hh2 := congrFun hx 2
    simp [synth, h0, hz.1, hz.2.1, hz.2.2] at hh0 hh1 hh2
    refine ⟨hh0.symm, hh1.symm, hh2.symm, ?_⟩
    simp [total, Fin.sum_univ_succ] at h
    linarith
  · rintro ⟨ha,hb,hc,hd⟩
    have hz : coords x 1=0 ∧ coords x 2=0 ∧ coords x 6=0 := by
      simp [coords, ha,hb,hc,hd]
    rw [hz.1, hz.2.1, hz.2.2] at hg
    linarith

 theorem sharp (c : ℝ) (hc : ∀ x : V, total x = 0 → c*normSq x ≤ energy x) : c ≤ 6/5 := by
  have hh := hc ![0,0,0,1,-1,0,0] (by norm_num [total, Fin.sum_univ_succ])
  norm_num [normSq, energy, weight, Fin.sum_univ_succ] at hh
  linarith

-- An actual basis, indexed by the seven listed eigenvalues.
noncomputable def eigenbasis : Module.Basis (Fin 7) ℝ V :=
  (Pi.basisFun ℝ (Fin 7)).map decomposition

theorem basis_eigen (i : Fin 7) :
    lap (eigenbasis i) = fun j => eigenvalues i * eigenbasis i j := by
  apply (eigenvector_iff _ _).mpr
  intro j
  have hh : coords (eigenbasis i) = Pi.single i 1 := by
    change decomposition.symm (decomposition ((Pi.basisFun ℝ (Fin 7)) i)) = _
    simp [Pi.basisFun_apply]
  rw [hh]
  by_cases h : j = i
  · subst j; simp
  · simp [Ne.symm h]

theorem multiplicities :
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 0)).card = 1 ∧
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 6/5)).card = 3 ∧
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 8/5)).card = 2 ∧
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 14/5)).card = 1 := by
  classical
  rw [show (Finset.univ : Finset (Fin 7)) = {0,1,2,3,4,5,6} by decide]
  norm_num [eigenvalues, Finset.filter_insert, Finset.filter_singleton]

theorem complete_spectrum (μ : ℝ) :
    (∃ x : V, x ≠ 0 ∧ lap x = fun i => μ*x i) ↔
      μ=0 ∨ μ=6/5 ∨ μ=8/5 ∨ μ=14/5 := by
  constructor
  · rintro ⟨x, hn, hx⟩
    by_contra h
    have hc : coords x = 0 := by
      ext i
      have he := (eigenvector_iff x μ).mp hx i
      have hd : eigenvalues i - μ ≠ 0 := by
        apply sub_ne_zero.mpr
        intro he
        apply h
        fin_cases i <;> norm_num [eigenvalues] at he <;> aesop
      exact (mul_eq_zero.mp he).resolve_left hd
    apply hn
    have hh := synth_coords x
    rw [hc] at hh
    calc
      x = synth 0 := hh.symm
      _ = 0 := by ext i; fin_cases i <;> norm_num [synth]
  · intro h
    rcases h with h | h | h | h <;> subst μ
    · exact ⟨eigenbasis 0, eigenbasis.ne_zero 0, by simpa [eigenvalues] using basis_eigen 0⟩
    · exact ⟨eigenbasis 3, eigenbasis.ne_zero 3, by simpa [eigenvalues] using basis_eigen 3⟩
    · exact ⟨eigenbasis 1, eigenbasis.ne_zero 1, by simpa [eigenvalues] using basis_eigen 1⟩
    · exact ⟨eigenbasis 6, eigenbasis.ne_zero 6, by simpa [eigenvalues] using basis_eigen 6⟩

#print axioms complete_spectrum
#print axioms diagonalization
#print axioms eigenvector_iff
#print axioms basis_eigen
#print axioms multiplicities
#print axioms bound
#print axioms equality_iff
#print axioms sharp
end Bipartite
