# 05. Sets, relations, and finite search

[Guide index](README.md)

[Previous: induction and data](04-induction-and-data.md) ·
[Next: recursion and termination](06-recursion-and-termination.md)

Lean version for the executable examples: **4.35.0**.
Run the `lean` blocks in order after `import Std`.
The examples use only Lean's bundled library.
They distinguish mathematical sets from concrete lists used by algorithms.

## 5.1. Membership is a proposition

A set answers a mathematical question: does this element belong?
One direct representation is a function from elements to propositions.
For an element `x`, applying the function gives the membership claim.
This representation does not by itself provide an enumeration or decision procedure.

For sets over a type $\alpha$, the basic interpretation is

$$
A : \alpha \to \mathrm{Prop},
\qquad x \in A \;\Longleftrightarrow\; A(x).
$$

The right-hand side is a proposition to prove, rather than a list lookup to run.

We use a small local name to expose this idea without importing Mathlib.
In a Mathlib project, use its established `Set` API instead.
The local definitions here are teaching examples, not a competing set library.
The representation helps explain why set proofs often become ordinary logic proofs.

```lean
abbrev PredicateSet (α : Type) := α → Prop

def setSubset {α : Type} (A B : PredicateSet α) : Prop :=
  ∀ x, A x → B x

def setIntersection {α : Type} (A B : PredicateSet α) : PredicateSet α :=
  fun x => A x ∧ B x

def setUnion {α : Type} (A B : PredicateSet α) : PredicateSet α :=
  fun x => A x ∨ B x
```

Read `A x` as “x is in A.”
Read `setSubset A B` as “every member of A is a member of B.”
The definitions do not ask whether `α` is finite.
They also do not require an equality test on elements.

## 5.2. Inclusion proofs are functions

To prove an inclusion, take an arbitrary element and assume membership.
Then transform that membership evidence into membership in the larger set.
The proof is the implication pattern from Chapter 3.
No separate set-specific reasoning engine is needed.

```lean
theorem intersectionSubsetLeft {α : Type} (A B : PredicateSet α) :
    setSubset (setIntersection A B) A := by
  intro x hx
  exact hx.1

theorem subsetTransitive {α : Type} (A B C : PredicateSet α)
    (hAB : setSubset A B) (hBC : setSubset B C) : setSubset A C := by
  intro x hx
  exact hBC x (hAB x hx)
```

This style scales to nested sets and indexed families.
The key step is usually to unfold only the operation that hides the needed logic.
Unfolding every definition at once can make the goal much harder to read.
Keep useful mathematical names visible until their contents matter.

## 5.3. Set equality is pointwise logical equivalence

Two predicate sets are equal when their membership propositions agree everywhere.
Function extensionality reduces equality of the functions to a pointwise equality.
Propositional extensionality turns an equivalence into equality of propositions.
The following helper packages those two steps.

```lean
theorem predicateSetExt {α : Type} (A B : PredicateSet α)
    (h : ∀ x, A x ↔ B x) : A = B := by
  funext x
  exact propext (h x)

theorem intersectionCommutative {α : Type} (A B : PredicateSet α) :
    setIntersection A B = setIntersection B A := by
  apply predicateSetExt
  intro x
  constructor
  · intro hx
    exact ⟨hx.2, hx.1⟩
  · intro hx
    exact ⟨hx.2, hx.1⟩
```

An equality of sets says nothing about their internal presentation or enumeration.
For example, two lists can enumerate the same set in different orders.
Those lists remain unequal as lists.
Choose the equality notion that matches the mathematical object you mean.

## 5.4. Images introduce existential witnesses

The image of a set under a function contains outputs produced from its members.
An image-membership proof therefore carries an input witness.
It must also show that the witness belongs to the original set.
Finally it connects the function's output with the proposed image element.

```lean
def setImage {α β : Type} (f : α → β) (A : PredicateSet α) :
    PredicateSet β :=
  fun y => ∃ x, A x ∧ f x = y

def setPreimage {α β : Type} (f : α → β) (B : PredicateSet β) :
    PredicateSet α :=
  fun x => B (f x)

theorem imageContains {α β : Type} (f : α → β) (A : PredicateSet α)
    (x : α) (hx : A x) : setImage f A (f x) := by
  exact ⟨x, hx, rfl⟩
```

