# Logic, models, and effective constructions

Use for semantic entailment, compactness, countermodels, decidability, or reductions.
Fix the object language, theory, interpretation, and computational encoding first.
This guide supplies two concrete proof architectures; it does not decide arbitrary
first-order theories or supply an independence proof for a particular set theory.

## Select the conclusion and evidence

| Target | Construction | Decisive check |
| --- | --- | --- |
| Semantic consequence | Arbitrary model and assignment satisfying premises | Conclusion follows in that same interpretation |
| Nonderivability | Countermodel plus soundness | The model satisfies every axiom of the theory and falsifies the target |
| Infinite satisfying object | Compactness or finitely branching tree | Every finite constraint system is satisfiable |
| Decision procedure | Total effective evaluator | Both answer directions and termination |
| Undecidability | Computable reduction from a known undecidable task | Correct direction, equivalence, effective translation |

Distinguish truth in one intended structure from validity in every structure,
and both from derivability in a chosen theory. First-order completeness does
not make the true theory of arithmetic effectively decidable.

## Worked construction: compactness for finite coloring

Let `G` be a countable graph with vertices `v_0,v_1,...` and let `k>=1` be finite.
Suppose every finite induced subgraph admits a proper coloring with `k` colors.
Construct a tree whose level `n` consists of all proper colorings of
`{v_0,...,v_(n-1)}`. A child extends its parent's coloring by one color.

1. Each level is nonempty by the premise. Restriction of a proper coloring
   remains proper, so every node has its prefixes in the tree.
2. Each node has at most `k` children. The root has descendants at arbitrarily
   large depths. Call a node extensible when its descendants have unbounded depth.
3. An extensible node has an extensible child: otherwise its finitely many
   children each have a finite depth bound, and their maximum bounds the parent.
4. Select an extensible child repeatedly, for example the least color with
   that property. The resulting compatible sequence specifies one color for
   every vertex. It is a classical existence construction, not an effective test
   of extensibility from an arbitrary presentation of the graph.
5. For any edge, both endpoints occur in some finite prefix. That prefix is
   properly colored, so the two limiting colors differ.

Thus the countable graph has a proper `k`-coloring. For arbitrary vertex sets,
use a stated compactness principle with its foundational assumptions rather
than pretending that an enumeration exists. Finiteness of the color set is
essential to the finite-branching argument.

## Effective reductions: prove the simulation identity

Suppose a hypothetical algorithm decides whether a machine halts on empty input.
Given an arbitrary machine `M` and input `x`, construct a machine `N_(M,x)` that
ignores its own input and simulates `M` on the fixed string `x`.

- The map from encodings `(M,x)` to an encoding of `N_(M,x)` is computable:
  the output contains fixed simulator code and the two supplied finite strings.
- `N_(M,x)` halts on empty input exactly when `M` halts on `x`.
- Calling the hypothetical empty-input decider after this translation would
  decide the general halting problem. The translation therefore transfers
  undecidability from general halting to empty-input halting.

The reduction must be effective and total on its declared encodings. For a
complexity claim, also bound translation time and output length. An undecidability
argument alone does not yield a polynomial-time hardness result.

## Binding, substitution, and countermodels

Use capture-avoiding substitution. Replacing a free variable with a term that
becomes bound can change the formula. Alpha-rename a bound variable first when
necessary, and prove satisfaction under the corresponding assignment update.

For a finite countermodel, give its domain, functions, relations, and assignment.
Verify all premises, then the failed conclusion. A model of a finite fragment
is not automatically a model of an entire infinite axiom scheme. Conversely,
an actual model of a whole theory supports a consistency conclusion by soundness,
even if that model is finite.

## Failure cases and assurance

A search that halts after a fixed bound decides only that finite restriction.
Failure to find a proof is not nonderivability; independence needs the relevant
relative-consistency, model, or syntactic argument for the exact base theory.

An SMT `unknown` is inconclusive. A reported unsatisfiable formula gives the
tool's result for its encoded theory; an independently checkable proof needs
the trace/checker and a faithful translation. See
[exact symbolic and SMT work](../../math-compute/references/exact-symbolic-smt.md).

For formal declarations, use
[dependency and audit guidance](../../math-formalize/references/proof-dependencies-and-audit.md).
For resource-bounded reductions, use
[complexity reductions](../../math-algorithms/references/complexity-reductions.md).

## Source trail

Original synthesis using the supplied `math-skills-main` files:
`research-mathematical-logic/references/domain-playbook.md`,
`research-mathematical-logic/references/method-selection.md`, and
`research-set-theory/references/domain-playbook.md`.
The tree construction and simulation derivation above supply explicit arguments
beyond those source overviews. Their scope is the stated finite-color countable
construction and the declared machine simulation.
