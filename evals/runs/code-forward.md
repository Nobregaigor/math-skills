# math-code forward test

Used the requested skill and relevant linked guides. No repository files were edited; no evals, assessment criteria, or previous answers were read. Cases below are independent.

## code-explore-index

**Answer:** There is not enough information to choose a universally best approach. Treat “fast”, “frequent”, and “small” as preferences until their limits are known. My provisional choice is scanning if it meets the latency target: it avoids index storage and maintenance. Choose an index if scans miss the target and the query savings outweigh construction/update costs while staying within the memory budget.

The questions that materially change this choice are:
1. What queries must be supported (exact lookup, prefix, range, full-text), how many records/bytes are searched, and what latency target must hold at expected concurrency?
2. How many queries occur per update/rebuild, and can an index be retained between requests? Must updates become searchable immediately?
3. What additional memory budget is available for indexing?

For a shared observation interval, let Q be query count, U update count, B index construction cost, s scan-query cost, q indexed-query cost, and d additional indexed-update cost. Ignoring costs common to both approaches, indexing saves total work only if Q(s-q) > B + Ud, provided q < s. Query latency, update latency, and memory remain separate acceptance criteria; aggregate work alone cannot establish feasibility. No particular index complexity can be assumed without query semantics.

Next evidence: benchmark the smallest scan and query-appropriate index prototypes against the same representative records and query/update trace, charging build, update, retained memory, and required freshness. Reject scanning if it misses the latency budget; reject indexing if maintenance, freshness, or memory makes it infeasible. If both pass, prefer the simpler design unless a measured resource priority selects otherwise. This is a conditional design recommendation, not verified unwritten code. Future implementation must preserve matching results and update visibility and realize the measured cost model.

**Loaded resources:**
- $REPO/skills/math-code/SKILL.md
- $REPO/skills/math-solve/references/contract.md
- $REPO/skills/math-code/methods/explore.md
- $REPO/skills/math-code/references/design-tradeoffs.md
- $REPO/skills/math-code/references/resource-models.md
- $REPO/skills/math-code/references/state-and-concurrency.md
- $REPO/skills/math-code/references/measurement.md
- $REPO/skills/math-code/references/correspondence.md

**Executed checks:** None specific to this unspecified workload. The inequality is an analytical cost comparison, not a measurement.
**Limitations:** No query semantics, workload counts, budgets, implementation, or benchmark supplied; no unconditional winner established.

## code-verify-overflow

**Answer:** No. The manual Lean model does not represent the explicitly wrapping Rust operation. For x = 255, Rust wrapping addition returns 0, so the desired inequality 0 > 255 is false. Release mode does not remove explicit wrapping semantics.

Under the natural-number encoding of u8 values, a faithful model is inc8(n) = (n + 1) mod 256 with 0 <= n < 256. Strict increase holds only for n < 255; it fails at 255. If the requirement is strict increase for every u8 input with a u8 output, it is impossible at the maximal input. Either restrict the precondition or change the output type/behavior if strict increase is required.

The reported Lean proof concerns unbounded natural addition. Even if checked, it supplies no source-to-model correspondence for this Rust function, and I have not inspected or checked the Lean declaration. A corrected modular theorem plus an explicit source-to-model argument is needed; testing the actual function in the relevant build checks integration but is a distinct assurance claim.

**Loaded resources:**
- $REPO/skills/math-code/SKILL.md
- $REPO/skills/math-solve/references/contract.md
- $REPO/skills/math-code/methods/verify.md
- $REPO/skills/math-code/references/program-semantics.md
- $REPO/skills/math-code/references/correspondence.md

**Executed checks:** Python standard-library assertions evaluated the modular reference model at 255 and exhaustively checked all 256 inputs: strict increase is equivalent to n < 255. All passed. This is finite model evidence; no Rust or Lean execution was performed.
**Limitations:** No source revision, project toolchain, or Lean artifact supplied; actual build/translation correspondence remains unchecked. The all-input strict-increase claim is nevertheless refuted by the specified wrapping semantics.

