# 04. Induction and data: make the proof follow the object

[Guide index](README.md)

[Previous: logic and proofs](03-logic-and-proofs.md) ·
[Next: sets, relations, and finite search](05-sets-relations-and-finite-search.md)

Lean version for the executable examples: **4.35.0**.
Run the `lean` blocks in order, after `import Std`.
The examples use the bundled library and require no Mathlib dependency.
They construct their data and proofs in the same file.

## 4.1. Data descriptions determine proof shapes

An inductive type describes the ways an object can be built.
A list is empty, or it has a head and a smaller list as its tail.
A tree is a leaf, or it joins smaller trees.
A proof about every such object must handle every construction rule.

This connection gives a practical way to find proofs.
First inspect how the data is built.
Then give one argument for each constructor.
For recursive constructors, use the result already known for smaller pieces.

Lean generates elimination and recursion principles from an inductive declaration.
Tactics such as `cases` and `induction` use those principles.
They do not guess an arbitrary pattern for the proof.
The available constructors explain why the case list is complete.

## 4.2. An enumerated type has finitely many constructors

Start with a type describing three traffic signals.
The constructors are named alternatives with no further data.
Pattern matching handles each alternative explicitly.
Lean checks that the definition covers every possible input.

```lean
inductive Signal where
  | stop
  | ready
  | go
  deriving DecidableEq, Repr

def nextSignal : Signal → Signal
  | .stop => .ready
  | .ready => .go
  | .go => .stop

example : nextSignal .stop = .ready := rfl
```

An incomplete match is rejected unless another mechanism handles the missing case.
This protects a program when a new alternative is added later.
Every function consuming that type may need another branch.
The resulting errors identify the places whose behavior needs a decision.

## 4.3. Case analysis proves facts about all alternatives

The signal advances through a cycle of length three.
To prove this, examine the three constructors.
In each branch, the definition computes to the original signal.
`rfl` finishes once the case has been selected.

```lean
theorem signalCycle (s : Signal) :
    nextSignal (nextSignal (nextSignal s)) = s := by
  cases s with
  | stop => rfl
  | ready => rfl
  | go => rfl

theorem signalNeverFixed (s : Signal) : nextSignal s ≠ s := by
  cases s <;> decide
```

The operator `<;>` runs the next tactic on every resulting goal.
It is convenient when the branches have the same short ending.
When branches need different arguments, use named cases and bullets instead.
Readable branch structure matters more than saving a few characters.

## 4.4. Constructors can carry data

A result can record either a successful value or a message explaining failure.
Each constructor determines the fields available after case analysis.
The successful branch below contains a natural number.
The failure branch contains a string.

```lean
inductive Reading where
  | valid (value : Nat)
  | invalid (message : String)
  deriving Repr

def readingValue : Reading → Option Nat
  | .valid n => some n
  | .invalid _ => none

example : readingValue (.valid 12) = some 12 := rfl

example : readingValue (.invalid "missing") = none := rfl
```

The underscore means that a field is intentionally unused.
It does not mean that Lean failed to determine the field.
Pattern matching tells the compiler how to use the outer constructor.
The fields become ordinary local values in the selected branch.

## 4.5. Natural numbers support structural induction

For proofs, a natural number can be viewed as zero or a successor.
To prove a property at zero, establish the base case.
For a successor, assume the property for its predecessor.
Then prove that the property survives one additional step.

We define a function that adds one for every successor it sees.
Its result should equal its input.
The definition and theorem use the same two-case structure.
This is the simplest example of a computation guiding its proof.

```lean
def countSteps : Nat → Nat
  | 0 => 0
  | n + 1 => countSteps n + 1

theorem countStepsCorrect (n : Nat) : countSteps n = n := by
  induction n with
  | zero => rfl
  | succ n ih =>
      simp [countSteps, ih]
```

`ih` names the induction hypothesis for the smaller number.
It is an assumption justified by the induction principle.
It is not permission to assume the whole theorem for the current input.
The successor case must still connect the smaller case to the current one.

## 4.6. Recursive definitions need a decreasing argument

In `countSteps`, each recursive call uses the predecessor `n`.
Lean recognizes that predecessor as a structurally smaller argument.
The function therefore terminates for every natural-number input.
No external stopping assumption is required.

A recursive call using the original input would not make this progress.
Changing arithmetic notation does not by itself establish a smaller argument.
More complex algorithms may need an explicit decreasing measure.
Chapter 6 develops that case in detail.

For now, prefer direct recursion on a constructor whenever it fits the problem.
It gives a clear stopping rule and a predictable induction principle.
The extra clarity often matters more than matching informal pseudocode exactly.
A later optimization can preserve the original specification.

## 4.7. Lists combine a base case with a recursive tail

