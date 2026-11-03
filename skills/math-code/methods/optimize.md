# Improve a defined resource objective

Apply the [shared contract](../../math-solve/references/contract.md). Identify
the objective, workload or input regime, hard constraints, and required behavior.
Use [exploration](explore.md) when these are still undecided. Optimization may
compare proposed designs before code exists; label analytical predictions and
leave execution claims pending.

## Establish the baseline and cost

Read the relevant implementation, callers, configuration, and existing profiles.
Use [measurement](../references/measurement.md) for a reproducible baseline and
to locate the cost worth changing. Define the quantity through
[resource models](../references/resource-models.md): latency, throughput, peak
live memory, allocations, I/O, or another requested metric. Identify budgets
for regressions in other resources.

Inspect [program semantics](../references/program-semantics.md) before changing
representations or operations. Use [state and concurrency](../references/state-and-concurrency.md)
for caching, batching, parallelism, or reordered effects, and
[numerical behavior](../references/numerical-behavior.md) for arithmetic changes.

## Evaluate a transformation

State why the candidate should reduce the selected cost and what would falsify
that hypothesis. Prefer a targeted change over unrelated cleanup. Use
[algorithm design](../../math-algorithms/methods/design.md) for a new construction
and [resource analysis](../../math-algorithms/methods/analyze.md) for abstract
bounds. Use [correspondence](../references/correspondence.md) to connect the
actual old and new implementations to those models.

Establish two independent acceptance claims:

- **Behavior:** the candidate preserves required observations or meets an
  explicitly permitted relaxation. Use [verification](verify.md).
- **Resources:** the candidate improves the selected metric in its stated
  regime, with evidence matched to the claim. Include setup, conversion,
  maintenance, and retained-state costs when they affect that regime.

A smaller asymptotic bound is not a measured speedup. A faster sample is not
a universal bound. When Lean is available, check behavior preservation as an
equivalence or relaxation theorem between models of the original and candidate
through [formalization](../../math-formalize/SKILL.md); keep measurement claims separate.

## Accept, revise, or reject

Compare equivalent workloads and check both correctness and resource regressions.
Report the improvement, crossover or input regime, tradeoffs, commands, and
uncertainty. An inconclusive measurement calls for a narrower claim or better
experiment. If a candidate fails, revise or reject it; a justified negative
result is useful. Preserve existing user work when discarding an experiment.
Claim a global optimum only with an argument covering the stated design space.
