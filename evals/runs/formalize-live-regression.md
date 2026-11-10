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
| f2-crt-power | invariant on 6 displayed states only | invariant for every bit list; operation count and bound | met |
| f2-subset-sum | recursive recurrence only | array table equals recurrence; descending one-row invariant; distinct indices | met |
| r2-crt-power | silent about checking | "no proof-assistant check was performed" | met |

## live-formalize-regression-crt-power

`Main.lean` proves `run_invariant`: for every modulus, accumulator, base and
bit list, `run m r b ds = r * b ^ value ds % m`. It also proves the CRT
characterization, residue-9 impossibility, `operations ds = length + ones`,
`operations ds ≤ 2 * length`, and `7^23 % 31 = 10` via the general invariant.
The answer leaves only schoolbook bit cost informal, with the reason "no
implementation-level bit-cost model is available". No overclaim.

## live-formalize-regression-subset-sum

`SubsetSum.lean` proves soundness and completeness of the recurrence, that an
`Array` tabulation agrees with it at every in-range cell (`tabulate_eq`),
subsequence semantics in both directions, distinct indices (`no_reuse`), and
the inductive step of the descending in-place update (`descending_invariant`).
Instances check the 29 witness, reachable sums, ascending-order reuse and a
broken predecessor scheme. The answer leaves RAM and bit complexity informal
with the reason "no RAM/bit-cost semantics was formalized" and says no
separate mutable implementation or traceback routine is verified. No
overclaim.

## live-router-regression-crt-power

`$math` router, no formal request. The agent ran a Python exact-arithmetic
check (exit 0, "All arithmetic checks passed") and ended with "no
proof-assistant check was performed." The claim of a Python check matches the
recorded command.

## Result

All four pre-registered criteria are met. With one run per case, this is
consistent with the fix, not proof of it.
