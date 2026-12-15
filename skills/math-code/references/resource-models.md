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

## Floors and feasibility verdicts

Estimate the floor before listing candidates: the least any correct method
pays in the stated regime (see
[resource analysis](../../math-algorithms/methods/analyze.md#bound-the-target-first)).
List every stage the data passes through (network, disk read, decompress,
parse, compute such as hashing, compress, write), compute each stage's time at
its rate and available parallelism, and take the largest: that stage binds.
Give every stage a number: a measured rate, a [typical range](#typical-rates),
or, for a stage nothing bounds, two thresholds stated as conditions. Its
binding threshold is the rate of the next-slowest known stage; its feasibility
threshold is the rate the deadline requires. For example, copying 10.8 TB
from a source of unknown speed over a 2 GB/s link: "link-bound at 1.5 h if the
source serves at least 2 GB/s; fits a 4 h window if it serves at least
0.75 GB/s; infeasible below that." A floor left symbolic, such as "N divided by
SSD bandwidth", is missing.

Cost each candidate with its own implementation's processing rate (a
per-token interpreted loop, a parser, a decompressor) and against every hard
limit, including memory, scratch space, and passes over the data. Report the
binding resource and the chosen design's ratio to the floor with both figures
and units, for example "compute-bound at about 40 MB/s per core across 12
cores; I/O floor 1.2 TB at 2 GB/s."

When a rate is unknown and commands can run, measure it yourself; do not
defer a benchmark that takes under about a minute (for example a library's
built-in benchmark, or timing the actual tool, codec, or parser on a generated
sample). Report it as Observed on this machine and sample, and say
whether real data could differ. When no figure exists for the stated hardware,
a rate measured here is a valid stand-in: flag it, then use it. If nothing can
be run, take a typical range as a stated assumption; never use a remembered
figure without a source.

Aggregate rate = per-stream rate times independent streams. Only the
parallel part scales: if a fraction `f` of the single-stream time is serial
(setup, a shared lock, a final merge), `p` streams give a speedup of at most
`1/(f + (1-f)/p)`, which never exceeds `1/f`. Streams that share one binding
resource, such as one disk or one memory bus, are not independent. When the stream
count is unknown (it depends on file sizes), evaluate both ends, one stream and
all cores; if the verdict holds at both, commit to it, conditional on that.

A required-rate budget alone settles nothing: for a deadline or capacity
question, give a break-even verdict. Compute the required rate R (work divided
by cores and time) and compare it with the measured rate, or with both ends of
the assumed range. If the verdict is the same at both ends, commit to it,
conditional on the range. If it flips within the range, the verdict is
"measure X first", naming that measurement and R.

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
| AES-GCM, per core | 1–5 GB/s with hardware AES instructions |
| JSON parse, per core | 0.5–3 GB/s with a SIMD parser; 20–100 MB/s with Python's json module |
| Interpreted per-item loop (Python) | 1–20 million simple operations per second |
| Compiled per-item loop, in-cache data, per core | 0.1–1 billion simple operations per second |
| Random access to data larger than cache | 5–20 million accesses per second per core |

A primitive not listed here needs a measurement or a cited source.
