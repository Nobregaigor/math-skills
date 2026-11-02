# Differential topology, metrics, and symplectic calculations

Use when rank, coordinate compatibility, a metric, or a differential form is
the decisive structure. Fix manifold regularity, chart domains, dimensions,
orientation, and curvature or Hamiltonian sign conventions before computing.

## Select a mechanism

| Claim | Mechanism | Gate |
| --- | --- | --- |
| A level set is smooth | regular-value theorem | full target rank at every preimage |
| An intersection has expected dimension | transversality | actual tangent-space condition |
| A coordinate array defines a tensor | transformation law | agreement on every chart overlap |
| Geodesic or curvature identity | metric connection | inverse metric, chart domain, sign convention |
| Global metric conclusion | completeness or comparison theorem | full global hypotheses, not local coefficients alone |
| Hamiltonian or symplectic flow | contraction and Lie derivative | closed form, nondegeneracy, exactness, flow existence |

A failed sufficient rank condition does not itself prove a set singular.
For degree arguments, check properness or compactness, equal dimensions,
orientations, and boundary conventions before summing local Jacobian signs.

## Worked regular level and tangent space

For positive `a,b,c`, let
`F(x,y,z)=x^2/a^2+y^2/b^2+z^2/c^2`. On `F=1`, its gradient
`(2x/a^2,2y/b^2,2z/c^2)` cannot vanish, because vanishing would force
`x=y=z=0` and hence `F=0`. The regular-value theorem therefore makes `F^(-1)(1)`
a smooth two-dimensional submanifold of `R^3`.

At a point `(x,y,z)` on it, a vector `(u,v,w)` is tangent exactly when

```text
x*u/a^2 + y*v/b^2 + z*w/c^2 = 0.
```

This derives the tangent constraint from the differential. It does not infer
a global parametrization. Coordinate charts can be obtained by solving for a
coordinate where the corresponding gradient entry is nonzero, and their overlap
maps still must be checked if used in a global construction.

## Worked metric and curvature convention

On the upper half-plane `y>0`, take `g=y^(-2)(dx^2+dy^2)`.
Using the Levi-Civita formula and `g^ij=y^2 delta_ij`, the nonzero symbols are

```text
Gamma^x_xy = Gamma^x_yx = -1/y,
Gamma^y_xx = 1/y,
Gamma^y_yy = -1/y.
```

Declare `R(X,Y)Z = nabla_X nabla_Y Z - nabla_Y nabla_X Z - nabla_[X,Y] Z`.
The coordinate fields commute, and the displayed symbols give

```text
nabla_x nabla_y partial_y = (1/y^2) partial_x,
nabla_y nabla_x partial_y = (2/y^2) partial_x,
R(partial_x,partial_y)partial_y = -(1/y^2) partial_x.
```

The sectional-curvature numerator is `-1/y^4`; the metric area denominator
`g_xx*g_yy-g_xy^2` is `1/y^4`. Thus the Gaussian curvature in this convention
is `-1`. The computation is valid on `y>0`, where the metric is positive definite.
Changing the definition of the curvature tensor can change its displayed sign.

The geodesic equations follow from the same symbols:

```text
x'' - 2*x'*y'/y = 0,
y'' + ((x')^2-(y')^2)/y = 0.
```

These equations establish local dynamics in this chart. Global extension needs
a completeness argument; it is not supplied merely by smooth coefficients on
an open coordinate domain. On a connected finite-dimensional boundaryless
Riemannian manifold, use the exact Hopf–Rinow formulation when relating metric
completeness, geodesic completeness, and minimizing geodesics.

## Symplectic construction and preservation

Let a smooth two-form `omega` be closed and pointwise nondegenerate.
With the convention `i_(X_H) omega=dH`, on coordinates `(q,p)` with
`omega=dq wedge dp` this gives `q'=H_p`, `p'=-H_q`.
For `H=qp`, the solution is

```text
q(t)=exp(t)q(0),  p(t)=exp(-t)p(0).
```

It exists for every real `t`. Pulling back `dq wedge dp` multiplies its factors
by `exp(t)` and `exp(-t)`, so the form is preserved; `H` is also constant.
More generally, Cartan's identity gives
`L_(X_H) omega=d(i_(X_H)omega)+i_(X_H)domega=d(dH)=0` on the flow's domain.
This proves preservation where the flow exists, not completeness of every
Hamiltonian vector field.

For a symplectic vector field, the contracted one-form is closed. A global
Hamiltonian needs it to be exact; nonzero periods can obstruct that. Local
Darboux coordinates do not remove a global cohomological obstruction.

## Failure and verification route

The open interval with Euclidean metric has zero local connection yet contains
geodesics reaching its missing endpoints in finite time. This separates a local
calculation from geodesic completeness. Likewise, a regular immersion can wrap
around its image repeatedly and need not be an embedding.

Verify inverse-metric identities, tensor contractions, chart restrictions,
and sign conventions algebraically. For a global theorem, record completeness,
properness, compactness, or orientation at the place it enters the proof.
A symbolic calculation of coefficients does not verify those hypotheses.

This reference does not classify manifolds, prove arbitrary comparison theorems,
or establish symplectic normal forms globally. Retain the precise theorem
application as an obligation when the local computations leave it open.

## Source files read

In `math-skills-main`, each of `research-differential-topology`,
`research-differential-geometry`, `research-riemannian-geometry`, and
`research-symplectic-geometry`: `references/domain-playbook.md`,
`references/method-selection.md`, and `references/acceptance-cases.md`.
