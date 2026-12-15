# Construct a deductive argument

Use for general mathematical claims. Apply the
[shared contract](../../math-solve/references/contract.md).

## Choose the mathematical seam

State an intermediate result that the rest of the argument can consume
without knowing its proof. Prefer existing mathematical structures and
theorems to parallel definitions that make every later use require conversion.

Load the domain reference matching the live obligation:

For a substantive domain procedure, cross to the appropriate method at this
same level: [algebra/arithmetic](algebra-arithmetic.md),
[discrete structures](discrete-structures.md), [analysis/geometry](analysis-geometry.md),
[probability/optimization](probability-optimization.md), or [foundations](foundations.md).
These select focused reference leaves. The table below provides broader
cross-domain applicability checks when those are the current need.

| Objects or obstruction | Reference |
| --- | --- |
| Algebraic structures, arithmetic, categories, homology | [Algebra and arithmetic](../references/algebra-and-arithmetic.md) |
| Limits, spaces, operators, geometry, differential equations | [Analysis and geometry](../references/analysis-and-geometry.md) |
| Counting, graphs, random variables, statistical statements | [Discrete mathematics and probability](../references/discrete-and-probability.md) |
| Logic, sets, types, computability, model-theoretic claims | [Logic and foundations](../references/logic-and-foundations.md) |

## Attack the uncertain step

Work backward from the conclusion and forward from the premises until the
missing bridge is explicit. Test that bridge on degenerate and adversarial
examples before expanding routine details.

Start with the proof architecture most likely to expose the needed
information. Unless the claim is Routine, pick it from a
[candidate spread](../../math-solve/references/contract.md#candidate-spread)
over this list and beyond it; the list is also the fallback menu: when one
fails, take another.

- **Induction:** identify the well-founded object; generalize any parameter
  that varies between hypothesis and step. Establish base cases and a step covering every
  constructor, or for well-founded induction assume the claim for all smaller elements.
- **Invariant or conservation law:** define the state and prove initialization,
  preservation, and how the terminal condition yields the claim.
- **Contradiction or minimal counterexample:** negate the exact target; justify
  existence of a minimal obstruction before using minimality.
- **Construction:** give a witness and verify every required property. An
  existence proof using choice or excluded middle is not automatically an algorithm.
- **Equivalence or classification:** prove each direction and verify that
  maps descend to any quotient. Prove inverse laws at the requested equality.
- **Local-to-global:** identify the gluing or compactness theorem and its
  compatibility or finiteness assumptions explicitly.
- **Limit or approximation:** prove existence of the limiting object and
  justify passage of each property to the limit.

When the bridge needs another theorem, use
[literature search](../../math-solve/methods/literature.md) and retain its exact
hypotheses. When a bridge fails, first ask whether the route or the claim is at
fault. If the obstruction is specific to the route, try another architecture
with the recorded failure point in view. If the bridge itself looks false, use
[counterexample search](../../math-solve/methods/counterexample.md) rather than
adding the desired conclusion as a premise.

## Close the obligations

Name helper lemmas where they capture reusable mathematical meaning, not
merely a single manipulation. When the argument is too large to hold as one
chain, split it with [decomposition](../../math-solve/methods/decompose.md)
and check that the lemma statements entail the target before proving them. Distinguish all-required prerequisites from
alternative routes. Discharge obligations at the places they are consumed.

For a numerical or combinatorial discovery, explain how it becomes a general
argument: interpolation degree bound, complete finite reduction, certificate
soundness, or another explicit bridge. Samples alone remain observations.

Read the finished argument at the original quantifier order and generality.
Check exceptional cases, nonempty domains, strict versus weak inequalities,
and any constant that accidentally acquired extra dependencies.

Check that the argument uses every hypothesis, and name the step where each
one enters. An unused hypothesis means either the proof has a gap or the
theorem holds without it; decide which, testing the stronger statement on a
known counterexample to the claim without that hypothesis.

Return a complete proof when obtained. If an architecture fails, record where
it broke and try another from the list above, following the contract's route
exploration rule. Only then isolate the strongest proved lemma, the routes
tried, and the unresolved bridge. Finish through
[review](../../math-solve/methods/review.md) when a separate audit is needed.

For a theorem intended to cover a program, return its exact assumptions and
conclusion to [software verification](../../math-code/methods/verify.md) for the
model/source connection. For a required checked proof, use
[formalization](../../math-formalize/SKILL.md); for an executable construction,
use [algorithm design](../../math-algorithms/methods/design.md). Complete only
the obligation requested by the calling workflow rather than starting a new task.
