# 06. Recursion, termination, and loop invariants

[Previous: Sets, relations, and finite search](05-sets-relations-and-finite-search.md)
 · [Guide index](README.md)
 · [Next: Verified list algorithms](07-verified-list-algorithms.md)

## What this chapter gives you

Many mathematical definitions describe a result in terms of smaller results.
A factorial uses a smaller factorial.
A tree calculation uses calculations on its branches.
A search replaces its current state with a new state until it finds an answer.
Lean asks what makes each such process safe to define.

This question has two separate parts.
Termination says that the definition eventually returns.
Correctness says that the returned value has the property you wanted.
A terminating function that always returns zero can still be incorrect.
A useful algorithm needs both arguments.

We will build a factorial calculation, turn it into an accumulator program,
and prove that both versions return the same answer.
We will also inspect a halving recursion and a fuel-limited power calculation.
These examples show three different ways to explain recursive progress.
They also show why a loop invariant usually needs a stronger theorem
than the final statement used by a caller.

All Lean blocks in this chapter form one file, in their printed order.
Put `import Std` before the first block when trying them yourself.
The examples use the installed Lean 4.35.0 toolchain.
They do not require Mathlib.

## 1. Start with the mathematical recurrence

For a natural number, factorial is defined by

\[
0! = 1,
\qquad
(n+1)! = (n+1)n!.
\]

This recurrence specifies both the base case and the step case.
The step case needs the result for `n`, not the result for `n + 1`.
That difference supplies the termination argument.
Each recursive call consumes one successor constructor from the input.

```lean
def factorial : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * factorial n

example : factorial 5 = 120 := by decide
```

The patterns are alternatives, not tests run by a proof tactic.
For zero, the function returns one.
For a successor, the pattern exposes its predecessor as `n`.
The recursive call receives that predecessor.

The equality about five is a particular test proved by computation.
It checks a useful sample, but it does not describe every input.
An equality between two implementations will require a general theorem.
Keep these two forms of evidence distinct throughout algorithm work.

Natural numbers in Lean have arbitrary mathematical size.
This example does not silently wrap at a fixed machine word boundary.
Large answers still cost memory and time.
Absence of arithmetic overflow does not make multiplication free.

## 2. Structural recursion follows the shape of the data

Structural recursion recurses on a smaller part already present in an input.
For natural numbers, the smaller part is a predecessor.
For lists, it is the tail.
For trees, it is a child subtree.
The data constructor supplies the smaller pieces.

This approach is often the easiest starting point for a proof.
The cases in an induction proof match the cases in the function.
The induction hypothesis describes exactly the recursive result.
As a result, the proof usually follows the program closely.

Suppose a function takes several arguments.
Some may grow while the structurally decreasing argument shrinks.
An accumulator is a common example.
The termination argument concerns the selected recursive structure,
not every argument independently.

This matters when reading code that looks like a loop.
A growing partial answer does not imply that recursion is unsafe.
Ask which input is consumed, and which value stores the work done so far.
Those two roles are different.

## 3. Replace pending work with an accumulator

The first factorial definition leaves a multiplication pending at each call.
At the outermost step, it must wait for the smaller factorial to return.
An accumulator version carries the product it has already collected.
At the base case, that accumulator is the complete answer.

```lean
def factorialAcc : Nat → Nat → Nat
  | 0, acc => acc
  | n + 1, acc => factorialAcc n (acc * (n + 1))
```

The first argument still shrinks structurally.
The second argument can become much larger.
The recursive call is the complete result of the successor branch.
There is no multiplication waiting after that call returns.

For input four and initial accumulator one, the states are

```text
(4, 1)
(3, 4)
(2, 12)
(1, 24)
(0, 24)
```

The first component counts the remaining factors.
The second component contains the factors already multiplied.
Neither component alone describes the intended result at every state.
Their relationship supplies the loop invariant.

## 4. Find the invariant before writing the proof

A tempting theorem is

\[
\operatorname{factorialAcc}(n,1)=n!.
\]

