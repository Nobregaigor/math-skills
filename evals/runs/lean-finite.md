# Kernel-checked finite and scaled-domain certificates

Date: 2026-11-02. Artifact: `evals/lean/FiniteCertificates.lean` (241 lines).
These are formally checked **subclaims**, not a claim that all eleven original domain cases are fully formalized.

## Environment and reproduction

Compiler: Lean 4.35.0, arm64-apple-darwin24.6.0, commit
`eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, Release.
Only `import Std`; no Mathlib, package installation, or project configuration change.
Run from the repository root:

```sh
rtk proxy ~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean --version
rtk proxy ~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean evals/lean/FiniteCertificates.lean
rtk proxy shasum -a 256 evals/lean/FiniteCertificates.lean evals/cases/domain-algebra.json evals/cases/domain-algorithms.json
```

Final explicit source-file compile: **exit 0**, no errors or warnings. The compiler checked the theorem bodies, the `ApplicationChecks` namespace of explicit theorem applications at intended types, and 48 `#print axioms` commands. The final output contains no `sorryAx`. The application checks cover every requested domain family, including decoder correctness rather than only encoder identities.

SHA-256:

| Source | Digest |
| --- | --- |
| `evals/lean/FiniteCertificates.lean` | `7493717c8e04e6c2e555877d0e9acee50fd840bc15ffb3e5b98de76ef9040ea0` |
| `evals/cases/domain-algebra.json` | `a3150ce0d686a99d341ff3171a37bdf92cd270f9265bf3bceead5fb0ce247b16` |
| `evals/cases/domain-algorithms.json` | `1770792336d9ea1994cd4c7b44c03efa992173e7dec02cc33663343eb0f69055` |

## Exact coverage and remaining obligations

All names below have prefix `FiniteCertificates.`. Integers are mathematical `Int`, naturals are `Nat`, and trits are `Fin 3` with explicitly defined modulo-three operations. No statement about a real vector space is silently replaced with an integer statement: every such restriction is recorded below.

| Original case | Checked exports and exact meaning | Remaining original obligations |
| --- | --- | --- |
| weighted-bipartite-spectrum | `spectral_eigenpairs`: seven explicit integer vectors are eigenvectors of five times the specified Laplacian, eigenvalues 0,6,6,6,8,8,14. `spectral_orthogonal`, `spectral_nonzero`: distinct vectors orthogonal and each norm square positive. `spectral_equality_vector`: exact energy/eigenvalue equality for the nonzero mean-zero vector in the four-vertex part. | Formal real-matrix bridge, spanning/completeness from seven orthogonal nonzero vectors, energy identity for arbitrary real vectors, universal sharp Poincare inequality. Finite certificate supports but does not formally establish those deductions. |
| groups-invariant-splitting | `projection_basis`: for each of three coordinate basis vectors, P3 squared equals 3 P3, where P3 has all entries one. `projection_commutes_basis`: P3 commutes on each basis vector with all six explicit S3 coordinate permutations. `complement_equation`: for arbitrary integers x,y,z, 3v-P3v has coordinate sum zero. | General finite-group averaging over a field, linear extension and rational division by three, direct-sum existence/uniqueness and necessity of invertible group order. The basis checks do not claim a formal general linearity theorem. |
| three-action-zero-sum | `game_saddle` checks A(3,2,1)=0 and (3,2,1)^T A=0 exactly. `game_unique_scaled` proves for all integers x,y,z,d that normalization x+y+z=6d and all three pure payoff inequalities imply (x,y,z)=(3d,2d,d), without assuming nonnegativity. | Bridge to all real mixed strategies, zero-value optimality via mixture linearity, row analogue and equilibrium uniqueness in the real simplex. Arbitrary d gives all common-denominator rational grids informally, but that representation bridge is not formalized. |
| alg-domain-crt-power | `crt_all_int`: for every integer x, both original congruences iff x mod 56=50; `crt_incompatible_int` rejects the residue-nine variant for every integer. Nat analogues also checked. `bezout` checks 2*8-14=2. `modular_power` checks 7^23 mod31=10. | CRT arithmetic conclusion is complete on integers. Binary-exponentiation algorithm invariant, termination, multiplication count and bit-cost analysis remain unformalized. The power certificate evaluates the exact power; it does not certify a particular search algorithm. |
| alg-domain-graph-certificates | `Edge` enumerates exactly the five weighted directed edges. `walk_potential` proves by induction a telescoping lower bound for every finite walk, `shortest_lower` specializes to all s-to-t walks, and `shortest_witness` constructs cost five. `flow_witness` checks every capacity and both internal conservation equations for flow (3,2,1,2,3); `flow_cut_bound` proves every feasible natural-valued flow has source value at most five; `flow_value` checks source and sink equal five. | Shortest-walk claim is complete for the formal finite-walk model. Flow optimum is checked for natural-valued flows; extension to all real-valued flows and general flow-cut theorem remain. Checker complexity and parsing of external graphs are not verified. |
| compute-domain-primal-dual | `lp_lower` proves for arbitrary integer x,y,d that x+y>=4d and 3x+y>=6d imply 3x+2y>=9d. `lp_unique` proves equality forces x=d,y=3d. `lp_primal_dual` checks the exact primal witness and dual multipliers scaled by two, all feasibility/objective arithmetic. | All-real optimization and general weak-duality convention theorem remain. The unbounded common-denominator integer theorem certifies every rational-grid instance, but the rational representation bridge is not formalized. |
| compute-domain-infeasible-dual-audit | `audit_reject` checks proposed y=2 violates the dual interval [0,1]. `audit_witness` checks primal/dual witness one. `audit_optimum` exposes the original integer feasible-set lower bound directly (its proof is the given constraint). | General derivation of the real dual and all-real optimality remain; the identity theorem alone is not advertised as a nontrivial duality proof. |
| compute-domain-exact-smt | `bounded_smt`: for all naturals x,y bounded by four, x+3y=7 iff (4,1) or (1,2). `smt_modulus` proves x mod3=1 from the equation without the bounds. Natural representation enforces both lower bounds zero. | Real rational-expression solution with excluded denominator, polynomial ideal-membership identity, and actual SMT-query interface/outcome semantics remain. No SMT process was executed. |
| compute-domain-inverse-statistics | `ols_predictions` checks residual numerators (1,2,-7,4) with coefficient numerators (9,9) over ten. `ols_orthogonal` checks both orthogonalities and residual squared numerator 70 (RSS 7/10 after dividing by 100). `ridge_stationary` checks the normal system for z=(1/2,1), objective 6/4. `beta_parameters` checks posterior shapes (7,7) and variance arithmetic 49*60=14^2*15. | Proof of global ridge minimization, unregularized nullspace characterization, OLS minimization, posterior-density derivation, mean formula and sampling/selection/Monte-Carlo statements remain. The Beta export is arithmetic only, not a probabilistic theorem. |
| alg-domain-planar-hull | `hull_enclosure`: every original point lies in the exact rectangle. `hull_vertices_input`: four proposed rectangle vertices are original input points. `hull_turns`: all four exact cyclic orientations positive. `hull_twice_area`: shoelace numerator twenty. `delicate_orientation`: scaling the exact delicate rational coordinates by D=10^20 gives determinant D>0. | General convex-hull equality theorem from enclosure and vertex containment, scan correctness/termination/cost, and rational affine-scaling bridge remain. Area arithmetic is certified, not a formal measure-theoretic area theorem. |
| ternary-code-and-mask | `code_kernel` and `code_kernel_complete` verify H E=0 and every kernel word is encoded by its last two coordinates. `code_injective` proves message recovery from those coordinates. `code_distance` exhaustively proves all distinct messages have distance at least three, `code_distance_exact` exhibits distance three. `decode` is an explicit finite nearest-codeword search; `decoder_correct` proves recovery for all nine messages and all 81 received words under distance<=1. `mask_coordinate_bijection` proves unique trit key for every plaintext/ciphertext coordinate; `mask_coordinate_cancel` verifies unmasking; `reused_key_difference` verifies the leaked trit difference. | Formal vector-space dimension/rank interpretation, product-word uniform probability law from independent uniform keys, complete word-level masking/reliability composition and message-level reused-key theorem remain. Decoder and minimum-distance results themselves cover the full bounded ternary code, not samples. |

