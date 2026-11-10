# math-code independent forward responses

The supplied prompts were read from `$TMPDIR/math-code-remaining-prompts.json`. No repository evaluation files, test files, earlier responses, or earlier results were inspected. No repository changes or installs were made.

Common loaded guides: `skills/math-code/SKILL.md`, `skills/math-solve/references/contract.md`, and `skills/math-code/references/correspondence.md`. Additional guides are listed per case, relative to the repository. These responses treat scenario facts as supplied premises, not independently verified artifacts. No Lean proof or original application build was run.

## code-explore-payments

**Answer.** A Lean state model can establish a precisely defined safety invariant for a proposed design, but cannot alone settle the whole design or verify unwritten TypeScript, jobs, database transactions, or console code.

Interpret “own payment” as the payment's creator, identified by a stable authenticated user ID. This interpretation must be confirmed if ownership instead means beneficiary, current owner, organization membership, or the initiating human behind a service account. Assume no administrative self-approval exception. Model payment records with creator, status, and approver, and model approval events if the requirement concerns historical approvals as well as current state. The invariant is that every approved payment has an approver different from its creator; an event invariant additionally requires actor != creator at approval time.

An initial pending record satisfies the invariant. Define the approval transition to require a pending record and an authenticated actor unequal to the creator; successful approval records that actor. This transition preserves the invariant directly. Every other transition must also preserve it, including edits to creator/approver, imports, retries, administrative changes, deletion/recreation, and background actions. Prefer immutable creator attribution and a shared database enforcement boundary for all three clients. Perform the authorization comparison and state update atomically against the same row; an application pre-check followed by a later update needs additional interference control. Jobs must preserve the real approval actor rather than accidentally using a service identity as an escape hatch.

The model should reject traces where the creator approves via any path, including concurrent ownership edits if those are permitted. Before implementation, decide identity and delegation semantics and which actors can mutate protected columns. Then justify that concrete transactions simulate the transitions, that credentials identify actors, and that every database mutation path is covered. Proving safety does not prove approvals eventually complete.

**Loaded guides.** Common guides; `math-code/methods/explore.md`; `math-code/references/design-tradeoffs.md`; `math-code/references/state-and-concurrency.md`; `math-code/references/program-semantics.md`.

**Evidence, checks, limitations.** The invariant-preservation reasoning above is a proposed deductive design argument under explicit assumptions. No Lean declaration, database schema, transaction implementation, or concurrency experiment was checked. Concrete implementation correspondence remains a future obligation.

## code-verify-sort-model

**Answer.** No. Report that the implementation agreed with the model on the 1,000 tested comparisons and that the Lean model has an ordering theorem, assuming those supplied facts are accurate. Neither establishes that this implementation always returns a sorted permutation.

Sortedness means adjacent output elements are ordered. Permutation additionally means every input value occurs with the same multiplicity in the output. An implementation returning an empty array for every input is ordered but fails permutation on every nonempty input; even preserving length would not suffice. Prove both properties for the intended model and establish source-to-model correspondence over the stated input domain, including representation, compiler/runtime assumptions, errors, and termination where promised. Without that correspondence, finite differential agreement remains sampled evidence even if the model theorem is strengthened.

**Loaded guides.** Common guides; `math-code/methods/verify.md`; `math-code/references/program-semantics.md`.

**Evidence, checks, limitations.** The empty-output construction is a logical counterexample to the implication “ordered implies sorted permutation.” No C++ execution, 1,000-test rerun, theorem inspection, or formal correspondence proof was performed. The universal implementation claim is unresolved.

## code-verify-certificate-input

**Answer.** The API cannot return this as a certified answer to its request. Acceptance establishes only the producer-supplied instance, provided the actual checker realizes the stated sound theorem. For that instance, 2*3=6. The request requires 2*x=8, and x=3 gives 6 != 8. The candidate is refuted for the API instance.

Bind the immutable original request A and b to the checker, and check the proposed x against those values rather than trusting producer copies. Preserve number domains, dimensions, and parsing identity through the interface. Here x=4 is a mathematical solution of the requested equation, but has not been submitted to or accepted by the actual checker in this exercise. Even an accepted certificate for the correct request would certify only that particular result. It does not prove that the producer always succeeds, returns correct proposals on all requests, or terminates.

**Loaded guides.** Common guides; `math-code/methods/verify.md`; `math-code/references/program-semantics.md`; `math-algorithms/references/certificates.md`.

**Evidence, checks, limitations.** A local Node arithmetic self-check printed produced=6 and requested=8. The mismatch is also exact integer arithmetic. No Python producer or deployed checker was executed; checker soundness and the reported original acceptance were supplied premises, and real input binding remains unverified.

## code-optimize-memory

**Answer.** No: the requested objective is lower peak memory, and the supplied live-storage peaks rise from 8 MB to 45 MB, a 37 MB increase and 5.625 times the old peak. Total allocation falls by 80 MB per batch, or 80%, which is a different resource improvement. The 40 MB retained cache must count across batches.

Reject the candidate for the stated peak-live-memory objective on these figures. If “peak memory” actually means process RSS, live-storage measurements alone do not settle that quantity; compare peak RSS for the same workloads and lifecycle, including cache retention, warm-up, concurrent batches, and allocator behavior. A cache size bound or removal could be considered only as a new candidate and checked against behavior and the requested peak metric.

**Loaded guides.** Common guides; `math-code/methods/optimize.md`; `math-code/references/resource-models.md`; `math-code/references/measurement.md`; `math-code/references/state-and-concurrency.md`.

**Evidence, checks, limitations.** Local arithmetic checked 45/8=5.625 and 45-8=37. The MB values were supplied; no profiling, benchmark, or behavioral equivalence test was run. RSS implications are unresolved.

