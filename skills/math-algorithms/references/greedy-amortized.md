# Exchange proofs and amortized costs

Use greedy construction only after proving a property that turns a local choice
into a global guarantee. Use amortized analysis to bound a sequence of actual
operations; it is neither an average over inputs nor a bound on every operation.

## Choose the exchange structure

| Feasible family | Candidate argument |
| --- | --- |
| Independent sets of a finite matroid | Augmentation/exchange and prefix rank |
| Spanning forests | Cycle or cut exchange for a minimum spanning tree |
| Unweighted interval scheduling (maximum count) by earliest finish | Replace an optimum's first interval while preserving its suffix |
| An arbitrary hereditary family | Exchange may fail; construct a counterexample before claiming optimality |

For a finite matroid, require the empty set, heredity, and augmentation:
if `A,B` are independent and `|A|<|B|`, some element of `B\A` augments `A`.
Heredity alone does not justify weighted greedy selection.

## Prove weighted matroid greedy

Sort elements in nonincreasing weight. Add an element exactly when it preserves
independence. After each prefix, the chosen set is maximal independent within
that prefix. Augmentation implies its size equals the prefix rank.

For nonnegative weights `w1>=...>=wn>=0`, set `w[n+1]=0`. For any independent
set `I`, its weight is

```text
sum_j (w[j]-w[j+1]) * |I intersect {first j elements}|.
```

Every coefficient is nonnegative. Greedy attains each prefix rank, which bounds
every independent competitor's prefix size, proving optimality. This also
explains why the actual feasibility family must satisfy the matroid axioms.

For a maximum-weight basis, every feasible answer has full rank, and descending
greedy continues even through negative weights. For an unconstrained-cardinality
independent set, omit negative weights; adding one can worsen the objective.
Zero-weight choices affect the witness, not the optimum value.

Worked linear matroid over the rationals:

```text
a=(1,0), b=(0,1), c=(1,1), d=(2,2)
weights: a:6, b:2, c:5, d:4
```

Rank is two. Greedy accepts `a,c`, then rejects `d` and `b`, giving eleven.
The parallel pair `c,d` is dependent; every feasible basis has two vectors.
The prefix ranks are `1,2,2,2` in weight order `a,c,d,b`, and greedy attains
all of them. Exact determinant or rank checks verify the claimed representation.
Changing coefficient field may change these independence statements.

Failure family: allowed sets are empty, all singletons, and `{b,c}`.
With weights `a:4,b:3,c:3`, descending greedy chooses `{a}` of weight four,
while `{b,c}` has weight six. Augmentation fails from `{a}` to `{b,c}`.
Changing tie-breaking cannot repair this example.

## Minimum spanning tree exchange

For a finite connected undirected weighted graph, Kruskal processes edges in
nondecreasing weight and adds an edge joining distinct forest components.
If a selected edge is absent from a compatible optimum tree, adding it creates
a cycle. That cycle contains another edge crossing the same component cut;
its weight is at least the selected edge's weight. Exchange preserves a tree
and does not increase cost. Induction yields an optimum extending the forest.

For triangle edge weights `ab=2,bc=3,ac=7`, choose `ab,bc`, cost five.
The cycle exchange rejects the weight-seven edge. A disconnected graph instead
has a minimum spanning forest; do not report a spanning tree of all vertices.

Sorting costs `O(m log m)` comparisons. Disjoint-set operations depend on the
chosen implementation; weighted independence-oracle matroid greedy instead
uses one oracle query per element after sorting. Include the oracle's cost.
Large rational weights make comparisons more than unit bit operations.

## Potential method for dynamic-array insertion

Consider an array starting empty with capacity one. An insertion into free
space costs one. When size equals capacity `C`, allocate capacity `2C`, copy
`C` entries, and write the new entry, at cost `C+1`. Elements have constant
copy cost in this model; allocation work must fit the stated cost accounting.

Set `Phi(n,C)=max(0,2n-C)`. Initially it is zero and it is always nonnegative.
For a nonresizing insertion its increase is at most two, so amortized cost
`actual + Phi_after - Phi_before` is at most three. At a resize `n=C`, the
old potential is `C` and the new potential is two, so amortized cost is
`C+1+2-C=3`. Telescoping gives total cost at most `3k` for `k` insertions.

```text
five insertion costs: 1,2,3,1,5; total=12
final size=5, capacity=8, potential=2
total amortized cost=12+2=14 <= 15
```

A single insertion can still cost linear time. Adding deletion and shrinking
requires another potential and resize policy; shrinking at the expansion
threshold can cause repeated copies. Copying variable-size objects also
changes the cost model.

## Return a usable proof

Give the invariant or exchange map, the exact objective class, all oracle and
ordering assumptions, and an actual operation cost. A greedy implementation
passing small examples does not establish exchange. A potential pays for work
only when its changes and nonnegative terminal contribution are proved.

## Source locators

Conceptual inputs from supplied `math-skills-main`:

- `research-matroid-theory/references/domain-playbook.md`, “Choose a branch”
  and the hereditary-family counterexample; `references/acceptance-cases.md`.
- `research-matroid-theory/scripts/check_matroid.py`, `compute`, explicit
  heredity and augmentation checks. Its exhaustive family input is not an
  efficient independence oracle for every represented matroid.
- `research-mathematical-complexity/references/method-selection.md`, resource
  preservation and algorithm-versus-observation distinction.

The prefix-weight derivation, four-column example, and potential calculation
above supply their own arguments; no source helper execution is asserted.
