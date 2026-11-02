# 12. A workflow for mathematical projects

[Previous](11-combinatorics-probability-and-graphs.md) · [Guide index](README.md)

## Start with the claim you want to preserve

A useful Lean project starts with a mathematical question. It may concern a
proof, an algorithm, a family of structures, or a calculation used elsewhere.
The first task is to decide which part needs a checked guarantee.

Write a short informal contract before choosing tactics. Name the inputs,
assumptions, output, and promised property. Include an example that should
satisfy the contract and a nearby example that should fail it.

For a search procedure, distinguish finding a witness from proving none
exists. For an approximation algorithm, state the error model. For an
abstract theorem, identify which algebraic or topological assumptions the
argument uses.

This chapter turns those habits into a repeatable workflow. It also records
what this guide checked, what the supplied installation revealed, and how
to extend the examples into a larger library project.

## Step 1: choose the mathematical domain

Ask which values are permitted. Counts usually belong to natural numbers.
Signed balances need integers or another signed domain. Exact ratios and
approximate machine values need different representations and theorems.

Ask which collections are finite. A list gives an explicit enumeration with
order and possible repetition. A set described by a predicate does not give
an enumeration merely because its definition is short.

Ask whether functions are total on the chosen domain. Division, inverses,
minimization, and root selection often have important exceptional cases.
Those cases must appear in the model, preconditions, or result type.

Some Lean operations are totalized: they have defined exceptional values.
For natural numbers, division by zero returns zero. This makes the operation
total, while familiar division laws still need suitable nonzero assumptions.

Do not choose a representation only because its notation looks familiar.
Choose it because its definitions and available laws match the problem.
Then document the connection to the informal mathematical objects.

## Step 2: give the smallest meaningful specification

The specification should exclude obvious wrong implementations. If it does
not, strengthen the property before spending time on the proof.

For sorting, require order and preservation of entries with multiplicity.
For a graph path, require both the right endpoints and valid edges between
successive vertices. For a minimum, require feasibility and comparison with
every allowed candidate.

For an algebraic solver, specify whether it finds one solution, every
solution, or a certificate that a particular candidate is valid. These are
different interfaces with different completeness obligations.

For numerical bounds, state whether endpoints are inclusive. Make the error
measure explicit. A small residual and a small distance to a true solution
are different properties unless a theorem connects them.

## Step 3: inspect a small instance

Compute an empty case, a smallest ordinary case, and an adversarial boundary
case. This catches mistakes in the definition before they turn into long
proof attempts.

Repeated values are important for sorting and counting. Zero is important
for divisibility and recurrences. Empty domains are important for minima,
universal statements, and probability denominators.

For graph algorithms, test a self-loop, a disconnected vertex, and a path
whose length exceeds a proposed fuel limit. The last case exposes a common
mistake: treating bounded failure as unrestricted non-reachability.

Use these computations to refine the specification. They are evidence about
the model's intended behavior, but they do not replace the universal theorem
you eventually want.

## Step 4: find existing definitions and lemmas

Search by mathematical shape as well as vocabulary. A theorem about a sum
may be expressed using a fold. A path theorem may use a reflexive transitive
closure. A minimization theorem may use an order relation rather than the
word “optimization.”

Start with the exact type of the object and operation you already have.
Inspect its namespace and the source file defining it. Nearby lemmas often
reveal the library's preferred way to state the result.

Use the official learning page to locate books, search tools, and library
references. Then check declarations in the version of the project you are
actually building. Search results are pointers, not proof that a declaration
is available under your imports.

The following commands are diagnostic requests for an existing project.
They are not additional dependencies needed by this guide:

```bash
lake env lean --version
lake env lean Main.lean
lake build
```

`lake env` uses the package environment. A direct compiler invocation can be
appropriate for this guide's bundled-library examples, while a Mathlib
project needs its dependency search paths as well.

## Step 5: make intermediate statements reusable

