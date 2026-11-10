# A hierarchy for loading, a graph for navigation

The library separates **what an agent discovers** from **what it can reach**.
Only `math` appears in Codex's default discovery context. It routes to seven
workflow entries whose `agents/openai.yaml` policies disable implicit invocation.
All eight remain manually invocable; file links let the agent read workflow
instructions on demand. Other hosts may expose all entries because this policy
is Codex-specific.

The expanded implementation has 22 method guides and 62 references, including
41 new focused domain leaves. Reference count is governed by meaningful method
coverage; only entry files participate in discovery. The
[coverage matrix](coverage/domain-coverage.md) records implemented scope and evaluation
evidence separately.

A large flat catalog makes many descriptions compete for attention and makes
the agent choose among overlapping tasks too early. Simply moving that catalog
behind one large index preserves much of the same selection problem. Here,
each choice reduces the question: kind of work, method, then concrete obligation.

## The hierarchy

| Level | Representation | Question answered | Loading rule |
| --- | --- | --- | --- |
| 1: Entry | `math/SKILL.md` and seven workflow `SKILL.md` files | What kind of work is needed? | Codex discovers math automatically; users may select any entry |
| 2: Method | `methods/*.md` | What workflow addresses the current obstacle? | Read the selected method |
| 3: Reference | `references/*.md` | What domain, tool, or trust conditions matter here? | Read only when the live obligation calls for it |

Assets support execution; they are not another skill level. The shared claim
contract is a reference used across entries. It is read once and reused.

```mermaid
flowchart TD
  M[math] --> S
  M --> P
  M --> A
  M --> N
  M --> V
  M --> K
  S[math-solve] --> F[Formulate]
  S --> C[Counterexample]
  S --> L[Literature]
  S --> R[Review]
  P[math-prove] --> PC[Construct proof]
  P --> PB[Bounds]
  P --> PA[Algebra / arithmetic]
  P --> PD[Discrete structures]
  P --> PG[Analysis / geometry]
  P --> PP[Probability / optimization]
  P --> PF[Foundations]
  A[math-algorithms] --> AD[Design]
  A --> AA[Analyze]
  A --> AV[Verify]
  N[math-compute] --> NE[Experiment]
  N --> NM[Model]
  V[math-formalize] --> VL[Lean]
  V --> VP[Existing prover]
  K[math-code] --> KE[Explore]
  K --> KV[Verify software]
  K --> KD[Debug]
  K --> KO[Optimize]
  KE --> KT[Design tradeoffs]
  KV --> KC[Correspondence / semantics]
  KD --> KC
  KO --> KR[Resource models / measurement]
  PC --> D[Selected domain reference]
  PB --> D
  PA --> D
  PD --> D
  PG --> D
  PP --> D
  PF --> D
  AD --> T[Design and cost patterns]
  AA --> T
  AV --> Q[Certificates]
  NE --> E[Tools and errors]
  NM --> O[Model obligations]
  VL --> Z[Statement trust / discovery / structure]
```

The diagram shows loading choices, not a command sequence. The actual graph
is the relative Markdown links in the files. It needs no separate graph
database or second manually maintained route registry.

The source/coverage records validate those direct method-to-leaf links; they
are documentation evidence, not a runtime router. Lateral method or reference
cross-links stay within existing levels and do not introduce a fourth level.

## The topology

Here “topology” describes the organization and connections of the information
graph. It does not assert a mathematical topological-space structure.

Two edge types serve different purposes:

- **Refinement edges** move from an entry to a method to a focused reference.
  They create the broad-to-narrow funnel.
- **Cross-links** move to a complementary method when the current obligation
  requires it. They permit useful cycles, such as proof, counterexample check,
  revised conjecture, and proof again.

Examples of real routes:

```text
math-solve -> formulation -> math-prove -> construction -> analysis reference
math-algorithms -> verification -> certificates -> math-formalize -> Lean
math-compute -> modeling -> identifiability -> counterexample -> revised model
```

At a transition, carry the original target, assumptions, evidence status,
and unresolved obligation. The destination completes that obligation and
returns the result. Reading a shared reference does not restart the router.
Repeating a route without new evidence is a reason to change the method or
state an unresolved step, rather than reload the same files.

This graph differs from a **proof-dependency graph**. Navigation can cycle;
an ordinary proof cannot justify claim A by B and B by A. A legitimate
mutual-induction or fixed-point argument needs its own foundation and closing
conditions. Prerequisite edges are also distinct from alternative proof routes:
the former require all inputs, while the latter offer different ways to proceed.

## Module design

Each entry is a module with a small interface: a kind of task, selection
conditions, and the evidence it returns. Its implementation includes method
and reference files. Depth comes from meaningful reasoning behind that small
interface, rather than the number of files.

The shared claim/evidence contract provides locality for quantifier fidelity,
bounded-search interpretation, assurance status, and input identity. Method
guides own their particular obligations. Domain references own conditional
mathematical applicability rules. A change to an evidence rule happens once.

The formalization module has a real adapter seam: the implemented Lean method
and a project-driven method for an existing different prover. The latter
does not pretend to supply tested commands for every proof assistant.