A preimage is easier to evaluate because the input is already available.
An image may require solving an inverse problem to find a suitable witness.
This difference explains why a decidable source membership test need not give
a useful decision procedure for membership in the image of an arbitrary function.

## 5.5. Functions connect inclusion and preimages

A useful law relates image inclusion to preimage inclusion.
It says that all outputs of members of A lie in B precisely when every member
of A maps into B.
Writing the proof exposes how the existential witness is used.

```lean
theorem imageSubsetIff {α β : Type} (f : α → β)
    (A : PredicateSet α) (B : PredicateSet β) :
    setSubset (setImage f A) B ↔ setSubset A (setPreimage f B) := by
  constructor
  · intro h x hx
    exact h (f x) ⟨x, hx, rfl⟩
  · intro h y hy
    obtain ⟨x, hx, hxy⟩ := hy
    rw [← hxy]
    exact h x hx
```

This pattern appears in algebra, topology, and program specifications.
A complicated statement about outputs can become a simpler statement about inputs.
The law itself does not depend on continuity, injectivity, or finiteness.
Additional structure becomes relevant only for stronger conclusions.

## 5.6. A relation is a two-input proposition

A binary relation assigns a proposition to a pair of elements.
Examples include equality, order, divisibility, adjacency, and simulation.
Different relations require different laws.
Do not infer symmetry merely because a relation is written between two objects.

```lean
def RelReflexive {α : Type} (R : α → α → Prop) : Prop :=
  ∀ x, R x x

def RelSymmetric {α : Type} (R : α → α → Prop) : Prop :=
  ∀ x y, R x y → R y x

def RelTransitive {α : Type} (R : α → α → Prop) : Prop :=
  ∀ x y z, R x y → R y z → R x z

theorem equalityReflexive {α : Type} : RelReflexive (@Eq α) := by
  intro x
  rfl
```

An equivalence relation satisfies all three laws.
A preorder needs reflexivity and transitivity.
A directed graph relation may satisfy neither symmetry nor transitivity.
These differences determine which proof steps are legal.

## 5.7. Inverse images preserve equivalence laws

Suppose a relation `R` compares outputs of a function `f`.
It induces a relation on inputs by comparing their images.
If `R` is transitive, the induced relation is also transitive.
No property of `f` is needed for this law.

```lean
def pulledRelation {α β : Type} (f : α → β) (R : β → β → Prop) :
    α → α → Prop :=
  fun x y => R (f x) (f y)

theorem pulledTransitive {α β : Type} (f : α → β) (R : β → β → Prop)
    (hR : RelTransitive R) : RelTransitive (pulledRelation f R) := by
  intro x y z hxy hyz
  exact hR (f x) (f y) (f z) hxy hyz

theorem pulledSymmetric {α β : Type} (f : α → β) (R : β → β → Prop)
    (hR : RelSymmetric R) : RelSymmetric (pulledRelation f R) := by
  intro x y hxy
  exact hR (f x) (f y) hxy
```

This construction describes “equivalent after observation.”
Two programs might be related because their observable outputs agree.
Two integers might be related because they have the same remainder.
The function defines what information the relation keeps.

## 5.8. Composition hides an intermediate witness

Relational composition says that one relation can be followed by another.
The intermediate point is existentially quantified.
To use a composed relation, unpack that point and its two connecting facts.
To prove one, provide the point and both facts.

```lean
def composeRelation {α β γ : Type}
    (R : α → β → Prop) (S : β → γ → Prop) : α → γ → Prop :=
  fun x z => ∃ y, R x y ∧ S y z

theorem composeRelations {α β γ : Type}
    (R : α → β → Prop) (S : β → γ → Prop)
    (x : α) (y : β) (z : γ) (hxy : R x y) (hyz : S y z) :
    composeRelation R S x z := by
  exact ⟨y, hxy, hyz⟩
```

In graph language, the witness is a middle vertex.
In transition systems, it is an intermediate state.
In algebra, it may be a factor or a representative.
The same proof structure serves each interpretation.

## 5.9. A finite list is an enumeration with order and duplicates

Algorithms often need to inspect candidates one at a time.
A predicate set does not supply that order of inspection.
A list does, but it carries more information than set membership.
Its order and duplicate entries can affect runtime and chosen answers.

