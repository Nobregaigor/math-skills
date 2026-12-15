# Algorithm design and cost patterns

Use only the patterns relevant to the current construction. These are proof
obligations for choosing a method, not a claim that every problem fits one,
and not an order of preference: the first familiar match is not automatically
the best candidate.

## Dynamic programming and memoization

Define what a table entry means. Derive the recurrence by decomposing all
legal solutions and showing that the decomposition can be recombined.
Prove that locally optimal choices combine to the required global answer.
Give an acyclic evaluation order, or justify a fixed-point iteration and
its termination or convergence separately.

A state must retain every fact affecting future legal moves and costs.
Memoizing only a graph vertex is insufficient for a problem whose allowed
continuations also depend on a remaining budget or a visited subset.
State dominance permits deletion only after a proof covering every continuation.

Count states, transitions per state, and transition cost. Include reconstruction
and storage. A table indexed by a numeric target can be exponential in its
binary encoding length. Polynomially many entries do not imply polynomial
bit complexity if their values or computations grow too large.

## Greedy, matroids, and exchange

Identify the invariant that a partial choice can be extended to an optimum.
Prove the exchange, cut, or stays-ahead statement for the actual feasible
family. An exchange valid for one constraint system may fail after adding
another constraint. Sort order and tie handling must agree with the proof.

Matroid structure is a strong reason a weighted greedy method works; verify
the required independence and exchange axioms rather than inferring them
from a resemblance to a known example.

## Data structures by operation mix

List the operations the algorithm performs and how often, then pick the
structure whose guarantees cover that mix. The kind of guarantee matters as
much as the bound.

| Needed operations | Structure | Guarantee and its condition |
| --- | --- | --- |
| Index, append | Dynamic array | `O(1)` index; append `O(1)` amortized; insert or delete elsewhere `O(n)` |
| Push and pop at both ends | Deque or ring buffer | `O(1)`, amortized when it grows |
| Insert, delete, exact lookup | Hash table | `O(1)` expected under its hashing assumption; `O(n)` worst case; no ordering |
| Ordered iteration, predecessor, range queries | Balanced search tree, skip list, or B-tree | `O(log n)` per operation; a skip list's bound is expected |
| Repeated minimum extraction | Binary heap | Insert and extract-min `O(log n)`, build `O(n)`; no search, and decrease-key needs a handle |
| Merge sets, test same set | Union-find with rank and path compression | `O(alpha(n))` amortized per operation; no splitting |
| Range sum, static data | Prefix sums | `O(n)` build, `O(1)` query; an update costs `O(n)` |
| Range query with point updates | Fenwick or segment tree | `O(log n)` each; the combining operation must be associative, and a Fenwick tree also needs inverses for range queries |
| Lookup by string prefix | Trie | `O(key length)` per operation; memory grows with total key length |
| Approximate membership | Bloom filter | No false negatives; a false-positive rate set by size and hash count; no deletion |

A static sorted array with binary search often replaces a tree when updates
are rare: same `O(log n)` lookup, less memory, better locality. Worst-case,
expected, and amortized bounds are different promises: an amortized or
expected structure can still stall one operation, which matters under a
per-request latency limit or an adversary choosing the keys.

## Divide and conquer, algebraic transforms

Prove the split covers the problem and that recombination is correct.
Account for data movement, copying, padding, and arithmetic sizes. A recurrence
theorem must meet the assumptions used to solve it; unbalanced or irregular
subproblem sizes can require a different argument.

For Fourier or polynomial transforms, specify coefficient domains, available
roots, invertibility, normalization, and rounding. Algebraic operation counts
and numerical error bounds are separate guarantees.

## Graph and network methods

Define edge direction, parallel edges, loops, weight signs, and the required
object: walk, simple path, route, flow, or cut. Dijkstra-style settled-distance
arguments require the appropriate nonnegative-weight condition. A negative
cycle can make a shortest-walk optimum unbounded below.

For flow or matching, prove feasibility preservation and the augmenting or
optimality characterization. A feasible flow alone certifies an attained
value, not maximality. A cut whose capacity equals the flow value, or a
suitable dual object, certifies it.

## Search, branch and bound, enumeration

Specify coverage, branch partition, pruning soundness, and duplicate handling.
A lower bound used for pruning minimization must never exceed the best
possible objective in that branch. Floating-point estimates need a direction
of error that preserves the pruning argument.

Distinguish polynomial total time, polynomial delay, and output-sensitive
time. Explicitly outputting exponentially many objects costs at least their
encoded output size. Streaming can reduce memory without shrinking that work.

## Randomization, approximation, and online choices

State which random events imply correctness or a cost bound. Repeated trials
amplify success only under a sufficient independence or conditional-success
argument. A fixed seed aids reproduction; it does not prove a distributional
guarantee or cover every adversarial input.

For relax-and-round, show that the relaxation bounds the original optimum,
the rounded answer is feasible, and the objective comparison has the required
expectation or tail bound. Integrality gaps limit the relaxation, not every
possible algorithm for the problem.

For online or streaming methods, state ordering, memory, pass count, update
model, adversary, and comparator. A guarantee under an oblivious adversary
can fail when the adversary adapts to observed random decisions.

## Computational geometry and continuous algorithms

Define degeneracies: collinearity, coincident points, zero volume, ties,
and boundary membership. Exact orientation predicates can be more important
than approximate coordinate output. A real-RAM proof does not automatically
give a robust finite-precision implementation.

For iterative continuous methods, distinguish iterate feasibility, convergence
of values, convergence of points, and a stopping rule with a computable error
bound. Existence of an optimizer alone supplies none of these algorithms.
