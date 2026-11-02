# Discrete structures and finite constructions

Use for combinatorial counts, extremal structures, graph invariants, discrete
geometry, codes, information bounds, cryptographic algebra, or finite games.
Apply the [shared contract](../../math-solve/references/contract.md) once.

Specify the counted or optimized object, labels, multiplicities, symmetries,
and feasible structure. Select the leaf for the needed construction:

| Obligation | Focused reference |
| --- | --- |
| Recurrences, extremal bounds, designs, matroid structure | [Combinatorial and extremal methods](../references/combinatorics-extremal.md) |
| Walks, cuts, spectra, expansion | [Graph and spectral arguments](../references/graph-spectral.md) |
| Convex/discrete configurations and geometric counting | [Discrete geometry](../references/geometry-discrete.md) |
| Entropy, codes, algebraic cryptographic conditions | [Information, coding, and cryptography](../references/information-coding-cryptography.md) |
| Mixed strategies, minimax, equilibrium certificates | [Game theory](../references/game-theory.md) |

Write the combinatorial decomposition or extremal comparison before attempting
an enumeration. A bijection must prove both inverse laws; a quotient count must
justify orbit sizes; an extremal theorem needs a universal bound and a matching
construction when sharpness is claimed.

For algorithmic discovery and correctness, use the corresponding
[algorithm method](../../math-algorithms/SKILL.md); for probabilistic existence,
use [probability methods](probability-optimization.md). A proof of existence,
an efficient algorithm, and an implementation test have different outputs.

For overview checks spanning counting and probability, the
[discrete/probability overview](../references/discrete-and-probability.md) is
an optional leaf. Return the established count, invariant, certificate, or
construction and its exact scope to the calling workflow.
