# Work with an existing proof assistant

Use this method when the user or project selects a prover other than Lean.
Follow the project's actual source format, proof libraries, and checking
commands. This package supplies no verified command adapter for that prover.

Paths in this document are relative to this file, not the shell's working
directory. Return through [math-formalize](../SKILL.md) after collecting the
formal evidence.

## Establish the local workflow

Read project instructions, version pins, dependency declarations, a nearby
accepted proof, and the documented check command. Identify the file or theory
containing the target and the build target that includes it. Reuse the selected
logical foundations and libraries.

If command behavior or trust implications are uncertain, inspect available
local documentation or the version-matched official reference. Use commands
supported by that environment rather than translating Lean command names.

## Translate the exact claim

Apply [statement fidelity](../references/statement-and-trust.md) to the formal
objects the prover uses. Its Lean-specific inspection commands apply only to
the Lean method; use the selected prover's documented reports instead.

Preserve carriers, quantifiers, assumptions, definitions, and conclusion. Check
whether classical principles, totalized operations, quotient representations,
or nonconstructive witnesses change the intended computational interpretation.
Separate an executable construction from an existence proof when relevant.

Find existing library results before reconstructing them. Build the argument
from useful mathematical lemmas, and keep unresolved obligations visible.
Follow the project's draft conventions without treating admitted goals as proof.

## Check and report

Run the documented command that checks the actual target file or theory and
its required imports. Confirm that the requested declaration is included;
success for an unrelated default target is insufficient.

Inspect assumptions, trusted extensions, certificates, and oracle use through
the prover's supported mechanisms when relevant to the assurance claim.
Independent replay requires the corresponding project procedure; an assumption
report is a different check.

Record versions, exact commands, target identity, exit status and diagnostics,
assumption observations, and any unavailable check. If the environment cannot
perform the check, report the proposed formal artifact as unchecked.

For software claims, return the checked statement and trust assumptions to
[software verification](../../math-code/methods/verify.md), or a cost theorem to
[software optimization](../../math-code/methods/optimize.md). Source translation,
wrappers, and actual execution retain their own correspondence obligations.
For missing mathematics, use [proof construction](../../math-prove/methods/construct.md)
or [algorithm verification](../../math-algorithms/methods/verify.md), then resume
the selected prover workflow. Apply these routes independently of Lean tooling.
