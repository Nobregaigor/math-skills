# Design the construction

Use when choosing an algorithm, representation, or state decomposition.
Apply the [shared contract](../../math-solve/references/contract.md).

## Fix the problem before choosing a technique

Specify finite versus infinite inputs, encoding, access model, allowed
operations, and output. Distinguish decision, witness search, optimization,
counting, enumeration, and approximation; transformations between these
tasks require their own argument.

If the feature's requirements, system constraints, or candidate architectures
are still being chosen, use [software exploration](../../math-code/methods/explore.md).
Return here for the selected construction's mathematical design. An abstract
algorithm comparison does not settle integration effort or workload priorities.

State assumptions that determine correctness: edge weight signs, comparison
laws, oracle reliability, update order, arithmetic exactness, and adversarial
or stochastic input. The same pseudocode can solve different problems under
different interpretations of these choices.

## Turn the size regime into a budget

Before comparing techniques, write the largest stated input size and the
operation count it allows, using a measured rate or the
[typical rates](../../math-code/references/resource-models.md#typical-rates).
At `n = 10^5`, a quadratic method performs `10^10` basic steps, tens of
seconds compiled and far longer interpreted, while `n log n` is under
`2 * 10^6`. If the simplest correct method fits the budget with room to spare,
it is the answer; a cleverer one adds proof and maintenance cost for nothing.
If no size is stated, ask or state the assumed range.

Check the language's standard library and the project's dependencies for the
operation before designing one: sorting, heaps, binary search, hash and
ordered maps, graph routines. Read the documented contract of the routine
actually called (stability, worst case versus expected case, ordering of
equal keys, mutation of the input) and cite it as the guarantee. Write a new
implementation only when no available one meets the requirement, and say which
requirement it misses.

## Build a clear reference first

For a nontrivial optimized method, find a simple specification or exhaustive
construction against which it can be reasoned about. This is a proof model,
not a requirement to run infeasible exhaustive searches. It also serves as the
test oracle for the optimized method. When a cost target is given, estimate
the floor through [resource analysis](analyze.md#bound-the-target-first)
before choosing among candidates.

Unless the task is Routine, choose the pattern from a
[candidate spread](../../math-solve/references/contract.md#candidate-spread)
over [design and cost patterns](../references/patterns.md), including a tail
candidate such as a reduction, a change of representation, or relaxing the
output to an approximation the task permits. If the chosen route fails, record
why and take the next candidate.
For a substantive construction, select its focused reference directly:

| Construction | Reference |
| --- | --- |
| Flow, cuts, matching, and shortest-path certificates | [Graph optimization](../references/graph-optimization.md) |
| State sufficiency, interval/subset recurrences, reconstruction | [Dynamic programming](../references/dynamic-programming.md) |
| Exchange arguments, data structures, amortized accounting | [Greedy and amortized methods](../references/greedy-amortized.md) |
| Algebraic arithmetic and exact algebraic constructions | [Algebraic algorithms](../references/algebraic-algorithms.md) |
| Planar orientation, hulls, and degeneracy | [Geometric algorithms](../references/geometric-algorithms.md) |
| Rational convex-support reduction in arbitrary dimension | [Discrete geometry](../../math-prove/references/geometry-discrete.md) |
| Relaxation, rounding, randomized and online guarantees | [Approximation and randomization](../references/approximation-randomization.md) |
| Encodings, hardness, parameterized and counting tasks | [Complexity and reductions](../references/complexity-reductions.md) |

Write the state's mathematical meaning before its transitions. Explain why
the retained state contains all information future decisions need.

For every transition establish that legal state remains legal and the
mathematical meaning is preserved. State a well-founded decrease or another
termination argument. Fuel is appropriate when bounded work is part of the
task; it adds an exhaustion outcome rather than proving unrestricted completion.

## Prove the decisive property early

For dynamic programming, prove recurrence coverage and optimal substructure.
For greedy methods, prove the exchange or cut lemma. For pruning, prove that
discarded states cannot hide a required answer. For approximation, identify
the comparison with the optimum and the approximation convention.

Attack these properties with small counterexamples before writing large
amounts of code. A faster implementation of an invalid recurrence does not
repair the missing argument.

Choose a representation whose established library operations support the
proof. When changing representations, define the interpretation map and
prove that transitions respect it. Do not infer functional correctness from
memory safety or from matching type signatures.

## Hand off a complete construction

Provide pseudocode precise enough to settle base cases, ties, failure,
mutation order, and returned witnesses. Continue with
[verification](verify.md) and [analysis](analyze.md) for the guarantees requested.
If no efficient solution is justified, preserve the correct baseline and
state the unresolved improvement rather than claiming an unsupported bound.
Before the construction becomes code, read
[implementation hazards](../references/implementation-hazards.md) for the
places where real operations differ from the pseudocode's.
For implementing a representation in the user's language, use
[software verification](../../math-code/methods/verify.md) to connect source
semantics to this construction. For a proposed implementation speed or memory
improvement, use [software optimization](../../math-code/methods/optimize.md)
with the baseline and cost assumptions, then return its evidence to the caller.
