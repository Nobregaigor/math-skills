# Logic, computability, sets, and types

Read this when the decisive issue concerns quantifiers, formal theories, models,
computability, cardinality, or a distinction between mathematical objects and
their representations. Make the ambient logic and theory explicit when they
affect the conclusion.

## Translate the logical target

Write binders and their dependencies before selecting a method.

- To prove `for all x, there exists y, R(x,y)`, the witness may depend on `x`.
  To prove `there exists y, for all x, R(x,y)`, one witness must work uniformly.
- Refuting a universal statement needs one admissible counterexample. Refuting
  `for all x, there exists y, R(x,y)` needs an `x` for which every admissible `y`
  fails; one unsuccessful pair is insufficient.
- For an implication, check satisfiability or consistency of its hypotheses when
  vacuity would undermine the intended interpretation.
- An equivalence requires both directions. A translation preserving truth in one
  direction may suffice for one reduction and fail the reverse task.
- In constructive settings, distinguish `not not P` from `P`, and negated
  universals from existential witnesses unless the needed principle is available.
- State whether existence asks for a logical witness, a definable selection, an
  effective algorithm, or a runtime value. These are different requirements.

Keep object-language formulas separate from metatheoretic statements about those
formulas. A variable ranging over elements of a model differs from a metatheoretic
variable ranging over all formulas or all models.

## Formal theories and semantic arguments

Specify the language, axioms, inference rules, model class, and consequence relation.
Distinguish syntactic derivability from truth in one model or all models of a theory.

- A soundness proof shows that inference rules preserve semantic truth, usually by
  induction on derivations. Verify the valuation and variable-binding conventions.
- A completeness theorem needs its exact logic and semantics. First-order
  completeness does not imply every true arithmetic sentence is provable in a
  particular effectively axiomatized arithmetic theory.
- A compactness application needs finite satisfiability of the entire proposed
  theory, including the newly added constants or constraints.
- For an independence claim, identify the base theory and prove the required
  nonderivability or model constructions. Failure of a search is not independence.
- A relative consistency argument has a conditional conclusion. State the source
  consistency assumption and the exact target theory interpreted or modeled.
- For a model-theoretic construction, prove preservation of every required symbol
  and relation. An embedding, elementary embedding, and isomorphism impose
  different obligations.

For a countermodel argument, explicitly give the domain, interpretation of symbols,
and valuation if needed; verify all premises and evaluate the false conclusion.
Finite truth tables cover the encoded propositional formulas, not arbitrary
first-order quantification or an intended infinite theory.

## Computability, decision procedures, and reductions

Specify input encoding, permitted machine model, and the decision, search, or
enumeration task. Treat a promise as part of the input specification.

- A decision procedure halts with the correct Boolean answer on every admissible
  input. A semidecision procedure may halt only on one side; identify which side.
- For an enumerator, prove every output belongs to the target set and every target
  element eventually appears. Duplicates and output ordering are separate properties.
- To prove total computability, justify each subroutine and a well-founded
  termination argument. Executing many examples cannot establish totality.
- To transfer undecidability from `A` to `B`, construct a computable map or oracle
  procedure with the exact equivalence needed by the chosen reduction. The
  direction must permit a hypothetical solver for `B` to solve `A`.
- A complexity reduction additionally bounds time and output size in input length.
  A computable but expensive reduction can support undecidability without the
  polynomial resource guarantee needed for a hardness claim.
- In a diagonal argument, ensure the enumeration covers the purported class and
  the constructed object is well-defined. Explain why disagreement at the selected
  index contradicts the claimed coverage.
- Self-reference and incompleteness arguments require the theorem's effective
  axiomatizability, expressive strength, and consistency or soundness hypotheses.
  Apply the exact form available instead of conflating different incompleteness results.

For an encoding transformation, prove decoding or semantic correspondence before
using the transformed task. A solver result about the encoding leaves a gap until
its relation to the original statement is established.

## Sets, ordinals, and size

- For cardinal comparison, construct an injection, surjection, or bijection and
  state the implication licensed by the ambient choice assumptions.
- For countability of a union, specify index countability and how enumerations of
  the members are available. A family of individual existence statements can hide
  a simultaneous choice requirement in a constructive or choice-restricted setting.
- Distinguish a set from a proper class before forming a purported collection of
  all objects of a kind. Specify a universe or other size convention when needed.
- Cardinal arithmetic measures sizes; ordinal arithmetic records order types and
  is generally noncommutative. Identify which structure the notation represents.
- Transfinite recursion needs a well-order or well-founded relation and a justified
  recursion theorem. An induction step may assume only earlier cases in that order.
- For a quotient set, define an equivalence relation and show constructions are
  independent of representatives. Selecting representatives can require additional
  choice even when the quotient itself exists.
- For forcing or inner-model arguments, state the ground model, forcing notion or
  inner model, relevant preservation facts, and relative consistency interpretation.
  Properties of one extension are not unqualified statements about every universe.

For Cantor-style arguments, keep the domain of a proposed enumeration or surjection
fixed and prove that the diagonal object belongs to the collection being enumerated.
The contradiction comes from the exact membership equivalence, not mere largeness.

## Types, constructions, and formal representations

Use the type discipline of the selected assistant or mathematical foundation.
When proof erasure or restricted elimination is relevant, inspect how witnesses
are represented rather than assuming every existential proof is executable data.

- A dependent type or subtype can store an invariant; constructing it requires the
  invariant, while consuming it can reuse that proof. It does not automatically
  establish completeness of a search or correctness of external parsing.
- Equality, isomorphism, equivalence, and observational equivalence have different
  elimination or transport principles. Supply the map connecting them when needed.
- In dependent constructions, record universe levels or size constraints that
  affect whether a definition is admissible. An informal self-containing universe
  requires justification in the chosen foundation.
- Classical choice can prove existence of a selection without giving an effective
  selection algorithm. Keep noncomputable definitions separate from executable code.
- A theorem prover checks the proposition encoded by its declarations under their
  transitive assumptions. Statement fidelity and the selected trust model remain
  separate review obligations from acceptance by its checker.

## Adversarial checks

Every natural number has a larger natural number, but no natural number exceeds
all natural numbers. This tests swapping existential and universal quantifiers.

Ordinals satisfy `1 + omega = omega`, while `omega + 1` is strictly larger than
`omega` as an ordinal. Both have the same countable cardinality. This tests
conflating cardinal size, order type, and commutative arithmetic.

A terminating search over inputs up to a fixed bound can decide that finite
restriction of an undecidable problem. It supplies no decision procedure for the
unrestricted problem until a theorem proves the bound covers every relevant case.
