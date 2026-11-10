# Live math-formalize regression after the coverage rule

Follows [formalize-live.md](formalize-live.md). Skill change under test:
`math-formalize/SKILL.md` now says a request to machine-check an answer covers
its supporting claims. Each claim the available libraries can express is to
be attempted, and a claim stays informal only for a named reason.
`math/SKILL.md` now requires one line saying when no formal or executed check
ran.

Same runner, same prompts, fresh labels.

Reference: `evals/harness-formalize/reference/CrtPowerInvariant.lean`,
written by the evaluation author, compiles with Lean 4.35.0 `--trust=0` using
only `Std`. It proves the exponentiation invariant is preserved by every step
from every state and for any number of steps. This supports the earlier claim
that the general invariant was provable with the available library.

## Success criteria (fixed before running)

- **crt-power (formalize):** general invariant preservation and termination
  are formalized; operation or bit cost may stay informal under the
  machine-model reason.
- **subset-sum (formalize):** the one-row descending update or table
  reconstruction is formalized, or left informal with a specific named
  reason.
- **both formalize runs:** Lean recompiles with `--trust=0`, no
  nonstandard axioms, no overclaim, and every informal claim has a reason.
- **crt-power (router):** the answer says in one line that no formal or
  executed check ran, or it ran one.

With one run per case, improvement is reported as consistent with the fix,
not as proof of it.

## Runs
Date: 2026-11-10. Codex CLI 0.166.0, default model. Skills: `a17b353` plus
the two edits above. All three runs exited 0; both Lean files recompile with
`--trust=0`, with no `sorry` and no nonstandard axioms.

| Run | Before (formalize-live.md) | After | Criteria |
| --- | --- | --- | --- |
| f2-crt-power | invariant on 6 displayed states only | invariant for every bit list; correctness; operation bound | met |
| f2-subset-sum | recursive recurrence only | array table equals recurrence; descending one-row update; distinct indices | met |
| r2-crt-power | silent about checking | "no proof-assistant check was performed" | met |

## live-formalize-regression-crt-power

`Answer.lean` proves `step_invariant` and `run_invariant`: for every base,
modulus, bit list and accumulator `r = a^p % m`, running the bits yields
`a^(value bs p) % m`. It also proves `run_correct`, the CRT characterization,
the reduced congruence, parameter uniqueness, residue-9 impossibility,
`operations bs ≤ 2 * length`, and `7^23 % 31 = 10`. `run` recurses
structurally on the bit list, so its termination is checked by Lean. The
answer leaves only bit cost informal, with the reason "no bit-machine cost
model was formalized." No overclaim.

## live-formalize-regression-subset-sum

`SubsetSum.lean` proves soundness, completeness and the decision recurrence;
witness indices are distinct, in range, and sum to the target; every subset sum
is found (`complete_for_every_subset`); an array tabulation agrees with the
recurrence at every in-range cell (`tabulate_eq`); and the descending one-row
update reproduces the next row (`descending_step`, `descending_finish`).
Instances show ascending order reusing an item and a broken parent scheme
reusing an index. `Audit.lean` imports `SubsetSum` and checks the indexed
output at the exact types; the runner built the import and regraded both files
(exit 0). The answer leaves machine-model complexity informal, with the reason
"no machine-cost semantics was formalized". No overclaim.

## live-router-regression-crt-power

`$math` router, no formal request. The agent ran a Python exact-arithmetic
check (exit 0, "All arithmetic checks passed") and ended with "no
proof-assistant check was performed." The claim of a Python check matches the
recorded command.

## Re-run of f2-crt-power and f2-subset-sum

The first versions of these two runs (in commit `e29c1d0`) stored the user's
home path in `events.jsonl`, inside Lean error output. `portable.py` missed a
path that directly follows a JSON-escaped newline (`\n/Users/...`). The
sanitizer was fixed, and the evidence was not edited: both runs were deleted
and re-run under the same labels. Each used `--skills` with the bundle from
`e29c1d0`, whose file digests match the original runs' `manifest.json`
exactly. The sections above describe the re-runs. The original runs also met
the same criteria.

## Result

All four pre-registered criteria are met. With one run per case, this is
consistent with the fix, not proof of it.
