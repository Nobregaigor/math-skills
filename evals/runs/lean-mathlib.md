# Pinned Mathlib infinite-domain checks

Date: 2026-11-02. Artifact: `evals/lean/MathlibProofs.lean`.
These declarations use genuine arbitrary types, topological spaces, and real
numbers. None replaces the problem by bounded integers or a finite grid.

## Environment and actual checks

External scratch checkout: `/tmp/math-skills-mathlib435`, Mathlib tag `v4.35.0`,
revision `56a005855ea17e0b0958f73ec801ae140b0a1679`.
`lean-toolchain` is `leanprover/lean4:v4.35.0`. Actual compiler output:
`Lean (version 4.35.0, arm64-apple-darwin24.6.0, commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc, Release)`.
The root task prepared this isolated checkout and downloaded the selected
Mathlib cached dependency closure; no global toolchain was changed. The
checkout's committed `lake-manifest.json` pins its transitive packages.

Commands executed from that scratch checkout (all through the required RTK
shell wrapper):

```sh
rtk proxy ~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean --version
rtk git rev-parse HEAD
rtk read lean-toolchain
rtk proxy ~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lake env lean $REPO/evals/lean/MathlibProofs.lean
rtk proxy ~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lake env lean --trust=0 $REPO/evals/lean/MathlibProofs.lean
```

The file imports `Mathlib.Topology.Homeomorph.Lemmas`,
`Mathlib.Analysis.InnerProductSpace.PiL2`, `Mathlib.Data.Set.Card`, and
`Mathlib.Tactic`. Actual local sources were searched and read before using
`Continuous.homeoOfEquivCompactToT2`, `EuclideanSpace.norm_sq_eq`,
`EuclideanSpace.norm_eq`, and Pi norm comparison lemmas. No online declaration
lookup or guessed library theorem was accepted as checked evidence.

Development history, retaining failures rather than treating editor state as
success:

1. First explicit-file compile failed at dependent elimination of the indexed
   Cantor--Bernstein chain; also at four mistakenly supplied real values rather
   than nonnegativity proofs in `mul_nonneg`, and an unfinished scalar tactic
   goal. Generalizing the chain's index equality before elimination, passing
   the existing hypothesis proofs, and writing the scalar proof explicitly
   repaired these. The second compile exited zero; its sole warning was the
   style preference for `have` instead of `haveI`, subsequently repaired.
2. Adding sharp coordinate witnesses and the audit consumers exposed an
   underdetermined dependent codomain for `Pi.single`; the first `--trust=0`
   run exited one. Explicitly annotating the function as `Fin d → ℝ` repaired
   the statement. The other audit outputs already showed only the standard
   axioms listed below, but that failed run was not counted as a final pass.

Final explicit-file `--trust=0` compile exited zero with no diagnostics other
than the twenty requested axiom reports. All twenty listed exactly
`[propext, Classical.choice, Quot.sound]`; none listed `sorryAx` or any
project-defined axiom. The exact-type consumers compiled in the same run.

The file contains exact-type application examples for all six case families,
and `#print axioms` for each substantive exported theorem/definition. The
expected standard Mathlib axioms are `propext`, `Classical.choice`, and
`Quot.sound`; these are disclosed assumptions, not a claim of axiom-free or
constructive mathematics. There are no `sorry`, custom axioms, `native_decide`,
or unchecked proof terms in the deliverable. `--trust=0` asks Lean to check
imported declarations rather than trusting imported proof objects by default;
this remains assurance within the named Lean implementation and its kernel.

## domain-topology-homotopy

`compactHomeomorph` accepts arbitrary spaces `X,Y`, `[CompactSpace X]`,
`[T2Space Y]`, a map `f`, continuity, and bijectivity, and returns an actual
`X ≃ₜ Y` extending `Equiv.ofBijective f`. The bundled equivalence includes
both inverse laws; `compact_inverse_continuous` explicitly proves continuity
of its inverse. This covers the compact-to-Hausdorff continuous-bijection
claim on the original infinite-capable carriers. It does not formalize every
other topology or homotopy problem in that domain case family.

