# Statistical guarantees, learning, and identification

Use when a probability statement about an estimator, selected predictor,
posterior, or causal quantity is the deliverable. State the estimand and actual
sampling law before selecting a calculation. An optimizer's precision cannot
repair nonidentifiability or a wrong information set.

## Select a mechanism

| Target | Mechanism | Essential gate |
| --- | --- | --- |
| Finite-sample coverage | pivot or inverted test | distribution under repeated sampling at each parameter |
| Finite-class generalization | concentration and union bound | fixed class, iid sample, bounded loss |
| Posterior probability | normalized likelihood times prior | support, conditioning model, finite positive normalizer |
| Time-series forecast | conditional law at prediction origin | available information and dependence assumptions |
| Causal effect | identification argument before estimation | intervention, consistency, exchangeability, overlap |

Distinguish finite-sample and asymptotic results. Boundary parameters,
misspecification, data-dependent selection, and heavy tails can change the
limiting distribution. State the variance estimator and regularity assumptions
instead of relying on the appearance of a familiar standard error.

## Worked finite-class excess-risk bound

Let `H` be a fixed finite class of `M>=1` predictors, chosen independently of
an iid sample of size `n>=1`. Each zero-one loss is a Bernoulli variable with
mean `R(h)`; its empirical average is `R_hat(h)`.

For a Bernoulli variable `B`, the second derivative of
`g(lambda)=log E[exp(lambda*B)]` is the variance of a tilted Bernoulli law,
which is at most `1/4`. Since `g(0)=0` and `g'(0)=E B`, integrating this
bound twice gives

```text
log E exp(lambda*(B-E B)) <= lambda^2/8.
```

Independence multiplies the moment-generating functions for a fixed predictor.
Exponential Markov with `lambda=4*epsilon` then yields

```text
P(R_hat(h)-R(h)>=epsilon) <= exp(-2*n*epsilon^2).
```

Apply the same argument to the lower tail and union bound over all `M` models.
With `0<delta<1` and `r=sqrt(log(2*M/delta)/(2*n))`, with probability at
least `1-delta`, every model simultaneously satisfies `|R_hat-R|<=r`.

If `h_hat` minimizes empirical risk over the whole class, and `h_star`
minimizes population risk there, then on that event

```text
R(h_hat) <= R_hat(h_hat)+r <= R_hat(h_star)+r <= R(h_star)+2r.
```

This is relative to the declared finite class, not all measurable predictors.
If only some candidates were evaluated, the empirical-minimizer comparison
must use that subset. If the class was adaptively built from the same data,
the fixed-class calculation requires a new argument. A radius above one is
valid but uninformative for zero-one risk.

## Posterior construction and its interpretation

For conditionally iid Bernoulli observations with `k` successes out of `n`,
a Beta prior with `a,b>0` gives posterior kernel

```text
theta^(a+k-1) (1-theta)^(b+n-k-1),  0<theta<1.
```

Both exponents exceed `-1`, so the normalizing integral is finite and positive;
the posterior is Beta with parameters `a+k,b+n-k`. Its predictive success
probability is the posterior mean `(a+k)/(a+b+n)`, obtained by integrating
the next conditional Bernoulli probability over the posterior.

With an improper prior, check that the posterior kernel for the actual data
has a finite normalizer; the prior itself is not a probability measure. Posterior propriety does
not automatically define a Bayes factor under arbitrary prior scaling.
A posterior credible probability is conditional on the observed data and
chosen model; a confidence-coverage claim instead quantifies over datasets
at a fixed parameter. Neither interpretation substitutes for the other.

## Dependent data and information

For a stationary finite-variance sequence with variance `sigma^2` and
autocorrelation `rho_k`, expansion of the variance gives exactly

```text
Var(mean of n terms)
  = (sigma^2/n^2) [n+2*sum_(k=1)^(n-1) (n-k)*rho_k].
```

Thus common marginals do not give the iid standard error. For example,
identical repeated measurements have every `rho_k=1` and the mean variance
remains `sigma^2`.

For a causal AR(1) with independent mean-zero innovations, `|phi|<1`, and
innovation variance `sigma_e^2`, the convergent `L^2` representation
`X_t=sum_(j>=0) phi^j epsilon_(t-j)` gives variance
`sigma_e^2/(1-phi^2)`. Forecasts condition on past available information;
future preprocessing or randomly shuffled temporal assessment changes that
information set. Stationarity alone does not establish ergodic averaging.

## Causal identification before fitting

For potential outcomes `Y(t)` and pre-treatment covariates `Z`, assume
consistency, conditional exchangeability `Y(t) independent T given Z`, and
positivity of treatment `t` on relevant strata. When expectations exist,

```text
E[Y(t)] = E_Z E[Y(t)|Z]
        = E_Z E[Y(t)|T=t,Z]
        = E_Z E[Y|T=t,Z].
```

The first step is total expectation, the second uses exchangeability with
positivity (so `T=t` has positive conditional probability), and the last
uses consistency. If treatment is deterministic
in a stratum, the missing conditional mean is not supplied by regression fit.
Adding mediators, colliders, or post-treatment variables indiscriminately can
change the estimand or invalidate exchangeability.

## Verification route and limits

Check probability statements against their quantifiers: fixed parameter,
random dataset, predeclared class, or posterior law. Use exact finite models
to test normalization and coverage where feasible. For computed inference,
separate approximation error from model uncertainty and Monte Carlo error.

The finite-class proof here does not give a bound for an infinite adaptive
class, nor a dependence-aware central limit theorem. The identification
formula is conditional on substantive assumptions and is not an empirical
test that those assumptions hold.

## Source files read

In `math-skills-main`, each of `research-mathematical-statistics`,
`research-bayesian-statistics`, `research-causal-inference`, and
`research-time-series-analysis`: `references/domain-playbook.md`,
`references/method-selection.md`, and `references/acceptance-cases.md`.
Also `research-statistical-learning-theory/references/playbook.md`.
