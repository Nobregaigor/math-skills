# Inverse recovery, regression, and posterior computation

Use when data or a forward map determines an unknown parameter or state.
Specify the observation map, sampling/noise mechanism, target quantity, and
whether uncertainty is frequentist, Bayesian, numerical, or structural.
An accurately solved optimization problem can still leave the unknown
unidentified by observations.

## Analyze the map before fitting

For `y=A*x+noise`, separate a nontrivial nullspace from small nonzero singular
values. Null directions are invisible even with exact data; small singular
values amplify noise. A local full-rank Jacobian does not imply global
injectivity for a nonlinear map with symmetries.

For Tikhonov regularization, choose `alpha>0` and an explicit operator `L`:

```text
minimize ||A*x-y||_2^2 + alpha*||L*x||_2^2.
```

Its Hessian is twice `A^T*A+alpha*L^T*L`. For any vector `v`, the corresponding
quadratic form is `||A*v||^2+alpha*||L*v||^2`. Thus finite-dimensional
uniqueness holds exactly when `ker(A) intersect ker(L)={0}`. The normal equation
is a mathematical characterization; an augmented QR/SVD solve can avoid
numerically squaring a condition number.

## Worked regularized construction

Take `A=[1,1]`, observed `y=2`, `L=I`, and `alpha=1`. Exact fitting admits
every `(t,2-t)`, so the data do not determine the two coordinates separately.
The regularized normal equation is

```text
[[2,1],[1,2]] * x = [2,2], giving x=[2/3,2/3].
```

The residual is `-2/3`, the squared data loss is `4/9`, the penalty is `8/9`,
and the objective is `4/3`. Positive definiteness proves this is the unique
regularized minimizer. It is not an exact fit or a uniquely recovered truth.
For general positive `alpha`, each coordinate is `2/(2+alpha)`; as `alpha`
decreases to zero the selected limit is the minimum-norm exact fit `(1,1)`.
The selection criterion, rather than the observation, chooses that point.

Choose regularization strength using a justified noise/discrepancy rule or
validation protocol. Preserve held-out data and quantify regularization bias
separately from solver convergence. A prior or bound can select a unique
answer without making the original observation map injective.

## Worked OLS oracle

For observations `x=(0,1,2)`, `y=(1,2,2)`, fit an intercept and slope by
minimizing the unweighted squared residual. The centered sums are
`Sxx=2`, `Sxy=1`, so slope is `1/2` and intercept is `7/6`.

```text
fitted:  [7/6,5/3,13/6]
residual y-fitted: [-1/6,1/3,-1/6]
RSS=1/6; sum residual=0; sum x*residual=0.
```

The two orthogonality equalities and full-rank design certify the unique
least-squares minimizer. They do not establish any sampling model or causal
effect. For classical covariance, additional assumptions on mean, variance,
and dependence are needed. Under the linear model with zero-mean, independent,
homoskedastic errors, the residual variance estimate is `RSS/(3-2)=1/6`; the conventional
coefficient covariance estimate is

```text
(1/36)*[[5,-3],[-3,3]].
```

Exact normal-error assumptions would justify the corresponding finite-sample
t reference. Heteroskedastic, clustered, serially dependent, or selected data
need appropriate uncertainty methods and their assumptions. A robust covariance
changes uncertainty accounting, not omitted-variable bias or identification.

For an executed fit, align observations and design rows, handle missingness
explicitly, retain intercept/scaling conventions, and inspect rank and
leverage. HC3 terms use `residual_i^2/(1-h_ii)^2`; unit leverage makes that
calculation undefined. A convergence flag does not cure separation in logistic
regression or establish a finite maximum-likelihood estimate.

## Conjugate posterior as an independent oracle

Suppose `p` has Beta(3,2) prior and six conditionally independent Bernoulli
trials share that `p`, with four successes. The likelihood is proportional
to `p^4*(1-p)^2`. Multiplying by the prior density gives Beta(7,4), so

```text
posterior mean=7/11
posterior variance=(7*4)/(11^2*12)=7/363.
```

This is an exact derivation conditional on the likelihood and prior. It can
check a sampler on this model without treating its samples as exact. Dependent
trials or different success probabilities do not justify this binomial
likelihood merely because total successes are known.

For sampling, record the actual generator, seed, chain and warmup structure,
draw count, and package versions. Inspect multiple chains, effective sample
sizes, Monte Carlo errors, divergences, and predictive checks. Good diagnostics
can reveal failures but do not certify general convergence or validate the
model. Posterior uncertainty, Monte Carlo error, and model discrepancy differ.

## Cost and deliverable

For an `m`-by-`p` dense full-rank design with `m>=p`, QR costs `O(m*p^2)`
arithmetic operations and materialized data uses `O(m*p)` storage. SVD and
regularization paths have additional structure-dependent costs. Exact rational
certificates incur coefficient bit growth; posterior sampling runtime depends
on geometry, dependence, and the requested Monte Carlo precision.

Return estimated/selected quantities, the observation-equivalence class or
nullspace, model assumptions, uncertainty type, and actual validation evidence.
Use [modeling](../methods/model.md) when changing the observation process and
[linear computation](numerical-linear-optimization.md) for solver details.

## Source locators

Supplied `math-skills-main` conceptual inputs:

- `solve-inverse-problems/references/domain-playbook.md`, nullspace,
  Tikhonov uniqueness and bias; `references/acceptance-cases.md`.
- `compute-with-numpy/scripts/analyze.py`, `compute`, augmented regularization
  solve and stationarity diagnostics.
- `analyze-data-with-statsmodels/references/library-playbook.md`, OLS oracle,
  sampling/causal distinction; `scripts/fit_ols.py`, `compute`, leverage checks.
- `infer-with-pymc/references/library-playbook.md`, conjugate check and smoke
  limitations; `scripts/example.py`, sampler diagnostics and recorded backend.

The numeric examples above are derived independently; no fitting or sampling
run is claimed.
