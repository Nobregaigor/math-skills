# 11. Combinatorics, finite probability, and graphs

[Previous: analysis and optimization](10-analysis-and-optimization.md)
· [Guide index](README.md)
· [Next: research workflow and reference](12-research-workflow-and-reference.md)

## What this chapter gives you

Finite mathematics makes a useful meeting point between proofs and programs.
A recursive definition can enumerate a search space.
A theorem can explain what the enumeration contains.
A checker can then turn a finite calculation into a precise mathematical fact.

This chapter develops three related examples:

1. Generate binary words and prove their count and word lengths.
2. Count favorable outcomes without introducing floating-point probability.
3. Search a directed graph with a bound and prove exactly what success means.

The executable examples use `Std` and the installed Lean 4.35.0 toolchain.
They do not import Mathlib.
Later sections explain the Mathlib representations for larger developments.
Read the `lean` blocks as one file in order, after `import Std`.

## 1. Distinguish a collection from its representation

A finite mathematical set has no repeated elements.
A list can contain the same element several times.
The difference matters whenever a proof involves counting or probability.
Counting list positions can count one mathematical value more than once.

For example, `[0, 0, 1]` has length three.
The set of its values has cardinality two.
Uniformly choosing a list position gives value zero with probability two thirds.
Uniformly choosing a value from the corresponding set gives probability one half.
Both models are valid, but they model different experiments.

Before formalizing a counting argument, choose what counts as an outcome.
Possibilities include positions, values, labeled configurations, or equivalence
classes under a symmetry.
A bijection proof must respect that choice.
An enumeration length theorem alone does not establish a bijection.

## 2. Enumerate binary words recursively

A binary word of length zero is the empty word.
A binary word of length `n + 1` starts with either `false` or `true`.
The remaining tail has length `n`.
This decomposition directly suggests an executable enumeration.

```lean
def binaryWords : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 =>
      (binaryWords n).map (false :: ·) ++
      (binaryWords n).map (true :: ·)
```

There is one empty word, so the base case is `[[]]`.
Returning `[]` instead would mean there are no words of length zero.
That small representation error would destroy the usual recurrence.
Zero-sized objects often determine the correct base case of a combinatorial
algorithm.

The two maps construct words by adding a first bit.
The append combines the two branches.
The definition uses lists because their recursion and executable operations are
convenient, not because the mathematics intrinsically depends on list ordering.

## 3. Prove the enumeration length

Let `W(n)` be the number of generated list entries.
The definition gives

$$
W(0)=1,\qquad W(n+1)=W(n)+W(n).
$$

The familiar solution is `W(n)=2^n`.
We can prove that equation directly from the program.

```lean
theorem binaryWords_length (n : Nat) : (binaryWords n).length = 2 ^ n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [binaryWords, List.length_append, List.length_map, ih, Nat.pow_succ]
    omega
```

Mapping preserves a list's length.
Appending adds lengths.
The induction hypothesis supplies the length of each branch.
The remaining equation is the arithmetic identity relating two copies of `2^n`
to multiplication by two.

This theorem establishes the number of generated positions.
It does not by itself establish that all generated words are distinct.
It does not by itself establish that every possible word occurs.
Those are separate representation properties.
State them separately when a downstream theorem needs them.

## 4. Prove that every generated word has the expected length

The next theorem connects the representation to the intended object size.
Any member of `binaryWords n` has length `n`.

```lean
theorem binaryWords_word_length (n : Nat) (w : List Bool)
    (hw : w ∈ binaryWords n) : w.length = n := by
  induction n generalizing w with
  | zero => simpa [binaryWords] using hw
  | succ n ih =>
    simp only [binaryWords, List.mem_append, List.mem_map] at hw
    rcases hw with ⟨v, hv, rfl⟩ | ⟨v, hv, rfl⟩
    · simp [ih v hv]
    · simp [ih v hv]

#guard (binaryWords 3).length = 8
#guard [true, false, true] ∈ binaryWords 3
```

Membership in an appended list gives one of two branches.
Membership in a mapped list gives an original tail and an equation describing
how the word was constructed.
Replacing the word by that construction exposes one extra list element.
The induction hypothesis supplies the tail length.

The guards check one enumeration size and one concrete member.
They complement the universal theorems but do not replace them.
For example, testing one member does not prove enumeration completeness.

## 5. Understand the execution cost

The output contains `2^n` words, each of length `n`.
Materializing all those words therefore requires space growing exponentially
with `n`, even before considering representation sharing.
No proof tactic can remove that inherent output size.

If the goal is only to count outcomes satisfying a recursive condition, use a
recurrence or dynamic program instead of constructing every word.
If the goal is to find one witness, stop when one is found.
If the goal is to verify a supplied witness, check the witness directly.
The mathematical question should determine the computational work.

