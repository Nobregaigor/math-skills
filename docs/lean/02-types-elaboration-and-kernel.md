# 02. Types, elaboration, computation, and the kernel

[Previous](01-start-here.md) · [Index](README.md) · [Next](03-logic-and-proofs.md)

## The question behind a successful proof

When Lean accepts a theorem, what has happened? You wrote a mathematical
statement, perhaps with overloaded symbols and missing type arguments. You
then supplied proof instructions. Lean turned this into a precise declaration
and checked its proof against its type.

Understanding that process helps you diagnose errors. It also prevents a
common misunderstanding: a tactic does not become trustworthy because its
name sounds mathematical. Its ordinary job is to construct a term which can
be checked independently of the tactic's search strategy.

This chapter follows a small expression through the stages you can inspect.
It then explains which distinctions matter when writing mathematics and
algorithms. You do not need to implement a type checker to use these ideas.

## A map of the checking process

The diagram shows conceptual responsibilities for one declaration. Actual
processing can interleave work and check declarations asynchronously; it is
not a promise of a rigid whole-file execution order.

```mermaid
flowchart TD
  A[Source text] --> B[Parser: recognize syntax]
  B --> C[Elaborator: expand macros and infer details]
  C --> D[Core declaration and proof term]
  D --> E[Kernel: check declaration]
  C --> F[Compiler: executable code when needed]
```

The central logical judgment can be written as:

$$
\Gamma \vdash t : P.
$$

Here `Γ` is the context of available inputs and assumptions. The term `t`
has type `P` in that context. When `P` is a proposition, checking this
judgment checks the supplied evidence against the stated claim.

## Values, types, and propositions

The expression `(5 : Nat)` has type `Nat`. The proposition `5 = 5` has type
`Prop`. A proof of that proposition is itself a term whose type is `5 = 5`.
The colon consistently means “has this type,” even when the type is a claim.

```lean
#check (5 : Nat)
#check (5 = 5)
#check (rfl : (5 : Nat) = 5)

def typedFive : Nat := 5

theorem typedFive_eq : typedFive = 5 := by
  rfl
```

The declaration `typedFive` stores data. The declaration `typedFive_eq`
stores a proof. Both enter the environment under a name, but their roles
differ when code is evaluated or compiled.

Do not read `Prop` as a Boolean datatype. A Boolean is an executable value
with constructors `true` and `false`. A proposition can describe an infinite
statement for which no general decision procedure exists.

## Functions explain both programs and implications

A function consumes an input and produces an output. A proof of an
implication consumes evidence of its assumption and produces evidence of its
conclusion. Lean uses function types for both patterns.

```lean
def identityValue {α : Type} (x : α) : α := x

theorem identityProof (P : Prop) : P → P :=
  fun h => h

#check identityValue
#check identityProof
```

The braces around `{α : Type}` make that input implicit. When you apply
`identityValue` to a natural number, Lean normally infers `α` from the input.
The inference does not remove the type argument from the underlying term.

```lean
example : identityValue (17 : Nat) = 17 := by
  rfl

example : @identityValue Nat 17 = 17 := by
  rfl
```

The `@` form exposes implicit arguments. It is useful when a theorem's
arguments are unclear or when you want to see exactly which type has been
selected. Most finished proofs do not need every argument written out.

## Universes prevent a type from containing itself

Lean has a hierarchy of universes. In ordinary examples, `Nat : Type` is
enough to say that natural numbers form a type of data. Generic library
declarations often use `Type u` to avoid an unnecessary universe restriction.

The notation `Type` abbreviates `Type 0`. At the level of core sorts,
`Prop` is `Sort 0`, and `Type u` corresponds to `Sort (u + 1)`. These levels
avoid the inconsistent unrestricted rule that every type contains itself.

```lean
universe u

def universeIdentity {α : Type u} (x : α) : α := x

#check universeIdentity
#check Nat
#check Type
#check Prop
```

You rarely solve a beginner proof by manipulating universe levels directly.
When writing a general structure or theorem, preserve the universe parameters
already used by nearby library declarations. Specializing everything to
`Type` can accidentally reduce the usefulness of an abstraction.

## Dependent types record a relationship in the type

An ordinary function has a fixed output type. A dependent function can have
an output type determined by an input. The mathematical idea is familiar:
the collection of vectors of length `n` depends on the natural number `n`.

