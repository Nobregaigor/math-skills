# Random matrices, sketches, and exponential probability estimates

Use when normalization, independence, moments, or a probability scale is the
critical proof step. Fix the ensemble or sketch law, dimensions and aspect
ratio, input norm, and finite-sample versus limiting conclusion.

## Select a mechanism

| Task | Mechanism | Required information |
| --- | --- | --- |
| Check matrix normalization | exact trace moments | entry scale and moment assumptions |
| Establish a spectral limit | inspected ensemble-specific theorem | dependence, moments, convergence mode, dimension regime |
| Control extreme eigenvalues | norm or local/edge theorem | bulk convergence alone is insufficient |
| Verify a computed sketch | deterministic residual or embedding | actual sketch and requested norm |
| Bound a rare finite event | Chernoff or concentration | valid moment-generating function and parameter range |
| Prove a large-deviation principle | open/closed bounds | topology, speed, rate, and exponential tightness when required |

An expected trace identity is not automatically a probability or almost-sure
limit. An observed good random seed does not establish a bound for every seed.
When moments or an mgf are unavailable, retain the missing condition rather
than applying a familiar light-tail theorem to a heavy-tail model.

## Worked covariance trace and concentration

Let `X` be an `n by d` matrix of independent identically distributed real
entries with mean zero and variance `sigma^2`, and define `S=X^T X/n`.
Then the normalized trace is the average of squared entries:

```text
T=trace(S)/d = (1/(n*d)) sum_(i,j) X_ij^2,
E T = sigma^2.
```

If the fourth moment `mu4=E X_ij^4` is finite, independence gives

```text
Var T = (mu4-sigma^4)/(n*d).
P(|T-sigma^2|>=epsilon)
  <= (mu4-sigma^4)/(n*d*epsilon^2),   epsilon>0.
```

The last step is Chebyshev's inequality. This supplies a finite-dimensional
concentration statement for the average eigenvalue. It does not establish a
full empirical spectral distribution or a largest-eigenvalue bound.
If only second moments are assumed, keep the expectation identity and do not
reuse this variance calculation without its fourth moment.

Bulk convergence can miss outliers. The `n by n` diagonal matrices
`diag(n,0,...,0)` have empirical laws converging weakly to `delta_0`, since
the exceptional atom has mass `1/n`, while their operator norms equal `n`.
This directly separates an empirical-measure limit from edge control.

## Worked finite Bernoulli exponential bound

For iid Bernoulli variables of parameter `0<p<1`, let `S_n` be their sum.
For `p<a<1` and `lambda>0`, exponential Markov and independence give

```text
P(S_n>=n*a)
  <= exp(-lambda*n*a) (1-p+p*exp(lambda))^n.
```

Differentiate the exponent in lambda. Its minimizer satisfies
`exp(lambda)=a(1-p)/(p(1-a))`, which is greater than one because `a>p`.
Substitution gives

```text
P(S_n>=n*a) <= exp(-n*D(a||p)),
D(a||p)=a*log(a/p)+(1-a)*log((1-a)/(1-p)).
```

This is a finite-n upper bound, valid even when `n*a` is not integral.
At `a=1`, calculate the event directly: `P(S_n=n)=p^n`; the endpoint rate
`D(1||p)=log(1/p)` matches it. At `a=p` the formula gives the uninformative
upper bound one, not an exact probability.

For a full large-deviation principle, an upper bound of this form is only
part of the task. Prove lower bounds on open sets and upper bounds on closed
sets in the declared topology. A logarithmic rate omits subexponential
prefactors, so it is not generally an exact finite-sample probability.

## Sketches and deterministic verification

Given a matrix `A` and an orthonormal-column matrix `Q`, the range
approximation error is exactly `||(I-Q Q*)A||` in a declared norm.
For `A=diag(4,1)` and `Q=(1,0)^T`, the residual is `diag(0,1)` and has both
spectral and Frobenius norm one. This verifies that actual approximation.
It says nothing about how likely another sketch is to find it.

For a probabilistic guarantee, specify the distribution of `Omega` in
`Y=A*Omega`, target rank, oversampling, independence, and theorem hypotheses.
For least-squares sketching, check the required embedding on the appropriate
column space, often that of `[A,b]`. A residual for the sampled equations
alone need not control the original problem.

For stronger bounds inspect an exact statement in
[Halko, Martinsson, and Tropp](https://arxiv.org/abs/0909.4061), rather than
transferring a Gaussian result to coordinate sampling.

## Spatial maxima and scale factors

For variables with `P(X_j>=t)<=C*exp(-c*t)`, the union bound gives
`P(max_(j<=m) X_j>=t)<=m*C*exp(-c*t)` without requiring independence.
The spatial cardinality does not vanish because each individual marginal
is stationary. For iid unit exponentials, the exact maximum distribution is
`P(max X_j<=t)=(1-exp(-t))^m` for `t>=0`, exposing its changing scale.

Similarly, weights summing to one over depths do not normalize a separate
maximum over cells. Write depth sums, spatial sums, and spatial suprema
explicitly before applying moment or concentration inequalities.

## Verification route and limits

Check the scale on a trace identity and the tail scale on an exactly
computable event. Preserve independence at the level actually used: pairwise
independence does not factor arbitrary multi-factor products. Record whether
the result is an expectation, failure bound, or asymptotic rate.

This reference does not prove a general semicircle or sample-covariance law,
edge universality, or arbitrary sketch accuracy. Those remain theorem-specific
applications with their exact moment and dependence obligations.

## Source files read

In `math-skills-main`, each of `research-random-matrix-theory`,
`research-randomized-numerical-linear-algebra`, and `research-large-deviations`:
`references/domain-playbook.md`, `references/method-selection.md`, and
`references/acceptance-cases.md`.

In `LeanAutoformalizationSkills-main`:
`skills/lean-learnings/references/advanced_analysis_patterns.md` (spatial
maxima, finite-family independence, and concentration proof architecture).
