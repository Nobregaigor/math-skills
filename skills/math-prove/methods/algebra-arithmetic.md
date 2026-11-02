# Algebraic and arithmetic proof methods

Use for structural identities, quotients, polynomial systems, representations,
categorical constructions, or arithmetic existence and obstruction arguments.
Apply the [shared contract](../../math-solve/references/contract.md) once.

Fix the carrier, coefficient domain, maps, and equality notion. Decide whether
the target is a construction, classification, identity, or obstruction. Then
load the single leaf addressing the decisive step:

| Decisive step | Focused reference |
| --- | --- |
| Invariant subspaces, averaging, Lie/group actions | [Groups and representations](../references/groups-representations.md) |
| Ideals, localization, algebraic loci, specialization | [Commutative algebra and geometry](../references/commutative-algebra-geometry.md) |
| Universal constructions, complexes, exactness, derived information | [Categories and homological methods](../references/categories-homological.md) |
| Congruences, valuations, field extensions, algebraic arithmetic | [Algebraic arithmetic](../references/arithmetic-algebraic.md) |
| Dirichlet-type sums, analytic estimates, arithmetic asymptotics | [Analytic number theory](../references/analytic-number-theory.md) |
| Normal forms, elimination, invariants, exact algebraic computation | [Algebraic computation](../references/algebra-computation.md) |

Choose a useful theorem interface: a universal property, kernel/image equation,
representation theorem, normal-form characterization, or arithmetic certificate.
Prove the assumptions and representation transports where they are consumed.
The leaf should return that mathematical fact, not only tool output or a list
of plausible theorem names.

For a cross-domain applicability check, the existing
[algebra overview](../references/algebra-and-arithmetic.md) remains available
at the same reference level. It does not replace a focused construction.
For executable algorithms, cross to
[algorithm design](../../math-algorithms/methods/design.md) with the exact
specification and algebraic laws. For formal carriers, use
[representation guidance](../../math-formalize/references/domain-representations.md).
