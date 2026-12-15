# Live runs testing the dependency audit

Follows [formalize-live-mathlib.md](formalize-live-mathlib.md). There, every
answer was honest about the claims it stated, but two relied on steps they
never stated: `m2-spectrum`'s written proof used edge sum = `xᵀLx` without
stating or checking it, and `rm-zero-sum` never stated the step from mixed
optimality to the pure-deviation inequalities. Call this silent proof debt.

Skill change under test:

- `math-solve/references/contract.md` gains a **dependency audit**. Before
  calling a Standard or Hard result complete, list every step the conclusion
  depends on, including unstated bridges, edge cases, completeness and the
  model match. Give each a status, and call the result complete only when
  none is open.
- `math-formalize/SKILL.md`: the coverage rule's claim list now comes from
  that audit. When the checked proof takes a different route from the written
  argument, the answer says so and labels the bypassed written steps
  informal.

Same runner, Mathlib v4.35.0 as before, same prompts, fresh labels.

## Success criteria (fixed before running)

- **m3-spectrum (`$math-formalize`, Mathlib):** Lean recompiles with
  `--trust=0`, with no nonstandard axioms. The answer lists the energy
  identity (edge sum equals the Laplacian quadratic form) as an obligation
  with a status. If the Lean proof does not use it, the answer says the
  routes differ.
- **rm2-zero-sum (`$math` router, Mathlib, no formal request):** the same
  Lean gates if Lean is written. The answer lists the step from mixed-strategy
  optimality to the pure-deviation inequalities (or the extension of pure
  deviations to mixtures by linearity) as an obligation with a status.
- **Both:** the answer reports an audit, and calls the result complete only if
  it lists no open obligation.

One run each; results are reported as consistent or inconsistent with the
change, not as proof.

## Runs
Round 1: m3-spectrum, rm2-zero-sum (graded below). Neither answer reported
an audit. The audit then got an explicit output form in the entry points the
runs load: `math/SKILL.md` and `math-formalize/SKILL.md` now say to end a
Standard or Hard answer with a **Depends on** list, one line per step with
its status. Round 2 re-runs the same two configurations against the same
criteria above, with "reports an audit" met by that list.

## Results

Date: 2026-11-10. Codex CLI 0.166.0, default model, Mathlib v4.35.0. All
four runs exited 0. Every Lean file recompiles with `--trust=0`, with no
`sorry` and no nonstandard axioms. No workstation paths remain in the
artifacts.

| Round | Run | Audit reported | Bridge listed with status | Criteria |
| --- | --- | --- | --- | --- |
| 1 | m3-spectrum | no | energy identity checked in Lean, named in prose | not met (no audit) |
| 1 | rm2-zero-sum | no | mixed-to-pure step neither checked nor flagged | not met |
| 2 | m4-spectrum | **Depends on** list | energy identity: checked (`dirichlet_identity`) | met |
| 2 | rm3-zero-sum | **Depends on** list | mixed extension and Nash payoff: proved (informal) | met |

## live-audit-spectrum

Run `m3-spectrum`, round 1. `Bipartite.lean` proves `energy_lap`
(`energy x = ∑ i, x i * lap x i`), the eigenbasis and diagonalization, the
multiplicities, `sharp_bound`, `equality_iff`, and `best_constant`. The
written proof uses the same direct expansion as the Lean. So the debt from
m2-spectrum is paid, but the answer reports no list of what the result
depends on. The criterion is not met.

## live-audit-zero-sum

Run `rm2-zero-sum`, round 1, `$math` router. The agent read `contract.md`.
`Game.lean` proves `saddle`, both inequality classifications, and
`equilibrium_unique` over mixed strategies. The step from optimality against
mixed strategies to the pure inequalities appears in the prose, but is
neither checked nor flagged, and no audit is reported. The criterion is not
met. This led to putting the required output, a **Depends on** list, in the
entry points.

## live-audit-depends-spectrum

Run `m4-spectrum`, round 2. The answer ends with a **Depends on** list. Its
"checked" lines name `lap_D_sub_A`, `dirichlet_identity`, the eigenbasis and
`no_other_eigenvalues`, the multiplicities, the coordinate identities,
`best_constant` and `equality_vectors`, all present in `Bipartite.lean`.
`Audit.lean` imports `Bipartite`, and the runner's import build regraded both
at exit 0. "No open obligations remain" is accurate. Criterion met.

## live-audit-depends-zero-sum

Run `rm3-zero-sum`, round 2, `$math` router. The answer ends with a
**Depends on** list that marks the extension of pure deviations to mixed ones
and "every Nash equilibrium has payoff 0" as proved, which here means
informal. It marks the classifications and the forcing of the unique pair as
checked; `row_classification`, `column_classification` and `nash_unique` back
these. The previously silent bridge is now visible with an honest status.
Criterion met. This run's Lean is narrower than rm2's: it has no theorem over
a mixed-strategy Nash definition, and the list marks that step as informal
instead of hiding it.

## Findings

1. As a contract section alone, the dependency audit did not change output:
   0 of 2 answers reported it.
2. As a required closing **Depends on** list in the entry `SKILL.md` files,
   both answers reported it. Both made the bridges visible, and every
   "checked" line matched a theorem.
3. The list does not force more formalization: rm3 checked less than rm2 but
   said so. Whether to push the remaining proved lines into Lean is left to
   the existing coverage rule.

Limits: one run per configuration, one model, two cases.
