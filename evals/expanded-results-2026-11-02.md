# Expanded domain evaluation: 2026-11-02

The expansion contains 41 focused domain leaves and 47 prepared cases.
Separate agent passes completed all 47 cases without opening their assessment
JSON. The original 18 responses and the remaining 29 responses were reviewed
against the requested targets. All 47 met their scoped criteria after the
recorded scratch-check correction; no prepared domain cases remain unrun.

These are guided acceptance runs. Several requests resemble worked constructions
in the guides, and the vertex-cover graph already occurs in its selected leaf.
There was no matched baseline, blind held-out benchmark, or general performance
estimate. The results support the recorded tasks and checks, not entire fields.

## Actual response records

| Record | Cases | Main results | Verification mode |
| --- | --- | --- | --- |
| [Algebra/discrete](runs/expanded-algebra.md) | 7 | Cusp normalization; tensor/Tor/Ext; squarefree asymptotic; ternary code and secrecy; Smith form; FPT cover/kernel; exact FEM error | Deduction and exact finite Python diagnostics |
| [Analysis/algorithms](runs/expanded-analysis.md) | 7 | Neumann series; nonsymmetric Neumann PDE; hyperbolic geometry; random trace moments; transport; derandomized cut; persistence | Deduction and exact finite Python diagnostics |
| [Foundations/audit](runs/expanded-foundations.md) | 4 | Infinite coloring; Cantor-Bernstein; norm transport; knot-coloring obstruction | Deduction; finite F3 checks; no Mathlib run |
| [Remaining algebra/discrete](runs/remaining-algebra.md) | 6 | Invariant splitting; quadratic prime ideals; antichains; sharp graph spectrum; sparse rational convex support; unique matrix-game equilibrium | Deduction and exact rational/integer checks |
| [Remaining analysis](runs/remaining-analysis.md) | 8 | Parameter differentiation; quantitative Fejer approximation; contours; compact/Hausdorff maps; ODE continuation; branching extinction; finite-class risk; initial layer | Deduction and supplementary finite floating diagnostics |
| [Remaining algorithms/computation/audits](runs/remaining-algorithms.md) | 15 | Graph certificates; subset/interval DP; greedy/amortized proofs; CLIQUE reduction; CRT; hull; symbolic/LP/inverse calculations; negative-cycle, memoization, dual and formalization audits | Deduction and exact finite checks; no Lean or SMT execution |

The [result ledger](domain-results.json) records case IDs, artifact paths and
SHA-256, mathematical assessments, and verification modes. The
[matrix](../docs/coverage/domain-coverage.md) shows assessed results case by case.
Historical review comments in raw artifacts describe the version seen at that
moment; resolutions made afterward are recorded below.

## Examples of assessed substance

- The cusp argument proves the polynomial-map kernel, finite generation,
  fraction-field equality, and integral closure separately.
- Cyclic tensor, Tor, and Ext are derived from a verified length-one free
  resolution, with explicit maps, higher vanishing, and the numeric specialization.
- The Neumann PDE argument constructs a complete mean-zero carrier, proves
  boundedness and coercivity without symmetry, extends the equation to every
  H1 test, and derives the norm bound and gauge uniqueness.
- The geometry response derives the connection and curvature with a declared
  convention. Global completeness has a separate proof.
- The persistence response follows actual boundary maps and chronological
  column reduction, obtaining `[1,4)` and `[2,3)` beyond the Betti counts.
- The FEM response obtains an exact algebraic solution and a full-interval
  error identity with supremum `1/18`; exact nodal values are not mistaken
  for zero continuum error.

## Independent review corrections

Review identified and repaired these mathematical conditions:

1. The complete-bipartite invariant-space decomposition needs a common edge
   weight. A nonuniform K2,2 matrix violates the unrestricted recipe.
2. A negative edge amid positive edges need not force a negative Laplacian
   eigenvalue. The negative example now specifies the two-vertex single-edge
   graph. An exact signed-triangle eigenbasis checks the distinction.
3. The general strain remainder estimate is `||B^T||||B||/2`; its squared-norm
   form needs transpose invariance. An induced 1-norm example refutes the
   unrestricted form.
4. The stated finite-horizon Bellman minimization needs nonnegative discount.
   A negative-discount two-stage example reverses the induction comparison.
5. Discounted replication in the finite abstract model needs positive gross
   return. The earlier inequalities alone allowed zero.

The first and third-through-fifth repairs were independently re-read and
verified. The second was repaired and checked by the root with exact rational
eigenpair diagnostics. These finite examples expose assumptions; they do not
substitute for the general arguments.

Two coverage-tool gaps were also reproduced: an invented relative resource
could receive a source mapping, and an unrelated existing README could serve
as a passing artifact. Source ownership/digest checks and dedicated case-bound
run sections/hashes now reject those probes. Independent retesting confirmed
the rejections and a valid control. Integrity checks cannot establish truth;
mathematical responses still require assessment.

