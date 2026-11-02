# Connect ideal and implemented arithmetic

Use when approximations, floating point, fixed point, rounding, or numerical
algorithms affect a software claim. Name the implemented number format,
rounding policy, input range, exceptional values, and relevant compiler/runtime
settings. An exact real-arithmetic theorem leaves implementation error open.

## State the permitted difference

Define absolute, relative, mixed, interval, or application-specific error and
its domain. Relative error needs a convention near zero. Distinguish uncertainty
in the inputs, approximation/discretization error, rounding error, and
statistical error. A generic tolerance chosen after seeing results does not
establish the user's accuracy requirement.

For a transformation, state whether bitwise identity, bounded output error, or
preservation of a downstream decision is required. Reassociation, parallel
reductions, approximate kernels, and changed precision can alter results.
Account for overflow, underflow, cancellation, NaN/infinity, and branch changes
when relevant. Decimal business rules may need exact decimal or integer models
with a specified rounding point rather than a floating-point tolerance.

Use [numerical tools and errors](../../math-compute/references/tools-and-errors.md)
for computational evidence and [linear error transfer](../../math-compute/references/numerical-linear-optimization.md)
when residuals and conditioning matter. A small residual alone is not a small
solution error. Higher precision is a diagnostic, not automatically a rigorous
error bound. An approximate proposal can be converted into a candidate for
[exact certificate checking](../../math-algorithms/references/certificates.md).

## Check the actual boundary

Connect the operations analyzed to the executed implementation, including native
libraries and compilation choices. Test difficult inputs suggested by the error
analysis, not only typical random inputs. Report accuracy and resource evidence
separately when optimizing; a faster approximation is acceptable only within
the permitted error contract. Before implementation, state the error obligations
that the selected arithmetic and libraries will need to satisfy.
