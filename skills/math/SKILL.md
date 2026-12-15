---
name: math
description: "Solve mathematical problems, construct proofs, design algorithms, compute results, or formalize claims. Use for mathematical reasoning, including claims about why code fails, whether a fix or optimization preserves behavior, or whether code meets a property."
---

# Choose a mathematical workflow

Open the entry that addresses the current task by reading its linked file (the
workflow entries are not auto-invoked as skills):

| Need | Entry |
| --- | --- |
| Formulate an ambiguous problem, investigate a claim, find counterexamples, search literature, or review a result | [math-solve](../math-solve/SKILL.md) |
| Construct a deductive proof, existence argument, or sharp bound | [math-prove](../math-prove/SKILL.md) |
| Design an algorithm and justify correctness or resource guarantees | [math-algorithms](../math-algorithms/SKILL.md) |
| Perform symbolic or numerical calculations, experiments, or modeling | [math-compute](../math-compute/SKILL.md) |
| Produce or repair a proof-assistant artifact or check a certificate | [math-formalize](../math-formalize/SKILL.md) |
| Connect mathematical reasoning to software design, verification, debugging, or optimization, including bug causes, repairs, and behavior-preserving changes | [math-code](../math-code/SKILL.md) |
| Explain a result, proof, or concept in plain language for a non-expert | [math-explain](../math-explain/SKILL.md) |

For work spanning several branches, start with math-solve. Follow the selected
entry's links as the live obligation requires, carrying the user's target,
assumptions, and evidence forward. When the user is not an expert or asks what a result means, finish with
math-explain. Read only the relevant entry and supporting
guides. Paths are relative to the file containing the link.

If the task would use Lean, Python, or a math library, run the
[tool check](../math-solve/references/tools.md) first: tell the user what a
missing tool costs and ask before installing anything. A Standard or Hard task
(see [effort triage](../math-solve/references/contract.md#effort-triage)) uses
Lean for its load-bearing claims whenever Lean is installed. Basic or
easily checked mathematics, such as arithmetic, a textbook identity, or a step
evident on inspection, does not.

If no formal proof or executed check ran, say so in one line of the answer,
so the user knows the result is an informal argument.

End a Standard or Hard answer with a **Depends on** list from the
[dependency audit](../math-solve/references/contract.md#dependency-audit): one line per step the conclusion
needs, including steps the question did not mention and bridges the argument
uses without stating, each marked proved, checked, observed, or open. The
list is a work list: close each open line, and each non-basic proved line
that Lean could check, then audit again. Leave a line open only when it is
blocked (it needs the user's input or a declined tool, or failed route
exploration), and say why in plain words. Call the result complete only when
no line is open.