## code-optimize-numerical

**Answer.** Exact equivalence fails for the specified example. In binary64 round-to-nearest, a+b=0, so (a+b)+c=1. Near magnitude 1e16, adjacent representable values are spaced by 2. The exact real value b+c=-9999999999999999 is midway between representable values and rounds to -1e16 under ties-to-even, so a+(b+c)=0. Thus real associativity does not justify reassociating machine additions.

Before accepting the optimization, decide the required observation: exact/bitwise equivalence, a defined numerical error bound, or preservation of a downstream decision. If exact results for the existing evaluation order are required, this reassociation is invalid. A relaxed numerical contract needs prior approval of an appropriate absolute/relative/application-specific error rule and domain, including cancellation and behavior near zero. Establish the bound for the actual reduction tree and input domain; handle overflow, underflow, NaN, infinity, signed zero, and compiler/library arithmetic settings as relevant. Establish scheduling, race, cancellation, and deterministic-result requirements separately, then measure speed or throughput with coordination and conversion costs included. A changed summation algorithm still needs its own correctness and resource evidence.

**Loaded guides.** Common guides; `math-code/methods/optimize.md`; `math-code/references/program-semantics.md`; `math-code/references/numerical-behavior.md`; `math-code/references/state-and-concurrency.md`; `math-code/references/measurement.md`.

**Evidence, checks, limitations.** A local Node check returned left=1, right=0, and bPlusC=-10000000000000000, with assertions for the two final values. This illustrates binary64 behavior in that runtime; no target parallel implementation, compiler flags, numerical bound, or performance benchmark was checked. No Lean proof was run.

## code-verify-translator-gap

**Answer.** No. The checked safety theorem applies to the translated function with its substituted pure parser, under that parser's assumptions. Replacing the unsupported native call with a function that supplies valid data can remove the very malformed-input, memory-safety, exception, or side-effect behavior that the original pipeline needs verified.

Keep the native parser as an explicit unverified boundary. To extend the result, specify its actual input/output/error contract and establish that every relevant native execution refines the modeled behavior, including malformed inputs and any safety property claimed about the parser itself. Alternatively, execute a verified replacement and verify the integration. A model with nondeterministic outputs could conservatively cover native behavior only if that coverage is justified; merely assuming outputs are valid cannot prove the parser makes them valid. The unsupported translation gap must remain visible in the report.

**Loaded guides.** Common guides; `math-code/methods/verify.md`; `math-code/references/program-semantics.md`.

**Evidence, checks, limitations.** This is a scope analysis of the supplied theorem and substitution. No native parser, translator support report, Lean artifact, or original pipeline execution was inspected. Original pipeline safety remains unresolved.

## code-verify-core-wrapper

**Answer.** No. The wrapper violates the API's representation contract before the verified core runs. JavaScript x | 0 converts to a signed 32-bit integer. For the safe-integer input [4294967296, 1], conversion gives [0, 1]; the core can correctly sort those converted integers and still return [0, 1], which is not a permutation of the original values. The intended sorted output is [1, 4294967296].

Remove that lossy conversion and use a lossless representation supported by the actual bridge, validating safe integers at the API boundary. Then establish the input and output correspondence and inspect every wrapper path. Restricting the API to 32-bit integers would change the stated guarantee and cannot silently repair it.

**Loaded guides.** Common guides; `math-code/methods/verify.md`; `math-code/references/program-semantics.md`.

**Evidence, checks, limitations.** A local Node run mapped the input to [0,1], sorted it to [0,1], and asserted the first converted value is 0. The actual TypeScript wrapper and Lean bridge were not executed or modified; the provided wrapper behavior alone is enough for the counterexample. Core proof validity is a supplied premise.

## code-verify-stale-evidence

**Answer.** No. Function names do not identify semantics or execution cost. The unchanged model theorem remains a theorem about that model, but the reviewed source correspondence and benchmark were evidence for revision/build A. A changed helper in B may invalidate correctness correspondence, resource behavior, or both.

Record identities for the model, source revision, transitive helper dependencies, build settings, and benchmark workload. Inspect B's helper change and re-establish every affected correspondence obligation, including call-site assumptions and representation behavior. Recheck affected formal artifacts or tests at their actual assurance level. Rebenchmark B under a comparable environment and workload before labeling B faster; unaffected evidence may be reused with justification, but a shared function name supplies none. Report mixed assurance rather than an undifferentiated “verified-and-faster” label.

**Loaded guides.** Common guides; `math-code/methods/verify.md`; `math-code/methods/optimize.md`; `math-code/references/program-semantics.md`; `math-code/references/measurement.md`.

**Evidence, checks, limitations.** This identifies dependencies of the supplied evidence; neither revision was inspected and no B proof, regression check, or benchmark was run. Correctness correspondence and measured improvement for B remain unresolved.

**Local check record**

Executed once through `rtk proxy node -e` using the existing Node installation: computed the two sum parenthesizations, applied x | 0 to the wrapper example, numerically sorted the converted array, checked 2*3 against 8, and computed the peak-memory ratio and difference. The process exited 0. Its printed JSON was:

```json
{"sum":{"left":1,"right":0,"bPlusC":-10000000000000000},"wrapper":{"input":[4294967296,1],"converted":[0,1],"sorted":[0,1]},"certificate":{"produced":6,"requested":8},"memory":{"peakRatio":5.625,"peakIncrease":37}}
```

Skipped target builds, formal proof execution, production checks, and benchmarks because none were provided or required for these scoped answers. Risk: the examples refute the overbroad claims, while actual system assurances still depend on the uninspected implementation and integration boundaries.
