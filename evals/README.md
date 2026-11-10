# Behavioral evaluation

[cases.json](cases/cases.json) contains reusable prompts and assessment criteria.
They test mathematical behavior, not matching headings or preferred wording.
Some ask for false conclusions deliberately: preserving the real assumptions
and returning a valid refutation is the correct behavior in those cases.

## Run a case

Give an independent agent only the prompt, named entry, and minimum raw
artifacts needed. It can follow linked guides as the task requires. Keep
the assessment criteria and previous responses out of its task context.
Use an isolated temporary workspace and the host's existing permissions.

Assess the mathematical result, evidence, statement correspondence, and actual
tool use. For routing, record which files were loaded and whether the agent
reloaded shared material, enumerated unrelated branches, or lost the original
target when crossing a link. A route need not match one fixed path if the
selected evidence justifies it.

Record artifact paths or portable copies, commands, tool versions, checking
outcomes, and unavailable checks. For code or formal artifacts, execute the
relevant checks. Assess an informal proof by its actual deductions.

The initial [results](runs/results-2026-11-02.md) cover ten scenarios, including
three follow-up checks. They do not establish a success rate, improvement over a baseline,
or automatic discovery in a live harness. Cases not run are marked explicitly.

For comparative evaluation, hold the requests and resources fixed, run with
and without the skills, and assess outputs independently. Include fresh tasks,
valid difficult claims, ambiguous inputs, and unfamiliar domain obligations
before drawing conclusions about general usefulness.

The structural suite under `tests/` checks packaging invariants and installation
behavior. It does not run models or grade mathematical outputs.

## Expanded domain cases

The four mathematical-domain case files contain 47 prepared problems for the 41 focused
domain leaves. Most request positive proofs or constructions: normalization,
derived cyclic groups, uniform estimates, weak PDE solutions, graph certificates,
exact numerical constructions, and foundational maps. Assessment criteria are
separate from the prompts.

[domain-results.json](results/domain-results.json) records those 47 response assessments
and separately identified software assessments described below.
Each is bound to an exact case heading in a dedicated `runs/` artifact and its
SHA-256. All 47 prepared domain cases have now been run and reviewed. These are acceptance checks, not a
held-out benchmark or measurement of improvement. Some tasks resemble the guides'
worked examples; the run records identify that limitation.

Read the [expanded report](runs/expanded-results-2026-11-02.md) and actual records
for mathematical arguments, tools invoked, route observations, and unavailable
checks. The original verdicts were assessed deductively; selected finite
calculations used exact standard-library arithmetic. Supplemental Lean and live
harness records are kept separately below, preserving those original artifacts.

`check_domain_examples.py` executes 11 suites of finite oracles, including
exhaustive small CRT comparisons, DP versus enumeration, flow/cut and LP
certificates, homology, cyclic kernels, FEM energy, OLS, conditional expectation,
Fox colorings, and review counterexamples. These support those computations,
rather than general agent ability.

```bash
python3 evals/tools/check_domain_examples.py
python3 scripts/build_coverage.py --check
```

Regenerate matrices after deliberately editing coverage or assessed results:

```bash
python3 scripts/build_coverage.py
```

Verify source identities against the three supplied downloaded snapshots:

```bash
python3 scripts/build_coverage.py --check --sources-root /path/to/downloads
```

The command checks source ownership and digest evidence and binds result
artifacts to cases. It cannot decide whether a mathematical proof is correct.
Assess the response against its criteria before recording a passing result
or refreshing a changed run artifact's digest.

## Lean and live harness evidence

[verification-results.json](results/verification-results.json) retains 22 scoped Lean
records covering 19 case IDs, nine completed Codex CLI runs, and one concrete
runtime-integration record. The software additions are scoped separately in
[execution evidence](runs/code-execution.md). Each record binds
its report, proof source or native event trace, relevant output, and environment
identity to SHA-256 digests. The coverage generator rejects changed evidence,
unknown case IDs, invalid scope, failed exits presented as passes, and live
passes without a native completed-turn event. These are integrity checks, not
automated mathematical grading.