Formal verification is especially useful at these boundaries.
An optimized counter can be compared with a clear enumerating specification.
A witness finder can be proved sound without pretending it enumerates all
possible witnesses efficiently.

## 6. Count an event exactly

An event in the finite model is a Boolean predicate on words.
Filter the enumeration by that predicate and take the resulting length.

```lean
def favorable (n : Nat) (event : List Bool → Bool) : Nat :=
  ((binaryWords n).filter event).length

theorem favorable_le_total (n : Nat) (event : List Bool → Bool) :
    favorable n event ≤ 2 ^ n := by
  rw [← binaryWords_length]
  exact List.length_filter_le _ _
```

Filtering cannot increase list length.
The enumeration length theorem therefore gives a bound on every favorable count.
The proof does not need to inspect the event.
It applies equally to simple predicates and complicated decidable conditions.

The fraction

$$
\frac{\operatorname{favorable}(n,E)}{2^n}
$$

is the probability of the event when choosing an enumeration position uniformly.
To identify that model with independent fair bits, also justify the enumeration's
coverage and absence of repeated words.
The executable theorems here establish the stated count and size facts.
They do not package the full independent-product probability construction.

## 7. A denominator must be nonzero

A displayed fraction needs a valid denominator.
The empty word case still has one possible position.
Thus the denominator stays positive even when `n = 0`.

```lean
theorem binaryWords_positive (n : Nat) : 0 < (binaryWords n).length := by
  rw [binaryWords_length]
  exact Nat.pow_pos (by decide)
```

This proof is small, but omitting its mathematical role can create confusing
models. An empty sample space cannot carry a uniform probability distribution
with total mass one.
The singleton empty-word space avoids that problem.

For a nonempty finite sample list, exact probability can be stored as a numerator
and positive denominator.
You can compare two probabilities by cross multiplication after establishing
positivity of both denominators.
This avoids floating-point rounding and division in the comparison algorithm.

## 8. Example: exactly two heads

Count the words with exactly two `true` values.
The list library supplies a count operation for a chosen element.
Its equality decision procedure is available for `Bool`.

```lean
def exactlyTwoHeads (w : List Bool) : Bool := decide (w.count true = 2)

#guard favorable 3 exactlyTwoHeads = 3
#guard favorable 0 (fun _ => true) = 1
#guard favorable 0 (fun _ => false) = 0
```

For length three, the favorable words are the three choices of which position is
`false`. The exact favorable-count fraction is therefore `3/8`.
The first guard checks that our executable event agrees with that calculation.
The other guards check the always-true and always-false events on the base space.

A predicate on words can encode much more than the number of heads.
It can check adjacency restrictions, parity, a checksum, or a finite automaton's
acceptance condition.
The bound `favorable_le_total` remains available without another counting proof.
Finding a closed formula for the count is a separate task.

## 9. Replace enumeration by a recurrence when possible

The binomial recurrence splits choices according to whether a distinguished
position is selected.
The boundary values and recursive equation define an efficient mathematical
specification, though the naive recursion can still repeat much work.

```lean
def chooseCount : Nat → Nat → Nat
  | 0, 0 => 1
  | 0, _ + 1 => 0
  | _ + 1, 0 => 1
  | n + 1, k + 1 => chooseCount n k + chooseCount n (k + 1)

#guard chooseCount 5 2 = 10

theorem chooseCount_zero (n : Nat) : chooseCount n 0 = 1 := by
  cases n <;> rfl
```

The theorem checks the zero-choice boundary for every `n`.
The concrete guard checks one ordinary interior value.
We have not proved that `chooseCount n k` equals the favorable count of words
having exactly `k` true bits.
That bridge requires a theorem splitting the event count along the enumeration's
two branches.

This is a useful project extension.
State the equivalence before optimizing the recurrence.
A dynamic program can store a row of Pascal's triangle and update it repeatedly.
Its invariant should say which binomial values each array position represents.
An array bound proof alone would establish memory safety, not counting correctness.

## 10. Graph search needs a precise graph model

A graph may be directed or undirected.
It may permit self-loops or multiple edges.
Its vertices may be finite even when represented by natural-number labels.
A search bound may limit edges, visited vertices, or execution steps.
These choices must appear in the definition or specification.

Our example uses a directed Boolean adjacency test:

```text
edge u v = true
```

This means one permitted directed step goes from `u` to `v`.
No symmetry is assumed.
The vertices are natural-number labels, and an explicit list supplies the
allowed next vertices, including the target for a positive-length walk.

The list is an enumeration parameter, not a proof that these are all vertices.
A missing label can prevent the search from finding an existing path.
A repeated label can repeat work.
Neither issue invalidates the soundness theorem for a successful result.

## 11. Define mathematical reachability

