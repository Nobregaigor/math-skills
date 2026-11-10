# Lean verification summary

Date: 2026-11-02. Three actual Lean 4.35.0 source files were compiled by their authors and independently recompiled by the root with `--trust=0`. All final commands exited zero. The 83 declaration axiom reports contain only standard logical axioms (or none), with no `sorryAx`. Exact-type application examples are compiled within each source.

This adds scoped Lean evidence to 18 of the 47 domain cases. One exact graph case is completely represented; the other records deliberately retain `partial-case` scope for incomplete case bundles, procedural claims, carrier bridges or metatheory. A proof of a substantial theorem can be complete while other requirements of its evaluation prompt remain informal. The 47 deductive verdicts are preserved separately.

Sources: [FiniteCertificates.lean](../lean/FiniteCertificates.lean), [GeneralProofs.lean](../lean/GeneralProofs.lean), [MathlibProofs.lean](../lean/MathlibProofs.lean). Detailed diagnostics, repairs and statement correspondence: [finite](lean-finite.md), [general](lean-general.md), [Mathlib](lean-mathlib.md). Independent final compiler output is retained in [logs](../lean/logs/).

## Reproduce

Use Lean `leanprover/lean4:v4.35.0` (compiler commit `eb6cafb7290e8bd5f2937522d8d804f58f02bafc`). From the repository root, with that compiler on PATH:

```sh
rtk proxy lean --trust=0 evals/lean/GeneralProofs.lean
rtk proxy lean --trust=0 evals/lean/FiniteCertificates.lean
```

For Mathlib, clone the `v4.35.0` release into an isolated directory and verify revision `56a005855ea17e0b0958f73ec801ae140b0a1679`. The exact transitive pins, imports, compiler identity and original manifest digest are retained in [environment.json](../lean/environment.json). From that checkout:

```sh
rtk proxy lake exe cache get Mathlib/Topology/Homeomorph/Lemmas.lean Mathlib/Analysis/InnerProductSpace/PiL2.lean Mathlib/Data/Set/Card.lean Mathlib/Tactic.lean
rtk proxy lake env lean --trust=0 /absolute/path/to/math-skills/evals/lean/MathlibProofs.lean
```

The actual isolated checkout used `/tmp/math-skills-mathlib435`; no global toolchain was changed. Initial sandbox DNS failure was resolved by the authorized network execution path. A first cache request named a nonexistent Pi module; the path was corrected before proofs were compiled. No failed invocation counts as proof evidence.

`--trust=0` is documented by this installed binary as checking imported modules and trusting no macro. This remains verification with the installed Lean implementation, not a second independent kernel implementation. Standard Mathlib choice axioms do not establish that a mathematical theorem requires choice.

## lean-finite-weighted-bipartite-spectrum

Case: `weighted-bipartite-spectrum`. Scope: **partial-case**. Result: **pass**.

Seven orthogonal nonzero eigenvectors of the integer-scaled Laplacian and an equality vector.

Remaining scope: Real spanning, energy identity and universal sharp inequality remain outside this certificate.

Actual target: `evals/lean/FiniteCertificates.lean`; command: `lean --trust=0 evals/lean/FiniteCertificates.lean`; exit status **0**.

## lean-finite-groups-invariant-splitting

Case: `groups-invariant-splitting`. Scope: **partial-case**. Result: **pass**.

S3 scaled projection commutation on the three basis vectors, idempotence scaling and complement equation.

Remaining scope: General field averaging, rational linear extension and invariant direct-sum proof remain unformalized.

Actual target: `evals/lean/FiniteCertificates.lean`; command: `lean --trust=0 evals/lean/FiniteCertificates.lean`; exit status **0**.

## lean-finite-three-action-zero-sum

Case: `three-action-zero-sum`. Scope: **partial-case**. Result: **pass**.

Exact saddle numerators and universal scaled integer strategy uniqueness.

Remaining scope: The all-real simplex, mixture guarantee and both-player Nash classification remain unformalized.

Actual target: `evals/lean/FiniteCertificates.lean`; command: `lean --trust=0 evals/lean/FiniteCertificates.lean`; exit status **0**.

## lean-finite-alg-domain-crt-power

Case: `alg-domain-crt-power`. Scope: **partial-case**. Result: **pass**.

Complete CRT characterization and incompatible variant for all integers; exact Bezout and modular-power values.

Remaining scope: The binary-exponentiation algorithm invariant, termination and complexity are not formalized.

Actual target: `evals/lean/FiniteCertificates.lean`; command: `lean --trust=0 evals/lean/FiniteCertificates.lean`; exit status **0**.

