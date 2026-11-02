# Exact integer and polynomial algorithms

Use when divisibility, modular arithmetic, or exact polynomial structure
determines the algorithm. Fix the coefficient domain and representation.
Arithmetic-operation counts conceal operand growth; track bit lengths when
the input is binary or the intermediate coefficients can expand.

## Euclid with a verifiable witness

For integers `a,b`, seek `g>=0` with `g|a`, `g|b`, and integers `u,v` satisfying
`u*a+v*b=g`. These conditions characterize the nonnegative gcd: every common
divisor divides the displayed linear combination. At `(a,b)=(0,0)`, use `g=0`.

Extended Euclid maintains each remainder as a linear combination of the
original pair. A division step replaces `(r0,r1)` by `(r1,r0-q*r1)` and applies
the same row operation to the two coefficient pairs. For nonnegative Euclidean
remainders, the second component decreases until zero. Normalize the final
sign and check divisibility as well as the Bézout identity.

A positive Bézout value alone need not be the gcd: for `(6,10)`, the identity
`6*2+10*(-1)=2` certifies two when divisibility is checked, whereas the valid
identity `6*1+10*0=6` does not make six a common divisor.

The number of Euclidean divisions is logarithmic in the smaller positive
input. This is not a logarithmic bit-time claim: division and coefficient
updates operate on large integers. A schoolbook implementation admits a
polynomial bit bound; state a sharper one only for the actual arithmetic used.

## Generalized two-modulus CRT

Given `x=r mod m` and `x=s mod n` with `m,n>0`, set `g=gcd(m,n)`.
Compatibility is exactly `g | (s-r)`. Necessity follows by subtracting the
congruences. If compatible, write `x=r+m*k` and solve

```text
(m/g)*k = (s-r)/g mod (n/g).
```

The coefficient is invertible because the reduced moduli are coprime.
Choose the resulting `k` modulo `n/g`; then `x` is unique modulo
`lcm(m,n)=m*(n/g)`. Every solution has this form, proving completeness.
When `n/g=1`, the reduced constraint is automatic; no inverse query is needed.

Worked system:

```text
x=1 mod 6; x=7 mod 10
g=2; (s-r)/g=3; inverse of 3 modulo 5 is 2
k=3*2=1 mod 5
x=7 mod 30
```

Substitution checks both congruences. The system `x=1 mod 6`, `x=2 mod 10`
fails the compatibility test since two does not divide one. Repeatedly merging
compatible pairs solves a larger system while preserving the accumulated
residue class and modulus. Their product/lcm can grow with the whole input.

## Binary modular exponentiation

For integer base `a`, exponent `e>=0`, and modulus `m>0`, normalize `b=a mod m`,
initialize `r=1 mod m`, and retain original `A,E`. Repeat:

```text
if e is odd: r=(r*b) mod m
b=(b*b) mod m
e=floor(e/2)
```

The invariant is `r*b^e = A^E mod m`, using the old `b,e` before each complete
iteration. Splitting `e=2q+d` proves preservation. At `e=0`, `r` is the desired
residue. Halving proves termination, with `O(log(E+1))` modular multiplications.
The exceptional modulus one has only residue zero and is covered by the
initialization. Negative exponents require modular invertibility and another
specification.

For `17^13 mod 19`, the states `(r,b,e)` are

```text
(1,17,13) -> (17,4,6) -> (17,16,3) -> (6,9,1) -> (16,5,0).
```

Thus the result is sixteen. Each modular multiplication involves roughly the
modulus bit length after initial reduction; it is not a constant-time operation
on a bit machine.

## Polynomial evaluation versus identity

For coefficients `c[0:d+1]` in increasing degree order, Horner's recurrence
`H([])=0`, `H(c::cs)=c+x*H(cs)` evaluates the represented polynomial. Prove
agreement with the coefficient sum by induction. In a noncommutative setting,
factor order matters; use the side and commutation hypotheses of the actual
representation.

Evaluation at finitely many points proves identity only with a degree/coverage
argument over the chosen field. A nonzero univariate polynomial of degree at
most `d` has at most `d` distinct roots over a field, so agreement at `d+1`
distinct points suffices. Finite fields may not supply enough distinct points;
function equality there can be weaker than polynomial equality.

For elimination or ideal membership, use
[exact symbolic computation](../../math-compute/references/exact-symbolic-smt.md).
Return exact witnesses, normalized domains, completeness conditions, and the
operation/bit model rather than only a numerical answer.

## Source locators

Supplied `math-skills-main` conceptual inputs:

- `research-number-theory/references/domain-playbook.md`, linear congruences,
  generalized CRT, modular invertibility, and local obstructions.
- `research-number-theory/scripts/integer_tools.py`, `bezout` and `compute`
  CRT branch; `references/acceptance-cases.md`, noninvertible division.
- `research-computational-algebra/references/domain-playbook.md`, exact
  identities, coefficient domains, and exceptional specializations.

The recurrences and worked numbers here are independent. Proofs of these
mathematical algorithms do not verify an external parser or native runtime.