A list over `α` is either `[]` or `x :: xs`.
The second constructor contains a head `x : α` and a tail `xs : List α`.
The tail is smaller in the structural sense used by recursion.
No numerical length proof is needed to recurse directly on it.

Here is an explicit map operation.
It applies a function to each element while preserving order.
The definition is generic over the element and result types.
Those types are inferred from the function and list in ordinary calls.

```lean
def mapItems {α β : Type} (f : α → β) : List α → List β
  | [] => []
  | x :: xs => f x :: mapItems f xs

example : mapItems (fun n : Nat => n + 1) [2, 4, 8] = [3, 5, 9] := rfl

example : mapItems (fun n : Nat => n * n) [] = [] := rfl
```

The empty-list example fixes the input type through the function annotation.
Without any elements or other type information, an empty list can be ambiguous.
Add the smallest useful type annotation when inference lacks evidence.
Do not add type annotations everywhere merely because one case needed one.

## 4.8. Prove that mapping preserves length

The mathematical statement is

$$
\operatorname{length}(\operatorname{map}(f,xs))
= \operatorname{length}(xs).
$$

At an empty list, both lengths are zero.
At a nonempty list, both lengths add one to the corresponding tail length.
The induction hypothesis identifies those tail lengths.
The simplifier performs the remaining constructor calculations.

```lean
theorem mapItemsLength {α β : Type} (f : α → β) (xs : List α) :
    (mapItems f xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
      simp [mapItems, ih]
```

This theorem holds for every function `f`.
It does not require `f` to preserve equality, order, or distinctness.
The claim only concerns how many outputs are produced.
Keep specifications this precise: different properties require different assumptions.

## 4.9. A recursive proof can reveal a reusable equation

Mapping over a concatenation should match concatenating the mapped parts.
This property supports reasoning about batches and divide-and-combine algorithms.
Induct on the first list, because append recurses on that list.
The second list remains unchanged throughout the induction.

```lean
theorem mapItemsAppend {α β : Type} (f : α → β)
    (xs ys : List α) :
    mapItems f (xs ++ ys) = mapItems f xs ++ mapItems f ys := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
      simp [mapItems, ih]
```

If an induction feels unhelpful, inspect which argument the definition reduces on.
Induction on an unrelated parameter may leave the main expression unchanged.
The correct variable often follows directly from the function equations.
For nested recursion, this choice deserves special attention.

## 4.10. Algorithm: a direct list reversal

The simplest reversal removes the head, reverses the tail, and appends the head.
Its mathematical recurrence is easy to read.
Its cost is less attractive for long lists.
Appending at the end walks through the already reversed tail each time.

```text
reverseSlow([]) = []
reverseSlow(x :: xs) = reverseSlow(xs) ++ [x]
```

```lean
def reverseSlow {α : Type} : List α → List α
  | [] => []
  | x :: xs => reverseSlow xs ++ [x]

example : reverseSlow [1, 2, 3, 4] = [4, 3, 2, 1] := rfl

theorem reverseSlowLength {α : Type} (xs : List α) :
    (reverseSlow xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
      simp [reverseSlow, ih]
```

If the input has length `n`, the repeated appends have quadratic total traversal.
This statement concerns a list-cell cost model for the shown definition.
It is not a measured runtime result for every backend or compiler optimization.
Correctness and performance are separate claims with separate evidence.

## 4.11. An accumulator changes the state of the algorithm

A faster reversal pushes each removed head onto an accumulator.
Adding at the front of a list takes one constructor operation.
The recursive call therefore needs no append after it returns.
The accumulated list records the part already processed.

```lean
def reverseAcc {α : Type} : List α → List α → List α
  | [], acc => acc
  | x :: xs, acc => reverseAcc xs (x :: acc)

def reverseFast {α : Type} (xs : List α) : List α :=
  reverseAcc xs []

example : reverseFast [1, 2, 3, 4] = [4, 3, 2, 1] := rfl
```

Each step removes exactly one input cell and adds one output cell.
The traversal uses a linear number of these operations.
The function remains pure: the accumulator is a new logical value at each step.
An optimized compiler may reuse storage when its rules permit it.

## 4.12. Strengthen the theorem to match the changing state

Trying to prove only `reverseAcc xs [] = reverseSlow xs` is awkward.
The recursive call changes the accumulator from `[]` to `x :: []`.
The induction hypothesis about an empty accumulator then does not apply.
The remedy is a stronger theorem covering every accumulator.

The useful invariant is

$$
\operatorname{reverseAcc}(xs,acc)
= \operatorname{reverseSlow}(xs) \mathbin{++} acc.
$$

The stronger statement explains exactly what the accumulator means.
It also makes the desired empty-accumulator theorem an immediate consequence.
This is a general lesson for verified loops and tail-recursive functions.
Describe the whole state, including the part that changes at each step.

