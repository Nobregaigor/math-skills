# 01. Start here: what Lean can do for mathematics

[Guide index](README.md) · [Next: types and the kernel](02-types-elaboration-and-kernel.md)

## The purpose of this guide

Lean lets you write mathematical statements in a language that a computer can
check. You supply definitions, assumptions, and proofs. Lean checks whether
each proof establishes the statement you wrote under those assumptions.

Lean also runs programs. The same language can describe an algorithm, execute
it on examples, and express a theorem about every allowed input. These are
different activities, and learning to keep them separate is central to this
guide.

A calculation gives a result for a particular input. A test checks a chosen
collection of inputs. A theorem states a property for all inputs covered by
its quantifiers. A theorem about the wrong property can still pass every
check, so choosing the statement remains your responsibility.

The goal here is practical understanding. You will learn when formal proofs
help, how to express mathematical objects, and how to connect algorithms to
precise claims. Each chapter has working code and explains its limits.

You do not need to know dependent type theory before starting. You do need
to be comfortable reading functions, logical implications, and induction.
When a new Lean idea appears, the explanation starts with its mathematical
job before introducing the notation.

## What was inspected

The examples target the installation supplied for this investigation:

```text
Command selected by the toolchain manager:
~/.elan/bin/lean

Concrete compiler used for checks:
~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean

Bundled sources:
~/.elan/toolchains/leanprover--lean4---v4.35.0/src/lean/
```

The concrete compiler reports Lean **4.35.0**, commit
`eb6cafb7290e8bd5f2937522d8d804f58f02bafc`, for
`arm64-apple-darwin24.6.0`. Lake reports `5.0.0-src+eb6cafb`.
These observations identify the tools used here; they do not pin tools on
another machine.

REA inspection identified the executable as an ARM64 Mach-O file. Its entry
point delegates to an imported `lean_main`. The executable also declares
dependencies on Lean shared libraries. This matters because inspecting the
small executable alone does not explain the whole theorem prover.

The investigation therefore used three kinds of evidence: static inspection
of that entry point, reading bundled Lean-language sources, and compiling
the examples. The evidence ledger in chapter 12 keeps those roles distinct.

## A first mathematical statement

Read this as: for every natural number `n`, adding zero on the right gives
the original number. A `theorem` gives the result a reusable name. The term
after `:=` is its proof.

```lean
theorem first_zero_right (n : Nat) : n + 0 = n := by
  rfl
```

The annotation `(n : Nat)` declares a natural-number input. The expression
after the next colon is the proposition to prove. `by` starts a tactic proof.
Here `rfl` succeeds because the two sides agree by the defining computation
rules of natural-number addition.

That last explanation is specific to this expression. The tactic `rfl` does
not prove every true arithmetic equation. For example, adding zero on the
left of a variable is normally handled with a library theorem or induction.

```lean
theorem first_zero_left (n : Nat) : 0 + n = n := by
  exact Nat.zero_add n
```

Both statements are elementary mathematics. Their different proofs teach
something useful: the representation of an operation affects which facts
hold by computation and which facts need a theorem.

## Run the examples without guessing dependencies

Every `lean` fence in a numbered chapter belongs to that chapter's running
example file. Read the fences in order. Later fences can use declarations
introduced earlier in the same chapter.

To copy a chapter manually, create a `.lean` file beginning with `import Std`.
Then paste its Lean fences in order. The automatic checker additionally puts
them inside a namespace called `Chapter01`, `Chapter02`, and so on.
The namespace prevents accidental collisions between chapters.

These setup instructions are not part of the extracted examples:

```text
import Std
namespace Chapter01

-- Paste the chapter's Lean blocks here, in order.

end Chapter01
```

The complete guide can be checked from the repository root:

```bash
python3 docs/lean/check_examples.py --self-test
python3 docs/lean/check_examples.py \
  --lean ~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean \
  --report docs/lean/verification.json
```

On another machine, replace the compiler path with a Lean 4.35.0 executable.
The checker rejects another version so that an unnoticed toolchain change
does not look like a successful reproduction of the original checks.

## Lean, Elan, Lake, and Mathlib

Lean is the language implementation and theorem prover. Its command can
check a source file, evaluate expressions in that file, and generate build
outputs when requested.

