# Topology, quotients, and homotopy invariants

Use when open sets, compactness, quotient constructions, or induced maps supply
the argument. Record the topology, separation and countability assumptions,
basepoints, and coefficient ring. Matching an invariant is not a classification.

## Select the mechanism

| Task | Method | Essential checks |
| --- | --- | --- |
| Prove continuity | open-set preimages or a universal property | actual source and target topologies |
| Pass through a quotient | factor a map constant on classes | representative independence and quotient topology |
| Prove compactness | open covers or an applicable compactness theorem | no unlicensed replacement by sequences |
| Distinguish spaces or maps | homotopy-invariant functor | induced map, coefficients, and preserved equivalence |
| Compute homology | cellular chains or a valid decomposition | attaching maps, signs, and exactness hypotheses |
| Compute a fundamental group | van Kampen or a covering argument | basepoints, connectivity, and covering hypotheses |

A compact subset need not be closed in a non-Hausdorff space. Sequential
compactness and compactness are distinct without an applicable comparison
theorem. Use nets, filters, or open covers when sequences do not detect the
topological property being claimed.

## Worked global inverse criterion

Let `f:X->Y` be a continuous bijection, with `X` compact and `Y` Hausdorff.
To prove it is a homeomorphism, it is enough to show that `f` is closed.
For a closed subset `A` of `X`, compactness of `X` makes `A` compact.
Continuity makes `f(A)` compact in `Y`.

Here is the Hausdorff step explicitly. For `y` outside a compact set `K`,
separate `y` from each `k in K` by disjoint open neighborhoods `V_k` and `U_k`.
Choose finitely many `U_k` covering `K`. The intersection of their corresponding
`V_k` is an open neighborhood of `y` disjoint from `K`. Thus `K` is closed.

Applying this to `K=f(A)` proves closedness of `f`. The inverse image under
`f^(-1)` of a closed subset `A` of `X` is exactly `f(A)`, so `f^(-1)` is
continuous. This proof identifies precisely where compactness and Hausdorffness
enter; a local inverse calculation alone would not give the same global result.

For a concrete failure without compactness, the continuous bijection
`[0,2*pi) -> S^1`, `t -> (cos t,sin t)`, has an inverse discontinuous at `(1,0)`.
Points approaching that image from angles near `2*pi` cannot converge to angle
zero in the half-open interval's usual topology.

## Quotient constructions

For a quotient map `q:X->Q`, first prove that a proposed map `g:X->Y` is
constant on every equivalence class. This gives a set map `g_bar:Q->Y` with
`g_bar o q=g`. The quotient topology then makes `g_bar` continuous exactly when
that composition is continuous. If a different topology was placed on `Q`,
the universal-property conclusion needs a new argument.

For products, continuity of all coordinate maps establishes continuity into
the product topology. For subspaces, check that the image lies in the subspace
before treating the same formula as a map with that smaller codomain.

## Worked cellular calculation with a parameter

Let `m>=2`. Form a CW complex from one vertex, one loop, and one two-cell
whose attaching map winds `m` times around the loop. Choose integer coefficients
and compatible cell orientations. The cellular chain complex is

```text
0 -> C_2=Z -- multiplication by m --> C_1=Z -- 0 --> C_0=Z -> 0.
```

The first differential is zero because both oriented endpoints attach to the
same vertex. The second is multiplication by the attaching degree, not a
consequence of merely counting cells. Therefore

```text
H_2 = ker(m:Z->Z) = 0,
H_1 = Z/mZ,
H_0 = Z,
H_k = 0 for k>2.
```

The kernel vanishes because `m!=0` in the integers. Changing coefficients
changes the calculation: over `Z/mZ`, that same differential becomes zero.
Record coefficient maps and torsion before transferring this result.

The cellular-homology theorem is the bridge from these chains to the space.
For a new construction, verify that bridge and its attaching-degree formula
in a primary reference, such as the cellular homology section of
[Hatcher's Algebraic Topology](https://pi.math.cornell.edu/~hatcher/AT/AT.pdf).
A computed chain complex without its geometric correspondence is only algebra.

## Induced maps and classification

To obstruct homotopy of two maps, compare their induced homology or fundamental
group maps using compatible basepoints. A map-level invariant contains more
information than a list of groups. A homotopy equivalence requires actual maps
and homotopies, or an applicable theorem whose connectivity hypotheses hold.

For Mayer–Vietoris, establish a suitable cover and identify the intersection
maps before extracting kernels or cokernels. For the basic van Kampen theorem,
check path-connected open pieces and path-connected intersection with a chosen
basepoint. More general versions require their own groupoid or connectivity data.

Equal homology groups alone do not prove homeomorphism or homotopy equivalence.
For example, a point and the real line are both contractible and have the same
homology, while their underlying cardinalities preclude homeomorphism.

## Knot-diagram invariant with an algebraic check

For Fox colorings, assign a residue to each arc and require that the two
under-arc colors sum to twice the over-arc color at a crossing. Equivalently,
passing under color `b` takes incoming color `a` to `a*b=2b-a`.
Over a fixed finite ring, this operation satisfies

```text
a*a=a; (a*b)*b=a;
(a*b)*c=(a*c)*(b*c)=a-2b+2c.
```

These identities give the unique local extensions and inverse restrictions
for the three Reidemeister moves, respectively. Thus the coloring count is
invariant under the ordinary diagram-equivalence convention. Framing and
orientation conventions must match the intended move class.

For a three-arc diagram with crossing equations `2a=b+c`, `2b=a+c`,
`2c=a+b`, work over `F3`. All three equations become `a+b+c=0`.
There are nine solutions, including three constant ones. The one-arc unknot
diagram has three colorings. Once the three-arc diagram is identified from
the actual supplied crossings, the unequal invariant values obstruct equivalence.
This verifies an obstruction, not a classification algorithm; equal counts
or equal Alexander polynomials alone cannot establish equivalence.

## Verification route and limits

For a finite chain calculation, verify `d_(k-1) d_k=0`, exact integer arithmetic,
and any basis changes used for normal forms. Then separately verify the map
from the geometric construction to those chains. Check reduced versus ordinary
`H_0`, connected components, and orientation signs.

This guide gives topological constructions and invariant computations, not a
general classification procedure for manifolds or homotopy types. A matching
invariant leaves the requested equivalence unresolved until an additional
construction or theorem supplies it.

## Source files read

In `math-skills-main`, each of `research-general-topology` and
`research-algebraic-topology`: `references/domain-playbook.md`,
`references/method-selection.md`, and `references/acceptance-cases.md`.
Also `research-knot-theory/references/domain-playbook.md`,
`references/method-selection.md`, and `references/acceptance-cases.md`.
The move identities above supply the explicit finite-coloring argument.
