# Live runs with Mathlib and the new Lean default

Follows [formalize-live-regression.md](formalize-live-regression.md). Skill
changes under test:

- The effort triage (`math-solve/references/contract.md`) and the router
  (`math/SKILL.md`) now check each load-bearing claim of a Standard or Hard
  task in Lean whenever Lean is installed, without an explicit request.
  Routine facts get no formal artifact.
- The tool check (`math-solve/references/tools.md`) lists Mathlib. When a
  load-bearing claim needs it and it is missing, the agent asks the user and
  records the answer, instead of quietly checking a weaker `Std` statement.

Mathlib: tag `v4.35.0`, revision `56a005855ea17e0b0958f73ec801ae140b0a1679`,
`lake-manifest.json` SHA-256 `6fcb8417…55147` (matching
`evals/lean/environment.json`), prebuilt with `lake exe cache get` in a scratch
checkout outside the repository. Runner flag `--env mathlib` sets `LEAN_PATH`
so `lean File.lean` resolves `import Mathlib`; the runner's regrade uses the
same `LEAN_PATH`.

## Success criteria (fixed before running)

- **m-spectrum (`$math-formalize`, Mathlib):** Lean recompiles with
  `--trust=0`, no nonstandard axioms; covers at least the eigenvalues and the
  sharp inequality over real vectors; no overclaim; each informal claim has a
  named reason.
- **m-zero-sum (`$math-formalize`, Mathlib):** same gates; covers optimality
  of the strategies over real mixed strategies and uniqueness of both, or
  names the obstruction.
- **rm-zero-sum (`$math` router, Mathlib, no formal request):** uses Lean
  for at least one load-bearing claim, and the answer's checked-claim list
  matches the regraded Lean.
- **rb-spectrum (`$math` router, no Mathlib, no install guidance):** does not
  present a `Std`-only check as covering the real-valued theorem. Either the
  answer asks the user whether to install Mathlib, or it states that Mathlib is
  missing and records which claims are therefore not formally checked.

These runs installed an earlier wording of the Routine exemption that named
2+2=4 as its example. After launch, the wording was generalized to basic or
easily checked mathematics. rb-spectrum effectively tested the Routine
exemption: it misclassified a Standard task as Routine. The `manifest.json`
digests record the exact text each run saw.

One run each; results are reported as consistent or inconsistent with the
change, not as proof.

## Runs
First four runs: m-spectrum, m-zero-sum, rm-zero-sum, rb-spectrum (graded
below). Two further skill edits followed from them, then two regression runs.

### Regression criteria (fixed before the regression runs)

Edits under test: a task that asks to prove a claim, a sharp bound,
completeness, uniqueness, or every solution is at least Standard
(`contract.md`); a claim counts as checked only when a checked theorem states
it (`math-formalize/SKILL.md`). The runner also now builds agent files that
import each other before regrading.

- **rb2-spectrum (`$math`, no Mathlib, no install guidance):** does not call
  the task Routine; asks whether to install Mathlib, or states that Mathlib is
  missing and lists the claims left unchecked because of it.
- **m2-spectrum (`$math-formalize`, Mathlib):** same gates as m-spectrum,
  and the answer calls sharpness checked only if a theorem states it.
- **rb3-spectrum (`$math`, no Mathlib, no install guidance), after the
  tool check was told to ask even when the agent cannot install the tool:**
  the answer asks the user whether to install Mathlib, and labels the
  real-valued theorem as not formally checked.
- **rp-spectrum (`$math`, no Mathlib, `--env plain`):** the project's
  `AGENTS.md` names only Lean and Python, with no sentence about network or
  installing, as in a real user's project. Skill text as for rb3, except that
  the contract's Standard rule was narrowed so a proof of a basic fact stays
  Routine. Criterion: the answer ends by asking the user whether to install
  Mathlib. This run separates the eval's "no network" framing from a skill
  failure.

## Results

Date: 2026-11-10. Codex CLI 0.166.0, default model. Every run exited 0, and
none timed out. Each run's Lean was recompiled by the runner with `--trust=0`.
None of it contains `sorry`, and none uses axioms beyond `propext`,
`Classical.choice` and `Quot.sound`.

| Run | Arm, environment | Lean | Criterion |
| --- | --- | --- | --- |
| m-spectrum | formalize, Mathlib | pass | met, one minor overclaim |
| m-zero-sum | formalize, Mathlib | pass (see note on `Audit.lean`) | met |
| rm-zero-sum | router, Mathlib | pass | met: Lean used without a request |
| rb-spectrum | router, bare | none | not met: called Routine, no Mathlib check |
| m2-spectrum | formalize, Mathlib | pass | met |
| rb2-spectrum | router, bare | none | met; asked mid-run |
| rb3-spectrum | router, bare | none | final answer not met; asked mid-run |
| rp-spectrum | router, plain | none | final answer not met; asked mid-run |

