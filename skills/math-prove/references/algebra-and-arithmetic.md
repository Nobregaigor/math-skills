# Algebra and arithmetic

Read this for algebraic structures, linear representations, polynomial systems,
categorical or homological arguments, and arithmetic existence or obstruction claims.
Select the subsection matching the decisive step; the ambient structure controls
which transformations are legal.

## Choose the mathematical interface

| Question | Useful starting point | Obligation that changes the proof |
| --- | --- | --- |
| Identify a structure | generators, relations, or a universal property | maps preserve the specified operations |
| Compare quotients | induced maps and kernels | representative independence and the exact equivalence relation |
| Classify linear data | invariant subspaces or normal forms | scalar field, characteristic, and finiteness assumptions |
| Solve polynomial equations | ideals, elimination, or factorization | coefficient domain and exceptional parameter values |
| Compare categories | functors and natural transformations | morphisms, coherence, and size conventions |
| Lift an exact sequence | kernels, cokernels, derived functors | exactness and projective, injective, or flat hypotheses |
| Solve integer constraints | divisibility, valuations, or descent | global existence beyond local compatibility |

Use the weakest established library structure supporting the argument. A proof
that uses only associativity should not quietly commute factors; a division step
in a field still requires a nonzero divisor at the point where it is used.

## Structures, quotients, and classification

- For a quotient operation, start with two equivalent representatives and prove
  their outputs equivalent. State normality for a quotient group, the appropriate
  ideal conditions for a quotient ring, or the relevant congruence in other settings.
- For a map induced on a quotient, prove it respects the relation, then verify its
  commuting equation with the quotient map. Existence of a set map is insufficient.
- For an isomorphism, construct structure-preserving maps and prove both composites
  are identities, or invoke a theorem whose kernel and image hypotheses are checked.
- A classification requires coverage and the correct uniqueness relation. Separate
  literal equality, isomorphism, conjugacy, and equivalence of presentations.
- A normal form needs a preservation theorem and a uniqueness theorem. If obtained
  by rewriting, specify termination and the argument giving a unique result.

For a presentation by generators and relations, a useful proof architecture is:
define the candidate map on generators; verify every relation; obtain the induced
homomorphism; prove surjectivity by generation and injectivity by a kernel argument
or a compatible inverse. Counting generators alone does not prove injectivity.

## Linear algebra, representations, and spectra

Choose matrices for coordinate calculations and linear maps for intrinsic claims.
When moving between them, record the bases and the direction of each change of
basis. Similarity and congruence preserve different structures.

- Over a field, rank and nullity support finite-dimensional dimension arguments.
  Over a general ring, inspect module hypotheses before importing field reasoning.
- Solving `Ax=b` requires consistency. Uniqueness additionally requires control of
  the kernel in the chosen solution space. One residual equality supplies one solution.
- An annihilating polynomial proves diagonalizability only when it splits over the
  field into distinct linear factors; otherwise check multiplicities or the
  structural theorem actually being used.
- For real symmetric or complex Hermitian finite matrices, keep the correct adjoint
  and scalar field. General matrices may require generalized eigenspaces instead.
- For representations, identify the acting object, scalar field, characteristic,
  finite-dimensionality, and equivalence relation before using decomposition results.
- For a finite group over a field whose characteristic does not divide its order,
  averaging can construct invariant complements. The inverse group order is a
  substantive hypothesis, not an innocuous normalization.

An eigenvalue computation becomes a spectral claim only after the characteristic
polynomial, root multiplicities, and relevant eigenvectors or invariant spaces are
connected to the original operator. Numerical eigensolvers suggest candidates.

## Polynomial algebra and algebraic geometry

Fix the coefficient ring or field, variables, monomial order, and parameter domain.
An equation over the integers, rationals, reals, or an algebraic closure defines a
different problem; extension of scalars can add points and change irreducibility.

