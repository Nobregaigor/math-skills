# 03. Logic and proofs: turn a claim into a checked object

[Previous: types, elaboration, and the kernel](02-types-elaboration-and-kernel.md) ·
[Next: induction and data](04-induction-and-data.md)

[Guide index](README.md)

Lean version for the executable examples: **4.35.0**.
Every `lean` block below is a complete command.
Run the blocks in order, with `import Std` at the top of the file.
The examples use Lean's bundled library, without Mathlib.

## 3.1. What a proof does

A mathematical claim and a proof of that claim have different roles.
The claim says what must hold.
The proof supplies evidence that Lean can check.
Keeping these roles separate makes errors easier to locate.

The central relationship is often written as a typing judgment:

$$
h : P.
$$

Read this as “h is checked evidence for the proposition P.”
It is a statement about a proof expression, not a numerical assignment.

Suppose `P` and `Q` are propositions.
The claim “if P holds, then Q holds” has the type `P → Q`.
A proof of this claim is a function.
Give that function evidence of `P`; it returns evidence of `Q`.

This is useful when a proof feels like a sequence of instructions.
First identify which assumptions the instructions consume.
Then identify the conclusion they must produce.
The statement becomes the interface for the proof.

```lean
theorem useImplication (P Q : Prop) (hPQ : P → Q) (hP : P) : Q :=
  hPQ hP

theorem implicationIdentity (P : Prop) : P → P :=
  fun hP => hP
```

The second theorem does not decide whether `P` is true.
It proves that any evidence of `P` can be reused as evidence of `P`.
This distinction matters for statements with arbitrary parameters.
Lean checks one proof that works for every allowed parameter.

## 3.2. Read the local context

In tactic mode, the editor shows assumptions above a horizontal line.
The expression below that line is the current goal.
Read the context before choosing a tactic.
A surprising number of stuck proofs already contain the needed fact.

The following proof has `hPQ : P → Q` and `hP : P` available.
The goal is `Q`.
Applying `hPQ` to `hP` produces precisely the required type.
The tactic `exact` tells Lean to check that expression.

```lean
theorem implicationTactic (P Q : Prop) (hPQ : P → Q) (hP : P) : Q := by
  exact hPQ hP

theorem implicationChain (P Q R : Prop)
    (hPQ : P → Q) (hQR : Q → R) : P → R := by
  intro hP
  have hQ : Q := hPQ hP
  exact hQR hQ
```

`intro` moves an input of a function into the local context.
`have` names an intermediate result.
Neither tactic changes the mathematical meaning of the statement.
They organize the proof into parts a reader can inspect.

## 3.3. A conjunction is a pair of proofs

To prove `P ∧ Q`, provide both a proof of `P` and a proof of `Q`.
The notation `⟨hP, hQ⟩` builds this pair.
If `h : P ∧ Q`, then `h.1` gives its first component.
The expression `h.2` gives its second component.

The proposition does not demand that the proofs be found independently.
One side may use assumptions that also help establish the other side.
What matters is that both required components exist.

```lean
theorem swapAnd (P Q : Prop) : P ∧ Q → Q ∧ P := by
  intro h
  exact ⟨h.2, h.1⟩

theorem combineImplications (P Q R : Prop)
    (hPQ : P → Q) (hPR : P → R) : P → Q ∧ R := by
  intro hP
  constructor
  · exact hPQ hP
  · exact hPR hP
```

`constructor` asks Lean to use the constructor of the goal type.
Here it creates two goals, because `And` needs two pieces of evidence.
The bullets keep the two branches separate.
Use them whenever one tactic opens several goals.

## 3.4. A disjunction has two ways to succeed

To prove `P ∨ Q`, one side is enough.
`Or.inl hP` records that the left side holds.
`Or.inr hQ` records that the right side holds.
The proof retains which side supplied the evidence.

To use an unknown disjunction, handle both possibilities.
In the first branch, assume `P`.
In the second branch, assume `Q`.
Both branches must establish the same final goal.

