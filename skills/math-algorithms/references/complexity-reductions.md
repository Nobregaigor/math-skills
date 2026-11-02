# Encodings, verifiers, and reductions

Use when classifying an algorithm's resources or transferring a decision,
search, counting, approximation, or parameterized guarantee. State the exact
variant before using a reduction intended for another one.

## Establish the resource statement

Define encoded input length `L`, including numbers, indices, precision,
dimensions, and any explicit graph or table. Name the computation model:
bit operations, word operations, comparisons, arithmetic operations, queries,
or oracle calls. State how an output is represented and how large it can be.

For a deterministic upper bound, count generated states and their actual
transition work. An `O(nT)` table with binary `T` is pseudopolynomial, even if
every entry is Boolean. An algorithm polynomial in the number of entries is
not necessarily polynomial in their bit lengths or in implicit input size.

For NP membership, provide a polynomial-length certificate and a deterministic
polynomial-time verifier in `L`. A real-valued witness of unbounded precision
does not qualify merely because its equations look short. An exponentially
large explicit object can require a different certificate or a larger class.

## Many-one reduction obligations

To reduce decision problem `A` to `B`, construct `f` such that

```text
x is YES for A iff f(x) is YES for B.
```

Prove both directions, total construction on the declared input domain,
polynomial output size, and polynomial construction cost. To transfer known
hardness to `B`, the known hard problem must be the source `A`. A reduction
`B -> A` instead supplies an algorithm for `B` given an algorithm for `A`.

Keep promises and parameters visible. A reduction that violates the target
promise, multiplies the parameter by input size, or preserves only approximate
values may not establish the claimed form of hardness. A counting reduction
needs to control witness multiplicities, not only existence.

## Worked construction: three-literal CNF to clique

Input is a CNF formula with `m>=1` clauses, each containing exactly three
literal occurrences. Build one vertex `(clause, occurrence)` for each
occurrence. Join two vertices exactly when they are in different clauses and
their literals are not complementary. Set target clique size to `m`.

There are `3m` vertices and at most `9m(m-1)/2` edges. A direct pair test
constructs the graph in polynomial time; comparing literal labels incurs
their encoding cost. Occurrences remain distinct even when the same literal
appears repeatedly.

**Forward direction.** From a satisfying assignment select one true occurrence
per clause. Distinct selections are in different clauses, and two true literals
cannot be complementary, so every selected pair is adjacent. They form an
`m`-clique.

**Reverse direction.** A clique contains at most one vertex from any clause,
so an `m`-clique selects exactly one per clause. No selected literals are
complementary. Assign their variables consistently to make all selections
true, and assign all other variables arbitrarily. Every clause is satisfied.

Worked formula:

```text
(u or v or w) and (not u or v or not w) and (not v or w or u)
```

The occurrence set `{first:u, second:v, third:w}` is a clique. Setting
`u=v=w=true` satisfies the original formula. The graph construction and both
proof directions apply to every input in the declared class, not just this
assignment.

A clique verifier checks `m` distinct vertex identities and every pairwise
edge. Its certificate takes polynomially many bits and its checks are
polynomial in the explicit graph size. Combining this construction with an
established hardness theorem for the source transfers that hardness; the
construction itself does not prove the source theorem or a class separation.

General CNF needs explicit treatment of empty clauses and other clause sizes.
Changing the construction to allow edges within a clause destroys the reverse
argument, since an alleged clique could choose several occurrences there.

## Search, counting, and optimization

A decision oracle can recover a witness only with a proved self-reduction or
another construction, including its query count and instance-size growth.
For satisfiability, fix one variable, query whether a satisfying extension
exists, and keep a feasible branch. Repeating for all variables uses linearly
many decision queries of polynomial size.

The clause-occurrence graph above is not a parsimonious count transformation:
one assignment can make several literals true in a clause and hence generate
several cliques. A YES/NO equivalence does not preserve the number of solutions.

For approximation transfer, specify feasible-solution maps, value inequalities,
and objective signs. An exact optimization reduction does not automatically
preserve approximation ratios. For randomized reductions, state the error
event and whether it is one-sided or two-sided.

## Parameterized construction: vertex cover

Given a finite simple undirected loopless graph and integer budget `k>=0`,
decide whether at most `k` vertices cover all edges. An uncovered edge `uv`
forces every cover to contain `u` or `v`. Branch on those two possibilities,
remove the chosen vertex and its incident edges, and decrease the budget.
An edgeless graph succeeds; a negative budget, or nonempty graph at budget
zero, fails. Induction on the remaining budget proves soundness/completeness.
The binary search tree has `O(2^k)` nodes, each processing polynomial graph
data, giving fixed-parameter time `O(2^k*(n+m))` for straightforward copying.

A useful preprocessing rule is forced selection: if `degree(v)>k`, every
size-at-most-`k` cover contains `v`, since excluding it requires all its
distinct neighbors. Remove `v`, record it for reconstruction, decrement `k`
(a negative budget proves NO), and reapply rules using the updated graph and
budget. Remove isolated vertices.
If the remaining graph has maximum degree at most the remaining `k`, any
`k`-vertex cover meets at most `k^2` edges. Thus `m>k^2` proves NO. Otherwise
there are at most `2m<=2k^2` nonisolated vertices, yielding an equivalent
quadratic-vertex kernel with the forced vertices stored separately.

For edges `va,vb,vc,vd,ab,pq` and budget three, `v` is forced. The residual
budget is two and the kernel has disjoint edges `ab,pq`; choose `a,p` and
restore `v`, obtaining a three-vertex cover. With initial budget two, forcing
`v` leaves budget one and two edges, so the edge bound rejects. Three disjoint
edges `vc,ab,pq` also witness that lower bound directly.

This argument depends on distinct-neighbor degree in a simple graph. Parallel
edges counted repeatedly would invalidate the forced rule as stated; loops
require their own forced-vertex handling. The kernel is an equivalent reduced
decision instance, not by itself a polynomial-time algorithm in unrestricted
input size. Its size bound concerns the remaining budget, not the original one.

## Lower bounds and empirical difficulty

A slow implementation is not a hard problem. Comparison lower bounds do not
apply unchanged when arithmetic or integer structure supplies stronger
operations. Parameterized, fine-grained, communication, and oracle lower
bounds retain their particular computational assumptions.

Report the construction, proof directions, encoding and cost bounds, applicable
source theorem, and remaining assumptions. If only a transformation is proved,
state exactly that. Use [algorithm analysis](../methods/analyze.md) for the
surrounding resource report.

## Source locators

Supplied `math-skills-main` conceptual inputs:

- `research-mathematical-complexity/references/domain-playbook.md`, “Select
  the method,” verifier size, reduction direction, and encoded cost.
- `research-mathematical-complexity/references/acceptance-cases.md`, reversed
  hardness reduction; `references/method-selection.md`, reduction obligations.
- `research-approximation-algorithms/references/method-selection.md`, feasibility
  after reduction or relaxation.

The explicit clause-occurrence construction and its proofs here are sufficient
for the stated equivalence; no external hardness fact is silently assumed.
