# Exact algebraic computation and reconstruction

Use for polynomial ideals, exact linear systems, invariant rings, and algebraic
outputs proposed by a symbolic or numerical tool. Specify the coefficient domain,
parameter branches, and object represented before interpreting the output.

## Select an exact interface

| Input and target | Method | Certificate to retain |
| --- | --- | --- |
| Field-valued linear system | elimination | row operations, particular solution, kernel basis |
| Integer module or cokernel | Smith form | unimodular transformations and divisibility chain |
| Polynomial identity | normalization | exact expanded equality in the stated ring |
| Ideal membership | generator combination | coefficients multiplying original generators |
| Complete ideal reduction | Groebner basis | same ideal and all required S-pair reductions |
| Invariant ring | coefficient or reduction argument | invariance, generation, and relations separately |

Floating factorization, small residuals, and modular reconstructions propose
answers. Exact verification checks their claimed algebraic identities; completeness
or uniqueness may require additional structure beyond those identities.

## Linear algebra and integer modules

Over a field, verify a solution `x0` and a basis of `ker A`. Prove the kernel
basis spans, for example with rank information, before returning `x0+ker A`
as all solutions. Inconsistent systems need a separating row relation or an
equivalent exact contradiction.

For a finite-dimensional spectral decomposition, exhibit a full independent
eigenbasis or state the justified alternative such as Jordan or rational form.
A repeated characteristic root alone does not give enough eigenvectors.
SVD and thresholded numerical rank concern norms and tolerances rather than
the exact algebraic rank over a chosen field.

For integer matrices, a Smith certificate is `U A V=D` with integer unimodular
`U,V` and nonnegative diagonal entries dividing their successors. Verify
`det U,det V` are units and recover the desired cokernel or equation in the
correct transformed coordinates. An invertible rational transformation does
not preserve the integer lattice.

## Worked polynomial ideal and a verified basis

Work in `Q[x,y]` with lexicographic order `x>y`. Let
`f1=x^2-y`, `f2=xy-1`, and set `g1=x-y^2`, `g2=y^3-1`.
The identities

```text
g1 = y f1 - x f2,
g2 = (xy+1) f2 - y^2 f1,
f1 = (x+y^2) g1 + y g2,
f2 = y g1 + g2
```

prove the two generating pairs define the same ideal, in both directions.
The leading monomials of `g1,g2` are `x,y^3`. Their only S-pair is
`y^3 g1-x g2=x-y^5`. Reduce first by `g1` to get `y^2-y^5`, then by
`g2` to get zero. Buchberger's criterion therefore makes the pair a Groebner
basis over this field and order.

Every class reduces uniquely to `a+b y+c y^2`, so the quotient has dimension
three over `Q`. Uniqueness follows from the leading-ideal criterion: a nonzero
polynomial of degree below three in `y` has no leading monomial divisible by
`x` or `y^3` and cannot lie in this ideal.
Solving the corresponding points over another field still requires that
field's root and separability information; a quotient dimension is not a count
of distinct rational points.

## Elimination and exceptional branches

An elimination order can compute equations satisfied by a projection.
Prove which solutions lift; the resulting variety can be the closure of the
image rather than the image itself. A rational substitution also requires
denominator exclusions, handled through a separate branch or suitable saturation.

For a parameter-dependent polynomial, record every leading coefficient and
denominator assumed nonzero. For instance `a x^2+x=0` has roots `0,-1/a`
when `a != 0`, while at `a=0` its only root is zero. A generic factorization
or rank calculation cannot discard that exceptional branch.

For modular algorithms, identify good primes, coefficient bounds or uniqueness
conditions for reconstruction, and the final exact identity. Agreement modulo
several primes without a size argument may leave multiple rational candidates.

## Worked invariant-ring generation

Let the order-two group swap `x,y` in `k[x,y]`, where `k` has characteristic
zero. The polynomials `s=x+y` and `p=xy` are invariant.
To show they generate every invariant, write its monomials in swapped pairs.
For exponents `a>b`, a pair is
`x^a y^b+x^b y^a=p^b(x^(a-b)+y^(a-b))`; diagonal terms are powers of `p`.

The symmetric power sums `T_j=x^j+y^j` satisfy `T_0=2`, `T_1=s`,
and `T_j=s T_(j-1)-p T_(j-2)`. Induction puts every `T_j` in `k[s,p]`,
proving generation. Conversely all polynomials in `s,p` are invariant.
They are algebraically independent: under lex order `x>y`, the leading
monomials of `s^a p^b` are `x^(a+b)y^b`, distinct for distinct `(a,b)`.
Thus no nonzero polynomial relation can cancel its largest leading term.

An averaging operator produces invariants when the group order is invertible,
but finding invariant generators and proving generation are different steps.
Matching invariant values need not identify actual orbits; quotient and
orbit-closure theorems require their precise hypotheses.

## Verification and handoff

Check identities in the original ring, not merely in a generic specialization.
For basis computations retain the variable order and coefficient domain.
For integer calculations retain lattice-preserving transformations.
For a reconstructed answer, bind the certificate to the exact input matrix,
polynomials, or action, and verify all substantive conditions.

Use [commutative algebra and geometry](commutative-algebra-geometry.md) for
scheme and localization interpretation, and
[groups and representations](groups-representations.md) for action conventions.
No symbolic package is required by this guide; a selected installed tool can
implement the exact steps, with unavailable execution reported separately.

## Source locators read

Original synthesis from `math-skills-main`; each directory supplied
`references/domain-playbook.md`, `references/method-selection.md`,
and `references/acceptance-cases.md`:

- `research-computational-algebra/`
- `research-invariant-theory/`
- `research-linear-algebra/`
