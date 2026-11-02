# Tool selection and error semantics

Choose from available capabilities. These names are examples, not dependencies
to install automatically. Consult the installed version's documentation before
depending on a particular function or solver status.

## Symbolic and exact work

Use an established CAS such as SymPy or SageMath for symbolic exploration;
use exact integers, rationals, algebraic numbers, or polynomial domains when
the claim requires exactness. Python's standard library supports arbitrary
integers and rational arithmetic through `fractions.Fraction`.

Declare assumptions: real or complex variables, coefficient ring, characteristic,
positivity, nonzero denominators, and branch convention. Squaring and clearing
denominators can introduce extraneous solutions; division can discard solutions.
Check proposed solutions in the original equations and inequalities.

Simplification under a generic parameter condition can fail at a special
parameter value. A Gröbner basis computation depends on the field, variable
order, ideal, and treatment of parameters. Ideal membership and real feasibility
are distinct questions. Exact arithmetic avoids rounding; it does not repair
an incorrectly modeled domain or an incomplete symbolic solver.

## Floating point and high precision

NumPy and SciPy are useful for arrays, numerical linear algebra, integration,
and optimization when installed. Arbitrary precision can reduce rounding but
does not by itself certify error. Interval or ball arithmetic, including
appropriate FLINT/Arb capabilities, can provide enclosures when every operation
and domain condition is supported rigorously.

Distinguish these quantities:

- **Residual:** how closely the candidate satisfies the defining equation.
- **Forward error:** distance from the desired solution.
- **Backward error:** size of an input perturbation for which the candidate
  is an exact solution.
- **Conditioning:** how input perturbations affect the desired output.
- **Discretization, truncation, and iteration error:** errors introduced by
  approximating an infinite object or stopping a process.
- **Rounding error:** error from finite arithmetic in the computation itself.

For `Ax=b`, a small `||Ax-b||` only gives a small forward error after a bound
on the inverse action or an appropriate condition estimate. For `A=diag(1,e)`
with small positive `e`, an error of one in the second solution coordinate
produces a residual of only `e` in that coordinate.

Changing working precision or grid size is a diagnostic. A rigorous result
needs a proved error bound or an enclosure method whose assumptions hold.
In interval methods, check outward rounding, input enclosure, singularities,
and dependency inflation. An interval crossing zero can make a sign decision
inconclusive rather than false.

## Constraints and optimization

CVXPY can express supported convex models; SCIP can address supported discrete
and continuous formulations; other solvers may fit the project. Modeling
discipline, solver tolerance, and an exact mathematical certificate are different
things. Verify feasibility and objective in the original formulation.

A numerical optimizer can return a local point without proving global
optimality. Infeasibility or unboundedness reports need interpretation under
the solver's supported model and numerical tolerances. Use exact or rigorously
validated certificates when those conclusions require proof.

Z3 and other SMT solvers operate in specified theories. Integer, rational/real,
bit-vector, and floating-point sorts encode different problems. Preserve
`sat`, `unsat`, and `unknown`; verify returned witnesses under the intended
interpretation. Unsat cores are explanations, not standalone proof traces.

## Statistical, dynamical, and geometric tools

Use tools such as PyMC or statsmodels for inference, JAX for supported automatic
differentiation, NetworkX for graph computations, and specialized PDE or topology
packages when their actual capabilities match the task.

Automatic derivatives concern the implemented computation and its differentiability
assumptions; they do not validate the physical model or justify differentiating
through an arbitrary solver or discrete branch. Topological summaries depend
on the filtration, coefficient field, metric, and scale interpretation.

For ODE/PDE solvers, document discretization, stability, tolerance, boundary
conditions, and conserved quantities. A smooth displayed trajectory is weak
evidence of a correct model or stable computation. For Monte Carlo, record
the sampling design and justify the uncertainty estimate under its dependence
and tail assumptions.

## Interpreting output

Prefer an independent mathematical identity, exact special case, or checker
over repeating the same numerical call. For certified instances, use
[certificate guidance](../../math-algorithms/references/certificates.md).
For uncertainty tied to observations, use
[model obligations](model-obligations.md).

For the executed code's rounding, conversions, or arithmetic transformations,
use [software numerical behavior](../../math-code/references/numerical-behavior.md).
For a performance claim about the tool call or surrounding application, use
[software measurement](../../math-code/references/measurement.md); solver
optimality and implementation speed are different objectives.