Reachability means there is a finite sequence of permitted steps.
A vertex reaches itself using zero steps.
A permitted first edge can be followed by another reachability proof.

```lean
inductive Reaches (edge : Nat → Nat → Bool) : Nat → Nat → Prop where
  | refl (u : Nat) : Reaches edge u u
  | step {u v w : Nat} : edge u v = true →
      Reaches edge v w → Reaches edge u w
```

This is an inductively defined mathematical relation.
Its proof objects describe finite walks.
Cycles are allowed because no condition forbids repeated vertices.
The zero-step constructor makes the relation reflexive.

Calling such objects “paths” can introduce ambiguity.
Some graph libraries reserve “path” for a walk without repeated vertices.
Read the chosen library's definitions before translating graph terminology.
Here `Reaches` requires a finite walk and nothing stronger.

## 12. Search with an edge budget

At budget zero, the search succeeds only when source equals target.
At a positive budget, it also tries every listed next vertex.
A trial succeeds when the first edge exists and the recursive search succeeds
with one fewer available edge.

```lean
def reachableWithin (edge : Nat → Nat → Bool) (vertices : List Nat) :
    Nat → Nat → Nat → Bool
  | 0, u, target => decide (u = target)
  | n + 1, u, target =>
      decide (u = target) || vertices.any (fun v =>
        edge u v && reachableWithin edge vertices n v target)
```

The budget decreases independently of which vertex is chosen.
A cycle cannot prevent termination.
The search may revisit the same vertex many times through different branches.
A visited-set algorithm can avoid some repetition, but needs a stronger invariant
explaining why discarded branches cannot hide a new answer.

This implementation returns only a Boolean result.
It does not return a shortest path or an explicit witness list.
Its theorem will recover a mathematical reachability proof from success.
If an application must display a path, change the output to carry the witness.

## 13. Prove soundness independently of completeness

A search is sound if success implies a real walk in the graph.
That claim does not require the vertex list to be complete.
Every successful recursive branch still uses an actual edge and a successful
smaller search.

```lean
theorem reachableWithin_sound (edge : Nat → Nat → Bool)
    (vertices : List Nat) (n u target : Nat)
    (h : reachableWithin edge vertices n u target = true) :
    Reaches edge u target := by
  induction n generalizing u with
  | zero =>
    have hu : u = target := by simpa [reachableWithin] using h
    subst target
    exact Reaches.refl u
  | succ n ih =>
    simp only [reachableWithin, Bool.or_eq_true, decide_eq_true_eq,
      List.any_eq_true, Bool.and_eq_true] at h
    rcases h with hu | ⟨v, _, huv, hv⟩
    · subst target
      exact Reaches.refl u
    · exact Reaches.step huv (ih v hv)
```

The base branch converts a Boolean equality decision into an equality proof.
The recursive branch extracts a successful next vertex from `List.any`.
It then combines the checked first edge with the induction hypothesis.
The proof follows the program's structure closely.

## 14. Inspect both kinds of negative result

A chain graph has an edge from each natural number to its successor.
A walk from zero to three needs three edges.
The following checks distinguish a small budget from a missing enumeration entry.

```lean
def chainEdge (u v : Nat) : Bool := decide (v = u + 1)

#guard reachableWithin chainEdge [0, 1, 2, 3] 3 0 3
#guard !reachableWithin chainEdge [0, 1, 2, 3] 2 0 3
#guard !reachableWithin chainEdge [0, 1] 3 0 3
#guard reachableWithin chainEdge [] 0 7 7
```

The second check fails because the budget is too small.
The third fails because the required next vertices are not all listed.
Neither negative answer proves that three is unreachable from zero in the
underlying infinite chain graph.
A negative result needs a completeness theorem matching its search boundary.

The final check records zero-edge reachability.
No adjacency query or listed vertex is needed when the endpoints coincide.
This behavior comes directly from the intended reflexive reachability definition.

## 15. State the exact bounded specification

We can describe the search boundary as a proposition.
At each nonzero budget, either the endpoints already match, or there is a listed
next vertex with an edge and a smaller bounded walk.

```lean
def boundedPath (edge : Nat → Nat → Bool) (vertices : List Nat) :
    Nat → Nat → Nat → Prop
  | 0, u, target => u = target
  | n + 1, u, target => u = target ∨
      ∃ v, v ∈ vertices ∧ edge u v = true ∧ boundedPath edge vertices n v target
```

This specification includes both the budget and the enumeration restriction.
It does not hide either behind the word “reachable.”
The Boolean algorithm agrees with it in both directions:

```lean
theorem reachableWithin_iff (edge : Nat → Nat → Bool)
    (vertices : List Nat) (n u target : Nat) :
    reachableWithin edge vertices n u target = true ↔
      boundedPath edge vertices n u target := by
  induction n generalizing u with
  | zero => simp [reachableWithin, boundedPath]
  | succ n ih =>
    simp [reachableWithin, boundedPath, ih]
```

