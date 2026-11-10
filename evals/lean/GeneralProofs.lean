import Std

namespace GeneralProofs

/- The extra estimate is a real logical premise, not typing metadata. -/
structure GoodInput (B : Prop) : Prop where
  estimate : B

theorem repairHiddenPremise {H B C : Prop}
    (estimate : H → B) (helper : H → GoodInput B → C) : H → C :=
  fun h => helper h ⟨estimate h⟩

example {H B C : Prop} (estimate : H → B)
    (helper : H → GoodInput B → C) : H → C :=
  repairHiddenPremise estimate helper

-- An imported estimate does not change the type of the old export.
/--
error: Type mismatch
  helper
has type
  H → GoodInput B → C
but is expected to have type
  H → C
-/
#guard_msgs (error) in
example {H B C : Prop} (_estimate : H → B)
    (helper : H → GoodInput B → C) : H → C := helper

/- A suffix starts at original position offset. Each constructor consumes
exactly one input cell; take records that cell's original index. -/
inductive Selection : Nat → List Nat → List Nat → Nat → Prop where
  | nil (offset) : Selection offset [] [] 0
  | skip {offset a xs indices total} :
      Selection (offset + 1) xs indices total →
      Selection offset (a :: xs) indices total
  | take {offset a xs indices total} :
      Selection (offset + 1) xs indices total →
      Selection offset (a :: xs) (offset :: indices) (a + total)

-- Boolean entry for a suffix; a table can evaluate this acyclic recurrence.
def subsetDP : List Nat → Nat → Bool
  | [], target => decide (target = 0)
  | a :: xs, target => subsetDP xs target ||
      (decide (a ≤ target) && subsetDP xs (target - a))

theorem subsetDP_correct (xs : List Nat) (offset target : Nat) :
    subsetDP xs target = true ↔ ∃ indices, Selection offset xs indices target := by
  induction xs generalizing offset target with
  | nil =>
    simp only [subsetDP, decide_eq_true_eq]
    constructor
    · intro ht
      subst target
      exact ⟨[], Selection.nil offset⟩
    · rintro ⟨indices, hs⟩
      cases hs
      rfl
  | cons a xs ih =>
    simp only [subsetDP, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]
    constructor
    · intro h
      rcases h with h | ⟨ha, h⟩
      · obtain ⟨indices, hs⟩ := (ih (offset + 1) target).mp h
        exact ⟨indices, Selection.skip hs⟩
      · obtain ⟨indices, hs⟩ := (ih (offset + 1) (target - a)).mp h
        have ht : a + (target - a) = target := by omega
        exact ⟨offset :: indices, ht ▸ Selection.take hs⟩
    · rintro ⟨indices, hs⟩
      cases hs with
      | skip hs => exact Or.inl ((ih _ _).mpr ⟨_, hs⟩)
      | take hs =>
        right
        constructor
        · omega
        · simpa using (ih _ _).mpr ⟨_, hs⟩

-- Reconstruct one witness while evaluating the same recurrence.
def reconstruct : Nat → List Nat → Nat → Option (List Nat)
  | _, [], target => if target = 0 then some [] else none
  | offset, a :: xs, target =>
    match reconstruct (offset + 1) xs target with
    | some indices => some indices
    | none => if a ≤ target then
        (reconstruct (offset + 1) xs (target - a)).map (offset :: ·)
      else none

theorem reconstruct_sound (xs : List Nat) (offset target : Nat) (indices : List Nat)
    (h : reconstruct offset xs target = some indices) :
    Selection offset xs indices target := by
  induction xs generalizing offset target indices with
  | nil =>
    simp only [reconstruct] at h
    split at h
    · rename_i ht
      subst target
      cases h
      exact Selection.nil offset
    · contradiction
  | cons a xs ih =>
    simp only [reconstruct] at h
    split at h
    · rename_i found he
      cases h
      exact Selection.skip (ih _ _ _ he)
    · split at h
      · rename_i ha
        cases he : reconstruct (offset + 1) xs (target - a) with
        | none => simp [he] at h
        | some found =>
          simp only [he, Option.map_some, Option.some.injEq] at h
          subst indices
          have ht : a + (target - a) = target := by omega
          exact ht ▸ Selection.take (ih _ _ _ he)
      · contradiction

