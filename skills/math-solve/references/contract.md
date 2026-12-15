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

## Dependency audit

Before calling a Standard or Hard result complete, audit what its conclusion
depends on, not only what the question asked. Walk back from each conclusion
and list every step it uses:

- stated lemmas, computed values, and cited results;
- unstated bridges, such as an identity that moves between two forms of the
  same quantity, or a reduction from all cases to finitely many checked ones;
- side conditions and edge cases: empty, zero, boundary, degenerate, or
  exceptional inputs;
- completeness: that a list of cases, solutions, or eigenvalues is exhaustive;
- the match between the model and the problem, including conventions.

Test each step: if it were false, would the conclusion fail? If so, it is an
obligation, whether or not the user mentioned it. A step the conclusion does
not depend on, such as an extra example or a generalization, is optional.

Give each obligation a status from the table above, with its evidence or the
reason it stays open. Report the audit in the answer as a short list, the
**Depends on** list, using four words: *proved* (an informal deductive
argument), *checked* (Certified or Formally checked), *observed*, and *open*
(Conjectured or Unresolved). A refuted step is not a dependency; it changes
the claim.

The audit is a work list, not a report. Each *open* line is your next task,
and so is each *proved* line that is load-bearing, not basic, and expressible
in Lean when Lean is installed. Close it by proof, check, or computation, then
audit again, since closing one step can expose others. Repeat until no such
line remains. A line may stay open only when it is blocked, with the reason
named on the line:

- it needs information or a decision that only the user has;
- it needs a tool the user declined, or one that cannot be installed here
  after asking;
