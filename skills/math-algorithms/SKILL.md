---
name: math-algorithms
description: "Design algorithms and prove their correctness, termination, complexity, approximation, or randomized guarantees. Use for computational constructions and reductions, including problems without an implementation requirement."
disable-model-invocation: true
---

# Design and justify an algorithm

Read the [shared contract](../math-solve/references/contract.md) if it is not
already loaded. An algorithm is a construction with a specified input model,
output relation, and resource model.

Select the method for the current obstacle:

| Obstacle | Method |
| --- | --- |
| Choose a representation, state, recurrence, or construction | [Design](methods/design.md) |
| Establish resource bounds, approximation, randomness, or hardness | [Analyze](methods/analyze.md) |
| Prove algorithm correctness or verify proposed certificates | [Verify](methods/verify.md) |

Follow the method's links to specific reference material only as needed.
For a missing mathematical lemma, use [math-prove](../math-prove/SKILL.md).
For a counterexample to a recurrence or guarantee, use
[counterexample search](../math-solve/methods/counterexample.md).
For executable experiments, use [math-compute](../math-compute/SKILL.md).
For a checked theorem about the construction, use
[math-formalize](../math-formalize/SKILL.md).
For design tradeoffs in an existing system, source correspondence, debugging,
or measured resource improvements, use [math-code](../math-code/SKILL.md).

Deliver the algorithm or pseudocode, its valid input regime, correctness
argument, termination or failure behavior, and justified resource guarantees.
Include code when requested. Label unproved performance claims and bounded
tests separately from general theorems.
