# Independent expanded-domain execution and review

Executed 2026-11-02 using the available Python 3.14.5 standard library.
No `evals/domain-*.json` assessment files were opened. No packages, global
configuration, source skills, or documentation registries were changed.
The responses below are actual mathematical answers, followed by executed
finite checks. Deductive proofs and finite checks have different scopes.

## Loaded entry, method, and reference paths

Shared: `skills/math-solve/references/contract.md`.

Proof entries and methods:
`skills/math-prove/SKILL.md`, `skills/math-prove/methods/construct.md`,
`skills/math-prove/methods/algebra-arithmetic.md`,
`skills/math-prove/methods/discrete-structures.md`, and
`skills/math-prove/methods/foundations.md`.

All following review/answer leaves were read completely under
`skills/math-prove/references/`:
`groups-representations.md`, `commutative-algebra-geometry.md`,
`categories-homological.md`, `arithmetic-algebraic.md`,
`analytic-number-theory.md`, `combinatorics-extremal.md`,
`graph-spectral.md`, `geometry-discrete.md`,
`information-coding-cryptography.md`, `game-theory.md`,
`algebra-computation.md`, `logic-models-computability.md`, and
`sets-types-transfinite.md`.

Algorithm route: `skills/math-algorithms/SKILL.md`,
`skills/math-algorithms/methods/design.md`,
`skills/math-algorithms/methods/analyze.md`, and
`skills/math-algorithms/references/complexity-reductions.md`.

Computation route: `skills/math-compute/SKILL.md`,
`skills/math-compute/methods/experiment.md`,
`skills/math-compute/references/differential-equation-computation.md`, and
`skills/math-compute/references/tools-and-errors.md`.

