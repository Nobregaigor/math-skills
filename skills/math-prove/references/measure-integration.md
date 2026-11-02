# Measures, integrals, and weak identities

Use this reference when the decisive step exchanges a limit or parameter with
an integral, interprets an almost-everywhere object, or differentiates a weak
identity. Declare the measure and representative conventions first.

## Select a mechanism

| Goal | Mechanism | Check before applying it |
| --- | --- | --- |
| Increasing nonnegative limit | monotone convergence | measurability, order almost everywhere, possibly infinite answer |
| Signed or vector-valued limit | domination or uniform integrability theorem | exact convergence mode, integrable control, target space |
| Exchange integration order | Tonelli or Fubini | product measure hypotheses and nonnegativity or absolute integrability |
| Differentiate a parameter integral | local domination of difference quotients | neighborhood of the parameter, rather than just its value |
| Identify a weak derivative | test-function pairing | open domain, compact support, signs, jumps |
| Integrate a parametrized surface | area/coarea theorem | Lipschitz regularity, dimension, Jacobian, multiplicity |

For ordinary Lebesgue product spaces, sigma-finiteness gives the familiar
Tonelli/Fubini setting. For other measures, inspect the precise theorem rather
than generalizing the familiar statement. Two existing iterated integrals do
not by themselves justify an exchange for a signed integrand.

## Build the limiting argument

1. Name the measurable functions and all exceptional null sets. For a sequence,
   a countable union can put the almost-everywhere assertions on one common set.
2. Produce the dominating function, monotonicity, or uniform-integrability
   estimate independently of the desired limit. Bound absolute values when
   cancellation is not justified.
3. Apply the theorem at its actual convergence mode. A pointwise or probability
   limit alone does not allow an expectation or integral to pass through it.
4. Identify the resulting integral, including any endpoint limits or improper
   interpretation. Keep finite values separate from extended-real values.
5. State whether equality is pointwise, almost everywhere, or in a function space.

For Bochner integrals, check strong measurability and integrability of the norm.
Entrywise formulas for a finite matrix can be useful, but must be connected to
the selected matrix norm and measurable-space structure.

## Worked parameter derivative

For `t > -1`, define `I(t) = integral_0^1 x^t dx` using Lebesgue measure.
Integration from `delta` to one and then `delta -> 0+` gives

```text
I(t) = lim_delta (1 - delta^(t+1))/(t+1) = 1/(t+1).
```

To justify differentiation under this integral, fix a target `t0 > -1`.
Choose `a` with `-1 < a < t0` and a neighborhood of `t0` contained in `(a,infinity)`.
For `0 < x < 1` and parameters in this neighborhood,

```text
|d/dt x^t| = x^t |log x| <= x^a |log x|.
```

The bound is integrable: with `u=-log x`,

```text
integral_0^1 x^a |log x| dx
  = integral_0^infinity u exp(-(a+1)u) du
  = 1/(a+1)^2.
```

The mean-value theorem gives the same bound for parameter difference quotients.
Dominated convergence therefore identifies

```text
I'(t0) = integral_0^1 x^t0 log x dx = -1/(t0+1)^2.
```

This argument establishes the derivative locally at every `t0 > -1`.
It supplies no uniform estimate as `t0 -> -1+`; the displayed norm diverges.

## Weak derivatives and admissible operations

For a distribution `T` on an open set, define
`<partial_j T,phi> = -<T,partial_j phi>` for every smooth compactly supported
test function. Multiplication by a smooth coefficient is defined through the
pairing. Products of two arbitrary distributions require extra structure.

For example, on the real line let `u(x)=|x-a|`. Splitting the test integral at
`a` gives its first weak derivative `sign(x-a)`. A second integration gives

```text
<u'',phi> = -integral sign(x-a) phi'(x) dx = 2 phi(a).
```

Thus `u''=2 delta_a` as distributions. The first derivative is locally bounded;
the second derivative is a measure and is not a locally integrable density.
A classical derivative away from a junction can miss this entire singular part.

For finite-perimeter arguments, use the distributional derivative of an
indicator, with the relevant open region fixed. Changing a set on a null set
can change its topological boundary without changing that derivative.

## Area and coarea obligations

Before using an area formula, identify the source dimension, target dimension,
normalization of Hausdorff measure, and multiplicity of the parametrization.
A repeated traversal counts repeatedly in the parameter integral. For coarea,
identify the level sets and the appropriate Jacobian; continuity alone does not
supply a theorem stated for Lipschitz maps. Finite Hausdorff measure alone does
not establish rectifiability.

For exact hypotheses beyond simple smooth cases, consult the area/coarea
statements in [Leon Simon's text](https://math.stanford.edu/~lms/ntu-gmt-text.pdf).
Treat this as a source to inspect, rather than a license to omit multiplicities.

## Verification and residual scope

An exact antiderivative can check an integral but not the hypotheses of a
parameter exchange. In a formal proof, track integrability before applying a
totalized integral or converting an extended norm to a real number. For matrix
fields, prove one integrability witness and project it to entries.

This reference gives exchange and pairing procedures, not a construction of
Lebesgue measure, a general distribution product, or a rectifiability theorem.
Carry the exact missing regularity or measurability obligation onward.

## Source files read

In `math-skills-main`, each of `research-measure-theory`,
`research-distribution-theory`, and `research-geometric-measure-theory`:
`references/domain-playbook.md`, `references/method-selection.md`, and
`references/acceptance-cases.md`.

In `LeanAutoformalizationSkills-main`:
`skills/lean-learnings/references/advanced_analysis_patterns.md` (matrix
integration, measurable observables, and extended-norm finiteness patterns).
