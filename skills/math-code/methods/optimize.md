# Improve a defined resource objective

Apply the [shared contract](../../math-solve/references/contract.md). Identify
the objective, workload or input regime, hard constraints, and required behavior.
Use [exploration](explore.md) when these are still undecided. Optimization may
compare proposed designs before code exists; label analytical predictions and
leave execution claims pending.

## Establish the baseline and cost

With existing code, read the relevant implementation, callers, configuration,
and existing profiles. Use [measurement](../references/measurement.md) for a
reproducible baseline and to locate the cost worth changing.

From scratch, the baseline is the simplest correct reference (see
[build a clear reference first](../../math-algorithms/methods/design.md#build-a-clear-reference-first)),
costed analytically, never your own first optimized draft. Keep the reference
as the behavior oracle: implement it exactly (see the executable reference
model in [correspondence](../references/correspondence.md#select-an-approach))
and diff the optimized output against it on small arbitrary inputs, including
duplicates, empty input, and ties. Counts known by construction are not a
reference: they test only the inputs the author thought of.

In both cases, estimate a floor for the stated regime before choosing a
design: the larger of the I/O floor (reading the input, writing the output,
passes at storage or memory bandwidth) and the compute floor (parsing,
decompression, or other per-byte work at a realistic rate on the available
cores), or a known lower bound or hardness result (see
[resource analysis](../../math-algorithms/methods/analyze.md#bound-the-target-first)).
The gap between baseline and floor sets the effort tier: a small gap means
the simple version is the answer; a large one calls for a wide spread.

Define the quantity through
[resource models](../references/resource-models.md): latency, throughput, peak
live memory, allocations, I/O, or another requested metric. Identify budgets
for regressions in other resources.

Inspect [program semantics](../references/program-semantics.md) before changing
representations or operations. Use [state and concurrency](../references/state-and-concurrency.md)
for caching, batching, parallelism, or reordered effects, and
[numerical behavior](../references/numerical-behavior.md) for arithmetic changes.

## Spread the candidates across levels

Before writing or tuning code, write a
[candidate spread](../../math-solve/references/contract.md#candidate-spread)
whose candidates cover distinct levels, at least one from each level that applies:

- **Constant factor:** tighter loops, cheaper operations, better locality.
- **Algorithmic:** a lower complexity class or a better data structure.
- **Reformulation:** avoid the work, make it incremental, precompute, change
  the representation, or approximate within a permitted tolerance.
- **System:** batching, caching, I/O shape, parallelism, or moving the work.

Collapse here usually looks like micro-tuning the existing loop or, from
scratch, polishing the first design that came to mind. Estimate each
candidate's cost against the floor and select with the contract's gate,
simplicity, then payoff order; a reformulation that removes the hot path
outranks a faster version of it, and a simple design near the floor outranks
an intricate one. Report the floor, the chosen design's ratio to it, and the spread
with the chosen candidate and why the others lost; when one candidate clearly
dominates, a line naming the others and why they lose is enough.

## Evaluate a transformation

State why the candidate should reduce the selected cost and what would falsify
that hypothesis. Keep the change free of unrelated cleanup; an ambitious change
is fine when its gain justifies it. Use
[algorithm design](../../math-algorithms/methods/design.md) for a new construction
and [resource analysis](../../math-algorithms/methods/analyze.md) for abstract
bounds. Use [correspondence](../references/correspondence.md) to connect the
actual old (or reference) and new implementations to those models.

Establish two independent acceptance claims:

- **Behavior:** the candidate preserves required observations (of the
  original code, or of the reference when starting from scratch) or meets an
  explicitly permitted relaxation. Use [verification](verify.md).
- **Resources:** the candidate improves the selected metric in its stated
  regime, with evidence matched to the claim. Include setup, conversion,
  maintenance, and retained-state costs when they affect that regime.

A smaller asymptotic bound is not a measured speedup. A faster sample is not
a universal bound. When Lean is available and triage calls for it, check behavior preservation as an
equivalence or relaxation theorem between models of the original and candidate
through [formalization](../../math-formalize/SKILL.md); keep measurement claims separate.

## Accept, revise, or reject

Compare equivalent workloads and check both correctness and resource regressions.
Report the improvement, crossover or input regime, tradeoffs, commands, and
uncertainty. An inconclusive measurement calls for a narrower claim or better
experiment. If a candidate fails, revise or reject it; a justified negative
result is useful. Preserve existing user work when discarding an experiment.
Claim a global optimum only with an argument covering the stated design space.