```lean
theorem reverseAccInvariant {α : Type} (xs acc : List α) :
    reverseAcc xs acc = reverseSlow xs ++ acc := by
  induction xs generalizing acc with
  | nil => rfl
  | cons x xs ih =>
      simp [reverseAcc, reverseSlow, ih, List.append_assoc]

theorem reverseFastCorrect {α : Type} (xs : List α) :
    reverseFast xs = reverseSlow xs := by
  simp [reverseFast, reverseAccInvariant]
```

The phrase `generalizing acc` keeps the induction hypothesis flexible in `acc`.
It can then be used with the new accumulator `x :: acc`.
Without that flexibility, the hypothesis speaks about only the original value.
Read the induction hypothesis in the editor whenever a recursive proof stalls.

## 4.13. Prove a functional property beyond length

Preserving length is necessary for reversal, but it is far from sufficient.
A function returning its input unchanged also preserves length.
Reversing twice should recover the original list.
To prove that property, first understand reversal over append.

```lean
theorem reverseSlowAppend {α : Type} (xs ys : List α) :
    reverseSlow (xs ++ ys) = reverseSlow ys ++ reverseSlow xs := by
  induction xs with
  | nil => simp [reverseSlow]
  | cons x xs ih =>
      simp [reverseSlow, ih, List.append_assoc]

theorem reverseSlowTwice {α : Type} (xs : List α) :
    reverseSlow (reverseSlow xs) = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
      simp [reverseSlow, reverseSlowAppend, ih]
```

The helper lemma captures a mathematical fact with independent value.
It is not scaffolding introduced only to satisfy the tactic engine.
Prefer such lemmas over long sequences of local rewrites.
They make later proofs shorter because they express the right concepts.

## 4.14. Recursive trees need hypotheses for each child

A binary tree can contain a value at every leaf.
A branch contains two smaller trees.
Recursion on a branch computes recursively on both children.
Induction therefore supplies one hypothesis for each child.

```lean
inductive BinaryTree (α : Type) where
  | leaf (value : α)
  | branch (left right : BinaryTree α)
  deriving Repr

def treeLeaves {α : Type} : BinaryTree α → List α
  | .leaf x => [x]
  | .branch left right => treeLeaves left ++ treeLeaves right

def leafCount {α : Type} : BinaryTree α → Nat
  | .leaf _ => 1
  | .branch left right => leafCount left + leafCount right
```

The list of leaves follows a left-to-right traversal.
The count ignores the leaf values and tracks only the shape.
Both definitions consume the same recursive structure.
A theorem can show that these two computations agree about size.

```lean
theorem treeLeavesCount {α : Type} (t : BinaryTree α) :
    (treeLeaves t).length = leafCount t := by
  induction t with
  | leaf x => rfl
  | branch left right ihLeft ihRight =>
      simp [treeLeaves, leafCount, ihLeft, ihRight]
```

This proof pattern appears in syntax trees, symbolic expressions, and decision trees.
For each recursive field, ask which smaller theorem the branch needs.
When the algorithm combines child results, combine the child hypotheses similarly.
The structure tells you where the induction information comes from.

## 4.15. Mapping a tree preserves its shape

Mapping applies a function to each leaf without changing branches.
This is useful when a computation changes labels but preserves connectivity.
The statement about leaf counts should therefore require no property of the function.
The proof only needs the tree constructors and both induction hypotheses.

```lean
def mapTree {α β : Type} (f : α → β) : BinaryTree α → BinaryTree β
  | .leaf x => .leaf (f x)
  | .branch left right => .branch (mapTree f left) (mapTree f right)

theorem mapTreeCount {α β : Type} (f : α → β) (t : BinaryTree α) :
    leafCount (mapTree f t) = leafCount t := by
  induction t with
  | leaf x => rfl
  | branch left right ihLeft ihRight =>
      simp [mapTree, leafCount, ihLeft, ihRight]
```

A stronger theorem could connect `treeLeaves (mapTree f t)` with list mapping.
It would use the append theorem already proved for `mapItems`.
That connection is a good example of proofs composing across data types.
The intermediate list provides a shared mathematical interface.

## 4.16. Inductive propositions describe derivations

An inductive declaration may live in `Prop` instead of `Type`.
Its constructors then describe rules for building evidence.
For example, define evenness by a base case and a two-step rule.
A proof of evenness records a derivation using those rules.

```lean
inductive EvenBySteps : Nat → Prop where
  | zero : EvenBySteps 0
  | addTwo {n : Nat} : EvenBySteps n → EvenBySteps (n + 2)

theorem sixEvenBySteps : EvenBySteps 6 := by
  exact .addTwo (.addTwo (.addTwo .zero))

theorem evenByStepsHasFactor (n : Nat) (h : EvenBySteps n) :
    ∃ k : Nat, n = 2 * k := by
  induction h with
  | zero => exact ⟨0, rfl⟩
  | @addTwo n hn ih =>
      obtain ⟨k, hk⟩ := ih
      exact ⟨k + 1, by omega⟩
```

