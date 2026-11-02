# Verification through certificates

Use when an expensive or heuristic producer can return data that is easier
to verify than to discover. The mathematical seam is
`check(instance, certificate) accepts -> required_property(instance)`.
If the property also concerns the witness, keep it in the conclusion.

## Keep the instance attached

Parse input and certificate with explicit formats, dimensions, labels, and
number domains. Preserve exact input identity, including objective signs,
edge directions, constraints, and normalization. A digest helps trace files;
it does not establish that a parser assigned the intended meaning.

Check candidate data from the original problem rather than trusting redundant
claims such as a reported residual, objective, primal-dual gap, or path cost.
An exact checker should reject malformed values and unsupported encodings.
Conversion from floating point to a rational proposal creates a new candidate
that must satisfy the original exact constraints.

## Typical certificate shapes

| Claim | Candidate evidence | What still needs justification |
| --- | --- | --- |
| A linear system has a solution | Exact vector with `Ax=b` | Existence beyond this instance, uniqueness, and numerical conditioning are separate |
| A graph target is reachable | Endpoints and ordered valid edges | Shortestness needs a lower argument |
| A target is unreachable | Source-containing, target-excluding edge-closed set | Closure covers every relevant outgoing edge |
| A minimizer is optimal | Feasible primal and dual objects of equal value | Feasibility signs, exact arithmetic, and weak duality for this convention |
| A finite universal property holds | Complete enumeration with verified predicate | Coverage and duplicate/quotient treatment |
| A number is composite | Nontrivial factors with exact product | Prime factorization and primality are different claims |
| A formula is unsatisfiable | A proof trace in a supported proof system | The trace checker and translation from the original formula |

## Example: shortest-walk lower bound

For a directed weighted graph, suppose a potential `p` satisfies
`p(v) <= p(u) + w(u,v)` on every edge. Summing along any finite walk from
`s` to `t` gives `p(t)-p(s) <= walk_cost`. A valid proposed walk whose cost
equals that difference is optimal among those walks.

The lower-bound proof must telescope in the stated number domain. The finite
checker must inspect all required edges, not only the proposed walk. Restrict
the vertex domain explicitly. Checking an edge subset can certify a different
graph. Empty walks and unreachable targets need their own interpretation.

## Example: linear-program sign convention

For the primal minimize `c^T x` subject to `Ax >= b`, `x >= 0`, a compatible
dual maximizes `b^T y` subject to `A^T y <= c`, `y >= 0`.
For feasible `x,y`, the inequalities give
`b^T y <= (Ax)^T y = x^T A^T y <= c^T x`.
Equal values certify optimality of both feasible points.

This exact argument needs neither a heuristic solver's status nor a strong
duality theorem. Reversing a constraint, allowing a free variable, or changing
maximization conventions changes the dual conditions. Derive them again.

## Soundness is not solver completeness

Prove or explicitly cite the theorem connecting acceptance to the property.
A tested checker without such a soundness argument gives tested computational
evidence; label it accordingly. A proof-assistant check can establish the
soundness theorem through [formalization](../../math-formalize/SKILL.md).

Preserve the accepted instance, certificate, checker version, command, and
result when reproducibility matters. Record the unverified parts of the
pipeline. Rejected candidates and unsupported proof formats remain failures
of that verification attempt, not impossibility results about the problem.

For an external parser, wrapper, or deployed checker, use
[software verification](../../math-code/methods/verify.md) to connect real inputs
and executed checks to this soundness argument. For a wrong accepted result or
instance mix-up, use [software debugging](../../math-code/methods/debug.md) when
diagnosis is requested. If a producer changes for speed, retain the sound checker
interface and use [software optimization](../../math-code/methods/optimize.md)
for its behavior and resource claims; producer completeness remains separate.
