# Measure a software hypothesis

Use for profiling, prototype comparisons, performance regressions, or empirical
optimization claims. Define the question, metric, baseline, workload, and
acceptance criterion before interpreting results. If execution is unavailable,
return a measurement plan and label predictions as unmeasured.

## Make the comparison meaningful

Identify source revisions, build modes, dependencies, hardware/runtime, and
configuration relevant to reproduction. Use the existing project's profiling
and benchmark tools when sufficient. Compare equivalent outputs and workload
semantics; validate correctness before interpreting speed.

Include setup, conversion, index construction, cache maintenance, and I/O when
the intended usage pays those costs. If reporting steady-state results, label
them and report relevant cold-start behavior separately. Keep input sizes,
distributions, query/update ratios, concurrency, and cache state aligned with
the intended claim. A representative workload needs justification, not a name.

Use repeated measurements and an order or interleaving that limits drift when
noise matters. Account for warm-up, JIT compilation, garbage collection,
contention, and instrumentation overhead where relevant. Prevent dead-work
elimination and confirm the benchmark exercises the intended path. Distinguish
end-to-end and component measurements.

## Interpret without expanding scope

Report absolute values, units, comparison statistic, variability, and workload
regime needed to assess the conclusion. Separate spreads per variant do not
establish a difference; use an interval or test on the paired or interleaved
difference itself. Closed-loop load generators can hide queueing delay in tail
latency (coordinated omission). A ratio without its baseline can hide
an irrelevant improvement. Sample percentiles need enough observations for the
claimed tail behavior. Avoid universal or asymptotic claims from finite timings.

For memory, name the measured quantity: allocations, live heap, peak RSS, or
another metric. Sampling can miss peaks. Compare at equivalent lifecycle points,
and include retained caches or concurrent worker state when applicable.

Use [resource models](resource-models.md) to explain observed behavior and
[mathematical experiments](../../math-compute/methods/experiment.md) when a
simulation or statistical argument is needed. If a candidate is slower, noisier,
or exceeds another budget, report that result and revise or reject the candidate.
Preserve raw artifacts when needed for a substantive comparison; ordinary small
checks can be recorded in the response rather than new files.