Consider `[2, 3, 2]` and `[3, 2]`.
They have the same members as predicate sets.
They have different lengths and different first elements.
A first-match search can therefore return different answers on them.

```lean
def listAsSet {α : Type} (xs : List α) : PredicateSet α :=
  fun x => x ∈ xs

example : listAsSet [2, 3, 2] 2 := by simp [listAsSet]

example : ¬ listAsSet [2, 3, 2] 4 := by simp [listAsSet]

example : ([2, 3, 2] : List Nat) ≠ [3, 2] := by decide
```

When moving between these representations, state what is preserved.
Membership preservation does not imply order preservation.
Removing duplicates preserves membership but changes counts.
Multiset problems require a representation that keeps multiplicities.

## 5.10. Algorithm: finite intersection by filtering

To keep the elements of one list that occur in another, use a membership filter.
This computes an intersection enumeration.
It preserves the order and multiplicity of retained entries in the first list.
It does not produce a canonical finite set representation.

```lean
def intersectLists (xs ys : List Nat) : List Nat :=
  xs.filter (fun x => decide (x ∈ ys))

example : intersectLists [4, 2, 4, 7] [2, 4, 9] = [4, 2, 4] := rfl

theorem intersectListsMembership (xs ys : List Nat) (x : Nat) :
    x ∈ intersectLists xs ys ↔ x ∈ xs ∧ x ∈ ys := by
  simp [intersectLists]
```

The theorem precisely describes the set of retained values.
It intentionally says nothing about duplicate elimination.
With linear membership tests, the straightforward comparison work is proportional
to the product of the input lengths in the worst case.

For large inputs, a hash set or balanced tree may be preferable.
That change needs its own assumptions about hashing or ordering and its own API.
The membership theorem remains the useful specification to preserve.
Do not rewrite downstream mathematics around the chosen storage structure.

## 5.11. Algorithm: return a member with its property

Chapter 3 returned a witness with evidence of a predicate.
We now strengthen the result to include membership in the input list.
The function's dependent result type mentions the specific list being searched.
A successful answer therefore cannot silently come from another source.

```lean
def findCertifiedMember {α : Type} (P : α → Prop) [DecidablePred P] :
    (xs : List α) → Option {x : α // x ∈ xs ∧ P x}
  | [] => none
  | a :: xs =>
      if ha : P a then
        some ⟨a, List.mem_cons_self, ha⟩
      else
        match findCertifiedMember P xs with
        | none => none
        | some answer =>
            some ⟨answer.val,
              List.mem_cons_of_mem a answer.property.1,
              answer.property.2⟩
```

The tail search produces a certificate for the tail list.
The caller adds the fact that tail membership implies membership in the whole list.
This is the only proof repair needed when returning from the recursive call.
The predicate proof itself remains unchanged.

```lean
def certifiedMultiple :
    Option {n : Nat // n ∈ [5, 7, 12, 18] ∧ n % 3 = 0} :=
  findCertifiedMember (fun n : Nat => n % 3 = 0) [5, 7, 12, 18]

example : certifiedMultiple.map Subtype.val = some 12 := rfl
```

The type guarantees validity of a returned candidate.
The displayed example checks the chosen candidate for one concrete input.
A universal first-match theorem would additionally describe all earlier entries.
Do not read that stronger guarantee into the current result type.

## 5.12. Graphs separate edges from paths

An edge is one allowed step.
A path is a sequence of allowed steps.
The edge relation need not already contain every pair connected by a path.
Reachability adds those multi-step connections.

For an executable example, use natural-number vertex names and Boolean edges.
The Boolean representation gives a computable answer for each edge test.
The proposition `edge s t = true` states that a tested edge exists.
This makes the computational and logical sides explicit.

```lean
abbrev EdgeTable := Nat → Nat → Bool

def sampleEdges (s t : Nat) : Bool :=
  (s == 0 && t == 1) || (s == 1 && t == 2) ||
  (s == 2 && t == 3) || (s == 1 && t == 1)

example : sampleEdges 0 1 = true := rfl

example : sampleEdges 0 3 = false := rfl
```

