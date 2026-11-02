---
name: math-prove
description: "Construct and assess deductive mathematical proofs, existence arguments, and sharp bounds. Use when the main result is a theorem or rigorous argument, rather than primarily an executable algorithm or numerical answer."
disable-model-invocation: true
---

# Prove a precise claim

Read the [shared contract](../math-solve/references/contract.md) if it is not
already loaded. Preserve the original target throughout exploration.

Select a method:

- For a domain-focused proof, select [algebra/arithmetic](methods/algebra-arithmetic.md),
  [discrete structures](methods/discrete-structures.md),
  [analysis/geometry](methods/analysis-geometry.md),
  [probability/optimization](methods/probability-optimization.md), or
  [foundations](methods/foundations.md). Each method selects focused leaves directly.
- For a theorem, equivalence, classification, existence, or uniqueness result,
  use [proof construction](methods/construct.md).
- For an inequality, extremal value, stability estimate, or convergence rate,
  use [bounds and optimization](methods/bounds.md).

Each method points to domain references. Read only those needed for the
current obligation; the references are not additional discoverable skills.

If the difficulty is a possibly false premise, use
[counterexample search](../math-solve/methods/counterexample.md).
If it is an external theorem, use
[literature search](../math-solve/methods/literature.md).
For a required executable construction, pass the specification to
[math-algorithms](../math-algorithms/SKILL.md).
For a proof-assistant deliverable, pass the completed mathematical argument
or explicit open obligations to [math-formalize](../math-formalize/SKILL.md).
For applying the theorem to a software design or implementation, use
[math-code](../math-code/SKILL.md) to establish the relevant correspondence.

Return the claim, assumptions, complete argument, and any unresolved dependency.
Use [review](../math-solve/methods/review.md) when the result needs a separate
verification pass. A formalization gap and a mathematical gap are different
work items and should be reported separately.
