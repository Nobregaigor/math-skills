# Prove a bound or optimization result

Use for inequalities, best constants, extrema, stability, and rates. Apply
the [shared contract](../../math-solve/references/contract.md).

## State the desired bound

Identify the feasible set, objective, norm or order, and parameter regime.
Separate an attained minimum from an infimum and local optimality from global
optimality. Specify which parameters the constant may depend on.

Check scaling, dimensions, symmetries, endpoints, and equality candidates.
A proposed estimate with the wrong scaling often fails before a sophisticated
method is needed. State normalization assumptions and how to undo them.

## Try mechanisms, each with its obligations

Start with the most promising mechanism; if it fails, record where and move
to another.

- **Convexity:** establish the relevant convex domain and convex objective.
  A subgradient inequality can certify a global lower bound. For constrained
  problems, verify feasibility and multiplier signs; KKT necessity requires
  appropriate qualification, while sufficiency needs its own hypotheses.
- **Duality:** derive the dual from the actual primal sign convention. Weak
  duality provides a bound after feasibility checks. A matching feasible pair
  certifies optimality without a separate appeal to strong duality. Equality
  of unattained infimum and supremum does not produce optimizers.
- **Energy:** define an energy with the coercivity or sign properties needed.
  Differentiate or compare it along admissible evolutions, justify regularity
  or a weak formulation, then integrate the resulting inequality. Monotone
  energy alone need not give the requested rate or convergence of states.
- **Fixed point:** specify a self-map and the space. Contraction arguments
  require a nonempty complete metric space and a uniform factor `q < 1` with
  `d(Tx, Ty) <= q d(x, y)`; `d(Tx, Ty) < d(x, y)` alone does not suffice.
  Compactness-based fixed-point theorems give different hypotheses and usually
  different uniqueness and computational guarantees.
- **Compactness:** prove boundedness in the correct space, extract the needed
  convergence, preserve constraints, and use the right semicontinuity. Weak
  convergence does not preserve every nonlinear quantity.
- **Probabilistic bound:** identify randomness, dependence, moment or tail
  conditions, and the event being bounded. Optimize auxiliary parameters only
  within the range where the estimate is valid.

For domain-specific applicability, load
[analysis and geometry](../references/analysis-and-geometry.md),
[algebra and arithmetic](../references/algebra-and-arithmetic.md), or
[discrete mathematics and probability](../references/discrete-and-probability.md)
as appropriate.

Focused direct leaves are available for
[convexity/transport](../references/optimization-transport.md),
[energy and variational PDEs](../references/pde-variational.md),
[functional/operator estimates](../references/functional-operator.md),
[harmonic approximation](../references/harmonic-approximation.md), and
[random-matrix/deviation bounds](../references/random-matrices-deviations.md).
Load the one that contains the decisive estimate for the current route rather
than the whole list; a new route may need a different one.

## Establish sharpness and stability separately

A bound proves one direction. Best-possible constants need a matching example
or sequence, with every object satisfying the constraints. An extremizing
sequence need not converge to an extremizer. Equality-case classification
requires tracing the equality conditions through all steps.

A stability theorem needs a defined deficit and distance to the equality
family, including any quotient by symmetries. Identify the regime where the
stability estimate holds; a local expansion need not imply a global bound.

Numerical optimization can propose extremizers or reveal a failed estimate.
Use [computation](../../math-compute/SKILL.md) for that exploration and require
an exact or rigorously bounded bridge before claiming a theorem.

If an algorithmic approximation or convergence rate is requested, send the
proven estimate and its cost assumptions to
[algorithm analysis](../../math-algorithms/methods/analyze.md).

For a claim that this estimate makes actual software faster or smaller, use
[software optimization](../../math-code/methods/optimize.md) with the modeled
cost and assumptions. Mathematical minimization of an objective and software
resource optimization require different acceptance evidence.
