# Tool check

Every workflow runs on reasoning alone, but some checks need software. When
the current task would use a tool below, check for it once per session before
relying on it. Check only what this task needs.

| Tool | Used for | Without it | Check |
| --- | --- | --- | --- |
| Lean 4 | Machine-checked proofs, formal statements, code claims as theorems | Proofs stay informal; formal checking is reported as not performed | `lean --version` |
| Mathlib | Lean proofs about reals, analysis, linear algebra, topology, measure, probability | Only claims expressible in core Lean and `Std` are checked; the rest stay informal | `import Mathlib` compiles in the current Lake project (`lake env lean`) |
| Python 3 | Exact arithmetic, experiments, numerical checks | Calculations are done by hand and reported as unexecuted | `python3 --version` |
| SymPy | Symbolic algebra, calculus, exact solving | Symbolic steps are derived by hand | `python3 -c "import sympy"` |
| NumPy, SciPy | Linear algebra, optimization, ODEs, statistics | Numerical results are estimated or derived, not computed | `python3 -c "import numpy, scipy"` |
| NetworkX | Graph experiments and algorithm checks | Graph claims are checked by reasoning or small hand cases | `python3 -c "import networkx"` |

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
     `curl https://elan.lean-lang.org/elan-init.sh -sSf | sh`.
   - Python packages: `python3 -m pip install sympy numpy scipy networkx`,
     or the project's own environment manager.
   - Mathlib: in a new Lake project, `lake new <name> math` and then
     `lake exe cache get` to download its prebuilt files, several gigabytes.
     In an existing project, add Mathlib at the version matching its
     `lean-toolchain`.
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
