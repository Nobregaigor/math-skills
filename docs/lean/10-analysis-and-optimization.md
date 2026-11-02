# 10. Analysis, exact bounds, and optimization

[Previous: algebra and linear algebra](09-algebra-and-linear-algebra.md)
· [Guide index](README.md)
· [Next: combinatorics, probability, and graphs](11-combinatorics-probability-and-graphs.md)

## What this chapter gives you

Analysis joins exact statements to limiting processes.
Numerical algorithms replace those processes with finite computations.
Lean can help with both, provided the statement explains how they are connected.
A decimal answer alone rarely supplies that connection.

This chapter builds two finite algorithms with precise guarantees:

1. Select a minimum-cost candidate from a nonempty finite collection.
2. Refine an integer bracket while preserving verified endpoint conditions.

It then explains how those ideas connect to real analysis in Mathlib.
The executable examples use `Nat`, `Int`, and `Std` only.
They do not construct the real numbers or prove a real intermediate value theorem.
That boundary makes the checked results useful without overstating their scope.

Read all `lean` blocks as one file, in order, after `import Std`.
The examples were checked with the installed Lean 4.35.0 toolchain.
The Mathlib navigation sections describe work in a separate compatible project.

## 1. Separate the questions before writing code

Consider the instruction “find the minimum of this function.”
It leaves several mathematical choices unresolved.
What is the domain?
Is the objective exact or approximate?
Does a minimum exist?
Must the algorithm return a minimizer, an infimum value, or an error bound?

On a nonempty finite domain, exhaustive comparison finds a minimum.
On an open real interval, a continuous function may have no minimum.
On a compact nonempty real set, continuity supplies an existence theorem.
That existence theorem still need not be an executable search procedure.

For example, `f(x) = x` on the open interval `(0, 1)` has infimum zero.
No point of the interval attains that infimum.
A specification returning “a point where the minimum occurs” would be false.
Lean forces this distinction into the theorem statement.

A good first specification names four items:

- The set of allowed inputs.
- The value computed or returned.
- The property that relates output to input.
- The assumptions under which that property holds.

For approximation, add a fifth item: the meaning and size of the error.
“Accurate” is not a mathematical predicate until a metric or order bound is given.

## 2. A finite optimization problem

Let `cost : Nat → Nat` assign an exact cost to each candidate.
The candidate values themselves are natural numbers.
They might encode parameter choices, graph vertices, or discrete configurations.
The function need not be monotone or convex.

We provide one seed candidate and a list of additional candidates.
The seed guarantees that the search domain is nonempty.
This avoids returning a fictional minimizer for an empty collection.
The seed may also occur in the list; duplicates do not affect minimality.

Mathematically, the desired output `r` satisfies

$$
r \in \{s\}\cup L
\quad\text{and}\quad
\forall x\in\{s\}\cup L,\; c(r)\le c(x).
$$

The membership clause matters.
Without it, an algorithm could return a cheap candidate outside the allowed set.
A useful optimization theorem proves feasibility and optimality together.
We state them separately below to keep their proofs small.

## 3. The minimum-selection algorithm

First solve the tail of the list.
Then compare the head candidate with the best tail candidate.
Keep whichever has smaller cost.
For a tie, keep the head candidate.

```lean
def bestFrom (cost : Nat → Nat) (seed : Nat) : List Nat → Nat
  | [] => seed
  | a :: as =>
    let tail := bestFrom cost seed as
    if cost a ≤ cost tail then a else tail
```

This is a complete executable function.
The empty case returns the seed.
The nonempty case makes one recursive call on a shorter list.
Termination follows from the list structure.

The algorithm makes one comparison per list element.
It may evaluate the objective repeatedly.
If computing `cost` is expensive, store each candidate with its cost once.
That representation change needs a theorem connecting stored costs to the
objective; otherwise stale or incorrect stored values could invalidate the result.

No convexity is needed because every listed candidate is compared.
The guarantee applies only to the listed domain plus the seed.
It does not establish a global minimum over every natural number.

## 4. The result is no worse than the seed

The first invariant says that adding candidates cannot worsen the seed's cost.
Induct over the list.
The empty case returns the seed itself.
In the nonempty case, the algorithm returns either the head or the tail result.

```lean
theorem bestFrom_le_seed (cost : Nat → Nat) (seed : Nat) (xs : List Nat) :
    cost (bestFrom cost seed xs) ≤ cost seed := by
  induction xs with
  | nil => exact Nat.le_refl _
  | cons a as ih =>
    simp only [bestFrom]
    split
    · exact Nat.le_trans ‹_› ih
    · exact ih
```