## domain-cardinal-bijection

`Chain f g a` is the inductively generated union of layers: a base point has
no `g`-preimage, and a step sends a point `a` to `g(f(a))`. `branchMap` sends
chain points through `f` and other points through `Function.invFun g`.
`branchMap_outside` proves the latter inverse exists on every point where
that branch is used. `branchMap_bijective` proves injectivity in all four
branch combinations and surjectivity by whether `g(b)` lies in the chain.
`cantor_bernstein` packages the map, handling empty codomains separately, with
no nonemptiness premise on the final theorem. Thus this is a checked explicit
branch construction for arbitrary types, rather than just an application of
Mathlib's existence theorem. Its proof-assistant implementation uses classical
choice, including `invFun`; it does not prove choice is necessary for the
mathematical theorem or make the branch membership decision computable.

## domain-formal-norm-transport

`sup_euclidean_comparison` proves for every natural dimension and every
`x : Fin d → ℝ` that the default Pi norm satisfies
`‖x‖ ≤ ‖WithLp.toLp 2 x‖ ≤ sqrt(d)*‖x‖`. The second carrier has the actual
Euclidean norm. The proof uses real sums of squares, not a finite sample of
vectors. `zero_dimension` proves both norms vanish for arbitrary empty
vectors. `coordinate_sharp` proves both norms equal one at each coordinate
unit vector; `all_ones_sharp` proves the Euclidean norm of all ones is
`sqrt(d)` for every dimension, and `sup_ones` proves its sup norm is one for
positive dimensions. These witnesses establish sharpness of the displayed
positive-dimensional constants. `two_ones_diagnostic` checks the exact
counterexample to preserving a reverse unit bound in dimension two. The
zero-dimensional bound is valid with zero as the least nonnegative constant;
no nonempty-coordinate hypothesis is silently applied there. These declarations
do not audit unrelated operator bounds or every consumer in another project.

## compute-domain-primal-dual

`Primal x y` is precisely `x,y≥0`, `x+y≥4`, `3x+y≥6`; `Dual u v` is
`u,v≥0`, `u+3v≤3`, `u+v≤2`. All four variables are unrestricted real
numbers until those premises are supplied. `lp_weak_duality` proves
`4u+6v≤3x+2y` from these original inequalities by nonnegative products.
`lp_optima` checks feasibility of `(1,3)` and `(3/2,1/2)` and proves the
universal primal lower bound and dual upper bound nine. Direct substitution
gives objective nine at these witnesses. `lp_primal_unique` and
`lp_dual_unique` prove the unique respective coordinates whenever their
objective is nine. This is the full real LP result, with no reliance on a
solver status or bounded enumeration. It does not certify any external solver
parser or numerical reconstruction implementation.

## compute-domain-infeasible-dual-audit

`scalar_invalid_dual` checks that the proposed primal two is feasible while
the proposed multiplier two violates the actual dual interval `[0,1]`.
`scalar_weak_duality` proves the real scalar dual bound for arbitrary feasible
primal and dual values. `scalar_optimum` establishes feasibility and the
universal optimum bounds at one, and `scalar_unique` proves the only feasible
primal with objective at most one is one. Objective values here are the
variables themselves; equality of the candidate numbers cannot replace the
failed dual constraint. No solver was invoked.

## compute-domain-exact-smt

`rational_sole_solution` proves, for every real `x`,
`(x ≠ 3 ∧ (x²-9)/(x-3)=5) ↔ x=2`. It retains the original denominator guard,
uses its nonzero consequence to multiply through, rejects the spurious root
three, and verifies two in the original expression. This covers the rational
equation subtask of the broader exact-SMT case; it does not claim to formally
verify that case's separate nonlinear integer/SMT model or solver pipeline.

## Limits

This record binds theorem statements and their source-facing scope; it is not
a benchmark of skill improvement, a proof of every domain prompt, a verified
runtime solver, or an independent implementation of Lean's kernel. The external
Mathlib checkout/cache is a reproducible validation dependency, not a vendored
repository package. No performance benchmark or unrelated Lean module check
was performed.
