# Explain and repair a failure

Apply the [shared contract](../../math-solve/references/contract.md). Capture
expected behavior, observed behavior, target revision, environment, and a
reproducible input or execution trace. Separate a confirmed requirement from
an inferred expectation. Use [exploration](explore.md) if the requirement itself
is undecided.

## Distinguish causes

Read the failing code, its callers, and the operations that supply its state.
Minimize the input or trace while preserving the failure and its preconditions.
For intermittent failures, retain timing, scheduling, and frequency evidence
rather than treating one unsuccessful reproduction as a repair.

Use [correspondence](../references/correspondence.md) to locate the mismatch:
requirement/model, runtime representation, implementation, or execution
environment. Read [program semantics](../references/program-semantics.md) for
overflow, aliasing, errors, or external calls; [state and concurrency](../references/state-and-concurrency.md)
for ordering and interference; [numerical behavior](../references/numerical-behavior.md)
for rounding and instability. For a performance regression, use
[measurement](../references/measurement.md) and [optimization](optimize.md).

Form competing hypotheses when the cause is uncertain. Choose a distinguishing
prediction or experiment, inspect its result, and update the explanation.
Check the accepted cause as a bug-witness theorem over a model of the failing
code, and the repair as the violated property proved on the repaired model
(see [check the reasoning](../references/correspondence.md#check-the-reasoning)).
Use [counterexample search](../../math-solve/methods/counterexample.md) to test
an invariant and [verification](verify.md) to establish a proposed correction.
A Lean elaboration failure belongs in [formal proof repair](../../math-formalize/references/discovery-and-repair.md);
it is not by itself evidence of a runtime bug.

## Validate the requested repair

When code repair is in scope, fix the cause at the shared implementation point
and check affected callers. Preserve error handling and valid-input behavior.
Retain a regression check that fails on the original and passes on the repair,
then run the affected project's checks. For an intermittent failure, make that
check deterministic (fixed seed or forced schedule) or compare failure rates
over enough runs to detect the original rate. A model-only correction does not repair
external code; re-establish the relevant correspondence.

Return the minimal failure, causal explanation and evidence, repair when
requested, check outcomes, and remaining uncertainty. Label mitigations that
reduce symptoms without establishing the cause. If only diagnosis was requested,
deliver the supported explanation without expanding into implementation.
