# ODE construction, stability, and control

Use for an initial-value problem, invariant region, stability result, or an
admissible control construction. State the time domain, vector-field domain,
initial or terminal conditions, and continuous versus discrete dynamics.

## Select a mechanism

| Target | Method | Decisive condition |
| --- | --- | --- |
| Local unique trajectory | Picard contraction | continuous field, local Lipschitz state dependence, invariant path ball |
| Global forward continuation | a priori bound or invariant compact region | trajectory remains inside the field's domain |
| Nonlinear stability | Lyapunov comparison | positive energy and a justified differential inequality |
| Local equilibrium classification | linearization or normal form | hyperbolicity or the required nonlinear coefficients |
| Feedback stabilization | closed-loop matrix or nonlinear certificate | actual feedback sign, constraints, and implementation |
| Optimal control | comparison, convexity, or verification | admissibility and a sufficient inequality |

Continuity alone can give local existence without uniqueness. For maps use
eigenvalue moduli; for continuous flows use real parts. Neutral linear modes
require additional analysis. A finite simulated trajectory proves neither
global continuation nor stability.

## Construct a local solution by a contraction

Let the state lie in `R^d` and the vector field be defined on an open
time-state domain. Suppose `f(t,x)` is continuous on a closed rectangle there,
`|t-t0|<=h0`, `||x-x0||<=a`, bounded there by `M`, and Lipschitz in `x`
with one constant `L`. Choose `0<h<=h0` with `h*M<=a` and `h*L<1`.
Work in the complete space of continuous paths on `[t0-h,t0+h]` staying in
the closed state ball, equipped with the supremum norm.

Define

```text
Phi(x)(t) = x0 + integral_(t0)^t f(s,x(s)) ds.
```

The bound `h*M<=a` proves this is a self-map. The Lipschitz estimate gives
`||Phi(x)-Phi(y)||_infinity<=h*L||x-y||_infinity`.
Banach's theorem supplies a unique fixed point in the path space. Continuity
of the integrand makes that path differentiable and verifies the differential
equation and initial value. Local uniqueness then permits compatible local
solutions to be joined into a maximal trajectory.

The rectangle must lie inside the vector field's domain. A solution reaching
its edge may require a new rectangle or may encounter actual blow-up; the
local construction does not decide which.

## Worked nonlinear global stability

For `x'=-x-x^3`, use `V=x^2/2`. Along each local solution,

```text
V' = -x^2-x^4 <= -2V.
```

Multiplying by `exp(2t)` and integrating proves
`V(t)<=exp(-2t)V(0)` for nonnegative times in its existence interval.
Consequently `|x(t)|<=exp(-t)|x(0)|`.
This bound keeps the trajectory in a compact state interval for every bounded
forward time interval. The polynomial vector field is locally Lipschitz there,
so the continuation criterion rules out a finite forward maximal endpoint.
Thus the solution exists globally forward and the origin is globally
exponentially stable. The continuation step is part of this conclusion.

## Verify the actual feedback dynamics

For the double integrator `x1'=x2`, `x2'=u`, choose `u=-x1-2x2`.
The closed-loop matrix and a Lyapunov matrix are

```text
A = [[0,1],[-1,-2]],
P = [[3/2,1/2],[1/2,1/2]].
```

The leading minor `3/2` and determinant `1/2` make `P` positive definite.
Direct multiplication gives `A^T P+P A=-I`. Thus for `V=x^T P x`,
`V'=-||x||^2<=-V/lambda_max(P)`. This is an explicit global exponential
certificate for the unconstrained continuous system.

If the input saturates or is sampled, derive the new dynamics. Even for
`z'=-z`, forward Euler gives multiplier `1-h`, whose magnitude is less than
one only for `0<h<2`. Continuous-time stability does not transfer to arbitrary
implementation timesteps. Robustness additionally needs uncertainty bounds.

## Worked globally optimal control

Let `T>0`, `x'=u`, `x(0)=a`, `x(T)=b`, and minimize
`J(u)=integral_0^T u(t)^2 dt` over `L^2` controls. Absolute continuity makes
the endpoint constraint equivalent to `integral_0^T u=b-a`.
Cauchy–Schwarz gives

```text
(b-a)^2 <= T * J(u).
```

The constant `u=(b-a)/T` is feasible and attains the lower bound
`(b-a)^2/T`. Equality in Cauchy–Schwarz forces any optimizer to equal that
constant almost everywhere, proving uniqueness in the control space.
This is a sufficiency proof. Pontryagin stationarity without a comparison
or appropriate convexity would not prove global optimality.

## Finite stochastic control and information

For finite states and nonempty finite action sets, specify transitions whose
rows are nonnegative and sum to one, real finite costs, and `gamma>=0`.
Given terminal cost `V_T`, define

```text
V_t(s)=min_a [c_t(s,a)+gamma*sum_r P_t(r|s,a)V_(t+1)(r)].
```

Backward induction proves this is the minimum expected remaining cost: condition
on the first action and next state, use the induction hypothesis for the rest,
then choose an attaining minimizing action. This constructs a time-dependent
Markov policy for the finite horizon. Discount one is valid for a finite horizon;
it does not create an infinite-horizon contraction argument.

A controller using future noise is outside the declared admissible information
class. Under partial observations, establish a sufficient information state
before applying a fully observed recursion.

## Bifurcation gate

For `x'=mu*x-x^2`, the branches `x=0` and `x=mu` persist and cross.
Their derivatives are `mu` and `-mu`, so their local attracting roles exchange
as `mu` crosses zero. A zero eigenvalue at the crossing alone would not reveal
these branches. For Hopf or other normal forms, verify the relevant crossing,
nonresonance, and nondegeneracy conditions using a declared sign convention.

## Verification and limits

Differentiate any proposed explicit trajectory and check every endpoint.
For a stability certificate, verify matrix definiteness or the differential
inequality, invariant domain, and continuation. For control, separately verify
admissibility, cost, lower bound, and whether necessary conditions are sufficient.
This guide does not establish arbitrary nonlinear global control or chaos.

## Source files read

In `math-skills-main`, each of `research-ordinary-differential-equations`,
`research-dynamical-systems`, `research-control-theory`, `research-optimal-control`,
and `analyze-bifurcations`: `references/domain-playbook.md`,
`references/method-selection.md`, and `references/acceptance-cases.md`.
Also `research-stochastic-control/references/playbook.md`.