There is a route from `0` to `3`, even though the direct edge test is false.
The self-loop at `1` also allows arbitrarily long walks with repeated vertices.
A terminating search must avoid expanding such walks forever.
Our first solution bounds the number of edges explored.

## 5.13. Specify bounded search before writing it

Choose a list of allowed destination vertices for each step.
Choose a natural-number budget.
Budget zero allows only the empty path, whose endpoints are equal.
A positive budget allows equality immediately or one edge followed by a smaller path.

```lean
def ReachWithin (vertices : List Nat) (edge : EdgeTable) :
    Nat → Nat → Nat → Prop
  | 0, source, target => source = target
  | budget + 1, source, target =>
      source = target ∨
      ∃ next, next ∈ vertices ∧ edge source next = true ∧
        ReachWithin vertices edge budget next target
```

This is an “at most budget” specification.
Equality is accepted even when unused budget remains.
Every vertex entered by an edge must occur in `vertices`.
The initial source is allowed to be outside the list.

The specification does not assert that `vertices` lists every natural number.
It defines a restricted search problem whose domain is explicit.
That restriction will appear in both the algorithm and its correctness theorem.
Changing the candidate list changes the problem being solved.

## 5.14. Algorithm: exhaustive bounded reachability

The algorithm first checks whether the endpoints already agree.
Otherwise, it tries every allowed next vertex.
An edge must exist, and the recursive search must reach the target.
The budget decreases at every recursive call.

```text
boundedReach(vertices, edge, budget, source, target):
  if source equals target, return true
  if budget is zero, return false
  for each next vertex in vertices:
    if edge(source, next) and boundedReach(budget - 1, next, target):
      return true
  return false
```

```lean
def boundedReach (vertices : List Nat) (edge : EdgeTable) :
    Nat → Nat → Nat → Bool
  | 0, source, target => decide (source = target)
  | budget + 1, source, target =>
      decide (source = target) ||
      vertices.any (fun next =>
        edge source next && boundedReach vertices edge budget next target)

example : boundedReach [0, 1, 2, 3] sampleEdges 3 0 3 = true := rfl

example : boundedReach [0, 1, 2, 3] sampleEdges 2 0 3 = false := rfl

example : boundedReach [0, 1, 2, 3] sampleEdges 0 2 2 = true := rfl
```

The concrete tests cover a successful route, an insufficient budget, and the empty path.
They do not replace the universal correctness theorem below.
Their value is to catch misunderstandings about the intended budget convention.
Different conventions often disagree exactly at these boundary cases.

## 5.15. Prove soundness and completeness for the stated problem

The required theorem equates the Boolean answer with `ReachWithin`.
The forward implication establishes soundness of successful answers.
The reverse implication establishes that every specified bounded route is found.
Both directions concern the supplied vertex list and budget.

```lean
theorem boundedReachCorrect (vertices : List Nat) (edge : EdgeTable)
    (budget source target : Nat) :
    boundedReach vertices edge budget source target = true ↔
      ReachWithin vertices edge budget source target := by
  induction budget generalizing source with
  | zero =>
      simp [boundedReach, ReachWithin]
  | succ budget ih =>
      simp [boundedReach, ReachWithin, List.any_eq_true, ih,
        Bool.and_eq_true, Bool.or_eq_true]
```

The induction follows the budget, because that is what the algorithm decreases.
The source changes on each recursive call, so it is generalized.
The list membership condition comes from the specification of `List.any`.
The Boolean connectives become their corresponding logical conditions.

This proof is short because the definitions express the same decomposition.
It still establishes a quantified theorem for every edge table and input.
The theorem is not merely a replay of the three concrete tests.
It checks the correspondence between the executable and logical representations.

## 5.16. Connect bounded search to ordinary reachability

Define unbounded reachability inductively.
An empty path reaches its starting vertex.
An edge followed by an existing path produces another path.
Unlike `ReachWithin`, this relation does not include a candidate list or budget.

