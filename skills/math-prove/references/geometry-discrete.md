# Discrete and computational geometry

Use for finite point sets, convex representations, incidence counts, and robust
geometric constructions. State ambient and affine dimension, exact input model,
and treatment of duplicate or degenerate objects before using a geometric theorem.

## Choose a certificate matching the question

| Claim | Positive certificate | Needed additional work |
| --- | --- | --- |
| Point in a convex hull | nonnegative coefficients summing to one | reproduce the point exactly |
| Point outside a finite convex hull | separating affine functional | inequality for every input point |
| Orientation | determinant sign | exact arithmetic or certified error bound |
| Segment intersection | parameters in the closed unit intervals | collinear overlaps and endpoint contacts |
| Convex hull output | ordered boundary plus support inequalities | retain the requested collinear points and labels |
| Optimal packing | feasible configuration and matching upper bound | boundary, periodicity, and infinite-volume scope |

An incidence pattern may be abstract. Realizability by points or hyperplanes
requires its own construction; satisfying some combinatorial counts is insufficient.

## Worked membership and separation

Let the triangle vertices be `A=(0,0)`, `B=(4,0)`, `C=(0,2)`.
For `p=(1,1)`, the weights `(1/4,1/4,1/2)` are nonnegative, sum to one,
and yield `p=(1/4)A+(1/4)B+(1/2)C`. This proves membership exactly.

The linear functional `ell(x,y)=x+2y` is at most four on each vertex and
therefore on every convex combination. At `q=(3,1)` it is five, so `q`
is outside. This is a separating certificate, independent of a plotted picture
or a numerical optimizer's status.

For exact rational data, both certificate types need only rational equations
and inequalities. The theorem that these checks imply membership or exclusion
is a short linearity argument; discovering the coefficients can remain external.

## Sparse convex representations

Suppose `p=sum_i lambda_i v_i` is a convex representation in `R^d` with more
than `d+1` positive coefficients. The augmented vectors `(v_i,1)` are linearly
dependent, so choose nonzero coefficients `a_i` with
`sum_i a_i v_i=0` and `sum_i a_i=0`.
The `a_i` have both positive and negative entries.

Set `t=min_{a_i>0} lambda_i/a_i` and replace `lambda_i` by
`lambda_i-t a_i`. Their sum and represented point stay fixed, all coefficients
remain nonnegative, and at least one positive coefficient becomes zero.
Repeat until at most `d+1` remain. This proves the finite convex-hull sparsity
bound and supplies a terminating support-reduction procedure.

For rational vertices and coefficients, choose a rational null vector by exact
linear elimination; all updated coefficients stay rational. Termination follows
from strictly decreasing support size, independently of numerical conditioning.
An algorithm to find the initial feasible representation is a separate task.

## Robust orientation and intersection

For planar points, evaluate
`orient(A,B,C)=det(B-A,C-A)`.
A nonzero sign gives the side of the directed line. Zero gives collinearity,
not membership in a segment: also test coordinate bounds or a dot-product
condition. Duplicates should have an explicit policy.

For nonparallel segments `A+s(B-A)` and `C+t(D-C)`, solve the two-by-two
linear system for `s,t`; intersection requires `0<=s,t<=1` when endpoints
count. If the determinant vanishes, handle parallel disjoint lines or a
collinear overlap separately. Division by zero is a branch, not a perturbation.

For floating coordinates, distinguish exact encoded binary numbers from uncertain
measurements. A filtered predicate can certify a sign with a rounding-error
bound and fall back to exact arithmetic when inconclusive. A fixed epsilon
without such a model can change orientation under rescaling.

## Hulls and incidence arrangements

A hull algorithm must define whether all collinear boundary points are returned
or only extreme vertices. A consistent turn predicate and duplicate policy are
part of correctness. Check that the polygon encloses every input point and
that its reported edges have the claimed supporting-line directions.

An arrangement formula that counts one intersection per pair of lines counts
distinct points only under suitable nonparallel and nonconcurrent hypotheses.
With `r` lines through one point, `binomial(r,2)` pairs share a single point.
Multiplicity data can repair the counting model without pretending general position.

For packing and covering, state whether the region is bounded, the arrangement
is periodic, or a density limit is used. A finite feasible packing proves a
lower bound on a maximum; optimality needs a universal upper bound in the
same model. Boundary effects cannot be discarded without a limiting argument.

## Dimension and separation cautions

Use affine dimension where a theorem depends on the span of the input points.
Points on one line in `R^5` retain one-dimensional affine geometry.
For strict separation, verify the sets and theorem satisfy the required
closedness, compactness, disjointness, or relative-interior hypotheses.
Non-strict support at a boundary point is a different statement.

A rational certificate can be exact for rational input while failing to describe
the physical geometry of measured points with uncertainty. In that setting,
return a robust conclusion for the entire uncertainty set or an unresolved sign.

## Verification route

Check barycentric coefficients, separator values, orientation determinants,
intersection parameters, and hull support inequalities on the original inputs.
For an optimized algorithm, compare its output with these semantic certificates
instead of relying only on the internal sweep or stack trace.
Use [algebra computation](algebra-computation.md) for exact nullspaces and
[algorithm design](../../math-algorithms/methods/design.md) for resource guarantees.

## Source locators read

Original synthesis from `math-skills-main`; each directory supplied
`references/domain-playbook.md`, `references/method-selection.md`,
and `references/acceptance-cases.md`:

- `research-discrete-geometry/`
- `research-computational-geometry/`
