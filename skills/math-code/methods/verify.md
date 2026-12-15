# Verify software behavior or a result

Apply the [shared contract](../../math-solve/references/contract.md). Identify
whether the target is a proposed design, an implementation over an input domain,
or one answer for one input. These have different completion conditions.

## State the property independently

Define permitted inputs, preconditions, outputs, relevant state changes, errors,
and termination requirements. Check that the specification excludes obvious
wrong behavior: sorting requires order and multiplicity preservation, while
optimality requires feasibility and a matching bound. Use
[program semantics](../references/program-semantics.md) to interpret the actual
operations and [correspondence](../references/correspondence.md) to select how
evidence reaches the target.

## Establish the selected obligations

For an implementation, connect its representation and operations to the model.
Use [algorithm verification](../../math-algorithms/methods/verify.md) for
invariants, coverage, and termination, [state and concurrency](../references/state-and-concurrency.md)
for transitions and interference, and [numerical behavior](../references/numerical-behavior.md)
for approximation or rounding. A resource bound also needs a
[resource model](../references/resource-models.md).

For a property that spans several functions, modules, or components,
[decompose with contracts](../references/correspondence.md#decompose-with-contracts)
and verify each part against its own contract.

For an individual result, use [certificates](../../math-algorithms/references/certificates.md).
Establish acceptance soundness and bind the exact input, answer, and certificate
through parsing and checking. A successful case does not establish producer
correctness, discovery completeness, or termination. Rejection concerns the
submitted candidate; timeout and malformed data have their own outcomes.

Use [proof construction](../../math-prove/methods/construct.md) for a missing
argument. Check the property through [formalization](../../math-formalize/SKILL.md)
when Lean is available and [effort triage](../../math-solve/references/contract.md#effort-triage)
calls for it, and show it fails on a model that omits the guarded
behavior (see [check the reasoning](../references/correspondence.md#check-the-reasoning)). Preserve source identity when handing a translated model to a
prover. A checked model theorem leaves translation and integration assumptions
visible. A failed proof attempt alone does not refute the property.

## Check coverage and report

Use tests to attack representation boundaries and wiring, including cases
suggested by assumptions. Differential agreement is bounded evidence unless a
general correspondence is established. A concrete violation can establish a
refutation after its premises and execution are checked; use [debugging](debug.md)
for its cause and repair.

Report each established property, quantifier scope, checked target, evidence
status, assumptions, and unresolved connection. A proposed design can pass
model verification while implementation correspondence remains pending.
