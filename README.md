# math-skills

[Lean: proofs, mathematics, and verified algorithms](docs/lean/README.md)

A portable mathematical reasoning library with **one automatic entrypoint, `math`,
and seven directly invocable workflows**,
22 method guides, and 62 focused/shared references. Start broad, narrow to the live
obligation, and follow cross-links when another method is needed.

| Entry | Use it for |
| --- | --- |
| [math](skills/math/SKILL.md) | Automatic entrypoint; selects the relevant workflow |
| [math-solve](skills/math-solve/SKILL.md) | Formulation, routing, counterexamples, literature, and review |
| [math-prove](skills/math-prove/SKILL.md) | Deductive proofs, existence, bounds, and mathematical structure |
| [math-algorithms](skills/math-algorithms/SKILL.md) | Algorithm design, correctness, complexity, and certificates |
| [math-compute](skills/math-compute/SKILL.md) | Symbolic and numerical work, experiments, inference, and models |
| [math-formalize](skills/math-formalize/SKILL.md) | Exact statement translation and proof-assistant checking |
| [math-code](skills/math-code/SKILL.md) | Software design exploration, verification, debugging, and resource optimization |
| [math-explain](skills/math-explain/SKILL.md) | Plain-language explanation of a result for a non-expert, without changing the claim or its certainty |

## Three levels, with cross-links

1. **Entries** are `SKILL.md` files. In Codex, only `math` is advertised for automatic selection; all seven entries remain manually invocable.
2. **Methods** are plain guides loaded after a branch is selected.
3. **References** supply the domain or tool detail needed by that method.

The hierarchy controls loading; the graph controls navigation. A proof can
lead to a counterexample check, a computation to certificate verification,
or an algorithm to formalization. Each transition carries the same claim
and evidence, and returns its result to the calling workflow.

See [architecture and source analysis](docs/skills-architecture.md) for the
distinction between this navigation graph and a proof-dependency graph.

Conditional routes also live inside methods: formulation can lead to feature
exploration, a proof to source verification, a failed computation to debugging,
and a cost bound to software measurement. Each handoff preserves the original
task and returns scoped evidence; no entry requires loading every other skill.

## Connect reasoning to software

[math-code](skills/math-code/SKILL.md) works from informal feature specifications,
partial implementations, or existing systems. Its four methods are explore,
verify, debug, and optimize. It selects among executable reference models,
source translation, verified components, output certificates, and system models.
Certificate checking is a branch of verification, not a separate entry.

The workflow is language-independent; it discovers the actual source and runtime
semantics rather than assuming a universal translator. Lean is not required,
but when installed, reasoning claims about code are checked as theorems over
models of the source. Model guarantees, implementation correspondence, resource
bounds, and measured improvements retain separate evidence statuses. Before
code exists, implementation correspondence remains a future obligation.

