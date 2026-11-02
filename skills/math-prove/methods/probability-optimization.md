# Probability, inference, and optimization methods

Use for random constructions, stochastic limits, statistical guarantees,
convex duality, optimal transport, or spectral probability. Apply the
[shared contract](../../math-solve/references/contract.md) once.

Name the probability law, dependence and integrability assumptions, or the
feasible space, objective, and topology. Select the decisive method:

| Decisive obligation | Focused reference |
| --- | --- |
| Random existence, martingales, Markov/branching/queue models | [Probability and stochastic methods](../references/probability-stochastic.md) |
| Estimation, generalization, Bayes/causal/time-series guarantees | [Statistics and learning](../references/statistics-learning.md) |
| Convexity, primal-dual bounds, transport plans | [Optimization and transport](../references/optimization-transport.md) |
| Matrix concentration, spectral moments, large-deviation scale | [Random matrices and deviations](../references/random-matrices-deviations.md) |

Separate a finite-sample theorem from an asymptotic statement, and an expected
bound from a tail or pathwise bound. For optimization, separate feasibility,
attainment, uniqueness, and convergence of a solver.

When a statistical model is part of the work, use
[modeling](../../math-compute/methods/model.md) with the observation map and
identifiability question. For a concrete numerical answer, use the computation
entry's focused references and validate its relation to the theorem.

For an exact finite optimum, use
[certificates](../../math-algorithms/references/certificates.md). For an estimate
whose sharpness or constant dependencies are the obstacle, use [bounds](bounds.md).

For optimizing a solver's latency or memory rather than its mathematical
objective, use [software optimization](../../math-code/methods/optimize.md).
Carry feasibility and approximation guarantees as behavior constraints.