- For ideal membership, an identity `f = sum(h_i g_i)` is a direct certificate.
  A remainder test needs a valid basis and the declared reduction conventions.
- For elimination, prove how solutions project and which projected points lift.
  Eliminating variables can describe a closure rather than the exact image.
- For rational expressions, retain excluded denominator loci. Saturation or a
  separate exceptional-case analysis may be needed to encode those exclusions.
- A specialization can annul a leading coefficient or denominator. Partition the
  parameter space before reusing a generic factorization, rank, or basis result.
- Distinguish equality of ideals from equality of zero sets. Nonreduced structure
  and multiplicity disappear under passage to the underlying set of points.
- For scheme arguments, specify the base and the property of the morphism. When
  reasoning affine-locally, prove the chosen local characterization applies and
  that the local conclusions glue. A pointwise bijection need not be an isomorphism.
- For smoothness, regularity, or a Jacobian criterion, verify the exact field,
  finite-presentation, dimension, and separability hypotheses of the selected form.

Use computational output to propose identities, exceptional loci, or local charts.
The proof must explain why the identities or covering charts establish the target.

## Categories and homological arguments

Write objects, arrows, compositions, and the equations defining the construction.
Specify smallness or universe conventions when a construction quantifies over a
category, takes a functor category, or forms a large colimit.

- A universal property quantifies over arbitrary test objects and requires a unique
  mediating arrow. Verify the factorization equation and uniqueness independently.
- A functor preserves identities and composition. A natural transformation satisfies
  a commuting equation for every arrow; objectwise maps alone do not establish it.
- A categorical equivalence can be exhibited by functors and natural isomorphisms
  of their composites to identities. Keep all coherence or triangle requirements
  needed by the stronger structure being claimed, such as a specified adjunction.
- For a chain complex, first verify adjacent differentials compose to zero. Fix
  homological or cohomological grading and signs before constructing a chain map.
- For a long exact sequence, identify the short exact sequence or other theorem
  producing it, construct the connecting map, and verify well-definedness and
  exactness. A diagram of plausible groups does not establish these steps.
- Applying a functor to an exact sequence preserves only the exactness justified
  by that functor's hypotheses. Flatness, projectivity, and injectivity resolve
  different failures; specify which argument they enter.
- In a spectral sequence argument, state indexing, filtration, convergence, and
  extension problems. Computing an associated graded object may leave extensions
  unresolved; a page stabilizing does not by itself identify the final object.

## Arithmetic: local checks and global conclusions

- For `ax = b (mod m)` with positive `m`, use the gcd compatibility condition,
  reduce the modulus, then lift all resulting classes back to the original modulus.
- For Chinese remainder arguments with noncoprime moduli, check residue agreement
  modulo the appropriate gcds and state the resulting modulus of uniqueness.
- For Diophantine impossibility, a congruence or valuation obstruction can suffice.
  For existence, supply a construction or an applicable local-global theorem.
- A descent proof needs a nonnegative integer measure and a step sending every
  counterexample to one of strictly smaller measure, preserving all defining conditions.
- In number fields, distinguish the chosen order from the full ring of integers,
  and ideal factorization from element factorization. Units and class groups can
  obstruct conclusions suggested by integer examples.
- For analytic arithmetic, record convergence regions and uniformity before
  exchanging sums, products, integrals, or limits. Contour shifts require control
  of singularities and all new contour contributions.

## Adversarial checks

In the integers modulo six, `2 * 1 = 2 * 4` while `1 != 4`: cancellation needs
the relevant regularity or invertibility hypothesis.

The sequence `0 -> Z --2--> Z -> Z/2Z -> 0` is exact. Tensoring with `Z/2Z`
turns the multiplication map into zero, so injectivity at that place is lost.
This tests an unjustified claim that tensor products preserve every exact sequence.

For a positive integer square-root equation, passing every selected modular test
still leaves an existence obligation. Record which finite checks were performed
and the separate theorem that would make them sufficient, if one is available.