This is a complete decision theorem for the bounded proposition.
Failure rules out walks described by that proposition.
To rule out all finite walks in a finite graph, add a complete vertex enumeration
and a theorem reducing arbitrary reachability to a sufficiently short walk.
That reduction is a mathematical theorem, not an extra search setting.

## 15.1. A certificate-first graph workflow

A large external graph search can be expensive to reproduce inside a prover.
An explicit walk is often a much smaller certificate than the search history.
The certificate contains the ordered vertices and, where necessary, edge labels.
A verifier checks the endpoints and every consecutive edge.

For a directed graph, the verifier must preserve edge direction.
Checking that either direction exists would certify a walk in a different graph.
For a weighted graph, checking the walk does not yet certify its shortest length.
It certifies reachability and, with an exact sum, the cost of that walk.

A shortest-path certificate needs both an upper and a lower argument.
The displayed walk supplies an upper bound on the optimum cost.
A suitable potential function can supply a lower bound through local edge
inequalities. Proving that those inequalities telescope is the reusable theorem.
Then the concrete certificate checker only verifies finitely many comparisons.

This pattern scales well when the search engine is complicated.
The search engine proposes data; a small proved checker validates the data.
A failed certificate is a rejected claim, even if the external engine is trusted
for ordinary computation.
The mathematical assurance comes from the checked theorem and accepted data.

Negative reachability has a different useful certificate.
Supply a set of vertices containing the source but excluding the target.
Show that every outgoing edge from that set stays inside the set.
An induction on walks then proves that the target cannot be reached.
For a finite graph, checking that closure property can be cheaper than replaying
an entire unsuccessful exploration.

The bounded search above is a complete worked example for its stated domain.
The certificate designs in this subsection are extension plans.
Their lower-bound and closure theorems are not claimed as executable results of
this chapter.

## 16. Choose Mathlib objects for larger work

For finite collections, Mathlib offers finite-set and finite-type interfaces.
Use those when cardinality, duplicate-free enumeration, and finite sums become
central to the argument.
A list representation can still serve an executable implementation, joined to the
mathematical collection by a representation theorem.

For undirected simple graphs, inspect Mathlib's `SimpleGraph` interface.
Its [walk definitions](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Combinatorics/SimpleGraph/Walk/Basic.html)
and [path-related results](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Combinatorics/SimpleGraph/Paths.html)
explain the library's chosen terminology.
Our directed adjacency function does not automatically satisfy that interface's
symmetry and loop restrictions.

For probability beyond finite counts, choose a probability measure and measurable
space. Events then need the appropriate measurability properties.
Mathlib's [probability-measure interface](https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/ProbabilityMeasure.html)
provides a bundled probability-measure representation.
The simple favorable-count model here does not replace measure theory.

The online Mathlib documentation can target a different Lean version from the
local 4.35.0 toolchain used for these blocks.
Pin a compatible Mathlib project and check exact imports there.
No Mathlib program in this chapter is claimed as locally compiled evidence.

## 17. Worked exercises and evidence

**Exercise 1.** Why is there one word of length zero?

There is exactly one list with no entries: the empty list.
Counting it makes the recursive decomposition consistent with `2^0 = 1`.
An empty list of outcomes would describe a different, empty sample space.

**Exercise 2.** Does an enumeration length theorem prove uniform fair bits?

No. It counts positions, while a fair-bit interpretation also needs coverage,
distinctness, and the intended distribution on outcomes.
Representation properties and probability assumptions must be supplied explicitly.

**Exercise 3.** Does sound graph search require every vertex to be listed?

No. Success still supplies a genuine sequence of edges.
Completeness requires enough enumeration coverage to find every permitted witness.
This is why soundness and completeness deserve separate theorem statements.

**Exercise 4.** Can increasing the budget fix an incomplete vertex list?

Not in general. A missing required intermediate vertex can block every branch.
A larger depth limit cannot create an unlisted next vertex.
The third chain-graph guard provides a concrete example.

**Exercise 5.** What is still needed for an efficient binomial counter?

Prove agreement with the intended counting specification.
Then replace repeated recursion by a table update and prove its row invariant.
The displayed recurrence and one boundary theorem do not establish that whole
algorithmic development.

The checked blocks use Lean 4.35.0 and `Std`.
Relevant bundled source files include `Init/Data/List/Basic.lean`,
`Init/Data/List/Lemmas.lean`, and `Init/Data/List/Count.lean`, under
`~/.elan/toolchains/leanprover--lean4---v4.35.0/src/lean`.
They supply the map, membership, filtering, and count operations used above.

[Continue to research workflow and reference](12-research-workflow-and-reference.md).
