# 07. Verified sorting, search, and list transformations

[Previous: Recursion and termination](06-recursion-and-termination.md)
 · [Guide index](README.md)
 · [Next: Number theory and certificates](08-number-theory-and-certificates.md)

## What this chapter gives you

A sorting program can return an ordered list and still be wrong.
It might discard every input element and return an empty list.
It might remove repeated values that the caller needs to keep.
A useful specification has to rule out these possibilities explicitly.

We will prove two main properties of a natural-number insertion sort.
Its result is ordered, and its result is a permutation of its input.
Together, these properties describe ordinary sorting with repetitions preserved.
We will then derive length and membership properties from the permutation theorem.

Search supplies a second example of splitting a contract into parts.
A successful result must identify an input element that meets the request.
If a suitable element exists, the search should find one.
These are soundness and completeness, respectively.

All Lean blocks in this chapter belong to one file in their printed order.
Put `import Std` before the first block.
The examples were checked with Lean 4.35.0.
They use the bundled list theory and require no additional packages.

## 1. Choose the contract before the algorithm

For a list `xs`, a sorting contract can be written as

\[
\operatorname{Ordered}(\operatorname{sort}(xs))
\quad\text{and}\quad
\operatorname{sort}(xs)\sim xs.
\]

Here `~` means permutation, including repeated values.
It is stronger than equality of the sets of elements.
The lists `[2, 2]` and `[2]` have the same members but are not permutations.
This difference matters whenever an element records a separate observation or event.

We use natural numbers so that comparison and its arithmetic laws are available.
The algorithm could later be generalized to another ordered type.
That generalization would need explicit comparison laws.
It is better to understand the concrete proof before adding those parameters.

The implementation first inserts a value into an already ordered list.
Sorting recursively sorts the tail and inserts the head into the result.
This creates a short proof boundary: establish insertion properties once,
then reuse them at every recursive sorting step.

## 2. Insert an element at the first allowed position

Insertion scans from the front.
When the new value is at most the current head, it stops and prepends it.
Otherwise it keeps the head and inserts into the tail.
Inserting into an empty list produces a singleton.

```lean
def insertNat (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insertNat x ys

def sortNat : List Nat → List Nat
  | [] => []
  | x :: xs => insertNat x (sortNat xs)
```

Both functions are structurally recursive on a list.
Insertion consumes one comparison position at each recursive call.
Sorting consumes one input element, then uses the insertion helper.
No separate numerical termination measure is needed.

The algorithm does not assume that every input list is already ordered.
Only the helper's order-preservation theorem will have that precondition.
The sorting function constructs that precondition for itself by recursively
sorting the tail before calling the helper.

## 3. Trace a small example by hand

For input `[4, 1, 4, 2]`, recursive sorting first reaches the empty list.
Then it rebuilds an answer one insertion at a time.
Reading this process from the smallest suffix gives

```text
sort []            = []
sort [2]           = [2]
sort [4, 2]        = [2, 4]
sort [1, 4, 2]     = [1, 2, 4]
sort [4, 1, 4, 2]  = [1, 2, 4, 4]
```

The repeated four appears twice in the output.
This is part of the intended result, not an incidental implementation detail.
The permutation theorem will guarantee preservation of such repetitions
for every input, including cases too large to trace manually.

An execution trace is useful for understanding control flow.
It is not a universal proof.
The next sections replace the trace with statements about arbitrary lists.
The proof cases will follow the recursive calls seen in the trace.

## 4. Prove that insertion preserves contents

The contents theorem for insertion says

\[
\operatorname{insert}(x,xs)\sim x::xs.
\]

It does not need the input to be ordered.
Even inserting into a badly ordered list preserves the elements.
Separating this unconditional property from order preservation makes each
proof easier to state and reuse.

```lean
theorem insertNat_perm (x : Nat) (xs : List Nat) :
    (insertNat x xs).Perm (x :: xs) := by
  induction xs with
  | nil => exact List.Perm.refl _
  | cons y ys ih =>
    simp only [insertNat]
    split
    · exact List.Perm.refl _
    · exact (ih.cons y).trans (List.Perm.swap x y ys)
```

For an empty input, the two lists are identical.
If insertion stops at the current head, they are also identical.
The interesting branch inserts into the tail.
There the induction hypothesis preserves the tail's contents.

Adding the same head to two permuted lists preserves permutation.
After that step, swapping the first two values puts the target list
into the expected order.
Transitivity joins the two permutation steps.

Notice that the proof never reasons about how many times a value occurs.
The permutation relation already packages the right notion of content equality.
Using a library relation avoids rebuilding a counting theory for one algorithm.
Later theorems can draw consequences from that relation directly.

