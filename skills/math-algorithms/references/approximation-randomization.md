# Approximation, randomization, and derandomization

Use when an efficient construction returns a feasible answer with a value
guarantee or a randomized procedure has a stated error or resource law.
Define optimum, objective direction, signs, probability space, and input
adversary. Expected quality, success probability, and worst-case quality differ.

## Prove feasibility before the ratio

For minimization with nonnegative objectives, a factor `rho>=1` guarantee is
`cost(output)<=rho*OPT`. If `OPT=0`, that inequality still has meaning and
requires zero output cost; dividing by `OPT` would lose that case.
For maximization a convenient convention is `value(output)>=alpha*OPT` for
`0<=alpha<=1`. Specify another convention explicitly.

An LP relaxation supplies a comparison bound only after every integral
feasible answer is represented by a fractional feasible answer with no worse
objective value. The rounded
output must then be feasible and its value related to that relaxation.
An unconstrained fractional value alone is not a discrete solution.

## Worked deterministic factor-two construction

For an unweighted finite undirected loopless graph, build a maximal matching:
scan edges and accept one when both endpoints are unmatched. Output every
endpoint of a selected edge.

Any uncovered edge would have two unmatched endpoints and could be added,
contradicting maximality. Thus the output is a vertex cover. Every cover uses
at least one endpoint of each disjoint matching edge, so `OPT>=|M|`, while
the output contains `2|M|` vertices. This proves the factor-two guarantee.

Worked graph, all edges listed:

```text
ab, bc, cd, da, ac
matching M={ab,cd}; output C={a,b,c,d}; cost=4
```

The disjoint matching gives lower bound two. The cover `{a,c}` attains two,
so this instance has optimum two and the construction attains its factor-two
bound. Finding a maximum matching is unnecessary for the general proof.

Weighted vertex cover needs a different argument. On one edge of endpoint
weights two and ninety, taking both costs ninety-two while the optimum is two.
The cardinality lower bound cannot pay for arbitrary endpoint weights.

## Worked randomized cut and conditional expectation

Let a finite undirected loopless graph have nonnegative edge weights and total
weight `W`. Put each vertex independently on either side with probability
one half. Each edge crosses with probability one half, so linearity of
expectation gives expected cut weight `W/2>=OPT/2`.

The proof uses only each edge's endpoint independence; concentration results
would require their own dependence analysis. It is an expectation guarantee,
not a claim that every seed achieves half the optimum.

Derandomize by fixing vertices one at a time. For either proposed side,
compute conditional expected cut weight: fixed-separated edges contribute
their weight, fixed-same edges zero, and edges with at least one unfixed
endpoint half their weight. The two proposed conditional values average to
the current value. Choose the greater, preserving the lower bound. Once all
vertices are fixed, conditional expectation equals actual cut weight.

For triangle weights `ab=3,bc=2,ac=1`, `W=6`. Fix `a` left. Choosing `b` right
gives conditional value `3+2/2+1/2=9/2`, while choosing it left gives `3/2`.
With `b` right, choosing `c` left yields weight five; choosing it right yields
four. Return left `{a,c}`, right `{b}`, value five. Every triangle cut omits
an edge of weight at least one, so five is also the exact optimum here.

Rescanning all edges for each choice costs `O(nm)` arithmetic operations, a
simple polynomial implementation. More incremental bookkeeping may improve
that bound, but is unnecessary for correctness. Rational weights require
exact additions/comparisons or a rounding analysis preserving the choices.

Negative weights invalidate the nonnegative-objective comparison above.
Directed cuts have a different crossing probability. Self-loops never cross.
An adaptive adversary observing random choices requires another guarantee.

## Amplification and stopping

For a witness procedure whose independently repeated trial succeeds with
probability at least `p>0`, checking each proposed witness and keeping the
first accepted one gives failure probability at most `(1-p)^k` after `k`
trials. This needs the success bound and independence, or a suitable conditional
success bound after every history. A seed recorded for reproduction supplies
neither assumption.

A Las Vegas algorithm returns a correct answer when it terminates and has a
running-time distribution. A Monte Carlo algorithm may return an incorrect
answer within a bounded run. A checker can turn candidate search into accepted
answers or “not found”; it cannot convert exhaustion into impossibility.

Report the feasible output, comparison theorem, randomness and error event,
cost model, and actual stopping outcome. Use
[certificate verification](certificates.md) when a candidate can be checked.

## Source locators

Conceptual inputs from supplied `math-skills-main`:

- `research-approximation-algorithms/references/domain-playbook.md`, feasibility,
  relaxation, objective signs, and conditional-expectation computability.
- `research-approximation-algorithms/references/acceptance-cases.md`, empirical
  averages versus a performance theorem; `references/method-selection.md`.
- `research-randomized-numerical-linear-algebra/references/domain-playbook.md`,
  distribution-dependent guarantees and independent residual checks.

The weighted triangle and explicit conditional choices above are derivations,
not reports of random trials or executed solver output.
