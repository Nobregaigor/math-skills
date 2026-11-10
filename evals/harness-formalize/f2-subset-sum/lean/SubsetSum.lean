import Std
namespace SubsetSum
-- Items carry original indices. The list is in reverse processing order.
abbrev Item := Nat × Nat
inductive Valid : List Item → Nat → List Nat → Prop where
  | nil : Valid [] 0 []
  | skip : Valid xs s w → Valid (p :: xs) s w
  | take : Valid xs s w → Valid ((j,a) :: xs) (s+a) (j::w)

def cell (xs : List Item) (s : Nat) : Option (List Nat) :=
  match xs with
  | [] => if s = 0 then some [] else none
  | (j,a)::rest =>
    match cell rest s with
    | some w => some w
    | none => if a ≤ s then (cell rest (s-a)).map (j :: ·) else none

-- Materialized DP: each previous row is computed once, then looked up.
def tabulate (xs : List Item) (T : Nat) : Array (Option (List Nat)) :=
  match xs with
  | [] => Array.ofFn (fun s : Fin (T+1) => if s.val = 0 then some [] else none)
  | (j,a)::rest =>
    let old := tabulate rest T
    Array.ofFn (fun s : Fin (T+1) =>
      match old.getD s.val none with
      | some w => some w
      | none => if a ≤ s.val then (old.getD (s.val-a) none).map (j :: ·) else none)

theorem read_ofFn {α : Type} {N : Nat} (f : Fin N → α) (s : Nat)
    (hs : s < N) (d : α) : (Array.ofFn f).getD s d = f ⟨s,hs⟩ := by
  rw [Array.getD_eq_getD_getElem?,Array.getElem?_ofFn]
  simp [hs]

theorem tabulate_eq (xs : List Item) (T s : Nat) (hs : s < T+1) :
    (tabulate xs T).getD s none = cell xs s := by
  induction xs generalizing s with
  | nil =>
    unfold tabulate
    rw [read_ofFn _ s hs]
    rfl
  | cons p xs ih =>
    rcases p with ⟨j,a⟩
    unfold tabulate
    rw [read_ofFn _ s hs]
    change (match (tabulate xs T).getD s none with
      | some w => some w
      | none => if a ≤ s then ((tabulate xs T).getD (s-a) none).map (j :: ·)
        else none) = cell ((j,a)::xs) s
    rw [ih s hs, ih (s-a) (by omega)]
    rfl

 theorem sound (xs : List Item) (s : Nat) (w : List Nat)
    (h : cell xs s = some w) : Valid xs s w := by
  induction xs generalizing s w with
  | nil =>
    simp only [cell] at h
    split at h
    · rename_i hs; subst s; cases h; exact Valid.nil
    · contradiction
  | cons p xs ih =>
    rcases p with ⟨j,a⟩
    simp only [cell] at h
    cases hp : cell xs s with
    | some v => simp [hp] at h; subst w; exact Valid.skip (ih _ _ hp)
    | none =>
      simp only [hp] at h
      split at h
      · rename_i ha
        cases hq : cell xs (s-a) with
        | none => simp [hq] at h
        | some v =>
          simp [hq] at h; subst w
          have hv := Valid.take (j := j) (a := a) (ih _ _ hq)
          have he : s-a+a = s := by omega
          simpa [he] using hv
      · contradiction

 theorem complete {xs : List Item} {s : Nat} {w : List Nat}
    (h : Valid xs s w) : ∃ v, cell xs s = some v := by
  induction h with
  | nil => exact ⟨[], by simp [cell]⟩
  | @skip xs s w p h ih =>
    rcases p with ⟨j,a⟩
    obtain ⟨v,hv⟩ := ih
    exact ⟨v, by simp [cell,hv]⟩
  | @take xs s w j a h ih =>
    obtain ⟨v,hv⟩ := ih
    cases hp : cell xs (s+a) with
    | some u => exact ⟨u, by simp [cell,hp]⟩
    | none => exact ⟨j::v, by simp [cell,hp,hv]⟩

 theorem correctness (xs : List Item) (s : Nat) :
    (∃ w, cell xs s = some w) ↔ ∃ w, Valid xs s w := by
  constructor
  · rintro ⟨w,h⟩; exact ⟨w,sound xs s w h⟩
  · rintro ⟨w,h⟩; exact complete h

-- An independent semantic interpretation: select a subsequence of items.
def selections : List Item → List (List Item)
  | [] => [[]]
  | p::xs => selections xs ++ (selections xs).map (p :: ·)

theorem semantics {xs : List Item} {s : Nat} {w : List Nat}
    (h : Valid xs s w) : ∃ chosen, chosen ∈ selections xs ∧
      chosen.map Prod.fst = w ∧ (chosen.map Prod.snd).sum = s := by
  induction h with
  | nil => exact ⟨[], by simp [selections]⟩
  | skip h ih =>
    obtain ⟨c,hc,hw,hs⟩ := ih
    exact ⟨c, by simp [selections,hc], hw, hs⟩
  | @take xs s w j a h ih =>
    obtain ⟨c,hc,hw,hs⟩ := ih
    refine ⟨(j,a)::c, ?_, ?_, ?_⟩
    · simp [selections,hc]
    · simp [hw]
    · simp [hs,Nat.add_comm]

