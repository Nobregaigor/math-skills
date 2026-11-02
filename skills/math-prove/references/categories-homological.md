# Universal properties and homological algebra

Use for categorical constructions, naturality, chain complexes, exact sequences,
and derived functors. Write arrows and their directions before manipulating
objects; equal dimensions or isomorphic graded modules can conceal different maps.

## Universal constructions

A candidate product needs projections and a unique mediating map for every test
object with a pair of arrows to the factors (no compatibility condition). An equalizer needs the corresponding
equation and factorization property. State the ambient category and permitted
maps; a set-theoretic construction may fail a continuity or linearity condition.

To prove uniqueness up to unique isomorphism, apply each object's universal
property to obtain maps both ways. Their composites have the same defining
equations as identity maps, so uniqueness forces the composites to be identities.
This pattern proves a characterization rather than equality of presentations.

For functors and transformations:

- Check identities and composition for each proposed functor.
- Write the naturality square for an arbitrary arrow, not only for isomorphisms.
- For an equivalence, construct both functors and natural isomorphisms to the
  identities, or prove the hypotheses of an alternative equivalence criterion.
- For an adjunction, specify the Hom-set bijection and its naturality, or the
  unit, counit, and triangle equations.
- State smallness or universe assumptions whenever objects range over a category
  or a limit is indexed by a potentially large diagram.

## Worked proof: the tensor-Hom interface

Let `R` be commutative and `M,N,P` be `R`-modules. There is a natural bijection
between linear maps `M tensor_R N -> P` and bilinear maps `M x N -> P`.
The construction starts with the tensor product's universal property, rather
than an arbitrary choice of representatives in a free module quotient.

Given `F:M tensor N -> P`, define `b(m,n)=F(m tensor n)`.
Tensor bilinearity and linearity of `F` show that `b` is bilinear.
Conversely, a bilinear `b` induces a unique linear `F_b` satisfying
`F_b(m tensor n)=b(m,n)`. For `F`, the induced map agrees with `F` on pure
tensors, which generate the tensor product; hence it equals `F` everywhere.
For `b`, evaluating the induced map on a pure tensor recovers `b` by definition.
Thus the constructions are inverse.

Currying gives the further bijection

```text
Hom_R(M tensor N, P)  <->  Hom_R(M, Hom_R(N,P)).
```

Check that `m -> (n -> b(m,n))` is linear into the module of linear maps.
Naturality follows by evaluating both composites on arbitrary `m,n`; they
give the same value after precomposition or postcomposition. This evaluation
step is what turns an objectwise correspondence into the claimed natural one.

For a noncommutative ring, replace the preceding symmetric-looking expression
by correctly sided modules and balancing relations. Module sides are essential.

## Chain complexes and induced maps

Fix homological grading `d_n:C_n -> C_(n-1)`, or explicitly choose cohomological
grading instead. Verify `d_(n-1) d_n=0` before defining homology.
A chain map `f` satisfies `d f=f d` in every degree, which ensures cycles map
to cycles and boundaries to boundaries, so it induces a map on homology.

For a chain homotopy, write the indexed equation, for example
`f_n-g_n=d_(n+1) h_n+h_(n-1) d_n`. Evaluate it on a cycle to prove the
induced homology maps agree. An isomorphism on homology is a quasi-isomorphism;
it does not automatically provide a homotopy inverse.

## Worked derived calculation for cyclic groups

For positive `m`, use the free resolution of `Z/mZ`

```text
0 -> Z -- multiplication by m --> Z -> Z/mZ -> 0.
```

Injectivity uses `m != 0`; the augmentation has kernel `mZ`.
Tensor its free part with `Z/nZ`, for positive `n`. The resulting two-term
complex is `Z/nZ --m--> Z/nZ`. Set `g=gcd(m,n)`.

Its kernel consists of classes of multiples of `n/g`, giving a cyclic group
of order `g`: the map `Z/gZ -> ker(m)` sends `[a]` to `[a n/g]` and has
the required inverse after choosing that cyclic generator.
Its cokernel is `Z/(mZ+nZ)`, which is `Z/gZ` by Bezout's identity.
Consequently `Tor_1^Z(Z/mZ,Z/nZ)=Z/gZ` and the ordinary tensor product
is also `Z/gZ`. Higher Tor groups vanish because the resolution has length one.

Applying `Hom_Z(-,Z/nZ)` produces the corresponding two-term cochain complex
with multiplication by `m`. Its cokernel computes `Ext^1`, also `Z/gZ`.
State the variable resolved and the degree instead of identifying Ext with Tor
merely because the groups happen to agree in this example.

## Exactness, resolutions, and convergence

For a resolution, verify exactness and the relevant projectivity, injectivity,
or flatness, including the augmentation. A sequence of free modules without
exactness is not a projective resolution.

For a connecting homomorphism, lift a cycle, take its differential, identify
the resulting element in the kernel subcomplex, then prove independence of
the lift and of the cycle representative. Exactness at each place needs its
own inclusion and reverse inclusion argument.

For spectral sequences, record page indexing, differential bidegree, filtration,
and convergence theorem. Recovering the associated graded object can leave
extension data unresolved. A stable page alone does not settle those extensions.

## Verification and failure checks

Store differential matrices, chain-map equations, kernels, images, and explicit
quotient identifications. Over exact fields use rank/nullspace certificates;
over integers use invariant-factor or explicit Bezout witnesses.

The complexes `Z --3--> Z` and `Z --0--> Z` have identical modules but
different homology. This checks whether maps were discarded. A nonsplit exact
sequence can be acyclic without being contractible; a stronger homotopy claim
needs explicit splitting or appropriate additional hypotheses.

## Source locators read

Original synthesis from `math-skills-main`; the files read in each directory
were `references/domain-playbook.md`, `references/method-selection.md`,
and `references/acceptance-cases.md`:

- `research-category-theory/`
- `research-homological-algebra/`
