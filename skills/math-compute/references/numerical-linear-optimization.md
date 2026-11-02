# Linear solves and optimization with checkable meaning

Use for a finite linear system, least-squares calculation, convex optimization,
or a linear/mixed-integer solver result. Specify exact problem data separately
from floating representations, dimensions, norm, feasibility tolerances, and
the requested error or optimality statement.

## Select the linear algebra

| Structure | Candidate method | Check first |
| --- | --- | --- |
| Square nonsingular matrix | Factorization and solve | Shape, nonsingularity, scaling, true residual |
| Overdetermined least squares | QR or SVD | Rank, nullspace, requested minimum-norm convention |
| Hermitian positive-definite matrix | Cholesky or conjugate gradients | Actual definiteness, solver termination |
| Sparse operator | Suitable sparse factorization/iteration | Access model, memory, preconditioner, stopping |
| Exact rank or identity | Rational/symbolic arithmetic | Coefficient domain and exact certificate |

Avoid forming an inverse merely to multiply by a right-hand side. Normal
equations can square the two-norm condition number; deriving them is not a
reason to choose them as a numerically stable algorithm. Broadcast-compatible
arrays can still encode the wrong observation alignment.

## Worked solve with an error-transfer bound

```text
A=[[2,1],[1,3]], b=[1,2], x=[1/5,3/5].
```

Exact multiplication gives `Ax=b`. The inverse is
`A^(-1)=(1/5)*[[3,-1],[-1,2]]`, with infinity norm `4/5`. For any candidate
`xhat`, its exact residual `r=b-A*xhat` therefore satisfies

```text
||x-xhat||_infinity <= (4/5)*||r||_infinity.
```

This follows by `x-xhat=A^(-1)r` and the induced-norm inequality. A rigorous
computed bound also needs rounding accounted for in `r` and the inverse norm.
A floating residual without that accounting remains numerical evidence.

For contrast, `A=diag(1,delta)` and `b=(1,delta)`, `delta>0`, have exact
solution `(1,1)`. Candidate `(1,0)` has residual norm `delta` but error one.
Residual tolerance alone is not an accuracy guarantee. Input uncertainty also
contributes error through the forward problem's conditioning.

## Worked exact primal-dual certificate

Consider the real LP

```text
minimize x1+x2
subject to 2*x1+x2>=4, x1+2*x2>=5, x1,x2>=0.
```

For minimization `c^T x` with `Ax>=b`, `x>=0`, derive the compatible dual:
maximize `b^T y` with `A^T y<=c`, `y>=0`. Feasible pairs satisfy
`b^T y <= y^T Ax = x^T A^T y <= c^T x`.

Candidate `x=(1,2)` has both constraints tight and objective three. Candidate
`y=(1/3,1/3)` is nonnegative, has `A^T y=(1,1)`, and objective
`4/3+5/3=3`. Weak duality proves both optimal. Since both dual coordinates
are positive, an optimum makes both primal rows tight; the invertible two-row
system gives uniqueness here. Equal values alone would not prove uniqueness.

Reject proposed `y=(1,0)`: its first dual inequality is `2<=1`, which fails.
The reported objective or gap is irrelevant until all feasibility conditions
are checked from the original data.

For an approximate feasible primal and a rigorously valid dual lower bound,
report the additive value gap. Numerical infeasibility tolerances need an
explicit repair/error argument before that becomes an exact certificate.
Different objective senses, free variables, or constraint directions require
a new derivation of the dual conditions.

## Convex nonlinear and mixed-integer branches

For a convex differentiable objective with convex differentiable inequality
constraints and affine equalities, feasible KKT data (multipliers of the
correct sign, complementary slackness) certify a global optimum. Constraint
qualifications govern necessity and strong-duality existence; they are
different from checking a supplied sufficient certificate.

For nonconvex problems, stationary points and local solver success do not
establish global optimality. Preserve the candidate as local or unresolved
unless a global bound closes the gap. Strict convexity implies at most one
minimizer, not existence on a noncompact domain.

For a mixed-integer problem, distinguish the incumbent, relaxation bound,
integer/binary domains, and stopping status. Rounding a fractional solution
can violate constraints. For minimization a verified feasible incumbent is
an upper bound; for maximization it is a lower bound. A time limit leaves
optimality unresolved unless a valid bound matches the incumbent.

Derive big-M constants from actual variable bounds. An arbitrary large number
can both damage conditioning and fail to encode the intended implication.

## Cost, execution, and handoff

Dense elimination uses `O(n^3)` arithmetic operations and `O(n^2)` storage;
QR of an `m`-by-`n` matrix with `m>=n` uses `O(m*n^2)` arithmetic operations.
Sparse fill and iterative convergence depend on structure, not only dimension.
Exact rational elimination has coefficient-growth costs absent from this model.

Use installed packages only after checking supported matrix/solver types and
version-specific statuses. Recompute objectives, residuals, bound violations,
and integrality from original inputs. Record actual commands and diagnostics.
Use [certificates](../../math-algorithms/references/certificates.md) to package
the exact input and accepted evidence.

## Source locators

Supplied `math-skills-main` conceptual inputs:

- `compute-with-numpy/references/library-playbook.md`, residual/conditioning and
  shape traps; `scripts/analyze.py`, `compute`, least-squares diagnostics.
- `compute-with-scipy/scripts/numerical.py`, `compute`, LP/transport branches.
- `optimize-with-cvxpy/references/library-playbook.md`, solver status and original
  feasibility; `scripts/example.py`, independent geometric oracle.
- `optimize-with-scip/references/playbook.md`, incumbent/bounds/termination;
  `scripts/solve_milp.py`, `compute`, feasibility and integrality diagnostics.
- `research-optimization-theory/references/domain-playbook.md`, KKT sufficiency,
  existence, and nonconvex failure; `references/acceptance-cases.md`.
- `research-numerical-analysis/references/domain-playbook.md`, conditioning,
  forward/backward error, stopping and directed-rounding scope;
  `references/method-selection.md` and `references/acceptance-cases.md`.

These worked rational certificates do not report a run of any solver.
