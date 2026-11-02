# 08. Euclid's algorithm, modular arithmetic, and certificates

[Previous: Verified list algorithms](07-verified-list-algorithms.md)
 · [Guide index](README.md)
 · [Next: Algebra and linear algebra](09-algebra-and-linear-algebra.md)

## What this chapter gives you

Number theory provides a useful meeting point between computation and proof.
An algorithm can find a divisor, compute a remainder, or test a finite range.
A theorem can state why the result answers the mathematical question.
A small certificate can sometimes replace a much larger search.

We will define Euclid's algorithm and prove that it equals the bundled `Nat.gcd`.
We will state its divisor-based contract, including the zero cases.
We will then prove a modular-power recurrence and build checked factor certificates.
Finally, we will connect an exhaustive trial check to a precise primality predicate.

These examples show three distinct verification patterns.
An implementation can be proved equal to an existing trusted specification.
A recursive calculation can be proved correct directly by induction.
An externally discovered answer can be accepted only after a proved checker validates it.

All Lean blocks form one file in their printed order.
Add `import Std` before the first block.
The examples were checked with the supplied Lean 4.35.0 toolchain.
No Mathlib installation is required for this chapter.

## 1. State greatest common divisor through divisibility

The usual phrase “greatest common divisor” hides several conditions.
The result must divide both inputs.
Every common divisor must divide the result.
For natural numbers, these conditions characterize the result uniquely.

The divisibility formulation behaves well at zero.
Every natural number divides zero.
The greatest common divisor of zero and `b` is therefore `b`.
The greatest common divisor of zero and zero is zero under this convention.

It is tempting to define greatest common divisor only through ordinary inequalities.
Divisibility gives a more algebraic contract and avoids awkward special cases.
It also matches the library theorems we will use.
Choose a specification that supports the proofs your callers actually need.

For nonzero `a`, Euclid's recurrence is

\[
\gcd(a,b)=\gcd(b\bmod a,a).
\]

The remainder is strictly smaller than the positive divisor `a`.
That supplies termination even though the other argument may increase.
The algorithm's state is a pair, but only its first component is the measure.
The base case handles a zero first component.

## 2. Define Euclid's recursion with its decreasing measure

```lean
def euclid (a b : Nat) : Nat :=
  if _h : a = 0 then b else euclid (b % a) a
termination_by a
decreasing_by exact Nat.mod_lt _ (Nat.zero_lt_of_ne_zero _h)
```

The branch condition has a name because its negative form is useful.
Inside the recursive branch, `_h` says that `a` is not zero.
For natural numbers, that implies `0 < a`.
The remainder theorem then gives `b % a < a`.

The underscore prefix suppresses a misleading unused-variable warning.
The condition is used by the termination proof even though the main expression
does not mention it as ordinary program data.
The name has no effect on the mathematical behavior.

Notice what termination does not require.
The second input does not need to decrease.
The sum of both inputs is not used as a measure.
The proof checks exactly the measure stated after `termination_by`.

## 3. Relate the new algorithm to the library function

We could prove all divisor laws directly for the new recursion.
The bundled natural-number library already proves those laws for `Nat.gcd`.
A smaller proof establishes equality with that operation.
Every existing theorem about the result then becomes available by rewriting.

The library supplies an induction principle following Euclid's recursion.
Its base case considers a zero first argument.
Its recursive case assumes the statement for `(b % a, a)`.
That is exactly the call pattern in our implementation.

```lean
theorem euclid_eq_gcd (a b : Nat) : euclid a b = Nat.gcd a b := by
  induction a, b using Nat.gcd.induction with
  | H0 b => simp [euclid]
  | H1 a b ha ih =>
    have hn : a ≠ 0 := Nat.ne_of_gt ha
    rw [euclid, dite_eq_right hn, ih, ← Nat.gcd_rec]
```

The proof unfolds our function only once in the recursive case.
The induction hypothesis replaces the smaller custom call with `Nat.gcd`.
The library recurrence then identifies the result with the original gcd.
There is no need to repeat the divisibility theory inside this proof.