The anonymous hypothesis `‹_›` is the comparison established in the current branch.
It says that the head costs no more than the best tail result.
Combining it with the induction hypothesis gives the required inequality.
The other branch returns the tail result, so the induction hypothesis applies
without another comparison.

This proof is also a guide to implementation review.
Every possible returned value must have a path to the claimed bound.
If a new branch is added later, Lean will require a proof for that branch.

## 5. The result beats every listed candidate

A complete minimum theorem must quantify over arbitrary listed elements.
The membership proof splits into two cases:
`x` is the head, or `x` occurs in the tail.
Each algorithm branch then handles both membership cases.

```lean
theorem bestFrom_le_member (cost : Nat → Nat) (seed : Nat)
    (xs : List Nat) (x : Nat) (hx : x ∈ xs) :
    cost (bestFrom cost seed xs) ≤ cost x := by
  induction xs with
  | nil => simp at hx
  | cons a as ih =>
    simp only [List.mem_cons] at hx
    simp only [bestFrom]
    split
    · rename_i h
      rcases hx with rfl | hx
      · exact Nat.le_refl _
      · exact Nat.le_trans h (ih hx)
    · rename_i h
      rcases hx with rfl | hx
      · omega
      · exact ih hx
```

In the empty case, the membership hypothesis is impossible.
Lean's simplifier closes that branch by detecting the contradiction.
In the final comparison branch, `omega` turns failure of `a ≤ tail` into the
opposite inequality needed for the head candidate.
This uses the linear order on natural numbers.

A partial order would require a different algorithm specification.
Two values may be incomparable in a partial order.
There may be several minimal elements without a least element.
Do not generalize the type while retaining an unjustified total comparison.

## 6. The result is a permitted candidate

The feasibility theorem records that the result comes from the search domain.
It is either the seed or an element of the list.

```lean
theorem bestFrom_candidate (cost : Nat → Nat) (seed : Nat) (xs : List Nat) :
    bestFrom cost seed xs = seed ∨ bestFrom cost seed xs ∈ xs := by
  induction xs with
  | nil => exact Or.inl rfl
  | cons a as ih =>
    simp only [bestFrom]
    split
    · exact Or.inr (List.mem_cons_self)
    · rcases ih with h | h
      · exact Or.inl h
      · exact Or.inr (List.mem_cons_of_mem a h)
```

Together, the three theorems prove exact finite optimization.
The returned candidate is feasible.
Its cost is no greater than the seed's cost.
Its cost is no greater than any additional candidate's cost.
No probabilistic or approximate claim is involved.

Theorems about the chosen candidate's identity need extra assumptions.
If two candidates tie, both satisfy minimum-cost correctness.
Our algorithm chooses the earliest list candidate among tied winners, ahead of
the seed, but the theorems above do not state that tie-breaking property.
Correctness does not automatically document every implementation detail.

## 7. Try a discrete distance objective

The absolute distance from a target gives a small objective with visible ties.
Convert to integers before subtraction so that values below the target are
handled symmetrically.
Natural subtraction would truncate at zero and change the objective.

```lean
def distanceTo (target x : Nat) : Nat :=
  (Int.ofNat x - Int.ofNat target).natAbs

#guard bestFrom (distanceTo 7) 0 [2, 5, 9, 12] = 5
#guard bestFrom (distanceTo 7) 0 [] = 0
```

The candidates `5` and `9` both have distance two from `7`.
The first guard records the algorithm's concrete tie behavior.
The second guard records what happens when no extra candidates are present.
The seed remains a valid answer because it defines the nonempty search domain.

A misleading experiment would compare this finite answer with the global optimum
`7` and call the algorithm incorrect.
The value `7` was not a listed candidate.
The theorem states a finite-domain property, and the implementation meets it.

## 8. Exact brackets instead of bare decimal answers

Suppose a numerical routine reports that the square root of two is about `1.414`.
The claim leaves its error direction and magnitude unclear.
An exact bracket gives more information:

$$
1.414^2 \le 2 < 1.415^2.
$$

Because squaring is increasing on nonnegative numbers, the positive square root
lies between those endpoints.
The finite arithmetic statement and the real-number consequence are distinct
steps. We check the finite statement directly in this chapter.

Use a scale factor of `1000` to avoid rational division in the computation.
The arithmetic target becomes

$$
1414^2 \le 2{,}000{,}000 < 1415^2.
$$

All numbers in that statement are integers.
There is no rounding operation hidden in the comparisons.
A later real-analysis theorem can divide by the positive scale and interpret the
result as a bound on a real quantity.

## 9. Store an invariant in the type

Let `P : Nat → Prop` be an endpoint condition.
A bracket stores a lower endpoint satisfying `P` and an upper endpoint failing it.
It also stores the order between those endpoints.

