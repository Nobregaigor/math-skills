# math-code execution and discovery evidence

Date: 2026-11-02. This report adds actual execution evidence to the earlier
reasoning-only responses. Original reports and failed attempts remain retained.
All twelve software case responses have now been assessed; see
[remaining responses](code-remaining.md) and [results](../results/domain-results.json).

## codex-code-explicit

Result: **pass**, scope: **entry-smoke**. A fresh isolated project received all
six sibling skills through the installer. The prompt explicitly invoked
`$math-code`. Native events show the relevant verification/correspondence and
program-semantics guides, inspection of the typed wrapper, and a successful
Node counterexample. The final answer rejects the overbroad API guarantee and
preserves the model/source and wrapper obligations. One `rtk files` command
failed with exit 127; the agent recovered with `rg --files`. This is a passing
completed session, not a claim that every attempted command succeeded.

[Prompt](../harness-code/explicit-prompt.txt),
[answer](../harness-code/explicit-answer.txt),
[native events](../harness-code/explicit-events.jsonl),
[stderr](../harness-code/explicit-stderr.txt),
[status and exact command](../harness-code/explicit-status.json),
[installed-file manifest](../harness-code/explicit-manifest.json).

## codex-code-implicit

Result: **pass**, scope: **entry-smoke**. The same natural-language task was run
in another fresh project, without a skill name or skill path in the prompt or
project instructions. Native events explicitly show reading
`.agents/skills/math-code/SKILL.md`, then its verification, correspondence,
shared-contract, and program-semantics guidance. The agent ran Node on the
safe-integer counterexample and returned the correct scope analysis. This is
observed implicit selection in one session, not a discovery success-rate estimate.

[Prompt](../harness-code/implicit-prompt.txt),
[answer](../harness-code/implicit-answer.txt),
[native events](../harness-code/implicit-events.jsonl),
[stderr](../harness-code/implicit-stderr.txt),
[status and exact command](../harness-code/implicit-status.json),
[installed-file manifest](../harness-code/implicit-manifest.json).

Both sessions used Codex CLI 0.166.0, default model/settings, ephemeral sessions,
ignored user configuration, and a read-only agent sandbox. No model identity is
asserted pinned. Existing authentication was reused without reading/copying its
contents. The first outer-sandbox attempt failed to initialize the state database
and app-server; its [status](../harness-code/explicit-attempt-status.json),
[stderr](../harness-code/explicit-attempt-stderr.txt), and empty/partial native
trace remain retained. Approved outer-sandbox execution allowed initialization;
the generated agents remained read-only. No user skill installation was changed.
Other globally available skills may coexist; the isolated project bundle and
its instructions are recorded in each manifest.

Invocation and discovery follow the fetched official
[skills documentation](https://learn.chatgpt.com/docs/build-skills) and
[noninteractive documentation](https://learn.chatgpt.com/docs/non-interactive-mode),
checked against installed CLI help. Reproduce with a fresh output label:

```bash
python3 evals/tools/run_code_harness.py --mode explicit --label explicit-new
python3 evals/tools/run_code_harness.py --mode implicit --label implicit-new
```

The runner refuses existing artifact labels, uses subprocess argument arrays,
retains native JSONL/stderr/status and installed digests, and bounds each run
at five minutes. It can require the host's ordinary execution approval for CLI
initialization. It never bypasses the agent sandbox or changes authentication.

## lean-code-certificate-bridge

Result: **pass**, scope: **partial-case**. Lean 4.35.0 checked the exact
`CertificateBridge.accepts_iff` and `CertificateBridge.accepted_sound` declarations
with `--trust=0`. Both audits report only `propext`. Acceptance implies
`a*x=b` for the parsed Lean `Int` values. Accepted and rejected guards compile.
This is a scalar checker theorem, not a matrix solver or a proof of the parser,
Python adapter, other language producers, compiler/runtime, or producer completeness.
The exact audit command and output are in the execution log below.

## code-runtime-integration

Result: **pass**, scope: **fixture-integration**. The
[runtime runner](../tools/run_code_runtime.py) executed these retained sources:

- [Python producer](../runtime/producer.py).
- [Rust producer](../runtime/producer.rs), compiled with `rustc --edition=2021 -O`.
- [C++ producer](../runtime/producer.cpp), compiled with C++17, optimization, and
  explicit no-fast-math/no-contraction settings.
- [TypeScript producer](../runtime/producer.ts), executed by Node's native type
  stripping. A static TypeScript checker was unavailable and was not installed.
- [Lean checker](../runtime/CertificateBridge.lean), audited and run using the
  supplied compatible Lean executable.

Each concrete adapter obtains an integer candidate from the producer's JSON
and passes the caller-owned coefficient/target and candidate to the Lean checker.
All four accept `2*3=6` and reject reusing that candidate for `2*x=8`. The caller
never takes the checked instance from producer-supplied instance fields.
Malformed integer input and missing arguments return explicit error code 2;
a large integer probe also succeeds. Unit checks exercise malformed JSON,
booleans, floating/string candidates, and the benchmark's integer membership
semantics. These are tested interfaces around a proved core, not a universal
source-language-to-Lean translator or an end-to-end formal parser proof.

Native probes confirm modular increment yielding zero and binary64
reassociation yielding 1 versus 0 in all four selected fixtures. TypeScript also
executes `x | 0` and confirms `[4294967296,1]` converts to `[0,1]`.

[Final execution log](../results/code-runtime-results.json) retains tool versions,
source/runner SHA-256 identities, exact commands, expected and actual exit codes,
stdout/stderr, adapter outputs, and raw benchmark samples. Native binaries were
built only in a temporary directory. The preliminary
[execution log](../results/runtime-results.json) is retained separately; final records
use the log with explicit expected rejection/error codes and runner identity.

### Measured scan/index tradeoff

The workload uses an already resident tuple of 20,000 distinct integers and
alternates last-element hits with missing `-1` queries. The indexed candidate
constructs a fresh set inside every measured invocation. Both return the same
membership results. There is one warm-up per variant, nine samples per workload,
alternating execution order, and garbage collection before each timing.
Process/input/query creation is excluded equally. Memory is measured separately
with `tracemalloc`, so it does not perturb timing samples.

| Queries per build | Scan median ms | Index median ms | Scan peak traced bytes | Index peak traced bytes |
| --- | --- | --- | --- | --- |
| 1 | 0.088083 | 0.132417 | 136 | 2621704 |
| 200 | 19.215583 | 0.141708 | 1704 | 2621704 |

The one-query indexed candidate is slower here when setup is included; the
200-query candidate is faster. The index uses substantially more traced peak
memory. These observations are local workload results, not universal thresholds,
RSS measurements, cumulative allocation counts, tail-latency estimates, or proof
that the skill improves agent performance. Raw samples and environment identity
are retained; no speed threshold is asserted in the regression suite.

Reproduce using an existing compatible Lean executable:

```bash
python3 evals/tools/run_code_runtime.py --lean /path/to/lean --output /tmp/code-runtime-new.json
```

The runner preserves existing output paths and installs nothing. Source hashes
bind this run to these fixtures, not arbitrary Python/Rust/C++/TypeScript code.
No Aeneas or other source translation tool was installed or executed. Formal
translation support, static TypeScript checking, repeated-trial discovery,
cross-machine benchmarks, and production deployment remain outside this evidence.
