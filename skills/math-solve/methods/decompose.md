# Decompose a hard claim

Use when a claim is too large to establish in one argument. Apply the
[shared contract](../references/contract.md). A decomposition replaces a
target `T` with lemmas `L1 … Ln` and an **assembly**: a proof that
`L1 ∧ … ∧ Ln → T`. Each lemma statement is an interface. The assembly uses
only what a lemma says, never how it is proved, so each lemma can be
established, delegated, or found false without disturbing the others.

## Decide whether to split

Split when any of these holds:

- the task is Hard by the contract's
  [counted signals](../references/contract.md#count-the-signals);
- the outline has more than three intermediate claims, each depending on an
  earlier one (signal 6);
- two attempts have failed at different steps;
- three compiles have failed on the same theorem, or one Lean proof has
  passed 40 lines.

Do not split a Routine claim, or one where you can name the single technique
that closes it and say why its hypotheses hold. A split
adds statements that each need checking, so it costs effort before it saves
any.

## Choose the cuts

Cut where the argument already changes character:

| Cut at | The lemma states |
| --- | --- |
| A change of object or representation | The translation preserves the property (encoding, quotient, dual, generating function) |
| A named theorem | That the theorem's exact hypotheses hold here |
| An intermediate quantity | A bound or identity for it; the assembly combines the bounds |
| A case split | One case each, plus a lemma that the cases are exhaustive |
| An induction | The strengthened statement the induction actually proves |
| A reduction to finitely many cases | The reduction, separately from the finite check |

State each lemma in full: carriers, quantifiers, and every hypothesis it
needs. A hypothesis left in the surrounding prose is the usual way a lemma
gets used outside its scope. Prefer the weakest statement the assembly can
use; an induction is the exception, where the lemma must be strong enough to
pass through its own step.

## Gate the split before proving anything

Run these checks in order. They are cheap, and each one catches a plan that
would otherwise fail after the expensive work.

1. **Assembly first.** Prove `T` from the lemma statements, assuming them.
   Every lemma must be used; an unused one is not part of this proof. In Lean
   this is one compile, shown below.
2. **Refute each lemma.** Try small and boundary instances, the
   [vacuity and junk-value checks](../../math-formalize/references/statement-and-trust.md#a-passing-compile-is-not-the-claim),
   and [counterexample search](counterexample.md) for anything doubtful. A
   false lemma can entail the target and still make the remaining work
   impossible.
3. **Progress.** Each lemma is strictly easier than `T`: fewer quantifiers, a
   smaller object, a single technique, or a known result. A lemma that
   restates `T` in other words moves the difficulty without reducing it.
4. **No cycles.** Write which lemmas each lemma uses. The graph must be
   acyclic unless one well-founded induction closes the loop explicitly.

A leaf is small enough when one known proof pattern or one cited theorem
closes it. Split a leaf again, with the same gates, when it is not.

## Worked example

Target: `6 ∣ n(n+1)(n+2)` for every natural `n`. Cut at the two prime
factors. The plan compiles with both leaves unproved, which checks the
assembly:

```lean
import Mathlib.Tactic

theorem two_dvd (n : ℕ) : 2 ∣ n * (n + 1) * (n + 2) := by sorry
theorem three_dvd (n : ℕ) : 3 ∣ n * (n + 1) * (n + 2) := by sorry

theorem six_dvd (n : ℕ) : 6 ∣ n * (n + 1) * (n + 2) := by
  have h2 := two_dvd n
  have h3 := three_dvd n
  omega
```

A tempting stronger leaf, `3 ∣ n(n+1)`, would also entail the target. One
instance refutes it before any effort is spent:

```lean
example : ¬ (3 ∣ 1 * (1 + 1)) := by decide
```

The leaves are then independent. The first needs its own helper, the second
does not:

```lean
theorem two_dvd (n : ℕ) : 2 ∣ n * (n + 1) * (n + 2) := by
  induction n with
  | zero => decide
  | succ k ih =>
    have e : (k + 1) * (k + 1 + 1) * (k + 1 + 2)
        = k * (k + 1) * (k + 2) + 3 * ((k + 1) * (k + 2)) := by ring
    have h : 2 ∣ (k + 1) * (k + 2) := by
      rcases Nat.even_or_odd k with ⟨m, hm⟩ | ⟨m, hm⟩
      · exact ⟨(k + 1) * (m + 1), by subst hm; ring⟩
      · exact ⟨(m + 1) * (k + 2), by subst hm; ring⟩
    omega

theorem three_dvd (n : ℕ) : 3 ∣ n * (n + 1) * (n + 2) := by
  induction n with
  | zero => decide
  | succ k ih =>
    have e : (k + 1) * (k + 1 + 1) * (k + 1 + 2)
        = k * (k + 1) * (k + 2) + 3 * ((k + 1) * (k + 2)) := by ring
    omega
```

## Track and report

Keep one table for the whole split and update it as work lands:

| Id | Statement | Uses | Status |
| --- | --- | --- | --- |
| T | `6 ∣ n(n+1)(n+2)` | L1, L2 | assembly checked |
| L1 | `2 ∣ n(n+1)(n+2)` | none | checked |
| L2 | `3 ∣ n(n+1)(n+2)` | none | checked |

Work the leaf most likely to fail first: if it is false, the split changes
and work on the other leaves may be wasted. When a leaf fails, repair locally
in this order: prove it another way, weaken it and re-check the assembly, or
re-cut around it. Leaves that the new assembly still uses keep their status.

Independent leaves can be delegated when the host allows it. Send the exact
statement and the definitions it mentions, not the surrounding plan, and
require evidence at the same standard on return. In Lean, freeze finished
leaves as described under
[iterate cheaply](../../math-formalize/methods/lean.md#iterate-cheaply).

The table becomes the answer's
[Depends on list](../references/contract.md#dependency-audit): the assembly
and each leaf are lines with their own status. If a leaf stays open after
[route exploration](../references/contract.md#route-exploration), report the
conditional result exactly, for example "`T` holds given L3; L3 is open",
with what was tried on L3. The conditional theorem is an established result.
It is not the requested one.

For code and engineered systems, the same structure appears as
[contracts](../../math-code/references/correspondence.md#decompose-with-contracts).