```lean
inductive Reachable (edge : EdgeTable) : Nat → Nat → Prop where
  | refl (x : Nat) : Reachable edge x x
  | step {source next target : Nat} :
      edge source next = true → Reachable edge next target →
      Reachable edge source target

theorem withinImpliesReachable (vertices : List Nat) (edge : EdgeTable)
    (budget source target : Nat)
    (h : ReachWithin vertices edge budget source target) :
    Reachable edge source target := by
  induction budget generalizing source with
  | zero =>
      have heq : source = target := h
      subst source
      exact .refl target
  | succ budget ih =>
      change source = target ∨ _ at h
      cases h with
      | inl heq =>
          subst source
          exact .refl target
      | inr hex =>
          obtain ⟨next, _, hedge, htail⟩ := hex
          exact .step hedge (ih next htail)
```

A successful bounded search therefore proves ordinary reachability as well.
A failed bounded search does not prove ordinary non-reachability.
A longer route or an omitted intermediate vertex may still exist.
This asymmetry is essential when interpreting bounded model checking.

## 5.17. What failure really establishes

Suppose the search result is false.
The correctness theorem rules out every route allowed by the bounded specification.
It cannot rule out routes beyond that boundary.
The theorem statement tells you exactly where the negative conclusion stops.

```lean
theorem boundedFailure (vertices : List Nat) (edge : EdgeTable)
    (budget source target : Nat)
    (h : boundedReach vertices edge budget source target = false) :
    ¬ ReachWithin vertices edge budget source target := by
  intro hpath
  have hs := (boundedReachCorrect vertices edge budget source target).mpr hpath
  rw [h] at hs
  cases hs
```

To turn bounded failure into global failure on a finite graph, more mathematics is needed.
One route proves that any reachable pair has a path without repeated vertices.
Then a bound derived from the finite vertex count becomes sufficient.
That global bound theorem is not proved by this chapter's code.

## 5.18. Cost and the next algorithm to choose

Let `v` be the length of the candidate list and `k` the budget.
The exhaustive search may revisit the same state many times.
Its search tree can grow exponentially with `k` when branching remains large.
Duplicate vertices in the list add redundant branches without adding reachability facts.

This algorithm is useful as a small reference implementation and for bounded problems.
For larger graphs, breadth-first search avoids repeated expansion using a visited set.
A queue processes vertices in nondecreasing distance from the source.
The proof then needs invariants about the queue, visited set, and recorded predecessors.

Memoization is another possible improvement for repeated bounded subproblems.
Cache by both current vertex and remaining budget.
Caching only by vertex can be wrong when different budgets permit different routes.
Keep the proven bounded specification while changing how results are computed.

## 5.19. Exercises and checked consequences

Prove that a successful computation yields the unbounded reachability proposition.
Use the Boolean correctness theorem first.
Then use the bridge from `ReachWithin` to `Reachable`.
This composes two small results without reopening either induction.

```lean
theorem exerciseSuccessfulSearch (vertices : List Nat) (edge : EdgeTable)
    (budget source target : Nat)
    (h : boundedReach vertices edge budget source target = true) :
    Reachable edge source target := by
  exact withinImpliesReachable vertices edge budget source target
    ((boundedReachCorrect vertices edge budget source target).mp h)

theorem exerciseConcreteRoute : Reachable sampleEdges 0 3 := by
  apply exerciseSuccessfulSearch [0, 1, 2, 3] sampleEdges 3 0 3
  rfl
```

As a design exercise, replace the Boolean output with a returned path certificate.
Record enough information to reconstruct the intermediate vertices.
Require each recorded edge to be valid in the certificate type.
Then prove that forgetting the certificate recovers the Boolean success condition.

## 5.20. Sources, boundaries, and representation choices

The examples were checked with the installed Lean 4.35.0.
The local list membership, filtering, and `any` facts are in
`~/.elan/toolchains/leanprover--lean4---v4.35.0/src/lean/Init/Data/List/Lemmas.lean`.
The adjacent `Basic.lean` supplies the corresponding list operations.

The [Lean 4.35.0 reference](https://lean-lang.org/doc/reference/4.35.0/)
documents the underlying type system and bundled types.
Mathlib's [sets and functions chapter](https://leanprover-community.github.io/mathematics_in_lean/C04_Sets_and_Functions.html)
shows the established set interface used in larger mathematical developments.

Predicate sets express membership without promising an algorithm.
Finite lists support iteration while retaining order and duplicates.
Bounded graph search gives complete answers only for its explicit restricted specification.
Choose each representation by the mathematical claim and computation you need.