This is an implementation-refinement pattern.
The new program is connected to a well-developed mathematical interface.
The proof concerns the exact program we defined, not a similar algorithm
described informally in a textbook.

## 4. Package the mathematical contract explicitly

The specification below names the three divisor conditions.
Its final condition says that every common divisor divides the candidate result.
It does not merely say that the candidate is larger than a few tested divisors.
The quantifier covers every natural number.

```lean
def IsGcd (a b g : Nat) : Prop :=
  g ∣ a ∧ g ∣ b ∧ ∀ d, d ∣ a → d ∣ b → d ∣ g

theorem euclid_spec (a b : Nat) : IsGcd a b (euclid a b) := by
  rw [euclid_eq_gcd]
  exact ⟨Nat.gcd_dvd_left a b, Nat.gcd_dvd_right a b,
    fun _ ha hb => Nat.dvd_gcd ha hb⟩

example : euclid 252 105 = 21 := by
  rw [euclid_eq_gcd]
  decide

example : euclid 0 0 = 0 := by
  rw [euclid_eq_gcd]
  decide
```

The theorem applies to arbitrary inputs, including zero.
The examples verify particular expected values after rewriting to `Nat.gcd`.
This rewriting also avoids relying on direct kernel reduction of our custom
well-founded implementation at every concrete call.

The abstract contract is useful even if a future implementation changes.
A caller that needs only divisor properties can depend on `euclid_spec`.
A caller that needs the larger existing gcd API can use `euclid_eq_gcd`.
Different theorem interfaces can serve different needs without duplicating the algorithm.

## 5. Explain why the contract identifies only one result

Suppose two numbers satisfy the gcd contract for the same inputs.
Because the first is a common divisor, it divides the second.
Because the second is a common divisor, it divides the first.
Mutual divisibility of natural numbers gives equality.

```lean
theorem gcd_spec_unique (a b g h : Nat)
    (hg : IsGcd a b g) (hh : IsGcd a b h) : g = h := by
  exact Nat.dvd_antisymm
    (hh.2.2 g hg.1 hg.2.1)
    (hg.2.2 h hh.1 hh.2.1)
```

The theorem explains why the specification is complete enough.
It rules out two distinct valid answers.
That makes it suitable for proving agreement between implementations.
You could prove each implementation satisfies `IsGcd`, then apply uniqueness.

The equality-to-library proof was shorter for this chapter.
The specification-and-uniqueness route is useful when implementations have
very different recursion patterns or when no preferred reference implementation exists.
Choose the proof boundary that removes the most repeated reasoning.

## 6. Inspect one concrete Euclidean trace

For the earlier inputs, the changing states are

```text
(252, 105)
(105, 252)
(42, 105)
(21, 42)
(0, 21)
```

The first step may look unusual if you usually place the larger number second.
Our recurrence always computes the second input modulo the first.
When the second input is smaller, that remainder is the second input itself.
The first transition effectively arranges the pair for later progress.

The first component still decreases from 252 to 105.
The measure proof does not need an initial ordering assumption.
This is a useful example of a theorem covering more input states than
the hand-traced presentation often assumes.

At every transition, the set of common divisors stays the same.
The final state `(0, 21)` has gcd 21.
Our formal proof obtained this invariant through the library recurrence.
A direct proof could instead establish preservation of common divisors at each step.

## 7. Separate the logical model from runtime implementation

The inspected `Init/Data/Nat/Gcd.lean` defines a logical Euclidean model.
Its declaration carries the external implementation name `lean_nat_gcd`.
The source also supplies divisor laws and a recursion-aligned induction principle.
Those are the concrete source facts used in this chapter.

An external implementation annotation is not a complete runtime audit.
It identifies an implementation boundary.
This chapter checks Lean theorems about the logical function and our refinement.
It does not independently prove the correctness of the native arithmetic runtime.

That distinction matters for any proof assistant that computes efficiently.
Mathematical specifications, generated code, and native execution are related layers.
State which layer a claim concerns.
Do not describe a source annotation as observed machine-code execution.

## 8. Compute powers modulo a natural number

Computing a large power and reducing only at the end can create large intermediates.
A direct modular recurrence reduces after each multiplication.
It still performs one multiplication per exponent step.
It is not repeated squaring.

