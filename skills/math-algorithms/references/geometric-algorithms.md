# Robust planar constructions

Use for orientation, segment predicates, or convex hulls of explicit planar
points. State whether coordinates are exact integers/rationals, stored floating
values treated as exact inputs, or measurements with uncertainty. These are
different models even when printed coordinates look identical.

## Predicate before construction

For points `a,b,c`, define

```text
orient(a,b,c)=(b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x).
```

Its sign distinguishes left turn, right turn, and collinearity. For exact
integer/rational inputs, compute the sign exactly. A floating filter needs a
proved rounding-error bound and exact fallback when the bound cannot decide
the sign. An arbitrary epsilon is a geometric policy, not such an error bound.

Collinearity alone does not prove segment membership. Also require both
coordinates of the candidate to lie between the endpoints. For segment
intersection, handle proper crossings, endpoint contact, collinear overlap,
and zero-length segments. The two opposite-orientation tests alone address
only the nondegenerate proper-crossing case.

For example, `a=(0,0)`, `b=(2,1)`, `c=(6,3)` are collinear, but `c` is outside
segment `ab`. A predicate claiming otherwise can corrupt a hull or arrangement.

## Monotone-chain hull with an explicit boundary policy

Input is a finite multiset of exact planar points. Desired output is the
counterclockwise extreme vertices, with duplicates and collinear interior
boundary points removed. Preserve a different policy only with changed tests.

1. Sort distinct points lexicographically.
2. Scan left to right for the lower chain. Before appending `p`, repeatedly
   remove the current last point while the last two points and `p` have
   orientation at most zero.
3. Scan right to left with the same rule for the upper chain.
4. Concatenate chains, omitting their duplicated endpoints.

Handle zero, one, and two distinct points separately. If all points are
collinear, return the two extreme endpoints rather than an apparent polygon.
If every boundary point must be retained, the strictness and output joining
policy need an explicit variant; simply preserving duplicates is insufficient.

## Correctness invariant

After each lower scan prefix, the stack describes its lower convex envelope
from the lexicographic minimum to the latest point. Its consecutive turns are
strictly left. A removed middle point lies on or above the replacement chord,
so it cannot remain a strict lower extreme of that prefix. Repeating the test
restores convexity after the new point arrives.

Induction on the sorted prefix proves the lower-envelope claim, not merely
that the stack is locally convex. The reverse scan proves the upper envelope.
Their union encloses every input point and uses only input vertices, so its
convex hull equals the input hull. This last inclusion argument is essential:
a small convex polygon can have correct turns while omitting distant points.

## Worked hull and certificate

```text
input: (0,0),(4,0),(4,3),(0,3),(2,1),(2,0),(0,0)
extreme hull: (0,0),(4,0),(4,3),(0,3)
```

The duplicate origin is removed. `(2,0)` is a nonextreme boundary point and
`(2,1)` is interior. Every input point lies in the four half-planes
`y>=0`, `x<=4`, `y<=3`, `x>=0`. The proposed rectangle's vertices are input
points, proving hull equality. The shoelace sum is twenty-four, so area is
twelve.

For a general nondegenerate proposed hull, check distinct input vertices,
simple counterclockwise convex ordering, and inclusion of every input point
in every left edge half-plane. These checks establish both containments.
Checking only area or orientation of one triple is much weaker.

## Cost and exactness

Sorting takes `O(n log n)` comparisons. Each point is pushed once and popped
at most once per scan, giving `O(n)` orientation calls after sorting. A simple
certificate check against `h` hull edges uses `O(nh)` orientation calls, plus
ordering/simple-polygon validation as implemented.

With integer coordinates of at most `B` bits, differences, products, and the
determinant have `O(B)` bits up to constant factors. Charge the actual integer
multiplication and comparison costs. Rational coordinates add denominator
growth and normalization; clearing denominators must preserve their signs.
Large decimal-to-float conversion before the predicate can destroy exactness.

For `a=(0,0)`, `b=(1,1)`, `c=(2,2+delta)` with exact `delta>0`, orientation is
`delta`. If the final ordinate rounds to two, a floating computation instead
sees zero. Increasing a tolerance cannot recover discarded input information.
For uncertain measurements, return the set of geometrically possible outcomes
or a justified robust classification, not a fabricated exact topology.

Sweep-line intersections and higher-dimensional hulls require additional
event, degeneracy, and output-size arguments; this planar procedure does not
supply them. Use [computation](../../math-compute/methods/experiment.md) for an
executed predicate experiment while retaining the exact input interpretation.

## Source locators

Conceptual inputs from supplied `math-skills-main`:

- `research-computational-geometry/references/domain-playbook.md`, exact
  predicates, degeneracies, and uncertain coordinates.
- `research-computational-geometry/references/acceptance-cases.md`, nearly
  collinear floating classification; `references/method-selection.md`.
- `research-computational-geometry/scripts/planar_geometry.py`, `cross` and
  `compute`, exact rational orientation, hull scan, and shoelace area.

The rectangle example and proof obligations here are independent derivations;
no source helper execution or broad computational-geometry coverage is claimed.
