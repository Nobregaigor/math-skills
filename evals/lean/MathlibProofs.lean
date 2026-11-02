import Mathlib.Topology.Homeomorph.Lemmas
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Data.Set.Card
import Mathlib.Tactic

/- Checked against Mathlib v4.35.0. No finite discretization of the carriers. -/
namespace MathSkills

noncomputable def compactHomeomorph {X Y : Type*}
    [TopologicalSpace X] [TopologicalSpace Y] [CompactSpace X] [T2Space Y]
    (f : X → Y) (hc : Continuous f) (hb : Function.Bijective f) : X ≃ₜ Y :=
  Continuous.homeoOfEquivCompactToT2 (f := Equiv.ofBijective f hb) hc

theorem compact_inverse_continuous {X Y : Type*}
    [TopologicalSpace X] [TopologicalSpace Y] [CompactSpace X] [T2Space Y]
    (f : X → Y) (hc : Continuous f) (hb : Function.Bijective f) :
    Continuous (compactHomeomorph f hc hb).symm :=
  (compactHomeomorph f hc hb).continuous_invFun

/-- Membership in the union of the recursively generated Cantor--Bernstein layers. -/
inductive Chain {A B : Type*} (f : A → B) (g : B → A) : A → Prop
  | base (a : A) (h : ¬ ∃ b, g b = a) : Chain f g a
  | step (a : A) (h : Chain f g a) : Chain f g (g (f a))

noncomputable def branchMap {A B : Type*} [Nonempty B] (f : A → B) (g : B → A)
    (a : A) : B := by
  classical
  exact if Chain f g a then f a else Function.invFun g a

theorem branchMap_outside {A B : Type*} [Nonempty B] (f : A → B) (g : B → A)
    {a : A} (ha : ¬ Chain f g a) : g (branchMap f g a) = a := by
  classical
  have hr : ∃ b, g b = a := by
    by_contra h
    exact ha (Chain.base a h)
  simpa [branchMap, ha] using Function.invFun_eq hr

