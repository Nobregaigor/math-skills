# Choose and connect formal mathematical representations

Use when a proof's carrier, norm, quotient, function space, measure, or numeric
representation determines which theorem applies. This guide is Lean-oriented;
all declaration names are search leads to verify in the project's pinned library.

## Expose the semantic map

Write the mathematical object, formal carrier, interpretation map, and the
property to transport. An equivalent topology does not identify two norms,
an isomorphic vector space does not identify the represented matrices, and
almost-everywhere equality does not give pointwise equality everywhere.

| Mathematical obligation | Suitable interface to inspect | Required transport |
| --- | --- | --- |
| Inner products, orthogonality, Euclidean balls | Euclidean/inner-product space | Coordinates and exact norm normalization |
| Coordinatewise inequalities or finite arrays | Function/Pi carrier | Norm comparison when an analytic estimate uses another norm |
| Integration and completeness of function spaces | Bundled `Lp` elements | Measurable representatives and almost-everywhere equality |
| Entrywise matrix calculation | Matrix/Pi representation | Coefficient domain, indices, finite sums, and measurability |
| Quotient object | Established quotient or quotient module | Representative independence and characterization |
| Exact arithmetic certificate | Integer/rational data | Parser meaning, target identity, and exact equality |

## Worked transport: sup and Euclidean norms

For `x` in `R^d`, let `a=max_i |x_i|` and `b=sqrt(sum_i x_i^2)` when `d>0`.
Every summand is nonnegative, so `|x_i|^2 <= b^2`; hence `a<=b`.
Also every `x_i^2<=a^2`, so `b^2<=d*a^2` and `b<=sqrt(d)*a`.
For dimension zero both norms are zero; handle that branch directly.

Thus a bound `||x||_infinity<=C` yields `||x||_2<=sqrt(d)*C`, rather than the
same dimension-independent constant. The vector `(1,1)` gives sup norm `1`
and Euclidean norm `sqrt(2)`, exposing an invalid literal norm substitution.

In a formal proof, establish these comparison lemmas once at the carrier seam.
Use a linear equivalence for algebra and a continuous linear equivalence when
topological transport is needed. An equivalence is not automatically an isometry.
Changing a carrier to improve elaboration requires auditing every consumed norm
and constant as well as checking downstream source files.

## Function spaces, quotients, and weak equations

For an `Lp` class, first prove an identity for representatives outside a null
set, then lift it through the quotient's extensionality mechanism. A point value
is generally not well-defined on an almost-everywhere class. Trace or evaluation
requires the additional structure or regularity of its theorem.

For a mean-zero Neumann problem, choose the gauge or quotient by constants.
Establish boundedness and coercivity of the bilinear form on that carrier;
coercivity uses a Poincaré–Wirtinger inequality, which needs hypotheses such as
a bounded connected Lipschitz domain (on a disconnected domain, a function that
is a different constant on each component can have mean zero and zero gradient).
Then solve the weak equation through the available Hilbert-space theorem.
The data must satisfy the compatibility condition (for `-Δu=f`, `∂u/∂n=g`:
`∫_Ω f + ∫_∂Ω g = 0`); without it the right-hand side is not defined on the
quotient and the equation holds only against mean-zero test functions.
Transport the solution back and prove the gauge and weak equation. Solving a
problem on a closed constraint subspace does not automatically produce a
representative with an unrelated trace condition.

For closed subspaces transported across an equivalence, identify whether a
preimage or image is required and prove membership through that map. A continuous
functional vanishing on generators vanishes on their closed linear span: its
kernel is closed and contains the generators. This provides an abstract proof
without repeatedly unfolding closure at every use.

## Measure-valued and matrix-valued objects

Check the measurable-space and normed-space structures independently. A carrier
may have one without the Borel compatibility needed by an integration theorem.
For a matrix-valued integral, prove integrability of the full object when the
library supports it, then project to entries. Conversely, finite entrywise
integrability can be assembled through the finite Pi interface.

Restricted measures and scalar multiples require explicit measure identities.
An equality of formula text does not resolve a different restricted domain.
For extended nonnegative quantities, establish finiteness before using `toReal`
as a real-valued norm; an inequality after conversion may hide an infinite input.

For a local random observable, prove measurable factorization through the
restriction map. Semantic locality alone is insufficient for an independence
theorem about sigma-algebras. Separate finite combinatorial decompositions
from probability estimates so the formal interface exposes their assumptions.

## Verification

Check the exact exported theorem at the intended carrier and norm. Test zero
dimension, singular objects, null-set conventions, and default typeclass choices.
Use [statement auditing](proof-dependencies-and-audit.md) when a representation
change touches a source-facing constant, and
[performance diagnosis](elaboration-and-regressions.md) when the reason for the
change is elaboration cost. A speed improvement supplies no semantic evidence.

## Source trail

Original synthesis using supplied `LeanAutoformalizationSkills-main`:
`skills/lean-learnings/references/advanced_analysis_patterns.md`,
`skills/lean-learnings/references/Lean4_EuclideanSpace_Elaboration_Guide.md`, and
`skills/lean-project-architecture/references/project-architecture.md`.
The finite norm calculation is derived here. The function-space routes are
proof designs, not claims that particular Mathlib declarations were compiled
for every described construction.
