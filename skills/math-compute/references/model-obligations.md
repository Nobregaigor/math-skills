# Obligations for models and inverse problems

Read the branch needed by the model. Each branch concerns both mathematical
well-posedness and the connection to observations.

## Deterministic dynamics and differential equations

Specify state space, regularity, time domain, initial data, boundary conditions,
and the interpretation of solution: classical, weak, mild, distributional,
or discrete. A local existence theorem does not imply global existence.
An energy bound must control the norm required for continuation.

For equilibria and stability, distinguish local and global stability,
asymptotic and exponential behavior, and finite-time transient bounds.
Linearization may be inconclusive when eigenvalues have zero real part;
nonlinear terms can decide the behavior. Check parameter ranges near bifurcations.

For DAEs, verify consistency of initial data and the index/regularity assumptions
of the numerical method. For PDEs, distinguish consistency of discretization,
stability, and convergence to the intended solution. Mesh refinement alone
can preserve a systematic modeling or boundary-condition error.

## Inverse problems and identifiability

Write the forward map `F(theta)` into the observation space. Structural
identifiability concerns whether distinct parameters can have the same ideal
observations. Practical identifiability concerns the actual data, noise,
sampling, and sensitivities. A full-rank local sensitivity matrix does not
by itself prove global injectivity.

For `y(t)=a*b*exp(-k*t)`, observations may identify the product `a*b` and rate
`k` while leaving `a` and `b` individually undetermined. Bounds, priors, or
penalties can select a pair without making the original observation map
identifiable. Additional independent measurements can change that map.

Ill-posed inverses need a stated regularization and selection criterion.
Separate data fit, regularization bias, stability, and discretization error.
An optimizer's uniqueness can arise from a penalty rather than from the data.

## Probability and stochastic processes

Specify the probability law, dependence, filtration, adaptedness, and any
measurability or integrability assumptions the argument uses. An SDE requires
the chosen stochastic interpretation; Itô and Stratonovich forms differ.
Record numerical discretization and its strong or weak error target.

Independent samples, correlated trajectories, importance weights, and MCMC
chains need different uncertainty calculations. Effective sample-size
diagnostics can expose a problem without certifying convergence to the target
distribution. A chain's apparent stationarity is insufficient by itself.

For rare events or heavy tails, a small number of observed extremes can make
ordinary variance estimates unreliable. Choose the estimator and confidence
method under explicit assumptions, and preserve the distinction between an
asymptotic approximation and a finite-sample guarantee.

## Statistical and causal claims

State the estimand, population, sampling mechanism, observed variables, and
missing-data assumptions. Distinguish a confidence procedure's coverage
property from a posterior probability conditional on a chosen prior and model.
Model selection, repeated comparisons, and adaptive stopping can change
the nominal guarantee.

Regression associations do not identify intervention effects without causal
assumptions. Define the intervention or counterfactual target and justify
identification from the available data. Check overlap/positivity and relevant
confounding or selection assumptions. More flexible prediction does not by
itself repair absent identification.

## Control and decision problems

Specify admissible controls, state constraints, information available to the
controller, objective horizon, and disturbance model. Controllability,
observability, stability, and optimality are different properties.

A controller optimized on one model needs a robustness or validation argument
for model error and operating conditions. In stochastic control, policies
must respect the information available when decisions are taken. A policy
that uses future noise solves a different problem.

## Validation and uncertainty

Separate observational uncertainty, parameter uncertainty, structural discrepancy,
and numerical approximation. Propagate the uncertainty relevant to the requested
quantity. Sensitivity of a prediction can differ greatly from sensitivity of
individual parameters.

Validation is scoped to tested regimes and assumptions. Report systematic
failure, nonidentifiability, or lack of independent data as findings. Avoid
turning a mathematical theorem about the model into an empirical assertion
about the system without evidence connecting them.

For software that implements the model, establish that connection through
[software verification](../../math-code/methods/verify.md). A validated physical
model does not by itself establish parser, controller-code, or runtime behavior.