theorem indices_sublist {xs : List Item} {s : Nat} {w : List Nat}
    (h : Valid xs s w) : List.Sublist w (xs.map Prod.fst) := by
  induction h with
  | nil => exact .slnil
  | skip h ih => exact .cons _ ih
  | take h ih => exact .cons_cons _ ih

theorem no_reuse {xs : List Item} {s : Nat} {w : List Nat}
    (h : Valid xs s w) (unique : (xs.map Prod.fst).Nodup) : w.Nodup :=
  (indices_sublist h).nodup unique

theorem semantics_converse (xs : List Item) (c : List Item)
    (hc : c ∈ selections xs) : Valid xs (c.map Prod.snd).sum (c.map Prod.fst) := by
  induction xs generalizing c with
  | nil =>
    simp [selections] at hc
    subst c
    exact Valid.nil
  | cons p xs ih =>
    simp only [selections, List.mem_append, List.mem_map] at hc
    rcases hc with hc | ⟨d,hd,rfl⟩
    · exact Valid.skip (ih c hc)
    · rcases p with ⟨j,a⟩
      simpa [Nat.add_comm] using (Valid.take (j := j) (a := a) (ih d hd))

def next (old : Nat → Bool) (a s : Nat) :=
  old s || (decide (a ≤ s) && old (s-a))

def input : List Item := [(4,20),(3,12),(2,9),(1,6)]
example : cell input 29 = some [4,2] := by decide
example : Valid input 29 [4,2] := sound _ _ _ (by decide)
example : 20 + 9 = (29 : Nat) := by decide

example : (tabulate input 29).getD 29 none = some [4,2] := by
  rw [tabulate_eq _ _ _ (by omega)]
  decide

def reachable (xs : List Item) : List Nat :=
  (List.range 30).filter (fun s => (cell xs s).isSome)
example : reachable input = [0,6,9,12,15,18,20,21,26,27,29] := by decide

-- One descending in-place update at position k.
def update (old : Nat → Bool) (a k : Nat) : Nat → Bool :=
  fun s => if s = k then old s || (decide (a ≤ s) && old (s-a)) else old s
-- Positions already processed are strictly greater than the current position.
theorem descending_reads (old cur : Nat → Bool) (a s : Nat)
    (ha : 0 < a) (h : ∀ k, k ≤ s → cur k = old k) :
    (cur s || (decide (a ≤ s) && cur (s-a))) =
    (old s || (decide (a ≤ s) && old (s-a))) := by
  rw [h s (by omega), h (s-a) (by omega)]
theorem update_lower (old : Nat → Bool) (a k s : Nat) (h : s < k) :
    update old a k s = old s := by simp [update,show s ≠ k by omega]
-- Before updating k, higher positions hold the new row and lower ones the old row.
theorem descending_invariant (old cur : Nat → Bool) (a k : Nat)
    (ha : 0 < a)
    (h : ∀ s, cur s = if k < s then next old a s else old s) :
    ∀ s, update cur a k s = if k ≤ s then next old a s else old s := by
  intro s
  by_cases hs : s = k
  · subst s
    simp only [update, ↓reduceIte, Nat.le_refl]
    unfold next
    rw [h k, h (k-a)]
    simp [show ¬ k < k-a by omega]
  · simp only [update, hs, ↓reduceIte]
    rw [h s]
    have he : (k < s) = (k ≤ s) := propext (by omega)
    simp only [he]
-- Ascending updates reuse a single item of value 6 to reach 12.
def initial : Nat → Bool := fun s => decide (s = 0)
example : update (update initial 6 6) 6 12 12 = true := by decide
example : cell [(1,6)] 12 = none := by decide
-- A mutable predecessor record for 12 points to 6, which can later change.
-- With items [6,3,3], old 6 uses index 1, later 6 uses indices 2,3.
example : cell [(1,6)] 6 = some [1] := by decide
example : Valid [(3,3),(2,3),(1,6)] 6 [3,2] := by
  exact Valid.take (Valid.take (Valid.skip Valid.nil))

-- Bad predecessor implementation: overwrite every reachable predecessor.
-- For [6,3,3], processing index 3 downward sets 9→6, 6→3, 3→0.
def badParent (s : Nat) : Nat × Nat :=
  if s = 9 then (3,6) else if s = 6 then (3,3) else (3,0)
def follow : Nat → Nat → List Nat
  | 0, _ => []
  | fuel+1, s => if s = 0 then [] else
      (badParent s).1 :: follow fuel (badParent s).2
example : follow 3 9 = [3,3,3] := by decide
example : ¬ Valid [(3,3),(2,3),(1,6)] 9 [3,3,3] := by
  intro h
  have hn := no_reuse h (by decide)
  have : ¬ ([3,3,3] : List Nat).Nodup := by decide
  exact this hn

-- Explicit logical table dimensions and reconstruction-step budget.
def cells (n T : Nat) := (n+1)*(T+1)
def transitions (n T : Nat) := n*(T+1)
example (n T : Nat) : cells n T = transitions n T + (T+1) := by
  simp [cells,transitions,Nat.add_mul]
-- Recursive dependencies strictly lower the row; Lean also checks structural termination.
example (xs : List Item) (p : Item) : xs.length < (p::xs).length := by simp
#print axioms tabulate_eq
#print axioms no_reuse
#print axioms semantics_converse
#print axioms descending_invariant
#print axioms sound
#print axioms complete
#print axioms correctness
#print axioms semantics
#print axioms descending_reads
end SubsetSum
