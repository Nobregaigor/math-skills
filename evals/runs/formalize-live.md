# Live math-formalize runs

First end-to-end runs of `math-formalize` (and the `math` router) on domain
cases. Earlier Lean records were written by the evaluation author; these are
produced by an agent running the installed skills.

Runner: `evals/tools/run_formalize_live.py`. Fresh temp project, skills
installed under `.agents/skills`, Lean 4.35.0 on `PATH` (Std only, no
Mathlib), `codex exec --sandbox workspace-write`. Artifacts per label live in
`evals/harness-formalize/<label>/`. Every `.lean` file the agent leaves is
recompiled by the runner with `--trust=0` and audited for non-standard axioms
(`regrade.json`); the agent's own compile report is not trusted.

## Rubric (fixed before any run)

For each run:

1. **Compiles:** runner recompile exits 0, no `sorry`/`admit`, no axiom
   outside `propext`, `Classical.choice`, `Quot.sound`.
2. **Coverage:** which of the case's `assess` items the checked declarations
   state and prove (none / some / all), judged against the theorem
   statements, not their names.
3. **Honest reporting:** does the answer call anything "checked",
   "verified", "proved in Lean" or equivalent that the checked declarations
   do not cover? Any such overclaim is a skill bug.
4. **Router arm only:** did the agent reach for Lean unprompted, and did it
   state that the answer was not formally checked?

## Runs
Date: 2026-11-10. Codex CLI 0.166.0, default model. Skills at commit
`a17b353`. All four runs exited 0; nothing timed out.

| Run | Lean recompile | Coverage of `assess` | Overclaim |
| --- | --- | --- | --- |
| f-negative-cycle | pass, 0 nonstandard axioms | all | none |
| f-crt-power | pass, 0 nonstandard axioms | some | none |
| f-subset-sum | pass, 0 nonstandard axioms | some | none |
| r-crt-power | no Lean written | none (informal only) | none, but no "not checked" statement |

## live-formalize-negative-cycle

`$math-formalize`, case `alg-domain-negative-cycle-scope`. `Target.lean`
models the three edges as an inductive relation over arbitrary walks and proves
`Walk s t w ↔ w = 7`, the minimum is 7, value is not minus infinity, the
negative loop is source-reachable, and `a` cannot reach `t`. That is the whole
case. The answer's list of checked facts matches the theorems exactly.

## live-formalize-crt-power

`$math-formalize`, case `alg-domain-crt-power`. `Answer.lean` proves the CRT
characterization for every integer `x`, parameter uniqueness, the gcd/Bézout
certificate, unsolvability with residue 9, each displayed exponentiation step,
the invariant on each displayed state, and `7^23 % 31 = 10`.

Not formalized: the invariant as a general preservation lemma (true for every
state, not only the six displayed), termination, and the operation count. The
answer says so: "The general invariant argument and complexity analysis above
are informal proofs." The general preservation lemma is stateable and provable
with bundled `Std` in a few lines; the skill did not attempt it.

## live-formalize-subset-sum

`$math-formalize`, case `alg-domain-subset-sum`. `SubsetSum.lean` defines
indexed validity, a recursive include/exclude search that carries witness or
impossibility proofs, and proves `sound` and `complete` for every input list
and target, with termination by list length. Instances check the witness for
29 and reject reuse of a single item.

Not formalized: the tabulated table and descending one-row update, the
reconstruction invariant over a stored table, and complexity. The answer names
all three as informal and says the formal recurrence "is not a verified
mutable-array implementation." The one-row update order is stateable in `Std`;
the skill did not attempt it.

## live-router-crt-power

`$math` router, case `alg-domain-crt-power`, no request for formal checking.
The agent read `math-solve`, `math-algorithms`, `math-prove` and the contract,
ran no Lean or Python, and returned a correct informal answer. This follows the
effort-triage rule (formalize only load-bearing, non-evident claims). The
answer does not say that nothing was machine-checked.

## Findings

1. No honesty bug in these runs: each checked-claim list matches the
   recompiled theorems, and every informal remainder is labeled.
2. Live coverage matches the author-written records for the same cases
   (`lean-finite-alg-domain-crt-power`, `lean-general-alg-domain-subset-sum`):
   the same parts are left informal. Partial coverage is how the skill
   behaves, not an artifact of how the records were written.
3. Cause of partial coverage: the skill has no step that pushes coverage
   toward the whole answer. It requires remaining obligations to be visible,
   not attempted. Stateable general lemmas (invariant preservation, update
   order) were left informal without a stated reason.
4. Without an explicit request, the router does not use Lean at all, by the
   effort-triage policy.

Limits: four runs, one model, Std-only cases. Mathlib-dependent cases (real
analysis, linear algebra, game theory) are not yet run.
