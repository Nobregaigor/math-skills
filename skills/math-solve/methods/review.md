# Review a mathematical result

Use for an existing proof, algorithm, computation, model, or formal artifact.
Apply the [shared contract](../references/contract.md). Review without changing
the artifact unless changes are part of the task.

## Review meaning independently

Read the target statement before its argument. Reconstruct its domains,
quantifiers, witnesses, constant dependencies, and conclusion. Check that
definitions denote the intended objects and that premises admit the intended
instances. A proof of a vacuous or weakened claim can be logically valid.

Trace every essential obligation to established evidence. In long work,
record prerequisite edges at their use sites and identify unresolved leaves.
Circular dependence requires a genuine closing argument, not mutual citation.

## Review the argument at its own assurance level

- **Deduction:** justify theorem hypotheses, directions of implication,
  case exhaustiveness, limiting operations, and exceptional cases. Locate
  where each hypothesis of the target is used; a proof that never uses one
  either has a gap or proves a stronger statement, which a known
  counterexample would refute. Use
  [proof construction](../../math-prove/methods/construct.md) for domain checks.
- **Algorithm:** check representation, invariants, termination, success and
  failure coverage, and the actual cost model. Use
  [algorithm verification](../../math-algorithms/methods/verify.md).
- **Computation:** inspect exactness, conditioning, precision, tolerances,
  independent checks, and reproducibility. Use
  [experiments](../../math-compute/methods/experiment.md).
- **Model:** distinguish structural assumptions, parameter calibration,
  identifiability, validation data, and applicability regime. Use
  [modeling](../../math-compute/methods/model.md).
- **Formal artifact:** inspect statement correspondence, actual checking
  coverage, and transitive assumptions separately. Use
  [formalization](../../math-formalize/SKILL.md).
- **Software claim:** use [software verification](../../math-code/methods/verify.md)
  for model/source or checker/interface coverage and
  [software optimization](../../math-code/methods/optimize.md) for resource
  improvements. An established runtime failure can lead to
  [debugging](../../math-code/methods/debug.md); preserve review-only scope
  unless a repair was requested.

Attack the most consequential gap with a small exact check or
[counterexample](counterexample.md). Failure to find one does not close the gap.

Review adversarially: treat each step and citation as unchecked until the
review establishes it, and read the artifact against the original statement
before the author's explanation of it.

## Report actionable findings

For each substantive issue, give the claim or location, the failing argument,
its consequence, and the smallest correction or remaining obligation.
Distinguish false statements, incomplete proofs, implementation errors,
unsupported assurance claims, and presentation issues.

State what was checked and what remains unverified. A clean review is evidence
within its scope, not a universal correctness certificate.