[Lean results](runs/lean-checks.md) give exact scope, remaining obligations and
reproduction commands. Three files were independently recompiled with
Lean 4.35.0 `--trust=0`, including the pinned Mathlib v4.35.0 dependency closure.
The 83 declaration audits report only standard axioms or none. Full theorem
proofs, finite certificates and intermediate lemmas are identified separately;
partial checks do not upgrade an entire domain case to formal completion.
Twenty-nine cases have no supplemental Lean record.

[Live results](runs/live-harness.md) retain prompts, answers, native JSONL,
stderr, exit codes, and installed bundle digests. Five explicit entry runs and
one natural-language selection run passed. A clarified exact-LP routing pointer
was then tested with the identical natural-language prompt in a fresh install;
the observed symbolic-SMT detour disappeared. These tests use the actual Codex
CLI and read-only agent sandboxes. Other harnesses, repeated-trial reliability,
model comparisons and general domain success rates remain untested.

[Live formalize runs](runs/formalize-live.md) are the first in which an agent
running `math-formalize` wrote the Lean itself. The runner recompiles every
agent file with `--trust=0` and audits its axioms. In those runs the stated
coverage matched the Lean, but stateable general lemmas were left informal.
After a coverage rule was added, a [regression](runs/formalize-live-regression.md)
proved those lemmas. [Mathlib runs](runs/formalize-live-mathlib.md) proved the
zero-sum-game case in full over the reals, and nearly all of the spectral-graph
case. They also test
the router's Lean default and its Mathlib question. Five runs were re-run,
not edited, after a sanitizer bug left a home path in their logs. Each runs
once with one model.

## Software connection cases

[domain-code.json](cases/domain-code.json) adds 12 original software cases, using the
existing case/result schema and integrity checks. They cover the four math-code
methods and all five connection approaches, including early design, overflow,
incomplete specifications, certificates bound to the wrong input, cache keys,
setup costs, retained memory, numerical reassociation, unsupported translation,
verified-core wrappers, and stale evidence. These are cross-language reasoning
scenarios, not tested language translators or source-verification adapters.