Cross-links connect software questions to the existing mathematical entries and
return their results to the calling method. See the [architecture](docs/skills-architecture.md#software-reasoning)
for ownership and graph routes, and [software cases](evals/domain-code.json) for
acceptance scenarios and assessment criteria.

## Domain coverage

The [coverage matrix](docs/domain-coverage.md) describes 41 expanded domain
leaves with direct routes, source inputs, implemented scope, evaluations, and
remaining limits. The [source mapping](docs/source-coverage.md) accounts for all
183 supplied entries. All 86 research-domain entries have a scoped mapping;
this is not a claim to implement every technique in each field.

The leaves develop algebra and representations, arithmetic, algebraic geometry,
homological methods, combinatorics, spectral graphs, geometry, measure and
functional analysis, PDEs, probability, statistics, optimization, foundations,
and concrete algorithm/computation families. Worked examples include cyclic
Tor/Ext, cusp normalization, Neumann solvability, conditional-expectation cuts,
parameterized vertex cover, exact FEM, and persistence boundary matrices.

The source matrix retains 9 capability gaps and 14 unported workflows,
principally optional tool adapters and delivery/maintenance tasks. Read each
row's limits before treating its subject label as a capability guarantee.

## Install the complete bundle

From this checkout, select the harness's actual skill directory explicitly:

```bash
python3 scripts/install_skills.py --dest /path/to/harness/skills --dry-run
python3 scripts/install_skills.py --dest /path/to/harness/skills
```

The installer needs Python 3.10 or later and its standard library. It copies
all eight sibling directories and their resources, preserves existing identical
copies, and refuses conflicting paths before writing. It does not overwrite
skills, download packages, or change harness configuration. Ordinary copy errors
roll back newly created directories; interruption and concurrent writers are
outside that guarantee. To upgrade a modified installation, review the conflict
and choose a new destination or back up and remove the old copy deliberately.

| Harness | Example destination | Official discovery guidance |
| --- | --- | --- |
| Codex, repository scope | `.agents/skills` | [OpenAI skills documentation](https://learn.chatgpt.com/docs/build-skills) |
| Claude Code, repository scope | `.claude/skills` | [Claude Code skills](https://code.claude.com/docs/en/skills) |
| Hermes, default user profile | `~/.hermes/skills` | [Hermes skills system](https://hermes-agent.nousresearch.com/docs/user-guide/features/skills) |

Expand `~` or use an absolute destination. Other profiles or managed installations
can use different directories. Discovery guidance was checked on 2026-11-02.
Earlier explicit and implicit workflow discovery was exercised in Codex CLI.
The new math router and invocation policies have structural checks; live discovery
with these policies, and Claude and Hermes discovery, remain untested.

Install the whole bundle: sibling links are intentional. The entry format uses
`name` and `description`, plus `disable-model-invocation: true` on the seven
workflow entries for Claude Code; Codex invocation policy lives in separate
`agents/openai.yaml` files, with no hooks.

In Codex, each entry's `agents/openai.yaml` sets its invocation policy: `math`
allows implicit invocation; the seven workflow entries set
`allow_implicit_invocation: false`. Their metadata stays out of default model
context, while users can invoke them explicitly and the router can read their
files through relative links. Installing only the `math/` directory is insufficient.

Claude Code reads the same policy from frontmatter: `disable-model-invocation:
true` keeps the seven workflow descriptions out of model context while `/math-prove`
and the other names stay user-invocable, and the `math` router opens them by
file read. Hermes may still expose all eight entries; its context filtering has
not been verified.

An agent with file access can also read an entry directly if its harness has
no skill discovery. Tools, execution permissions, and available mathematical
libraries remain properties of that environment.

## Use

In Codex, mention `$math` to select a workflow, or bypass routing with
`$math-solve`, `$math-prove`, `$math-algorithms`, `$math-compute`, `$math-formalize`,
or `$math-code`. In Claude Code or Hermes,
use `/math` or the corresponding workflow name. Natural-language selection
depends on the harness. For direct file use, ask the agent to read
`skills/math/SKILL.md` and follow the relevant branch.

Examples:

- “Use math-prove to establish this bound and identify its equality cases.”
- “Use math-algorithms to derive the recurrence, prove correctness, and give
  a bound in the encoded input length.”
- “Use math-compute to investigate this model and distinguish numerical error
  from parameter uncertainty.”
- “Use math-formalize to check this exact statement in the existing Lean project.”
- “Use math-code to compare designs for this feature before implementing it.”
- “Use math-code to diagnose this failure and validate the repair.”
- “Use math-code to reduce peak memory while preserving the API behavior.”

When Lean is installed, math-code checks reasoning claims about code (causes,
repairs, preserved behavior, invariants) as Lean theorems over models read from
source, using core Lean or `Std`. Without Lean, those claims are reported as not
formally checked. The included Lean certificate uses `Std`; substantive Mathlib
work uses the target project's compatible toolchain and dependencies. Other
proof assistants use their existing project workflow; only Lean has a concrete
adapter and compiled example here.

## Validate and evaluate

```bash
python3 scripts/validate_skills.py
python3 scripts/build_coverage.py --check
python3 -m unittest discover -s tests -v
python3 evals/check_domain_examples.py
lean skills/math-formalize/assets/Certificate.lean
```

The last command requires a compatible Lean installation; the example was checked
with Lean 4.35.0. The other commands need no third-party packages. The validator
enforces the library's flat metadata convention, local links, graph reachability, resource portability,
and **500-line cap on every file under `skills/`**. It is not a general YAML parser
or mathematical proof checker.

Behavioral checks and their limits are in [evals](evals/README.md). All 47 domain
cases have mathematically assessed responses. [Lean checks](evals/runs/lean-checks.md)
add precisely scoped evidence to 18 cases: three source files pass Lean 4.35.0
with `--trust=0`, including genuine real/topological theorems and separate finite
certificates. The remaining cases have no Lean evidence; many checked cases
still have explicitly unformalized subclaims.

[Live Codex CLI checks](evals/runs/live-harness.md) passed for the original five entries,
with natural-language selection and a post-fix routing retest. The
[coverage matrix](docs/domain-coverage.md) separates deductive, Lean, and live
entry evidence. These are acceptance runs, rather than a benchmark of general
ability; Claude and Hermes were not exercised. The new `math-code` entry has
separate [software evaluation evidence](evals/README.md#software-connection-cases);
all twelve software cases now have assessed passing responses. New
[execution checks](evals/runs/code-execution.md) add explicit and implicit CLI
selection, a Lean scalar-certificate bridge exercised from four languages, and
local timing/memory measurements with raw samples. These are scoped fixture
checks, not a general source translator or benchmark of skill effectiveness.
Run the local suite above for structural, packaging, evidence-integrity, and
finite-example checks.

## License

[MIT](LICENSE). `docs/lean/` is pre-existing third-party material and is not covered by the MIT license.
Source inputs and their licenses are credited in [PROVENANCE.md](PROVENANCE.md).