Split the argument where the mathematics has a useful boundary. A lemma
about one insertion step belongs before a theorem about a complete sort.
A lemma about preserving a bracket belongs before repeated bisection.

Avoid splitting a proof only to give every tactic its own name. A lemma
should express a fact you can explain without describing the tactic script.
Its statement should make sense independently of the proof that follows.

Generalize inputs when the induction needs it. An accumulator theorem often
needs a statement for an arbitrary starting accumulator, even if the public
algorithm always starts from an empty one.

This stronger internal statement can make the proof easier. It expresses
the invariant preserved by the recursive call, rather than hoping the final
special case contains enough information for induction.

## Step 6: connect recursion to the invariant

For each recursive call, ask what has changed and what remains true. Write
the invariant in terms of those values. The induction hypothesis should
match the state passed to the recursive call.

If the algorithm consumes a list tail, induction on that list often works.
If it repeatedly decreases a numerical measure, well-founded recursion or
a matching induction principle may be appropriate.

If a loop uses fuel, describe fuel as part of the interface. State what
happens when it is exhausted. A total function returning “unknown” after a
bound is honest; a false impossibility conclusion is a specification bug.

Prove termination separately from useful progress. A function that always
returns immediately terminates, but may solve none of the intended problem.
Correctness combines the right output property with the promised coverage.

## Step 7: identify the certificate boundary

Many difficult algorithms have easy-to-check answers. Factoring a large
integer may be difficult, but multiplying two proposed factors is easy.
Finding a graph path may be difficult, but checking its edges is direct.

A certificate workflow separates the producer from the checker. The producer
can use a specialized tool or heuristic. The checker verifies a candidate
against a precise predicate.

The useful theorem has this shape:

$$
\operatorname{check}(x,c)=\mathrm{true}
\quad\Longrightarrow\quad
\operatorname{Specification}(x,c).
$$

This is a soundness claim. It says that an accepted certificate is valid.
It does not say that the producer always finds a certificate or that the
checker accepts every imaginable representation of a valid result.

## A complete certificate example

Suppose a separate calculation proposes that a natural number is a product
of two factors greater than one. We can check that proposal without trusting
the method that found the factors.

```lean
structure FactorCertificate where
  left : Nat
  right : Nat
  deriving Repr

abbrev factorSpecification (n : Nat) (c : FactorCertificate) : Prop :=
  1 < c.left ∧ 1 < c.right ∧ c.left * c.right = n

def checkFactor (n : Nat) (c : FactorCertificate) : Bool :=
  decide (factorSpecification n c)

theorem checkFactor_correct (n : Nat) (c : FactorCertificate) :
    checkFactor n c = true ↔ factorSpecification n c := by
  simp [checkFactor]
```

The predicate records both lower bounds and the product equation. Checking
only the equation would accept the uninformative pair `(1, n)`. Including
the bounds makes the accepted statement correspond to a nontrivial factorization.

The keyword `abbrev` makes this predicate transparently available to instance
search. Lean can therefore find the decision procedures for its comparisons
and equation when constructing `checkFactor` and `validateFactor`.

```lean
theorem accepted_factorization (n : Nat) (c : FactorCertificate)
    (h : checkFactor n c = true) :
    ∃ a b : Nat, 1 < a ∧ 1 < b ∧ a * b = n := by
  have hc : factorSpecification n c :=
    (checkFactor_correct n c).mp h
  exact ⟨c.left, c.right, hc⟩

example : checkFactor 91 ⟨7, 13⟩ = true := by
  decide

example : checkFactor 91 ⟨1, 91⟩ = false := by
  decide

example : checkFactor 91 ⟨7, 12⟩ = false := by
  decide
```

The accepted statement deliberately avoids relying on an undeclared notion
of primality. It proves exactly the displayed existential proposition. A
larger number-theory development can connect it to its standard definition
of composite numbers with a separate theorem.

## Return a checked object rather than a bare flag

A Boolean result is useful at a boundary. Inside a proof-oriented program,
it can be useful to return the candidate together with evidence that it
satisfies the specification.

