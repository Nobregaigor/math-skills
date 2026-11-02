# Diagnose elaboration cost and preserve regressions

Use for a slow formal development, compiler/library behavior change, or error
minimization. Mathematical statement fidelity remains a separate invariant.
No command below authorizes dependency upgrades, global toolchain changes,
cache deletion, or downloads merely to investigate a proof.

## Separate the expensive stages

Record the actual target, pinned Lean/library revisions, machine conditions,
and whether the run was warm or cold. Compare equivalent runs. Build wall time
includes upstream work, loading, contention, and artifact generation; it is
not an attribution of cost to the displayed proof.

| Dominant work | Focused intervention to test |
| --- | --- |
| Import loading | Narrow the actual consumer import, preserving needed instances and tactics |
| Statement elaboration | Add types, isolate a carrier bridge, or use a definitionally matching abbreviation |
| Typeclass synthesis | Resolve ambiguous types; isolate repeated closed searches only when measured |
| Tactic search | Supply the mathematical step or a controlled theorem application |
| Simplification | Expose one equation or restrict the genuinely expensive simplifier set |
| Large proof checking | Name meaningful intermediate results and inspect generated term growth |

Do not copy empirical time thresholds or speedups from another repository.
A cache recipe that helps one declaration can increase search in another.
An open metavariable goal requires type information; caching closed head classes
does not supply the missing type. Apply one measured intervention at a time.

## Worked diagnosis: a dependent abbreviation

Suppose a function takes a proof argument of a named predicate `Admissible u`,
but a caller states that proof as a large fully unfolded proposition. Repeated
unification may have to recover the same definitional equivalence at a dependent
use site. In a temporary comparison, state the hypothesis as `Admissible u`,
provided that predicate is definitionally the original proposition.

Check three independent facts:

1. The abbreviation expands to exactly the old hypothesis, with the same
   carrier and binders; no mathematical premise changed.
2. An exact-type application still accepts the final theorem.
3. Repeated comparable profiles show the relevant cost decreased, and affected
   consumers did not regress.

The transformation is a candidate optimization, not a guaranteed improvement.
If the cost is actually import loading or an expensive tactic elsewhere, the
same edit can have no useful effect. See
[domain representations](domain-representations.md) before changing a carrier
or norm to simplify elaboration.

## Preserve the actual failure while minimizing

Capture the relevant observable before deleting material: a particular diagnostic,
panic, exit status, generated declaration, or performance characteristic.
For a diagnostic test, Lean's supported guard mechanism can assert the expected
message. Verify the guard on the original reproducer, reduce one dependency or
declaration, and recheck that the same relevant behavior remains.

A smaller file that now fails for an unrelated missing import is not a minimized
reproduction of the original bug. Likewise, a proof that now succeeds because
its conclusion was weakened is a different task. Keep the original reproducer
available until the reduced one is validated.

Existing minimizer tooling can help when already available or explicitly part
of the task. A small project with minimal dependencies may be the right artifact;
complete import inlining is useful only when standalone source is the objective.

## Bisection requires a defined predicate

Verify different behavior at both proposed endpoints before bisecting. Decide
whether “bad” means changed exit status, changed diagnostic text, different
semantics, or a reproducible resource regression. Classify timeout separately
when it does not reliably indicate the same defect.

A library pinned to one compiler need not build under arbitrary intermediate
compilers. Minimize away incompatible dependencies, or compare compatible
project/compiler pairs. Otherwise bisection can find a dependency mismatch
rather than the requested regression.

The result identifies a first changing revision only relative to the tested
range and predicate. It does not establish causation beyond that evidence or
prove the correctness of later versions.

## Finish without broad maintenance side effects

Run the actual target and affected consumers under the original project checks.
Record baseline/variant identities, commands, diagnostics, and measurement scope.
Restore temporary experiments; retain a small regression only when it captures
meaningful behavior. Preserve expensive dependency caches and existing pins.

For assumptions and replay, use
[dependency auditing](proof-dependencies-and-audit.md). For a remaining
mathematical obligation, return to proof construction rather than increasing
resource allowances to conceal a changed statement.

## Source trail

Original synthesis using `LeanAutoformalizationSkills-main`:
`skills/lean-elaboration/SKILL.md`,
`skills/lean-learnings/references/Lean4_EuclideanSpace_Elaboration_Guide.md`;
and `skills-main`: `skills/lean-mwe/SKILL.md`,
`skills/lean-bisect/SKILL.md`, `skills/mathlib-build/SKILL.md`.
The sources disagree on some universal instance-cache placement rules; this
guide retains local measured experiments rather than endorsing either rule
as a portable guarantee.