```lean
theorem leftAlternative (P Q : Prop) (hP : P) : P ∨ Q :=
  Or.inl hP

theorem resolveAlternative (P Q R : Prop)
    (h : P ∨ Q) (hPR : P → R) (hQR : Q → R) : R := by
  cases h with
  | inl hP => exact hPR hP
  | inr hQ => exact hQR hQ
```

This pattern appears in algorithms returning one of several result types.
A result may be a valid answer or an explanation of failure.
Later, the same case analysis will handle `Option`, `Sum`, and custom types.
Logical case analysis and program case analysis share the same structure.

## 3.5. Falsehood and negation

The type `False` has no constructors.
There is no ordinary way to build a value of that type.
If assumptions nevertheless give a proof of `False`, they contradict one another.
From a contradiction, Lean can close any proposition.

Negation is defined through this idea.
The statement `¬ P` means `P → False`.
To prove a negation, assume the denied claim and derive a contradiction.

```lean
theorem denyAnd (P Q : Prop) (hNotP : ¬ P) : ¬ (P ∧ Q) := by
  intro h
  exact hNotP h.1

theorem contradictionCloses (P Q : Prop) (hP : P) (hNotP : ¬ P) : Q := by
  exact False.elim (hNotP hP)

theorem noBothDirections (P : Prop) : ¬ (P ∧ ¬ P) := by
  intro h
  exact h.2 h.1
```

An assumption of `False` is different from a failed search.
An algorithm returning no answer has not automatically proved impossibility.
It needs a theorem connecting its failure result to the mathematical claim.
We will return to this distinction in the search examples.

## 3.6. An equivalence needs two directions

The proposition `P ↔ Q` says that `P` implies `Q` and `Q` implies `P`.
A proof therefore supplies two functions.
The fields `.mp` and `.mpr` select the forward and reverse implications.
Choose names for intermediate equivalences when direction becomes confusing.

```lean
theorem andReorder (P Q : Prop) : P ∧ Q ↔ Q ∧ P := by
  constructor
  · intro h
    exact ⟨h.2, h.1⟩
  · intro h
    exact ⟨h.2, h.1⟩

theorem transportAcrossIff (P Q : Prop) (h : P ↔ Q) (hP : P) : Q := by
  exact h.mp hP
```

An equivalence can often become a rewrite rule.
However, a proof is easier to understand when its direction remains visible.
Use `.mp` while learning or when several equivalences occur together.
Use rewriting when the replacement clarifies a larger expression.

## 3.7. Universal claims are functions with named inputs

The statement `∀ x : α, P x` asserts `P x` for every value of `α`.
To prove it, introduce an arbitrary `x`.
Do not assume any property of `x` that the theorem did not provide.
The final proof must work uniformly for the whole type.

For example, membership of a conjunction can be separated point by point.
The parameter `α` can be any type.
The predicates `P` and `Q` assign a proposition to each element.

```lean
theorem separateForall {α : Type} (P Q : α → Prop)
    (h : ∀ x, P x ∧ Q x) : (∀ x, P x) ∧ (∀ x, Q x) := by
  constructor
  · intro x
    exact (h x).1
  · intro x
    exact (h x).2

theorem specializeTwice {α : Type} (P : α → Prop)
    (h : ∀ x, P x) (a b : α) : P a ∧ P b := by
  exact ⟨h a, h b⟩
```

The arbitrary parameter is a source of strength, not missing information.
It prevents the proof from depending on an accidental numerical example.
Use `#check` on a theorem to see all inputs its use requires.
Implicit inputs in braces may be inferred from the surrounding expression.

## 3.8. Existential claims need witnesses

The statement `∃ x : α, P x` requires an element and evidence about it.
To prove it, choose a witness and prove the associated property.
To use it in another proof, unpack both pieces.
The witness remains local to the branch where it was unpacked.

```lean
theorem existsSelf (n : Nat) : ∃ m : Nat, m = n := by
  exact ⟨n, rfl⟩

theorem mapExistence {α β : Type} (P : α → Prop) (Q : β → Prop)
    (f : α → β) (hMap : ∀ x, P x → Q (f x))
    (h : ∃ x, P x) : ∃ y, Q y := by
  obtain ⟨x, hx⟩ := h
  exact ⟨f x, hMap x hx⟩
```

