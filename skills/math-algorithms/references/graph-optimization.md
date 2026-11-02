# Graph search, shortest walks, and flow certificates

Use for an explicit finite graph or a graph with a proved finite exploration
regime. Specify directedness, vertex coverage, parallel-edge identifiers,
self-loops, weights, and whether the output is a walk, simple path, or flow.

## Select the construction

| Task and assumptions | Construction | Decisive obligation |
| --- | --- | --- |
| Reachability or unweighted hop distance | BFS; DFS also decides reachability | Every admissible outgoing edge is explored |
| Shortest walks, nonnegative weights | Dijkstra with a priority queue | A settled minimum label cannot improve through an unsettled vertex |
| Shortest walks with negative edges | Bellman–Ford | Relaxations cover paths up to the iteration length; analyze relevant negative cycles |
| Maximum flow, finite nonnegative capacities | Residual augmentations | Capacity and conservation invariants; terminate by the chosen variant |

A negative cycle reachable from the source makes some distances unbounded.
The source-to-target value is unbounded below only if such a cycle can also
reach the target. A cycle in another branch does not establish that claim.
With integer or rational capacities, arbitrary augmenting paths terminate, but
only within a bound depending on the capacity values; with irrational
capacities they may fail to terminate. Use Edmonds–Karp or capacity scaling
for a polynomial bound.

## Reachability invariant and negative certificate

Initialize `seen={s}` and a frontier containing `s`. Each removed vertex exposes
all its outgoing edges; add each newly discovered endpoint and its predecessor.
The invariant is that every seen vertex has a stored walk from `s`.
On completion, every edge from `seen` ends in `seen`. Induction on walk length
then proves that no vertex outside `seen` is reachable from `s`.

This gives two small checker interfaces:

- Positive: check endpoints and every edge of a proposed walk.
- Negative: check `s in S`, `t notin S`, and every outgoing edge from `S` stays
  in `S`. The edge inventory must cover the actual graph.

A depth-limited traversal can stop before this closure invariant holds. Its
failure excludes only the covered depth and vertex restrictions. On a finite
`n`-vertex graph, the simple-path reduction supplies a sufficient `n-1` edge
bound for reachability, provided the vertex enumeration is complete.

## Shortest-walk certificate

For every edge `u→v` with weight `w`, check
`p(v) <= p(u)+w`. Along a walk, these inequalities telescope to
`p(t)-p(s) <= cost(walk)`. A valid `s`–`t` walk attaining this difference
therefore certifies a minimum, independently of the search implementation.

Worked instance, with all directed edges listed:

```text
s→a:2, s→b:5, a→b:1, a→t:6, b→t:2
p(s)=0, p(a)=2, p(b)=3, p(t)=5
candidate: s,a,b,t; cost=2+1+2=5
```

The edge inequalities are respectively `2<=2`, `3<=5`, `3<=3`, `5<=8`,
and `5<=5`. Every walk costs at least five; the candidate costs five.
Checking inequalities only on the candidate would fail to exclude a cheaper
alternative edge. In a multigraph, preserve edge keys in both checks.

## Flow and cut certificate

For each directed edge require `0<=f(e)<=capacity(e)` and at every nonterminal
vertex require total inflow equals outflow. Define value as net source outflow,
including any incoming source edges. For a source-containing, target-excluding
set `S`, conservation gives

```text
value(f) = flow(S,outside) - flow(outside,S)
         <= capacity(S,outside).
```

A feasible flow and cut of equal value prove maximality and minimality without
replaying the augmentations. Opposite directed edges are distinct capacities.

Worked instance:

```text
capacities: s→a:3, s→b:2, a→b:1, a→t:2, b→t:3
flow:       s→a:3, s→b:2, a→b:1, a→t:2, b→t:3
cut S={s}: capacity=3+2=5
```

At `a`, inflow three equals outflow one plus two. At `b`, inflow two plus one
equals outflow three. Value and cut capacity are five, proving the optimum.
An infeasible flow with a reported zero gap is not a certificate.

## Cost and implementation checks

With adjacency lists BFS/DFS take `O(n+m)` vertex/edge operations. A binary-heap
Dijkstra implementation takes `O((n+m) log n)` comparisons/heap operations.
Bellman–Ford takes `O(nm)` relaxations. These are operation counts, not bit-cost
bounds for arbitrary large exact weights. Label additions and comparisons can
cost more as numerator or denominator bit lengths grow.

The flow certificate takes `O(n+m)` arithmetic checks. Edmonds–Karp uses
`O(nm)` shortest augmentations of `O(m)` each, `O(n m^2)` total; attach that
bound to that variant, rather than to every residual-path method. Input parsing, exact
arithmetic, and representation refinement remain separate implementation work.

Return a route and lower potential, a flow and cut, or a closed-set obstruction
with the exact graph. Preserve unreachable, finite optimum, and unbounded
below as different outcomes. Use [certificate guidance](certificates.md) for
the surrounding checker contract.

## Source locators

Conceptual inputs in the supplied `math-skills-main` snapshot:

- `research-graph-theory/references/domain-playbook.md`, “Method branches and
  hypotheses”; `references/acceptance-cases.md`, heuristic absence claim.
- `analyze-graphs-with-networkx/SKILL.md`, graph-model and algorithm selection;
  `references/library-playbook.md`, directed and multigraph interpretation.
- `analyze-graphs-with-networkx/scripts/graph_report.py`, `compute`, shortest-path
  and max-flow branches. Its helper is restricted to finite simple graphs.

The worked networks and derivations here are independent examples. The source
helper's status output is not a dependency or evidence that these cases ran.
