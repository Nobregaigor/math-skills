import Mathlib.LinearAlgebra.Charpoly.ToMatrix
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

noncomputable section
namespace K34
open Matrix Polynomial
abbrev V := Fin 7 → ℝ

def A : Matrix (Fin 7) (Fin 7) ℝ :=
  Matrix.of fun i j => if (i.val < 3 ↔ j.val < 3) then 0 else 2/5

def L := diagonal (fun i => ∑ j, A i j) - A

def vals : V := ![0, 8/5, 8/5, 6/5, 6/5, 6/5, 14/5]

def leftSum (x : V) := x 0 + x 1 + x 2
def rightSum (x : V) := x 3 + x 4 + x 5 + x 6

def mix (t : V) : V :=
  let a := t 0 + 4*t 6
  let b := t 0 - 3*t 6
  ![a+t 1, a+t 2, a-t 1-t 2, b+t 3, b+t 4, b+t 5, b-t 3-t 4-t 5]

def splitVec (x : V) : V :=
  let a := leftSum x / 3
  let b := rightSum x / 4
  ![(3*a+4*b)/7, x 0-a, x 1-a, x 3-b, x 4-b, x 5-b, (a-b)/7]

def coords : V ≃ₗ[ℝ] V where
  toFun := mix
  invFun := splitVec
  left_inv := by
    intro x
    funext i
    fin_cases i <;> simp [splitVec, mix, leftSum, rightSum] <;> ring
  right_inv := by
    intro x
    funext i
    fin_cases i <;> simp [splitVec, mix, leftSum, rightSum] <;> ring
  map_add' := by
    intro x y
    funext i
    fin_cases i <;> simp [mix] <;> ring
  map_smul' := by
    intro c x
    funext i
    fin_cases i <;> simp [mix] <;> ring

theorem diagonalization (t : V) :
    L *ᵥ coords t = coords (fun i => vals i * t i) := by
  change L *ᵥ mix t = mix (fun i => vals i * t i)
  rw [L, sub_mulVec]
  funext i
  rw [Pi.sub_apply, mulVec_diagonal]
  fin_cases i <;> norm_num [A, mulVec, dotProduct, Fin.sum_univ_succ, mix, vals] <;> ring

theorem spectrum :
    L.charpoly = X * (X - C (8/5 : ℝ))^2 * (X - C (6/5 : ℝ))^3 *
      (X - C (14/5 : ℝ)) := by
  have hd : L.toLin' = coords.conj (diagonal vals).toLin' := by
    apply LinearMap.ext
    intro x
    obtain ⟨t, rfl⟩ := coords.surjective x
    rw [LinearEquiv.conj_apply_apply, coords.symm_apply_apply, toLin'_apply,
      toLin'_apply, diagonalization]
    apply congrArg coords
    funext i
    exact (mulVec_diagonal vals t i).symm
  rw [← Matrix.charpoly_toLin', hd, LinearEquiv.charpoly_conj,
    Matrix.charpoly_toLin', Matrix.charpoly_diagonal]
  simp [Fin.prod_univ_succ, vals]
  ring

def energy (x : V) := ∑ i, ∑ j, if i < j then A i j * (x i - x j)^2 else 0
def mass (x : V) := ∑ i, (x i)^2

theorem gap (x : V) (h : ∑ i, x i = 0) :
    energy x - 6/5 * mass x =
      2/5 * ((x 0)^2 + (x 1)^2 + (x 2)^2) + 4/5 * (leftSum x)^2 := by
  norm_num [energy, mass, A, Fin.sum_univ_succ, leftSum] at *
  linear_combination -4/5 * (x 0 + x 1 + x 2) * h

theorem bound (x : V) (h : ∑ i, x i = 0) : 6/5 * mass x ≤ energy x := by
  apply sub_nonneg.mp
  rw [gap x h]
  positivity

theorem equality (x : V) (h : ∑ i, x i = 0) :
    energy x = 6/5 * mass x ↔ x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0 ∧ rightSum x = 0 := by
  rw [← sub_eq_zero, gap x h]
  constructor
  · intro hz
    have h0 : x 0 = 0 := by nlinarith [sq_nonneg (leftSum x), sq_nonneg (x 1), sq_nonneg (x 2)]
    have h1 : x 1 = 0 := by nlinarith [sq_nonneg (leftSum x), sq_nonneg (x 0), sq_nonneg (x 2)]
    have h2 : x 2 = 0 := by nlinarith [sq_nonneg (leftSum x), sq_nonneg (x 0), sq_nonneg (x 1)]
    refine ⟨h0,h1,h2,?_⟩
    simp [Fin.sum_univ_succ, h0,h1,h2] at h
    unfold rightSum
    linarith
  · rintro ⟨h0,h1,h2,_⟩
    simp [leftSum,h0,h1,h2]

def witness : V := ![0,0,0,1,-1,0,0]
theorem attained : (∑ i, witness i) = 0 ∧ mass witness = 2 ∧ energy witness = 12/5 := by
  norm_num [energy, mass, A, Fin.sum_univ_succ, witness]

theorem best : IsGreatest {c : ℝ | ∀ x : V, (∑ i, x i) = 0 → c * mass x ≤ energy x}
    (6/5) := by
  refine ⟨bound, ?_⟩
  intro c hc
  have hw := hc witness attained.1
  rw [attained.2.1, attained.2.2] at hw
  linarith
end K34