Elan is a toolchain manager. The command under `.elan/bin` can select a
compiler according to project configuration. Using an absolute path to that
launcher does not necessarily select one immutable compiler version.

Lake is the build and package tool distributed with Lean. A Lake project
records its package configuration and dependencies. Running through
`lake env` supplies the project's environment to a command.

Mathlib is a separate mathematics library. It contains much of the developed
algebra, analysis, topology, and probability used in mathematical projects.
Having Lean installed does not imply having Mathlib available.

This guide's checked examples use `Std`, which is bundled with the inspected
toolchain. The advanced chapters explain routes into Mathlib separately.
They do not claim that importing `Std` supplies real analysis or abstract
linear algebra.

The online Mathlib documentation was built with a different Lean version at
inspection time. Treat it as a discovery tool, then confirm declarations
against the exact Mathlib revision selected by your own project.

## A type is a promise about a value

The number `7`, the Boolean `true`, and the list `[2, 5, 8]` are different
kinds of values. Types describe those kinds and constrain which operations
make sense.

```lean
#check (7 : Nat)
#check (true : Bool)
#check ([2, 5, 8] : List Nat)
#check (fun n : Nat => n + 1)
```

`#check` asks Lean to display a type. It does not ask for a numerical result.
The last expression is a function from natural numbers to natural numbers.
The word `fun` introduces a function without giving it a global name.

```lean
def successorStep (n : Nat) : Nat := n + 1

#eval successorStep 8

example : successorStep 8 = 9 := by
  rfl
```

`#eval` runs the program and displays its result. The `example` supplies a
proof of a concrete equality. An unnamed `example` is useful for experiments;
a named theorem is useful when later proofs should cite the result.

Do not infer universal correctness from the displayed output `9`. A broken
function can give the right answer at one input. The proposition following
`example` also mentions only that input.

## The first algorithm: summing a list

Suppose a finite experiment produces natural-number counts. You want their
sum. A list records the values in order, and recursion processes one entry
at a time.

Mathematically, define:

$$
S([])=0,\qquad S(x::xs)=x+S(xs).
$$

The empty list has no entries, so its sum is zero. A nonempty list has a
first element `x` and a remaining list `xs`. Its sum combines the first
element with the sum of the rest.

```lean
def countSum : List Nat → Nat
  | [] => 0
  | x :: xs => x + countSum xs

#eval countSum [3, 1, 4, 1, 5]

example : countSum [] = 0 := by
  rfl

example : countSum [3, 1, 4, 1, 5] = 14 := by
  rfl
```

The vertical bars separate the possible shapes of the input. Lean knows
that a list is either empty or built from a head and a tail. The recursive
call uses the tail, which is structurally smaller than the original list.

This definition describes a total mathematical function. There is a result
for every finite list of natural numbers. No array indexing can go out of
range, because the pattern match makes the empty case explicit.

## Prove a property about every list

Appending two lists is written `xs ++ ys`. We expect the sum of an appended
list to equal the sum of the first list plus the sum of the second:

$$
S(xs\mathbin{++}ys)=S(xs)+S(ys).
$$

The proof follows the same two input shapes as the algorithm. If `xs` is
empty, the claim reduces to the behavior of zero. If `xs` has a head, use
the claim already proved for its tail.

```lean
theorem countSum_append (xs ys : List Nat) :
    countSum (xs ++ ys) = countSum xs + countSum ys := by
  induction xs with
  | nil =>
      simp [countSum]
  | cons x xs ih =>
      simp [countSum, ih, Nat.add_assoc]
```

The name `ih` stands for the induction hypothesis. It is the corresponding
statement for `xs`, the tail in the recursive case. The `simp` tactic uses
definitions and established equalities to simplify the goal.

The theorem says more than several evaluations. Its variables cover every
pair of lists, including empty lists and lists longer than any particular
test suite can enumerate.

It says less than “the whole program is correct.” It does not describe file
parsing, input validity, execution time, or an external data source. A useful
proof has a clear boundary.

## Why specifications come before automation

Imagine an algorithm called `normalize`. Does it sort values, remove repeated
values, divide by a norm, or rewrite an expression into a standard form?
The name does not provide enough information to choose a theorem.

A sorting specification should normally describe both order and preservation
of entries. A constant function returning an empty list is ordered, but it
does not sort its input correctly.

