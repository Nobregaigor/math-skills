# Exact and algebraic arithmetic

Use for congruences, Diophantine constraints, number fields, prime ideals, and
field extensions. Distinguish an obstruction, one constructed solution, all
solutions, and a uniqueness or factorization claim.

## Congruences: preserve every residue class

For `a x = b (mod m)` with positive `m`, let `d=gcd(a,m)`.
Existence requires `d` to divide `b`: every integer combination of `a,m`
is divisible by `d`. If it does, divide the equation and modulus by `d`.
The new coefficient `a/d` is invertible modulo `m/d`, so one class modulo
`m/d` determines exactly `d` classes modulo `m`.

For two congruences `x=r (mod m)` and `x=s (mod n)`, compatibility is
`gcd(m,n)` dividing `s-r`. Solve the induced linear congruence in the
parameter `x=r+m t`; the final uniqueness modulus is `lcm(m,n)`.
An inverse modulo the original modulus need not exist.

### Worked reconstruction

Solve `x=3 (mod 8)` and `x=7 (mod 12)`.
Writing `x=3+8t` gives `8t=4 (mod 12)`. Divide by four to obtain
`2t=1 (mod 3)`, hence `t=2 (mod 3)` and `x=19 (mod 24)`.
Substitution verifies both original congruences. Conversely, every solution
has this parameter form, proving coverage rather than just finding a witness.

For several moduli, combine congruences with compatibility checks or use a
theorem with its actual pairwise assumptions. Trial arithmetic on one pair
cannot establish compatibility of the whole system.

## Diophantine proof choices

- For nonexistence, seek a congruence, valuation, sign, or size obstruction.
- For existence, construct an integer solution or apply a theorem whose exact
  local-global conditions are established. Passing selected local tests is weaker.
- For descent, construct a smaller counterexample under a well-founded measure,
  preserving positivity, integrality, and every defining condition.
- For complete enumeration, prove a bound on every solution before searching it.
  Checking a large box cannot replace that bound.
- For prime certificates, separate a deterministic proof from probable-prime
  evidence. Factorization identities alone do not certify prime factors.

## Number fields and the correct order

Specify the field, its defining polynomial, and the order in which arithmetic
is performed. For squarefree integer `d`, the quadratic ring of integers is
`Z[(1+sqrt(d))/2]` when `d=1 (mod 4)` and `Z[sqrt(d)]` otherwise.
A suborder has its own index and discriminant.

When factoring a defining polynomial modulo `p` to infer prime-ideal splitting,
check the index condition for the chosen generator and order. Handle discriminant
primes as possible ramification cases rather than treating every reduction as
separable. Give ideal generators and residue-field maps when feasible.

### Worked splitting with a maximal-order basis

Let `K=Q(sqrt(13))` and `alpha=(1+sqrt(13))/2`.
Since 13 is squarefree and is one modulo four, `O_K=Z[alpha]`.
The minimal polynomial is `T^2-T-3`, with discriminant 13.
Modulo three it is `T(T-1)`, with distinct roots zero and one.
The generator has index one, so the reduction gives prime ideals
`P=(3,alpha)` and `Q=(3,alpha-1)`.

Evaluation at zero or one identifies each quotient with `F_3`, proving both
ideals prime of norm three. Directly, `alpha(alpha-1)=3` shows every product
generator of `PQ` lies in `(3)`. Conversely `3alpha` and `3(alpha-1)` lie in
`PQ`, and their difference is 3, so `(3)` lies in `PQ`. Hence `PQ=(3)`.
This independently checks the factorization without relying only on root counts.

Unique factorization of nonzero ideals in a ring of integers does not imply
unique element factorization. For element claims inspect the class group or
prove the relevant ideals principal, and retain units in uniqueness statements.

## Field extensions and Galois structure

1. Prove the proposed minimal polynomial irreducible over the stated base.
2. Check separability; derivative zero in positive characteristic is a warning.
3. Determine whether every conjugate needed for normality lies in the extension.
4. Construct base-fixing automorphisms and verify their action on defining relations.
5. Apply the finite subgroup-field correspondence only after establishing a finite
   normal separable extension. Infinite extensions require closed subgroups in
   the Krull topology and the corresponding form of the theorem.

For `Q(sqrt(13))/Q`, `T^2-13` is irreducible since 13 is not a rational square;
both distinct roots belong to the extension. The two automorphisms send
`sqrt(13)` to itself or its negative. Equivalently, they send `alpha` to
`alpha` or `1-alpha`. The nontrivial automorphism interchanges `P` and `Q`.

The degree of an extension does not by itself count automorphisms. A real
root field can omit nonreal conjugates, preventing embeddings from landing
back in that field. Normality is a substantive hypothesis.

## Verification and certificate route

Use exact Bezout coefficients, substitution, irreducibility witnesses, integral
bases, and ideal-generator identities. A norm calculation can check an inclusion
or index, but equality still needs the appropriate argument.
For a reconstructed algebraic number, verify its defining polynomial and the
embedding or isolating data required to identify the intended root.

Use [algebra computation](algebra-computation.md) for exact polynomial identities
and [analytic arithmetic](analytic-number-theory.md) for asymptotic estimates.
Neither a floating embedding nor a finite sample certifies a global class-group,
Galois-group, or integer-solvability claim.

## Source locators read

Original synthesis from `math-skills-main`; each directory supplied
`references/domain-playbook.md`, `references/method-selection.md`,
and `references/acceptance-cases.md`:

- `research-number-theory/`
- `research-algebraic-number-theory/`
- `research-galois-theory/`