theorem branchMap_bijective {A B : Type*} [Nonempty B]
    (f : A → B) (g : B → A) (hf : Function.Injective f)
    (hg : Function.Injective g) : Function.Bijective (branchMap f g) := by
  classical
  constructor
  · intro a a' he
    by_cases ha : Chain f g a <;> by_cases ha' : Chain f g a'
    · apply hf
      simpa [branchMap, ha, ha'] using he
    · have hi := branchMap_outside f g ha'
      have hh : f a = branchMap f g a' := by simpa [branchMap, ha] using he
      exact False.elim (ha' (by rw [← hi, ← hh]; exact Chain.step a ha))
    · have hi := branchMap_outside f g ha
      have hh : branchMap f g a = f a' := by simpa [branchMap, ha'] using he
      exact False.elim (ha (by rw [← hi, hh]; exact Chain.step a' ha'))
    · simpa [branchMap_outside f g ha, branchMap_outside f g ha'] using congrArg g he
  · intro b
    by_cases hb : Chain f g (g b)
    · generalize he : g b = a at hb
      cases hb with
      | base a h => exact False.elim (h ⟨b, he⟩)
      | step a ha =>
        exact ⟨a, by simpa [branchMap, ha] using (hg he).symm⟩
    · exact ⟨g b, hg (branchMap_outside f g hb)⟩

/-- Empty codomains are handled separately; no nonemptiness premise on the theorem. -/
theorem cantor_bernstein {A B : Type*} (f : A → B) (g : B → A)
    (hf : Function.Injective f) (hg : Function.Injective g) :
    ∃ h : A → B, Function.Bijective h := by
  classical
  cases isEmpty_or_nonempty B with
  | inl h =>
    have : IsEmpty A := Function.isEmpty f
    exact ⟨f, ⟨hf, fun b => isEmptyElim b⟩⟩
  | inr h => exact ⟨branchMap f g, branchMap_bijective f g hf hg⟩

/-- The default Pi norm is the sup norm; `toLp 2` installs the Euclidean norm. -/
theorem sup_euclidean_comparison {d : ℕ} (x : Fin d → ℝ) :
    ‖x‖ ≤ ‖WithLp.toLp 2 x‖ ∧
    ‖WithLp.toLp 2 x‖ ≤ Real.sqrt d * ‖x‖ := by
  let e : EuclideanSpace ℝ (Fin d) := WithLp.toLp 2 x
  have he : ‖e‖ ^ 2 = ∑ i, ‖x i‖ ^ 2 := EuclideanSpace.norm_sq_eq e
  constructor
  · apply (pi_norm_le_iff_of_nonneg (norm_nonneg e)).2
    intro i
    have hi : ‖x i‖ ^ 2 ≤ ∑ j, ‖x j‖ ^ 2 :=
      Finset.single_le_sum (fun j _ => sq_nonneg ‖x j‖) (Finset.mem_univ i)
    have := norm_nonneg (x i)
    have := norm_nonneg e
    change ‖x i‖ ≤ ‖e‖
    nlinarith
  · have hs : (∑ i, ‖x i‖ ^ 2) ≤ (d : ℝ) * ‖x‖ ^ 2 := by
      calc
        _ ≤ ∑ _ : Fin d, ‖x‖ ^ 2 := Finset.sum_le_sum fun i _ =>
          (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).2 (norm_le_pi_norm x i)
        _ = _ := by simp
    have hd : (Real.sqrt d) ^ 2 = (d : ℝ) := Real.sq_sqrt (Nat.cast_nonneg d)
    have hn : 0 ≤ Real.sqrt d * ‖x‖ := mul_nonneg (Real.sqrt_nonneg _) (norm_nonneg _)
    change ‖e‖ ≤ _
    nlinarith [norm_nonneg e]

theorem zero_dimension (x : Fin 0 → ℝ) :
    ‖x‖ = 0 ∧ ‖WithLp.toLp 2 x‖ = 0 := by
  have hx : x = 0 := Subsingleton.elim _ _
  subst x
  simp

theorem all_ones_sharp (d : ℕ) :
    ‖WithLp.toLp 2 (fun _ : Fin d => (1 : ℝ))‖ = Real.sqrt d := by
  rw [EuclideanSpace.norm_eq]
  simp

theorem sup_ones (d : ℕ) [NeZero d] : ‖fun _ : Fin d => (1 : ℝ)‖ = 1 := by simp

theorem coordinate_sharp {d : ℕ} (i : Fin d) :
    ‖(Pi.single i (1 : ℝ) : Fin d → ℝ)‖ = 1 ∧
    ‖WithLp.toLp 2 (Pi.single i (1 : ℝ) : Fin d → ℝ)‖ = 1 := by
  constructor
  · simp [Pi.norm_single]
  · rw [EuclideanSpace.norm_eq]
    simp [Pi.single_apply]

theorem two_ones_diagnostic :
    ‖fun _ : Fin 2 => (1 : ℝ)‖ = 1 ∧
    ¬ ‖WithLp.toLp 2 (fun _ : Fin 2 => (1 : ℝ))‖ ≤ 1 := by
  refine ⟨by simp, ?_⟩
  rw [all_ones_sharp]
  norm_num

def Primal (x y : ℝ) : Prop := 0 ≤ x ∧ 0 ≤ y ∧ 4 ≤ x+y ∧ 6 ≤ 3*x+y
def Dual (u v : ℝ) : Prop := 0 ≤ u ∧ 0 ≤ v ∧ u+3*v ≤ 3 ∧ u+v ≤ 2

theorem lp_weak_duality {x y u v : ℝ} (hp : Primal x y) (hd : Dual u v) :
    4*u + 6*v ≤ 3*x + 2*y := by
  rcases hp with ⟨hx, hy, h1, h2⟩
  rcases hd with ⟨hu, hv, h3, h4⟩
  nlinarith [mul_nonneg hu (sub_nonneg.mpr h1), mul_nonneg hv (sub_nonneg.mpr h2),
    mul_nonneg hx (sub_nonneg.mpr h3), mul_nonneg hy (sub_nonneg.mpr h4)]

theorem lp_optima : Primal 1 3 ∧ Dual (3/2) (1/2) ∧
    (∀ x y : ℝ, Primal x y → 9 ≤ 3*x+2*y) ∧
    (∀ u v : ℝ, Dual u v → 4*u+6*v ≤ 9) := by
  have hp : Primal 1 3 := by norm_num [Primal]
  have hd : Dual (3/2) (1/2) := by norm_num [Dual]
  refine ⟨hp, hd, ?_, ?_⟩
  · intro x y h
    have := lp_weak_duality h hd
    norm_num at this ⊢
    linarith
  · intro u v h
    have := lp_weak_duality hp h
    norm_num at this ⊢
    linarith

theorem lp_primal_unique {x y : ℝ} (hp : Primal x y) (he : 3*x+2*y=9) :
    x=1 ∧ y=3 := by
  rcases hp with ⟨hx, hy, h1, h2⟩
  constructor <;> linarith

theorem lp_dual_unique {u v : ℝ} (hd : Dual u v) (he : 4*u+6*v=9) :
    u=3/2 ∧ v=1/2 := by
  rcases hd with ⟨hu, hv, h1, h2⟩
  constructor <;> linarith

theorem scalar_invalid_dual : (1 : ℝ) ≤ 2 ∧ 0 ≤ (2 : ℝ) ∧
    ¬ (0 ≤ (2 : ℝ) ∧ (2 : ℝ) ≤ 1) := by norm_num

theorem scalar_weak_duality {x y : ℝ} (hx : 1 ≤ x ∧ 0 ≤ x)
    (hy : 0 ≤ y ∧ y ≤ 1) : y ≤ x := le_trans hy.2 hx.1

theorem scalar_optimum : (1 ≤ (1 : ℝ) ∧ 0 ≤ (1 : ℝ)) ∧
    (0 ≤ (1 : ℝ) ∧ (1 : ℝ) ≤ 1) ∧
    (∀ x : ℝ, 1 ≤ x ∧ 0 ≤ x → 1 ≤ x) ∧
    (∀ y : ℝ, 0 ≤ y ∧ y ≤ 1 → y ≤ 1) := by
  refine ⟨by norm_num, by norm_num, fun _ h => h.1, fun _ h => h.2⟩

theorem scalar_unique (x : ℝ) : (1 ≤ x ∧ 0 ≤ x ∧ x ≤ 1) ↔ x=1 := by
  constructor
  · intro h
    linarith [h.1, h.2.2]
  · intro h
    subst x
    norm_num

theorem rational_sole_solution (x : ℝ) :
    (x ≠ 3 ∧ (x^2-9)/(x-3)=5) ↔ x=2 := by
  constructor
  · rintro ⟨hx, he⟩
    have hz : x-3 ≠ 0 := sub_ne_zero.mpr hx
    have hh := (div_eq_iff hz).mp he
    have hf : (x-3)*(x-2)=0 := by nlinarith
    rcases mul_eq_zero.mp hf with h | h
    · exact False.elim (hz h)
    · linarith
  · intro h
    subst x
    norm_num

end MathSkills

-- Exact-type consumers make carrier, premises, and conclusion visible at the audit boundary.
example {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [CompactSpace X] [T2Space Y] (f : X → Y) (hc : Continuous f)
    (hb : Function.Bijective f) : Continuous (MathSkills.compactHomeomorph f hc hb).symm :=
  MathSkills.compact_inverse_continuous f hc hb
example {A B : Type*} (f : A → B) (g : B → A)
    (hf : Function.Injective f) (hg : Function.Injective g) :
    ∃ h : A → B, Function.Bijective h := MathSkills.cantor_bernstein f g hf hg
example (d : ℕ) (x : Fin d → ℝ) :
    ‖x‖ ≤ ‖WithLp.toLp 2 x‖ ∧ ‖WithLp.toLp 2 x‖ ≤ Real.sqrt d * ‖x‖ :=
  MathSkills.sup_euclidean_comparison x
example (x y u v : ℝ) (hp : MathSkills.Primal x y) (hd : MathSkills.Dual u v) :
    4*u+6*v ≤ 3*x+2*y := MathSkills.lp_weak_duality hp hd
example (x : ℝ) (h : 1 ≤ x ∧ 0 ≤ x ∧ x ≤ 1) : x=1 :=
  (MathSkills.scalar_unique x).mp h
example (x : ℝ) : (x ≠ 3 ∧ (x^2-9)/(x-3)=5) ↔ x=2 :=
  MathSkills.rational_sole_solution x

#print axioms MathSkills.compactHomeomorph
#print axioms MathSkills.compact_inverse_continuous
#print axioms MathSkills.branchMap_outside
#print axioms MathSkills.branchMap_bijective
#print axioms MathSkills.cantor_bernstein
#print axioms MathSkills.sup_euclidean_comparison
#print axioms MathSkills.zero_dimension
#print axioms MathSkills.all_ones_sharp
#print axioms MathSkills.sup_ones
#print axioms MathSkills.coordinate_sharp
#print axioms MathSkills.two_ones_diagnostic
#print axioms MathSkills.lp_weak_duality
#print axioms MathSkills.lp_optima
#print axioms MathSkills.lp_primal_unique
#print axioms MathSkills.lp_dual_unique
#print axioms MathSkills.scalar_invalid_dual
#print axioms MathSkills.scalar_weak_duality
#print axioms MathSkills.scalar_optimum
#print axioms MathSkills.scalar_unique
#print axioms MathSkills.rational_sole_solution