The order of quantifiers changes the claim.
“For each input there exists an output” allows different outputs per input.
“There exists an output for every input” demands one common output.
Writing binders explicitly helps catch this mathematical error early.

## 3.9. Equality allows replacement

An equality `a = b` permits replacing one side with the other.
The tactic `rw` makes a chosen replacement in the goal or an assumption.
It uses the orientation written in the supplied theorem.
Write `← h` to use the equality in reverse.

The tactic `rfl` proves equality when both sides reduce to the same expression.
It can unfold ordinary definitions and evaluate simple expressions.
It does not prove every true arithmetic identity by itself.

```lean
def twice (n : Nat) : Nat := n + n

theorem twiceAtThree : twice 3 = 6 := by
  rfl

theorem replaceInput (a b : Nat) (h : a = b) : twice a = twice b := by
  rw [h]

theorem equalityChain (a b c : Nat) (hab : a = b) (hbc : b = c) : a = c := by
  calc
    a = b := hab
    _ = c := hbc
```

`calc` shows a chain of justified steps.
It is especially useful when a long expression changes one part at a time.
Each line has its own proof obligation.
A failed line therefore points to a small mathematical gap.

## 3.10. Equality and equivalence are different tools

Equality compares values of one type.
Equivalence compares the truth of two propositions.
Both support mathematical replacement, but their inputs differ.
When Lean rejects a rewrite, inspect the statement you supplied.

Function equality also needs care.
To show that two functions are equal, prove equal outputs for each input.
The principle `funext` packages this pointwise argument.
Its use is visible in the theorem's proof term and assumptions.

```lean
theorem functionsEqual {α β : Type} (f g : α → β)
    (h : ∀ x, f x = g x) : f = g := by
  funext x
  exact h x

theorem samePredicate (P : Nat → Prop) : (fun n => P n ∧ True) = P := by
  funext n
  apply propext
  constructor
  · intro h
    exact h.1
  · intro h
    exact ⟨h, trivial⟩
```

`propext` turns a logical equivalence into equality of propositions.
You do not need it for ordinary implication proofs.
It becomes useful when predicates themselves must be compared as values.
Chapter 5 uses that viewpoint for sets.

## 3.11. Constructive proofs preserve usable structure

The examples so far build the required evidence directly.
An implication is a function, and a conjunction contains both components.
A disjunction records a chosen side.
This structure often suggests a corresponding algorithm.

For example, a proof that a list contains a satisfactory element can guide search.
However, a proof in `Prop` is not generally a runtime container.
Lean restricts elimination from many propositions into computational data.
An existential proof cannot simply be unpacked to produce a program's output.

Use a data type when callers need to compute with the witness.
A subtype `{x : α // P x}` contains a value together with a proof of its property.
Its `.val` field is usable data.
Its `.property` field gives the checked guarantee.

```lean
def zeroWithBound : {n : Nat // n < 3} :=
  ⟨0, by decide⟩

example : zeroWithBound.val = 0 := rfl

example : zeroWithBound.val < 3 :=
  zeroWithBound.property
```

Choose `Exists` for a mathematical existence theorem.
Choose a subtype or dependent pair when an algorithm must return the witness.
This choice prevents confusion between proving existence and providing an API.
Both forms can describe the same mathematical situation.

## 3.12. Decidability is a bridge to computation

A proposition is decidable when a procedure can return one of two outcomes.
One outcome contains evidence that it holds.
The other contains evidence that it does not hold.
Lean represents this through `Decidable P`.

Many concrete propositions already have decidability instances.
Examples include natural-number comparisons and equality of finite values.
The tactic `decide` uses such an instance to prove a closed goal.
It does not decide arbitrary mathematical statements.

