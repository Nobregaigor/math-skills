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

When a proof splits into helper lemmas, gate the split before proving them.
[Decomposition](../../math-solve/methods/decompose.md) says when and where to
cut and has a compiled example of these gates:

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

## Iterate cheaply

Compiles are the unit of cost: each one loads the imports and re-elaborates
the whole file, and each failed one adds its output to the context. Spend
them deliberately.

1. **Statements first.** Write every definition and every theorem statement
   with a `sorry` body and compile once. This surfaces wrong names, missing
   `noncomputable`, type mismatches, and statements that do not say what was
   intended before any proof effort is spent on them. Compare the statements
   with the claim list now, not after the proofs exist.
2. **Search before guessing.** For a lemma you believe exists, put
   `example : <statement> := by exact?` or `#check @Candidate.name` in the file
   and read the reply in the same compile. A guessed name costs a compile when
   it is wrong.
3. **Start from the claim's shape.** Take the closest script in
   [proof patterns](../references/proof-patterns.md) and adapt it.
4. **Fill proofs in dependency order, several per compile.** Leave the
   remaining bodies as `sorry` so the file keeps compiling and each error
   belongs to a proof just written.
5. **Fix all reported errors before recompiling,** using the
   [recurring-error table](../references/discovery-and-repair.md#repair-the-errors-that-recur).
6. **Freeze finished work.** When a block of definitions and lemmas compiles
   and later proofs are slow, move it to its own file, compile it once, and
   import it from the working file. In a Lake project make it a module and
   `lake build` it. Standalone:
   `lean -o Proved.olean Proved.lean`, then
   `LEAN_PATH=".:$LEAN_PATH" lean Work.lean` with `import Proved`.
7. **Stop on repetition.** After two failed repairs of the same goal by the
   same approach, change the approach: a different tactic family, a helper
   lemma, a different statement of the same fact, or the informal proof's own
   steps as `have` lines. After a third distinct approach fails, record the
   claim as attempted and blocked, with the goal Lean printed, and move on.
   The remaining claims are still owed.

If a file needs only a few tactics, importing those modules instead of all of
Mathlib shortens every compile; do this only when the needed imports are
already known. Time one compile with the shell's `time` before optimizing
anything.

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
| A proof script for a known claim shape (finite sum, identity, inequality, sharp bound) | [Proof patterns](../references/proof-patterns.md) |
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
the project's trust policy. Then run every check in
[a passing compile is not the claim](../references/statement-and-trust.md#a-passing-compile-is-not-the-claim):
vacuity, junk values, a refuted neighbor of each headline theorem, a blind
reading of the statements, an independent confirmation of the conclusion, and
the bundled scan. For generated or custom metaprogramming, use the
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
