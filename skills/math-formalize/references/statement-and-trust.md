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
  `x / 0 = 0` in `ℕ`, `ℤ`, and Mathlib's fields, `x % 0 = x` in `ℕ`, and
  `Int.toNat` sends negative integers to `0`. A cast placed after such an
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

Before proving anything about a translated definition, evaluate it on the
source's first few instances with `#eval` or `decide` and compare. Agreement
on samples is evidence, not faithfulness.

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
generated `<decl>._native.native_decide.ax_…`; before 4.35 the marker was
`Lean.trustCompiler`); it trusts compiled evaluation, not the kernel, and
differs from an axiom asserting missing mathematics. `decide +native` and
`bv_decide` add the same kind of axiom.
Kernel `decide` itself adds none (its instances may still use standard axioms).

An unauthorized `sorryAx`, a custom axiom asserting the missing mathematics, or
a disabled kernel check prevents an unconditional checked-proof claim. A
`sorry` is only a warning, so a build that exits 0 can still contain one.
`set_option debug.skipKernelTC true` skips the kernel check and does not show
in `#print axioms`; search for it explicitly. Lexical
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

## A passing compile is not the claim

Lean accepting a file establishes that each stated proposition follows from
the axioms. It does not establish that the proposition is the claim, that its
premises can hold, that its operators mean what they look like, or that the
answer says no more than the theorems. Each check below closes one of those
gaps and produces something that can be shown, not asserted. Run all of them
for every theorem the answer marks checked; none is reserved for hard tasks.
The examples compiled under Lean 4.35.0 with Mathlib v4.35.0.

### Check for vacuity

For every theorem with hypotheses, prove that they can hold together: give a
witness. Contradictory premises are a statement defect, not a proof.

```lean
theorem vacuous (x : ℝ) (h1 : 0 < x) (h2 : x < 0) : x = 42 := by linarith
-- the witness cannot be given; its negation is provable
example : ¬ ∃ x : ℝ, 0 < x ∧ x < 0 := by rintro ⟨x, h1, h2⟩; linarith
-- a sound premise set has one
example : ∃ x : ℝ, 0 < x ∧ x < 1 := ⟨1/2, by norm_num, by norm_num⟩
```

### Check junk values

Lean's operators are total. These all compile and none says what it appears to:

```lean
example : (1:ℝ) / 0 = 0 := by simp
example : (3 - 5 : ℕ) = 0 := by decide
example : (7 / 2 : ℕ) = 3 := by decide
example : Real.sqrt (-4) = 0 := Real.sqrt_eq_zero_of_nonpos (by norm_num)
```

For each `/`, `⁻¹`, `%`, natural-number `-`, `sqrt`, `log`, `toNat`, `sInf`,
`sSup`, or `deriv` in a statement, either the statement carries the side
condition as a hypothesis (`b ≠ 0`, `b ≤ a`, `0 ≤ x`) or the answer says why
the junk value cannot affect the claim.

### Show the theorem can fail

A statement that no change can falsify is not saying what its name says. For
each headline theorem, prove that a strengthened or weakened neighbor is
false:

- a sharp constant: the next better constant is refuted;
- a needed hypothesis: the statement without it is refuted;
- uniqueness, an equality case, or "all solutions": a second candidate is
  refuted, and the stated one is exhibited.

```lean
theorem bound (x : ℝ) : 2 * x ≤ x^2 + 1 := by nlinarith [sq_nonneg (x - 1)]
theorem bound_sharp : ¬ ∀ x : ℝ, (2 + 1/100) * x ≤ x^2 + 1 := by
  intro h; have := h 1; norm_num at this

theorem div_cancel' (a b : ℝ) (hb : b ≠ 0) : a / b * b = a := by field_simp
theorem div_cancel_needs_hb : ¬ ∀ a b : ℝ, a / b * b = a := by
  intro h; have := h 1 0; norm_num at this
```

If the neighbor also proves, the original was weaker than intended or the
hypothesis was not needed; say which. Lean reports a hypothesis no step
references (`Variable name h is not explicitly referenced`). Treat that
warning as a finding: remove the hypothesis and state the stronger theorem,
or find the step that should have used it. No warning does not show the
hypothesis was needed, since automation may pick it up without using it.

### Read the statements blind

A name is not a statement: `theorem unique_optimum : ∃ x : ℝ, x^2 = 0`
compiles. Extract the checked statements alone, without the problem, the
proofs, or the prose answer, and write in plain words what each one says,
including quantifier order, carriers, and every hypothesis. Then compare that
reading with the original claim, line by line. When a separate reviewer or
agent is available, give it only the statements and the project-owned
definitions they use; a reader who has not seen the intended claim cannot read
it into the text. Otherwise do the reading as a separate pass before
rereading the problem. Report each mismatch as a statement defect.

### Confirm the conclusion another way

Before reporting, test the final answer through a channel that shares nothing
with the Lean development: evaluate it numerically or exactly on a few
instances, check a known special or limiting case, or compare with an
independent derivation. Use a different tool where one is available. An
absurd conclusion usually fails such a check at once. Agreement is Observed
evidence; disagreement means the statement, the model, or the answer is
wrong, and the result is not reported as checked until it is explained.

### Run the scan

Run the bundled [audit script](../assets/audit_lean.py) on every Lean file the
answer relies on:

```bash
python3 path/to/audit_lean.py Target.lean
```

It exits 1 on a `BLOCK` finding: a proof hole, a declared axiom, native
evaluation, a disabled kernel check, an unsafe or replaced implementation, or
a conclusion that is literally `True`. It prints `REVIEW` for custom syntax,
options that may weaken checking, and the junk-value operators above when they
appear in a statement; answer each one in the report. The scan reads source
text. It supplements the compile and `#print axioms` and says nothing about
meaning. Without Python, search for the same constructs by hand.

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
