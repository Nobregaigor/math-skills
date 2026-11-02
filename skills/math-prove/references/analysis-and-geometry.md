# Analysis, topology, and geometry

Read this for limits, infinite-dimensional arguments, differential equations,
variational problems, and geometric constructions. Choose the topology and solution
notion before selecting a compactness, differentiation, or existence theorem.

## Choose a proof architecture

| Target | Candidate architecture | Decisive obligation |
| --- | --- | --- |
| Limit exchange | dominated, monotone, or uniform convergence | theorem-specific domination, order, or uniformity |
| Attained minimum | direct method or compactness | feasible limit and lower semicontinuity |
| Constructive existence | contraction or convergent iteration | invariant complete domain and quantitative progress |
| PDE existence | approximation plus a priori estimates | compactness and passage through nonlinear terms |
| Uniqueness or stability | difference estimate | justified coercivity, boundary terms, and norm |
| Local geometry | charts and compatible coordinate formulas | regularity and coordinate independence |
| Global geometry | continuation, compactness, or topology | hypotheses extending local constructions globally |

## Limits, integration, and asymptotics

Declare the space, measure, convergence mode, parameter range, and whether a result
is pointwise, uniform, almost everywhere, in norm, or in distribution.

- For dominated convergence, produce one integrable dominator controlling the
  relevant family almost everywhere. A different integrable bound at each index
  does not give the uniform domination required by that theorem.
- For monotone convergence, check measurability and the order/nonnegativity
  hypotheses of the chosen version. For Fubini or Tonelli, check the measure-space
  hypotheses and either absolute integrability or the nonnegative setting.
- For differentiation under an integral, establish the applicable regularity and
  domination on a neighborhood, not only at the parameter value being evaluated.
- For uniform convergence, track the norm and domain. Convergence on every compact
  subset does not automatically imply uniform convergence on an unbounded domain.
- For asymptotics, state the limiting regime, remainder norm, and parameter set of
  uniformity. Termwise manipulations of a formal series need a separate justification.
- When dominant balance changes near a turning point or endpoint, separate regions
  and justify matching or overlap. A regular expansion can miss a boundary layer.
- For complex analysis, locate poles, branch cuts, and contour orientation. Bound
  omitted contour pieces before identifying an integral with its residue sum.

## Compactness, topology, and the direct method

A compactness argument needs an object to extract, the topology in which it
converges, and a theorem preserving the property needed at the limit.

For a minimization proof, a productive sequence is:

1. Establish nonemptiness and a finite lower bound, or otherwise identify the
   appropriate extended-value formulation.
2. Choose an infimizing sequence and obtain a bound in a named space.
3. Extract a convergent subsequence, subnet, or other limit by an applicable
   compactness theorem. Sequential language requires sequential hypotheses.
4. Prove the limit is feasible, including constraints and boundary conditions.
5. Apply lower semicontinuity to obtain minimality.
6. Prove uniqueness separately, for example from strict convexity on a convex set.

In a reflexive Banach space, bounded sequences have weakly convergent subsequences.
This does not produce norm convergence. For a weak direct method, verify weak
closedness of the feasible set and weak lower semicontinuity of the functional.

Boundedness gives compactness automatically only in settings where the relevant
theorem says so. On an infinite-dimensional Hilbert space an orthonormal sequence
has pairwise distance `sqrt(2)` and no norm-convergent subsequence.

When using a topological invariant to distinguish spaces, prove invariance under
the claimed map class. Equal invariants usually leave a classification obligation;
they do not generally establish homeomorphism or homotopy equivalence.

## Functional analysis and operators

- State whether a linear operator is bounded and everywhere defined or unbounded
  with a specified domain. Its inverse, adjoint, and composition carry domain rules.
- An application of the bounded inverse or open mapping theorem requires the
  relevant Banach-space and bijectivity or surjectivity assumptions.
- For weak-star compactness of dual balls, distinguish compactness from sequential
  compactness; metrizability or a separate sequential theorem may be needed.
- State the dual pairing and whether the topology is weak or weak-star before
  extracting a limit or passing a functional to it.
- For spectral claims, distinguish eigenvalues, continuous spectrum, residual
  spectrum, and resolvent. Finite-matrix intuition does not cover every operator.
- For Sobolev spaces, specify dimension, exponents, domain regularity, boundary
  convention, and equality almost everywhere. Pointwise values or traces require
  an available representative or trace theorem.

## Differential equations and energy arguments

Specify the equation, coefficients, initial and boundary data, admissible space,
and solution notion: classical, weak, mild, distributional, or another explicit one.

- For ODE local existence or uniqueness, check the chosen continuity and Lipschitz
  hypotheses. A local theorem leaves maximal interval and continuation questions.
- For global continuation, control the quantity that could prevent extension and
  verify the solution remains in the domain of the continuation theorem.
- For weak PDE formulations, derive the test-function identity and account for
  boundary conditions. Integration by parts requires the stated regularity or an
  approximation/density argument validating the identity.
- For Galerkin or regularization methods, derive estimates uniform in the
  approximation parameter. Identify the compactness needed for nonlinear terms;
  weak convergence alone usually does not commute with nonlinear operations.
- For uniqueness, subtract two arbitrary solutions in the same class, derive an
  estimate in a named norm, then apply the appropriate comparison or Gronwall step.
- For an energy identity, track every boundary flux and source term. For an energy
  inequality, state where equality was relaxed and the sign enabling that step.
- For conservation laws, weak solutions may require an entropy or admissibility
  condition for uniqueness. State it rather than relying on numerical appearance.
- For linearized stability, specify the nonlinear hypotheses transferring the
  conclusion. Neutral eigenvalues or a changing spectrum require separate analysis.

## Fixed points, roots, and local inversion

For contraction arguments, choose a complete nonempty metric space, prove the map
preserves it, and verify a contraction constant strictly below one. When claiming
a stopping rule, derive an error bound for the iterate actually returned.

Compact fixed-point methods give existence under their own convexity, continuity,
and compactness hypotheses; they need not justify convergence of plain iteration.
Keep an existence theorem separate from the dynamics of a proposed solver.

A sign change plus continuity gives an existence route for a real root. Uniqueness
needs an additional argument. A small residual needs an inverse, derivative, or
other stability estimate before it becomes a distance-to-solution bound.

For inverse or implicit function arguments, record differentiability, domain
openness, and the required invertibility at the chosen point. The result is local;
global injectivity or a continuation path requires further work.

## Geometry and coordinate calculations

- Fix manifold regularity, dimension, orientation when relevant, and the geometric
  structure being preserved. A coordinate formula needs transformation compatibility.
- Define tensors or differential forms intrinsically, or verify that local formulas
  agree on chart overlaps. Closedness and exactness are different global properties.
- For curvature and connection computations, state sign conventions before comparing
  results. A change of convention can reverse displayed signs without a contradiction.
- For geodesics or flows, separate local existence from completeness. Apply a global
  completeness or comparison theorem only after checking its metric and curvature
  assumptions in the selected formulation.
- For geometric measure arguments, name the measure, rectifiability or regularity
  assumptions, and exceptional null sets; a smooth-manifold argument may not extend
  to arbitrary singular sets.

## Adversarial checks

The functions `x^n` on `[0,1]` converge pointwise to a discontinuous limit.
This tests an unsupported transfer of continuity through pointwise convergence.

The functional `x -> x` on `(0,1)` has an infimum and no minimizer. This tests
whether an optimization proof established attainment rather than only boundedness.

The map `x -> x^2` has nonzero derivative on `R` minus zero but is not globally
injective there. This tests an invalid passage from local inversion to global uniqueness.
