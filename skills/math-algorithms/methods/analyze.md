# Analyze resources and guarantees

Use for complexity, lower bounds, approximation, randomized performance,
parameterized analysis, and online guarantees. Apply the
[shared contract](../../math-solve/references/contract.md).

## Name the model

Define input size from the encoding. Include numeric bit lengths, precision,
output size, and parameters that the running time depends on. State whether
arithmetic, comparisons, oracle calls, memory words, or bit operations are
being charged. A constant-cost algebraic operation may hide expensive arithmetic.

Separate worst-case, average-case, expected, amortized, and high-probability
claims. Identify preprocessing, queries, updates, and memory separately when
they matter to the request.

## Bound the target first

When a cost target or optimization objective is given before a construction
exists, estimate the floor any correct method must pay in the named model:
reading the input, producing the output, passes over data that does not fit
in memory, bandwidth, processing work at a realistic rate, or a known query,
communication, or hardness bound (see
[prove limits in the right direction](#prove-limits-in-the-right-direction);
for software stages, [floors and verdicts](../../math-code/references/resource-models.md#floors-and-feasibility-verdicts)).
A rough floor with its model stated is enough to compare candidates. If the
simplest correct method already meets it within the requested tolerance,
report that and stop; a large gap is the reason to search widely.

## Derive the bound from the construction

Count the actual states and transitions, including per-transition work and
representation costs. Solve the recurrence with valid base cases. Account
for intermediate expression growth, not only final output size.

For amortized bounds, show how the potential or accounting argument pays for
each operation, with a justified initial and final potential. An individual
operation can still be expensive.

For randomized algorithms, distinguish correctness probability from running
time probability. Specify independence, the source of randomness, and the
adversary model. Las Vegas and Monte Carlo guarantees answer different questions.
Concentration or amplification requires its stated dependence assumptions.

For approximation, define the optimum, feasible domain, objective signs, and
multiplicative versus additive error. A multiplicative ratio may be undefined
or misleading when the optimum is zero or the objective can be negative.
Handle that regime explicitly.

For online algorithms, state what the comparator knows and whether the
adversary observes the algorithm's random choices. For parameterized bounds,
show which input facts are parameters rather than hiding them as constants.

Consult [design and cost patterns](../references/patterns.md) when the analysis
depends on a particular algorithm family.
Use [complexity and reductions](../references/complexity-reductions.md) for
encoding-aware hardness, and
[approximation/randomization](../references/approximation-randomization.md)
for quantitative randomized and approximation constructions. These are direct
reference leaves; read only the branch needed by the bound.

## Prove limits in the right direction

A reduction from a known hard problem A to the target B transfers that
hardness to B only after correctness and resource preservation are proved.
State the decision, optimization, approximation, or parameterized notion
of reduction actually used. Conditional hardness retains its assumption.

Comparison, query, streaming, communication, and information-theoretic lower
bounds hold in their named models. They do not automatically constrain an
algorithm using stronger operations or different access to inputs.

Check whether a dynamic program is polynomial in the numeric value of an
input rather than its encoded length. That is a pseudopolynomial bound;
it does not by itself establish polynomial-time solvability.

## Report the established guarantee

Give the formula, regime, cost model, and argument. Evaluate the formula at
the largest stated input size, in operations and in bytes, so the bound reads
as a number the user can compare with a budget. Benchmarks can assess
constant factors and implementation behavior; they do not prove asymptotic
bounds. A [scaling check](../references/implementation-hazards.md#test-what-the-proof-does-not-cover)
at doubled sizes can expose an implementation that misses its claimed bound. Use [experiments](../../math-compute/methods/experiment.md) for them.
Use [proof construction](../../math-prove/methods/construct.md) for a missing
analytic or combinatorial lemma, then return to this method.
For profiling, source-to-cost correspondence, or validating an implementation
improvement, use [software optimization](../../math-code/methods/optimize.md).