## 5. Lift the contents theorem to the whole sort

The sorting function uses insertion on an already transformed tail.
The insertion theorem first relates the result to the head followed by that tail.
The induction hypothesis then relates the transformed tail to the original tail.
Another use of transitivity completes the argument.

```lean
theorem sortNat_perm (xs : List Nat) : (sortNat xs).Perm xs := by
  induction xs with
  | nil => exact List.Perm.refl _
  | cons x xs ih =>
    exact (insertNat_perm x (sortNat xs)).trans (ih.cons x)
```

This proof is short because the helper theorem has the right interface.
It states exactly what the caller needs, with no irrelevant order assumption.
The caller does not inspect the insertion implementation.
That keeps the proof stable if the helper is later replaced.

A good helper lemma often removes more work than a stronger tactic.
If the main proof keeps reopening the same definition, look for a missing lemma
about the operation's externally visible behavior.
Here content preservation is that missing boundary.

## 6. State order as a proposition about every later element

We use a recursive order predicate.
An empty list is ordered.
A nonempty list is ordered when its head is at most every tail element
and the tail is itself ordered.

```lean
def Ordered : List Nat → Prop
  | [] => True
  | x :: xs => (∀ y ∈ xs, x ≤ y) ∧ Ordered xs
```

This formulation is convenient for insertion.
The proof can reason directly about the head's relationship to the remaining list.
It is stronger in shape than checking only neighboring values,
although those formulations agree for a transitive order.

For example, order of `[a, b, c]` requires `a ≤ b`, `a ≤ c`, and `b ≤ c`.
A neighboring-value definition would require only the first and third facts.
Transitivity would recover the middle fact.
Our choice avoids that extra conversion in the insertion theorem.

The bundled library uses general relations such as `List.Pairwise`.
Our concrete predicate makes the first proof easier to read.
In a larger development, prefer the library predicate when it lets you reuse
existing theorems rather than maintain a parallel collection of lemmas.

## 7. An auxiliary bound survives insertion

Suppose `bound` is at most the value being inserted.
Suppose it is also at most every old list element.
Then it is at most every element after insertion.
This fact follows from content preservation alone.

```lean
theorem lower_insert (bound x : Nat) (xs : List Nat)
    (hx : bound ≤ x) (hs : ∀ y ∈ xs, bound ≤ y) :
    ∀ y ∈ insertNat x xs, bound ≤ y := by
  intro y hy
  have hm := (insertNat_perm x xs).mem_iff.mp hy
  simp only [List.mem_cons] at hm
  rcases hm with h | h
  · simpa [h] using hx
  · exact hs y h
```

The permutation theorem transfers membership to `x :: xs`.
Membership in that list has two possibilities.
The element is the new value, or it belongs to the old list.
The corresponding assumption supplies the bound in either case.

This lemma demonstrates useful proof reuse between different properties.
A theorem about contents helps establish a theorem about order.
It avoids another induction over the insertion procedure.
Before proving a new recursive lemma, check whether an existing semantic
property already gives the needed result.

## 8. Prove that insertion preserves order

Now assume the input list is ordered.
If `x ≤ y`, the inserted value becomes the new head.
Transitivity proves that it is at most every later element.
The old list remains the ordered tail.

If `x ≤ y` is false, natural-number order gives `y ≤ x`.
The old head is at most all old tail elements by the input assumption.
The bound lemma therefore says it is at most every new tail element.
The induction hypothesis says that the new tail is ordered.

```lean
theorem insertNat_ordered (x : Nat) (xs : List Nat)
    (hs : Ordered xs) : Ordered (insertNat x xs) := by
  induction xs with
  | nil => simp [insertNat, Ordered]
  | cons y ys ih =>
    rcases hs with ⟨hy, hys⟩
    simp only [insertNat]
    split
    next hxy =>
      constructor
      · intro z hz
        simp only [List.mem_cons] at hz
        rcases hz with h | h
        · simpa [h] using hxy
        · exact Nat.le_trans hxy (hy z h)
      · exact ⟨hy, hys⟩
    next hxy =>
      exact ⟨lower_insert y x ys (by omega) hy, ih hys⟩
```

The proof mirrors the algorithm's two comparison branches.
The input assumption is split into the head bound and tail order.
Each result branch builds the same pair of obligations for its new head.
This direct alignment makes the purpose of each hypothesis visible.

The arithmetic solver appears only to convert a failed comparison into a bound.
It does not prove the recursive sorting theorem on its own.
The semantic structure comes from induction, the order definition,
and the previously established insertion properties.

## 9. The sorting theorem now follows immediately

