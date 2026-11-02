# Real limits, complex contours, and uniform expansions

Use when exchanging analytic operations, choosing a branch, or controlling a
small-parameter expansion. Write the limiting regime and parameter domain
before choosing an identity. A formal expansion and a bounded remainder are
different deliverables.

## Select the proof mechanism

| Obligation | Mechanism | Gate |
| --- | --- | --- |
| Preserve continuity in a limit | uniform convergence | one index controls every domain point |
| Pass a derivative to a limit | uniform derivative control and base-point convergence | compatible interval and differentiability theorem |
| Evaluate a contour | Cauchy or residues | holomorphic region, winding numbers, no pole on the contour |
| Define a logarithm or power | branch on a specified domain | global topological obstruction and consistent normalization |
| Obtain an asymptotic formula | local expansion plus remainder estimate | uniform derivative or tail control in the stated regime |

For derivatives, a standard interval route assumes continuously differentiable
approximants, uniformly convergent derivatives, and convergence at one point.
Integrate the derivatives from that point, pass the integral limit uniformly,
and apply the fundamental theorem to identify the derivative of the limit.
Uniform convergence of the functions alone supplies no derivative conclusion.

## Worked contour with a justified infinite limit

For `a>0`, evaluate `integral_R 1/(x^2+a^2) dx`. Use the upper semicircle
with radius `R>a`, traversed positively, together with the real diameter.
The only enclosed pole is `i*a`, with residue `1/(2*i*a)`. Thus

```text
integral_(-R)^R dx/(x^2+a^2) + integral_arc dz/(z^2+a^2) = pi/a.
```

On the arc, `|z^2+a^2|>=R^2-a^2` and its length is `pi*R`. Therefore

```text
|integral_arc dz/(z^2+a^2)| <= pi*R/(R^2-a^2) -> 0.
```

The real integrand is nonnegative and integrable in the tails, for example
`1/(x^2+a^2)<=1/x^2` when `|x|>=1`. Passing to the infinite real integral
is justified, and the value is `pi/a`. Pole location, orientation, and the arc
estimate all enter the result; the residue alone does not settle the limit.

## Branch obstruction

If a holomorphic `L` on the whole punctured plane satisfied `exp(L(z))=z`,
differentiation would give `L'(z)=1/z`. Integrating along the unit circle,
the derivative of a globally single-valued function would have integral zero.
But parametrizing `z=exp(i*t)`, `0<=t<=2*pi`, gives

```text
integral_circle dz/z = integral_0^(2*pi) i dt = 2*pi*i.
```

This contradiction rules out that global logarithm. A slit domain can admit a
branch; retain the slit and argument range when manipulating powers or logs.
An identity valid for positive reals need not preserve the chosen complex branch.

## Worked uniform remainder

For integer `m>=0`, the finite geometric identity is exact:

```text
1/(1+epsilon*x)
  = sum_(k=0)^m (-epsilon*x)^k
    + (-epsilon*x)^(m+1)/(1+epsilon*x).
```

On any declared parameter set with `|epsilon*x|<=r<1`,

```text
|remainder| <= |epsilon*x|^(m+1)/(1-r).
```

On a fixed bounded `x` domain this yields an ordinary uniform small-epsilon
estimate. On `x=c/epsilon`, the product is `c`; there is no small-epsilon
improvement at fixed `c!=0`. State the coupled scaling rather than substituting
a growing variable into a fixed-variable expansion.

For a Laplace-type integral, first identify every minimum and whether it is
interior, at an endpoint, or degenerate. Prove a phase gap outside selected
neighborhoods. Taylor expansion near a minimum only controls its local piece;
the omitted region needs an independent estimate.

## Boundary-layer integral estimate

Let `h:[0,infinity)->R` be globally Lipschitz with constant `L`, and `epsilon>0`.
For `J(epsilon)=integral_0^infinity exp(-x/epsilon)h(x) dx`, linear growth of
`h` and exponential decay justify the integral. Since
`|h(x)-h(0)|<=L*x`,

```text
|J(epsilon)-epsilon*h(0)|
  <= L integral_0^infinity x exp(-x/epsilon) dx = L*epsilon^2.
```

The substitution `x=epsilon*s` identifies the scale. This estimate is uniform
over functions sharing the same Lipschitz bound; a parameter-dependent `L`
must be retained. It does not cover an oscillatory or degenerate saddle merely
because those problems also contain a small parameter.

## Failure and verification route

Check estimates at interval endpoints and on the largest permitted parameter
scale. Compare exact identities or derivatives before relying on symbolic
series output. Numerical agreement is useful for detecting signs and missing
constants, while the remainder argument supplies the analytic assurance.

For contour computations, list all excluded singularities and branch cuts.
For limit exchanges involving an integral, use the measurable and integrable
conditions of [measure integration](measure-integration.md).

## Source files read

In `math-skills-main`, each of `research-real-analysis`,
`research-complex-analysis`, and `analyze-math-asymptotics`:
`references/domain-playbook.md`, `references/method-selection.md`, and
`references/acceptance-cases.md`. These sources guide method choice; the worked
contour and remainder arguments above retain their own explicit hypotheses.