That theorem is what a caller needs.
It is weaker than what the recursive step needs.
The call at the next step starts with `1 * (n + 1)`, not one.
A proof that only knows the special accumulator value cannot be reused there.

The right invariant allows an arbitrary accumulator:

\[
\operatorname{factorialAcc}(n,a)=a\cdot n!.
\]

The invariant explains what every intermediate state means.
It also states exactly how the accumulator affects the result.
The recursive branch changes both arguments in a way that preserves this meaning.

```lean
theorem factorialAcc_spec (n acc : Nat) :
    factorialAcc n acc = acc * factorial n := by
  induction n generalizing acc with
  | zero => simp [factorialAcc, factorial]
  | succ n ih =>
    simp [factorialAcc, factorial, ih, Nat.mul_assoc]
```

The phrase `generalizing acc` is the key proof decision.
It lets the induction hypothesis accept every accumulator value.
In the successor case, we apply it to `acc * (n + 1)`.
Without generalization, the hypothesis would describe the wrong call.

After using the induction hypothesis, the remaining arithmetic is

\[
(a(n+1))n! = a((n+1)n!).
\]

Associativity of multiplication proves that equality.
No numerical estimation or search is involved.
The proof states a symbolic law that holds for every natural number.

## 5. Hide the accumulator behind a public function

An internal helper may expose state that callers should not manage.
The public factorial function fixes the initial accumulator to one.
This keeps the user-facing interface aligned with the mathematical function.
The internal theorem remains strong enough to justify the implementation.

```lean
def factorialFast (n : Nat) : Nat := factorialAcc n 1

theorem factorialFast_eq (n : Nat) :
    factorialFast n = factorial n := by
  simp [factorialFast, factorialAcc_spec]
```

The name `factorialFast` describes the intended implementation style.
The theorem proves equality of results.
It does not prove a speedup on a processor.
Actual performance depends on the compiler, runtime, arithmetic sizes,
and the sizes of the inputs being measured.

This separation is useful when changing a program later.
Callers can reason about `factorial` through `factorialFast_eq`.
Implementation details remain in `factorialAcc_spec`.
Changing the helper requires preserving its theorem or replacing its proof.

A small theorem boundary is often enough.
There is no need to build a general loop framework for one accumulator.
Use a direct helper and a direct invariant until several real callers
demonstrate a need for a shared abstraction.

## 6. The same proof pattern works for lists

An accumulator does not need to hold a product.
It can hold a count, a sum, a partially built list, or a search frontier.
The invariant states how that stored state combines with the remaining input.
The shape of the combination determines the useful theorem.

For list length, the remaining input contributes its number of elements.
The accumulator contributes the number already counted.
The invariant therefore uses addition.

```lean
def lengthAcc {α : Type} : List α → Nat → Nat
  | [], acc => acc
  | _ :: xs, acc => lengthAcc xs (acc + 1)

theorem lengthAcc_spec {α : Type} (xs : List α) (acc : Nat) :
    lengthAcc xs acc = acc + xs.length := by
  induction xs generalizing acc with
  | nil => simp [lengthAcc]
  | cons x xs ih =>
    simp [lengthAcc, ih, Nat.add_comm, Nat.add_left_comm]
```

The input list becomes its tail at each recursive call.
The accumulator increases by one.
The element value is irrelevant to length, so the function ignores it.
Its type remains generic over the element type.

Notice that the proof again generalizes the accumulator.
This is the same issue as factorial, expressed with addition.
The proof does not need a special induction principle for loops.
Ordinary list induction is enough because the helper consumes the list.

When an induction hypothesis seems unusable, inspect its parameters.
It may have been fixed to the initial state too early.
Try stating the invariant over all states that recursion actually reaches.
Do that before adding stronger tactics or more rewriting.

## 7. A smaller number need not be a constructor field

Now consider repeatedly halving a positive natural number.
The next value `n / 2` is smaller than `n`.
It is not the predecessor directly exposed by matching `n + 1`.
Structural recursion does not express the reason this call terminates.

