---
name: math-compute
description: "Use symbolic, exact, numerical, or stochastic computation to investigate mathematical problems and models. Use for computational evidence, validated bounds, simulations, inverse problems, and tool-assisted mathematical calculations."
disable-model-invocation: true
---

# Compute with a stated mathematical meaning

Read the [shared contract](../math-solve/references/contract.md) if it is not
already loaded. Choose the method that addresses the current question:

- For a symbolic calculation, numerical result, simulation, or computational
  experiment, use [experiments](methods/experiment.md).
- For selecting equations, estimating parameters, inference, or validation
  against observations, use [modeling](methods/model.md).

Each method selects narrower references. Use installed tools and existing
project environments; this skill does not require a scientific package.
If a needed tool is missing, follow the
[tool check](../math-solve/references/tools.md). If execution stays unavailable, derive what can be established by reasoning
and mark the unexecuted calculation explicitly.

To turn observations into a general theorem, use
[math-prove](../math-prove/SKILL.md). To design a new scalable computation,
use [math-algorithms](../math-algorithms/SKILL.md). To certify output, use
[certificate verification](../math-algorithms/references/certificates.md),
then [math-formalize](../math-formalize/SKILL.md) when formal checking is required.
For software prototypes, runtime profiles, or comparisons tied to a feature's
behavior and resource objectives, use [math-code](../math-code/SKILL.md).

Return the result, mathematical interpretation, execution details needed to
reproduce it, and its uncertainty or verification scope. A solver's success
flag is only one piece of evidence.