```lean
structure NatBracket (P : Nat → Prop) where
  lo : Nat
  hi : Nat
  ordered : lo ≤ hi
  left : P lo
  right : ¬ P hi
```

A value of this type cannot omit the endpoint proofs.
The invariant travels with the data.
Every function returning `NatBracket P` must preserve the same conditions.

No monotonicity assumption appears here.
The type records endpoint facts only.
It does not say that every lower point satisfies `P`, or every upper point fails.
A monotone predicate can support those stronger conclusions, but they need an
additional hypothesis and theorem.

For the square-root example, use `P x := x * x ≤ 2000000`.
For nonnegative integers this predicate holds below a threshold.
The bracket therefore has the intended boundary-search interpretation.
The general implementation itself only needs decidable endpoint tests.

## 10. One bisection step

Take the integer midpoint

$$
m = \left\lfloor\frac{lo+hi}{2}\right\rfloor.
$$

If `P m` holds, replace the lower endpoint by `m`.
If it fails, replace the upper endpoint by `m`.
The untouched endpoint retains its old proof.
The tested endpoint receives the proof from the branch condition.

```lean
def bracketStep (P : Nat → Prop) [DecidablePred P]
    (b : NatBracket P) : NatBracket P :=
  let m := (b.lo + b.hi) / 2
  if h : P m then
    ⟨m, b.hi, by have := b.ordered; omega, h, b.right⟩
  else
    ⟨b.lo, m, by have := b.ordered; omega, b.left, h⟩
```

`[DecidablePred P]` supplies a decision procedure for each test `P m`.
The branch name `h` has type `P m` in the first branch.
It has type `¬ P m` in the second branch.
This is why the code can construct the endpoint proof fields directly.

The ordering proofs use the old ordering and integer midpoint arithmetic.
They do not assume an unchecked property of division.
`omega` proves the necessary natural-number inequalities.
Lean rejects either constructor if the midpoint falls outside its claimed bounds.

## 11. Iterate with an explicit budget

The next function applies a fixed number of refinement steps.
The budget is a natural number, so structural recursion establishes termination.
Each recursive call receives one fewer step.

```lean
def refineBracket (P : Nat → Prop) [DecidablePred P] :
    Nat → NatBracket P → NatBracket P
  | 0, b => b
  | n + 1, b => refineBracket P n (bracketStep P b)
```

The output type preserves the endpoint invariant for every budget.
A zero budget returns the initial bracket unchanged.
A large budget never permits an invalid bracket to be returned.
This is a useful separation between safety and progress.

Adjacent integer endpoints cannot be refined indefinitely.
Their floor midpoint is the lower endpoint.
In that case the algorithm can repeat the same bracket.
A fixed budget guarantees termination even when no further progress is possible.
It does not claim that every call strictly narrows the interval.

A production routine could stop when `hi = lo + 1`.
That change would improve execution behavior, while requiring an explicit
termination argument if the budget were removed.
The small budgeted version keeps that concern visible without adding machinery.

## 12. Prove that width never increases

The width is the natural difference `hi - lo`.
The stored ordering guarantees that this is the intended nonnegative distance.
A single midpoint update cannot increase that width.

```lean
theorem bracketStep_width (P : Nat → Prop) [DecidablePred P]
    (b : NatBracket P) :
    (bracketStep P b).hi - (bracketStep P b).lo ≤ b.hi - b.lo := by
  simp only [bracketStep]
  split <;> simp only
  all_goals have := b.ordered; omega
```

Induction then extends the bound to any budget:

```lean
theorem refineBracket_width (P : Nat → Prop) [DecidablePred P]
    (n : Nat) (b : NatBracket P) :
    (refineBracket P n b).hi - (refineBracket P n b).lo ≤ b.hi - b.lo := by
  induction n generalizing b with
  | zero => exact Nat.le_refl _
  | succ n ih =>
    exact Nat.le_trans (ih (bracketStep P b)) (bracketStep_width P b)
```

This is a general checked progress bound, but a deliberately modest one.
It proves nonincrease, not a logarithmic complexity theorem.
The mathematical halving intuition can motivate a stronger theorem later.
Do not describe a stronger rate as formally established by this proof.

## 13. A checked scaled square-root bracket

The initial bracket goes from zero to two thousand.
The lower endpoint satisfies the square bound.
The upper endpoint does not.
All three constructor obligations are concrete arithmetic propositions.

```lean
def sqrtTwoScaled : NatBracket (fun x => x * x ≤ 2000000) :=
  ⟨0, 2000, by decide, by decide, by decide⟩

#guard (refineBracket (fun x => x * x ≤ 2000000) 12 sqrtTwoScaled).lo = 1414
#guard (refineBracket (fun x => x * x ≤ 2000000) 12 sqrtTwoScaled).hi = 1415

theorem exact_scaled_bounds :
    1414 * 1414 ≤ 2000000 ∧ 2000000 < 1415 * 1415 := by decide
```

