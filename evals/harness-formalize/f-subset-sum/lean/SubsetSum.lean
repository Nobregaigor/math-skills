import Std
namespace SubsetSum
-- Items carry their original, one-based indices.
inductive Valid : List (Nat × Nat) → Nat → List Nat → Prop where
  | nil : Valid [] 0 []
  | skip : Valid xs s w → Valid (p :: xs) s w
  | take : Valid xs s w → Valid ((j,a) :: xs) (a+s) (j::w)

-- A successful cell carries its witness proof; a failed cell proves impossibility.
def Cell (xs : List (Nat × Nat)) (s : Nat) :=
  PSum {w : List Nat // Valid xs s w} (∀ w, ¬ Valid xs s w)

def row : (xs : List (Nat × Nat)) → (s : Nat) → Cell xs s
  | [], s => if h : s = 0 then
      .inl ⟨[], h ▸ Valid.nil⟩
    else .inr (by intro w hw; cases hw; exact h rfl)
  | (j,a)::xs, s =>
    match row xs s with
    | .inl w => .inl ⟨w.val, .skip w.property⟩
    | .inr noSkip =>
      if h : a ≤ s then
        match row xs (s-a) with
        | .inl w => .inl ⟨j::w.val, by
            have eq : a + (s-a) = s := by omega
            exact Eq.mp (congrArg (fun t => Valid ((j,a)::xs) t (j::w.val)) eq) (Valid.take w.property)⟩
        | .inr noTake => .inr (by
            intro w hw
            cases hw with
            | skip hv => exact noSkip _ hv
            | take hv => exact noTake _ (by simpa using hv))
      else .inr (by
        intro w hw
        cases hw with
        | skip hv => exact noSkip _ hv
        | take hv => omega)
termination_by xs => xs.length

def answer (xs : List (Nat × Nat)) (s : Nat) : Option (List Nat) :=
  match row xs s with
  | .inl w => some w.val
  | .inr _ => none

theorem sound (h : answer xs s = some w) : Valid xs s w := by
  unfold answer at h
  cases hr : row xs s with
  | inl v => simp only [hr] at h; cases h; exact v.property
  | inr no => simp [hr] at h

theorem complete : answer xs s = none ↔ ¬ ∃ w, Valid xs s w := by
  unfold answer
  cases row xs s with
  | inl v => constructor
             · intro h; contradiction
             · intro h; exact False.elim (h ⟨_, v.property⟩)
  | inr no => simp only [true_iff]; intro ⟨w,hw⟩; exact no w hw

def items := [(4,20), (3,12), (2,9), (1,6)]
example : answer items 29 = some [4,2] := by simp [answer, row, items]
example : Valid items 29 [4,2] := sound (by simp [answer, row, items])
example : (20:Nat) + 9 = 29 := by decide
example : ([4,2] : List Nat).Nodup := by decide

-- Reusing a single item is forbidden by the indexed specification.
example : ¬ ∃ w, Valid [(1,3)] 6 w := (complete).mp (by simp [answer, row])
#print axioms sound
#print axioms complete
end SubsetSum
