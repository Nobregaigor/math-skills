# math-skills

**Careful mathematical reasoning for your coding agent.**

math-skills gives agents like Claude Code, Codex, Cursor, and Copilot a
dependable way to work through math: proving a bound, designing an algorithm,
checking a computation, formalizing a claim in Lean, or explaining why a piece of
code actually works. Ask your question in plain language; the agent picks the
right workflow and tells you how sure it is.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## What you get

One entry point, `math`, that routes to seven focused workflows:

| Skill | Reach for it when you want to… |
| --- | --- |
| [math](skills/math/SKILL.md) | Just ask. It picks the right workflow for you. |
| [math-solve](skills/math-solve/SKILL.md) | Pin down a vague problem, find counterexamples, or review an argument |
| [math-prove](skills/math-prove/SKILL.md) | Write a rigorous proof, existence argument, or sharp bound |
| [math-algorithms](skills/math-algorithms/SKILL.md) | Design an algorithm and prove it correct and fast |
| [math-compute](skills/math-compute/SKILL.md) | Calculate symbolically or numerically, run experiments, fit models |
| [math-formalize](skills/math-formalize/SKILL.md) | Check a statement or proof in a proof assistant such as Lean |
| [math-code](skills/math-code/SKILL.md) | Reason about software: compare designs, verify behavior, debug, optimize |
| [math-explain](skills/math-explain/SKILL.md) | Explain a result in plain language without overstating it |

Behind them sit 22 method guides and 63 reference notes that load only when
they're needed, so your agent's context stays small.

## Install

Pick your tool. Every option installs all eight skills; they link to each
other, so keep them together.

### Claude Code

```bash
claude plugin marketplace add Nobregaigor/math-skills
claude plugin install math-skills@nobregaigor
```

### Codex

```bash
codex plugin marketplace add Nobregaigor/math-skills
codex plugin add math-skills@nobregaigor
```

### GitHub Copilot CLI

```bash
copilot plugin marketplace add Nobregaigor/math-skills
copilot plugin install math-skills@nobregaigor
```

### Cursor, Antigravity, OpenCode, Windsurf, and others