We can supply a numerical measure instead.
The measure is a natural number that strictly decreases at every call.
There is no infinite descending chain of natural numbers.
This gives a well-founded recursion argument.

```lean
def halveSteps (n : Nat) : Nat :=
  if h : n = 0 then 0 else 1 + halveSteps (n / 2)
termination_by n
decreasing_by omega

example : halveSteps 16 = 5 := by simp [halveSteps]

theorem halveSteps_zero : halveSteps 0 = 0 := by
  simp [halveSteps]
```

The measure is `n` itself.
Inside the recursive branch, the condition tells Lean that `n` is not zero.
The arithmetic solver proves that dividing this positive value by two
produces a strictly smaller natural number.

For sixteen, the positive values visited are sixteen, eight, four, two, and one.
The final call at zero contributes no step.
That explains the answer five.
It also explains why an input that is a power of two has one more positive
state than its exponent.

## 8. Use equations when reasoning about well-founded definitions

Do not assume that all recursive definitions reduce in exactly the same way.
A structurally recursive definition is built from an inductive recursor.
A well-founded definition has additional logical machinery behind it.
Its useful unfolding equations may need explicit rewriting or simplification.

In the preceding example, `simp [halveSteps]` uses the function's equations.
That makes the successive calls visible to the simplifier.
A bare `decide` may get stuck on this custom well-founded definition,
even when the concrete mathematical answer is obvious.

This is a proof-engineering issue, not evidence that the function diverges.
The termination obligation was checked when the definition was accepted.
The remaining task is to expose the right equation to the proof procedure.
Read the error as a request for a bridge between representations.

The same distinction occurs in Euclid's algorithm in chapter eight.
There we prove that a custom recursive program equals `Nat.gcd`.
The equivalence theorem gives callers a stable mathematical interface.
They no longer need to unfold the custom program repeatedly.

## 9. Fuel changes the function's contract

Sometimes a program should stop after a caller-selected number of steps.
Examples include bounded search and a service that limits work per request.
An explicit fuel argument is appropriate in those cases.
The result must explain what happens when fuel runs out.

Using a default numerical answer would blur failure with success.
An `Option` result makes that distinction explicit.
Here `none` means that the permitted recursion depth was insufficient.
It does not mean that the power is mathematically undefined.

```lean
def powerFuel (base : Nat) : Nat → Nat → Option Nat
  | 0, 0 => some 1
  | 0, _ + 1 => none
  | _ + 1, 0 => some 1
  | fuel + 1, n + 1 => (powerFuel base fuel n).map (base * ·)
```

The arguments after `base` are fuel and exponent, in that order.
Every positive-exponent call consumes one unit of fuel.
Exponent zero succeeds even with zero fuel.
That convention treats returning the base result as requiring no recursive step.

The call is structurally recursive on fuel.
The exponent also decreases, but fuel is the explicit work allowance.
The definition can stop with `none` before reaching exponent zero.
A theorem must say when that cannot happen.

## 10. Prove that enough fuel gives the mathematical answer

For this algorithm, an exponent of `n` needs at most `n` recursive steps.
The appropriate precondition is therefore `n ≤ fuel`.
Under that precondition, the result is `some (base ^ n)`.
The theorem states both success and correctness of the returned value.

```lean
theorem powerFuel_enough (base fuel n : Nat) (h : n ≤ fuel) :
    powerFuel base fuel n = some (base ^ n) := by
  induction n generalizing fuel with
  | zero => cases fuel <;> simp [powerFuel]
  | succ n ih =>
    cases fuel with
    | zero => omega
    | succ fuel =>
      have hn : n ≤ fuel := by omega
      simp [powerFuel, ih fuel hn, Nat.pow_succ, Nat.mul_comm]

example : powerFuel 3 4 4 = some 81 := by decide
example : powerFuel 3 2 4 = none := by decide
```

The proof generalizes fuel because recursion changes it.
In the positive-exponent case, zero fuel contradicts the precondition.
With positive fuel, arithmetic transfers the bound to both predecessors.
The induction hypothesis then supplies the recursive answer.