```lean
example : 7 < 12 := by decide

example : ¬ (12 < 7) := by decide

def isSmall (n : Nat) : Bool :=
  decide (n < 10)

example : isSmall 4 = true := rfl

example : isSmall 14 = false := rfl
```

`Bool` is a data type with two constructors.
`Prop` is where mathematical assertions live.
The function `decide` connects a decidable proposition to a Boolean result.
For a reusable correctness theorem, prove how the Boolean represents the claim.

## 3.13. Classical reasoning changes available principles

Some proofs split on a proposition without giving a computational decision method.
Classical logic permits this through excluded middle.
Use `classical` in the smallest proof scope that needs it.
This makes the choice easy to see during review.

```lean
theorem excludedMiddleHere (P : Prop) : P ∨ ¬ P := by
  classical
  exact Classical.em P

theorem doubleNegationHere (P : Prop) (h : ¬ ¬ P) : P := by
  classical
  exact Classical.byContradiction h
```

A classical theorem is still checked by Lean's kernel.
Its assumptions differ from a proof using only direct constructions.
The command `#print axioms theoremName` exposes those dependencies.
Classical choice also does not become an executable search algorithm.

Do not infer computability from the shape of an existence theorem.
If an application needs an actual method, write a computable definition.
Then prove that definition meets the mathematical specification.
The following algorithm demonstrates this separation.

## 3.14. Algorithm: certified search in a list

Suppose a predicate `P` can be decided for each candidate.
We want to inspect candidates from left to right.
On success, return a candidate and a proof of `P` for that candidate.
On failure, return `none`.

The result type already guarantees soundness of successful answers.
It does not yet guarantee membership in the original list.
That limitation is deliberate and visible in the type.
Chapter 5 adds list membership to a search certificate.

```text
certifiedSearch(P, candidates):
  if candidates is empty:
    return none
  split candidates into head and tail
  decide P(head)
  if P(head) holds:
    return head with its proof
  otherwise:
    search tail
```

```lean
def certifiedSearch {α : Type} (P : α → Prop) [DecidablePred P] :
    List α → Option {x : α // P x}
  | [] => none
  | x :: xs =>
      if hx : P x then some ⟨x, hx⟩
      else certifiedSearch P xs

def searchSmall : Option {n : Nat // n < 5} :=
  certifiedSearch (fun n : Nat => n < 5) [9, 7, 3, 1]

example : searchSmall.map Subtype.val = some 3 := by
  rfl

example : (certifiedSearch (fun n : Nat => n < 5) [9, 7]).isNone = true := by
  rfl
```

The input list shrinks at each recursive call.
Lean therefore accepts structural termination.
If the list has length `n`, there are at most `n` predicate decisions.
The total cost also depends on the cost of each decision.

## 3.15. Read guarantees from the output type

Suppose `certifiedSearch` returns `some answer`.
The field `answer.property` proves `P answer.val`.
There is no additional theorem to trust for that particular guarantee.
The function must construct the proof before it can construct its output.

```lean
theorem certifiedAnswerValid {α : Type} (P : α → Prop)
    (answer : {x : α // P x}) : P answer.val := by
  exact answer.property

def searchEvenCandidate : Option {n : Nat // n % 2 = 0} :=
  certifiedSearch (fun n : Nat => n % 2 = 0) [3, 5, 8, 10]

example : searchEvenCandidate.map Subtype.val = some 8 := by
  rfl
```

This is a useful API design pattern for exact computations.
Return a proposed answer together with the invariant consumers need.
The caller can use the answer without repeating the validation argument.
The proof field is not a replacement for measuring runtime performance.

## 3.16. A failure result needs a separate theorem

Our result type does not explain why `none` was returned.
To use failure mathematically, prove that no listed candidate satisfies `P`.
The proof follows the same recursive structure as the algorithm.
Each failed head test supplies the missing negative evidence.