- it stayed unresolved after [route exploration](#route-exploration);
- the user placed it outside the requested scope.

A *proved* line that Lean could check, but cannot because a tool is blocked,
stays *proved*, with the blocked check named on that line.

Call the result complete only when no line is open. Assume the user cannot
close a gap themselves: lead with the result and how far it can be trusted,
and explain each blocked line in plain words, with what would unblock it.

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

When tools are absent, follow the [tool check](tools.md): tell the user what
is lost and offer to install, then continue the mathematical reasoning possible
without them and state which verification remains unperformed. Do not describe
unexecuted code as checked. Keep exploratory holes separate from completed
proof artifacts. Preserve the original statement and accepted source files.

For a sustained investigation, keep the [dependency audit](#dependency-audit) as a ledger, one row per obligation:

`claim | assumptions | prerequisites | evidence/status | artifact | open step`

Distinguish prerequisites that must all hold from alternative proof routes.
An unproved lemma remains an obligation wherever it is used.

Record dead ends with their evidence, re-check lemmas salvaged from failed
arguments before reuse, and when an entry is withdrawn, withdraw what depends
on it.

If tasks are delegated using capabilities authorized by the host, send the same claim
identity and require evidence at the same standard on return.

## Effort triage

Before choosing a method, classify the task once, by
[counted signals](#count-the-signals) and not by impression. The tier sets
both how widely to explore and how much assurance to buy.

| Tier | Signal | Exploration | Assurance |
| --- | --- | --- | --- |
| Routine | No signal. Textbook fact or calculation, one evident method, little rides on it | None | A short informal check; no formal artifact |
| Standard | One or two signals. Known problem class with a real choice of method or representation | Brief [candidate spread](#candidate-spread) | The entry's usual evidence; claims the answer depends on are checked in Lean when it is available |
| Hard | Three or more signals. Open-ended design, optimization, research-level claim, or an obvious approach that looks weak or merely adequate | Full candidate spread, including reformulations | The entry's usual evidence; decisive claims are checked in Lean when it is available, with refutation on the rejected model or approach when that separates them |

### Count the signals

Write a one-paragraph outline of the intended argument before any work. Then
answer each question yes or no from the task as stated and that outline. The
prose in the table describes typical members of a tier; the count decides.

| # | Signal | Yes when |
| --- | --- | --- |
| 1 | Extremal or exhaustive conclusion | The task asks for a sharp bound, an optimum, uniqueness, completeness, or every solution |
| 2 | Alternating quantifiers over an infinite domain | The claim has the form "for every … there is …" or the reverse, over an infinite or continuous set, including limits and ε–δ statements |
| 3 | Several conclusions | The task asks for three or more separate claims |
| 4 | Mixed domains | The outline uses objects or techniques from two or more areas, or changes representation |
| 5 | No named method | You cannot name one theorem or standard technique that closes the claim and say why its hypotheses hold here |
| 6 | Long chain | The outline has more than three intermediate claims, each depending on an earlier one |
| 7 | Open form | The task asks to design, choose, or optimize something, not to establish a given statement |

No signal is Routine, one or two is Standard, three or more is Hard. When an
answer is unclear, count it as yes.

Two fixed rules sit beside the count. A step that the Routine definition
below covers (arithmetic, a direct substitution, a textbook identity or
definition) stays Routine whatever its count. In software optimization, the
measured gap in [optimize](../../math-code/methods/optimize.md) sets the tier.

Evidence during the work raises the tier by one each time one of these first
occurs. Nothing lowers it except the user.

- Two attempts have failed at different steps.
- A small case or a check contradicted the expected answer.
- Three compiles have failed on the same theorem, or one proof has passed
  40 lines.
- The outline was revised and signal 5 or 6 changed to yes.

On a Standard or Hard task, state the tier with the signals counted, for
example `Tier: Hard (signals 1, 2, 5)`. Two agents given the same task should
report the same numbers, and a reader can dispute a specific one. The
thresholds are a convention chosen for consistency; they are not a measure of
mathematical difficulty.

On a Standard or Hard task, check each load-bearing claim in Lean through
[math-formalize](../../math-formalize/SKILL.md) when Lean is installed, and
apply its coverage rule. A Routine step gets no formal artifact, even when
Lean is installed or the user mentions a method for it. Routine means basic
or easily checked mathematics: arithmetic, a direct substitution, a textbook
identity or definition, or any step whose correctness is evident on
inspection. A proof of a basic fact stays Routine. A task with several claims to
prove, or one asking for a sharp bound, completeness, uniqueness, or every
solution, is at least Standard, however familiar its method. If the claim needs Mathlib and Mathlib is missing,
the [tool check](tools.md) asks the user first. State the tier in one line when it limits what
was checked, so the user can raise it. A user's explicit request for a method,
artifact, or assurance level overrides the tier. A conclusion that rests on supplied or measured
numbers is Observed: state that status and the regime on the same line as the
recommendation, for example "Observed for the measured input sizes on this
machine; outside that range, unknown."

## Candidate spread

The first approach that comes to mind is the most typical one, not
necessarily the best. Listing a few approaches does not fix this: such a list
collects the most familiar techniques. Before committing on a Standard or Hard
task, write a short spread:

- four or five candidate approaches;
- at least one or two tail candidates, approaches an expert would rarely reach
  for first: a change of
  representation or problem, a dual or reduction, an approach from another
  field, or avoiding the work entirely;
- for each, the expected payoff, its main risk, and the cheapest observation
  or argument that would rule it out.

In the answer, label candidates as typical or tail. Select in this order,
never by how familiar a candidate is:

1. **Gate:** discard every candidate that a cheap test refutes or that breaks a
   hard requirement, recording its specific objection with the quantity
   behind it ("quadratic: about 10^12 steps at the stated size", "needs three
   times the available memory"), never a bare
   "impractical" or "too slow". Run the cheapest falsifying test of a promising tail
   candidate before discarding it.
2. **Simplicity:** among survivors, prefer the one with the fewest moving
   parts (passes, components, intermediate files, lemmas, special cases).
3. **Payoff:** choose a more complex survivor only when its estimated
   advantage exceeds the uncertainty of the estimate.

For a resource objective, before listing candidates, give every stage a
number (for work that can run in parallel, its time at one stream and at all
cores): measure it yourself when commands can run (never defer a benchmark
that takes under a minute), otherwise state a range as an assumption. A rate
left as a symbol is missing. Then name the binding resource, the ratio to the
floor, and a break-even verdict. Cost each candidate the same way; the gate
rejects one whose estimate breaks a hard limit, and if the simplest survivor is
within about twice the floor, take it. Method and examples:
[floors and verdicts](../../math-code/references/resource-models.md#floors-and-feasibility-verdicts).

A tail candidate earns selection only through this order; the typical approach
often wins, and should when it does. The unselected candidates are the
alternative routes for [route exploration](#route-exploration). Show the spread
to the user when the choice of approach is part of the answer, as in design and
optimization; otherwise keep it brief or internal.

## Route exploration

One failed attempt is evidence about that route, not about the problem.
When a route fails, record the route and the exact step where it broke, then
take the next viable candidate from the spread, or another genuinely different
route: another architecture or mechanism from the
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
