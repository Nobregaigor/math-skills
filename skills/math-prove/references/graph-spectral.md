# Graph structure and spectral arguments

Use for graph witnesses, connectivity obstructions, flows, and Laplacian
calculations. Specify directedness, loops, parallel edges, finite scope, and
weights. A change in these conventions can invalidate the chosen theorem.

## Choose a structural witness before a numerical surrogate

For reachability, an ordered walk with correct endpoints certifies a positive
answer once each directed edge is checked. To certify absence, a set containing
the source and excluding the target can suffice if every outgoing edge from
that set stays inside it. Prove this by induction on walk length.

For Euler trails, degree balance is only part of the argument; also check the
appropriate connectivity of the nonisolated support. Directed graphs require
their own balance and reachability formulation. Isolated vertices need not
prevent an edge-covering trail.

For flows, verify capacity bounds, conservation away from the terminals, and
the source/sink value. A cut of matching capacity supplies optimality through
weak duality. A path alone certifies neither maximum flow nor minimum cut.

## Laplacian hypotheses and normalization

Let the graph be finite and undirected, with symmetric weights `w_ij>=0` and
no loops for the formulas below. Set `A=(w_ij)`, `D_ii=sum_j w_ij`, and `L=D-A`.
For real `x`, expand and pair the off-diagonal terms to obtain

```text
x^T L x = sum_{i<j} w_ij (x_i-x_j)^2.
```

Every term is nonnegative. The expression vanishes exactly when coordinates
agree across every positive-weight edge, hence on each connected component
of the positive-weight support. Its kernel has one independent constant vector
per component. Zero-weight edges do not connect components for this conclusion.

For positive degrees, `D^(-1/2) L D^(-1/2)` is the normalized Laplacian.
An isolated vertex makes `D^(-1/2)` undefined there unless a convention is
specified. State that convention before counting zero eigenvalues.
Similarity to a random-walk operator applies on the positive-degree support.

## Worked spectrum from a symmetric decomposition

Take the unweighted four-cycle with vertices in cyclic order.
Its Laplacian is

```text
L = [[ 2,-1, 0,-1],
     [-1, 2,-1, 0],
     [ 0,-1, 2,-1],
     [-1, 0,-1, 2]].
```

The vectors `(1,1,1,1)`, `(1,0,-1,0)`, `(0,1,0,-1)`, and
`(1,-1,1,-1)` are mutually orthogonal and nonzero. Direct multiplication
gives eigenvalues `0,2,2,4`, respectively. Four independent vectors span
the full four-dimensional space, so this is the complete spectrum.

The energy identity also proves the zero eigenspace is precisely the constants,
independently certifying connectivity. The second eigenvalue is two under
this unnormalized convention; multiplying all edge weights by `c>0` multiplies
all eigenvalues by `c` without changing connectivity.

## Variational bounds and discrete rounding

For a connected graph with `n>=2`, the second eigenvalue satisfies the minimum
Rayleigh quotient over nonzero vectors orthogonal to constants. To apply it,
use the symmetric real spectral theorem and normalize with the same norm.
On a disconnected graph the minimum can be zero even after removing the
single global constant direction.

An indicator of a vertex subset gives a quotient involving its cut size and
cardinality. A spectral relaxation optimizes over more vectors than discrete
indicators, so its value is a bound rather than a cut construction.
If thresholding an eigenvector, specify how ties are handled, prove a cut is
produced, and establish any approximation ratio separately.

For a complete bipartite graph with one common edge weight, exploit three invariant spaces:
vectors supported on one part with coordinate sum zero; their analogues on
the other part; and vectors constant on each part. The last space reduces
the calculation to a two-by-two matrix. Prove these spaces span before
claiming the eigenvalue list is complete.
Arbitrary cross-edge weights need not preserve these spaces; compute the
actual weighted matrix or prove the additional symmetry being used.

## Bounds and certificates for negative results

A failed Hamiltonian heuristic gives no absence proof. An obstruction theorem
can suffice if all its hypotheses hold; otherwise use a finite complete search
with coverage and pruning justified for the actual graph.

For shortest paths with nonnegative edge costs, a candidate walk gives an
upper bound. A potential function satisfying every directed edge inequality
can give a lower bound by telescoping. Matching the bounds certifies optimality.
Define potential signs and the zero-edge case explicitly.

## Failures that expose hidden assumptions

The graph consisting of two vertices and one negative-weight edge has a
negative Laplacian eigenvalue, so nonnegative-energy reasoning needs its sign
assumptions. One negative edge amid positive ones need not make the whole
Laplacian indefinite. A directed Laplacian need not be symmetric
and does not inherit the preceding orthogonal decomposition theorem.

A numerically tiny eigenvalue may be an exact zero or a small positive value.
Inspect exact support or use a validated spectral bound that resolves the
distinction. Increasing a tolerance can change an inferred component count
without changing the graph.

## Verification route

Keep the explicit vertex set, including isolates, and exact edge weights.
For a spectral certificate, provide a complete independent eigenbasis or an
exact characteristic polynomial together with justified root information.
For structure, return a walk, spanning forest, closed set, or cut with its
defining inequalities. Verify against the original graph rather than only
against a transformed adjacency matrix.

Use [extremal counting](combinatorics-extremal.md) for sharp edge bounds and
[algebra computation](algebra-computation.md) for exact matrix checks.

## Source locators read

Original synthesis from `math-skills-main`; each directory supplied
`references/domain-playbook.md`, `references/method-selection.md`,
and `references/acceptance-cases.md`:

- `research-graph-theory/`
- `research-spectral-graph-theory/`