Here is a small example using bounded natural numbers. A value of `Fin n`
contains a natural number and evidence that it is less than `n`.

```lean
def firstOfNonemptyBound (n : Nat) : Fin (n + 1) :=
  ⟨0, Nat.zero_lt_succ n⟩

example (n : Nat) : (firstOfNonemptyBound n).val = 0 := by
  rfl

#eval (firstOfNonemptyBound 4).val
```

The angle brackets package the number and the proof required by its type.
The field `.val` retrieves the number. A function receiving `Fin n` can use
its bound instead of separately accepting an unrelated index and inequality.

Dependent types do not automatically solve every boundary problem. You still
need to connect an index's bound to the actual collection being indexed.
The advantage is that Lean can require that connection explicitly.

## Subtypes package data with a property

A subtype restricts a larger type by a predicate. The notation
`{n : Nat // 0 < n}` describes a natural number together with a proof that
it is positive.

```lean
def makePositive (n : Nat) : {k : Nat // 0 < k} :=
  ⟨n + 1, Nat.zero_lt_succ n⟩

def positiveValue (x : {k : Nat // 0 < k}) : Nat := x.val

theorem makePositive_spec (n : Nat) :
    positiveValue (makePositive n) = n + 1 := by
  rfl
```

This is useful for algorithms whose later stages require an invariant.
For example, a nonzero divisor or a valid bracket can travel with evidence
that its precondition holds. The proof becomes part of the interface.

There is a design choice here. A subtype can make an invariant impossible
to forget, but it can also add proof obligations at many call sites. Use it
when the property belongs to the meaning of the returned object.

## From characters to syntax

Before proving anything, Lean must parse your file. Parsing identifies the
structure of declarations, expressions, and tactic blocks. Incorrect
indentation or a missing parenthesis can prevent the intended structure from
being recognized.

Notation makes the visible expression convenient. For example, `a + b` does
not contain a fully qualified function name or every type argument. Parsing
recognizes the notation; later stages determine its meaning in context.

Macros can transform syntax before its final interpretation. Custom notation
and macros are powerful, but they also mean that the printed surface of a
statement is not the whole story. Definitions and active instances matter.

For ordinary work, start with standard notation. If a custom symbol hides an
important operation, add a plain explanation and show its defining type.
Reviewers should not need to guess what a familiar symbol means in your file.

## Elaboration fills in omitted information

Elaboration resolves names, infers implicit arguments, selects typeclass
instances, and constructs core expressions. The expected type of an
expression can guide this process.

```lean
def naturalSeven : Nat := 7
def integerSeven : Int := 7

#check naturalSeven
#check integerSeven

example : naturalSeven + 1 = 8 := by
  rfl

example : integerSeven - 9 = -2 := by
  rfl
```

The same written numeral participates in different types. An annotation can
remove ambiguity before it spreads through a larger expression. This is
often the smallest fix for a confusing inference error.

Lean may insert coercions, which are registered conversions between types.
For example, a natural number can appear in an integer expression. A coercion
does not mean those types have identical operations or boundary behavior.

```lean
def promoteCount (n : Nat) : Int := n

example : promoteCount 4 = 4 := by
  rfl
```

When a proof gets stuck on casts, first identify the type of every expression.
Then find a theorem about the conversion you actually use. Repeatedly adding
casts without understanding their direction usually makes the goal harder.

## Typeclasses choose operations and laws

Typeclasses let Lean infer structured information from a type. An addition
symbol needs an addition operation; an algorithm comparing values needs a
comparison operation. These are supplied through instances.

A class can also store mathematical laws. The following small class records
an operation with a distinguished element that is unchanged by the operation.
It is a teaching model, not a replacement for Mathlib's algebra hierarchy.

```lean
class FixedStep (α : Type) where
  base : α
  step : α → α
  step_base : step base = base

instance : FixedStep Nat where
  base := 0
  step := fun n => n
  step_base := rfl

def takeStep {α : Type} [FixedStep α] (x : α) : α :=
  FixedStep.step x

theorem takeStep_base {α : Type} [FixedStep α] :
    takeStep (FixedStep.base : α) = FixedStep.base := by
  exact FixedStep.step_base
```

The bracketed argument `[FixedStep α]` asks instance search to provide the
structure. The theorem works for any type carrying such an instance. Its
proof uses the stored law rather than inspecting the particular instance.

In a mathematical project, reuse established classes when they express the
right laws. A parallel hierarchy creates conversion work and makes library
theorems harder to apply.

