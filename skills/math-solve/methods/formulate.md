# Formulate the problem

Use when the statement, object, or requested result admits materially
different interpretations. Apply the [shared contract](../references/contract.md).

## Reconstruct the statement

Write the claim in ordinary mathematical language, then make the binders
explicit where their order matters. For example, pointwise convergence
permits an index depending on a point; uniform convergence requires the
index to work for all points at once.

Identify conventions that change the problem: directed versus undirected
graphs; walks versus paths; list positions versus distinct values;
integer versus field arithmetic; exact versus rounded inputs; almost
everywhere versus everywhere; equality versus equality up to isomorphism.

For a construction, specify the allowed input and legal output. Require the
relationship that rules out trivial wrong answers: feasibility with optimality,
permutation with sortedness, or coverage with distinctness for an enumeration.

For a model, identify the measured quantities, latent state, observation
map, and regime of intended use. Continue with
[modeling](../../math-compute/methods/model.md) if those choices are the work.

For an informal software feature with undecided requirements or competing
designs, use [software exploration](../../math-code/methods/explore.md). Carry
the explicit requirements, inferred assumptions, and open decisions; a precise
mathematical statement need not precede that exploration. For fixed requirements
whose connection to existing code is the issue, use
[software verification](../../math-code/methods/verify.md).

## Stress the specification

Try empty and singleton domains, degenerate dimensions, zero denominators,
repeated values, nonattained extrema, singular operators, and the limit of
the permitted parameter regime as relevant. These probes assess the statement;
they do not replace the requested general argument.

Ask which obvious incorrect construction still satisfies the proposed
conditions. Strengthen only enough to exclude the errors the task cares about.

For partial operations, choose a precondition or explicit failure value.
For a bounded algorithm, state what exhaustion means. For a probabilistic
claim, specify the distribution and which randomness is quantified over.

## Leave a usable target

Produce a precise target, its assumptions, the interpretation chosen, and
any unresolved ambiguity. Keep the original wording available beside a
reformulation. Return to the calling method or choose the appropriate
[entry skill](../SKILL.md) once the target is stable.