## Final 29-case run and repairs

Three prompt-only batches supplied the named entry and realistic requests to
independent evaluators. Each retained its actual routes, complete answers,
executed checking code, outcomes and limits. The root reviewed every answer
against the separate criteria and replayed all three embedded Python blocks
successfully. General proofs were assessed deductively; numeric quadrature
and finite grids were never treated as universal certificates.

The CLIQUE scratch checker initially asserted an incorrect count of 22.
Enumeration returned 17 cliques and five satisfying assignments. The checker
was corrected and rerun; the failed expectation and final stdout remain in
the raw record. This was an evaluation error, not a skill-guide theorem defect.

A navigation detour was also observed: the algorithm router used a broad
geometry label for a planar-hull leaf during arbitrary-dimensional rational
support reduction. Its row now explicitly says planar orientation/hulls,
and a separate direct leaf link selects the existing discrete-geometry
support-reduction construction. An independent reread confirmed the correct
selection and unchanged three-level structure. Original responses were
preserved; this reread is a routing check, not another mathematical run.

No additional mathematical guide defects were found in these 29 cases.
The result ledger binds all final responses to exact artifact digests and
case sections. Low-space temporary-file failures while saving two reports
were recovered with direct writes; no unrelated files were deleted.

## Executable and structural checks

`python3 evals/check_domain_examples.py` passed 11 finite oracle suites.
`python3 -m unittest discover -s tests -v` passed 35 tests, including those
oracles, five-entry discovery, three-level structure, 500-line caps, resource
reachability, relocation/collisions, and coverage/result-integrity mutations.

`python3 scripts/build_coverage.py --check --sources-root /path/to/downloads`
verified the authored records, generated matrices, snapshot entry identities,
and referenced resources. Installed skills do not depend on those downloads.

## Supplemental formal proof checks

[Lean results](runs/lean-checks.md) add 21 exact-scope records covering 18 domain
cases, with original proof sources and independent final compiler logs. The
three source files passed Lean 4.35.0 `--trust=0`; their 83 declaration axiom
audits contain only standard logical axioms or none, without proof holes or
custom axioms. Mathlib v4.35.0 at revision
`56a005855ea17e0b0958f73ec801ae140b0a1679` supplies the pinned infinite-domain
environment; its transitive package pins are retained.

Checked results include an explicit Cantor-Bernstein branch map with empty-type
handling, actual compact/Hausdorff inverse continuity, sharp sup/Euclidean norms
for all real finite-dimensional vectors, all-real LP weak duality and optimizer
uniqueness, a general indexed subset recurrence with sound/complete executable
reconstruction, and unrestricted walk proofs for the negative-cycle example.
Finite/scaled eigenvector, graph, CRT, hull, OLS and code/decoder certificates
are marked as subclaims where the broader case has unformalized obligations.
Lean's use of classical choice in the branch-map implementation is disclosed;
it does not establish the separate assertion about proving Cantor-Bernstein in
ZF without choice. Twenty-nine cases still have no Lean record.

The hypothetical hidden-premise situation now has a general formal repair and
an expected-error guard rejecting direct use of the old export. The version
regression scenario still has no concrete project or revision history to replay;
its proposed bisection procedure remains deductively assessed.

## Live entry-skill checks and routing repair

[Live results](runs/live-harness.md) retain seven successful real Codex CLI
0.166.0 sessions: five explicit entries, an implicit-selection request, and its
post-fix rerun. Native JSONL, prompts, answers, stderr, exit codes and both
installed bundle manifests are retained. The formalize run executed the bundled
certificate, trust-zero checking and exact-type theorem applications. Computation
runs executed independent exact rational certificate checks.

The natural-language LP request initially took a correct but unnecessary
symbolic-SMT detour. The computation router now explicitly sends exact LP
primal/dual certificates to the optimization leaf and scopes symbolic solving
to polynomial/rational-expression equations. The identical prompt in a fresh
installation then loaded the optimization leaf and completed the exact check.
Original traces remain intact; one observed retest is not a success-rate claim.

The matrix now separates deductive verdicts, Lean evidence and live entry smoke
tests. [verification-results.json](verification-results.json) binds evidence
bytes and exact scope without replacing the original 47 response assessments.

## Remaining scope

All prepared domain cases now have observed responses; that finite set does
not establish whole-domain coverage. The subject fields contain
many techniques outside the scoped guides, including general classification,
nonlinear global PDE theory, arbitrary spectral laws, and specialist tool
adapters. The source matrix retains nine gaps and fourteen explicit exclusions.
Live entry discovery/invocation was exercised only in Codex CLI. Comparative
performance, Claude/Hermes execution, repeated-trial reliability and broad
scientific-package execution remain untested. Trust-zero checking used the
installed Lean kernel; no second independent kernel implementation was run.