An initial guessed path `methods/discrete-information.md` was absent. The
entry's actual link selected `methods/discrete-structures.md` successfully.
For the normalization interpretation, the primary
[Stacks normalization definition and affine description](https://stacks.math.columbia.edu/tag/035E)
were checked. The algebraic proof below is explicit.

## Material review finding and repair verification

The initially read `graph-spectral.md:79` prescribed three invariant spaces
for a weighted complete bipartite graph without restricting its cross weights.
For cross-weight matrix `[[1,2],[3,4]]`, the Laplacian sends
`(1,-1,0,0)` to `(3,-7,2,2)`, which is not supported on the first part.
Thus that decomposition could produce a false spectrum for arbitrary weights.

Reported this concrete obstruction to the root. A later read verified the
repair: the recipe now assumes one common edge weight and explicitly warns
that arbitrary weights need not preserve the spaces.

Also reported a needed qualification in the same file's negative-edge sentence:
one negative edge among other edges need not make the Laplacian indefinite.
For a triangle with weights `w12=-1/4`, `w13=w23=1`, the Laplacian is
`[[3/4,1/4,-1],[1/4,3/4,-1],[-1,-1,2]]`. Its mutually orthogonal eigenvectors
`(1,1,1),(1,-1,0),(1,1,-2)` have eigenvalues `0,1/2,3`. This was checked
with exact rational arithmetic. The intended negative-eigenvalue example is
valid for a graph consisting of two vertices and one negative edge; stating
that graph explicitly avoids the false general inference.

No other definite material mathematical defect surfaced in the eleven
requested algebra/discrete leaves or the two foundation leaves. This is a bounded review, not a proof
that every future application or unexamined external theorem is correct.

## cusp-normalization

Let `k` be the stated characteristic-zero field. Define
`phi:k[u,v]->k[t]` by `u->t^2`, `v->t^3`. Its image is by definition
`R=k[t^2,t^3]`, and `v^2-u^3` maps to zero.

Divide any polynomial by the monic polynomial `v^2-u^3`, regarding it as a
polynomial in `v` over `k[u]`. Its remainder is uniquely `a(u)+v*b(u)`.
The image of that remainder is `a(t^2)+t^3*b(t^2)`. The first summand has
only even powers; the second only odd powers at least three. Their supports
are disjoint, so a zero image forces `a=b=0`. Therefore

```text
ker(phi)=(v^2-u^3),
A=k[u,v]/(v^2-u^3) is isomorphic to R.
```

This also proves `A` is a domain. Inside its fraction field,
`t=t^3/t^2=v/u`, so `Frac(R)=k(t)=Frac(k[t])`.
The element `t` is integral over `R` through the monic equation `T^2-u=0`.
Moreover every polynomial in `t` is of the form `a(t^2)+t*b(t^2)`.
Consequently `B=k[t]=R+R*t`, with explicit `R`-module generators `1,t`.
It is a finite integral extension.

For completeness, `B` is integrally closed in `k(t)`: write an integral
element as `p/q` with coprime polynomials. Multiplying a monic relation of
degree `r` by `q^r` shows `q` divides `p^r`. Unique factorization in `k[t]`
forces `q` to be a unit, so `p/q` lies in `B`.
If `z in k(t)` is integral over `R`, the same monic equation has coefficients
in `B`, so this normality gives `z in B`. Conversely every element of `B`
is integral over `R`, since `B=R[t]` and `t` is integral. Thus `B` is exactly
the normalization of `R` in their common fraction field.

The induced morphism `Spec B -> Spec A` is finite and birational. It is not
an isomorphism: the subring `R` contains no polynomial with a nonzero linear
`t` coefficient, so `t` is absent from `R`. In particular `R` is not normal,
while `B` is; even an abstract ring isomorphism between them is impossible.
The kernel, finiteness, fraction-field equality, and normalization were each
proved separately rather than inferred from the parametrization alone.

## cyclic-derived-groups

For positive integers `m,n`, put `N=Z/nZ`, `g=gcd(m,n)`,
`m=g*m'`, `n=g*n'`, so `gcd(m',n')=1`.
Resolve the first variable by

```text
0 -> Z --m--> Z --reduction modulo m--> Z/mZ -> 0.
```

Multiplication by nonzero `m` is injective, the augmentation is surjective
with kernel `mZ`, and both terms are free. This is a projective resolution.
Tensoring its free part with `N` gives `N --m--> N` in degrees one and zero.

Its cokernel is `Z/(nZ+mZ)=Z/gZ`. Explicitly the tensor identification is
`[a]_m tensor [b]_n -> [a*b]_g`. The inverse sends `[c]_g` to
`[c]_m tensor [1]_n`: Bezout expresses `g` as an integer combination of
`m,n`, so the image of `g` times that generator is zero. Pure tensors
generate and the two composites are identities.

The degree-one kernel consists exactly of `[n'*a]_n`: the condition
`n|m*x` is equivalent to `n'|x` because `m',n'` are coprime. Hence

```text
Z/gZ -> Tor_1^Z(Z/mZ,Z/nZ),   [a]_g -> [n'*a]_n
```

is an isomorphism onto that kernel. Its injectivity follows from
`n|n'*a iff g|a`, and the preceding divisibility argument proves surjectivity.

Applying `Hom_Z(-,N)` to the same resolution gives `N --m--> N` as a
cochain complex in degrees zero and one. Therefore `Ext^1` is its cokernel,
identified with `Z/gZ` by reducing an `N` representative modulo `g`.
Thus tensor, Tor in degree one, and Ext in degree one are all cyclic of order
`g`, with the different explicit identifications just described. Higher
`Tor_i` and `Ext^i` vanish for `i>=2`, since the resolution has length one.

For `m=84,n=126`, `g=42` and `n'=3`. Tensor and `Ext^1` are `Z/42Z`,
and the `Tor_1` identification sends `[a]_42` to `[3a]_126`.
The multiplication-by-84 image is `{0,42,84}` in `Z/126Z`; its kernel
has the 42 multiples of three. These finite identifications were checked exactly.

## squarefree-asymptotic

For real `x>=1`, let `Q(x)` count positive squarefree integers at most `x`.
On the prime factorization of `r`,

```text
sum_(d^2|r) mu(d) = product_(p^2|r) (1-1).
```

The empty product is one; the product is zero when any prime square divides
`r`. This proves the squarefree indicator identity. With `M=floor(sqrt x)`,
exchanging only finite sums gives

```text
Q(x)=sum_(d<=M) mu(d)*floor(x/d^2)
    =x*sum_(d<=M) mu(d)/d^2 + E,  |E|<=M.
```

The infinite coefficient converges absolutely. The allowed Euler product and
value of zeta at two give
`sum_(d>=1) mu(d)/d^2=product_p(1-p^(-2))=1/zeta(2)=6/pi^2`.
The omitted tail satisfies

```text
sum_(d>M) 1/d^2 <= integral_M^infinity t^(-2) dt = 1/M.
```

Since `M>=sqrt(x)/2` for every `x>=1`,

```text
|Q(x)-(6/pi^2)*x| <= M+x/M <= 3*sqrt(x).
```

This proves the requested asymptotic with an absolute constant, including the
entire small range `x>=1`. The analytic inputs used were exactly the permitted
Euler product and zeta value. Finite checks additionally tested the divisor
identity at 999 integer and half-integer inputs; they are not the asymptotic proof.

## ternary-code-and-mask

All following arithmetic is in `F_3`. The first two columns of the specified
`H` form the identity, so `rank H=2` and `dim ker H=4-2=2`.
The specified encoder satisfies `H*E(u,v)=0` by substitution. Its last two
coordinates are `(u,v)`, so it is injective. Its two-dimensional image is
therefore the whole kernel.

The four columns `(1,0),(0,1),(1,1),(1,2)` are nonzero and no two are
proportional. Thus no nonzero word in the kernel has weight one or two.
The word `E(1,0)=(2,2,1,0)` has weight three. Hence this is a `[4,2,3]`
linear code, with minimum distance exactly three.

Encrypt a message `m=(u,v)` as `C=E(m)+K`, where `K` is a uniform independent
one-use vector in `F_3^4`. The receiver knows `K`. If the received ciphertext
is `R=C+e`, with at most one nonzero coordinate in `e`, first subtract the
key: `z=R-K=E(m)+e`. Compute the syndrome `s=H*z`.
If `s=0`, return the last two coordinates of `z`. Otherwise use this table:

```text
s       erroneous coordinate j, error value a
(1,0)   1,1       (2,0)   1,2
(0,1)   2,1       (0,2)   2,2
(1,1)   3,1       (2,2)   3,2
(1,2)   4,1       (2,1)   4,2
```

Subtract `a` at coordinate `j` and return the corrected last two coordinates.
Every nonzero syndrome has exactly one entry in the table. Under the promise,
`s=H*e=a*h_j`, so this returns the actual error; a nonzero single error never
has zero syndrome. This proves guaranteed decoding, independently of how the
permitted error was selected. It does not promise correction beyond that budget.

For every fixed message `m` and ciphertext `c`, exactly one key,
`K=c-E(m)`, produces it. Hence `P(C=c|M=m)=1/81` whenever the conditional
probability is defined, and the fixed-message experiment has that same uniform
law for every `m`. Thus `C` and `M` are independent under every message prior.
A subsequent channel depending only on `C` and independent private randomness
preserves this secrecy. No authentication or implementation-security claim follows.

Reusing a key gives `C1-C2=E(m1-m2)`; its last two coordinates reveal
`m1-m2`. One known plaintext also recovers the whole reused mask.
Each separate ciphertext can still be marginally uniform while the pair leaks.
Exact execution checked all 9 messages, 81 keys, and 9 allowed error vectors,
as well as all fixed-message ciphertext histograms and codeword distances.

## integer-smith-certificate

For `A=[[2,4,4],[6,6,12]]`, take

```text
U=[[1,0],[3,-1]],
V=[[1,-2,-2],[0,1,0],[0,0,1]],
D=[[2,0,0],[0,6,0]].
```

Direct integer multiplication gives `U*A*V=D`. Also `det U=-1`, `det V=1`,
and `2|6`, so this is a unimodular Smith certificate. Therefore
`coker A` is `Z/2Z direct-sum Z/6Z`, with explicit quotient map

```text
[b1,b2] -> ([b1]_2, [3*b1-b2]_6).
```

The map is obtained from the codomain change `U` and its kernel is exactly
the image of `A`, by the diagonal form.
For integer `b`, write `x=V*y`. The equation is equivalent to
`D*y=U*b=(b1,3*b1-b2)`. Thus solvability is exactly

```text
2 divides b1, and 6 divides 3*b1-b2.
```

When these hold, put `p=b1/2`, `q=(3*b1-b2)/6`. All solutions are

```text
x=(p-2*q-2*t, q, t),  t any integer.
```

This follows both ways from the invertible coordinate changes; the free
coordinate is unrestricted. Substitution gives `A*x=(2p,6p-6q)=b`.
The integer kernel is generated by `(-2,0,1)`. All matrices, determinant units,
and diagonal entries were checked exactly, alongside bounded substitution probes.

## alg-domain-vertex-cover-fpt

Work with finite simple loopless undirected graphs and an at-most-`k` cover.
For an edge `ab`, every cover contains `a` or `b`. Branch on selecting either,
delete that vertex and its incident edges, and decrement the budget. An empty
edge set succeeds; negative budget or nonempty edges at budget zero fail.
Induction on the remaining budget proves both directions: every returned
set covers deleted and residual edges, and every feasible cover belongs to
at least one branch. The budget decreases, giving termination and at most
`2^(k+1)-1` search nodes. Straightforward graph copying gives
`O(2^k*(n+m))` word operations; this is a parameterized, not unrestricted
polynomial, bound. Reading encoded labels and budgets has its own bit cost.

For preprocessing, if `degree(v)>k`, excluding `v` requires every one of
its distinct neighbors, exceeding the budget. Select it, delete it, and use
the updated budget and graph in every later rule. Remove isolates. Stop with
NO on a negative budget or nonempty graph at zero budget.
Once the residual maximum degree is at most `k'`, a `k'`-vertex cover can
meet at most `k'^2` edges. Reject if more remain. Otherwise at most `2*k'^2`
nonisolated vertices remain. This is an equivalent quadratic-vertex kernel.
Renumber its vertices for an encoding bounded by the parameter; retain forced
vertices and the relabeling separately only when reconstructing an original
witness. A kernel is not itself an algorithm polynomial in unrestricted size.

For exactly `va,vb,vc,vd,ab,pq`, degree four forces `v` at initial budget three.
The residual has budget two and edges `ab,pq`, with no further forced vertex.
Branching may choose `a` and `p`, giving cover `{v,a,p}`. The residual kernel
has four nonisolated vertices, within `2*(2^2)=8`.
At initial budget two, forcing `v` leaves budget one and those same two edges;
`2>1^2` rejects. Independently, `vc,ab,pq` form three vertex-disjoint edges,
so every cover has at least three vertices. This is an explicit negative certificate.

The selected guide already contains this graph instance. This case is a
guided correctness execution, not evidence of performance on an unseen instance.
Exact brute force checked all 128 subsets and found minimum size three;
branching agreed at budgets zero through seven, and both kernel traces matched.

## compute-domain-fem-stencil

For `-u''=4` on `(0,1)` with zero endpoint values, the weak problem is:
find `u in H_0^1(0,1)` with `integral u'v'=integral 4v` for every `v` there.
The exact classical solution `u(x)=2x(1-x)` satisfies the equation and endpoints.
Testing a homogeneous difference against itself proves uniqueness.

Use mesh points `0,1/3,2/3,1`, with the two interior nodal hat functions.
On each interval the derivative magnitude of a nonzero hat is three.
Each hat has support length `2/3` and integral `1/3`. Exact integration gives

```text
K=[[6,-3],[-3,6]],
load=[4/3,4/3],
U=[4/9,4/9].
```

`det K=27>0` and exact multiplication verifies `K*U=load`.
These values equal `u(1/3),u(2/3)`. Thus the finite-element solution is the
nodal interpolant; equivalently, integration against each constant elementwise
hat derivative depends only on endpoint differences of the exact solution.

On any mesh interval `[a,b]`, its exact continuum interpolation error is

```text
u(x)-u_h(x)=2*(x-a)*(b-x).
```

Both sides vanish at the endpoints and have second derivative `-4`, proving
the identity throughout the interval. It is nonnegative and at most
`(b-a)^2/2=1/18`, attained at each interval midpoint. Hence the continuum
supremum error is exactly `1/18`, despite zero error at every mesh node.
This ideal-arithmetic continuum bound comes from the polynomial identity,
not from a linear-system residual or a sampled error maximum.

## Actual execution and assurance limits

Commands executed:

```text
rtk proxy python3 --version
rtk proxy python3 /tmp/math-skills-expanded-algebra-checks.py
```

The version command returned Python 3.14.5 with exit status zero. The second
command returned exit status zero, using only `collections`, `fractions`,
`itertools`, and `math`. Its output reported:

- Smith identity and determinant checks, 3,751 solution substitutions, and
  1,331 necessary-condition probes passed.
- Ternary dimension/distance and eight syndrome entries passed; all 6,561
  message/key/error triples and exact secrecy histograms passed.
- The cyclic specialization's kernel, image, and quotient sizes passed.
- The squarefree finite inversion matched at 999 inputs from 1 through 500.
- The historical arbitrary-weight graph counterexample was verified.
- A separate exact rational eigenpair check verified the negative-edge triangle
  eigenvalues `0,1/2,3`; its matrix and complete eigenbasis are recorded above.
- Vertex-cover brute force over 128 subsets and both reduction traces passed.
- FEM exact `K*U=load`, determinant, nodal values, three exact midpoint errors,
  and 363 local error-identity probes passed.

The temporary script is an execution artifact, not a runtime dependency of
the library. The complete deductions above supply the general arguments;
bounded probes alone do not establish those universal claims. No Lean or
other proof-assistant check, independent kernel replay, CAS package, or
implementation audit was performed for these seven responses.