```lean
theorem certifiedSearchNone {α : Type} (P : α → Prop) [DecidablePred P]
    (xs : List α) :
    certifiedSearch P xs = none → ∀ x, x ∈ xs → ¬ P x := by
  induction xs with
  | nil =>
      intro _ x hx
      simp at hx
  | cons a xs ih =>
      intro h x hx
      by_cases ha : P a
      · simp [certifiedSearch, ha] at h
      · have htail : certifiedSearch P xs = none := by
          simpa [certifiedSearch, ha] using h
        simp only [List.mem_cons] at hx
        cases hx with
        | inl hxa => simpa [hxa] using ha
        | inr hxs => exact ih htail x hxs
```

The theorem's boundary is the supplied list.
It does not say that `P` has no witness anywhere in the whole type.
To obtain that stronger conclusion, prove that the list covers the domain.
This is a common place where informal algorithm arguments overclaim.

## 3.17. Proof development as a small algorithm

Use the shape of the goal to choose the next step.
This works more reliably than trying tactics at random.
The aim is to expose the evidence the goal asks for.
Then use the assumptions that produce that evidence.

```text
If the goal is P → Q, introduce an assumption of P.
If the goal is ∀ x, P x, introduce an arbitrary x.
If the goal is P ∧ Q, build both components.
If the goal is ∃ x, P x, choose a witness and prove its property.
If an assumption is P ∨ Q, analyze both cases.
If an assumption is ∃ x, P x, unpack its witness inside the proof.
If the goal is an equality, seek a calculation or a useful rewrite.
```

This procedure is guidance, not a complete theorem prover.
Choosing an existential witness may require substantial mathematics.
Choosing an induction invariant may require redesigning the argument.
Lean reveals these choices instead of silently filling them in.

## 3.18. Exercises with checked solutions

First prove that a conjunction implies either of its components as a disjunction.
The proof only needs one component.
It does not need to decide which propositions are true.
The existing conjunction already supplies the necessary evidence.

```lean
theorem exerciseAndToOr (P Q : Prop) : P ∧ Q → P ∨ Q := by
  intro h
  exact Or.inl h.1

theorem exerciseForallMap {α : Type} (P Q : α → Prop)
    (h : ∀ x, P x → Q x) (allP : ∀ x, P x) : ∀ x, Q x := by
  intro x
  exact h x (allP x)
```

Next prove that an impossible predicate has no existential witness.
Unpack the witness and apply the supplied negative result at that witness.
The contradiction is local and does not need classical logic.
Notice how each quantifier determines one proof step.

```lean
theorem exerciseNoWitness {α : Type} (P : α → Prop)
    (h : ∀ x, ¬ P x) : ¬ (∃ x, P x) := by
  intro hex
  obtain ⟨x, hx⟩ := hex
  exact h x hx
```

## 3.19. Common failures and their repair

If `exact h` fails, compare the type of `h` with the goal.
A proof of `P ∧ Q` is not itself a proof of `P`; use its first field.
A proof of `P → Q` still needs an input of type `P`.
A proof of `P ↔ Q` needs a direction before use as an implication.

If `rw` fails, inspect whether the target contains the expected expression.
Implicit coercions and different numeric types can obscure a match.
Add type annotations before adding more automation.
An equality over `Nat` cannot directly rewrite a term over `Int`.

If a case split feels circular, inspect what was assumed in each branch.
Introducing `P` while proving `P → Q` is valid.
Introducing `P` while proving an arbitrary `P` is not the same operation.
The editor's local context makes this difference explicit.

## 3.20. Sources and a useful stopping point

The executable examples were checked against the installed Lean 4.35.0.
The local definitions of `And`, `Or`, `Exists`, and basic logical lemmas are in
`~/.elan/toolchains/leanprover--lean4---v4.35.0/src/lean/Init/Core.lean`.
The comment above `Exists` explains its elimination restriction.

Read the official [Propositions and Proofs chapter](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/)
for the relationship between proposition types and proof terms.
Read [Quantifiers and Equality](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/)
for binders, witnesses, and replacement in more detail.

Before continuing, explain the output contract of `certifiedSearch` aloud.
State separately what success proves, what failure proves, and what remains unproved.
That habit scales from this tiny search to large verified algorithms.
The next chapter supplies the induction tools used in the failure theorem.
