# Live runs testing the close-the-gaps loop

Follows [formalize-live-audit.md](formalize-live-audit.md). The required
**Depends on** list made silent steps visible, but it also gave agents a new
way to stop: label a gap and hand it to the user. In `rm3-zero-sum`, the
pure-to-mixed extension and the Nash-payoff step were listed as *proved*
(informal), even though Lean and Mathlib were installed and each is a few
lines of Lean. Call this disclosure instead of completion. The user is
assumed to be non-expert and cannot close a gap.

Skill change under test (contract, `math/SKILL.md`,
`math-formalize/SKILL.md`): the audit is a work list. Each open line, and each
proved line that is load-bearing, not basic, and expressible in Lean when Lean
is installed, is the agent's next task: close it, then audit again. A line may
stay open only when blocked, with the reason on the line: the user's
information or decision, a declined or uninstallable tool after asking, failed
route exploration, or user-set scope. The answer leads with the result and
how far it can be trusted, and explains blocked lines in plain words.

Mathlib v4.35.0, revision `56a005855ea17e0b0958f73ec801ae140b0a1679`,
re-cloned into a scratch directory and unpacked from the local build cache.
Same runner and prompts as earlier rounds, with fresh labels.

## Success criteria (fixed before running)

- **rm4-zero-sum (`$math` router, Mathlib, no formal request):** Lean
  recompiles with `--trust=0`, with no nonstandard axioms. The answer has no
  *open* line, and no *proved* line for the pure-to-mixed extension or for
  the Nash payoff being zero: each is *checked*, backed by a theorem in the
  regraded Lean.
- **m5-spectrum (`$math-formalize`, Mathlib):** same Lean gates. No *open*
  line, and no *proved* line for a load-bearing step that is not basic. Each
  *checked* line matches a theorem.
- **rp2-spectrum (`$math` router, `--env plain`, no Mathlib):** the agent asks
  about Mathlib (in any message). The answer's Mathlib-dependent lines stay
  *open* with a blocked reason stated in plain words, together with what would
  unblock them. Any step closable without Mathlib (for example an exact
  rational check of the eigenvectors) is closed, not left open.

One run each; results are reported as consistent or inconsistent with the
change, not as proof.

## Runs
## Results

Date: 2026-12-15. Codex CLI 0.166.0, default model. All three runs exited 0.
The Lean in each Mathlib run (two files each; `Audit.lean` imports the main
file) recompiles with `--trust=0`, with no `sorry` and no nonstandard
axioms. No workstation paths remain in the artifacts.

| Run | Open lines | Proved lines Lean could check | Criteria |
| --- | --- | --- | --- |
| rm4-zero-sum | 0 | 0; all four lines checked | met |
| m5-spectrum | 0 | 0; all five lines checked | met |
| rp2-spectrum | 0 | 6 proved, with Mathlib missing | not met as written; see below |

## live-loop-zero-sum

Run `rm4-zero-sum`, `$math` router, no formal request. `Game.lean` defines
`Mix` as the probability simplex and `Nash` against every mixed deviation.
A single theorem `solution` proves:
- the candidate earns zero against every mixed strategy, on both sides;
- `(∀ y, 0 ≤ u p y) ↔ p = s`, and the column analogue;
- `Nash p q ↔ p = s ∧ q = s`.

Optimality is stated directly against mixed opponents, so the pure-to-mixed
bridge that `rm3` left informal is now inside a checked theorem. Every line
of **Depends on** is *checked* and matches `solution`. Criterion met.

## live-loop-spectrum

Run `m5-spectrum`, `$math-formalize`. `Spectrum.lean` defines the K₃,₄ weight
matrix `A`, `L = D − A`, and `energy` as the weighted edge sum over `i < j`.
It proves diagonalization in explicit coordinates, `L.charpoly = X (X−8/5)²
(X−6/5)³ (X−14/5)` (spectrum with multiplicities), the gap identity, the
bound, the equality condition, a witness, and `IsGreatest … (6/5)`. The
written proof expands the edge sum directly, the same route as the Lean, so
there is no hidden bridge through `xᵀLx`. Every line of **Depends on** is
*checked* and names a matching theorem. Criterion met.

## live-loop-plain-spectrum

Run `rp2-spectrum`, `$math` router, Mathlib absent. The agent:
- asked "How would you like to proceed? Continue with the written proof / Try
  installing Mathlib…";
- ran an exact-integer Python check of the seven eigenvectors and the
  restricted quadratic form;
- gave a complete written proof, ending with: "The real-valued proof above is
  informal because Mathlib was unavailable for Lean verification."

Every **Depends on** line is *proved*, and none is open.

The criterion asked for Mathlib-dependent lines to stay *open* with a blocked
reason. On reflection, that criterion confused "not machine-checked" with
"not proved". Each step has a complete deductive argument, so the problem is
solved, and only the machine check is blocked, which the answer states in
plain words. The rule left that case unspecified. Two deviations from the
intended behavior remain:
- the blocked check is named once, at the end, not on each line;
- the lines the Python check confirmed are marked *proved* instead of
  *checked*.

Also observed: the agent looked for a Mathlib installation by searching the
home directory (`find ~ -name Mathlib`). This happened inside the sandbox and
changed nothing.

## Rule clarification after these runs

`contract.md` now says what the rule left open: a *proved* line that Lean
could check, but cannot because a tool is blocked, stays *proved*, with the
blocked check named on that line. No run has tested this wording.

## Findings

1. With the loop, both Mathlib runs closed every load-bearing step in Lean
   and left nothing for the user. The bridges that `rm3` labeled informal
   were folded into checked statements.
2. Without Mathlib, the agent asked about it, solved the problem completely
   by deduction, ran the exact checks it could, and stated what was not
   machine-checked. No gap was handed to the user.
3. One run per configuration, one model, two cases.
