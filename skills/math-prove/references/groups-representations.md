# Groups, representations, and noncommutative structure

Use for quotient groups, invariant decompositions, Lie representations, and coarse
group geometry. The coefficient field, action convention, and equivalence relation
determine the available proof. Do not replace an isomorphism problem by a claim
about dimensions, characters, or coarse geometry without a completeness theorem.

## Choose the decisive construction

| Target | Construction | Conditions to establish |
| --- | --- | --- |
| Quotient group | coset multiplication | subgroup is normal |
| Representation of a presented group | matrices for generators | invertibility and every relation |
| Invariant complement | averaged projection | finite group and invertible group order in the field |
| Scalar intertwiner | eigenspace argument | finite-dimensional irreducible representation over an algebraically closed field |
| Lie-algebra representation | bracket-preserving linear map | actual bracket and field conventions |
| Compare word metrics | replace generators by words | finite generating sets and uniform word-length bounds |

## Quotients and noncommutative calculations

For a proposed homomorphism, prove preservation on arbitrary inputs before
calculating its kernel and image. For a quotient, verify the relation is preserved
by each operation and that an induced map commutes with the quotient projection.
An inverse on generators is useful only after it respects all relations.

Keep factor order in expansions. In a noncommutative ring,
`(a+b)^2 = a^2 + ab + ba + b^2`; the middle terms combine only with an additional
commutation argument. A two-sided ideal yields an algebra quotient. A left ideal
instead yields a left-module quotient, whose underlying cosets need not multiply.

For example, in `M_2(k)` the matrices with zero second column form a left ideal:
left multiplication preserves the zero column. Right multiplication by `E_12`
sends `E_11` in this ideal to `E_12` outside it. Therefore this ideal cannot
define quotient-ring multiplication by arbitrary representatives.

For finite classification, identify what the supplied invariant determines.
Equal order does not determine a group; equal character values need their
representation-theoretic setting; equivalent module dimensions do not determine
the action. Prove coverage and uniqueness up to the requested relation separately.

## Worked proof: construct an invariant complement

Let a finite group `G` act linearly on a finite-dimensional vector space `V`
over a field `k`, with `|G|` invertible in `k`. Let `W` be invariant.
Choose an ordinary linear projection `p:V -> W` with `p(w)=w` for `w in W`.
Such a projection follows by extending a basis of `W` to a basis of `V`.

Define

```text
P(v) = (1/|G|) sum_{g in G} g^(-1) p(g v).
```

Each summand lies in `W`, because `W` is invariant under the inverse action.
For `w in W`, `p(gw)=gw`, so every summand equals `w` and `P(w)=w`.
For `h in G`, substitute `u=gh` in the finite sum. Then `g^(-1)=h u^(-1)`,
which gives `P(hv)=h P(v)`. Thus `P` is an equivariant projection onto `W`.

Now `ker P` is invariant: if `P(v)=0`, then `P(hv)=h0=0`.
Every `v` decomposes as `P(v)+(v-P(v))`, with the second term in `ker P`.
The intersection `W intersect ker P` is zero since `P` restricts to identity on
`W`. Consequently `V = W direct-sum ker P`, with an explicit splitting.

This proof identifies exactly where division by the group order is used.
If `char(k)=p` divides `|G|`, the averaging expression is unavailable. For the
cyclic group of order `p`, the matrix `I+N` with `N^2=0`, `N != 0` has order
`p` in characteristic `p` and can produce a nonsplit two-dimensional module.
Check the actual invariant-line and complement equations rather than averaging.

## Concrete representation and character work

1. Specify the group presentation, field, dimension, and matrices of generators.
2. Verify defining relations and invertibility exactly.
3. Produce invariant-subspace bases and show their images remain in those spans.
4. Prove directness and full span by an invertible change-of-basis matrix.
5. If using characters, establish these are actual characters and identify the
   irreducible list and scalar setting underlying the multiplicity calculation.

Schur's endomorphism conclusion over a general field is a division algebra.
The scalar conclusion needs further hypotheses. A real irreducible plane rotation
can commute with a nonscalar complex structure, so real scalars are insufficient.

## Lie and coarse geometry obligations

For a matrix Lie algebra, prove closure under commutators. To identify a tangent
algebra, differentiation gives necessary equations; construct curves or exponentials
realizing every proposed tangent vector to prove the converse.

The exponential map of a finite-dimensional real Lie group is locally invertible
at zero. A global logarithm, surjectivity, or injectivity requires separate work.
The additive line and the circle have isomorphic one-dimensional Lie algebras
but different global topology. For integration of Lie-algebra maps, check the
connected simply connected source hypotheses of the theorem being applied;
descent to a quotient also requires the lifted homomorphism to be trivial on
the discrete kernel.

For finite symmetric generating sets `S,T`, express each `S` generator as a
`T` word and take the maximum length `A`; then `length_T(g)<=A length_S(g)`.
Repeat in the other direction. The maxima exist because the sets are finite.
This establishes metric comparison, not an algebraic isomorphism from an
arbitrary quasi-isometry. Count elements of balls rather than words representing
them; relations can identify many words.

## Verification route

Retain generator matrices, relations, proposed bases, projection matrices, and
intertwining equations. Their finite algebraic equalities can be checked exactly
over the declared field. A floating eigenspace or finite Cayley-graph drawing
suggests a construction but does not certify invariant decomposition or growth.
For algorithmic manipulation, use [algebra computation](algebra-computation.md).

## Source locators read

Original synthesis from these `math-skills-main` source directories; in each,
the files read were `references/domain-playbook.md`,
`references/method-selection.md`, and `references/acceptance-cases.md`:

- `research-abstract-algebra/`
- `research-representation-theory/`
- `research-noncommutative-algebra/`
- `research-lie-theory/`
- `research-geometric-group-theory/`