```lean
def validateFactor (n : Nat) (c : FactorCertificate) :
    Option {d : FactorCertificate // factorSpecification n d} :=
  if h : factorSpecification n c then
    some ⟨c, h⟩
  else
    none

theorem validated_factor_is_valid (n : Nat)
    (d : {c : FactorCertificate // factorSpecification n c}) :
    factorSpecification n d.val := by
  exact d.property

#eval (validateFactor 91 ⟨7, 13⟩).map (fun d => d.val.left)
#eval (validateFactor 91 ⟨7, 12⟩).map (fun d => d.val.left)
```

The successful branch returns data with its invariant. Later code can use
`d.property` directly. The unsuccessful branch returns `none`, so failure
cannot be mistaken for a valid factorization object.

This interface validates the candidate it receives. It does not parse a file
or contact an external service. If the producer sends text, parsing is an
additional boundary and should have explicit failure behavior.

## Parsing does not prove the mathematical claim

A string can be a valid numeral without being a valid factor. Separate
format validation from mathematical validation so that each failure has a
clear meaning.

```lean
def parseFactorCandidate (left right : String) : Option FactorCertificate := do
  let a ← left.toNat?
  let b ← right.toNat?
  pure ⟨a, b⟩

def parseAndCheckFactor (n : Nat) (left right : String) : Bool :=
  match parseFactorCandidate left right with
  | none => false
  | some c => checkFactor n c

/-- info: true -/
#guard_msgs in
#eval parseAndCheckFactor 91 "7" "13"

/-- info: false -/
#guard_msgs in
#eval parseAndCheckFactor 91 "seven" "13"
```

This example checks the complete small pipeline on selected strings. The
universal mathematical guarantee remains `checkFactor_correct` for a parsed
candidate. We have not proved a complete lexical specification for the
library's numeral parser here.

If a project needs that stronger guarantee, formalize the required input
grammar and connect parsing success to it. Do not infer a parser theorem
from these two evaluations.

## Review the theorem statement independently

Read the theorem without its proof. Translate every binder and connective
back into ordinary mathematics. Check the order of quantifiers and whether
each assumption has a reason to be present.

The statements “every input has some output” and “one output works for every
input” are usually very different. Lean can prove either if the assumptions
allow it, but only one may match the intended problem.

Check definitions used by the statement. A theorem about a custom predicate
called `Sorted` proves what that predicate means in the file, not what a
reader hopes the name means.

Inspect overloaded operations and coercions when number domains matter.
An equation over natural numbers can behave differently from the same
visible notation over integers or an abstract ring.

## Review the proof's dependencies

Inspect the axioms of important named theorems. This is a way to make
assumptions visible, including assumptions inherited through other lemmas.
It is not a substitute for reading the theorem's meaning.

```lean
#print axioms checkFactor_correct
#print axioms accepted_factorization
```

The standard logical principles used in ordinary Lean mathematics include
propositional extensionality, choice, and quotient soundness. Their presence
has a different meaning from a newly introduced assumption asserting the
very result you are trying to establish.

This guide introduces no new axioms in its checked examples and leaves no
proof holes. Its checker rejects unfinished-proof tokens in extracted code.
The check is a guard for this documentation, not a general proof-auditing
system for arbitrary imported packages.

For stronger validation needs, consult the version-specific proof-validation
reference. Independent checking and statement comparison address different
questions from the ordinary compilation performed for this guide.

## A reproducible project records more than source text

Record the Lean version and dependency revisions. In a Lake project, preserve
the toolchain selection and dependency manifest alongside the mathematical
source. Avoid silently updating dependencies while debugging an unrelated
proof.

Record how to build the result from a clean checkout. A proof accepted only
in a long-running editor session is not a convenient reproducible artifact.
Give a terminal command and the expected success condition.

Keep small example inputs with the implementation. They explain edge cases
and can reveal a changed definition even when a weaker theorem continues to
compile. Tests and proofs have complementary roles.

