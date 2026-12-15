<p align="center">
  <img src="docs/assets/banner.svg" alt="" width="100%">
</p>

# math-skills

**Math your agent can show its work on.**

Math skills for coding agents: proofs, algorithms, and computation, with
every claim marked proved, computed, machine-checked, or open. Ask in plain
language; one router picks the workflow. Nothing is quietly upgraded.

Works with Claude Code, Codex, Copilot, Cursor, and dozens of other agents.
Free and MIT licensed.

[Website](https://nobregaigor.github.io/math-skills/) ·
[Skills library](https://nobregaigor.github.io/math-skills/skills/) ·
[Lean guide](https://nobregaigor.github.io/math-skills/learn/) ·
[How it's tested](#how-its-tested) ·
[Cite it](#citing-math-skills)

[![License: MIT](https://img.shields.io/badge/License-MIT-6a4cf0.svg)](LICENSE)

## Install in a minute

In Claude Code:

```bash
claude plugin marketplace add Nobregaigor/math-skills
claude plugin install math-skills@nobregaigor
```

Then ask: *"Prove this inequality and tell me when equality holds."*
Using another agent? [Every install path is below](#install).

## Four marks. No blurring

Every claim in an answer carries one of four marks. The shape of the ring is
the state, so it reads the same in a terminal, in print, or for anyone who
can't tell colors apart.

| | Mark | What it means |
| --- | --- | --- |
| <img src="docs/assets/mark-proved.svg" width="20" height="20" alt=""> | **Proved** | A rigorous argument, checked step by step against its stated assumptions. |
| <img src="docs/assets/mark-checked.svg" width="20" height="20" alt=""> | **Machine-checked** | Compiled as a Lean 4 theorem. The double ring means the kernel agreed. |
| <img src="docs/assets/mark-computed.svg" width="20" height="20" alt=""> | **Computed** | Calculated symbolically or numerically, with the method and error said out loud. |
| <img src="docs/assets/mark-open.svg" width="20" height="20" alt=""> | **Open** | Not established. Marked plainly, with what would close it. |

## One router. Seven workflows

You ask; `math` picks the workflow.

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
they're needed, so your agent's context stays small. Browse them all, rendered,
in the [skills library](https://nobregaigor.github.io/math-skills/skills/).

Workflows hand off to each other when a problem calls for it: a proof can turn
into a counterexample search, a computation into a certificate check, an
algorithm into a Lean formalization. Each handoff carries the same claim and
returns its result to where it started.

## Ask it like a colleague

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

## Install

Every option installs all eight skills. They link to each other, so keep them
together.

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

## With Lean installed, the claims get checked

The skills work with no extra software. Some answers get much stronger with it:
without Lean, a proof is carefully argued but not machine-checked.

| Tool | What it unlocks | Check it's installed |
| --- | --- | --- |
| [Lean 4](https://lean-lang.org/install/) | Machine-checked proofs and verified claims about code | `lean --version` |
| Python 3 | Running calculations and experiments instead of doing them by hand | `python3 --version` |
| SymPy, NumPy, SciPy, NetworkX | Symbolic math, numerics, optimization, and graph checks | `python3 -c "import sympy, numpy, scipy, networkx"` |

You don't have to set these up first. When a task needs one that's missing,
your agent tells you what you'd lose without it, shows the install command, and
installs it only if you say yes. Otherwise it carries on and marks the skipped
checks clearly.

With Lean installed, the workflows check the claims an answer depends on as
theorems, unless the maths is basic. When a claim needs Mathlib and it is
missing, the skill asks before installing it (several gigabytes) and records
your answer.

To install everything up front:

```bash
curl https://elan.lean-lang.org/elan-init.sh -sSf | sh    # Lean (macOS/Linux; Windows: see lean-lang.org)
python3 -m pip install sympy numpy scipy networkx
```

New to Lean? The [Lean guide](https://nobregaigor.github.io/math-skills/learn/)
([source](docs/lean/README.md)) walks from first steps to verified algorithms,
with every example compiled.

## How it's tested

Small library. Real numbers, nothing rounded up.

- **Structure:** a validator checks every link, metadata field, and file-size
  limit under `skills/`.
- **Mathematics:** 47 math cases, 12 of 13 software cases, and 6 navigation
  cases have assessed answers. 19 also have Lean proofs checked with
  `--trust=0`: one covers its whole case, the rest cover part of theirs.
- **Real agents:** live Codex CLI runs showed the workflows being found and
  chosen from plain requests. Later live runs had agents write the Lean
  themselves, on three algorithm cases and, with Mathlib, a spectral-graph case
  and a game-theory case. Every file recompiles with `--trust=0`.
  - With Mathlib, the game case was proved in full.
  - Each of two spectral runs proved all but one required item: one left out
    sharpness, the other the identity linking the edge sum to the Laplacian.
  - The router used Lean without being asked, and when Mathlib was missing it
    asked about installing it.
  - These are single runs with one model.

Every result is tied to its recorded evidence. The
[evaluation notes](evals/README.md) spell out exactly what was checked and what
wasn't. For the design, see the [architecture notes](docs/architecture.md) and
the [coverage matrix](docs/coverage/domain-coverage.md), which lists 41 covered
domains with their limits.

## Contributing

Issues and pull requests are welcome. Before opening a PR, run:

```bash
python3 scripts/validate_skills.py
python3 scripts/build_coverage.py --check
python3 -m unittest discover -s tests
```

These need only the Python standard library. CI also runs `ruff check .`,
`ruff format --check .` (ruff 0.15.1),
[markdownlint](https://github.com/DavidAnson/markdownlint-cli2), and the site
build. To check the Lean example too, run
`lean skills/math-formalize/assets/Certificate.lean` with Lean 4.35.0.

Report security issues privately, as described in [SECURITY.md](SECURITY.md).

## Citing math-skills

If math-skills helped your research, product, or paper, please cite it. GitHub's
**Cite this repository** button (from [CITATION.cff](CITATION.cff)) gives APA and
BibTeX, or copy this:

```bibtex
@software{nobrega_math_skills_2026,
  author  = {Nobrega, Igor A. P.},
  title   = {math-skills: proofs, algorithms, and computation for coding agents},
  year    = {2026},
  version = {1.0.0},
  url     = {https://github.com/Nobregaigor/math-skills},
  license = {MIT}
}
```

## License

[MIT](LICENSE). Sources that informed this library are credited in
[PROVENANCE.md](PROVENANCE.md).
