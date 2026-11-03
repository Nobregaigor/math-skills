# Connect claims to software

Use when selecting how reasoning reaches a design, implementation, or result.
Apply the [shared contract](../../math-solve/references/contract.md); evidence
status belongs to each claim, not to the whole project.

## Identify the missing connection

| Connection | Obligation |
| --- | --- |
| Requirements to specification | Properties represent the user's intent, including failures and boundary cases |
| Runtime data to mathematical objects | Encoding, decoding, and representation invariants preserve the relevant meaning |
| Implementation to model | Source operations and state realize the modeled behavior |
| Original to candidate | Required observations are preserved, or an allowed relaxation is met |
| Execution to resource model | Charged operations and storage correspond to the claimed resource |
| Experimental workload to intended use | Results apply to the input distribution, scale, and environment being discussed |

For a deterministic pure function, a useful shape is
`Rin(x, a) and pre(a) -> Rout(run(x), model(a))`.
Specify how failures and nontermination are represented; a theorem conditional
on successful return is not a termination theorem. Stateful or nondeterministic
code may need simulation or trace refinement. Refinement requires every
implementation behavior to be allowed by the specification; equivalence requires
the chosen relation in both directions. Trace inclusion alone is satisfied by
code that does nothing or never responds, so progress and termination need
separate obligations. State
which observations matter before comparing implementations.

## Check the reasoning

Model only the behavior the claim concerns, from source that was read. Each
pair below must separate the cases; a property that holds on both models
does not support the claim.

| Claim | Checked shape |
| --- | --- |
| Cause | A concrete input on which the failing model violates the property, e.g. `bad x ≠ spec x` by `decide` |
| Repair | The same property for all permitted inputs on the repaired model |
| Preserved behavior | `∀ x, pre x → obs (new x) = obs (old x)`, or the permitted relaxation |
| Invariant | Initial states satisfy it and every modeled transition preserves it |

Record the file, command, `#print axioms` output, and the model-to-source
mapping. A `sorry`, custom axiom, or unchecked file prevents a formally checked
status. Model fidelity is the implementation-to-model connection above and keeps its own status.

## Select an approach

| Approach | Use when | Remaining obligations |
| --- | --- | --- |
| Executable reference model | A small model can serve as an oracle for existing or prototype code | Model fidelity, test coverage, and representation wiring; sampled agreement is not universal equivalence |
| Source translation | Available tools support the relevant source features | Source revision, translation semantics, trusted tooling, external calls, and unsupported features |
| Verified component | The application can execute a proved core | Build/runtime trust, wrappers, data conversion, preconditions, and integration paths |
| Output certificates | Checking answers is simpler than proving the producer | Checker soundness and exact input/answer binding through the real interface |
| System model | Properties concern workflows, state, or protocols | Concrete operations simulate allowed transitions under stated environment assumptions |

Approaches compose. Use [certificates](../../math-algorithms/references/certificates.md)
for result checking and [state and concurrency](state-and-concurrency.md) for
system models. A verified core can sit inside a system model; a reference model
can test its wrapper. Calling a foreign function establishes interoperability,
not a proof of that function's semantics.

For manual models, justify the source-to-model relation separately. For generated
models, record tool/configuration identity and the semantic scope of translation.
Inspect actual support before relying on a language feature. An AI-generated
translation is a proposed model until correspondence is established.

## Preserve scope through the graph

Carry requirement identity, source/design identity, assumptions, evidence, and
the open connection to the next skill. Use [formalization](../../math-formalize/SKILL.md)
for exact checked declarations; return to the caller to assess source coverage.
A source digest detects changed bytes, not semantic correctness. Reassess
affected evidence when source, dependencies, configuration, or requirements change.

Before code exists, record model guarantees and future implementation obligations.
For existing code, state whether correspondence is assumed, reviewed, tested,
proved, or formally checked, using the shared statuses for the underlying claims.
Mixed evidence is expected: a checked model theorem can coexist with tested
integration and an observed speedup.
