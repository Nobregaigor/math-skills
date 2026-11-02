# Applied equations, model invariants, and multiple scales

Use when a mathematical model's conservation law, approximation regime, or
singular scale is the decisive issue. Separate derivation from a chosen model,
well-posedness of its equations, numerical behavior, and empirical validity.

## Select the mechanism

| Target | Method | Gate |
| --- | --- | --- |
| Feasible states | inward vector field and conservation | parameter signs, boundary conditions, solution existence |
| Reduced model | nondimensionalization and error estimate | declared scales, time horizon, uniform remainder |
| Singular perturbation | inner/outer balance and composite | lost conditions or derivatives in the reduced equation |
| Continuum material quantity | transformation rule | reference/current configuration and objectivity |
| Fluid energy | integration by parts | incompressibility, regularity, actual boundary flux |
| Diffusion-driven stability | actual Laplacian modes | domain spectrum and linear versus nonlinear conclusion |

Dimensional consistency is necessary for a physical interpretation but does
not establish a truncation error or that the mechanism fits observations.
Identifiability of parameters depends on the measured output, not merely on
the number of equations or a small fitting residual.

## Worked composite approximation with a uniform error

For `epsilon>0`, solve
`epsilon*u'(t)+u(t)=f(t)`, `u(0)=u0`, on `[0,T]`.
Assume `f` is continuously differentiable with `|f'|<=L` there. The integrating
factor gives

```text
u(t)=exp(-t/epsilon)u0
     +(1/epsilon) integral_0^t exp(-(t-s)/epsilon)f(s) ds.
```

Integrating the second term by parts yields the exact identity

```text
u(t)=f(t)+(u0-f(0))*exp(-t/epsilon)
     -integral_0^t exp(-(t-s)/epsilon) f'(s) ds.
```

Thus the composite approximation
`u_comp=f(t)+(u0-f(0))*exp(-t/epsilon)` satisfies

```text
sup_(0<=t<=T) |u-u_comp| <= L*epsilon.
```

It also satisfies the initial condition exactly. The outer approximation
`u_outer=f(t)` has, on `t>=delta>0`, error at most
`|u0-f(0)| exp(-delta/epsilon)+L*epsilon`.
If `u0!=f(0)`, its error at time zero remains nonzero as epsilon tends to zero.
The inner time `tau=t/epsilon` resolves that initial layer. This proves both
the useful composite estimate and the failure of a uniform outer-only claim.

## Continuum kinematics and a controlled linearization

For a deformation `chi(X)=X+u(X)`, set `F=I+grad u` and require
`det F>0` for local orientation-preserving nonsingularity. This condition
alone does not establish global injectivity. The exact Green strain is

```text
E=(F^T F-I)/2 = sym(grad u)+(grad u)^T grad u/2.
```

In a submultiplicative matrix norm, the difference from infinitesimal strain
is bounded by `|| (grad u)^T || * ||grad u||/2`. In a transpose-invariant norm,
such as the spectral or Frobenius norm, this is `||grad u||^2/2`.
The chosen norm therefore belongs to the small-gradient approximation claim.
For a superposed proper rotation `Q`, `(QF)^T(QF)=F^TF`, so an energy
defined through that tensor has the corresponding frame-invariance property.
A large rigid rotation need not have small displacement gradient; do not use
the linear strain as an exact finite-rotation quantity.

## Fluid scale and energy obligations

For incompressible viscous flow with scales `U,L`, choose time `L/U` and
pressure `mu*U/L`. With `Re=rho*U*L/mu`, the nondimensional momentum equation is

```text
Re*(partial_t u+(u dot grad)u) = -grad p + Delta u + scaled forcing.
```

Dropping inertia at small Reynolds number requires control of the scaled
derivatives and a justification for the chosen time and boundary regime.
Small `Re` alone does not bound every derivative of every family of solutions.

For a smooth periodic incompressible solution, taking its velocity inner
product removes pressure and advection fluxes. The viscous term gives a
negative gradient norm; forcing contributes `integral f dot u`. Retain that
work term. An `L^2` energy inequality does not supply every higher norm or
resolve an arbitrary nonlinear regularity problem.

## Worked diffusion-driven linear instability

Consider perturbations of a homogeneous two-component equilibrium with
reaction Jacobian `J=[[2,3],[-3,-4]]` and diffusion `D=diag(1,9)`.
The homogeneous matrix has trace `-2` and determinant `1`, so both eigenvalues
are `-1` and its linear ODE is asymptotically stable.

On `(0,pi)` with homogeneous Neumann conditions, `cos(x)` is a permitted
Laplacian mode with eigenvalue `mu=1` for `-Delta`. Its amplitude evolves by

```text
J-D = [[1,3],[-3,-13]],
trace = -12, determinant = -4.
```

A negative determinant for this real two-by-two matrix gives one positive
and one negative eigenvalue. Thus an actual admitted spatial mode grows,
despite homogeneous stability. This establishes linear diffusion-driven
instability. It does not prove nonlinear pattern existence, saturation,
or nonnegativity of a particular physical concentration model.

## A population invariant with global continuation

For `beta,gamma>=0`, take
`S'=-beta*S*I`, `I'=beta*S*I-gamma*I`, `R'=gamma*I` with nonnegative initial
states. On the faces `S=0`, `I=0`, and `R=0`, the respective derivatives are
zero, zero, and nonnegative. Uniqueness of this locally Lipschitz field gives
forward invariance of the nonnegative region. Summing gives `(S+I+R)'=0`.

Every forward trajectory therefore stays in the compact simplex with that
fixed total. The continuation criterion yields global forward existence.
This is a theorem about the declared compartment model. It neither identifies
all its parameters from partial observations nor validates its mechanism.

## Verification and residual scope

Verify substitutions, units, endpoint conditions, and boundary fluxes before
testing numerically. For a reduced equation, report the actual norm, parameter
range, and time interval of the error estimate. A formal matched series without
a remainder remains a proposed approximation.

## Source files read

In `math-skills-main`, each of `research-continuum-mechanics`,
`research-mathematical-fluid-dynamics`, `research-mathematical-biology`,
`research-reaction-diffusion-systems`, and `analyze-perturbations`:
`references/domain-playbook.md`, `references/method-selection.md`, and
`references/acceptance-cases.md`.