theorem reconstruct_complete (xs : List Nat) (offset target : Nat) :
    (reconstruct offset xs target).isSome = subsetDP xs target := by
  induction xs generalizing offset target with
  | nil => simp [reconstruct, subsetDP]; split <;> simp_all
  | cons a xs ih =>
    simp only [reconstruct, subsetDP]
    cases he : reconstruct (offset + 1) xs target with
    | some found =>
      have hd : subsetDP xs target = true := by
        have := ih (offset + 1) target
        simpa [he] using this.symm
      simp [hd]
    | none =>
      have hd : subsetDP xs target = false := by
        have := ih (offset + 1) target
        simpa [he] using this.symm
      simp only [hd, Bool.false_or]
      split
      · rename_i ha
        simp [ha, ih]
      · rename_i ha
        simp [ha]

example : reconstruct 0 [6, 9, 12, 20] 29 = some [1, 3] := by decide
example (xs : List Nat) (target : Nat) : subsetDP xs target = true ↔
    ∃ indices, Selection 0 xs indices target := subsetDP_correct xs 0 target

-- Independently expose the numerical meaning as a sublist of tagged inputs.
def tagged : Nat → List Nat → List (Nat × Nat)
  | _, [] => []
  | offset, a :: xs => (offset, a) :: tagged (offset + 1) xs

theorem selection_semantics {offset xs indices total}
    (h : Selection offset xs indices total) :
    ∃ pairs : List (Nat × Nat), pairs.Sublist (tagged offset xs) ∧
      pairs.map Prod.fst = indices ∧ (pairs.map Prod.snd).sum = total := by
  induction h with
  | nil offset => exact ⟨[], List.Sublist.refl [], rfl, rfl⟩
  | @skip offset a xs indices total h ih =>
    obtain ⟨pairs, sub, ids, sum⟩ := ih
    exact ⟨pairs, List.Sublist.cons (offset, a) sub, ids, sum⟩
  | @take offset a xs indices total h ih =>
    obtain ⟨pairs, sub, ids, sum⟩ := ih
    refine ⟨(offset, a) :: pairs, List.Sublist.cons_cons (offset, a) sub, ?_, ?_⟩
    · simp [ids]
    · simp [sum]

theorem selection_bounds {offset xs indices total}
    (h : Selection offset xs indices total) :
    ∀ i ∈ indices, offset ≤ i ∧ i < offset + xs.length := by
  induction h with
  | nil => simp
  | skip h ih =>
    intro i hi
    obtain ⟨lo, up⟩ := ih i hi
    simp only [List.length_cons]
    omega
  | take h ih =>
    intro i hi
    simp only [List.mem_cons] at hi
    rcases hi with rfl | hi
    · simp
    · obtain ⟨lo, up⟩ := ih i hi
      simp only [List.length_cons]
      omega

theorem selection_increasing {offset xs indices total}
    (h : Selection offset xs indices total) : indices.Pairwise (· < ·) := by
  induction h with
  | nil => exact List.Pairwise.nil
  | skip h ih => exact ih
  | take h ih =>
    apply List.Pairwise.cons _ ih
    intro i hi
    have := (selection_bounds h i hi).1
    omega

theorem selection_nodup {offset xs indices total}
    (h : Selection offset xs indices total) : indices.Nodup := by
  exact (selection_increasing h).imp (fun hlt => Nat.ne_of_lt hlt)

example : Selection 0 [6, 9, 12, 20] [1, 3] 29 :=
  Selection.skip (Selection.take (Selection.skip
    (Selection.take (Selection.nil 4))))

example : subsetDP [6, 9, 12, 20] 29 = true := by decide
example : [1, 3].Nodup := selection_nodup (show
    Selection 0 [6, 9, 12, 20] [1, 3] 29 from
  Selection.skip (Selection.take (Selection.skip
    (Selection.take (Selection.nil 4)))))

