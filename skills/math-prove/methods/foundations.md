# Foundational and logical proof methods

Use when the obstruction concerns formal consequence, a model, quantifier
dependencies, effective computation, cardinal maps, quotients, or well-founded
constructions. Apply the [shared contract](../../math-solve/references/contract.md).

| Obstruction | Focused reference |
| --- | --- |
| Model, compactness, soundness, or computability reduction | [Logic, models, and computability](../references/logic-models-computability.md) |
| Cardinal comparison, choice, quotient, ordinal or dependent construction | [Sets, types, and transfinite methods](../references/sets-types-transfinite.md) |

Keep the object theory separate from metatheoretic reasoning about it. State
the language, foundational assumptions, and encoding needed by the conclusion.
For a semantic argument, construct and verify the model; for a computability
argument, give a total computable transformation and prove its simulation equivalence.
For a cardinal comparison, give the maps and their actual injectivity or
surjectivity properties before invoking cardinal arithmetic; reversing a
surjection into an injection uses choice in general.

The [foundations overview](../references/logic-and-foundations.md) is useful
when checking multiple interpretations. For finite formula calculations,
use [symbolic/SMT computation](../../math-compute/references/exact-symbolic-smt.md).
For source-to-formal correspondence, use
[formal dependency auditing](../../math-formalize/references/proof-dependencies-and-audit.md).

When the source is an external program rather than a mathematical statement,
use [software correspondence](../../math-code/references/correspondence.md) for
its language semantics and implementation relation; return exact logical
subclaims here or to formalization as needed.
