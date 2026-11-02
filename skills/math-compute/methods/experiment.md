# Conduct a mathematical computation

Use for symbolic transformations, exact calculations, numerical solutions,
Monte Carlo, and exploratory experiments. Apply the
[shared contract](../../math-solve/references/contract.md).

If the question is software latency, throughput, allocation, or memory use,
use [software measurement](../../math-code/references/measurement.md) within
[optimization](../../math-code/methods/optimize.md). Return mathematical
calculations or statistical evidence to that caller. For a prototype whose
design or requirements are undecided, use
[software exploration](../../math-code/methods/explore.md).

## Define the question and oracle

State what each run should distinguish: a conjecture, coefficient convention,
rate, stability regime, invariant, or proposed witness. Choose an independent
check that would reveal a wrong result. Predictions and stopping conditions
make exploration informative without requiring an elaborate experiment system.

Identify exact input data and the requested accuracy or mathematical property.
Distinguish a decimal input intended as an exact rational from a measurement
with uncertainty. Select arithmetic and tools using
[tools and error models](../references/tools-and-errors.md).

Select a focused computational leaf when its procedure is the live task:

| Task | Reference |
| --- | --- |
| Polynomial/rational-expression identities and equations, SMT encodings | [Exact symbolic and SMT computation](../references/exact-symbolic-smt.md) |
| Linear programming, exact primal/dual certificates, linear algebra, validated residuals | [Linear algebra and optimization certificates](../references/numerical-linear-optimization.md) |
| ODE, SDE, DAE, PDE, finite-element or time-stepping computation | [Differential-equation computation](../references/differential-equation-computation.md) |
| Inference, observation models, inverse problems, regularization | [Statistical and inverse computation](../references/statistical-inverse-computation.md) |
| Graph data, filtered complexes, finite homology | [Topology and graph computation](../references/topology-graph-computation.md) |

## Compute at the required assurance

For symbolic work, state domains and assumptions before transformation.
Track denominators, branches, excluded roots, and invertibility. Substitute
solutions back into the original conditions and identify completeness separately.

For exact finite work, validate encoding and bounds, preserve multiplicities
when relevant, and justify enumeration coverage before interpreting absence.
Prefer a recurrence or certificate when materializing the entire search space
is unnecessary for the requested result.

For numerical work, separate solver tolerance from a bound on the desired
quantity. Check residuals in the original problem, conditioning, constraints,
and discretization or truncation error. Increase precision or refine resolution
to test stability, then use a rigorous argument if a certified bound is needed.

For stochastic work, initialize the actual random generator and record the
distribution and seed. Separate sampling error, model error, and solver error.
Use uncertainty estimates justified by the sampling design and dependence;
one reproducible seed is not statistical validation.

## Record enough to reproduce the evidence

For a consequential result retain inputs, script or command, working environment
and versions, parameter values, precision, tolerances, seeds, relevant logs,
and output identity. Scale this to the task; a short exact calculation may
only need its expression and arithmetic domain.

Test informative small cases and an independent relationship: a conservation
law, symmetry, exact special case, dimension, alternative formulation, or
separate implementation. Agreement of two calls using the same underlying
routine is weaker independence than it appears.

Treat timeout, overflow, NaN, infeasibility reports, and nonconvergence as
distinct observations. Determine what each status guarantees in the actual
tool version before using it as a mathematical conclusion.

Return the observation or verified instance and its limits. Continue with
[proof construction](../../math-prove/methods/construct.md) for generalization,
[counterexamples](../../math-solve/methods/counterexample.md) for a failing
claim, or [certificates](../../math-algorithms/references/certificates.md) for
checking a proposed answer. Return to the caller when that obligation is met.

For a reproducible discrepancy in an actual program, use
[software debugging](../../math-code/methods/debug.md); for applying a numerical
or exact result to code, use [software verification](../../math-code/methods/verify.md).
Keep the calculated result and its implementation coverage as separate claims.
