# Functional analysis and operator arguments

Use for infinite-dimensional existence, inverse bounds, constraints, or spectra.
Specify the scalar field, norm, completeness, operator domain, and range before
choosing a theorem. A differential expression alone does not specify an operator.

## Select the argument

| Target | Productive argument | Decisive obligation |
| --- | --- | --- |
| Invert `I-T` | norm-convergent Neumann series | bounded `T` on a Banach space and `||T||<1` |
| Solve a coercive weak equation | Riesz representation plus coercivity | complete Hilbert carrier and a bounded coercive form |
| Obtain an attained minimum | weak direct method | weak compactness, closed constraints, weak lower semicontinuity |
| Identify a spectrum | resolvent or spectral theorem | actual domain, bounded inverse, and normality where required |
| Prove local nonlinear solvability | contraction or implicit function theorem | invariant neighborhood or bounded inverse of the derivative |

Weak convergence and norm convergence are different conclusions. In a reflexive
Banach space, bounded sequences have weakly convergent subsequences; see the
Eberlein–Smulian statement in
[Buhler–Salamon, section 3.4](https://math.jhu.edu/~js/Math637/eth.functionalanalysis.pdf).
The topology
still must preserve the constraints and the functional needed by the argument.
Weak-star compactness without additional hypotheses need not be sequential.

## Worked inverse with an explicit error bound

Let `E` be a Banach space and `T:E->E` bounded linear with `||T||<=q<1`.
Set `S_N=sum_(k=0)^N T^k`. Operator-norm estimates give

```text
||S_M-S_N|| <= sum_(k=N+1)^M q^k <= q^(N+1)/(1-q),  M>N.
```

The bounded operators form a Banach space, so `S_N` converges in operator norm
to a bounded operator `S`. The finite telescoping identities are

```text
(I-T) S_N = I-T^(N+1) = S_N (I-T).
```

Composition is continuous in operator norm, and `||T^(N+1)||<=q^(N+1)->0`.
Passing to the limit proves both `(I-T)S=I` and `S(I-T)=I`.
Consequently `u=Sb` is the unique solution to `u-Tu=b`, with

```text
||u|| <= ||b||/(1-q),
||u-S_N b|| <= q^(N+1) ||b||/(1-q).
```

This proves existence, uniqueness, stability, and a truncation bound for the
specified equation. A small residual also gives
`||u-v|| <= ||b-(I-T)v||/(1-q)` through the established inverse estimate.
The same residual conclusion is unavailable for an arbitrary injective operator.

## Coercive forms: expose the construction

For a real Hilbert space `H`, let `a` be bilinear with
`|a(u,v)|<=M||u||||v||` and `a(u,u)>=alpha||u||^2`, where `alpha>0`.
Let `ell` be bounded linear. The target is `a(u,v)=ell(v)` for every `v`.

Riesz representation produces `A:H->H` and `b` with
`<Au,v>=a(u,v)` and `<b,v>=ell(v)`. Then `||A||<=M` and
`<Aw,w>>=alpha||w||^2`. On a nonzero carrier, `M>=alpha>0`.
Choose `tau=alpha/M^2` and define `F(u)=u-tau(Au-b)`. For `w=u-v`,

```text
||F(u)-F(v)||^2
  = ||w||^2 - 2 tau <Aw,w> + tau^2 ||Aw||^2
  <= (1-alpha^2/M^2) ||w||^2.
```

This is a contraction, including the case of factor zero. Completeness gives
a unique fixed point, which solves the full weak equation. On the zero space,
the unique vector solves it directly. Testing the equation with `v=u` gives
`||u||<=||ell||/alpha`. Symmetry of the form is unnecessary for this argument.

For a complex Hilbert space, use the precise sesquilinear convention and real
part coercivity rather than copying the bilinear calculation unchanged.

## Constraints and gauges

Choose the complete carrier where the estimate is coercive. A closed Hilbert
subspace inherits completeness; an algebraic subspace need not be closed.
For a constraint defined as a closure, a bounded linear functional vanishing
on its generators vanishes on the closure by continuity.

If two equivalent Hilbert models are used, transport the constraint through
the continuous linear equivalence, solve there, then prove membership after
transporting back. A mean-zero gauge must be related explicitly to a quotient
by constants. This is often the missing step in a Neumann construction.

## Unbounded operators and spectral scope

For `A:D(A) subset H -> H`, write the dense domain before taking an adjoint.
Symmetry gives an inclusion in the adjoint; self-adjointness also needs domain
equality. For products and commutators, identify vectors where both compositions
exist. Formal cancellation on test functions does not establish a global flow
or conservation theorem.

An orthonormal eigenbasis needs a supporting theorem, such as the relevant
compact self-adjoint or compact-resolvent statement. Solving an eigenvalue
equation is insufficient to prove completeness of its solutions.

For a concrete instability of inversion, on `l^2` define `K e_n=2^(-n)e_n`.
It is injective and bounded. Yet `||K e_n||=2^(-n)` while `||e_n||=1`.
No finite bound `||u||<=C||Ku||` holds. Thus a residual tending to zero does not
alone force the solution error to zero for this first-kind equation.

## Verification route

Check both inverse identities, the carrier's completeness, and every norm used
by the final estimate. For a formal development, construct the bounded map once
and prove its pointwise norm estimate; use the pinned library's operator-norm
interface. Record a proposed spectral theorem's exact assumptions separately.

For stronger abstract results, inspect primary statements such as
[Mathlib's Lax–Milgram development](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/LaxMilgram.html)
in the actual project revision before using a declaration name.

## Source files read

In `math-skills-main`, each of `research-functional-analysis`,
`research-operator-theory`, `research-integral-equations`,
`research-nonlinear-analysis`, and `research-mathematical-physics`:
`references/domain-playbook.md`, `references/method-selection.md`, and
`references/acceptance-cases.md`.

In `LeanAutoformalizationSkills-main`:
`skills/lean-learnings/references/advanced_analysis_patterns.md` (closed subspaces,
coercive carriers, and operator-norm estimates). General spectral classification,
nonlinear global continuation, and arbitrary ill-posed inversion remain outside
the worked constructions here.
