# Commutative algebra and algebraic geometry

Use for ideals, localization, affine schemes, and algebraic morphisms. Fix a
commutative unital ring or field and the base of every scheme. Rational points,
geometric points, prime ideals, and nilpotent structure retain different data.

## Select a proof through coordinate rings

| Target | Productive route | Required check |
| --- | --- | --- |
| Affine morphism | contravariant ring homomorphism | defining relations map to zero |
| Isomorphism | inverse ring maps | both composites on generators |
| Open chart | localization | denominators become units on that open |
| Reducedness | radical ideal or absence of nilpotents | exact ideal, not only observed roots |
| Irreducibility of an affine spectrum | prime radical | correct topology and nonempty convention |
| Smoothness | an applicable local or Jacobian criterion | base, finite presentation, and criterion hypotheses |

For a quotient by `I`, membership, radical membership, and equality of zero sets
are distinct conclusions. Use the appropriate form of the Nullstellensatz only
over its stated algebraically closed field and finite-type setting.

## Worked calculation: a reduced reducible affine scheme

Let `k` be a field and `R=k[x,y]/(xy)`. Map a polynomial class to its two
restrictions on the axes:

```text
phi([f]) = (f(x,0), f(0,y)) in k[x] x k[y].
```

The map is well-defined because `xy` restricts to zero on both axes.
If both restrictions of `f` vanish, every monomial of `f` has positive degree
in both variables, so `xy` divides `f`. Therefore `phi` is injective.
Its image consists exactly of pairs `(a(x),b(y))` with `a(0)=b(0)`:
their common constant `c` gives a preimage `a(x)+b(y)-c`.

Both polynomial rings are reduced, their product is reduced, and an injected
subring has no nonzero nilpotent. Thus `R` is reduced. However `[x][y]=0`
with neither factor zero, so `R` is not a domain. Its spectrum is the union
of the two closed axes, and neither contains the other.

On `D(x)`, `x` is invertible, so `xy=0` forces `y=0`; hence
`R_x` is isomorphic to `k[x,x^(-1)]`. Similarly `R_y` is
`k[y,y^(-1)]`. These two opens do not cover the whole spectrum:
the prime `(x,y)` lies in neither. This missing point prevents an argument
using only these charts from establishing a global assertion about `Spec R`.

## Localization and gluing

For a multiplicative set `S`, equality of module fractions `m/s=n/t` means
some `u in S` annihilates `t m-s n`. Record whether zero belongs to `S`
and the resulting trivial localization convention if it does.

When transferring a claim from localizations back to a module, provide a
covering or faithfulness argument. One localization can erase a nonzero module:
`(Z/2Z)` localized by powers of two becomes zero. Localization is exact,
but exactness alone does not make that localization faithful.

For schemes described by charts:

1. Prove the proposed opens cover the object.
2. Define ring maps on each chart, with all denominators invertible there.
3. Compare the maps on every overlap.
4. Apply the gluing property, then check the global characterization desired.

A rational formula with a denominator is a regular morphism only on the locus
where it is defined, unless an additional cancellation or extension argument
constructs a regular expression across the exceptional locus.

## Integral extensions and normalization

To claim an element is integral, exhibit a monic polynomial over the base ring.
A polynomial with a nonunit leading coefficient proves less. For an integral
finite-type algebra, a finite module generating set can make finiteness explicit.

For a normalization claim in a domain's fraction field, prove:

- the proposed larger ring lies in the same fraction field;
- its elements are integral over the original ring;
- it is integrally closed in that fraction field;
- these facts identify it with the integral closure, using transitivity or the
  defining containment argument as needed.

Birationality does not imply isomorphism. For example, `k[t^2,t^3]` and `k[t]`
share fraction field `k(t)`, since `t=t^3/t^2`, but `t` is absent from the
smaller polynomial subring. It is integral there via `T^2-t^2=0`.
This gives a concrete obstruction to identifying the rings from their fractions.

## Tensor and local structure arguments

Tensor products are right exact. Preserving all injections is the flatness
condition, so identify which module is assumed flat and over which ring.
Check Noetherian or finite-generation conditions before invoking dimension,
associated-prime, primary-decomposition, or finite-presentation results.

A matrix over a localized ring can have a different rank from a specialization.
Partition the parameter or prime locus before dividing by a minor. A local
calculation with an invertible determinant proves only the corresponding open
locus until the complement is separately analyzed.

Smoothness is relative to the base. State the exact morphism and the local
criterion being used; a list of nonsingular-looking rational points does not
control geometric points or behavior after field extension.

## Failure cases and verification

Replacing `I` by its radical preserves the affine zero set over any field (the
Nullstellensatz is needed only for the converse), while it can change the scheme. Replacing a base field by its
algebraic closure can add points and split factors. Track both operations.

Finite algebraic certificates include inverse ring maps, ideal-combination
identities, localization equations, and exact rank minors. Check these against
the original generators, field, and exceptional loci. A numerical root list
does not certify an ideal equality, radical, or scheme isomorphism.
For elimination and reconstruction use [algebra computation](algebra-computation.md);
for exactness use [categories and homological algebra](categories-homological.md).

## Source locators read

Original synthesis from `math-skills-main`:

- `research-commutative-algebra/references/domain-playbook.md`
- `research-commutative-algebra/references/method-selection.md`
- `research-commutative-algebra/references/acceptance-cases.md`
- `research-algebraic-geometry/references/domain-playbook.md`
- `research-algebraic-geometry/references/method-selection.md`
- `research-algebraic-geometry/references/acceptance-cases.md`
