# Explore a software design

Use when requirements, candidate designs, or evaluation criteria are still
being developed. Apply the [shared contract](../../math-solve/references/contract.md).
Start from the supplied prose, examples, tickets, interfaces, and existing
code; a formal specification is an outcome when useful, not a prerequisite.

## Find the decision

Separate explicit requirements, inferred assumptions, preferences, and open
questions. Establish observable behavior, hard constraints, and priorities.
Ask about ambiguity that changes the decision; otherwise proceed under a
labeled interpretation. Use [design tradeoffs](../references/design-tradeoffs.md)
to distinguish feasibility, competing objectives, and uncertain estimates.

Read [program semantics](../references/program-semantics.md) when existing
interfaces or runtime behavior constrain the design. For a stateful feature,
use [state and concurrency](../references/state-and-concurrency.md); for
approximate arithmetic, use [numerical behavior](../references/numerical-behavior.md).

## Resolve the consequential uncertainty

Generate alternatives with a
[candidate spread](../../math-solve/references/contract.md#candidate-spread),
including at least one that changes the problem framing rather than only the
implementation. Compare them at the detail needed for the decision. State
what observation or argument would reject each candidate. Select the cheapest
useful evidence: a counterexample, calculation, proof, simulation, or small
prototype. A prototype should answer a named question and have a stopping
condition; implementing the whole feature is a separate deliverable unless
requested. Preserve existing user code and distinguish disposable artifacts.

Use [algorithm design](../../math-algorithms/methods/design.md) for a missing
construction, [formulation](../../math-solve/methods/formulate.md) for a
mathematical ambiguity, and [experiments](../../math-compute/methods/experiment.md)
for mathematical computations. Use [resource models](../references/resource-models.md)
for predicted costs and [measurement](../references/measurement.md) for
prototype comparisons. Call [verification](verify.md) for a candidate's
critical property, or [optimization](optimize.md) once its objective is fixed.
When the request states a performance target or asks for speed, memory, or
scale, take the baseline, floor, and level spread from
[optimization](optimize.md#establish-the-baseline-and-cost) before choosing a design.

## Make a conditional choice

Use [correspondence](../references/correspondence.md) to state which requirements
the model represents and what future implementation must realize. When Lean
is available and triage calls for it, check the candidate's critical invariant on its model, and refute
it on a rejected alternative when that separates them. A model theorem supports
the design; it does not verify unwritten code.

Return the recommended approach, decisive alternatives and tradeoffs,
supporting evidence, unresolved assumptions, and next implementation checks.
If evidence does not select one approach, give the decision boundary or the
smallest further investigation that could resolve it. A design can be
infeasible under the current requirements; report the conflicting constraints
before proposing an explicitly labeled relaxation.
