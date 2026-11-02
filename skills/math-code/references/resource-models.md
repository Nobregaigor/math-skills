# Connect costs to resources

Use for analytical performance claims and optimization objectives. Define input
size from the encoding, relevant workload parameters, and the charged quantity.
Use [algorithm analysis](../../math-algorithms/methods/analyze.md) for recurrence,
amortized, randomized, and asymptotic arguments.

## Select the quantity

| Quantity | Distinction to preserve |
| --- | --- |
| Work | Comparisons, bit operations, arithmetic, allocations, requests, and bytes moved are different costs |
| Time | Latency, throughput, CPU time, and wall time need distinct claims |
| Space | Auxiliary space, output size, stack, peak live storage, and process resident memory differ |
| Allocation | Total allocated bytes/count can decrease while retained or peak memory increases |
| Service use | Request count, transferred bytes, contention, and external charges may trade off |

Include preprocessing, conversions, updates, maintenance, and cleanup if the
selected regime pays for them. Numeric bit lengths and intermediate expression
growth can invalidate unit-cost arithmetic estimates. Specify worst-case,
amortized, expected, or workload-specific scope; randomness assumptions belong
to expected hash-table or probabilistic claims.

## Compare on a common domain

Establish costs for baseline and candidate under compatible assumptions.
Two upper bounds alone do not prove that the candidate actually uses fewer
operations: a loose baseline upper bound is not a baseline lower bound. A lower
asymptotic upper-bound class can still be reported precisely as such.
For pointwise dominance, compare actual modeled costs or sufficient matching
bounds. Include constants and crossover regimes when they affect the decision.

For memory, model object size, sharing, ownership/liveness, allocator or garbage
collector behavior at the level the claim requires. An abstract live-storage
bound needs a further connection before it becomes an RSS bound. Caching and
parallelism often move costs between resources; report the tradeoff rather
than an unqualified improvement.

Use [correspondence](correspondence.md) to justify that charged operations and
lifetimes match the implementation. Use [measurement](measurement.md) to test
whether the modeled reduction affects the requested runtime metric. A cost
proof and an empirical improvement are independent evidence.