Use the [skills CLI](https://github.com/vercel-labs/skills), which supports
dozens of agents:

```bash
npx skills@latest add Nobregaigor/math-skills --skill '*' -a cursor
```

Swap `cursor` for `antigravity`, `opencode`, `devin`, `windsurf`, `amp`, `pi`,
`gemini-cli`, or another
[supported agent](https://github.com/vercel-labs/skills/blob/main/docs/agents.md),
or leave out `-a` to choose interactively. Add `-g` to install for all your
projects instead of just the current one.

### Any other agent

Clone the repository and copy the skills into the folder your agent reads
skills from:

```bash
git clone https://github.com/Nobregaigor/math-skills.git
cd math-skills
python3 scripts/install_skills.py --dest ~/.hermes/skills --dry-run   # preview
python3 scripts/install_skills.py --dest ~/.hermes/skills
```

The installer needs only Python 3.10+. It never overwrites existing files: if
something with the same name is already there, it stops and tells you. Common
destinations:

| Agent | Project folder | Personal folder |
| --- | --- | --- |
| Claude Code | `.claude/skills` | `~/.claude/skills` |
| Codex, Cursor, Copilot, Antigravity | `.agents/skills` | see your agent's docs |
| Hermes | `.hermes/skills` | `~/.hermes/skills` |

No skill support at all? Ask your agent to read `skills/math/SKILL.md` and
follow it.

## Recommended tools

The skills work with no extra software, but some answers get much stronger
with it. Without Lean, for example, a proof is carefully argued but not
machine-checked.

| Tool | What it unlocks | Check it's installed |
| --- | --- | --- |
| [Lean 4](https://lean-lang.org/install/) | Machine-checked proofs and verified claims about code | `lean --version` |
| Python 3 | Running calculations and experiments instead of doing them by hand | `python3 --version` |
| SymPy, NumPy, SciPy, NetworkX | Symbolic math, numerics, optimization, and graph checks | `python3 -c "import sympy, numpy, scipy, networkx"` |

You don't have to set these up first. When a task needs one that's missing,
your agent tells you what you'd lose without it, shows the install command,
and installs it only if you say yes. Otherwise it carries on and marks the
skipped checks clearly.

To install everything up front:

```bash
curl https://elan.lean-lang.org/elan-init.sh -sSf | sh    # Lean (macOS/Linux; Windows: see lean-lang.org)
python3 -m pip install sympy numpy scipy networkx
```

## Use it

Ask naturally, for example:

- "Prove this inequality and tell me when equality holds."
- "Is this algorithm correct? Give me its running time."
- "Check this integral numerically and bound the error."
- "Formalize this lemma in my Lean project."
- "Compare these two designs for this feature before I build it."
- "Why does this function fail on large inputs? Prove the fix works."
- "Explain this result to someone without a math background."

To call a skill directly:

| Tool | Router | A specific workflow |
| --- | --- | --- |
| Claude Code (plugin) | `/math-skills:math` | `/math-skills:math-prove` |
| Claude Code (copied skills) | `/math` | `/math-prove` |
| Codex | `$math` | `$math-prove` |
| Other agents | `/math` or your agent's equivalent | `math-prove` by name |

Plugin installs may show the skills with a `math-skills:` prefix; type `$` or
`/` to see the exact names your agent uses.

In Claude Code, and in Codex with copied skills, only `math` is offered to the
agent automatically: the seven workflows stay out of its context until the
router or you call one. Other agents may list all eight.

## How it works

1. **The router** reads your request and picks a workflow.
2. **The workflow** turns it into a precise claim and chooses a method.
3. **Methods and references** supply the domain detail, loaded on demand.

Workflows hand off to each other when a problem calls for it: a proof can
turn into a counterexample search, a computation into a certificate check, an
algorithm into a Lean formalization. Each handoff carries the same claim and
returns its result to where it started.

Every answer states what was actually established: proved, computed,
machine-checked, or still open. Nothing is quietly upgraded.

**Lean is optional.** Without it everything still works; claims are simply
marked as not machine-checked. With Lean installed, the workflows check the
claims an answer depends on as theorems, unless the maths is basic. When a
claim needs Mathlib and it is missing, the skill asks you before installing it
(several gigabytes) and records your answer. New to Lean? The included
[Lean guide](docs/lean/README.md) walks from first steps to verified
algorithms, with every example compiled.

Learn more in the [architecture notes](docs/architecture.md) and the
[coverage matrix](docs/coverage/domain-coverage.md), which lists 41 covered
domains with their limits.

## How it's tested

- **Structure:** a validator checks every link, metadata field, and file-size
  limit under `skills/`.
- **Mathematics:** 47 math cases, 12 of 13 software cases, and 6 navigation
  cases have assessed answers. 19 also have Lean proofs checked with
  `--trust=0`: one covers its whole case, the rest cover part of theirs.
- **Real agents:** live Codex CLI runs showed the workflows being found and
  chosen from plain requests. Later live runs had agents write the Lean
  themselves, on three algorithm cases and, with Mathlib, a spectral-graph
  case and a game-theory case. Every file recompiles with `--trust=0`. With
  Mathlib, the game case was proved in full. Each of two spectral runs proved
  all but one required item: one left out sharpness, the other the identity
  linking the edge sum to the Laplacian. The router used
  Lean without being asked, and when Mathlib was missing it asked about
  installing it. These are single runs with one model.

Every result is tied to its recorded evidence. The [evaluation notes](evals/README.md)
spell out exactly what was checked and what wasn't.

## Contributing

Issues and pull requests are welcome. Before opening a PR, run:

```bash
python3 scripts/validate_skills.py
python3 scripts/build_coverage.py --check
python3 -m unittest discover -s tests
```

These need only the Python standard library. CI also runs `ruff check .`,
`ruff format --check .` (ruff 0.15.1), [markdownlint](https://github.com/DavidAnson/markdownlint-cli2),
and the site build. To check the Lean example too,
run `lean skills/math-formalize/assets/Certificate.lean` with Lean 4.35.0.

Report security issues privately, as described in [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE). Sources that informed this library are credited in
[PROVENANCE.md](PROVENANCE.md).
