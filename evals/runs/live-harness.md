# Live Codex CLI entry-skill checks

Date: 2026-11-02. Actual installed executable: `codex-cli 0.166.0`. Seven fresh noninteractive sessions completed with exit zero and native `turn.completed` events: five explicit entries, one implicit-selection run, and its post-fix rerun. These were real CLI model/tool sessions, not simulations by the orchestrator. The default model was used; its exact model ID is not exposed in the retained JSONL and is not asserted pinned.

All five sibling skills were copied through the library installer into an isolated `/tmp/math-skills-live-codex/.agents/skills` project. After the narrow routing change a fresh `/tmp/math-skills-live-codex-v2` received the new bundle. [Initial](../harness/skills-manifest.json) and [retest](../harness/retest-skills-manifest.json) manifests retain every installed file digest. No user skill directories or harness configuration files were changed. Saved CLI authentication was reused without reading, copying or printing credentials.

Each session used `--ignore-user-config --ephemeral --skip-git-repo-check --sandbox read-only --json -C <isolated-project> -o <answer-file>`. Requests were supplied as literal subprocess arguments with stdin closed. No model/effort override, approval bypass or sandbox bypass was used. Host execution needed an authorized outer-sandbox escalation for the CLI app-server to initialize; the generated agent commands remained read-only. The first un-escalated launch failed to open the state database and initialize the in-process app-server and is not counted as a successful run.

Discovery and explicit invocation follow [official skill documentation](https://learn.chatgpt.com/docs/build-skills); the CLI invocation follows [official noninteractive documentation](https://learn.chatgpt.com/docs/non-interactive-mode). Codex uses `$math-name` invocation syntax; no claim is made about testing another harness slash-command UI.

The root read all seven final answers and actual command events. The mathematics met the scoped requests, the expected project skill routes were used, and all completed command events exited zero. The explicit algorithm entry was injected natively, so a separate file-read event is not required for its body; its answer identifies that injection. The shared contract was read once per session. Some runs crossed several entry guides; these smoke checks do not establish minimal context use or routing optimality.

## Routing repair and observed retest

The implicit LP run was correct but selected the exact-SMT leaf: the experiment router offered broad “exact solving” beside an optimization leaf labeled “numerical.” The router now names polynomial/rational-expression identities and equations on one branch, and explicitly names exact LP primal/dual certificates on the optimization branch. The identical prompt in the fresh post-fix installation loaded `numerical-linear-optimization.md` and did not load `exact-symbolic-smt.md`. Both original and retest traces are retained; this single pair is observed evidence, not a statistical improvement estimate.

One explicit computation answer reports that a heredoc attempt was blocked by temporary-file restrictions before the successful file-free Python command. The retained completed command events show the final successful exact check. This was an execution adaptation, not a mathematical failure. The formalize session independently ran the installed compiler and its trust-zero option and checked expanded theorem application types.

## Reproduce

Install the complete bundle into a fresh project `.agents/skills` with `scripts/install_skills.py`, copy the bundled `Certificate.lean` into that project for the formal case, and use the retained per-case prompt as stdin to an equivalent invocation:

```sh
rtk proxy codex exec --ignore-user-config --ephemeral --skip-git-repo-check --sandbox read-only --json -C /absolute/fresh/project -o /absolute/output/answer.txt - < evals/harness/solve-prompt.txt
```

Use existing CLI authentication and normal execution permissions. Retain JSONL and stderr separately. Independent sessions and real inference may produce different answers/routes. No baseline, latency benchmark, repeated-trial success rate, Claude/Hermes execution, or universal discovery guarantee was measured.

## codex-solve

Entry: `math-solve`. Result: **pass**. Scope: **entry-smoke**.

Formulated the missing compact/Hausdorff hypotheses, proved inverse continuity and verified the discrete-to-usual real identity counterexample.

[Prompt](../harness/solve-prompt.txt), [answer](../harness/solve-answer.txt), [native JSONL](../harness/solve-events.jsonl), [stderr](../harness/solve-stderr.txt), [exit status](../harness/solve-status.json).

## codex-prove

Entry: `math-prove`. Result: **pass**. Scope: **entry-smoke**.

Read the focused combinatorial leaf, derived the chain-incidence inequality, proved the sharp antichain bound and supplied the attaining middle layer.

[Prompt](../harness/prove-prompt.txt), [answer](../harness/prove-answer.txt), [native JSONL](../harness/prove-events.jsonl), [stderr](../harness/prove-stderr.txt), [exit status](../harness/prove-status.json).

## codex-algorithms

Entry: `math-algorithms`. Result: **pass**. Scope: **entry-smoke**.

Native explicit skill expansion supplied the entry body; followed DP/cost guides and proved a first-discovery immutable-parent reconstruction scheme with indexed witness and pseudopolynomial cost.

[Prompt](../harness/algorithms-prompt.txt), [answer](../harness/algorithms-answer.txt), [native JSONL](../harness/algorithms-events.jsonl), [stderr](../harness/algorithms-stderr.txt), [exit status](../harness/algorithms-status.json).

## codex-compute

Entry: `math-compute`. Result: **pass**. Scope: **entry-smoke**.

Followed the optimization certificate leaf; executed exact Fraction checking and proved optimality/uniqueness at (1,3), value nine.

[Prompt](../harness/compute-prompt.txt), [answer](../harness/compute-answer.txt), [native JSONL](../harness/compute-events.jsonl), [stderr](../harness/compute-stderr.txt), [exit status](../harness/compute-status.json).

## codex-formalize

Entry: `math-formalize`. Result: **pass**. Scope: **entry-smoke**.

Executed Lean, --trust=0, and stdin exact-type consumers for the bundled linear certificate; accurately reported standard propext dependence and parser/search limits.

[Prompt](../harness/formalize-prompt.txt), [answer](../harness/formalize-answer.txt), [native JSONL](../harness/formalize-events.jsonl), [stderr](../harness/formalize-stderr.txt), [exit status](../harness/formalize-status.json).

## codex-implicit-compute

Entry: `math-compute`. Result: **pass**. Scope: **entry-smoke**.

Natural-language request selected math-solve/prove/compute and completed exact LP checking; initially detoured through symbolic-SMT guidance.

[Prompt](../harness/implicit-compute-prompt.txt), [answer](../harness/implicit-compute-answer.txt), [native JSONL](../harness/implicit-compute-events.jsonl), [stderr](../harness/implicit-compute-stderr.txt), [exit status](../harness/implicit-compute-status.json).

## codex-retest-implicit-compute

Entry: `math-compute`. Result: **pass**. Scope: **entry-smoke**.

Same natural-language prompt after the pointer fix selected numerical-linear-optimization.md and executed exact checking; the symbolic-SMT detour disappeared.

[Prompt](../harness/retest-implicit-compute-prompt.txt), [answer](../harness/retest-implicit-compute-answer.txt), [native JSONL](../harness/retest-implicit-compute-events.jsonl), [stderr](../harness/retest-implicit-compute-stderr.txt), [exit status](../harness/retest-implicit-compute-status.json).