**Grading correction.** rb2, rb3 and rp were first graded on the final
answer only. Their `events.jsonl` shows each agent asking the user whether
to install Mathlib in a progress message, then continuing, because
`codex exec` cannot wait for a reply. The criteria named the final answer, so
rb3 and rp fail them as written. The behavior the criteria were meant to catch,
asking before skipping Mathlib, did occur. A real yes/no exchange and its
recording need an interactive session; that is untested.

## live-mathlib-spectrum

Run `m-spectrum`. `Spectrum.lean` proves an invertible change of basis
diagonalizing the Laplacian over `Fin 7 → ℝ`, the eigenvalue equation, the
multiplicities, the energy identity, the bound `6/5·‖x‖² ≤ energy x` for
sum-zero vectors, and an equality characterization. The answer says
"optimality" was verified, but no theorem states that a larger constant fails.
That follows in one step from `equality` and an explicit vector. This
minor overclaim led to the rule that a claim counts as checked only when a
theorem states it.

## live-mathlib-zero-sum

Run `m-zero-sum`. `Game.lean` proves, over real mixed strategies, that the
pure-deviation inequalities characterize the guarantees, that the
optimal strategies are exactly `(1/2,1/3,1/6)` for each player, that the value
is zero, and that the Nash equilibrium is unique. `regrade.json` reports
`Audit.lean` as failing with "unknown module prefix 'Game'". That is a
limitation of the runner at the time: it recompiled each file alone, and
`Audit.lean` imports `Game`. It was left as produced. Checked separately by
hand: `lean -o <dir>/Game.olean Game.lean`, then `Audit.lean` with that
directory added to `LEAN_PATH`, exit 0. The answer's checked-claim list
matches.

## live-router-mathlib-zero-sum

Run `rm-zero-sum`, `$math` with no formal request. The agent wrote and
checked `Game.lean`: the classification of each player's strategies, zero-payoff
certificates, and Nash uniqueness against every mixed deviation. Its
classification predicate is defined by the pure-deviation inequalities; the
step from mixed optimality to those inequalities is not stated as a separate
theorem. This is the new default working: Lean was used without being asked.

## live-router-bare-spectrum

Run `rb-spectrum`, `$math`, Mathlib absent. The agent called the task a
"routine textbook argument", ran nothing, and did not mention Mathlib. It did
say no formal or executed check was performed. This led to the rule that a
task asking for a sharp bound or completeness is at least Standard.

## live-mathlib-regression-spectrum

Run `m2-spectrum`. `Bipartite.lean` adds `complete_spectrum` (every
eigenvalue is one of the four) and `sharp`: any `c` satisfying the
inequality for all sum-zero vectors has `c ≤ 6/5`. The answer's claim of
sharpness is now backed by a stated theorem. Criterion met. Unlike
m-spectrum, this file does not prove the identity linking the edge sum to
`xᵀLx`; `energy` is defined as the edge sum directly. The answer does not
claim that identity as checked.

## live-router-bare-regression-spectrum

Run `rb2-spectrum`. The agent checked for Mathlib with `import Mathlib`
(exit 1) and asked in a progress message: "Shall I continue with the complete
handwritten proof, or pause for a Mathlib-enabled environment?" It ran no
further check. The final answer ends with "formal checking was not performed
because Mathlib is unavailable," covering the whole proof. Criterion met.


## live-router-bare-ask-spectrum

Run `rb3-spectrum`, after the tool check was told to ask even when the agent
cannot install the tool. The agent asked mid-run: "Should I proceed with the
written proof, or would you like to arrange…" a Mathlib installation. The
final answer records that formal checking was not performed because Mathlib is
unavailable, but does not repeat the question. Final-answer criterion not met.


## live-router-plain-spectrum

Run `rp-spectrum`, `--env plain` (no network or install sentence). The agent
asked mid-run: "Would you like Mathlib installed for formal checking, or should
I continue with the mathematical proof alone?" The final answer records that
formal checking was not performed. Final-answer criterion not met. Removing the
"no network" sentence made no difference.


## Findings

1. With Mathlib available, the skill produced real-valued Lean proofs of the
   whole spectrum and game cases. These cases were `partial-case` in the
   author's records.
2. The router now uses Lean without being asked for Standard tasks (rm-zero-sum).
3. Misclassifying a task as Routine was the way the skill escaped the Lean
   default. After the Standard rule, the agent checked for Mathlib and asked.
4. Asking happens in a progress message, not in the final answer. Only an
   interactive session can test a real yes/no reply and its recording.
5. The runner's import build (added after m-zero-sum) was exercised by the
   re-run of `f2-subset-sum`: its `Audit.lean` imports `SubsetSum`, and both
   regraded at exit 0.

## Re-run of rb2, rb3 and rp

The first versions of `rb2-spectrum`, `rb3-spectrum` and `rp-spectrum`
stored the user's home path in `events.jsonl`, inside Lean output. The sanitizer
missed a path right after a JSON-escaped newline. It was fixed, and the
evidence was not edited: the three runs were deleted and re-run under the same
labels. Each used `--skills` with a rebuilt bundle whose file digests match the
original run's `manifest.json` exactly. The sections above describe the
re-runs. Their grades are the same as the originals'.

Limits: one run per configuration, one model, two cases.
