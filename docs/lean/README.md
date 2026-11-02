# Lean: proofs, mathematics, and verified algorithms

This guide explains how to use Lean to express mathematics, run algorithms,
and prove what those algorithms guarantee. It starts with small examples and
builds toward reusable proofs, certificates, and larger mathematical projects.

The twelve chapters each contain 500–800 lines of prose, mathematics, code,
worked examples, and exercises. Read the first five in order if Lean is new
to you. Later chapters can serve as topic references.

## Chapters

| Chapter | Main questions | Worked algorithms and constructions |
| --- | --- | --- |
| [01. Start here](01-start-here.md) | What does Lean do? When does it help? | List summation, append theorem, zero decision procedure |
| [02. Types, elaboration, and the kernel](02-types-elaboration-and-kernel.md) | What gets inferred, computed, and checked? | Bounded values, subtypes, powers, executable versus classical witnesses |
| [03. Logic and proofs](03-logic-and-proofs.md) | How do claims become proof objects? | Certified witness search, success and failure guarantees |
| [04. Induction and data](04-induction-and-data.md) | How do recursive data guide proofs? | Map, direct and accumulator reversal, trees, indexed vectors |
| [05. Sets, relations, and finite search](05-sets-relations-and-finite-search.md) | How do abstract membership and finite enumeration differ? | Finite intersection, member search, bounded reachability |
| [06. Recursion and termination](06-recursion-and-termination.md) | Why does an algorithm finish? What does fuel change? | Factorial, accumulators, repeated subtraction, operation counts |
| [07. Verified list algorithms](07-verified-list-algorithms.md) | What makes a sorting or search specification complete? | Insertion sort with order and permutation proofs, search soundness and completeness |
| [08. Number theory and certificates](08-number-theory-and-certificates.md) | How do arithmetic programs produce checked facts? | Euclid's algorithm, modular powers, factor certificates, trial primality |
| [09. Algebra and linear algebra](09-algebra-and-linear-algebra.md) | How do laws, representations, and algorithms connect? | Horner evaluation, exact matrix multiplication, linear-solution certificates |
| [10. Analysis and optimization](10-analysis-and-optimization.md) | Which finite guarantees support a larger analysis argument? | Verified finite minimization, invariant-preserving integer bisection |
| [11. Combinatorics, probability, and graphs](11-combinatorics-probability-and-graphs.md) | What can finite enumeration prove? | Binary-word counting, exact event counts, bounded graph search |
| [12. Research workflow and reference](12-research-workflow-and-reference.md) | How do you build and review a reproducible project? | Certificate validation pipeline, source map, evidence ledger |

## Reading routes

For proof writing, read 01–05, then 12. Focus on statements, local proof
contexts, induction, and the difference between a mathematical predicate
and an executable enumeration.

For verified algorithms, read 01–04, then 06–08 and 12. Follow each algorithm
through its definition, invariant, correctness theorem, and stated limits.
Chapter 07 proves both order and preservation of entries for insertion sort.

For broader mathematics, read 01–05 and then 09–11. These chapters connect
small executable models to Mathlib's larger mathematical structures. The
roadmaps describe the additional definitions and hypotheses needed to move
from the checked finite examples into abstract developments.

## Run and check the code

The guide targets **Lean 4.35.0**, commit
`eb6cafb7290e8bd5f2937522d8d804f58f02bafc`.
Its executable examples need only the bundled `Std` library.
No Mathlib installation is required to run them.

Each numbered chapter is one running example file. Its `lean` fences are
complete commands, but a later fence may use an earlier declaration. To run
a chapter manually, prepend `import Std`, then paste its Lean fences in order.
The checker also wraps each chapter in its own `ChapterNN` namespace.

From the repository root:

```bash
python3 docs/lean/check_examples.py --self-test
python3 docs/lean/check_examples.py \
  --lean ~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean \
  --report docs/lean/verification.json
```

On another machine, change the executable path to your Lean 4.35.0 compiler.
If that version is already selected on `PATH`, omit `--lean`.
The Python checker uses only the standard library.

The checker enforces all twelve chapter numbers, the 500–800-line range,
and closed code fences. It compiles every
Lean fence, rejects warnings and proof holes, and writes source digests into
the [verification report](verification.json).

`lean` fences contain checked code. `text` fences contain notation,
pseudocode, or illustrative file layouts. `bash` fences contain terminal
commands; they are instructions, not compiled Lean examples.

## What the guarantees cover

Each theorem states its own guarantee. A bounded search theorem applies to
the stated enumeration and bound. A finite minimum is a minimum among the
permitted candidates. A certificate checker validates the proposed answer;
it need not discover that answer itself.

The analysis, algebra, and probability chapters clearly separate checked
finite models from Mathlib roadmaps. This guide does not claim that integer
brackets alone prove a real convergence theorem, or that finite event counts
provide an arbitrary measure-theoretic probability development.

Mathlib was not installed or compiled for this work. Its online documentation
reported a different Lean version during inspection. Use a compatible Lean
and Mathlib revision together when following the domain roadmaps.

## Evidence and sources

The supplied compiler was inspected with the reverse-engineer-anything
workflow. The entry point, native linkage, available bundled sources, and
runtime checks support different parts of the explanation. The
[evidence ledger](12-research-workflow-and-reference.md#evidence-ledger)
records those boundaries and links the retained REA evidence.

Start with [Lean's learning page](https://lean-lang.org/learn/) for the
official books and learning routes. Use the
[4.35.0 language reference](https://lean-lang.org/doc/reference/4.35.0/)
for version-specific language details. Each chapter names further sources
and relevant bundled source files.