The final multiplication is compared with the defining power recurrence.
The two expressions write the factors in different orders.
Commutativity resolves that difference for natural-number multiplication.
For a noncommutative operation, factor order would need deliberate handling.

Fuel is useful when a bound belongs in the interface.
It is usually a poor way to avoid proving termination of an unrestricted
mathematical function whose intended domain contains every natural number.
That shortcut would weaken the specification by adding a failure case.

## 11. Count an operation before claiming a complexity bound

Termination and complexity are related, but they are not the same theorem.
A proof that a measure decreases says that recursion ends.
It does not automatically give a useful bound on work.
A complexity statement must identify what it counts.

For factorial, we can count one multiplication at each successor step.
The base case contributes zero multiplications.
This model treats every multiplication as one abstract operation.
It deliberately ignores the growing bit length of the operands.

```lean
def factorialCost : Nat → Nat
  | 0 => 0
  | n + 1 => factorialCost n + 1

theorem factorialCost_eq (n : Nat) : factorialCost n = n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [factorialCost, ih]
```

This theorem proves an exact count for the stated recurrence.
The model matches the multiplication sites in the original factorial code
by inspection; that correspondence is not separately encoded as a theorem.
The theorem does not prove a linear bound on elapsed time or bit operations.

If you need a verified resource bound, return a cost alongside the answer,
or define an evaluation relation whose rules record the charged operations.
Then prove that the cost model follows that evaluation relation.
For a first mathematical development, naming the model clearly is often enough.

## 12. Read an imperative loop as a recursive state machine

A conventional loop usually has a current state and an update operation.
Recursion can express the same transition without mutable variables.
The base case corresponds to the loop exit condition.
The recursive call corresponds to the next loop iteration.

For accumulator factorial, the state is `(n, acc)`.
The exit condition is `n = 0`.
The update changes `(n + 1, acc)` to `(n, acc * (n + 1))`.
The invariant explains the value represented by this state.

This viewpoint helps translate an algorithm from a paper.
First write the state components and the exit condition.
Then write the transition, including every boundary case.
Finally state the invariant and the quantity that decreases.

The invariant and the decreasing quantity serve different purposes.
The invariant connects intermediate states to the required answer.
The decreasing quantity rules out infinite execution.
An invariant that is preserved forever still permits an infinite loop.

## 13. Boundary cases reveal the intended specification

Factorial returns one at zero because one is the multiplicative identity.
Accumulator factorial returns the accumulator at zero.
Length with an accumulator returns the count already collected at an empty list.
Fuel-limited power distinguishes a completed answer from an unfinished call.

Each base case encodes a mathematical choice.
Read that choice before reading the recursive branch.
A mistaken base case often makes every general theorem false.
Testing only a large input can hide the source of the mistake.

For search algorithms, empty input may mean failure rather than zero.
For optimization algorithms, an empty feasible set may need a separate result.
For a graph algorithm, an empty path can witness reaching the starting vertex.
Use the result type to record these distinctions where they matter.

One useful review habit is to list zero, one, and empty input explicitly.
Then examine whether your theorem says something sensible in each case.
This costs little and often exposes missing preconditions.
Chapter eight applies the same habit to `gcd 0 0` and modulus zero.

## 14. A worked exercise: produce a countdown

Consider the algorithm that produces all natural numbers below `n`
in descending order.
For zero, it produces an empty list.
For `k + 1`, it emits `k` and continues below `k`.

```lean
def countdown (n : Nat) : List Nat :=
  match n with
  | 0 => []
  | k + 1 => k :: countdown k

theorem countdown_length (n : Nat) : (countdown n).length = n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [countdown, ih]

example : countdown 4 = [3, 2, 1, 0] := by decide
```

The theorem proves the number of elements, not their exact values or order.
The example checks exact values for one particular input.
A complete enumeration specification would additionally characterize membership
and prove that no element occurs twice.

Try proving that every member of `countdown n` is less than `n`.
Use induction on `n` and split membership in a cons list.
The new head satisfies the bound immediately.
The old tail inherits a stronger bound from the induction hypothesis.