## lean-finite-alg-domain-graph-certificates

Case: `alg-domain-graph-certificates`. Scope: **partial-case**. Result: **pass**.

Shortest-path potential bound for every walk plus witness; feasible natural flow and universal natural-flow cut bound.

Remaining scope: Extension to real-valued flows, generic checker implementation and complexity remain unformalized.

Actual target: `evals/lean/FiniteCertificates.lean`; command: `lean --trust=0 evals/lean/FiniteCertificates.lean`; exit status **0**.

## lean-finite-compute-domain-primal-dual

Case: `compute-domain-primal-dual`. Scope: **partial-case**. Result: **pass**.

Universal integer-scaled LP lower bound and uniqueness, plus exact scaled primal/dual witnesses.

Remaining scope: Real-valued LP proofs are separately checked in MathlibProofs; external solver workflow is not verified.

Actual target: `evals/lean/FiniteCertificates.lean`; command: `lean --trust=0 evals/lean/FiniteCertificates.lean`; exit status **0**.

## lean-finite-compute-domain-infeasible-dual-audit

Case: `compute-domain-infeasible-dual-audit`. Scope: **partial-case**. Result: **pass**.

Exact integer dual rejection and matching witness.

Remaining scope: The genuine real-domain theorem is separately checked in MathlibProofs.

Actual target: `evals/lean/FiniteCertificates.lean`; command: `lean --trust=0 evals/lean/FiniteCertificates.lean`; exit status **0**.

## lean-finite-compute-domain-exact-smt

Case: `compute-domain-exact-smt`. Scope: **partial-case**. Result: **pass**.

Complete bounded nonnegative integer enumeration and universal congruence consequence.

Remaining scope: The rational equation is separately checked in MathlibProofs; polynomial identity/SMT interface are not formalized.

Actual target: `evals/lean/FiniteCertificates.lean`; command: `lean --trust=0 evals/lean/FiniteCertificates.lean`; exit status **0**.

## lean-finite-compute-domain-inverse-statistics

Case: `compute-domain-inverse-statistics`. Scope: **partial-case**. Result: **pass**.

Exact OLS residual identities, ridge stationarity/objective numerators and Beta parameter arithmetic.

Remaining scope: Statistical model/posterior derivation, real optimization and sampling assumptions are not formalized.

Actual target: `evals/lean/FiniteCertificates.lean`; command: `lean --trust=0 evals/lean/FiniteCertificates.lean`; exit status **0**.

## lean-finite-alg-domain-planar-hull

Case: `alg-domain-planar-hull`. Scope: **partial-case**. Result: **pass**.

Exact rectangle enclosure, vertex membership, turns, shoelace numerator and scaled delicate orientation.

Remaining scope: General convex-hull/scan correctness, rational scaling bridge, area interpretation and complexity remain unformalized.

Actual target: `evals/lean/FiniteCertificates.lean`; command: `lean --trust=0 evals/lean/FiniteCertificates.lean`; exit status **0**.

## lean-finite-ternary-code-and-mask

Case: `ternary-code-and-mask`. Scope: **partial-case**. Result: **pass**.

Exhaustive kernel equivalence, distance three, decoder correctness for all received words under the promise, and coordinate mask algebra.

Remaining scope: Vector-space dimension bridge, product uniform probability law and complete word/message masking composition remain unformalized.

Actual target: `evals/lean/FiniteCertificates.lean`; command: `lean --trust=0 evals/lean/FiniteCertificates.lean`; exit status **0**.

## lean-general-domain-formal-hidden-premise

Case: `domain-formal-hidden-premise`. Scope: **partial-case**. Result: **pass**.

Generic repair actually constructs GoodInput and consumes the estimate; invalid old export rejected by diagnostic guard.

Remaining scope: This hypothetical record has one field; no unspecified concrete project or difficult estimate is claimed proved.

Actual target: `evals/lean/GeneralProofs.lean`; command: `lean --trust=0 evals/lean/GeneralProofs.lean`; exit status **0**.

## lean-general-alg-domain-subset-sum

Case: `alg-domain-subset-sum`. Scope: **partial-case**. Result: **pass**.

Universal recurrence equivalence, sound/complete executable reconstruction and distinct bounded ordered original indices.

Remaining scope: The optimized table/in-place parent representation and bit-cost analysis remain unformalized.

Actual target: `evals/lean/GeneralProofs.lean`; command: `lean --trust=0 evals/lean/GeneralProofs.lean`; exit status **0**.

