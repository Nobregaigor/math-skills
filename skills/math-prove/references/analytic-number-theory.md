# Analytic arithmetic and asymptotic estimates

Use for arithmetic sums, multiplicative functions, Dirichlet series, and contour
arguments. State the limiting variable, the range of auxiliary parameters, and
which constants may depend on them. An average bound and a pointwise bound are
different targets.

## Choose the least analytic machinery needed

| Structure in the sum | First method | Obligation |
| --- | --- | --- |
| Partial sums already controlled | Abel summation | endpoints and weighted error integral |
| Divisor or convolution count | exchange finite sums or hyperbola split | exact region and diagonal correction |
| Coprimality or squarefree restriction | Mobius inversion | the finite divisor identity and truncation |
| Dirichlet series | absolute-convergence region first | multiplicativity and convergence of products |
| Meromorphic transform | contour shift | poles, truncation, edge estimates, and zero assumptions |

A finite identity can be proved before any limit is taken. Exploit that order:
establish the exact arithmetic decomposition, bound each piece, then assemble
the asymptotic with the requested uniformity.

## Abel summation with the error still visible

Let `A(t)=sum_{1<=n<=t} a_n`, and let `f` be continuously differentiable on
`[1,x]`. With the usual right-continuous summatory convention,

```text
sum_{n<=x} a_n f(n) = A(x) f(x) - integral_1^x A(t) f'(t) dt.
```

If `A(t)=M(t)+E(t)`, retain both `E(x)f(x)` and the integral involving
`E(t)f'(t)`. An unweighted error bound can grow after multiplication or
integration. Check signs and discontinuity conventions rather than dropping
the boundary term at the first integer.

For a parameterized weight, establish bounds over its full parameter range.
A constant depending on a parameter that is later allowed to grow changes the
meaning of the final estimate.

## Worked argument: divisor summatory estimate

For real `x>=1`, let `D(x)=sum_{n<=x} tau(n)`, where `tau(n)` counts positive
divisors. It also counts integer pairs `(a,b)` with `a,b>=1` and `ab<=x`.
Set `m=floor(sqrt(x))`. Every such pair has `a<=m` or `b<=m`; otherwise
`ab>=(m+1)^2>x`. Pairs with both coordinates at most `m` are all admissible.
Therefore

```text
D(x) = 2 sum_{a=1}^m floor(x/a) - m^2
     = 2x H_m - m^2 + O(m),
```

where the absolute floor error in the second equality is at most `2m`.
To prove the harmonic estimate, set `a_m=H_m-log(m)`. Its successive difference
is `a_m-a_(m+1)=log(1+1/m)-1/(m+1)`, between zero and `1/(m(m+1))` by
integrating `1/t` on `[m,m+1]`. Integral comparison bounds `a_m` below by zero.
Thus `a_m` decreases to a constant `gamma`; summing the telescoping upper bound
gives `0<=a_m-gamma<=1/m`. Hence `H_m=log(m)+gamma+O(1/m)` with an absolute
constant, and the same `gamma` for every `m`.

Because `m=sqrt(x)+O(1)`, `m^2=x+O(sqrt(x))` and
`log(m)=0.5 log(x)+O(1/sqrt(x))` for large `x`. Substitution yields

```text
D(x) = x log(x) + (2 gamma - 1)x + O(sqrt(x)).
```

All implied constants here are absolute; enlarge them to cover a fixed small
range if a bound for every `x>=1` is needed. This proves an average formula for
`tau(n)`. It does not imply `tau(n)=log(n)+O(n^(-1/2))` pointwise.

## Arithmetic inversion and tail control

For a divisor identity, prove it on prime powers and combine the prime factors
when multiplicativity permits. Mobius inversion replaces a summatory restriction
by weighted divisor sums; negative coefficients mean cancellation must be tracked.

For squarefree counting, the identity
`1_squarefree(n)=sum_{d^2|n} mu(d)` gives the exact finite expression
`sum_{d<=sqrt(x)} mu(d) floor(x/d^2)`.
The floor errors contribute at most `sqrt(x)`. Extending the main coefficient
to an infinite sum needs a tail bound such as
`sum_{d>sqrt(x)} 1/d^2 = O(x^(-1/2))` before multiplication by `x`.
Identifying the resulting constant uses an Euler product only in an absolute-
convergence region where its manipulations are justified.

## Dirichlet series and continuation

Start in a half-plane where the series converges absolutely. There one can
justify rearrangement and, with the required multiplicative coefficients,
an Euler product. Analytic continuation is a separate theorem and does not
make the original series or product converge at every continued point.

Before differentiating, multiplying, or integrating a series, establish the
locally uniform convergence or other theorem permitting the operation.
Distinguish a pole of the continued function, an actual zero, and failure of
an expression to converge.

For a contour shift, record:

1. The meromorphic integrand and the initial contour where its representation holds.
2. A truncation height and a bound for the truncation error.
3. Every singularity crossed and its residue.
4. Bounds for the shifted contour and horizontal segments.
5. Any zero-free region, zero-density estimate, or conditional hypothesis used.

If a denominator has zeros on the planned contour, change the contour or justify
an indentation and its contribution. Numerical absence of zeros in a box cannot
supply a global zero-free theorem.

## Failure checks and verification

A nonnegative sequence can have mean tending to zero while retaining sparse
spikes equal to one. To infer pointwise control from a mean, supply extra
monotonicity, regularity, or a separate argument.

For an explicit finite bound, retain exact floor sums and bound every tail with
an inequality in the correct direction. A floating value of an asymptotic
constant is not an enclosure. For computational verification, record the input
range and use [arithmetic](arithmetic-algebraic.md) for exact finite identities.
Use the analysis guide selected by the proof method when a limiting operation
requires measure, uniform convergence, or a complex-analytic theorem.

## Source locators read

Original synthesis from `math-skills-main`:

- `research-analytic-number-theory/references/domain-playbook.md`
- `research-analytic-number-theory/references/method-selection.md`
- `research-analytic-number-theory/references/acceptance-cases.md`