The induction here is on the evidence `h`, not directly on the number `n`.
That choice exposes the rules that justify evenness.
An arbitrary natural-number induction would include irrelevant odd-number cases.
Choose the induction object that carries the structure your argument uses.

## 4.17. Indexed data can enforce size requirements

A list's length is a value computed after the list exists.
An indexed vector places its length in its type.
The empty constructor produces length zero.
Adding an element produces a vector whose length is one greater.

```lean
inductive SizedVector (α : Type) : Nat → Type where
  | nil : SizedVector α 0
  | cons {n : Nat} : α → SizedVector α n → SizedVector α (n + 1)

def vectorHead {α : Type} {n : Nat} : SizedVector α (n + 1) → α
  | .cons x _ => x

def sampleVector : SizedVector Nat 2 :=
  .cons 7 (.cons 9 .nil)

example : vectorHead sampleVector = 7 := rfl
```

The input type of `vectorHead` excludes the empty constructor.
No runtime “empty vector” branch is needed in this definition.
The guarantee comes from the indexed type and Lean's match checking.
Callers must provide a vector whose type proves that an element exists.

## 4.18. When dependent types help, and when they cost effort

An index can prevent invalid inputs from being represented at all.
This helps with matrix dimensions, bounded positions, and well-scoped syntax.
It can also create equality obligations when computations change the index.
Choose the representation that makes the main theorems easiest to state.

Use a plain list when unknown lengths and flexible transformations dominate.
Use a subtype when a familiar container needs a checked invariant.
Use an indexed type when the invariant controls which operations are legal.
There is no rule that every list in verified code must become a vector.

The standard library already provides useful indexed and bounded structures.
Before introducing a custom representation in a real project, inspect those APIs.
Our small vector exists to expose the underlying idea.
It is not a proposal to replace the established library type.

## 4.19. Exercises with worked proof structure

Prove that mapping the identity function leaves a list unchanged.
The empty branch is immediate.
In the nonempty branch, reduce the definition and use the tail hypothesis.
No theorem about the element type is required.

```lean
theorem exerciseMapIdentity {α : Type} (xs : List α) :
    mapItems (fun x => x) xs = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [mapItems, ih]

theorem exerciseFastLength {α : Type} (xs : List α) :
    (reverseFast xs).length = xs.length := by
  rw [reverseFastCorrect]
  exact reverseSlowLength xs
```

The second proof reuses the correctness theorem for the optimized implementation.
It does not reopen the accumulator recursion.
This is the practical value of separating specification from implementation.
A later optimization can preserve many downstream theorems through one equivalence.

Try a stronger exercise before checking the solution below.
Show that mapping the leaves of a tree agrees with mapping its flattened list.
At a branch, use the list map-over-append theorem.
Both child hypotheses supply the remaining equalities.

```lean
theorem exerciseFlattenMap {α β : Type} (f : α → β) (t : BinaryTree α) :
    treeLeaves (mapTree f t) = mapItems f (treeLeaves t) := by
  induction t with
  | leaf x => rfl
  | branch left right ihLeft ihRight =>
      simp [treeLeaves, mapTree, mapItemsAppend, ihLeft, ihRight]
```

## 4.20. A repair procedure for stuck inductions

First inspect the recursive equation you want to use.
Identify which argument becomes smaller and which arguments change alongside it.
Induct on the smaller argument.
Generalize the changing auxiliary arguments when the hypothesis must accept new values.

Next inspect the actual induction hypothesis in the editor.
Can it be applied to the recursive call appearing in the goal?
If its parameters do not match, strengthen the theorem before adding tactics.
An unsuitable invariant rarely becomes suitable through more simplification.

Finally separate algebraic facts from recursive structure.
Append associativity is an algebraic fact about lists.
The accumulator equation is a recursive invariant.
Giving each fact its own name makes the proof easier to modify.

## 4.21. Sources and scope

The examples were checked with the installed Lean 4.35.0 toolchain.
The local list implementation is in
`~/.elan/toolchains/leanprover--lean4---v4.35.0/src/lean/Init/Data/List/Basic.lean`.
The bundled length, mapping, and reversal lemmas are in the adjacent `Lemmas.lean`.

The official [Inductive Types chapter](https://lean-lang.org/theorem_proving_in_lean4/Inductive-Types/)
explains constructors, elimination, and indexed families.
The [Lean 4.35.0 language reference](https://lean-lang.org/doc/reference/4.35.0/)
provides version-pinned details of definitions and the type system.

The cost discussions count the operations of the displayed list algorithms.
They do not claim measured speedups for native code.
The correctness theorems cover every input allowed by their types.
The next chapter uses the same recursion-and-invariant discipline for finite search.