The recurrence is

\[
P_0 = 1\bmod m,
\qquad
P_{n+1}=(P_n b)\bmod m.
\]

The mathematical contract is `P_n = b ^ n % m`.
This statement expresses a residue representative as a natural number.
It does not yet introduce a quotient ring or a type of residue classes.
Chapter nine discusses when richer algebraic structures become useful.

```lean
def modPower (base modulus : Nat) : Nat → Nat
  | 0 => 1 % modulus
  | n + 1 => (modPower base modulus n * base) % modulus

theorem modPower_spec (base modulus n : Nat) :
    modPower base modulus n = base ^ n % modulus := by
  induction n with
  | zero => simp [modPower]
  | succ n ih => simp [modPower, ih, Nat.pow_succ, Nat.mul_mod]

example : modPower 7 13 8 = 3 := by decide
```

The induction hypothesis replaces the previous modular result with the power residue.
The modular multiplication law then aligns both sides.
The proof is symbolic and covers every exponent.
The example checks one concrete residue after the general theorem.

For a positive modulus, every result is below the modulus.
That bound is a separate theorem using the remainder bound.
The equality theorem alone does not spell out the positivity condition.
Add it when a caller needs an index into an array of residue classes.

## 9. Modulus zero is a defined boundary case

Lean defines natural-number remainder by zero as the original number.
Consequently, the modular-power recurrence with modulus zero computes
the unreduced natural-number power.
This convention keeps the arithmetic operation total.

It does not mean that a mathematical ring of residues modulo zero behaves
like the finite residue systems used by a cryptographic algorithm.
If the application needs a positive modulus, put that condition in its contract.
If it needs a prime modulus, positivity alone is insufficient.

Type choice is part of the specification.
Raw `Nat` arithmetic is convenient for algorithms and explicit bounds.
A structured residue type is better when theorems need quotient-ring operations.
Do not switch between those viewpoints without stating the connecting map.

The same habit applies to division.
A total operation can have a defined zero case that differs from the
informal partial operation used in a paper.
Read the library convention before transferring a handwritten equation.

## 10. Let search produce a small certificate

Factoring a number can take substantial work.
Checking a proposed factorization is much cheaper.
For example, a search may propose the factors seven and thirteen for 91.
A checker only needs inequalities and one multiplication equality.

We can package the data and its proofs in a structure.
The structure's type depends on the number being factored.
It therefore cannot be reused for a different target without a new proof.
The proof fields state exactly what makes the data meaningful.

```lean
structure FactorCertificate (n : Nat) where
  left : Nat
  right : Nat
  left_large : 1 < left
  right_large : 1 < right
  product_eq : left * right = n
```

The strict lower bounds exclude the trivial expression `1 * n`.
The multiplication equality connects both factors to the target.
This is a certificate of a nontrivial factorization.
It is not a complete prime factorization certificate.

The structure makes the trust boundary explicit.
An untrusted search can propose natural numbers.
It cannot construct accepted proof fields without satisfying their propositions.
Lean checks the supplied proof terms when the certificate is defined or returned.

## 11. Prove a Boolean factor checker is sound

External data often arrives as ordinary numbers rather than a proof-carrying structure.
A Boolean checker can validate that data.
To use its answer mathematically, prove that `true` implies a valid certificate.
That theorem connects computation to the proposition callers care about.

```lean
def verifyFactor (n a b : Nat) : Bool :=
  decide (1 < a ∧ 1 < b ∧ a * b = n)

theorem verifyFactor_sound (n a b : Nat)
    (h : verifyFactor n a b = true) :
    ∃ c : FactorCertificate n, c.left = a ∧ c.right = b := by
  have hc : 1 < a ∧ 1 < b ∧ a * b = n := by
    simpa [verifyFactor] using h
  exact ⟨⟨a, b, hc.1, hc.2.1, hc.2.2⟩, rfl, rfl⟩
```

The definition uses decidable inequalities and equality.
The proof converts the successful Boolean decision back into its proposition.
It then builds a structure from the three verified facts.
The final equalities record that the structure contains the proposed factors.

