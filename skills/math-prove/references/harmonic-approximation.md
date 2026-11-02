# Fourier methods, approximation, and wavelet estimates

Use when a transform, projection, or approximation space supplies the proof.
Fix measure normalization, transform signs, function space, and the convergence
or error norm. Coefficients of an almost-everywhere class do not recover every
arbitrarily assigned point value.

## Select a mechanism

| Problem | Mechanism | Required information |
| --- | --- | --- |
| Best Hilbert-space approximation | orthogonal projection | closed subspace and actual inner product |
| Uniform periodic approximation | positive approximate identity | mass one and concentration near zero |
| Interpolation error | best approximation plus operator norm | node distinctness and stability constant |
| Wavelet compression | orthogonal coefficients or frame estimates | normalization, completeness, and reconstruction convention |
| Continuous transform inversion | inversion theorem | integrability or regularity for the requested interpretation |

Choose an `L^2`, uniform, almost-everywhere, or distributional claim explicitly.
A discrete transform additionally needs sampling, windowing, and boundary rules;
it is not automatically the transform of a continuous function.

## Worked uniform approximation by Fejer means

Let `f` be continuous and `2*pi`-periodic, with normalized measure
`dm(t)=dt/(2*pi)` on `[-pi,pi]`. For integer `N>=1`, define

```text
K_N(t) = (1/N) |sum_(k=0)^(N-1) exp(i k t)|^2,
sigma_N f(x) = integral K_N(t) f(x-t) dm(t).
```

The kernel is nonnegative. Expanding the finite square and integrating each
exponential shows `integral K_N dm=1`, since only equal index pairs survive.
The same expansion gives

```text
K_N(t) = sum_(|k|<N) (1-|k|/N) exp(i k t),
```

so the convolution is a trigonometric polynomial. The geometric-sum identity
also gives, away from multiples of `2*pi`,

```text
K_N(t) = sin^2(N t/2)/(N sin^2(t/2)).
```

Let `omega_f(delta)` be the supremum of `|f(x-t)-f(x)|` for circular distances
`|t|<=delta`, with `0<delta<pi`. Uniform continuity gives
`omega_f(delta)->0` as `delta->0+`. Split the convolution error into this
neighborhood and its complement. Positivity and total mass one bound the first
part by `omega_f(delta)`. On the complement,

```text
K_N(t) <= 1/(N sin^2(delta/2)).
```

Since the normalized measure of the complement is at most one, this proves

```text
||sigma_N f-f||_infinity
  <= omega_f(delta) + 2 ||f||_infinity/(N sin^2(delta/2)).
```

Choose delta first and N second to make both terms small. This proves uniform
convergence, without asserting that the ordinary partial Fourier sums converge
uniformly. Additional regularity can turn the displayed modulus into a rate.

## Hilbert projection and coefficient truncation

For an orthonormal family `e_1,...,e_m`, use an inner product linear in its
first argument and set `P f=sum_j <f,e_j> e_j`.
The residual is orthogonal to their span. For every `v` in that span,

```text
||f-v||^2 = ||f-Pf||^2 + ||Pf-v||^2.
```

Thus `Pf` is the unique best approximant there. For an infinite closed subspace,
use the projection theorem rather than assume finite truncations already prove
existence of its projection. For a complete orthonormal basis, convergence and
Parseval justify identifying the residual energy with discarded coefficients.

This applies to an orthonormal wavelet system only after orthonormality and
completeness are established. For a frame, substitute its actual frame bounds
and reconstruction operators; coefficient thresholding changes the error formula.

## Interpolation: separate approximation from stability

Let `I` be an interpolation operator reproducing a finite-dimensional space `V`,
acting on `C(K)` with `||I||=Lambda`. For any `p in V`,

```text
f-If = (f-p) - I(f-p),
||f-If|| <= (1+Lambda)||f-p||.
```

Taking the infimum over `p` gives a useful error bound. A rapidly growing
Lebesgue constant can defeat improvements in best approximation. Smoothness
alone does not justify arbitrary high-degree equispaced interpolation.
If derivative remainder formulas are used, specify the derivative bound and
node conditions independently of the observed interpolant.

## Failure and verification checks

A function that is zero except at one point has the same `L^2` Fourier data as
zero, while its selected point value differs. This blocks unrestricted pointwise
reconstruction from equivalence-class data.

For finite transforms, verify the analysis/synthesis matrix product and the
boundary convention exactly. For an analytic estimate, check its normalization
on a single exponential before using Parseval or convolution constants. A
numerical spectrum tests a discretization; it does not establish completeness.

The worked argument covers uniform Fejer approximation and finite orthogonal
projection. It does not establish arbitrary Fourier pointwise convergence,
wavelet basis existence, or a universal nonlinear compression rate.

## Source files read

In `math-skills-main`, each of `research-harmonic-analysis`,
`research-approximation-theory`, and `research-wavelet-analysis`:
`references/domain-playbook.md`, `references/method-selection.md`, and
`references/acceptance-cases.md`.

In `LeanAutoformalizationSkills-main`:
`skills/lean-learnings/references/advanced_analysis_patterns.md` (finite
telescoping identities before norm estimates and separate limit closure).