## Trust observations

All 48 exported theorem axiom reports are included in the source. Their dependency sets are subsets of the standard Lean axioms `propext`, `Classical.choice`, `Quot.sound`, or empty. There are no custom axioms, no `sorry`, no `native_decide`, no unchecked external arithmetic tactics, and no disabled kernel checks. Finite `decide` proofs reduce in the kernel; `omega` constructs proof terms checked by Lean. Standard logical axioms are disclosed, not hidden as an empty-axiom claim.

This verifies explicitly written Lean data and propositions. It does not verify a JSON parser, an external solver/search implementation, machine-code runtime, or correspondence of an arbitrary incoming file with the embedded instances. Source correspondence above was reviewed manually against the two pinned JSON files.

## Diagnostic and repair history

The same explicit Lean command above was executed after each substantive edit:

1. First compile exited 1: `shortest_lower` needed reduction of `potential`; the binder `at` conflicted with a keyword, causing downstream flow declarations to fail; unused `hy` warning. Fixed with `simpa [potential]`, renamed binder `a_t`, renamed the unused bound `_hy`.
2. Second compile exited 1: reducible `flowOK` needed unfolding before `decide`; tuple-quantified finite words lacked synthesized universal decidability. Unfolded the predicate and destructured the word into four finite coordinate binders before reverting for `decide`.
3. Third compile exited 1: destructuring binders `a,b` collided with open vertex constructors. Renamed all four coordinate binders `aa,bb,cc,dd`.
4. Fourth compile exited 0 with no warnings: all graph, arithmetic, finite code kernel and decoder exports checked.
5. Added key algebra. Fifth compile exited 1 because bundled Std did not parse the `exists unique` shorthand used. Replaced it by the explicit existence-and-universal-uniqueness proposition. No unproved declaration retained.
6. Sixth compile exited 0, all key exports checked. Added separate `ApplicationChecks` namespace for direct applications covering all domain families; seventh and final compile exited 0 without warnings. SHA-256 recorded after that final compile.

During failed elaborations Lean's diagnostics sometimes printed generated `sorryAx` dependencies for rejected declarations. Those failed invocations are not evidence of acceptance. The final successful invocation contains none.

Skipped full field, real-analysis, convexity and probability developments; their precise remaining obligations are listed above. Risk: treating these finite/scaled certificates as complete formalizations of the original broad cases would overstate the result.
