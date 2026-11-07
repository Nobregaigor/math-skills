# Statement fidelity and trust

Read this for source translation, proof audit, or certificate acceptance.

## Compare meaning before proof status

Reconstruct the intended statement from the problem or pinned source. Compare
the formal declaration and every project-owned definition that gives it meaning.
Inspect explicit, implicit, and instance arguments; notation can conceal an
unexpected operation or carrier.

Check these points where they affect the claim:

- **Carrier:** natural, integer, rational, real, finite, quotient, function, or
  structured space. Natural subtraction truncates (`3 - 5 = 0` in `ℕ`), `ℕ`
  division floors, `ℤ` division is Euclidean (`-7 / 2 = -4`, `7 / (-2) = -3`),
  and `x / 0 = 0` in `ℕ`, `ℤ`, and Mathlib's fields. A cast placed after such an
  operation changes the value: `((a - b : ℕ) : ℝ) = (a : ℝ) - b` needs `b ≤ a`.
  Fixed-width arithmetic and mathematical integers have different semantics.
- **Quantifiers:** `∀ x, ∃ y` permits dependence on `x`; `∃ y, ∀ x` requires a
  uniform witness. Shared witnesses remain shared when splitting a result.
- **Premises:** expand bundled assumptions and typeclasses enough to expose
  logical content. A missing proof step belongs in a lemma and its application,
  rather than becoming a new premise of the target.
- **Conclusion:** existence, uniqueness, construction, characterization, and
  approximation require different evidence. Audit both directions of an `iff`.
- **Domain conventions:** nonzero denominators, nonempty feasible sets,
  measurability, almost-everywhere equality, boundary membership, and exact versus
  rounded arithmetic must agree with the intended model.

A definition needs more than a suitable result type. Compare its defining body
with the intended formula, or prove that its construction satisfies the source
characterization. If the source specifies a unique object, establish existence,
uniqueness, and the characterization of the chosen object. Arbitrary witness
selection is legitimate when the specification asks for any witness; identify
which properties depend on that choice.

Test a translated definition before proving anything about it. Evaluate it on
the first few instances the source lists or that are easy to compute by hand
(sequence terms, small graphs, boundary parameters), using `#eval` or `decide`
on closed instances, and compare the values with the source. For a numerical
identity, sample admissible points with exact or rigorous arithmetic. A
mismatch is a translation or source defect; agreement on samples is evidence,
not faithfulness, and cannot detect a domain that is too narrow at unsampled
points. For a source translation, also paraphrase the formal statement from
its code alone, with comments set aside, and compare that paraphrase with
the source.

## Keep the target stable

Repair a proof without quietly adding hypotheses or narrowing its carrier. If
the original claim is false or ambiguous, exhibit the obstruction and propose
the corrected statement explicitly. An easier auxiliary theorem does not close
the original obligation.

Use source manifests, immutable anchors, or independent statement review when
the project already uses them or the requested assurance warrants them. Small
problems normally need a clear statement and checkable evidence rather than a
campaign database.

## Inspect proof dependencies

Use the selected prover's documented assumption and checking reports. The
following commands are specific to the Lean adapter.

`#print axioms SomeNamespace.result` reports axioms used by that declaration's
dependency closure. Read the output against the chosen trust policy. Standard
logical principles (`propext`, `Classical.choice`, `Quot.sound`) and
project-added assumptions have different roles; report them accurately instead
of treating every axiom as an unfinished proof. `native_decide` adds a
compiler-trust axiom whose name is version-dependent (Lean 4.35 reports a
generated `<decl>._native.native_decide.ax_…`); it trusts compiled evaluation,
not the kernel, and differs from an axiom asserting missing mathematics.
Kernel `decide` itself adds none (its instances may still use standard axioms).

An unauthorized `sorryAx`, a custom axiom asserting the missing mathematics, or
a disabled kernel check prevents an unconditional checked-proof claim. Lexical
scans help find suspicious constructs but are not semantic audits. A successful
build and empty axiom list do not independently establish statement fidelity or
kernel replay under arbitrary metaprogramming.

Record the intended exact type independently, then compile a direct application
of the exported theorem at that type. Write it in a fresh audit file that
imports the target but repeats none of its `open`, `namespace`, notation, or
local definitions; otherwise a redefined name or notation (for example a local
`IsGreatest` that drops its upper-bound condition) elaborates the same text to
a weaker claim. This catches mismatched hypotheses, implicit arguments, and
shadowed names; review the type's underlying definitions as well.

## Check for vacuity

A proof from contradictory premises establishes every conclusion. For an
exported theorem, a source translation, or a Hard task, check this
mechanically:

- **Goal independence:** copy the theorem with its conclusion replaced by an
  arbitrary proposition, `example (Q : Prop) <premises> : Q := by <same proof>`.
  If it compiles, the proof never used the conclusion and the premises are
  likely inconsistent.
- **Trivial closure:** if `rfl`, `simp`, or `decide` closes a goal that the
  source treats as substantive, inspect the definitions for a tautology.
- **Inhabited premises:** exhibit one instance satisfying every premise, or
  cite a theorem that one exists.

A failed goal-independence test does not prove the premises consistent; the
inhabited-premises witness is the positive evidence. Report contradictory
premises as a statement defect, not as a proof.

## Certificates

Write the claim in the shape

```text
check(instance, certificate) = true → specification(instance, certificate)
```

The instance is part of the checked input: a certificate for one equation or
graph cannot certify another. Validate input format and mathematical conditions
separately. Preserve exact integers or rationals when equality is the intended
predicate. Rejected or timed-out checking supplies no accepted certificate.

Soundness permits an untrusted producer. It does not prove that the producer
will find an answer, that every valid representation is accepted, or that a
rejected certificate proves impossibility. Those claims need their own
completeness or coverage argument.

For optimization, a feasible candidate gives an upper bound for minimization.
A matching lower-bound certificate is needed to certify optimality. For bounded
search, failure concerns only the covered domain and bound unless a theorem
extends that coverage.

The bundled [linear certificate](../assets/Certificate.lean) demonstrates this
interface with exact integer equality. Its theorem concerns parsed Lean values;
it makes no claim about an external file parser or search engine.

For a source program, translated model, or external certificate pipeline, use
[software correspondence](../../math-code/references/correspondence.md) and
[software verification](../../math-code/methods/verify.md) for that remaining
connection. Keep this formal statement audit as one piece of the caller's
evidence; a valid model declaration need not describe the executed program.