This checker does not trust a search algorithm's internal reasoning.
It only trusts the checked relationship between the Boolean test and the certificate.
That makes it suitable for accepting results from a much larger external program,
provided the program's proposed data is parsed into the intended natural numbers.

Parsing and file formats remain separate concerns.
A proof about `verifyFactor` does not prove that an external parser reads a decimal
string correctly or that an application checked the right target number.
Carry the target identity through the surrounding interface as carefully as the factors.

## 12. Build and reject concrete certificates

```lean
def factor91 : FactorCertificate 91 where
  left := 7
  right := 13
  left_large := by decide
  right_large := by decide
  product_eq := by decide

example : verifyFactor 91 7 13 = true := by decide
example : verifyFactor 91 1 91 = false := by decide
```

The first definition is a proof-carrying value.
Its fields include the arithmetic facts that justify the factorization.
The first example checks the same factorization through the Boolean interface.
The second example rejects a trivial factorization despite its correct product.

The rejected case explains why equality alone was not the desired contract.
Without the strict bounds, every natural number would have the certificate `1 * n`.
Such a certificate would say little about compositeness.
Small negative examples often expose a missing specification condition.

The structure itself does not use a library primality predicate.
It directly records a nontrivial factorization.
If later results use a different notion of compositeness, prove a bridge theorem.
Avoid treating similar names as interchangeable definitions.

## 13. Define trial primality with an explicit range

A basic primality characterization says that `n` is at least two
and has no divisor between two and `n - 1`.
We state that condition directly, without relying on a Mathlib import.
The quantifier's bounds are part of the proposition.

```lean
def TrialPrime (n : Nat) : Prop :=
  2 ≤ n ∧ ∀ d, 2 ≤ d → d < n → ¬ d ∣ n

def trialCheck (n : Nat) : Bool :=
  decide (2 ≤ n) && (List.range n).all
    (fun d => decide (d < 2 ∨ ¬ d ∣ n))
```

`List.range n` contains exactly the natural numbers less than `n`.
The predicate ignores zero and one by accepting the alternative `d < 2`.
For every other candidate, it demands that the candidate not divide `n`.
The separate first test excludes zero and one as prime candidates.

This is an intentionally direct exhaustive algorithm.
It tests more candidates than a square-root-bounded trial division algorithm needs.
The larger range makes the first correctness theorem easier to read.
An optimized range would require a theorem showing that omitted candidates
cannot be the only witnesses of compositeness.

## 14. Connect the trial checker to the proposition

```lean
theorem trialCheck_sound (n : Nat) (h : trialCheck n = true) :
    TrialPrime n := by
  have hn : 2 ≤ n := by
    have hh : decide (2 ≤ n) = true := (Bool.and_eq_true_iff.mp h).1
    exact of_decide_eq_true hh
  have hall : (List.range n).all
      (fun d => decide (d < 2 ∨ ¬ d ∣ n)) = true :=
    (Bool.and_eq_true_iff.mp h).2
  refine ⟨hn, ?_⟩
  intro d hd hdn
  have hm : d ∈ List.range n := List.mem_range.mpr hdn
  have hv : decide (d < 2 ∨ ¬ d ∣ n) = true :=
    List.all_eq_true.mp hall d hm
  have hp : d < 2 ∨ ¬ d ∣ n := of_decide_eq_true hv
  rcases hp with hsmall | hnot
  · omega
  · exact hnot

example : TrialPrime 13 := trialCheck_sound 13 (by decide)
example : trialCheck 1 = false := by decide
example : trialCheck 21 = false := by decide
```

The successful conjunction gives two facts.
The number is at least two, and every list candidate passes its test.
For an arbitrary divisor candidate in the proposition's range,
range membership lets us apply the list-wide fact.

The alternative `d < 2` contradicts the assumed lower bound.
The remaining alternative says that `d` does not divide `n`.
This proves the quantified condition for every candidate, not merely for
the particular values used in the three examples.

We proved soundness of this checker.
A completeness theorem would show that `TrialPrime n` makes the checker return true.
It follows by proving the list predicate for every range member.
The current examples do not replace that missing general theorem.

