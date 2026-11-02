# PDE weak formulations, energies, and approximation

Use for elliptic solvability, evolution estimates, variational minima, or a
mathematical error bound for a discretization. State the domain, coefficients,
initial and boundary data, function spaces, and solution notion together.

## Select a mechanism

| Target | Mechanism | Essential gate |
| --- | --- | --- |
| Elliptic weak existence | coercive bilinear form | complete carrier, bounded load, coercivity |
| Pure Neumann problem | quotient or mean-zero gauge | compatibility with constants and connected-domain Poincare estimate |
| Evolution uniqueness | difference energy estimate | justified testing, boundary flux, and initial trace |
| Variational minimum | direct method or global comparison | feasibility, limit closure, lower semicontinuity or convexity |
| Galerkin error | orthogonality and best approximation | conforming space and uniform stability constants |
| Classical harmonic uniqueness | maximum principle | correct domain, boundary continuity, behavior at infinity if needed |

Weak derivatives and traces must be defined in the selected spaces. A jump can
contribute a distribution even when a classical derivative is zero away from it.
For example, the step function has a Dirac weak derivative and is not `H^1`
on an interval crossing the jump.

## Construct the elliptic weak problem

On a bounded Lipschitz domain `Omega`, set `V=H_0^1(Omega)` with gradient norm.
Poincare's inequality makes this an equivalent Hilbert norm. For a measurable
bounded real matrix field `A`, require

```text
|A(x) xi| <= M |xi|,
xi^T A(x) xi >= alpha |xi|^2,   alpha>0, almost everywhere.
```

Then `a(u,v)=integral (A grad u) dot grad v` is bounded and coercive on `V`.
A load in `V*` gives a unique weak solution `a(u,v)=ell(v)` for every `v in V`.
The construction and norm estimate follow from
[the coercive-form argument](functional-operator.md). Symmetry of `A` is needed
for an energy-minimization interpretation, but not for this real coercive
existence argument.

For a pure Neumann problem, constants are admissible tests, so the load must
annihilate them. With `-div(A grad u)=f` and outward flux `A grad u dot n=g`,
the weak load is `integral f v + integral_boundary g v`; hence compatibility
is `integral f + integral_boundary g=0` when these integrals are meaningful.
On a connected bounded Lipschitz domain, fix mean zero or pass to the quotient
by constants to recover coercivity. Uniqueness is then in that gauge, rather
than uniqueness of every representative without normalization.

## Worked solution and variational sufficiency

Solve `-u''=2` on `(0,1)`, with `u(0)=u(1)=0`.
The function `u(x)=x(1-x)` has the correct endpoints and second derivative `-2`.
For every `v in H_0^1(0,1)`, integration by parts, justified by density, gives

```text
integral u' v' = integral 2v.
```

For `J(w)=(1/2)integral |w'|^2 - integral 2w`, write `w=u+v`.
The weak identity cancels the cross term:

```text
J(u+v)-J(u) = integral u'v' - integral 2v
              + (1/2)integral |v'|^2
            = (1/2)integral |v'|^2 >= 0.
```

Thus `u` is a global minimizer. Equality forces `v'=0` almost everywhere;
zero trace then gives `v=0`, proving uniqueness. Euler–Lagrange stationarity
alone would not provide this sufficiency argument for a nonconvex functional.

## Evolution energy with the actual boundary terms

For a sufficiently regular heat solution `u_t=kappa Delta u`, `kappa>0`,
under periodic or homogeneous Dirichlet conditions,

```text
(1/2) d/dt ||u||_2^2 = -kappa ||grad u||_2^2.
```

The proof tests with `u` and integrates by parts; list the boundary term and
why it vanishes. Applying this to the difference of two solutions with equal
initial data proves uniqueness in that justified class. For weak solutions,
use the available energy inequality and time-regularity theorem, rather than
inserting an unproved equality or pointwise initial value.

This `L^2` control does not establish every higher derivative or a universal
smoothness claim for a nonlinear PDE. Identify the estimate needed for each
nonlinear passage to a limit.

## Galerkin error through the interface

Let `V_h subset V` be a conforming finite-dimensional subspace, and let `u_h`
satisfy `a(u_h,v_h)=ell(v_h)` for every `v_h in V_h`. Subtraction gives
`a(u-u_h,v_h)=0`. For `e=u-u_h` and arbitrary `w_h in V_h`,

```text
alpha ||e||^2 <= a(e,e) = a(e,u-w_h)
                  <= M ||e|| ||u-w_h||.
```

If `e=0` the conclusion is immediate; otherwise divide by `alpha||e||` and
take an infimum. This gives `||u-u_h||<=(M/alpha) inf_(w_h) ||u-w_h||`.
To turn this into a mesh rate, supply an interpolation theorem with its
regularity and mesh-shape assumptions. Nonconforming spaces or quadrature
errors add consistency terms; mixed spaces need an inf-sup argument.

For the periodic explicit one-dimensional heat update, weights
`r,1-2r,r` always sum to one and are nonnegative exactly for `0<=r<=1/2`, where
`r=kappa*Delta_t/h^2`. This gives a maximum-norm stability estimate by convexity.
It does not prove convergence without consistency and an appropriate stability
to error argument for the actual boundary stencil.

## Potential-theory checks and verification

On a bounded domain, a classical harmonic function continuous on the closure
with zero boundary values is zero by applying maximum principles to it and
its negative. On an unbounded domain, specify growth or decay at infinity;
on a punctured domain, retain singularities. A formal Green kernel needs its
normalization and boundary conditions verified before using a representation.

Check exact solutions by derivatives and weak pairings; check numerical
approximations in a declared norm against the proved stability estimate.
Corner-incompatible initial and boundary conditions can preclude the requested
classical solution while leaving a weaker problem meaningful. Keep that change
of solution notion explicit.

## Source files read

In `math-skills-main`, each of `research-partial-differential-equations`,
`research-calculus-of-variations`, `research-sobolev-spaces`,
`research-finite-element-methods`, `research-numerical-pde`, and
`research-potential-theory`: `references/domain-playbook.md`,
`references/method-selection.md`, and `references/acceptance-cases.md`.

In `LeanAutoformalizationSkills-main`:
`skills/lean-learnings/references/advanced_analysis_patterns.md` (weighted
Neumann gauges, coercivity, and transporting constrained Hilbert solutions).