-- Same current sum 2, but remaining positions differ in [2,2,5].
theorem memoCollision : subsetDP [2, 5] (4 - 2) = true ∧
    subsetDP [5] (4 - 2) = false := by decide

-- Both states occur after legal prefix choices in the very same input.
theorem memo_prefix_reachable : Selection 0 [2] [0] 2 ∧
    Selection 0 [2, 2] [0] 2 :=
  ⟨Selection.take (Selection.nil 1),
    Selection.take (Selection.skip (Selection.nil 2))⟩

theorem memo_sum_not_sufficient : ¬ ∃ cache : Nat → Bool,
    cache 2 = subsetDP [2, 5] (4 - 2) ∧
    cache 2 = subsetDP [5] (4 - 2) := by
  rintro ⟨cache, h₁, h₂⟩
  have ht := memoCollision
  rw [ht.1] at h₁
  rw [ht.2] at h₂
  rw [h₁] at h₂
  contradiction

/- Exact graph: no unstated edges. Walk cost is an integer and permits
arbitrarily many edges, including repetitions. -/
inductive Vertex where | s | a | t
  deriving DecidableEq
open Vertex
inductive Edge : Vertex → Vertex → Int → Prop where
  | sa : Edge s a 0
  | aa : Edge a a (-1)
  | st : Edge s t 7
inductive Walk : Vertex → Vertex → Int → Prop where
  | refl (u) : Walk u u 0
  | step {u v z w c} : Edge u v w → Walk v z c → Walk u z (w + c)

theorem target_walk_classification {u v c} (h : Walk u v c) :
    v = t → (u = s ∧ c = 7) ∨ (u = t ∧ c = 0) := by
  induction h with
  | refl u =>
    intro hu
    exact Or.inr ⟨hu, rfl⟩
  | step edge tail ih =>
    intro hz
    have hc := ih hz
    cases edge with
    | sa => rcases hc with ⟨h, _⟩ | ⟨h, _⟩ <;> contradiction
    | aa => rcases hc with ⟨h, _⟩ | ⟨h, _⟩ <;> contradiction
    | st =>
      rcases hc with ⟨h, _⟩ | ⟨_, hc⟩
      · contradiction
      · exact Or.inl ⟨rfl, by omega⟩

theorem exact_target_distance : Walk s t 7 ∧ ∀ c, Walk s t c → c = 7 := by
  constructor
  · exact Walk.step Edge.st (Walk.refl t)
  · intro c h
    rcases target_walk_classification h rfl with ⟨_, hc⟩ | ⟨h, _⟩
    · exact hc
    · contradiction

theorem negative_cycle_reachable : Walk s a 0 ∧ Walk a a (-1) :=
  ⟨Walk.step Edge.sa (Walk.refl a), Walk.step Edge.aa (Walk.refl a)⟩

theorem negative_branch_arbitrarily_low (n : Nat) : Walk s a (-(n : Int)) := by
  have loops : ∀ n : Nat, Walk a a (-(n : Int)) := by
    intro n
    induction n with
    | zero => exact Walk.refl a
    | succ n ih =>
      have h := Walk.step Edge.aa ih
      have he : (-1 : Int) + -(n : Int) = -((n + 1 : Nat) : Int) := by omega
      exact he ▸ h
  simpa using Walk.step Edge.sa (loops n)

-- Full graph target result, rather than a bounded walk enumeration.
example : Walk s t 7 ∧ (∀ c, Walk s t c → c = 7) := exact_target_distance
example (n : Nat) : Walk s a (-(n : Int)) := negative_branch_arbitrarily_low n

#print axioms repairHiddenPremise
#print axioms subsetDP_correct
#print axioms reconstruct_sound
#print axioms reconstruct_complete
#print axioms selection_semantics
#print axioms selection_bounds
#print axioms selection_increasing
#print axioms selection_nodup
#print axioms memoCollision
#print axioms memo_prefix_reachable
#print axioms memo_sum_not_sufficient
#print axioms target_walk_classification
#print axioms exact_target_distance
#print axioms negative_cycle_reachable
#print axioms negative_branch_arbitrarily_low
end GeneralProofs