## 15. Return a checked object instead of a Boolean

A Boolean answer often forces callers to recover a proposition afterward.
An alternative interface returns either a proof-carrying object or failure.
The successful branch can use the proof created by the conditional itself.
This is convenient when the application needs the factors after checking.

```lean
def checkedFactor (n a b : Nat) : Option (FactorCertificate n) :=
  if h : 1 < a ∧ 1 < b ∧ a * b = n then
    some ⟨a, b, h.1, h.2.1, h.2.2⟩
  else none

example : (checkedFactor 91 7 13).isSome = true := by decide
example : (checkedFactor 91 3 30).isSome = false := by decide
```

The return type rules out a successful uncertified factorization.
It does not rule out `none`, because invalid proposals should fail.
The caller can inspect the certificate's numerical fields after success.
Its proof fields justify the mathematical interpretation of those numbers.

This pattern works beyond number theory.
A graph checker can return a path whose edges are proved valid.
A linear-algebra checker can return a vector with a proved residual equation.
An optimization checker can return a feasible point with a proved objective bound.

The larger discovery procedure can remain outside Lean when appropriate.
The checker and the data interpretation still need a precise Lean contract.
This often gives a practical balance between expensive exploration
and a small, reusable mathematical validation step.

## 16. Exercises and extensions with clear obligations

**Positive gcd.** Prove that the Euclidean result is positive when one input is positive.
Rewrite using `euclid_eq_gcd`, then search for the bundled positivity theorems.
Choose the theorem whose positive-input argument matches your assumption.
Do not assert positivity without excluding the pair `(0, 0)`.

**Modular bound.** Prove `modPower base modulus n < modulus`
under the assumption `0 < modulus`.
Rewrite with `modPower_spec` and apply the remainder bound.
The modulus-zero discussion explains why the assumption is necessary.

**Checker completeness.** Prove that `TrialPrime n` implies `trialCheck n = true`.
Split the target Boolean conjunction into its two conditions.
For each range member, split on whether it is below two.
Use the quantified nondivisibility condition in the other branch.

**Repeated squaring.** Define a modular-power algorithm that halves the exponent.
Handle zero, even, and odd exponents separately.
Use the exponent as a decreasing measure, then prove equality with `modPower`.
State a multiplication-count model before claiming a logarithmic operation bound.

**External factor search.** Let another program propose `a` and `b`.
Pass those values and the intended target through `checkedFactor`.
Keep the parser and target identity visible in the application interface.
The mathematical checker theorem does not verify that surrounding input pipeline.

## 17. What the chapter establishes

The custom Euclidean program equals the bundled gcd for every pair of inputs.
It satisfies a divisor-based specification with a uniqueness theorem.
The modular recurrence equals a natural-number power followed by remainder.
The factor checker accepts only data satisfying the stated nontrivial-factor contract.

The trial checker has a proved soundness theorem for `TrialPrime`.
The chapter does not identify this local predicate with a separately imported
primality API, prove trial-checker completeness, or verify native runtime arithmetic.
These boundaries keep each theorem's actual meaning visible.

## Sources and local evidence

All Lean blocks were compiled with Lean 4.35.0 and `import Std`.
The inspected source file `Init/Data/Nat/Gcd.lean` supplies the gcd recurrence,
its induction principle, and the divisor theorems used above.
Its installed location is beneath the supplied toolchain's `src/lean` directory.

Other relevant bundled files include `Init/Data/Nat/Mod.lean`,
`Init/Data/Nat/PowMod.lean`, and `Init/Data/List/Range.lean`.
Inspect those before building a new arithmetic or enumeration library.
The original examples here deliberately keep their contracts smaller than a full
number-theory development with quotient rings and prime-factorization infrastructure.

The [pinned definitions reference](https://lean-lang.org/doc/reference/4.35.0/Definitions/)
explains the termination mechanism used by `euclid`.
The [official learning page](https://lean-lang.org/learn/)
provides entry points to further Lean and mathematical-library material.
Local source inspection and compilation establish the version-specific facts in this chapter.

[Continue to algebra and linear algebra](09-algebra-and-linear-algebra.md).
