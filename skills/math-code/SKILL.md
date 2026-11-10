---
name: math-code
description: "Explore software designs, verify properties, debug failures, or optimize resource use by connecting requirements, mathematical models, experiments, and code. Use for proposed or existing features needing mathematical reasoning about behavior or performance."
disable-model-invocation: true
---

# Connect reasoning to software

Read the [shared contract](../math-solve/references/contract.md) if it is not
already loaded. Work from the user's specification and existing system;
an informal spec or partial implementation is a valid starting point.

Select the method for the current objective:

| Objective | Method |
| --- | --- |
| Clarify a feature, assess feasibility, or choose among designs | [Explore](methods/explore.md) |
| Establish a property of a design, implementation, or particular result | [Verify](methods/verify.md) |
| Explain an observed failure and validate a requested repair | [Debug](methods/debug.md) |
| Improve a defined resource objective while preserving required behavior, including new code built to a performance target | [Optimize](methods/optimize.md) |

Methods select focused references only when their conditions apply. For
requirements/model fidelity or implementation coverage, read
[correspondence](references/correspondence.md). Select tools from the actual
project rather than assuming a translator or profiler exists.

## Check reasoning in Lean when available

A claim that quantifies over inputs or states, or asserts a cause, repair,
equivalence, or invariant, is a reasoning claim. When `lean` or `lake` is
available and [effort triage](../math-solve/references/contract.md#effort-triage)
calls for a formal check, state each such load-bearing claim as a theorem over an explicit
model of the code read from source, and check it through
[math-formalize](../math-formalize/SKILL.md). Use core Lean or `Std`. By
default, write the model as a scratch file outside the user's project. Add it to
the project when a lasting check is useful, placing it where the project's
layout puts such files (an existing Lean package or a verification or test
directory) and wiring it into that directory's build or check commands.
Use the theorem shapes in [correspondence](references/correspondence.md#check-the-reasoning).

The theorem must distinguish the cases it concerns: the property is refuted on
the failing or original model and proved on the repaired or candidate model.
A theorem that also holds for the buggy model does not support the diagnosis.
Lean checks the inference about the model; model fidelity to the source remains
a correspondence claim with its own status.

A diagnosed cause, repair, equivalence, or invariant over real code is at
least Standard, so this default applies to it. A Routine claim, such as a
one-line arithmetic fact or an evident loop bound, gets an informal check instead. Measured claims stay Observed. Without Lean, follow the
[tool check](../math-solve/references/tools.md); if Lean stays unavailable, give the informal argument and
report the claim as not formally checked.

## Navigate by obligation

Use [math-solve](../math-solve/SKILL.md) for mathematical formulation or
counterexamples, [math-algorithms](../math-algorithms/SKILL.md) for abstract
constructions and cost bounds, [math-prove](../math-prove/SKILL.md) for missing
lemmas, [math-compute](../math-compute/SKILL.md) for mathematical experiments,
and [math-formalize](../math-formalize/SKILL.md) for exact checked statements.
Carry the target, assumptions, evidence, and unresolved obligation across
each link; return the result to the calling method without restarting routing.
Navigation may cycle as evidence changes; proof dependencies need independent
justification. Repeating a route without new evidence calls for a revised
hypothesis or an explicit unresolved result.

## Return a scoped result

Identify the requirement, target revision or proposed design, established
connections, evidence for each material claim, and open obligations. For
resource claims, include the metric, baseline, model or workload, and tradeoffs.
Scale recording to the task; a short answer can carry this information.

A proved model, tested implementation correspondence, and measured speedup
have different evidence statuses. Before implementation, retain source and
execution correspondence as future obligations. Coding work that makes no
claim about a cause, repair, equivalence, invariant, or resource bound does not
require this workflow.