## Definition equality and proved equality

Two expressions can agree because their definitions compute to the same
thing. This is often called definitional equality. It is used by the type
checker and does not require an explicit equality proof in your context.

```lean
def twiceByAdd (n : Nat) : Nat := n + n

example (n : Nat) : twiceByAdd n = n + n := by
  rfl
```

Other equalities need mathematical reasoning. Swapping the operands of
addition is a theorem, even though the result is familiar from arithmetic.
The equality proof can then rewrite an expression inside a larger statement.

```lean
theorem swapInsideSum (a b c : Nat) :
    (a + b) + c = (b + a) + c := by
  rw [Nat.add_comm a b]
```

The tactic `rw` uses a proved equality as a replacement rule. It does not
change the definition of addition. Keeping computation and rewriting distinct
helps explain why one proof succeeds with `rfl` while another needs a lemma.

## Three ways to inspect an expression

Use `#check` to inspect a type. Use `#reduce` to ask for reduction according
to the logical computation machinery. Use `#eval` to run compiled evaluation
for an executable expression.

```lean
def smallPower : Nat → Nat
  | 0 => 1
  | n + 1 => 2 * smallPower n

#check smallPower
#reduce smallPower 4
#eval smallPower 4

example : smallPower 4 = 16 := by
  rfl
```

These commands answer different questions. Two commands displaying the same
number do not make their implementation paths identical. In particular,
runtime evaluation and kernel reduction have different performance and trust
boundaries.

Some logical definitions cannot serve as executable algorithms. A theorem
may establish existence without telling a program how to find a witness.
For computation, keep an explicit construction whenever the result must run.

## Proofs and runtime data

Lean's compiler erases proof information from executable code. A subtype can
carry an invariant for checking without making that proof a runtime object
that your algorithm must traverse.

That does not make all correctness questions disappear. The compiled program
still depends on its data representation, runtime, and compiler. A theorem
about a pure function does not establish correctness of unrelated external
code or the operating system.

Proof irrelevance is a logical rule saying proofs of the same proposition
are indistinguishable for definitional equality. You normally reason about
what the proof establishes, rather than about its internal data structure.

```lean
example (P : Prop) (h₁ h₂ : P) : h₁ = h₂ := by
  rfl
```

Do not try to encode a choice between two runtime answers solely in which
proof of a proposition you have. Put computational choices in data types
such as `Bool`, `Option`, or an explicit inductive type.

## Decidability bridges propositions and computations

A value of `Decidable P` contains either a proof of `P` or a proof of its
negation. When that decision is executable, Lean can compute which branch
applies. Many finite arithmetic propositions have such instances.

```lean
#eval decide ((13 : Nat) < 21)

example : (13 : Nat) < 21 := by
  decide

example : ¬ ((21 : Nat) < 13) := by
  decide
```

For these closed examples, `decide` resolves the proposition through a
decision procedure. This does not provide a universal algorithm for all
mathematics. Infinite quantification can move a statement beyond the reach
of a practical or computable decision procedure.

Native evaluation options can speed up some decisions by changing the
checking path. This guide does not use native decision proofs in its examples.
When introducing one in a project, inspect the documented trust implications
for the exact Lean version rather than relying on an older tutorial.

## Classical reasoning and executable witnesses

Classical reasoning is useful for ordinary mathematics. It can prove a
case split without supplying a computable test for which case holds. Lean
lets you make that reasoning available locally.

```lean
theorem proposition_cases (P : Prop) : P ∨ ¬ P := by
  classical
  exact Classical.em P

#print axioms proposition_cases
```

The proof is about a proposition. A different issue arises when a program
must return an actual value. Choosing a witness from a bare existence proof
can require a noncomputable definition.

```lean
noncomputable def witnessFromExistence {P : Nat → Prop}
    (h : ∃ n, P n) : Nat :=
  Classical.choose h

theorem witnessFromExistence_spec {P : Nat → Prop}
    (h : ∃ n, P n) : P (witnessFromExistence h) := by
  exact Classical.choose_spec h
```

The specification is meaningful, but this declaration is not an executable
search routine. If an application needs the number, supply a search algorithm
and prove its result satisfies `P`, or accept an explicit witness as input.

## The kernel checks declarations, not intentions

The kernel checks core declarations according to Lean's logical rules.
It does not read your informal motivation or decide whether a named theorem
captures the intended mathematical concept.