## 15. Further exercises and proof plans

**Accumulator sum.** Define a helper that adds every element of a natural-number
list to an initial accumulator.
State its invariant with an arbitrary initial accumulator.
The expected result is that accumulator plus the ordinary list sum.

The proof plan is list induction with the accumulator generalized.
In the successor case, use the induction hypothesis at `acc + x`.
Associativity and commutativity of addition align the final expressions.
Only after that theorem should you specialize the accumulator to zero.

**Exact fuel failure.** Strengthen `powerFuel_enough` with a theorem about
the case `fuel < n`.
The expected answer for this definition is `none`.
Use induction on the exponent while generalizing fuel.

At zero exponent, the inequality is impossible.
At positive exponent and zero fuel, the equation is immediate.
At positive exponent and positive fuel, reduce both counters.
This proof describes exhaustion, complementing the existing success theorem.

**Halving cost.** Derive a bound for `halveSteps n` in terms of binary digits.
State separately what happens at zero.
Do not replace an exact statement with the phrase “logarithmic” alone.
Choose either an explicit inequality or a precise asymptotic definition.

This last task requires more number-theory infrastructure than the earlier ones.
It is a good point to search the library for logarithm and division lemmas.
The bundled files `Init/Data/Nat/Log2.lean` and `Init/Data/Nat/Div` are
useful starting points before creating a new logarithm theory.

## 16. Common failures and direct fixes

If Lean cannot establish termination, inspect the recursive arguments first.
Check whether one is a direct smaller piece of an input constructor.
If not, choose a measure that actually decreases at every recursive call.
Prove the inequality under the branch conditions already available.

If induction cannot use its hypothesis, compare the recursive call with it.
The hypothesis may have fixed an accumulator, fuel value, or state component.
Generalize that component so the hypothesis covers the next state.
Avoid adding unrelated assumptions to compensate for a weak invariant.

If simplification loops or becomes slow, reduce the unfolding set.
Use the equation for one function and the theorem about its recursive result.
A large collection of unrelated definitions usually makes the goal harder to read.
Small local proofs make the missing mathematical fact easier to identify.

If a computed example fails, decide whether the issue is logic or reduction.
For well-founded definitions, try an unfolding equation or a proved equivalence.
For a genuinely false expected answer, fix the claim.
A stronger tactic cannot make a false equation correct.

## 17. What is established, and what remains to prove

We proved that accumulator factorial agrees with its direct recurrence.
We proved the accumulator invariant for list length.
We supplied a checked decreasing measure for halving.
We proved that sufficient fuel makes the power program return its intended answer.

We also proved an exact factorial cost recurrence and a countdown length theorem.
These theorems have deliberately narrow contracts.
They do not claim machine-level timing, constant stack usage, or a full
characterization of the countdown's elements.

The next chapter uses the same discipline for sorting and search.
Sorting needs both an order theorem and a theorem preserving the input contents.
Search needs both successful-result soundness and a completeness condition.
Writing those contracts first prevents a plausible implementation from hiding
a missing part of the mathematical argument.

## Sources and local evidence

The examples above were compiled against Lean 4.35.0 with `import Std`.
The source inspection used the supplied installation under
`~/.elan/toolchains/leanprover--lean4---v4.35.0/src/lean/`.
The code and proofs in this chapter are original worked examples.

The pinned [definitions reference](https://lean-lang.org/doc/reference/4.35.0/Definitions/)
describes the supported recursion mechanisms and their logical treatment.
Use it for details of structural and well-founded elaboration.
This chapter focuses on the invariant choices needed by the examples.

For implementation details, inspect `Lean/Elab/PreDefinition/Structural.lean`
and the `Lean/Elab/PreDefinition/WF` directory in that source tree.
For arithmetic definitions used in measures, inspect `Init/Data/Nat/Div`
and `Init/Data/Nat/Log2.lean`.
Source paths identify the inspected version rather than an unspecified latest build.

[Continue to verified list algorithms](07-verified-list-algorithms.md).