If the development uses a generated certificate, preserve the certificate,
the checking command, and the theorem connecting acceptance to the desired
property. Reproducing the expensive search may be useful, but checking the
certificate should not require trusting the search implementation.

## Moving these examples into Mathlib

Create or use a project whose Lean version agrees with its Mathlib revision.
The official community setup guide explains current project creation and
dependency retrieval. Do this in a separate project when exploring a new
version so the present guide remains reproducible.

Replace teaching models with library structures where appropriate. A custom
finite matrix representation can illustrate a multiplication algorithm, but
a Mathlib development should normally use its established matrix and linear
map interfaces.

Begin with the smallest import containing the declaration you need once the
development is stable. During exploration, a broad import can help discover
the right statement. The final build should make its dependencies clear.

The current online Mathlib index reported Lean `4.36.0-rc2` during this
investigation. That is a concrete reason not to assume every online example
works under the locally supplied `4.35.0` toolchain.

The domain chapters therefore use online documentation as a roadmap. Their
Mathlib discussion is separate from the bundled-library code checked here.
No Mathlib package was installed or compiled for this guide.

## Debug errors by their stage

A parsing error often concerns indentation, delimiters, or syntax. Reduce the
expression to a smaller example before investigating mathematical lemmas.
The parser cannot use a correct theorem to repair an unreadable declaration.

An unknown identifier often indicates a missing import, namespace, or wrong
library revision. Confirm the declaration exists in the selected environment.
Searching the entire internet again will not fix a mismatched project path.

A type mismatch often means Lean inferred a different domain or implicit
argument than intended. Add an annotation at the earliest ambiguous point.
Inspect the expected type and actual type before changing the proof strategy.

An unsolved goal means the current tactics have not constructed the required
term. Read the goal and local hypotheses. Identify the missing mathematical
step, then search for a matching theorem or prove a small helper.

## Debug slow proofs by shrinking the search

If simplification becomes slow, inspect which definitions and lemmas you
gave it. An unnecessarily broad unfolding can turn a clean abstract goal into
a large implementation expression.

If arithmetic automation struggles, isolate the arithmetic statement from
the algorithm's structural reasoning. A small local inequality can be easier
to understand and reuse than one large mixed goal.

If reduction becomes expensive, consider whether you are asking the kernel
to execute a large search. A certificate checker can reduce the amount of
computation needed for the final guarantee.

Increasing resource limits can be appropriate after understanding the work.
It should not be the first response to a mistaken induction hypothesis or
an unexpectedly expanded definition.

## Evidence ledger

This ledger records the investigation behind the guide. The observations
identify what was inspected. The interpretations explain why those facts
matter. The limits state what those observations do not establish.

### Artifact identity: observed

The inspected file was
`~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean`.
Its SHA-256 digest was:

```text
d1d9c26a539f54fe839d2aa7760bf1ac1dd76a30b26e2c9684bebf2900038fcf
```

REA reported an ARM64 Mach-O executable. The compiler's own version output
reported Lean `4.35.0`, commit
`eb6cafb7290e8bd5f2937522d8d804f58f02bafc`. These are separate observations:
the byte identity comes from inspection, while the release label comes from
running the selected command.

### Entry point and linkage: observed, then interpreted

REA procedure inventory:
`ev_a2b18251ef3a8b0ddbd58268c214d4342d11e866ef34eaab32ed8085205916b7`.
It reported `_main` at `0x100000680` and the imported-call stub at
`0x100000684`.

REA function analysis:
`ev_727a854c1d2a572b3b5cb70a67e3206034510043c4ecf2b4f6af670712293872`.
Its assembly view reported a branch to `imp___stubs__lean_main`. The
decompiler displayed a call to `lean_main`; that display is recovered
pseudocode, not the original C or Lean source.

