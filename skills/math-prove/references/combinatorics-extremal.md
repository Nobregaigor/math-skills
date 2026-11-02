# Counting, extremal constructions, designs, and matroids

Use for exact counts, sharp finite bounds, incidence constructions, and greedy
claims based on exchange. Fix whether objects are labeled, ordered, repeated,
or identified under a symmetry before choosing the counting argument.

## Select an argument with a checkable inverse or bound

| Task | Useful method | Completion condition |
| --- | --- | --- |
| Count an encoded family | bijection | inverse maps preserve every defining condition |
| Recursive decomposition | recurrence or formal series | disjoint exhaustive cases and initial values |
| Count symmetry classes | fixed-point counts | correct group action and stabilizers |
| Extremal maximum | universal inequality plus construction | matching bound and feasible extremizer |
| Incidence design | algebraic construction or exact pair counts | every required incidence, not just totals |
| Greedy optimization | exchange argument | actual matroid axioms and objective class |

For coefficient extraction, distinguish formal power series from analytic
generating functions. Formal coefficient identities need no convergence, but
evaluation at a number or asymptotic singularity analysis introduces new conditions.

## Worked sharp bound: triangle-free graphs

Let `G` be a simple triangle-free graph on `n>0` vertices with `m` edges.
For every edge `uv`, the neighbor sets `N(u)` and `N(v)` are disjoint:
a common neighbor would make a triangle. Thus `d(u)+d(v)<=n`.
Summing over edges counts each vertex degree exactly `d(v)` times, giving

```text
sum_v d(v)^2 = sum_{uv in E}(d(u)+d(v)) <= m n.
```

By Cauchy-Schwarz and the degree sum, `(2m)^2 <= n sum_v d(v)^2`.
If `m=0`, the desired bound is immediate. Otherwise combining and dividing
by positive `mn` gives `4m<=n^2`, hence `m<=floor(n^2/4)`.

The complete bipartite graph with part sizes `floor(n/2)` and `ceil(n/2)`
has exactly `floor(n^2/4)` edges and no triangle, attaining the bound.
This proves the maximum value; classifying every equality case would require
tracking equality in the inequalities and is a separate conclusion.

## Chain counting and antichains

For a family of subsets, use the Boolean-lattice order when containment matters.
A maximal chain can be encoded by a permutation of the ground set.
A subset of size `k` lies on `k!(n-k)!` such chains.
If the family is an antichain, each maximal chain meets it at most once.
Double-counting chain-family incidences then yields a weighted inequality
`sum_{A in F} 1/binomial(n,|A|)<=1`.

To convert that to a cardinal bound, compare every denominator with the largest
binomial coefficient. A complete middle layer supplies an attaining construction.
The proof depends on the family being an antichain; pairwise distinct subsets
alone do not prevent several from appearing on one chain.

## Symmetry and designs

For a finite group action, count fixed objects of every group element and
average to count orbits. Dividing by the group order without fixed-point counts
is valid for a free action, where every stabilizer is trivial.

A `2-(v,k,lambda)` design requires each unordered pair of distinct points to
occur in exactly `lambda` blocks. The equations `b k=v r` and
`r(k-1)=lambda(v-1)` are necessary incidence counts, not a construction theorem.
Specify whether repeated blocks are permitted.

### A small algebraic construction

Take the seven nonzero vectors of `F_2^3` as points. For distinct nonzero
vectors `u,v`, use the three-point block `{u,v,u+v}`.
Each block is the nonzero part of their two-dimensional span.
Every pair determines exactly that span and hence exactly one block.
There are `binomial(7,2)=21` pairs and three pairs per block, so there are
seven distinct blocks. A point occurs with six other points, two per block,
so its replication number is three. This constructs a `2-(7,3,1)` design.

For a finite certificate, list the points and blocks and check every pair
count exactly. Uniform block size and replication alone can miss pair imbalance.

## Matroid exchange and the correct greedy task

For a finite ground set, verify the empty set, heredity, and augmentation.
For a linear representation, specify the field and prove the selected-column
independence condition. Determinants can change when the field characteristic changes.

For maximum-weight bases, descending greedy may accept negative weights when
needed to complete a basis. For maximum-weight independent sets of unrestricted
size, discard negative-weight elements or use a compatible modified procedure.
These are distinct objectives.

An exchange proof can maintain an optimal basis containing the greedy prefix.
At each accepted element, use basis exchange to remove an element of no larger
weight while preserving a basis and the already fixed prefix. State the exact
exchange lemma supporting that step rather than treating heredity as sufficient.

The hereditary family `{empty,{a},{b},{c},{b,c}}` with weights `5,3,3`
defeats descending greedy: `{a}` weighs five while `{b,c}` weighs six.
It fails augmentation from `{a}` to `{b,c}`, identifying the missing structure.

## Verification and edge cases

Check zero-sized objects and the convention for an empty family. In a recurrence,
one empty object and no objects give different initial values.
In a construction, verify both admissibility and the claimed count; an enumeration
can accidentally count several labels for the same object.

Finite searches can verify a candidate or exhaust a proven complete class.
For an extremal theorem over all sizes, a finite table leaves the universal
bound and a size-parameterized construction to prove.
Use [graph and spectral reasoning](graph-spectral.md) when the key obstruction
is connectivity or an operator rather than counting alone.

## Source locators read

Original synthesis from `math-skills-main`; each directory supplied
`references/domain-playbook.md`, `references/method-selection.md`,
and `references/acceptance-cases.md`:

- `research-combinatorics/`
- `research-combinatorial-designs/`
- `research-matroid-theory/`
