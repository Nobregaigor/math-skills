# Analytic, geometric, and dynamical proof methods

Use when the hard step is convergence, compactness, regularity, topology,
geometric structure, or an evolution equation. Apply the
[shared contract](../../math-solve/references/contract.md) once.

Declare spaces, norms/topologies, domains, regularity, and solution notions.
Select the guide matching the hard obligation rather than loading adjacent fields:

| Hard obligation | Focused reference |
| --- | --- |
| Integration, limit exchange, measurable or distributional objects | [Measure and integration](../references/measure-integration.md) |
| Infinite-dimensional existence, operators, spectrum | [Functional and operator methods](../references/functional-operator.md) |
| Fourier methods, approximation, wavelets | [Harmonic and approximation methods](../references/harmonic-approximation.md) |
| Real/complex estimates, contour arguments, asymptotic expansions | [Real/complex asymptotics](../references/real-complex-asymptotics.md) |
| Coverings, homotopy, homology, topological invariants | [Topology and homotopy](../references/topology-homotopy.md) |
| Charts, curvature, forms, symplectic or Riemannian structure | [Differential geometry](../references/differential-geometry.md) |
| ODEs, dynamical stability, control | [Dynamics and control](../references/ode-dynamics-control.md) |
| Weak PDE solutions, energy, direct variational methods | [PDE and variational methods](../references/pde-variational.md) |
| Scaling, perturbations, continuum and applied mechanisms | [Applied and multiscale arguments](../references/applied-multiscale.md) |

Identify the bridge from a finite or approximate object to the target: a compact
limit, norm estimate, extension, chart-gluing theorem, or stable inverse.
Prove that each constraint and nonlinear term passes through that bridge.
Keep local and global conclusions, and existence and uniqueness, separate.

Use [bounds](bounds.md) for a general estimate architecture and
[probability/optimization](probability-optimization.md) when the decisive step
is stochastic, convex, or transport-based. Use
[computational experiments](../../math-compute/methods/experiment.md) for candidate
discovery with explicit error semantics. The
[analysis overview](../references/analysis-and-geometry.md) remains an optional
reference for cross-domain applicability checks.
