# Finite topology and graph computations

Use for explicit graphs, finite simplicial complexes, or a declared filtration
constructed from finite data. Separate the finite combinatorial object from
any unknown space or continuous operator it is intended to approximate.

## Choose and validate the finite object

For a graph, preserve isolated vertices, directedness, loops, multiplicity,
weights, capacities, and stable vertex/edge identifiers. An undirected copy
can create reverse reachability; an omitted isolated vertex changes component
counts. State whether edge weights mean distance, strength, or capacity.

For a filtered simplicial complex, list every simplex and all faces with
filtration no greater than the simplex. Specify coefficient field, dimension
cutoff, scale convention, and endpoint treatment. Repairing a filtration
changes input data and must be reported.

For point-cloud complexes, state metric/units and construction: a distance
threshold in a Rips complex differs from a ball-radius convention. Triangle
inequalities need proof if a theorem requires a metric; arbitrary dissimilarity
data need not satisfy them. Sampling assumptions are needed before inferring
the topology of an unobserved space.

## Boundary-matrix computation

Choose orientations and bases for simplex chain groups over a stated field.
Build `d_k` from signed codimension-one faces and check `d_(k-1)*d_k=0`.
Then

```text
beta_k = dim(C_k) - rank(d_k) - rank(d_(k+1)).
```

This follows from rank-nullity and `image(d_(k+1)) subset kernel(d_k)`.
Over `F2`, signs coincide and elimination is exact XOR arithmetic. Over another
prime field, use modular arithmetic and nonzero pivot inversion. Composite
moduli do not form fields, so field rank elimination needs another method.

For persistence, order simplices by nondecreasing filtration with faces before
cofaces on ties. Reduce boundary columns using earlier columns, preserving
the represented boundary span and pivot uniqueness. Pair the pivot row's
simplex with the reducing column's simplex. A complete implementation must
account for unpaired births and zero-length bars under the chosen convention.

## Worked filtered square

Use vertices `a,b,c,d` at filtration zero. Insert perimeter edges `ab,bc,cd,da`
at one, diagonal `ac` at two, and triangles `abc,acd` at three. Work over `F2`
with half-open persistence intervals.

At level one the perimeter graph has four vertices and four edges. Its boundary
map has rank three, so `beta_0=1`, `beta_1=4-3=1`. At level two, adding the
diagonal increases edge count to five without changing rank, so `beta_1=2`.

In edge order `(ab,bc,cd,da,ac)`, the triangle boundaries are

```text
d2(abc)=(1,1,0,0,1)
d2(acd)=(0,0,1,1,1).
```

They are independent. At level three, `rank(d2)=2`, `beta_1=5-3-2=0`,
and `beta_2=2-2=0`. The two one-dimensional intervals are `[1,3)` and `[2,3)`.
Their endpoints can also be checked by following the perimeter cycle and
the newly independent diagonal cycle through the filtration.

Computing only the one-skeleton instead gives two infinite one-dimensional
bars after level two. That is correct for the truncated complex, but not for
the full specified complex. To determine deaths in dimension `k`, include
the relevant `(k+1)`-simplices.

## Graph spectral calculation with an exact oracle

For a finite undirected graph with nonnegative symmetric weights, the
combinatorial Laplacian satisfies

```text
z^T L z = sum_{undirected edges uv} w_uv*(z_u-z_v)^2.
```

Hence its kernel consists of vectors constant on each connected component
of the positive-weight support. Zero-weight edges do not enforce equality.
For the four-vertex unit-weight cycle in cyclic vertex order, the Laplacian is

```text
[[2,-1,0,-1],[-1,2,-1,0],[0,-1,2,-1],[-1,0,-1,2]].
```

The vectors `(1,1,1,1)`, `(1,0,-1,0)`, `(0,1,0,-1)`, and `(1,-1,1,-1)`
have eigenvalues zero, two, two, and four respectively. They are independent,
so this is the full spectrum.
It confirms a one-dimensional kernel and connectivity of the stated graph.
An arbitrary numerical “near zero” cutoff does not prove exact disconnection.
Directed Laplacians and negative weights require different arguments.

## Cost and execution checks

Dense boundary elimination is cubic in matrix dimensions in a simple field
operation model, with quadratic storage; sparse reduction can behave very
differently. A Rips complex on `n` points can contain exponentially many
simplices. A cap on scale or dimension bounds the task performed, not the
topology of an omitted full complex.

Finite graph searches take adjacency-dependent work; see
[graph constructions](../../math-algorithms/references/graph-optimization.md)
for witness and negative-certificate proofs. Dense spectral solves are
typically cubic arithmetic work; sparse eigenvalue approximations need
residual and convergence analysis rather than a universal cost slogan.

If using an installed graph/topology library, check graph type, field support,
highest-dimension options, and interval conventions in its matching reference.
Retain infinite deaths explicitly rather than losing them in an invalid numeric
serialization. Compare ranks, Euler characteristic, or an exact small complex
with the reported output. Record executed status separately from derivations.

## Source locators

Supplied `math-skills-main` conceptual inputs:

- `compute-topology-with-gudhi/SKILL.md`, filtration, field, and coface scope;
  `references/library-playbook.md`, persistence acceptance conditions.
- `compute-topology-with-gudhi/scripts/example.py`, `rank_f2` and the independent
  boundary-rank oracle. The source example uses a triangle, not this square.
- `analyze-graphs-with-networkx/references/library-playbook.md`, graph-model
  semantics; `scripts/graph_report.py`, `compute`, finite simple-graph limits.
- `research-spectral-graph-theory/references/domain-playbook.md`, Laplacian
  normalization and finite-operator hypotheses.

The square and cycle computations above are exact mathematical derivations;
no library execution or inference about an unknown continuous space is claimed.
