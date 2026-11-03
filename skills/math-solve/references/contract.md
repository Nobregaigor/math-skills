# Shared mathematical contract

Use this contract across the entry skills. Loading it as support does
not invoke the routing workflow. Scale record keeping to the task.

## Claim identity

Preserve these facts through every reformulation and handoff:

- **Objects:** carrier, structure, representation, input encoding, units,
  and relevant equality or equivalence relation.
- **Assumptions:** explicit premises, standing conventions, exceptional
  cases, and any additional hypotheses introduced during exploration.
- **Quantifiers:** order, domains, and dependencies of witnesses or constants.
  A uniform constant chosen before a parameter cannot depend on that parameter.
- **Output:** one witness, all solutions, existence, uniqueness, optimum,
  approximation, impossibility, or a decision procedure.
- **Guarantee:** the exact conclusion and, for approximation or randomness,
  the error metric, probability space, parameters, and failure allowance.

Changing any of these creates a different claim. Label strengthened
assumptions, restricted domains, and corrected statements explicitly.
An intermediate lemma can be weaker than the target; completion cannot.

## Evidence status

Assign status to each material claim, rather than one label to a whole project.

| Status | Evidence required |
| --- | --- |
| Conjectured | A proposed statement with its motivation; open obligations remain |
| Observed | Reproducible samples, simulation, solver output, or numerical calculation |
| Proved | A complete deductive argument under the stated assumptions |
| Certified | A particular input and certificate accepted by a checker whose soundness is established for the stated property; identify how it was established |
| Formally checked | The exact declaration checked by the named proof assistant, with relevant assumptions and check coverage recorded |
| Refuted | A verified instance satisfying all premises and violating the conclusion |
| Unresolved | The specified obligation remains open after the routes recorded under [route exploration](#route-exploration), each with the step where it broke |

Record mixed assurance honestly. A formal checker theorem plus an unchecked
parser does not verify the whole input pipeline. A proved finite theorem
does not automatically cover an infinite or continuous model.

## Verification scope

Separate the mathematical model, its representation, the implementation,
input parsing, and execution. A result at one level needs an explicit
relationship to support a claim at another.

For a certificate, bind the candidate to the original instance and verify
the required property, not only a solver's reported status. Acceptance
soundness does not imply discovery completeness. Rejection concerns the
submitted candidate unless an exhaustive argument establishes more.

State what a negative answer covers: the complete domain, a finite
enumeration, a depth bound, a numerical tolerance, or just one attempted
method. Preserve `unknown`, timeout, resource exhaustion, and malformed input
as distinct outcomes whenever they affect the conclusion.

For important external theorem applications, verify the actual statement
and hypotheses from an accessible source or the pinned local library.
Treat remembered names and search snippets as leads. If sources cannot be
accessed, identify the unverified dependency instead of inventing a citation.

## Execution and persistence

When crossing a skill link, keep the calling workflow and its requested outcome.
Pass the exact sub-obligation, target/artifact identity, assumptions, evidence
status, and remaining gap. Read only the destination needed for that obligation;
return its result and limitations to the caller. A handoff does not authorize
new implementation, installation, or external actions beyond the user's scope.
If the result changes the original claim or assumptions, expose that change
before continuing. Revisit a route when new evidence warrants it; otherwise
revise the approach or report the unresolved obligation. Navigation cycles are
useful; mutually citing unproved claims does not close proof dependencies.

For software tasks, preserve the requirement and proposed design or source
identity, relevant build/runtime configuration, and the connections supporting
each claim. For resource comparisons, identify the objective, baseline, cost
model or measured workload, and tradeoffs. Before implementation, record model
guarantees and future correspondence obligations separately. Use
[math-code](../../math-code/SKILL.md) when those connections are the live task.

Use the available tools; skills do not grant tools or execution permissions.
Inspect the existing project before changing dependencies or configuration.
Keep work portable: no required MCP name, proprietary tool, home directory,
model identifier, hook, or ability to spawn agents.

When tools are absent, continue the mathematical reasoning possible without
them and state which verification remains unperformed. Do not describe
unexecuted code as checked. Keep exploratory holes separate from completed
proof artifacts. Preserve the original statement and accepted source files.

For a sustained investigation, a useful ledger row is:

`claim | assumptions | prerequisites | evidence/status | artifact | open step`

Distinguish prerequisites that must all hold from alternative proof routes.
An unproved lemma remains an obligation wherever it is used. If tasks are
delegated using capabilities authorized by the host, send the same claim
identity and require evidence at the same standard on return.

## Route exploration

One failed attempt is evidence about that route, not about the problem.
When a route fails, record the route and the exact step where it broke, then
try a genuinely different one: another architecture or mechanism from the
method's list, a change of representation (dual, generating function,
complement, quotient), a strengthened or generalized statement, a special
case or small instance to compute, or a known result found through literature
search. A variant of the same idea does not count. Each new route should
either avoid the recorded failure point or attack it directly.

Report `Unresolved` only when one of these holds:

- about three distinct routes have failed (fewer when the problem is routine
  and the obstruction is evident);
- two routes broke at the same obstruction, which then becomes the finding:
  attack it with a counterexample or literature search, or report it as the
  missing step;
- a counterexample, or the user's scope or time limit, ends the search.

Return the routes tried and where each broke. Loading only the needed guides
limits what you read, not how many approaches you consider. This rule governs
effort only: it never permits presenting an incomplete argument as proved.

For redistribution, retain the bundle's [provenance and license](provenance.md).
