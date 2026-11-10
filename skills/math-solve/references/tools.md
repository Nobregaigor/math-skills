# Tool check

Every workflow runs on reasoning alone, but some checks need software. When
the current task would use a tool below, check for it once per session before
relying on it. Check only what this task needs.

| Tool | Used for | Without it | Check |
| --- | --- | --- | --- |
| Lean 4 | Machine-checked proofs, formal statements, code claims as theorems | Proofs stay informal; formal checking is reported as not performed | `lean --version` |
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
3. Ask whether to install it now, continue without it, or stop.

Install only after the user explicitly agrees, and only what they agreed to.
Inside an existing project, follow its toolchain and dependency files rather
than installing globally; adding Mathlib or changing a pinned Lean version
needs its own confirmation. If the user declines, or installation fails,
continue without the tool: finish the reasoning that is possible, mark every
skipped check as not performed, and never describe unexecuted work as checked.

Do not ask again for the same tool in the same session unless the user brings
it up.