The installer is an environment adapter: it copies the same sibling bundle
into an explicit discovery directory. It does not rewrite the reasoning for
each harness. No hooks, provider registrations, or hidden tool dependencies
are required for the mathematical instructions.

## Software reasoning

[math-code](../skills/math-code/SKILL.md) owns the connection between requirements,
models, proposed designs, actual source, and execution. It accepts informal
specifications and partial implementations. Four objectives select methods:
explore designs, verify properties or particular results, debug failures, and
optimize a defined resource objective. Exploration includes requirements
clarification, feasibility, design-space exploration, and tradeoff analysis.

Five approaches remain available across those methods: executable reference
models, source translation, verified components, output certificates, and system
models. They are connection strategies, not additional loading levels or evidence
statuses. Certificate checking is a verification branch. Seven focused references
cover correspondence, design tradeoffs, program semantics, state/concurrency,
numerical behavior, resource models, and measurement. Existing certificate and
mathematical guides remain their owners; the new entry links to them.

## Plain-language explanation

`math-explain` is a terminal step, not a proof method. Other entries hand it a
finished result; it returns the same claim in simpler words. It reads the shared
contract so that assumptions, quantifier order, and evidence status survive the
rewrite, and its single reference lists safe and unsafe simplifications. It adds
no mathematical content of its own.

The implementation remains language-independent by discovering relevant source,
build, and runtime semantics. No universal language translator or installed
profiler is assumed. Before implementation, model guarantees leave future
source/execution correspondence explicit. Behavior preservation, modeled cost
improvement, and measured improvement are separate claims.

```mermaid
flowchart LR
  C[math-code] <--> S[math-solve]
  C <--> A[math-algorithms]
  C <--> P[math-prove]
  C <--> N[math-compute]
  C <--> F[math-formalize]
  F --> L[Lean or existing prover]
```

These cross-links are conditional routes. The algorithm entry owns abstract
constructions and cost arguments; the proof entry owns mathematical deductions;
computation owns mathematical experiments; formalization owns exact checked
statements. The software caller evaluates whether returned evidence establishes
the required connection. For example:

```text
math-code/explore -> math-algorithms/design -> return candidate construction
math-code/explore -> math-compute/experiment -> return cost evidence
math-code/optimize -> math-code/verify -> return preservation evidence
math-code/verify -> math-formalize/lean -> return checked theorem and assumptions
math-code/debug -> math-solve/counterexample -> return failing invariant instance
```

Carry target identity, assumptions, evidence, and the open obligation through
these routes. The links themselves are the navigation graph; there is no second
runtime registry. The validator rejects unreachable resources while permitting
navigation cycles. Such cycles do not justify circular proof dependencies.

Cross-links also appear inside the existing methods and focused references at
the point their obligations change. Agents starting in formulation can move
directly to software exploration; proof and certificate workflows can move to
source/interface verification; computation and counterexamples can lead to
runtime diagnosis; cost analysis can lead to implementation measurement.
Both Lean and existing-prover methods return formal evidence to the software
caller. Formal proof repair retains ownership of tactic and elaboration errors.

The [shared contract](../skills/math-solve/references/contract.md) defines the
handoff: calling workflow, requested outcome, exact sub-obligation, target
identity, assumptions, evidence status, and remaining gap. A destination returns
the result with its limitations; it does not restart routing or expand the
user's authorized task. Existing methods keep abstract mathematical work local
until an implementation or execution connection is actually needed.

Graph tests use the validator's Markdown parser. They check reachability between
every pair of entries with the shared contract and provenance hubs excluded,
and direct links at the important obligation boundaries. This prevents shared
support links or illustrative code fences from concealing missing navigation.
The test expectations are regression checks, not another runtime route registry.

## Source analysis and design choices

The supplied local inputs contain 183 skills. The
[inventory](coverage/inputs/source-inventory.json) records every entry path, line count,
and SHA-256, plus aggregate snapshot identities. These are identities of
the supplied files, not verified upstream commits.

| Input snapshot | Observed design | Retained in this library | Left outside the core |
| --- | --- | --- | --- |
| LeanAutoformalizationSkills-main: 12 skills | Lean router, source fidelity, orchestration, graph and release machinery | Statement audit, constant dependencies, exact-type checks, axiom and build distinctions | Frozen campaign manifests, compiler wrappers, release processes |
| math-skills-main: 162 skills | Broad task, domain, tool, and Lean coverage; 86 research entry points | Claim/evidence separation, domain applicability, numerical error, modeling, certificates | Repeated boilerplate, separate discovery entries for every field or package |
| skills-main: 9 skills | Compact Lean/Mathlib development and maintenance workflows | Stage-based diagnosis, minimized failure preservation, targeted checking | Compiler contribution, nightly integration, PR messaging and cache deletion |

The first collection and all nine compact Lean skill bodies were read. All 162
math collection entry metadata were inventoried; cross-cutting and representative
domain bodies, references, and helpers were read deeply. The remaining reference
bodies were inventoried rather than exhaustively read. The Lean documentation
was read first, with its running declaration structure inspected. None of the
source collections was executed as a mathematical benchmark.

