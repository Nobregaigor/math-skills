# Verify an algorithm or its output

Use for correctness proofs, implementation refinement, and certificates.
Apply the [shared contract](../../math-solve/references/contract.md).
This method owns algorithm invariants, coverage, and certificate reasoning.
For correspondence to actual source, runtime semantics, or integration, use
[software verification](../../math-code/methods/verify.md) and return the
algorithmic argument to that workflow. Read concrete state below when it is
needed to state the algorithm's invariant.

## Separate the obligations

Read the specification without the implementation. Ensure that it excludes
obvious wrong programs. Sorting needs order and multiplicities; shortest
path needs a valid route and a lower bound; a search failure needs coverage.

Choose the obligations the requested result requires:

- **Soundness:** every successful result satisfies the output relation.
- **Completeness:** every required existing answer is discoverable under
  the stated input domain and work allowance.
- **Termination:** unrestricted completion follows from a well-founded
  argument, or bounded execution has an explicit exhaustion outcome.
- **Refinement:** the actual representation and implementation realize
  the mathematical construction.
- **Resources:** the counted operations match the implementation model.

Some tasks only require a checker to be sound. Explain that narrower contract
instead of silently promising a complete solver.

## Prove the state meaning

Write initialization, preservation, and exit obligations for loops. For
recursion, select an induction principle matching the recursive calls and
generalize changing accumulators, fuel, environments, or auxiliary state.

For a data structure, connect its concrete invariant to the abstract object
and preserve that interpretation under every operation being used. For
mutation or aliasing, include the state that may change and the preconditions
of operations such as indexing or memory reuse.

Tests should attack assumptions and implementation wiring: empty inputs,
duplicates, disconnected components, ties, boundary budgets, singular inputs,
and invalid encodings as relevant. Differential tests against an independent
small oracle can expose an error; sharing the same recurrence is weaker
evidence than an independently derived reference.
[Implementation hazards](../references/implementation-hazards.md) lists the
defects a correct proof does not exclude and a test recipe for them:
exhaustive small inputs, a seeded differential test, oracle-free properties,
adversarial inputs, and a scaling check.

## Use a checker when discovery is expensive

Read [certificates](../references/certificates.md) when an external search or
solver can produce a smaller verifiable answer. Establish checker soundness,
validate all instance data, and keep the certificate associated with the
input actually checked. Invalid or malformed proposals must fail explicitly.

For a universal formal guarantee, use
[math-formalize](../../math-formalize/SKILL.md) and check the intended theorem,
not merely a similar definition. A theorem about pure pseudocode needs a
separate relationship to an external executable before it verifies that program.

Return the established properties, proof or checking artifact, actual target
coverage, and remaining obligations. Rejection of one certificate and timeout
of one search are not proofs that no solution exists.

For a concrete finite algorithm proof, select the relevant direct leaf:
[graph optimization](../references/graph-optimization.md),
[dynamic programming](../references/dynamic-programming.md),
[greedy/amortized methods](../references/greedy-amortized.md),
[algebraic algorithms](../references/algebraic-algorithms.md), or
[geometric algorithms](../references/geometric-algorithms.md).

If an implemented test violates the invariant, pass the reproducible input,
state, and expected property to [software debugging](../../math-code/methods/debug.md)
when diagnosis or repair is requested. If it is only a proposed recurrence
that fails, return to [algorithm design](design.md) with the counterexample.