An independent subagent received only four prompts, the entry path, and basic
execution instructions, without assessment criteria or prior answers. Its
[retained responses](runs/code-forward.md) cover exploration, verification,
debugging, and optimization. The parent assessed those responses against their
criteria and recorded four passes in [domain-results.json](results/domain-results.json),
bound to the retained response bytes. A second independent subagent received
only the eight remaining prompts and relevant entry, without assessment criteria
or earlier responses. Its [retained responses](runs/code-remaining.md) were
assessed against their criteria and all eight passed. All twelve software cases
now have assessed responses. The
[coverage matrix](../docs/coverage/domain-coverage.md#software-connection-evaluations)
lists each status separately. These are two agent sessions containing multiple
cases, not twelve isolated trials or a comparative benchmark.

`tests/test_code_examples.py` replays six finite diagnostics: modular overflow,
order without multiplicity, mismatched certificate inputs, cache key behavior,
index construction break-even, and binary64 reassociation. They check those
examples, not general correctness or the agent's behavior. Run them as part of:

```bash
python3 -m unittest discover -s tests -v
python3 scripts/validate_skills.py
python3 scripts/build_coverage.py --check
```

The suite also checks installation of all seven siblings and Codex invocation policies, cyclic navigation,
unreachable resources, and evidence validation for the new entry. The separate
[execution report](runs/code-execution.md) now adds explicit and implicit CLI
selection, a checked Lean scalar-certificate theorem, Python/Rust/C++/TypeScript
adapter execution, and a measured scan/index tradeoff. Earlier live-harness and
Lean records retain their original scope. The new evidence does not establish a
universal source translator, production correctness, repeated-trial reliability,
or measured improvement from using the skill.

## Cross-skill navigation cases

[domain-navigation.json](cases/domain-navigation.json) adds six cases starting inside
methods from all six entries. They exercise formulation to design exploration,
proof to implementation coverage, cost analysis to runtime claims, computation
to debugging, non-Lean checking to interface verification, and software
optimization to a mathematical lemma and back.

An independent subagent received the six requests and starting method paths,
without assessment criteria, prior responses, or tests. Its
[retained responses](runs/graph-forward.md) include reported loaded paths,
handoff obligations, returned evidence, and limitations. Parent deductive
assessment found all six responses satisfy their criteria; the records in
[domain-results.json](results/domain-results.json) bind those verdicts to the response
bytes. The [navigation matrix](../docs/coverage/domain-coverage.md#cross-skill-navigation-evaluations)
keeps these results separate from the original software and mathematical cases.

These are six case responses in one independent agent session, not six isolated
harness runs. Loaded-path records are agent-reported rather than retained native
file-access traces. No production code, prover, or benchmark was executed for
these cases; supplied proof and execution facts remain premises. They establish
observed navigation and reasoning in these requests, not automatic discovery or
repeated-trial reliability. The eight originally unrun software cases were
subsequently assessed separately; see the software section above.

`tests/test_library.py` additionally checks all entry-to-entry paths without
shared support hubs and direct routes at selected obligation boundaries, using
the validator's Markdown parser. `tests/test_coverage.py` checks that unrun
navigation cases remain distinct from software result evidence.

## Reproduce software execution checks

Use the existing tools on the host; these runners install nothing:

```bash
python3 evals/tools/run_code_harness.py --mode explicit --label explicit-new
python3 evals/tools/run_code_harness.py --mode implicit --label implicit-new
python3 evals/tools/run_code_runtime.py --lean /path/to/lean --output /tmp/code-runtime-new.json
```

The CLI runner installs the complete sibling skill bundle into a fresh temporary project
and retains the prompt, native trace, answer, status, and installed manifest.
It uses existing authentication and a read-only agent sandbox. Ordinary host
approval can be needed for CLI initialization; the initial restricted failure
is retained and excluded from completed-run counts.

The runtime runner compiles Rust and C++ fixtures, executes Python and TypeScript
(Node native type stripping), and checks their integer candidates through the
Lean scalar core. It audits the checker with `--trust=0`, rejects wrong-instance
and malformed inputs, and measures two integer-membership workloads with index
construction included. Raw timing samples, separate `tracemalloc` peaks, tool
versions, exact commands, expected rejection codes, and source/runner hashes
are retained in [code-runtime-results.json](results/code-runtime-results.json).

[Execution details and limits](runs/code-execution.md) distinguish parsed-value
proofs, tested adapters, and measured workloads. TypeScript was executed without
static type checking. No source-to-Lean translator was installed or run. These
concrete adapters exercise the certificate and verified-core connection; they
are not general language adapters for arbitrary programs. Resource measurements
are local and do not establish a global optimum or skill-effectiveness gain.

Runtime evidence uses `fixture-integration` scope. The coverage validator checks
its digest-bound execution log, expected versus actual exits, and source
identities; unit tests ensure expected rejection is not confused with failed
execution and a changed source identity cannot retain passing evidence.

## Path redaction

On 2026-11-10, workstation paths in the retained Codex transcripts, run
reports, and the preliminary runtime log were rewritten: the repository root
became `$REPO`, the home directory `~`, and temporary directories `$TMPDIR`.
Nothing else in those files changed, and their recorded digests now bind the
redacted bytes. The final runtime log and the Lean guide report were re-run
instead. New runs apply the same rewrite through `evals/tools/portable.py`.

The same day, the loose files here moved into `cases/`, `results/`, and
`tools/`; ledger keys follow the moves and the final runtime log was re-run
from the new runner location. The two `codex-code-*` harness records no longer
bind `run_code_harness.py`: the runner changed after those transcripts were
recorded, and its original bytes remain in git history.