Sorting an empty list gives an ordered empty list.
For a nonempty list, the induction hypothesis makes the sorted tail ordered.
The insertion theorem then makes the whole result ordered.
No further comparison case analysis is needed in the caller.

```lean
theorem sortNat_ordered (xs : List Nat) : Ordered (sortNat xs) := by
  induction xs with
  | nil => trivial
  | cons x xs ih => exact insertNat_ordered x (sortNat xs) ih

example : sortNat [4, 1, 4, 2] = [1, 2, 4, 4] := by decide
```

We now have both parts of the promised contract.
The output is ordered and is a permutation of the input.
The concrete example also checks the expected output for the earlier trace.
The example is useful feedback, while the two theorems cover arbitrary inputs.

We have not proved that sorting is stable for records with equal keys.
Our values are natural numbers, so equal values carry no distinct payload here.
A stability theorem for keyed records would need to preserve the relative order
of records whose comparison keys are equal.

We have also not proved that sorting an ordered list returns the same list.
That property follows from a suitable uniqueness theorem for ordered permutations.
It is useful, but it is not needed to establish the contract just proved.
Avoid treating every desirable extra property as a prerequisite for the core result.

## 10. Derive simple consequences from the strong theorem

Permutation preserves length.
It also preserves membership in both directions.
These consequences need no new induction over the sorting implementation.
They are ordinary uses of library facts about `List.Perm`.

```lean
theorem sortNat_length (xs : List Nat) :
    (sortNat xs).length = xs.length := (sortNat_perm xs).length_eq

theorem sortNat_mem (x : Nat) (xs : List Nat) :
    x ∈ sortNat xs ↔ x ∈ xs := (sortNat_perm xs).mem_iff
```

Length preservation alone would not prove content preservation.
Replacing every element with zero would preserve length.
Membership preservation alone would not preserve repeated occurrences.
Permutation is the stronger statement that supports both consequences.

This gives a general specification habit.
Choose a reusable semantic property that captures the actual contract.
Then derive weaker convenience facts for callers.
Avoid proving many isolated examples while leaving the core relationship unstated.

## 11. Search needs a different pair of properties

Our search looks for a requested natural number.
It returns `some x` at the first equal element.
It returns `none` after reaching the end without a match.
The result type records success and failure explicitly.

```lean
def findNat (wanted : Nat) : List Nat → Option Nat
  | [] => none
  | x :: xs => if wanted = x then some x else findNat wanted xs
```

Returning the matching number may look redundant because it equals the request.
The example keeps the result small while illustrating the proof pattern.
A record search would return an entire record whose key matches the request.
An indexed search could return a position and prove a bound on that position.

The important question is what a successful result guarantees.
It must equal the requested value.
It must also occur in the input list.
Both facts belong in a soundness theorem.

## 12. Prove successful search results are valid

```lean
theorem findNat_sound (wanted : Nat) (xs : List Nat) (answer : Nat)
    (h : findNat wanted xs = some answer) : answer = wanted ∧ answer ∈ xs := by
  induction xs with
  | nil => simp [findNat] at h
  | cons x xs ih =>
    simp only [findNat] at h
    split at h
    next heq =>
      have ha : x = answer := Option.some.inj h
      constructor
      · omega
      · simp [← ha]
    next hne =>
      rcases ih h with ⟨ha, hm⟩
      exact ⟨ha, List.mem_cons_of_mem x hm⟩
```

There is no successful result for an empty list.
Simplification exposes that contradiction immediately.
In the matching-head branch, equality of `some` values identifies the answer.
In the recursive branch, the induction hypothesis proves validity in the tail.

Tail membership implies membership in the full list.
That last step is small, but it matters.
The caller's contract concerns the original input, not an internal suffix.
A recursive proof must carry the result back across each discarded head.

This theorem does not yet rule out a search that always returns `none`.
Such a search has no successful results, so soundness would hold vacuously.
The missing property is completeness under an existence assumption.
That is why one theorem alone does not describe the whole search behavior.

## 13. Prove existing matches are found

```lean
theorem findNat_complete (wanted : Nat) (xs : List Nat)
    (hm : wanted ∈ xs) : findNat wanted xs = some wanted := by
  induction xs with
  | nil => simp at hm
  | cons x xs ih =>
    simp only [findNat]
    split
    next heq => simp [heq]
    next hne =>
      have ht : wanted ∈ xs := by simpa [hne] using hm
      exact ih ht
```

The membership precondition excludes the empty-list case.
If the head matches, the result is immediate.
If it does not match, membership must come from the tail.
The induction hypothesis then proves that the recursive search succeeds.

Soundness and completeness together connect an executable search to membership.
They support different uses.
Soundness lets a caller trust a returned answer.
Completeness lets a caller use failure to rule out an existing match.

