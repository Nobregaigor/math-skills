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
