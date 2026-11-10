import SubsetSum

-- Independently restate the main guarantees at their public types.
example (a : Nat → Nat) (n s : Nat) :
    (∃ w, SubsetSum.dp a n s = some w) ↔
      ∃ w, SubsetSum.Witness a n s w := SubsetSum.correctness a n s

example (a : Nat → Nat) (b : Nat → Bool) (n : Nat) :
    ∃ w, SubsetSum.dp a n (SubsetSum.maskSum a b n) = some w :=
  SubsetSum.complete_for_every_subset a b n

example (a : Nat → Nat) (T n s : Nat) (hs : s < T+1) :
    (SubsetSum.tabulate a T n)[s]?.getD none = SubsetSum.dp a n s :=
  SubsetSum.tabulate_eq a T n s hs

theorem indexed_output :
    SubsetSum.dp SubsetSum.input 4 29 = some [3,1] ∧
    ([3,1] : List Nat).Nodup ∧
    (∀ i ∈ ([3,1] : List Nat), i < 4) ∧
    (([3,1] : List Nat).map SubsetSum.input).sum = 29 := by
  have h := SubsetSum.result_valid
  exact ⟨SubsetSum.result, (SubsetSum.witness_indices h).1,
    (SubsetSum.witness_indices h).2, SubsetSum.witness_sum h⟩

#print axioms indexed_output
#print axioms SubsetSum.reconstruction_decreases
#print axioms SubsetSum.reconstruction_length
#print axioms SubsetSum.ascending_reuses_item
#print axioms SubsetSum.descending_does_not_reuse
