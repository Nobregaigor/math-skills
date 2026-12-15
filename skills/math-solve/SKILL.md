---
name: math-solve
description: "Solve mathematical problems by choosing a precise claim, a method, and evidence. Use for open-ended investigations, ambiguous statements, or work spanning proof, algorithms, computation, and formalization."
disable-model-invocation: true
---

# Solve a mathematical problem

Use this as the broad entry point. Specialist entries can be used directly.
Read [the shared contract](references/contract.md) once per investigation;
all entry skills use it. Paths in these guides are relative to the
file containing the link, never to the terminal's working directory.

## Narrow the task

Identify the original statement, desired output, and required assurance.
If the objects, assumptions, or output are ambiguous, use
[formulation](methods/formulate.md). Proceed on an explicit interpretation
when it is sufficient; ask only about ambiguity that changes the answer.
Then set the contract's [effort tier](references/contract.md#effort-triage):
a Routine task gets a direct answer, without a candidate spread or formal artifact.

Choose the branch that addresses the current obstacle:

| Need | Load next |
| --- | --- |
| A deductive argument, existence result, or sharp bound | [math-prove](../math-prove/SKILL.md) |
| A construction with correctness and resource guarantees | [math-algorithms](../math-algorithms/SKILL.md) |
| Symbolic work, numerical evidence, experiments, or a model | [math-compute](../math-compute/SKILL.md) |
| A proof-assistant artifact | [math-formalize](../math-formalize/SKILL.md) |
| A software design, implementation failure, correctness claim, or resource improvement | [math-code](../math-code/SKILL.md) |
| A suspected false claim or missing hypothesis | [counterexample search](methods/counterexample.md) |
| An external theorem or unfamiliar mathematical interface | [literature search](methods/literature.md) |
| An existing argument or result to assess | [review](methods/review.md) |
| A claim too large for one argument, or a direct attempt that failed twice | [decomposition](methods/decompose.md) |
| A finished result that a non-expert must understand | [math-explain](../math-explain/SKILL.md) |

## Navigate the hierarchy and graph

There are three loading levels:

1. **Entry:** one of seven `SKILL.md` files (the `math` router or one of six
   workflow entries) selects a kind of work.
2. **Method:** a plain guide in `methods/` describes that workflow.
3. **Reference:** a plain guide in `references/` supplies a specific domain,
   tool, or verification obligation. Assets are runnable or reusable data.

Only entries are registered as skills. Read a method when its condition
holds, then only the references it selects. A link is an available route,
not an instruction to load every destination. Do not enumerate the entire
library for an ordinary problem.

The hierarchy funnels broad questions toward concrete obligations. Cross-links
form a directed navigation graph: a proof may need a counterexample check;
a computation may produce a certificate for formalization. Such transitions
can return to earlier work. Mathematical prerequisite dependencies form a
different graph and must remain acyclic unless a justified fixed-point or
mutual-induction argument closes the cycle.

When crossing a link, carry the exact claim, assumptions, available evidence,
and unresolved obligation. Read the shared contract only if it is not already
loaded. Return the result to the calling workflow; do not restart routing.
If a route repeats without new evidence, change the hypothesis or method;
the contract's route exploration rule says when to stop.

## Work toward a result

Expose the hardest uncertain obligation early. Use small examples to attack
the model, then pursue a proof or construction at the requested generality.
For a long task, maintain a short claim ledger using the shared contract;
for a short one, keep that information in the answer rather than adding files.

If the statement is false, present a verified counterexample and explain
which premise would repair it. If it remains unresolved after the contract's
route exploration, return the strongest established partial result, the
routes tried and where each broke, and the exact missing step. A time limit,
failed solver, or unsuccessful search is a work status, not a theorem; so is a
single failed route. Stopping after one route is an effort failure, just as
overclaiming is an honesty failure; avoid both.

Finish with the answer, its assumptions, the supporting argument or artifact,
and the scope of verification. Match the output to the user's request. If the user is not an expert, or
asks for the simple version, hand the finished result to
[math-explain](../math-explain/SKILL.md); it must keep the same assumptions
and evidence status.