For an infinite domain, an exhaustive search may not terminate when no match exists.
That situation needs a different contract, such as bounded search or a semidecision.
This chapter's lists are finite data, so exhaustive traversal always terminates.
Do not transfer completeness claims to unbounded search without a new argument.

## 14. A transformation theorem can hide an inefficient implementation

Consider reverse implemented by recursively reversing the tail
and appending the head at the end.
The definition is easy to read and prove correct.
Appending to a linked list, however, must traverse the left operand.

```lean
def reverseSlow {α : Type} : List α → List α
  | [] => []
  | x :: xs => reverseSlow xs ++ [x]

theorem reverseSlow_eq {α : Type} (xs : List α) :
    reverseSlow xs = xs.reverse := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [reverseSlow, ih]

example : findNat 4 [2, 4, 6] = some 4 := by decide
example : findNat 5 [2, 4, 6] = none := by decide
```

The equivalence theorem proves the mathematical transformation.
It does not make repeated append operations efficient.
Under a simple linked-list traversal model, the repeated work grows quadratically.
That complexity observation is informal here, rather than a machine-checked bound.

An accumulator reverse avoids those repeated traversals.
Its invariant relates the helper result to `xs.reverse ++ acc`.
The proof pattern is the same generalized-accumulator argument as chapter six.
For production code, first inspect the existing `List.reverse` implementation
and its theorems before writing another reverse operation.

## 15. Compare algorithm choices honestly

Insertion sort is a good proof example because its helper has a small contract.
Its worst-case number of comparisons grows quadratically with list length.
For large inputs, a library sorting implementation is generally a better starting point.
The bundled list library includes `List.mergeSort` and correctness theorems.

A correctness proof for one sorting function does not transfer automatically
to a different implementation with the same intended behavior.
Use that implementation's theorems, or prove an equivalence.
The proof boundary should name the actual function called by the program.

Likewise, a proof about lists does not automatically cover arrays or external buffers.
Different representations have different indexing and mutation obligations.
The mathematical contract may stay the same while the implementation proof changes.
Keep representation changes visible in the verified interface.

## 16. Exercises with explicit proof plans

**Insertion length.** Prove that inserting into a list adds exactly one element.
Use `insertNat_perm` and the length theorem for permutations.
This avoids repeating the insertion case analysis.
Check that the resulting equality has the orientation your caller needs.

**Missing search result.** Prove that `findNat wanted xs = none`
implies `wanted ∉ xs`.
Assume membership and apply `findNat_complete`.
The resulting equality between `none` and `some wanted` is impossible.

**Idempotent sorting.** Prove that sorting a sorted list changes nothing.
First establish uniqueness of ordered natural-number lists with the same permutation.
Apply uniqueness to the output and the original ordered list.
Then use that result to prove `sortNat (sortNat xs) = sortNat xs`.

**Remove repeated values.** Specify whether the first or last occurrence should remain.
Prove both membership preservation and absence of repeated output elements.
Do not require permutation with the input, because removal changes multiplicities.
A sorting contract cannot be reused unchanged for deduplication.

**Search records.** Replace numbers with pairs containing a key and a payload.
Search by key and return the entire pair.
State soundness using key equality and input membership.
If the first match matters, add a theorem excluding earlier matching positions.

## 17. Review checklist for an algorithm proof

Ask whether the theorem preserves repeated values when the application needs them.
Ask whether the order relation matches the comparison used by the program.
Ask whether a success theorem leaves failure behavior unconstrained.
Ask whether the proof concerns the actual implementation called by users.

Keep performance claims separate from result correctness.
Name the counted operation if you formalize a cost model.
Name the input-size parameter if you discuss asymptotic behavior.
State whether an observation is measured, proved, or an informal analysis.

The strongest result here is the pair of sorting theorems.
The search has both successful-result soundness and membership-based completeness.
Reverse is proved equal to the bundled mathematical operation.
Stability, ordered-permutation uniqueness, and exact complexity bounds remain exercises.

## Sources and local evidence

All Lean blocks were compiled with Lean 4.35.0 and `import Std`.
Relevant bundled files are `Init/Data/List/Perm.lean`,
`Init/Data/List/Pairwise.lean`, and `Init/Data/List/Sort/Lemmas.lean`.
They live under the supplied toolchain's `src/lean` directory.

The [pinned definitions reference](https://lean-lang.org/doc/reference/4.35.0/Definitions/)
explains the recursion mechanisms used by these definitions.
The [Lean learning page](https://lean-lang.org/learn/)
links the official tutorials and language reference for further practice.
The code in this chapter is an original worked development, not library source copied verbatim.

[Continue to number theory and certificates](08-number-theory-and-certificates.md).