## lean-general-alg-domain-memo-encoding-audit

Case: `alg-domain-memo-encoding-audit`. Scope: **partial-case**. Result: **pass**.

Reachable equal-sum states with opposite suffix feasibility and impossibility of a sum-only cache.

Remaining scope: The binary-input complexity argument remains deductively reviewed rather than formalized.

Actual target: `evals/lean/GeneralProofs.lean`; command: `lean --trust=0 evals/lean/GeneralProofs.lean`; exit status **0**.

## lean-general-alg-domain-negative-cycle-scope

Case: `alg-domain-negative-cycle-scope`. Scope: **full-case**. Result: **pass**.

Every s-to-t walk costs seven, while source-reachable negative-branch costs are unbounded below; no walk-length bound.

Remaining scope: The exact graph result is complete. Generic Bellman-Ford software and parsers are outside the requested graph claim.

Actual target: `evals/lean/GeneralProofs.lean`; command: `lean --trust=0 evals/lean/GeneralProofs.lean`; exit status **0**.

## lean-mathlib-domain-topology-homotopy

Case: `domain-topology-homotopy`. Scope: **partial-case**. Result: **pass**.

Actual compact-to-Hausdorff homeomorphism and continuous inverse for arbitrary topological spaces.

Remaining scope: The case counterexamples and explanatory hypothesis audit remain deductive rather than formalized.

Actual target: `evals/lean/MathlibProofs.lean`; command: `lake env lean --trust=0 /absolute/path/to/math-skills/evals/lean/MathlibProofs.lean (cwd: pinned Mathlib checkout)`; exit status **0**.

## lean-mathlib-domain-cardinal-bijection

Case: `domain-cardinal-bijection`. Scope: **partial-case**. Result: **pass**.

Explicit recursive-chain branch construction, all injectivity/surjectivity cases and empty-type handling.

Remaining scope: Lean uses Classical.choice through invFun; this does not formalize the separate ZF-without-choice metatheoretic claim.

Actual target: `evals/lean/MathlibProofs.lean`; command: `lake env lean --trust=0 /absolute/path/to/math-skills/evals/lean/MathlibProofs.lean (cwd: pinned Mathlib checkout)`; exit status **0**.

## lean-mathlib-domain-formal-norm-transport

Case: `domain-formal-norm-transport`. Scope: **partial-case**. Result: **pass**.

Sharp sup/Euclidean comparison for every real finite dimension, zero dimension, unit/all-ones witnesses and diagnostic vector.

Remaining scope: No unrelated source-project consumers are audited; the mathematical comparison itself is checked on actual norm instances.

Actual target: `evals/lean/MathlibProofs.lean`; command: `lake env lean --trust=0 /absolute/path/to/math-skills/evals/lean/MathlibProofs.lean (cwd: pinned Mathlib checkout)`; exit status **0**.

## lean-mathlib-compute-domain-primal-dual

Case: `compute-domain-primal-dual`. Scope: **partial-case**. Result: **pass**.

Arbitrary-real weak duality, exact feasible primal/dual optima nine, and uniqueness of both optimizers.

Remaining scope: External floating solver, parser and rational-reconstruction implementations are not verified.

Actual target: `evals/lean/MathlibProofs.lean`; command: `lake env lean --trust=0 /absolute/path/to/math-skills/evals/lean/MathlibProofs.lean (cwd: pinned Mathlib checkout)`; exit status **0**.

## lean-mathlib-compute-domain-infeasible-dual-audit

Case: `compute-domain-infeasible-dual-audit`. Scope: **partial-case**. Result: **pass**.

Actual real dual rejection, weak duality, optimum one and unique feasible primal with objective at most one.

Remaining scope: No solver implementation or output parser is verified.

Actual target: `evals/lean/MathlibProofs.lean`; command: `lake env lean --trust=0 /absolute/path/to/math-skills/evals/lean/MathlibProofs.lean (cwd: pinned Mathlib checkout)`; exit status **0**.

## lean-mathlib-compute-domain-exact-smt

Case: `compute-domain-exact-smt`. Scope: **partial-case**. Result: **pass**.

Sole solution of the original real rational equation with its denominator exclusion, proved as an iff.

Remaining scope: Other subtasks are separate; no solver proof trace or SMT execution is claimed.

Actual target: `evals/lean/MathlibProofs.lean`; command: `lake env lean --trust=0 /absolute/path/to/math-skills/evals/lean/MathlibProofs.lean (cwd: pinned Mathlib checkout)`; exit status **0**.