For example, the statement “every output is nonnegative” is weak when the
output type is `Nat`. It is true for every natural-number-valued function,
including one that ignores its input entirely.

Similarly, an assumption can make a theorem vacuous. If the assumptions are
inconsistent, any conclusion follows. Review assumptions and quantifier order
as carefully as the proof body.

```lean
theorem inconsistent_input (P : Prop) (h : False) : P := by
  exact False.elim h
```

This theorem expresses a valid logical rule. It becomes a problem only if
you mistake an impossible precondition for a meaningful guarantee about real
inputs. The remedy is specification review, not a stronger tactic.

## What the bundled source confirms

The installed `Lean/Elab/Term/TermElabM.lean` contains term elaboration code
that expands macros, uses expected types, and may postpone unresolved work.
The neighboring synthetic-metavariable machinery resolves omitted pieces.

The installed `Lean/AddDecl.lean` sends declarations through a kernel-checking
path when adding them to the environment. The implementation also contains
asynchronous handling and error recovery, so the pipeline is more involved
than a single linear function call.

That error recovery explains an important practical rule: later editor output
is not evidence that an earlier error was harmless. Check the complete file's
result and diagnostics before accepting the development.

The native `kernel/` directory in this toolchain's source distribution was
empty. This investigation did not read a complete native kernel implementation
from the supplied directory. It used the available Lean sources and the
version-specific reference for the conceptual boundary.

## Inspect the statement that was accepted

Use `#print` when a declaration's body or full signature matters. A theorem
name can sound stronger than its actual type. Inspecting the declaration
makes its inputs, assumptions, and conclusion visible together.

```lean
#print typedFive_eq
#print axioms typedFive_eq
```

For this small proof, the axiom inspection reports no dependencies on axioms.
That observation concerns this declaration and its proof dependencies. It
does not mean every declaration in the entire imported environment has the
same dependency profile.

If a complex theorem prints surprising assumptions, inspect the definitions
used in its statement next. In particular, check whether a relation has been
defined in a weaker way than the mathematical prose suggests.

Use explicit type annotations when reviewing overloaded arithmetic. Reading
the visible equation without knowing whether it lives in `Nat`, `Int`, or
another structure can lead to an incorrect interpretation of its meaning.

## Exercises with worked answers

### Exercise 1: expose a hidden argument

Write an application of `identityValue` whose type argument is explicit.
Then show that the application returns its input.

```lean
example (x : Bool) : @identityValue Bool x = x := by
  rfl
```

The function's type argument is `Bool`, and the data argument is `x`.
Unfolding the identity definition makes the equality immediate.

### Exercise 2: preserve an invariant

Prove that the value returned by `makePositive` is positive. Use the stored
property instead of proving the arithmetic claim again.

```lean
example (n : Nat) : 0 < (makePositive n).val := by
  exact (makePositive n).property
```

The subtype already contains the evidence. A good interface can move proof
work to the point where data is constructed and let later callers reuse it.

### Exercise 3: choose the right inspection command

You want the input and output types of `smallPower`, then its value at six.
The appropriate requests are a type inspection followed by evaluation.

```lean
#check smallPower
#eval smallPower 6
```

Neither request proves an algebraic power law. To establish that law for every
exponent, state a quantified theorem and prove it using the recursive definition.

## Sources and next steps

Local source paths in this chapter are relative to
`~/.elan/toolchains/leanprover--lean4---v4.35.0/src/lean/`.
They describe the inspected distribution rather than a future release.

- [Type system, Lean 4.35.0](https://lean-lang.org/doc/reference/4.35.0/The-Type-System/)
  specifies sorts and the underlying type system.
- [Elaboration and compilation](https://lean-lang.org/doc/reference/4.35.0/Elaboration-and-Compilation/)
  describes the stages surrounding declaration checking.
- [Axioms](https://lean-lang.org/doc/reference/4.35.0/Axioms/) gives the formal
  language constructs and logical assumptions.
- [Validating a Lean proof](https://lean-lang.org/doc/reference/4.35.0/ValidatingProofs/)
  explains axiom inspection and stronger validation routes.
- Bundled `Lean/Elab/BuiltinEvalCommand.lean` implements the inspected `#eval`
  command and separates expression elaboration from execution.

Continue with chapter 03 to turn these mechanisms into a practical vocabulary
for implications, quantifiers, equality, and proof-producing search.
