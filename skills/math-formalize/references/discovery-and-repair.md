# Discovery and proof repair

Read this when the next obstruction is a missing declaration, an error, or
uncontrolled proof search. Work in the pinned project environment.

## Find the existing result

Start with the type of the object and the shape of the desired conclusion.
Search the project and dependency sources using `rg` and `rg --files`; inspect
the declaration and neighboring lemmas. Translate symbols into likely name
fragments, and search a related characterization when direct vocabulary fails.

In Lean, use `#check`, `#check @name`, and `#print` to inspect arguments,
instances, and definitions. When available under the current imports, `exact?`,
`apply?`, `rw?`, and `simp?` can expose a useful result or normal form. Keep a
stable discovered proof when the project prefers explicit final proofs.

A theorem name from another revision is not evidence that it exists locally.
Verify candidate imports and types before building an argument around them.
Prove a new helper when it expresses missing mathematics, rather than a wrapper
that only renames one existing theorem application.

## Diagnose the failing stage

| Symptom | First useful inspection |
| --- | --- |
| Parsing or indentation error | Reduce to one complete declaration and fix its syntax |
| Unknown identifier | Namespace, import, source existence, selected dependency revision |
| Type mismatch | Expected and actual types, first ambiguous numeral, coercion direction |
| Failed instance synthesis | Required mathematical structure and unresolved type variables |
| Rewrite has no match | Exact subexpression, orientation, coercions, hidden binders |
| Induction hypothesis does not apply | Recursive call and changing state parameters |
| Remaining goal | Missing mathematical step, rather than another tactic guess |
| Timeout | A small reproducer and a profile identifying the expensive phase |

For induction, choose the object carrying the useful structure: data, derivation,
or a well-founded measure. Generalize a changing accumulator or index so the
induction hypothesis covers the recursive call. Termination and correctness are
separate obligations. Fuel changes the interface and needs explicit exhaustion
semantics.

## Match automation to the mathematics

Try direct application, controlled rewriting, and a small `calc` chain before
expanding a large search. Automation availability depends on Lean/Mathlib and
imports; check the environment instead of installing a tactic package implicitly.

| Goal shape | Possible tool, when available | Needs Mathlib |
| --- | --- | --- |
| Definitional equality | `rfl`, `change`, `dsimp` | No |
| Known equations and local normalization | `rw`, `simp`, a narrowed `simp only` | No |
| Natural/integer linear arithmetic | `omega` | No |
| Mixed equational, propositional, and linear goals | `grind` | No |
| Commutative polynomial identities | `ring` | Yes |
| Field identities with denominator obligations | `field_simp`, then algebra | Yes |
| Ordered-field linear consequences | `linarith`, optionally with selected facts | Yes |
| Numeric closed propositions | `decide`; `norm_num` | `norm_num` only |
| Function or structured equality | Extensionality and pointwise reasoning | No |

Without Mathlib the tactics marked Yes fail as unknown tactics; that is a
missing library, not a false goal.

Inspect all generated goals. Clearing denominators introduces nonzero
conditions; a numerical decision proves the closed proposition presented to it,
not a stronger universally quantified statement.

`native_decide` and other compiler-backed evaluation (`decide +native`,
`bv_decide`) add a compiler-trust axiom
to `#print axioms`; kernel `decide` itself adds none. Check the selected version's
report when that matters to the assurance claim.

## Repair the errors that recur

These messages account for most failed compiles in recorded runs. Each message
was reproduced, and the first repair listed for it compiled, under Lean 4.35.0
with Mathlib v4.35.0; the alternatives are standard but were not all compiled.

| Message | Usual cause | Repair |
| --- | --- | --- |
| `decide` failed to reduce | The goal involves reals, or a function defined by well-founded recursion | `norm_num` for real arithmetic; for the function, `decide +kernel`, or redefine it by structural recursion |
| maximum recursion depth, or a timeout, under `decide` | The quantified type is too large to enumerate | Prove the general statement, or `fin_cases` on one variable and close each case |
| `linarith` failed to find a contradiction | The goal is nonlinear, or needs a product of hypotheses | `nlinarith [sq_nonneg (x - y)]` with the square or product the proof uses; or prove the identity with `ring` and finish with `linarith` |
| `rewrite` failed: did not find an occurrence of the pattern | The target is under a binder (a sum, `∀`, `fun`), or an earlier `simp` changed its form | `simp_rw [h]` or `simp only [h]`; print the goal before rewriting |
| `rewrite` failed: motive is not type correct | Another term's type depends on the rewritten expression | `subst h` when `h : a = b` has a variable side; otherwise `simp only [h]` or generalize the dependent term first |
| `dsimp` (or `simp`) made no progress | The step has nothing to do on this goal | Delete it; after `<;>`, wrap it in `try` |
| unsolved goals after `simp` on a finite sum | The sum was not unfolded, or numerals were left | `simp [defs, Fin.sum_univ_succ]`, then `norm_num` |
| failed to compile definition, consider marking it `noncomputable` | A `def` uses real division or another noncomputable operation | Add `noncomputable` |
| unknown tactic | The tactic comes from Mathlib and the file imports only core or `Std` | See the table above; a missing library, not a false goal |

Fix every error a compile reports before compiling again; they are usually
independent, and each compile re-elaborates the whole file. Read the goal
printed with the error before changing the tactic: it shows the mathematical
step that is missing.

## Repair performance with evidence

Measure one suspect declaration or target under comparable conditions. Separate
import loading from statement elaboration, typeclass synthesis, tactics, and
checking. Build wall time includes dependencies and contention.

Apply one intervention and compare: narrow an import, add a type at an ambiguous
expression, isolate a genuine helper, control simplification, or supply explicit
arguments. Keep mathematical content fixed. A carrier change needs a separate
semantic review; an equivalent finite-dimensional topology does not identify
two norm interfaces.

Resource-limit increases may help a justified computation, but do not repair a
wrong induction hypothesis or a false claim. After repeated failures with no
new information, change the route and report the precise remaining obligation.
Preserve dependencies and their compiled artifacts during diagnosis.

For a false mathematical subclaim, use
[counterexample search](../../math-solve/methods/counterexample.md); for a missing
argument, use [proof construction](../../math-prove/methods/construct.md).
For a reproduced defect in the external application, use
[software debugging](../../math-code/methods/debug.md). Failed tactics alone
establish neither a false theorem nor a runtime defect. Keep Lean proof/build
performance diagnosis in [elaboration and regressions](elaboration-and-regressions.md).
