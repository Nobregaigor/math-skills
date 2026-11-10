import Std

namespace Target

inductive Vertex where
  | s | a | t
  deriving DecidableEq

open Vertex

-- These constructors are exactly the three edges in the question.
inductive Edge : Vertex → Vertex → Int → Prop where
  | sa : Edge s a 0
  | aa : Edge a a (-1)
  | st : Edge s t 7

-- Arbitrary finite walks, including the empty walk; repeated vertices allowed.
inductive Walk : Vertex → Vertex → Int → Prop where
  | nil (v) : Walk v v 0
  | cons : Edge u v c → Walk v z d → Walk u z (c + d)

theorem walks_ending_at_t {u : Vertex} {w : Int} (h : Walk u t w) :
    (u = s ∧ w = 7) ∨ (u = t ∧ w = 0) := by
  generalize hz : t = z at h
  induction h with
  | nil v =>
      subst v
      exact Or.inr ⟨rfl, rfl⟩
  | cons e rest ih =>
      cases hz
      have ht := ih rfl
      cases e with
      | sa => simp at ht
      | aa => simp at ht
      | st =>
          rcases ht with ⟨h, _⟩ | ⟨_, h⟩
          · cases h
          · exact Or.inl ⟨rfl, by omega⟩

theorem exact_target_cost (w : Int) : Walk s t w ↔ w = 7 := by
  constructor
  · intro h
    rcases walks_ending_at_t h with ⟨_, hw⟩ | ⟨hs, _⟩
    · exact hw
    · cases hs
  · intro h
    subst w
    exact Walk.cons Edge.st (Walk.nil t)

-- A minimum is attained, and every candidate is bounded below by it.
theorem minimum_is_seven :
    Walk s t 7 ∧ ∀ w, Walk s t w → 7 ≤ w := by
  exact ⟨(exact_target_cost 7).mpr rfl,
    fun w h => by rw [(exact_target_cost w).mp h]; exact Int.le_refl 7⟩

def MinusInfinity : Prop := ∀ bound : Int, ∃ w, Walk s t w ∧ w < bound

theorem not_minus_infinity : ¬ MinusInfinity := by
  intro h
  obtain ⟨w, hw, hlt⟩ := h 7
  have heq := (exact_target_cost w).mp hw
  omega

theorem source_reachable_negative_cycle :
    Walk s a 0 ∧ Edge a a (-1) ∧ (-1 : Int) < 0 := by
  exact ⟨Walk.cons Edge.sa (Walk.nil a), Edge.aa, by decide⟩

-- Target-specific check: the cycle vertex cannot reach the target.
theorem cycle_cannot_reach_target : ¬ ∃ w, Walk a t w := by
  rintro ⟨w, h⟩
  have ht := walks_ending_at_t h
  simp at ht

#print axioms exact_target_cost
#print axioms minimum_is_seven
#print axioms not_minus_infinity
#print axioms source_reachable_negative_cycle
#print axioms cycle_cannot_reach_target

end Target
