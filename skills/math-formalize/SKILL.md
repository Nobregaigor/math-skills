---
name: math-formalize
description: "Translate precise mathematical claims into a proof assistant, repair formal proofs, or verify certificates; use for requested machine-checked evidence or existing formal developments."
disable-model-invocation: true
---

# Formalize a mathematical claim

Use the shared [claim contract](../math-solve/references/contract.md) when it is
not already loaded. When called by another skill, complete the formal portion
and return its evidence and remaining obligations to that workflow.

Links are relative to the file containing them, not the shell's working
directory. Follow one method below and load its detailed references only when
the current obstruction calls for them.

## Select the formal task

Identify the exact statement, definitions, allowed assumptions, and required
assurance. Distinguish proving the statement, checking a proposed certificate,
and establishing that the formal statement matches the original mathematics.

Formalization is useful when a checked guarantee is requested or needed by the
task, including a reasoning claim handed off by [math-code](../math-code/SKILL.md). Match the user's chosen proof assistant and existing project. Retain an
informal proof as such when formal checking is outside the requested scope.

When machine checking of an answer is requested, it covers the answer's
supporting claims, not only its final values. List each claim the answer
makes or depends on, from the
[dependency audit](../math-solve/references/contract.md#dependency-audit):
results, general lemmas, unstated bridges, invariants, termination, update
rules, and cost bounds. Attempt a formal statement and proof of each claim the available
libraries can express. A claim stays informal only for a named reason:

- it cannot be stated faithfully, such as metatheory or external software;
- it needs a library that is not available;
- it is a cost in a machine model with no available formalization;
- it was attempted and blocked, with the obstruction named.

Call a claim checked only when a checked theorem states it. A claim that
follows from checked theorems without being stated, such as sharpness from a
bound and an equality condition, is reported as following from them. When
the checked proof takes a different route from the written argument, say so,
and state each written step it bypasses as informal.

Report the claims that stayed informal with their reasons.

| Situation | Method |
| --- | --- |
| Lean proof, Mathlib development, or bundled-library certificate | [Lean](methods/lean.md) |
| Another proof assistant already available in the project | [Existing prover](methods/existing-prover.md) |

For a software task, let [math-code](../math-code/SKILL.md) own requirements,
source/model correspondence, and runtime or performance evidence. Return the
exact checked statement and assumptions to its calling method. A formalization
or tactic failure alone does not diagnose a defect in the external program.

If no suitable prover is available, preserve the exact proposed statement and
argument, identify the missing validation, and report that formal checking was
not performed. Changes to installations, dependencies, or project configuration
need justification within the authorized task.

## Preserve the claim

Compare the formal declaration with the intended mathematics: carrier,
operations, quantifier order, premises, conclusion, exceptional cases, and
witness or constant dependencies. Expand bundled assumptions enough to expose
their content. A definition needs its intended meaning, not merely an inhabitant
of a suitable type.

An additional hypothesis changes a theorem. Keep unproved obligations in the
proof plan rather than adding them to the requested statement. Report a source
error or necessary correction explicitly. A conditional helper can support the
proof only when its caller supplies the conditions.

If the missing step is mathematical, use
[proof construction](../math-prove/SKILL.md). If the missing step concerns an
algorithm's invariant, termination, or coverage, use
[algorithm reasoning](../math-algorithms/SKILL.md). Return to this workflow once
the argument supports the exact formal target.

## Return checked evidence

End a Standard or Hard answer with a **Depends on** list from the
[dependency audit](../math-solve/references/contract.md#dependency-audit): one line per step the conclusion
needs, including steps the question did not mention and bridges the argument
uses without stating, each marked proved, checked, observed, or open. The
list is a work list: close each open line, and each non-basic proved line
that Lean could check, then audit again. Leave a line open only when it is
blocked (it needs the user's input or a declined tool, or failed route
exploration), and say why in plain words. Call the result complete only when
no line is open.
Mark a line checked only when a checked theorem states it.

Report the exact checked declarations or certificate predicate, prover and
dependency identity, commands and explicit targets, diagnostics, assumptions,
and remaining obligations. Check the actual deliverable rather than relying on
an editor state or a default build that might omit it.

A clean compile is evidence about the statement as written, nothing more.
Before marking any line checked, run the checks in
[a passing compile is not the claim](references/statement-and-trust.md#a-passing-compile-is-not-the-claim)
and report their outcomes: the premise witness, the refuted neighbor, the
plain-language reading of each checked statement, the independent
confirmation, and the scan result.

Keep three claims separate: the proof checker accepted the formal statement;
the statement faithfully represents the problem; the theorem covers the stated
implementation or certificate interface. Proof holes, unauthorized assumptions,
or disabled checking prevent an unconditional checked-proof claim.