The domain expansion subsequently read relevant playbooks, method-selection
guides, acceptance cases, and selected helper implementations across all 86
research domains. Exact supporting resources and their digests are in
[domain-source-evidence.json](coverage/domain-source-evidence.json). Subject labels remain
broader than the implemented methods: each matrix row states scope and limits.

All 183 source entries have a disposition: 113 map to scoped domain guidance,
47 to shared workflows, 14 are deliberately not ported, and 9 retain explicit
gaps. [Source coverage](coverage/source-coverage.md) identifies them individually.
This accounting does not imply equivalence with every source helper or
exhaustive coverage of any mathematical field.

The requested reverse-engineering skill routes complete source analysis to
ordinary repository tools. No new binary-analysis session was needed. Existing
REA evidence in the Lean docs remains evidence about the inspected compiler,
not evidence that this new skill library solves every mathematical problem.

The new library is an original synthesis, with conceptual provenance in
[PROVENANCE.md](../PROVENANCE.md). Its dedicated algorithm method joins state
design, invariants, termination, correctness, complexity, and refinement rather
than scattering those obligations among domain-specific entries.

## Verification and limits

The structural suite checks seven installed entries, the single implicit Codex
entrypoint, and reachability from math. It recognizes invocation metadata, rejects nested
`SKILL.md` files, validates the 500-line cap on all skill resources, checks links,
and ensures every guide or asset is reachable from an entry. Relocation tests
exercise the shared-link interface. Installer tests check collision preservation
and ordinary-error rollback in temporary directories.

Portability checks include Windows reserved device basenames following
[Microsoft's naming rules](https://learn.microsoft.com/en-us/windows/win32/fileio/naming-a-file).
An independent review exposed that missing guard; the suite retains its
regression check.

The expanded suite checks structural, packaging, coverage-integrity, and
exact-example properties. It checks direct method routes, source-resource ownership
and digests, and case-bound run sections and artifact hashes. A prepared case
cannot become passing evidence merely because a guide or README exists.
These checks establish record integrity; mathematical verdicts still require
assessment of the actual response.

The standard skill-creator validator was also run on each entry using an
existing PyYAML installation; the library itself does not depend on it.
The included certificate compiles with Lean 4.35.0. Independent forward tests
exercise selected mathematical traps and a fresh checked theorem; their
[report](../evals/runs/results-2026-11-02.md) records the scope.

The [expanded report](../evals/runs/expanded-results-2026-11-02.md) adds 47 prepared
domain cases, all 47 completed response assessments, and 11 suites of exact finite
oracles. The final 29 responses include replayable exact and numerical checks.
Supplemental [Lean checks](../evals/runs/lean-checks.md) now attach exact-scope
formal evidence to 18 cases. Three files pass `--trust=0` with pinned Lean and
Mathlib identities; substantial full theorems and finite/scaled subclaims remain
distinct. Twenty-nine cases have no Lean coverage.

[Live entry checks](../evals/runs/live-harness.md) exercised the original five entries in
the actual Codex CLI, natural-language selection, and a fresh routing retest
after correcting the exact-LP pointer. Native traces and installed-file digests
are retained separately from the earlier deductive verdicts. The coverage
matrix exposes these assurance types separately. Some tasks follow worked guide
examples, so these are guided acceptance checks, not evidence of unseen-task
transfer. No baseline, cross-harness or repeated-trial comparison was made.

These checks establish package consistency and selected observed behavior.
They do not establish effectiveness across all mathematical domains, live
discovery in every harness, or correctness of arbitrary generated proofs.
The [software cases](../evals/cases/domain-code.json) extend evaluation to early
design decisions and source/execution connections. All twelve now have assessed
responses. Their results are recorded separately from the original mathematical
and live-harness evidence;
see [evaluation scope](../evals/README.md#software-connection-cases).

General capability, routing efficiency, and agent improvement require a larger
evaluation with baselines and independently assessed outputs.

## Software execution evidence

The [software execution report](../evals/runs/code-execution.md) adds two fresh
CLI sessions: explicit invocation and observed implicit selection of math-code.
Native traces, final answers, installed digests, and statuses are retained.
One initial outer-sandbox initialization failure is preserved separately. The
agent sandboxes remained read-only and no user skill installation changed.

A Lean scalar-checker soundness theorem was checked with `--trust=0`; concrete
Python, Rust, C++, and TypeScript adapters exercised it with accepted, wrong-input,
and malformed proposals. TypeScript ran through Node type stripping without a
static checker. The source/runner identities, tools, expected and actual exits,
and raw outputs are bound in a runtime record with `fixture-integration` scope.
The record also retains local scan/index timing samples and separately measured
peak traced Python memory, including index construction in the timed candidate.

These checks establish this bridge and these workloads. No universal source
translation, formal parser/adapter proof, cross-machine speedup, or measured
skill-effectiveness improvement follows. Earlier reasoning-only reports retain
their original scope; all twelve software response cases are now assessed.
