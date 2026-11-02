# Build, infer, and validate a mathematical model

Use when the work includes connecting mathematical objects to observations
or mechanisms. Apply the [shared contract](../../math-solve/references/contract.md).

When the objects are software states, API operations, or a proposed feature,
use [software exploration](../../math-code/methods/explore.md) for design choices
and [state correspondence](../../math-code/references/state-and-concurrency.md)
for transitions. Return here for observation, inference, or mathematical model
validation. A physical or statistical model and an implementation model have
different validation obligations.

## State the purpose and observation model

Identify the quantity to predict, explain, estimate, or control. Separate
latent state, parameters, inputs, observations, and noise. Write the observation
map alongside the governing relations; data do not identify latent variables
merely because the equations contain them.

Specify units, domain, scale, initial and boundary conditions, constraints,
conservation laws, and intended operating regime. Distinguish measured facts
from structural assumptions. Use the smallest model whose outputs answer
the requested question, while retaining effects necessary for that question.

Load [model obligations](../references/model-obligations.md) for inverse,
stochastic, dynamical, differential-equation, or statistical branches.

For a concrete implemented method, select
[statistical/inverse computation](../references/statistical-inverse-computation.md),
[differential-equation computation](../references/differential-equation-computation.md),
or [numerical linear/optimization work](../references/numerical-linear-optimization.md).
For a mathematical guarantee about the model, cross to the proof method for
[analysis/geometry](../../math-prove/methods/analysis-geometry.md) or
[probability/optimization](../../math-prove/methods/probability-optimization.md).

## Establish what the model permits

Check existence and uniqueness or an explicit solution selection. For an
optimization-based fit, distinguish feasibility, identifiability, existence
of an optimum, and success of the numerical procedure.

Nondimensionalize when scale obscures the controlling parameters. Keep the
map back to original units. Identify symmetries or parameter transformations
that leave observations unchanged before treating fitted values as unique.

Derive sensitivity in a stated norm and parameter regime. Local derivatives
can miss global ambiguity, discontinuous regime changes, or nonidentifiability.
If useful, construct a pair of observationally equivalent parameter sets as
an explicit identifiability counterexample.

## Calibrate and validate separately

Fit parameters using a defined loss or likelihood, data preparation, constraints,
and inference assumptions. Preserve measurement uncertainty and numerical
error. For Bayesian work, report the prior and likelihood rather than treating
the posterior as a property of the data alone.

Assess predictions using data or conditions that can challenge the fit.
Respect temporal dependence, grouping, interventions, and the intended use
when separating calibration and validation data. Report discrepancy rather
than silently enlarging uncertainty until any model appears acceptable.

Compare against an informative baseline and check residual structure,
conservation or dimensional constraints, stability, and sensitivity to plausible
assumption changes. Distinguish interpolation from extrapolation.

## Connect the output to the requested decision

Report the model, assumptions, identifiability, calibration, validation evidence,
and uncertainty in the quantity of interest. A fit alone does not establish
mechanism, causality, or reliability outside the validated regime.

Use [experiments](experiment.md) for execution and numerical checks,
[proof construction](../../math-prove/methods/construct.md) for well-posedness
or stability arguments, and [algorithm design](../../math-algorithms/methods/design.md)
when computation or control requires a new method.

For whether the implemented system realizes the validated model, use
[software verification](../../math-code/methods/verify.md). For reducing runtime
cost under that model's accuracy or behavior contract, use
[software optimization](../../math-code/methods/optimize.md).