The guards show what this particular run returns.
The theorem states the final exact arithmetic certificate directly.
It can be reused without rerunning the full refinement algorithm.
This is often the best architecture for a numerical proof: search for a useful
certificate, then prove a small exact statement about the certificate.

## 14. Moving from finite arithmetic to real analysis

For limits, continuity, derivatives, and integrals, use Mathlib's real-analysis
interfaces rather than encoding real quantities as unstructured decimals.
Choose the mathematical object before choosing a tactic.
A sequence limit, a function limit, and convergence in a topological space have
related but different interfaces.

The [Mathematics in Lean text](https://leanprover-community.github.io/mathematics_in_lean/)
provides guided examples across these interfaces.
Use it with the toolchain and Mathlib revision of the project being developed.
The current online documentation may target a different Lean release from the
local 4.35.0 installation used for this chapter's executable blocks.

A useful roadmap for a real optimization theorem is:

1. Define the feasible set as a set of points in the intended space.
2. Prove that the feasible set is nonempty.
3. Establish compactness using the space's topology.
4. Prove continuity of the objective on that set.
5. Apply an extreme-value theorem to obtain an attained minimum.
6. Add an algorithm and an approximation theorem if computation is required.

Mathlib's [compact ordered-space file](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Order/Compact.html)
contains `IsCompact.exists_isMinOn` and related results.
Inspect the exact theorem in the pinned project before applying it.
The compactness and continuity assumptions carry the mathematical content.
They are not setup details that a proof assistant can invent automatically.

## 15. Root existence, root isolation, and approximation

A sign change at the endpoints of a real interval suggests an intermediate-value
argument only when the function is continuous on the required interval.
A discontinuous function can change sign without taking the value zero.
Monotonicity can help isolate a unique root, but it does not replace continuity
for an existence claim of that form.

An interval algorithm may establish any of several properties:

- A root exists somewhere inside the interval.
- At most one root lies inside the interval.
- A particular root lies inside the interval.
- Every point in the interval is within a chosen distance of that root.
- A computed approximation has a verified residual bound.

These are different specifications.
A sign bracket alone usually addresses neither uniqueness nor solution error.
Write the exact property first, then identify the theorem that connects it to
numerical computation.

For rational intervals, retain exact endpoints and explicit rounding directions.
For floating point, introduce a model of each arithmetic operation's error.
A proof about ideal real arithmetic does not automatically verify an executable
that rounds after every operation.
The representation theorem must bridge those two semantics.

## 16. Worked exercises

**Exercise 1.** Why does the finite optimizer need a seed?

It guarantees at least one allowed candidate.
Without a seed, an empty list needs an option-valued result or a nonempty proof.
Returning a default natural number would silently enlarge the feasible set.

**Exercise 2.** Does the optimizer require a differentiable objective?

No. It only compares exact costs on a finite list.
Differentiability becomes relevant to other optimization methods and guarantees.
Its absence does not obstruct exhaustive finite search.

**Exercise 3.** Does `NatBracket P` imply that `P` is monotone?

No. It stores two endpoint facts and an ordering proof.
A highly irregular predicate can still have such a bracket.
Threshold interpretations require additional structure on the predicate.

**Exercise 4.** Is a twelve-step budget always sufficient for unit width?

No theorem in this chapter states that claim for arbitrary starting endpoints.
The displayed guards establish unit width for the concrete square-root example.
A general rate theorem would need an initial-width bound and a precise shrinking
argument that accounts for integer division and adjacent endpoints.

**Exercise 5.** Does the scaled arithmetic theorem construct a real square root?

No. It proves inequalities between natural numbers.
A Mathlib theorem about the nonnegative real square root can interpret those
inequalities after coercions and division by the positive scale.
That final connection must be proved in the real-number setting.

## 17. Evidence and next steps

All executable blocks use the installed Lean 4.35.0 toolchain and `Std`.
Relevant local sources include `Init/Data/Nat/MinMax.lean`,
`Init/Data/Nat/Div/Basic.lean`, `Init/Data/Int/Basic.lean`, and
`Init/Data/List/Lemmas.lean`, under
`~/.elan/toolchains/leanprover--lean4---v4.35.0/src/lean`.

The finite optimizer proves feasibility and exact minimality on its stated domain.
The bracket algorithm preserves endpoint proofs and never increases width.
The real-analysis discussion provides a roadmap, with explicit mathematical
obligations, for a separate Mathlib development.

[Continue to combinatorics, probability, and graphs](11-combinatorics-probability-and-graphs.md).