REA Mach-O parent record:
`ev_b729892bbca6010599d37fc0169ae92aa8659a1dbd32c8dcce692b346960dee3`.
The dependency view included `libInit_shared.dylib` and the
`libleanshared` family. Its imports view associated `_lean_main` with
`libleanshared`.

Interpretation: the small executable delegates its main work to shared code.
Its entry-point disassembly is evidence for that boundary, not an inspection
of every parser, tactic, kernel operation, or runtime implementation.

The Hopper provider did not expose complete procedure body ranges. The
Mach-O import and export collections were explicitly non-exhaustive. Those
limitations remain even though the returned pages were read completely.

### Bundled sources: observed

The available source tree included `Init/`, `Std/`, and `Lean/` sources.
Files read for the pipeline explanation included `Lean/AddDecl.lean`,
`Lean/Elab/Term/TermElabM.lean`, and `Lean/Elab/BuiltinEvalCommand.lean`.
The domain chapters identify additional relevant source files.

The native `kernel/` and `shell/` directories were empty in this distribution.
Their implementations were not recovered from the executable or audited as
part of this work. No claim of a full compiler security or soundness audit
is made by this guide.

### Runtime checks: observed

The checker compiles each numbered chapter's Lean fences in order. It adds
`import Std` and an outer `ChapterNN` namespace. It rejects compilation
errors, compiler warnings, unfinished-proof tokens, and chapter sizes outside
the requested range.

The generated [verification report](verification.json) records the concrete
compiler, compiler digest, chapter sizes, block counts, and source digests.
Its results apply to that exact content and compiler. Editing a page requires
running the checker again.

The [retained REA bundle](evidence/rea-evidence.json) contains seven evidence
records. It preserves provider limitations alongside observations. The
native session was closed after the bundle was exported.

## Exercises with worked answers

### Exercise 1: repair a weak contract

An algorithm returns a natural number and claims its result is nonnegative.
Why does that contract fail to explain whether it computes a greatest common
divisor?

Every natural number is nonnegative. The contract imposes no relationship
between the inputs and output. A gcd contract needs common divisibility and
a suitable greatestness or universal-divisor condition.

### Exercise 2: interpret rejection

The factor checker rejects `(7, 12)` as a certificate for `91`. Does that
establish that `91` has no nontrivial factorization?

No. Rejection concerns this candidate. The earlier accepted certificate
`(7, 13)` already gives a nontrivial factorization. A statement about all
candidates would require a complete search or a separate impossibility proof.

### Exercise 3: distinguish representation from mathematics

A polynomial algorithm stores coefficients in a list. Another development
uses Mathlib polynomials. What theorem connects them?

Define an interpretation from coefficient lists to polynomials, including the
coefficient order. Then prove the algorithm's result agrees with polynomial
evaluation under that interpretation. Matching printed formulas is not enough.

### Exercise 4: name the unchecked boundary

A graph tool outputs a path file. A Lean function verifies a list of vertices.
Which additional claim connects the file to the function's input?

You need to describe how the file is parsed into that list and how vertex
labels are interpreted. The path checker proves a property of the list it
receives. Parsing and label mapping are additional boundaries.

## Source map and further reading

- [Lean learning page](https://lean-lang.org/learn/) locates the official
  books and other learning resources.
- [Lean 4.35.0 reference](https://lean-lang.org/doc/reference/4.35.0/)
  supplies version-specific language details.
- [Proof validation](https://lean-lang.org/doc/reference/4.35.0/ValidatingProofs/)
  explains axiom inspection and stronger checks beyond this guide's build.
- [Community project setup](https://leanprover-community.github.io/install/project.html)
  explains how to work in a dependency-aware Lean project.
- [Mathlib API reference](https://leanprover-community.github.io/mathlib4_docs/)
  helps locate structures and lemmas; check its build version before use.
- [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/)
  provides a larger mathematical development in a maintained project.

Keep the same four questions visible as a project grows: what is the claim,
what assumptions does it use, what construction or algorithm supplies the
result, and what evidence establishes the connection?
