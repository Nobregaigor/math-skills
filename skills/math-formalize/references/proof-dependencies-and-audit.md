# Audit mathematical dependencies and exact statement consumption

Use for a source-facing formal development or a multi-lemma proof whose trust
claim depends on what was actually used. Scale the record to the task; immutable
manifests and release machinery apply only when the project requires them.

## Build the obligation graph

For each node, record its exact statement or definition, source locator,
formal export if any, assumptions, evidence status, and unresolved leaves.
At an edge, record where the consumer applies the prerequisite and what
arguments or hypotheses are supplied. Mere import reachability is not use.

Conjunctive prerequisites and alternative proof routes differ. A node requiring
both A and B cannot be closed after proving only A. If either route suffices,
record the alternatives explicitly instead of inventing dependencies on both.
Reject circular justification unless a separate induction or fixed-point theorem
validates the cycle with its own hypotheses.

Source argument topology and formal proof status are independent: a fully
reviewed dependency graph can still have every formal node unproved.
For navigation between guides, use the skill links; that graph is allowed
to revisit methods and is not the mathematical obligation graph.

## Worked audit: preserve a uniform constant

The source states `exists C>0, forall n, forall x in X, |f_n(x)|<=C`.
An export of `forall n x, exists C>0, |f_n(x)|<=C` changes the witness dependency.
On a singleton domain with `f_n(*)=n`, the latter holds using `C=n+1`; the
source statement fails because the natural numbers are unbounded in the reals.

A successful compilation of the weaker type does not discharge the source
node. Reconstruct the intended type independently and compile a direct use of
the export at that type. Such a probe must have a proof body consisting of the
actual export/application, with no added premise containing the missing bound.
Review underlying definitions as well; a type probe cannot repair a weakened
meaning-carrying predicate.

## Expand assumptions enough to see obligations

Classify inputs as original premises, standing assumptions, typing structure,
explicitly accepted corrections, or added mathematical requirements. Expand
project-owned aliases, records, and typeclasses when they could conceal premises.
Preserve the exact logical role rather than treating every structure field as
harmless typing data.

Suppose the source claims `H -> C`, while a helper proves `H -> B -> C`.
The helper is useful when its caller proves `B`. Publishing that helper as the
source theorem leaves a missing proof obligation. Bundling `B` into `GoodInput`
does not change that fact. Consume the proof of `B` inside the final argument.

For a definition characterized by a property, prove the characterization and
the relevant uniqueness or choice independence before consumers rely on those
properties. If the specification permits any witness, uniqueness is unnecessary;
verify exactly the properties callers require. A convenient inhabitant of the
right codomain is insufficient to implement a particular source-defined object.

## Separate the trust checks

1. **Correspondence:** intended statement and definitions match the export.
2. **Coverage:** the checking command actually includes that file/declaration.
3. **Assumptions:** transitive dependencies satisfy the chosen trust policy.
4. **Kernel checking or replay:** the declarations passed the required checking
   route, especially when custom elaboration can modify how declarations are added.
5. **Implementation interpretation:** the theorem covers the actual parser,
   certificate, mathematical model, or executable being claimed.

In Lean, an axiom report describes dependencies; it is not itself a replay of
all declarations through the kernel. Custom metaprogramming or disabled checking
can change what a successful ordinary build establishes. Use the project's
supported replay or independent checker when that assurance is required;
verify its command semantics rather than assuming an exact module selector.

Lexical scans can miss constructs hidden by syntax or imported code and can
flag comments or unused declarations. Treat scans as triage. Include newly
created files in target coverage, and report zero checked targets explicitly.
An admitted goal in a draft cannot be consumed as a completed proof.

## Validate a guard by the failure it must catch

For an assurance mechanism, keep representative negative mutations: an extra
unproved premise, the same premise hidden in a bundle, an unimported target,
a changed definition body, or a custom unchecked declaration where relevant.
Record which mechanism rejected each mutation and the actual exit status.
A stale success marker cannot override a failed subprocess.

These mutations assess the guard's scope, not the truth of every future theorem.
Keep intentionally invalid files outside ordinary proof targets. Follow project
authorization when any test would execute custom elaboration or change trust settings.

## Source trail

Original synthesis using `LeanAutoformalizationSkills-main`:
`skills/lean-statement-audit/SKILL.md`,
`skills/build-proof-dependency-graph/SKILL.md`,
`skills/lean-orchestrator/references/landing-guards.md`;
and `math-skills-main`: `audit-lean4-proofs/SKILL.md`,
`formalize-math-proofs/SKILL.md`.
Project-specific frozen-file approval, provider quarantine, and publication
procedures were intentionally not generalized into mandatory steps here.
