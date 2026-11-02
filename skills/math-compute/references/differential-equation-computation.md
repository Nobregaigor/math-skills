# Differential equations: discretize, solve, and compare

Use for an ODE trajectory, a DAE with algebraic constraints, or a finite-element
elliptic calculation. Fix the solution notion, coefficients, domain, initial or
boundary conditions, time interval, and quantity of interest before selecting
a solver. Algebraic residual, time/discretization error, and model error differ.

## Choose a supported formulation

| Problem | Necessary decision |
| --- | --- |
| Nonstiff initial-value ODE | State/RHS shape, regularity, local method and global target |
| Stiff initial-value ODE | Stable implicit method, step solves, conditioning |
| DAE `F(t,y,y')=0` | Consistent initial state/derivative and supported index assumptions |
| Elliptic boundary-value PDE | Weak form, boundary partition, coercivity or nullspace/gauge |

An event may terminate an ODE run successfully before the requested endpoint.
Check actual returned times. A tolerance on local error estimates is not a
theorem bounding the whole trajectory; an error theorem must match the method,
regularity, norm, and time horizon.

## Worked implicit time step with a general bound

For `y'=-lambda*y`, `lambda>0`, `y(0)=y0`, backward Euler at `h=T/N` gives

```text
y[k+1]=y[k]/(1+lambda*h), hence y[N]=y0*(1+lambda*h)^(-N).
```

Induction proves this closed form. It shows contractivity for every positive
step size. Explicit Euler instead multiplies by `1-lambda*h` and is strictly
contractive only when `0<lambda*h<2`. Stability and accuracy remain separate.

For `z>=0`, `z-z^2/2 <= log(1+z) <= z`; the lower inequality follows by
differentiating its difference, whose derivative is `z^2/(1+z)>=0`.
Applying these inequalities with `z=lambda*h` bounds the terminal error:

```text
|y[N]-y0*exp(-lambda*T)|
 <= |y0|*exp(-lambda*T)*(exp(lambda^2*T*h/2)-1).
```

This is a proved ideal-arithmetic bound for this scalar equation, not a solver
default. Floating evaluation needs its own rounding treatment. For `lambda=3`,
`y0=2`, `T=1`, `N=10`, the discrete output is exactly `2*(10/13)^10`, and the
bound is `2*exp(-3)*(exp(9/20)-1)`.

## DAE elimination with explicit initialization

For a constant system `x'=A*x+B*z+f`, `0=C*x+D*z+g`, invertible `D` permits
`z=-D^(-1)(C*x+g)` and reduced ODE
`x'=(A-B*D^(-1)*C)*x + f-B*D^(-1)*g`. Implement linear solves rather than
forming `D^(-1)`. Singular `D` falls outside this elimination procedure even
when the original DAE has meaningful solutions.

Worked system `x'=-x+2*z`, `0=3*x+z`, `x(0)=1` has `z(0)=-3` and
`x'=-7*x`, so `x=exp(-7t)`, `z=-3*exp(-7t)`. Specifying `z(0)=0` is
inconsistent, not a reason to silently replace the supplied initial condition.
Backward Euler produces `x[k]=(1+7h)^(-k)`, `z[k]=-3*x[k]`; its algebraic
constraint residual is exactly zero although time error remains nonzero.

Check original algebraic and differential residuals with the correct discrete
derivative. Solving a differentiated constraint without its initial constraint
can introduce a spurious solution family. General nonlinear/higher-index DAEs
need a solver and theory supporting their actual formulation.

## Worked finite-element construction and exact oracle

Solve `-u''=6x` on `(0,1)`, with zero endpoint values. The weak form on
`H_0^1(0,1)` is `integral u'*v' = integral 6x*v`. The exact solution
`u=x-x^3` has the correct second derivative and endpoints. Uniqueness follows
by testing the homogeneous difference with itself: its derivative norm is zero
and the endpoint conditions force the constant to be zero.

Use continuous piecewise-linear elements on four equal intervals, exact load
integration, and three interior unknowns. The stiffness system is

```text
K=[[8,-4,0],[-4,8,-4],[0,-4,8]]
f=[3/8,3/4,9/8]
U=[15/64,3/8,21/64].
```

Exact multiplication verifies `K*U=f`. These are the exact nodal values of
`x-x^3`. For this one-dimensional constant-coefficient problem, the linear
interpolant has the same weak products against every hat-function derivative:
each element derivative of the test function is constant, so integrating
`u'` depends only on nodal differences. Thus the Galerkin solution equals the
nodal interpolant. That special fact is not true for arbitrary PDEs.

The interpolation inequality gives
`||u-u_h||_infinity <= h^2*||u''||_infinity/8 = 3*h^2/4`, hence at most
`3/64` here. On each element `[a,b]`, compare the interpolation error, which
vanishes at both endpoints, with `+/-M*(x-a)*(b-x)/2`, where `M` bounds
`|u''|`. The second-derivative signs give the two bounds by convexity, and
`(x-a)*(b-x)<=h^2/4` proves the stated estimate.
Derive or verify the corresponding interpolation estimate when
using another element family or norm. Solver residual only checks `K*U=f`;
the interpolation argument connects it to the continuum problem.

## Cost, verification, and limits

A constant-matrix implicit ODE method can factor its step matrix once and
reuse solves. Changing step sizes may require new factorizations. Dense costs
differ from sparse fill; the one-dimensional tridiagonal FEM system admits
linear arithmetic work/storage. Bit costs for exact rational checks differ
from floating solver costs and can grow with the number of steps.

For an executed PDE run, validate boundary tags and quadrature, solver stopping,
and the norm computation; distributed norms need global reductions. A pure
Neumann problem requires compatibility and a gauge rather than an unexplained
pinned value. Mesh refinement supplies empirical evidence unless a matching
error theorem closes the bound.

## Source locators

Supplied `math-skills-main` conceptual inputs:

- `compute-with-scipy/references/library-playbook.md`, ODE status, stiffness,
  events, and local/global error; `scripts/numerical.py`, polynomial-IVP branch.
- `solve-differential-algebraic-equations/references/playbook.md`, initialization
  and index-one limits; `scripts/linear_dae.py`, `compute`, elimination and
  separate algebraic/time diagnostics.
- `solve-pde-with-fenicsx/references/library-playbook.md`, weak-form and
  discretization scope; `scripts/example.py`, manufactured-solution checks.

The scalar, DAE, and cubic FEM examples above are independent derivations.
No numerical runtime or general PDE accuracy certificate is asserted.
