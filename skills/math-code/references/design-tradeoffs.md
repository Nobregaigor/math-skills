# Explore designs under constraints

Use when the user asks for the best approach or a feature is not fully specified.
Separate requirements clarification, feasibility analysis, design-space
exploration, and tradeoff analysis; they answer different questions.

## Make the choice explicit

Extract hard constraints, desired behavior, workload, resource budgets, and
preferences from the available spec. Distinguish user requirements from
assumptions introduced for analysis. Examples suggest behavior but rarely
specify the complete input domain. Identify decisions that would change under
a plausible interpretation and ask about those when necessary.

An approach is feasible if it meets the hard constraints. Among feasible
approaches, dominance means no worse on every selected objective and better on
at least one, under the stated regime. Nondominated alternatives can remain
incomparable. A weighted score needs justified scales and weights; avoid
inventing precise priorities from vague preferences.

## Investigate what could change the decision

Compare alternatives by their decisive assumptions rather than an exhaustive
catalog. For each important uncertainty, state a rejection condition and choose
a small proof, counterexample, calculation, or prototype that can test it.
Separate implementation effort and operational burden from machine resources.
Use [resource models](resource-models.md) for predictions and
[measurement](measurement.md) for prototype evidence.

For example, comparing scan-based queries with an index must include index
construction, updates, query frequency, and retained memory. If build cost is
`B`, scan cost `s`, and indexed query cost `q < s`, the simplified break-even
condition is `queries > B / (s-q)`. State the omitted maintenance costs and
verify that this cost model fits the intended workload before choosing.

Return a recommendation conditional on priorities and evidence. If constraints
conflict, expose that conflict. If the decision depends on unknown workload
scale, return a threshold or next experiment. Reserve "best" for the evaluated
alternatives and objective; a global optimum requires broader coverage.