A search specification should say what a returned witness satisfies. If a
failed search means no witness exists, the proof also needs a completeness
claim. A sound search can still miss valid answers.

A numerical algorithm needs a model of its inputs and errors. A theorem
over exact integers does not silently become a theorem about floating-point
instructions. A finite experiment does not establish convergence over reals.

Write the intended claim in mathematical prose first. State the domain and
the exceptional cases. Then turn that statement into Lean and check that
the formal version still says what you intended.

## When Lean pays for its cost

Lean is especially useful when many claims depend on a shared set of precise
definitions. Changing a definition causes affected proofs to be checked
again. This exposes consequences that informal notes can overlook.

It also helps when a proof has many small cases. An arithmetic side condition
or boundary case can be easy to dismiss informally and still invalidate an
algorithm. Lean requires it to be discharged or assumed explicitly.

Reusable mathematics is another strong use case. Once a lemma states the
right general fact, many later arguments become shorter. The effort shifts
from repeating reasoning to building a dependable vocabulary.

Certificates offer a further use case. A fast external program can search
for a result, while a small verified checker establishes that the returned
certificate has the required property. Chapter 08 develops this pattern.

## When another tool should do the first job

Exploration often starts more comfortably with paper, a symbolic algebra
system, or a numerical notebook. These tools help find conjectures and
inspect examples before the formal statement is stable.

Lean does not replace judgment about which theorem matters. It can certify
a relation between assumptions and conclusions without judging whether the
model captures the scientific or mathematical question you care about.

For a large numerical search, use the tool suited to that search. Consider
bringing its result into Lean through a certificate. Recreating every search
heuristic inside the prover can add work without strengthening the claim.

For a one-off computation with no need for a general guarantee, a small
ordinary program may be enough. Lean becomes compelling when a checked
mathematical relationship is part of the desired result.

## A second algorithm: a checked Boolean decision

A Boolean result is data. A proposition is a statement. Lean can connect
them through a theorem, which makes a decision procedure useful in proofs.

Here is a decision procedure for whether a natural number is zero. Pattern
matching supplies an explicit answer for every possible input shape.

```lean
def isZeroCount : Nat → Bool
  | 0 => true
  | _ + 1 => false

theorem isZeroCount_correct (n : Nat) :
    isZeroCount n = true ↔ n = 0 := by
  cases n with
  | zero => simp [isZeroCount]
  | succ n => simp [isZeroCount]

#eval isZeroCount 0
#eval isZeroCount 12
```

The symbol `↔` means “if and only if.” The theorem proves both directions:
every accepted input is zero, and zero is accepted. These are soundness and
completeness for this small decision procedure.

The procedure is intentionally tiny. It shows the pattern without burying
the proof under an interesting but complicated search strategy. Later
chapters apply the same separation to lists, graphs, and certificates.

## Read a proof state as a local problem

In an editor, placing the cursor inside a tactic proof shows the current
context and goal. The context lists values and hypotheses you may use. The
goal is the proposition still requiring a proof.

If the context contains `n : Nat`, you have an arbitrary natural number.
If it contains `h : n = 0`, you also have evidence of a specific equality.
Those are different resources, even though both use the same colon syntax.

The tactic `intro` introduces an input or assumption from a function-like
goal. The tactic `exact` supplies a complete term for the current goal.
The tactic `apply` uses a theorem and leaves its requirements as new goals.

```lean
theorem zero_count_implication (n : Nat) :
    n = 0 → countSum [n] = 0 := by
  intro h
  simp [countSum, h]
```

After `intro h`, the goal is the sum equation and `h` is available locally.
The simplifier replaces `n` using the equality and computes the resulting
small sum. Nothing in this proof chooses a particular arbitrary `n`.

## Common mistakes in the first hour

Using `=` where you mean `:=` confuses a proposition with a definition.
An equation says two values agree. A definition introduces a name with a
body. A theorem uses both: its type may be an equation, and `:=` gives proof.

Forgetting parentheses around a type annotation can change what it applies
to. Begin with explicit annotations such as `(3 : Nat)` until the expression
is accepted. Remove unnecessary detail only after the intended type is clear.

Treating every numeral as an integer can hide a domain mistake. Natural
numbers do not include negative values, and subtraction on them is truncated.
In this domain, `3 - 5` is zero.

