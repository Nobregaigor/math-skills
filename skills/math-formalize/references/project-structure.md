# Structure a formal development

Read this when the task spans definitions, public declarations, imports, or
multiple files. Follow the existing project's conventions and pinned compiler.

## Choose a small interface

A mathematical module earns its depth when callers use a concise specification
instead of reopening its implementation. Put a representation theorem,
characterization, invariant, or refinement theorem at the seam where consumers
need it. Split by mathematical responsibility and dependency direction.

Useful examples:

- A search implementation returns a candidate; consumers use its membership and
  predicate theorem. A separate coverage theorem governs negative results.
- A fast list transformation is related to an established library operation;
  later proofs use that relationship instead of repeating implementation
  induction.
- A numerical producer proposes a rational interval; a checker validates exact
  endpoint conditions; an analysis theorem interprets those conditions.

Reuse established library structures when their operations and laws match the
problem. Choose lists, finite sets, quotients, matrices, linear maps, and bundled
function spaces by the next theorem's needs. Avoid maintaining a parallel
hierarchy merely to change notation.

## Keep dependencies directional

Place basic definitions and their usable lemmas before specialized estimates
and final assembly. A foundational file importing its application often signals
that a shared fact belongs earlier. Public declarations should expose the facts
callers need, while helpers remain local unless they serve actual consumers.

Keep the public statement independent of a particular proof route. A lemma
with an additional premise is a useful conditional helper only when its caller
supplies that premise. An import edge alone does not discharge it.

For a larger proof, maintain a compact obligation ledger with exact claims,
prerequisites, source locations, status, and checking evidence. Record
alternative routes separately from jointly required prerequisites. Increase the
ledger's machinery only when coordination or reproducibility needs it.

## Preserve project compatibility

Read the Lake configuration and root imports before assuming the default build
covers a file. Use explicit file checks and focused module targets during
iteration. Check affected consumers after changing a public definition,
instance, statement, visibility, or import.

Use the module syntax, visibility rules, naming, and exposure conventions
supported by the pinned toolchain and adopted by the project. New compiler
features do not justify an unrelated port. Match neighboring files and verify
how exported definitions may be unfolded in consumers.

Dependency pins, build artifacts, and generated certificates serve different
purposes. Keep version changes separate from proof repair. Use existing setup
and cache restoration commands only when the task calls for them; a broad clean
can discard expensive dependency work.

## Finish with a reproducible artifact

Preserve source, required project configuration, and any certificate needed to
check the result. Record the precise command, target, versions, and diagnostics.
Give separate statuses for checked proof, source correspondence, conditional
claims, and unfinished work. A graph or manifest records evidence; it does not
produce a proof.

If the project requires independent audits or kernel replay, satisfy those
checks before using its completion label. Otherwise scale review to the claim
and requested assurance. Optional workflow machinery does not authorize
publication, external messages, toolchain mutation, or additional agent runs.
