import Mathlib
noncomputable section
namespace Bipartite
abbrev V := Fin 7 → ℝ
def sa (x : V) := x 0 + x 1 + x 2
def sb (x : V) := x 3 + x 4 + x 5 + x 6
def normSq (x : V) := ∑ i, x i ^ 2
def energy (x : V) := (2/5 : ℝ) * ((x 0 - x 3)^2 + (x 0 - x 4)^2 + (x 0 - x 5)^2 + (x 0 - x 6)^2 + (x 1 - x 3)^2 + (x 1 - x 4)^2 + (x 1 - x 5)^2 + (x 1 - x 6)^2 + (x 2 - x 3)^2 + (x 2 - x 4)^2 + (x 2 - x 5)^2 + (x 2 - x 6)^2)
def lap (x : V) : V := ![8/5*x 0-2/5*sb x, 8/5*x 1-2/5*sb x,
  8/5*x 2-2/5*sb x, 6/5*x 3-2/5*sa x, 6/5*x 4-2/5*sa x,
  6/5*x 5-2/5*sa x, 6/5*x 6-2/5*sa x]
-- Columns: constant, two differences on A, three differences on B, contrast.
def synth (c : V) : V := ![c 0+c 1+4*c 6, c 0+c 2+4*c 6,
  c 0-c 1-c 2+4*c 6, c 0+c 3-3*c 6, c 0+c 4-3*c 6,
  c 0+c 5-3*c 6, c 0-c 3-c 4-c 5-3*c 6]
def coords (x : V) : V := ![(sa x+sb x)/7,
  x 0-sa x/3, x 1-sa x/3, x 3-sb x/4, x 4-sb x/4,
  x 5-sb x/4, (sa x/3-sb x/4)/7]
def eigenvalues : V := ![0, 8/5, 8/5, 6/5, 6/5, 6/5, 14/5]
theorem synth_coords (x : V) : synth (coords x) = x := by
  ext i; fin_cases i <;> simp [synth, coords, sa, sb] <;> ring
theorem coords_synth (c : V) : coords (synth c) = c := by
  ext i; fin_cases i <;> simp [synth, coords, sa, sb] <;> ring
theorem diagonalization (c : V) :
    lap (synth c) = synth (fun i => eigenvalues i * c i) := by
  ext i; fin_cases i <;> simp [lap, synth, eigenvalues, sa, sb] <;> ring
theorem complete (x : V) : ∃! c : V, synth c = x := by
  refine ⟨coords x, synth_coords x, ?_⟩
  intro c h
  rw [← coords_synth c, h]
theorem eigen_equation (x : V) (t : ℝ) :
    lap x = (fun i => t * x i) ↔
    ∀ i, (eigenvalues i - t) * coords x i = 0 := by
  have hs : synth (fun i => t * coords x i) = (fun i => t * x i) := by
    conv_rhs => rw [← synth_coords x]
    ext i; fin_cases i <;> simp [synth] <;> ring
  rw [← hs, ← synth_coords x, diagonalization]
  constructor
  · intro h i
    have hh := congrFun (congrArg coords h) i
    simp only [coords_synth] at hh
    rw [coords_synth]
    nlinarith [hh]
  · intro h
    congr 1
    ext i
    have hh := h i
    rw [coords_synth] at hh ⊢
    nlinarith [hh]

theorem gap (x : V) (h : sa x + sb x = 0) :
    energy x - (6/5)*normSq x =
      (2/5)*(x 0^2+x 1^2+x 2^2) + (4/5)*(sa x)^2 := by
  simp [energy, normSq, Fin.sum_univ_succ, sa, sb] at *
  have hm := congrArg (fun t : ℝ => t * (x 0+x 1+x 2)) h
  nlinarith only [hm]
theorem bound (x : V) (h : sa x + sb x = 0) :
    (6/5)*normSq x ≤ energy x := by
  have := gap x h
  nlinarith [sq_nonneg (x 0), sq_nonneg (x 1), sq_nonneg (x 2), sq_nonneg (sa x)]
theorem equality (x : V) (h : sa x + sb x = 0) :
    energy x = (6/5)*normSq x ↔ x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0 ∧ sb x = 0 := by
  have hg := gap x h
  constructor
  · intro he
    have h0 : x 0 = 0 := by nlinarith [sq_nonneg (x 0), sq_nonneg (x 1), sq_nonneg (x 2), sq_nonneg (sa x)]
    have h1 : x 1 = 0 := by nlinarith [sq_nonneg (x 1), sq_nonneg (x 2), sq_nonneg (sa x)]
    have h2 : x 2 = 0 := by nlinarith [sq_nonneg (x 2), sq_nonneg (sa x)]
    exact ⟨h0, h1, h2, by simpa [sa, h0, h1, h2] using h⟩
  · rintro ⟨h0,h1,h2,hb⟩
    simp [sa, h0, h1, h2] at hg
    linarith
 theorem optimal (c : ℝ)
    (hc : ∀ x : V, sa x + sb x = 0 → c * normSq x ≤ energy x) : c ≤ 6/5 := by
  have hh := hc ![0,0,0,1,-1,0,0] (by norm_num [sa,sb])
  norm_num [normSq, energy, Fin.sum_univ_succ] at hh
  linarith
theorem quadratic_form (x : V) : energy x = ∑ i, x i * lap x i := by
  simp [energy, lap, sa, sb, Fin.sum_univ_succ]
  ring
theorem mean_zero (x : V) : (∑ i, x i) = 0 ↔ sa x + sb x = 0 := by
  simp [Fin.sum_univ_succ, sa, sb]
  constructor <;> intro h <;> linarith
theorem multiplicities :
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 0)).card = 1 ∧
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 6/5)).card = 3 ∧
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 8/5)).card = 2 ∧
    (Finset.univ.filter (fun i : Fin 7 => eigenvalues i = 14/5)).card = 1 := by
  have hu : (Finset.univ : Finset (Fin 7)) = {0,1,2,3,4,5,6} := by decide
  rw [hu]
  norm_num [eigenvalues, Finset.filter_insert, Finset.filter_singleton]
end Bipartite
#print axioms Bipartite.complete
#print axioms Bipartite.diagonalization
#print axioms Bipartite.eigen_equation
#print axioms Bipartite.bound
#print axioms Bipartite.equality
#print axioms Bipartite.optimal
#print axioms Bipartite.multiplicities