```lean
example : (3 : Nat) - 5 = 0 := by
  rfl

example : (3 : Int) - 5 = -2 := by
  rfl
```

Ignoring an error because later lines look correct is unsafe. An editor may
continue after an error to show more information. A complete file check must
succeed before you treat the result as a finished artifact.

Copying an online theorem name without its import is another common problem.
The name may exist in Mathlib but not `Std`, or may belong to a different
library revision. Check the source and dependency environment together.

## A small working routine

Start each session with one short definition or lemma. Run the file check
before expanding the development. A small accepted file gives a stable
point from which to diagnose the next problem.

Evaluate a few concrete inputs after writing an algorithm. Include an empty
input, a smallest nonempty input, and a boundary case. These evaluations
help find a mistaken specification before you try to prove it.

State one universal property next. Choose a property tied to the definition:
length preservation for a mapping operation, an append law for a fold, or a
witness condition for search.

Inspect the goal before choosing a tactic. If it begins with a universal
quantifier or implication, introducing inputs often helps. If the algorithm
recurses over a list, induction on that list is a natural starting point.

Name intermediate facts when they express useful mathematics. A sequence of
small claims is easier to review than a large automation call whose intended
structure is unclear.

## Exercises

### Exercise 1: separate evaluation from proof

Evaluate `countSum [2, 0, 7]`. Then prove that its value is nine. Explain why
neither action alone establishes the append theorem for arbitrary lists.

```lean
#eval countSum [2, 0, 7]

example : countSum [2, 0, 7] = 9 := by
  rfl
```

The evaluation reports a result for one expression. The proof establishes
one equality. The append theorem quantifies over two lists, so its scope is
strictly broader than either concrete check.

### Exercise 2: find the domain error

Someone expects `countSum [3 - 5, 2]` to be zero. Identify the implicit number
domain and calculate the actual result before reading the solution.

```lean
example : countSum [3 - 5, 2] = 2 := by
  rfl
```

The function expects natural numbers. The first entry is zero, so the sum is
two. If negative quantities belong in the model, change the input domain and
the corresponding definitions rather than forcing an incorrect theorem.

### Exercise 3: reuse a theorem

Prove the append property for lists whose first entries are fixed but whose
tails are arbitrary. Use the general theorem instead of starting induction
again.

```lean
example (xs ys : List Nat) :
    countSum ((2 :: xs) ++ (7 :: ys)) =
      countSum (2 :: xs) + countSum (7 :: ys) := by
  exact countSum_append (2 :: xs) (7 :: ys)
```

The theorem already covers these two lists. Specializing its inputs is the
whole proof. This is the practical payoff of stating reusable results.

## Where to go next

Chapter 02 explains what Lean checks and what information the elaborator
fills in. Read it before treating a successful automation call as a complete
explanation of trust or computation.

Chapters 03 through 05 build the proof vocabulary: logic, induction, data,
sets, relations, and finite search. Work through their examples in order if
you are new to formal proofs.

Chapters 06 through 08 focus on algorithms. They connect recursion,
termination, sorting, and arithmetic to statements about allowed inputs and
returned results.

Chapters 09 through 11 connect the same methods to wider mathematics. Their
finite executable models are starting points, and their Mathlib roadmaps
explain the additional structures needed for larger developments.

Chapter 12 turns these ideas into a research workflow. It includes the source
and evidence map, review habits, reproducibility checks, and a guide to
finding declarations without guessing their names.

## Sources and further reading

The installation observations above come from the supplied compiler's
`--version` and `--help` outputs, and the REA evidence retained with this guide.
The examples are independently compiled by the local checker.

- [Lean learning resources](https://lean-lang.org/learn/) lists the official
  books and community learning routes.
- [Lean 4.35.0 reference](https://lean-lang.org/doc/reference/4.35.0/) is the
  version-specific reference used for language questions.
- [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/)
  develops programming techniques beyond this introduction.
- [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/)
  introduces mathematics using Mathlib in its own project environment.
- [Evidence ledger](12-research-workflow-and-reference.md#evidence-ledger)
  records the inspected artifact, source boundaries, and remaining limits.

The local sources most relevant to this chapter are `Init/Data/Nat/Basic.lean`
and `Init/Data/List/Basic.lean`, relative to the bundled `src/lean/` directory.
They let you compare mathematical descriptions with actual definitions.