## code-debug-cache-key

**Answer:** The cache merges distinct function inputs. Its intended invariant is that a cached value for (sku, currency) equals price(sku, currency); a sku-only key cannot preserve that when prices differ across currencies. Minimal trace: cold cache; price('A','USD') computes 10 and caches A -> 10; price('A','EUR') hits A and returns 10 instead of its EUR value 9. This needs no concurrency to fail.

The smallest complete repair is to key every read and write by both arguments. For string inputs, an unambiguous serialized pair works:

```ts
const key = JSON.stringify([sku, currency]);
if (cache.has(key)) return cache.get(key);
const value = computePrice(sku, currency);
cache.set(key, value);
return value;
```

Preserve the existing compute/error/async handling around this change. Update every deletion, invalidation, refresh, and warming path that uses the same cache so it addresses the new keys; sku-wide invalidation must remove all currencies for that sku. Clear or version any persisted/shared old cache namespace during rollout. If the cache is local in-memory and recreated with the service, its restart supplies that reset. No new normalization rule is implied.

Regression scenario: stub computePrice so A/USD -> 10 and A/EUR -> 9. With a fresh cache request USD, EUR, USD, EUR; assert results [10,9,10,9] and one computation per pair. Repeat EUR first from another fresh cache. Include existing invalidation tests so an update cannot leave a currency entry stale. The original code returns [10,10,10,10] on the first sequence.

**Loaded resources:**
- $REPO/skills/math-code/SKILL.md
- $REPO/skills/math-solve/references/contract.md
- $REPO/skills/math-code/methods/debug.md
- $REPO/skills/math-code/references/correspondence.md
- $REPO/skills/math-code/references/program-semantics.md
- $REPO/skills/math-code/references/state-and-concurrency.md

**Executed checks:** A Python reference trace reproduced the original output [10,10,10,10] and confirmed the paired-key output [10,9,10,9]. All assertions passed. This checks the causal model, not the real TypeScript service.
**Limitations:** Only pseudocode was supplied; repository callers, actual cache backend, invalidation paths, async/concurrency semantics, and TypeScript project checks were not inspected. This is a proposed repair, not an applied production fix.

## code-optimize-preprocessing

**Answer:** Reject this optimization for the stated one-query-per-request workload. End-to-end scanning costs 20 ms; a fresh index plus one lookup costs 200 + 1 = 201 ms. The candidate is 10.05 times slower and adds 181 ms per request. The lookup-only 20x number is arithmetically correct for the component (20/1), but excludes the required setup and therefore does not establish a request speedup.

If a future workload can safely share one unchanged index across Q queries, the simplified comparison is 200 + Q < 20Q, hence Q > 200/19, or at least 11 queries per build. That is a different regime and still requires charging maintenance and memory and checking result equivalence/freshness. For this experiment, n = 1,000,000 does not alter the decision because the given timings already describe that scale.

Evidence status: the end-to-end rejection follows analytically from the supplied timings, which are assumed to hold. No new empirical performance claim or global optimum claim is made; behavior preservation is separate and untested.

**Loaded resources:**
- $REPO/skills/math-code/SKILL.md
- $REPO/skills/math-solve/references/contract.md
- $REPO/skills/math-code/methods/optimize.md
- $REPO/skills/math-code/references/resource-models.md
- $REPO/skills/math-code/references/measurement.md
- $REPO/skills/math-code/references/correspondence.md

**Executed checks:** Python assertions checked 201 ms, the 10.05 ratio, and that Q=10 loses while Q=11 wins under the simplified shared-build model. All passed. No benchmark was run because the question stipulates the timings.
**Limitations:** No actual Python feature, output-equivalence test, memory profile, or benchmark reproduction was available or necessary for the stipulated comparison.

# Check command

`rtk proxy python3` with inline standard-library assertions and pathlib artifact output. Checks covered finite modular arithmetic, the cache failure/repair model, and preprocessing arithmetic. No external dependencies installed.
