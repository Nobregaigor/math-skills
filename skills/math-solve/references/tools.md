# Tool check

Every workflow runs on reasoning alone, but some checks need software. When
the current task would use a tool below, check for it once per session before
relying on it. Check only what this task needs.

| Tool | Used for | Without it | Check |
| --- | --- | --- | --- |
| Lean 4 | Machine-checked proofs, formal statements, code claims as theorems | Proofs stay informal; formal checking is reported as not performed | `command -v lean lake` (see the note below) |
| Mathlib | Lean proofs about reals, analysis, linear algebra, topology, measure, probability | Only claims expressible in core Lean and `Std` are checked; the rest stay informal | `import Mathlib` compiles in the current Lake project (`lake env lean`) |
| Python 3 | Exact arithmetic, experiments, numerical checks | Calculations are done by hand and reported as unexecuted | `python3 --version` |
| SymPy | Symbolic algebra, calculus, exact solving | Symbolic steps are derived by hand | `python3 -c "import sympy"` |
| NumPy, SciPy | Linear algebra, optimization, ODEs, statistics | Numerical results are estimated or derived, not computed | `python3 -c "import numpy, scipy"` |
| NetworkX | Graph experiments and algorithm checks | Graph claims are checked by reasoning or small hand cases | `python3 -c "import networkx"` |

When Lean is managed by elan, `lean --version`, `lake`, and `lake env lean`
are not read-only checks: they download the toolchain named by the project's
`lean-toolchain`, or the default channel's latest release, when it is not
already installed. That is an installation and needs the user's agreement
like any other. Check presence with `command -v`, and run the version commands
once a toolchain is known to be installed or the user has agreed.

Other tools named in method guides, such as SageMath or an SMT solver, are
used only when already installed. Do not offer to install them unless the
task cannot proceed well without them.

## When a needed tool is missing

Tell the user before continuing, in plain words:

1. Name the missing tool and what this task loses without it, for example
   "Lean isn't installed, so this proof can't be machine-checked."
2. Give the official install command:
   - Lean: install the elan toolchain manager by following
     <https://lean-lang.org/install/manual/>. On macOS and Linux that is
     `curl https://elan.lean-lang.org/elan-init.sh -sSf | sh`, then
     `source $HOME/.elan/env` or a new shell.
   - Python packages: `python3 -m pip install sympy numpy scipy networkx`,
     or the project's own environment manager.
   - Mathlib: for a new project,
     `lake +leanprover-community/mathlib4:lean-toolchain new <name> math`
     (the `math-lax` template instead adds only the Mathlib dependency, without
     Mathlib's lint and workflow setup), then `lake update` inside it, which
     also fetches Mathlib's prebuilt files, a large download. Run
     `lake exe cache get` yourself if they are missing or after cloning a
     project. In an existing project, add a Mathlib `require` pinned to the
     release tag matching its `lean-toolchain`, then `lake update mathlib`.
     An unpinned `require` followed by `lake update` rewrites the project's
     `lean-toolchain` to Mathlib's; `--keep-toolchain` prevents that. Take the
     exact `require` syntax from the Mathlib wiki page "Using mathlib4 as a
     dependency" for the installed Lake version.
3. Ask whether to install it now, continue without it, or stop. Ask even
   when you cannot install it yourself, for example without network access:
   the user can install it and run the check. When you cannot wait for an
   answer, end your answer with the question.

Install only after the user explicitly agrees, and only what they agreed to.
Inside an existing project, follow its toolchain and dependency files rather
than installing globally; adding Mathlib or changing a pinned Lean version
needs its own confirmation. If the user declines, or installation fails,
continue without the tool: finish the reasoning that is possible, mark every
skipped check as not performed, and never describe unexecuted work as checked.

Ask about Mathlib when a load-bearing claim needs it, not only when Lean
itself is missing. Do not skip the question and quietly check a weaker
statement in `Std`.

Record the user's answer in the final answer, for example "Mathlib: declined;
the real-valued theorem is not formally checked." Do not ask again for the same
tool in the same session unless the user brings it up.
