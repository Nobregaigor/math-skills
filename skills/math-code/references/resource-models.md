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

## Typical rates

Use these only when nothing can be measured. They are typical single-machine
ranges for x86-64 and ARM servers, 2024–2026, and are assumptions, never
measurements. Evaluate a verdict at both ends of a range; measure when the
verdict flips inside it.

| Primitive | Typical range |
| --- | --- |
| Sequential NVMe read or write, one drive | 2–7 GB/s |
| SATA SSD / HDD sequential | 0.4–0.55 GB/s / 0.1–0.25 GB/s |
| Network link | about 90% of the line rate divided by 8 (25 Gbit/s ≈ 2.8–3.1 GB/s) |
| DRAM bandwidth, one socket | 20–100 GB/s |
| gzip/zlib decompress, per core | 0.2–0.5 GB/s of output |
| gzip level 6 compress, per core | 20–60 MB/s of input |
| SHA-256, per core | 0.4–0.6 GB/s software; 1.5–2.5 GB/s with SHA extensions |
| CSV parse, per core | 0.2–1 GB/s in C or vectorized code; 10–50 MB/s with Python's csv module |
| Interpreted per-item loop (Python) | 1–20 million simple operations per second |

A primitive not listed here needs a measurement or a cited source.
