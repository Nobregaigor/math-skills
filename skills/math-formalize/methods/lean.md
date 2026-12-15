# Lean adapter

Use this method for Lean work selected by [math-formalize](../SKILL.md).
The shared claim contract is [contract.md](../../math-solve/references/contract.md);
read it only if it is not already loaded. All relative paths resolve from the
file containing the link, independently of the shell's working directory.

## Establish the environment and target

Read project instructions, `lean-toolchain`, Lake configuration, dependency
manifest, the target file, and its callers. Use the project's pinned environment
and build commands. Distinguish Lean's bundled libraries from Mathlib and from
project-owned declarations. Record the actual tool versions used.

State the exact mathematical claim before choosing tactics: carrier, operations,
quantifiers, premises, conclusion, endpoint conventions, and permitted witness
or constant dependencies. For a source translation, pin the source revision and
location. Preserve its mathematical strength through proof repair.

Read [statement and trust](../references/statement-and-trust.md) when translating a
source, auditing a claimed result, or accepting externally produced data.

If Lean or a required dependency is unavailable, follow the
[tool check](../../math-solve/references/tools.md); if it stays unavailable, retain the statement and
informal argument, identify the missing check, and report formal validation as
unperformed. Installation, toolchain changes, dependency updates, and cache
deletion require their own task justification and existing authorization.

For an algorithmic invariant or termination argument, use
[algorithm verification](../../math-algorithms/methods/verify.md); for a missing
mathematical deduction, use [proof construction](../../math-prove/methods/construct.md).
Bring the argument back here for checking. If source/model correspondence is
uncertain, establish it through [software verification](../../math-code/methods/verify.md)
before presenting a model theorem as coverage of external code.

## Discover and prove

Search the current project and installed dependency sources by declaration
shape, namespace, and related concepts before adding a definition or lemma.
Inspect each candidate's actual type and imports in the pinned environment.
Online hits are discovery leads until checked locally.

Translate the mathematical step first, then choose the proof move. Introduce
inputs, construct witnesses, expose a useful equation, select an induction
object, or prove a semantic helper. Match induction hypotheses to recursive
states; generalize changing accumulators and indices when necessary.

When a proof splits into helper lemmas, gate the split before proving them:

1. **Entailment:** state the lemmas with `sorry` bodies and prove the parent
   from them first; the parent proof should use each lemma.
2. **Plausibility:** test each lemma on small closed instances with `#eval` or
   `decide` (or the project's existing property-testing tool, such as
   Plausible when it is already a dependency). A false lemma can entail the
   parent while making the remaining work impossible.
3. **Progress:** each lemma is strictly easier than the parent: fewer
   quantifiers or operators, a smaller program fragment, or a known result.
   A lemma that restates the target in other words moves the difficulty
   without reducing it.

A residual `sorry` described as an established result is an unverified
literature dependency; check it through
[literature search](../../math-solve/methods/literature.md) or keep it open.

Use [discovery and repair](../references/discovery-and-repair.md) for failed
elaboration, missing lemmas, automation, or slow proofs. Use
[project structure](../references/project-structure.md) when definitions, public
declarations, imports, or multiple files must change.

For a specific deeper obligation, select one focused reference directly:

| Obligation | Reference |
| --- | --- |
| Norms, function spaces, quotients, measure or matrix carriers | [Domain representations](../references/domain-representations.md) |
| Source-facing dependency graph, exact type, hidden assumptions, trust guard | [Dependencies and audit](../references/proof-dependencies-and-audit.md) |
| Profiled elaboration cost, diagnostic minimization, version regression | [Elaboration and regressions](../references/elaboration-and-regressions.md) |

Keep every unproved obligation visible. A conditional helper establishes its
conditional statement; it cannot replace the requested unconditional result.
Temporary holes are development artifacts only under the project's draft
policy and never count as checked completion.

## Check the actual deliverable

Use the narrowest project check covering the change, then explicitly check the
target source file. A default build can omit an unimported file. In an ordinary
Lake project, adapt these commands to the actual file and module:

```bash
lake env lean --version
lake lean path/to/Target.lean
lake build Project.Target
```

`lake lean` builds the file's imports and then checks it. `lake env lean`
checks it without rebuilding imported modules, so build changed imports (or
the target) first when using that form. Under elan, any of these downloads the
project's pinned toolchain if it is not installed; see the
[tool check](../../math-solve/references/tools.md). A `sorry` is a warning,
not an error: the command exits 0 and the build succeeds, so read the
diagnostics, not only the exit status. For a standalone bundled-library file, invoke the selected Lean compiler
directly. Use project instructions when they provide guarded commands. Read
exit status and diagnostics; later editor output does not repair earlier errors.
Resolve errors, proof holes, and invalid declarations. Explain material warnings
and any checks that project policy still requires.

Review the final statement independently of its proof. For important exports,
compile an application at the intended exact type and inspect `#print axioms`
in a temporary audit file or dedicated audit target. Compare dependencies with
the project's trust policy. Apply the
[vacuity check](../references/statement-and-trust.md#check-for-vacuity) when
its conditions hold. For generated or custom metaprogramming, use the
project's kernel-replay or independent-checking procedure when the assurance
claim requires it; axiom output alone is not that procedure.

If an exported definition, instance, import, or statement changed, check its
affected consumers. Proving an algorithm's pure model does not by itself verify
an external parser, native runtime, or a different implementation.

## Certificate example

[Certificate.lean](../assets/Certificate.lean) is a self-contained `import Std`
example: an integer linear equation, an executable checker, acceptance
soundness, and accepted/rejected probes. It demonstrates checking a proposed
witness without verifying the search that found it. Copy or adapt it only when
that pattern serves the task. It is not Mathlib validation or a general solver.

## Return evidence

Report the exact exports and their mathematical meaning, toolchain and
dependency identity, checked files/targets and commands, diagnostic outcome,
axiom/trust observations, and open obligations. Label a proof checked only after
the relevant commands succeed. Preserve the distinction between a checked
statement, its correspondence to the source, and the scope of the implementation
or certificate theorem.
For the remaining source or execution connection, return to
[software verification](../../math-code/methods/verify.md); for resource
improvements, return the exact cost theorem to
[software optimization](../../math-code/methods/optimize.md).
