# Convex bounds, optimization, and transport certificates

Use for global minima, dual bounds, algorithmic estimates, or transport plans.
Specify the feasible set, objective, attainment question, and exact sign
conventions. A stationary point and an optimizer are different conclusions.

## Select a mechanism

| Claim | Mechanism | Gate |
| --- | --- | --- |
| Existence of a minimizer | compact sublevel or direct method | nonempty domain and lower semicontinuity in the chosen topology |
| Global convex optimum | subgradient or KKT certificate | feasibility, convexity, and valid multiplier signs |
| Nonconvex optimum | separate lower bound and attaining point | local derivatives alone are insufficient |
| Descent guarantee | smoothness inequality | verified Lipschitz gradient constant and step range |
| Finite transport optimum | feasible plan and dual potentials | exact marginals and all cost inequalities |
| Continuous transport | inspected existence or duality theorem | spaces, cost regularity, moments, and plan versus map distinction |

Strict convexity gives at most one minimizer, not existence. For instance,
`exp(x)` on the real line has unattained infimum zero. In infinite dimensions,
replace any claimed bounded-sublevel compactness by the actual weak compactness
and weak lower-semicontinuity argument.

## Establish the sufficient KKT argument

Consider minimizing a differentiable convex `f(x)` with differentiable convex
constraints `g_i(x)<=0` and affine equalities `h_j(x)=0` on a convex open
ambient domain. Suppose a feasible `x_star` and multipliers satisfy

```text
lambda_i>=0,
gradient f(x_star)+sum_i lambda_i gradient g_i(x_star)
                    +sum_j nu_j gradient h_j(x_star)=0,
lambda_i*g_i(x_star)=0.
```

The Lagrangian is convex in `x`; its zero gradient at `x_star` gives a global
minimum there. For any feasible `z`, multiplier signs and equalities give

```text
f(z) >= L(z,lambda,nu) >= L(x_star,lambda,nu) = f(x_star).
```

This proves sufficiency without a constraint qualification. To infer the
existence of multipliers from an arbitrary minimizer, inspect the appropriate
qualification theorem; that is a different direction. Slater conditions and
strong duality also must match the domain and problem class.

For nonsmooth convex functions, replace gradients with valid subgradient
inequalities. For example, `f(x)=|x-2|+x^2/2` has global minimizer `x=1`:
`|x-2|>=2-x` gives

```text
f(x) >= 2-x+x^2/2 = 3/2+(x-1)^2/2.
```

At `x=1` equality holds. The quadratic gap also proves uniqueness and a
quantitative stability estimate, without differentiating at the absolute-value kink.

## Worked nontrivial finite transport certificate

Take marginals `a=(2/3,1/3)`, `b=(1/3,2/3)` and cost matrix
`C=[[1,4],[3,2]]`. A candidate plan is

```text
pi = [[1/3,1/3],[0,1/3]].
```

Its entries are nonnegative; its row and column sums are the required
marginals. Its cost is `1/3+4/3+2/3=7/3`.
Choose dual potentials `u=(1,-1)` and `v=(0,3)`. Their pair sums are

```text
[[1,4],[-1,2]] <= C entrywise.
```

For every feasible transport plan `gamma`, summing these inequalities with
weights `gamma_ij` and using its marginals proves

```text
sum_ij C_ij gamma_ij >= sum_i a_i u_i + sum_j b_j v_j = 7/3.
```

The candidate attains this bound, proving exact optimality. No appeal to a
solver's status or strong-duality theorem is needed. The certificate does not
by itself establish uniqueness; analyze all equality-compatible plans for that.

For general finite transport, preserve equal total mass, costs, and exact
marginal checks. With approximate potentials, a proved maximum constraint
violation can produce an adjusted lower bound, but tolerances alone are not
exact feasibility.

## Plans, maps, and regularization

A deterministic map cannot split one source atom. For example, a source
`delta_0` has couplings to `(delta_(-1)+delta_1)/2`, but no deterministic
pushforward map from that source can produce the target: its pushforward is
one Dirac mass. Plan existence therefore does not establish Monge-map existence.

In continuous transport, verify the cost's lower bound or integrability,
lower semicontinuity, marginal moment assumptions, and the selected topology.
Finite mass does not ensure finite transport cost. State whether an entropic
penalty is part of the requested objective; its regularized optimum differs
from the original transport problem and needs a bias bound to transfer.

## Descent estimates and stopping

If a differentiable `f` has an `L`-Lipschitz gradient on the relevant segments,
integrating its gradient along the segment gives

```text
f(x+s) <= f(x)+<gradient f(x),s>+(L/2)||s||^2.
```

For `s=-eta*gradient f(x)` with `0<eta<=1/L`, this yields a decrease of at
least `(eta/2)||gradient f(x)||^2`. A gradient-norm guarantee, iterate convergence,
or a rate needs additional assumptions such as a lower objective bound, convexity, or
strong convexity. A numerically guessed `L` is not the verified constant.

Small displacement can reflect an arbitrarily tiny step while the gradient
is large. Report scaled stationarity, feasibility, objective bounds, and the
actual reason an iteration stopped. For constraints use the correct projected
or proximal stationarity quantity rather than the unconstrained gradient.

## Verification route and limits

Check primal feasibility and every dual inequality with exact arithmetic or
rigorous enclosures. Derive signs from the stated primal, and distinguish a
bound, equality of values, attainment, and uniqueness. A zero duality gap
between unattained extrema does not construct optimizers.

The worked certificate covers finite transport and convex sufficient
conditions. It supplies no universal nonconvex global optimizer, arbitrary
transport-map regularity, or convergence theorem for an unspecified solver.

## Source files read

In `math-skills-main`, each of `research-optimization-theory`,
`research-convex-analysis`, `research-numerical-optimization`, and
`research-optimal-transport`: `references/domain-playbook.md`,
`references/method-selection.md`, and `references/acceptance-cases.md`.
