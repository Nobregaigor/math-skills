import Std

namespace SubsetSum

-- Indices are zero based. A derivation chooses each index at most once.
inductive Witness (a : Nat → Nat) : Nat → Nat → List Nat → Prop where
  | empty : Witness a 0 0 []
  | skip : Witness a n s w → Witness a (n+1) s w
  | take : Witness a n s w → Witness a (n+1) (s+a n) (n::w)

-- Extensional table specification, with reconstruction attached to each cell.
-- A tabulating implementation stores each preceding row instead of recomputing it.
def dp (a : Nat → Nat) : Nat → Nat → Option (List Nat)
  | 0, s => if s = 0 then some [] else none
  | n+1, s =>
    match dp a n s with
    | some w => some w
    | none => if a n ≤ s then (dp a n (s-a n)).map (n :: ·) else none

theorem sound (a : Nat → Nat) (n s : Nat) (w : List Nat)
    (h : dp a n s = some w) : Witness a n s w := by
  induction n generalizing s w with
  | zero =>
    simp only [dp] at h
    split at h
    next hs => subst s; cases h; exact .empty
    next => contradiction
  | succ n ih =>
    simp only [dp] at h
    cases e : dp a n s with
    | some v =>
      simp only [e] at h
      cases h
      exact .skip (ih _ _ e)
    | none =>
      simp only [e] at h
      split at h
      next hs =>
        cases e' : dp a n (s-a n) with
        | none => simp [e'] at h
        | some v =>
          simp only [e', Option.map_some, Option.some.injEq] at h
          subst w
          have hv := Witness.take (ih _ _ e')
          have eq : s-a n+a n = s := by omega
          rw [eq] at hv
          exact hv
      next => contradiction

theorem complete {a : Nat → Nat} {n s : Nat} {w : List Nat}
    (h : Witness a n s w) : ∃ v, dp a n s = some v := by
  induction h with
  | empty => exact ⟨[], by simp [dp]⟩
  | @skip n s w h ih =>
    obtain ⟨v, hv⟩ := ih
    exact ⟨v, by simp [dp, hv]⟩
  | @take n s w h ih =>
    obtain ⟨v, hv⟩ := ih
    cases e : dp a n (s+a n) with
    | some u => exact ⟨u, by simp [dp, e]⟩
    | none => exact ⟨n::v, by simp [dp, e, hv]⟩

theorem correctness (a : Nat → Nat) (n s : Nat) :
    (∃ w, dp a n s = some w) ↔ ∃ w, Witness a n s w :=
  ⟨fun ⟨w,h⟩ => ⟨w, sound a n s w h⟩, fun ⟨_,h⟩ => complete h⟩

theorem decision_recurrence (a : Nat → Nat) (n s : Nat) :
    (dp a (n+1) s).isSome =
      ((dp a n s).isSome ||
        (decide (a n ≤ s) && (dp a n (s-a n)).isSome)) := by
  simp only [dp]
  cases dp a n s <;> simp
  split <;> simp_all <;> omega

theorem witness_indices {a : Nat → Nat} {n s : Nat} {w : List Nat}
    (h : Witness a n s w) : w.Nodup ∧ ∀ i ∈ w, i < n := by
  induction h with
  | empty => simp
  | skip h ih =>
    exact ⟨ih.1, fun i hi => Nat.lt_succ_of_lt (ih.2 i hi)⟩
  | @take n s w h ih =>
    constructor
    · exact List.nodup_cons.mpr ⟨fun hn => Nat.lt_irrefl n (ih.2 n hn), ih.1⟩
    · intro i hi
      simp only [List.mem_cons] at hi
      rcases hi with rfl | hi
      · omega
      · exact Nat.lt_succ_of_lt (ih.2 i hi)

theorem witness_sum {a : Nat → Nat} {n s : Nat} {w : List Nat}
    (h : Witness a n s w) : (w.map a).sum = s := by
  induction h with
  | empty => rfl
  | skip h ih => exact ih
  | take h ih => simp [ih, Nat.add_comm]

theorem reconstruction_length {a : Nat → Nat} {n s : Nat} {w : List Nat}
    (h : Witness a n s w) : w.length ≤ n := by
  induction h with
  | empty => simp
  | skip h ih => omega
  | take h ih => simp only [List.length_cons]; omega

-- An independent bit-mask definition of an arbitrary subset of [0,n).
def maskSum (a : Nat → Nat) (b : Nat → Bool) : Nat → Nat
  | 0 => 0
  | n+1 => maskSum a b n + if b n then a n else 0

theorem mask_realized (a : Nat → Nat) (b : Nat → Bool) (n : Nat) :
    ∃ w, Witness a n (maskSum a b n) w := by
  induction n with
  | zero => exact ⟨[], .empty⟩
  | succ n ih =>
    obtain ⟨w, hw⟩ := ih
    cases e : b n with
    | false => exact ⟨w, by simpa [maskSum, e] using Witness.skip hw⟩
    | true => exact ⟨n::w, by simpa [maskSum, e] using Witness.take hw⟩

theorem complete_for_every_subset (a : Nat → Nat) (b : Nat → Bool) (n : Nat) :
    ∃ w, dp a n (maskSum a b n) = some w := by
  obtain ⟨w, hw⟩ := mask_realized a b n
  exact complete hw

-- This executable array implementation computes the previous row just once.
def tabulate (a : Nat → Nat) (T : Nat) : Nat → Array (Option (List Nat))
  | 0 => Array.ofFn (fun s : Fin (T+1) => if s.val = 0 then some [] else none)
  | n+1 =>
    let old := tabulate a T n
    Array.ofFn (fun s : Fin (T+1) =>
      match old[s.val]?.getD none with
      | some w => some w
      | none => if a n ≤ s.val then
          (old[s.val-a n]?.getD none).map (n :: ·) else none)

theorem tabulate_eq (a : Nat → Nat) (T n s : Nat) (hs : s < T+1) :
    (tabulate a T n)[s]?.getD none = dp a n s := by
  induction n generalizing s with
  | zero => simp [tabulate, hs, dp]
  | succ n ih =>
    have hsub : s-a n < T+1 := by omega
    simp [tabulate, hs, ih s hs, ih (s-a n) hsub, dp]

def input : Nat → Nat
  | 0 => 6 | 1 => 9 | 2 => 12 | 3 => 20 | _ => 0

theorem result : dp input 4 29 = some [3,1] := by decide
theorem result_valid : Witness input 4 29 [3,1] := sound _ _ _ _ result
theorem result_values : ([3,1].map input).sum = 29 := by decide
theorem executable_result : (tabulate input 29 4)[29]?.getD none = some [3,1] := by
  rw [tabulate_eq _ _ _ _ (by omega)]
  exact result

-- A positive item makes the predecessor strictly smaller. In descending order
-- it has not been overwritten, while in ascending order it may have been.
def descendingView (old new : Nat → Bool) (s t : Nat) : Bool :=
  if s < t then old s else new s

theorem descending_predecessor (old new : Nat → Bool) (v t : Nat)
    (hp : 0 < v) (hle : v ≤ t) :
    descendingView old new (t-v) t = old (t-v) := by
  have : t-v < t := by omega
  simp [descendingView, this]

theorem reconstruction_decreases (n s v : Nat) (h : 0 < v) (hv : v ≤ s) :
    n < n+1 ∧ s-v < s := by omega

-- Two update cells for a single item 2: ascending updates falsely reach 4.
def updateCell (r : Nat → Bool) (v t : Nat) : Nat → Bool :=
  fun s => if s = t then r t || (decide (v ≤ t) && r (t-v)) else r s
def initial : Nat → Bool := fun s => decide (s=0)

def nextRow (old : Nat → Bool) (v s : Nat) : Bool :=
  old s || (decide (v ≤ s) && old (s-v))

theorem descending_step (old : Nat → Bool) (v t : Nat) (hp : 0 < v)
    (hle : v ≤ t) :
    updateCell (fun s => descendingView old (nextRow old v) s (t+1)) v t =
      (fun s => descendingView old (nextRow old v) s t) := by
  funext s
  by_cases he : s = t
  · subst s
    have h1 : t < t+1 := by omega
    have h2 : t-v < t+1 := by omega
    simp [updateCell, descendingView, h1, h2, nextRow, hle]
  · have heq : (s < t+1) = (s < t) := by
      apply propext
      omega
    simp [updateCell, he, descendingView, heq]

theorem descending_finish (old : Nat → Bool) (v : Nat) :
    (fun s => descendingView old (nextRow old v) s v) = nextRow old v := by
  funext s
  by_cases h : s < v
  · have hn : ¬ v ≤ s := by omega
    simp [descendingView, h, nextRow, hn]
  · simp [descendingView, h]
theorem ascending_reuses_item :
    updateCell (updateCell initial 2 2) 2 4 4 = true := by decide
theorem descending_does_not_reuse :
    updateCell (updateCell initial 2 4) 2 2 4 = false := by decide

-- Unsafe policy: replace a parent whenever a take transition is possible,
-- including when its destination was already reachable.
def replaceParent (p : Nat → Option (Nat × Nat)) (i v t : Nat) :
    Nat → Option (Nat × Nat) := fun s => if s=t then some (i,t-v) else p s
def brokenParents : Nat → Option (Nat × Nat) :=
  replaceParent (replaceParent (replaceParent (fun _ => none) 0 2 2) 1 2 4) 1 2 2
theorem parents_reuse_index :
    brokenParents 4 = some (1,2) ∧ brokenParents 2 = some (1,0) ∧
      ¬ ([1,1] : List Nat).Nodup := by decide

-- Abstract loop counts; machine costs are explicitly not encoded here.
def cellCount : Nat → Nat → Nat
  | 0, _ => 0
  | n+1, t => cellCount n t + (t+1)
theorem cellCount_exact (n t : Nat) : cellCount n t = n*(t+1) := by
  induction n with
  | zero => simp [cellCount]
  | succ n ih => simp [cellCount, ih, Nat.add_mul]

#print axioms correctness
#print axioms decision_recurrence
#print axioms witness_indices
#print axioms witness_sum
#print axioms result
#print axioms complete_for_every_subset
#print axioms tabulate_eq
#print axioms executable_result
#print axioms descending_predecessor
#print axioms descending_step
#print axioms descending_finish
#print axioms parents_reuse_index
#print axioms cellCount_exact
end SubsetSum
