# 09. Algebra, polynomials, and linear algebra

[Previous: number theory and certificates](08-number-theory-and-certificates.md)
· [Guide index](README.md)
· [Next: analysis and optimization](10-analysis-and-optimization.md)

## What this chapter gives you

Algebra has two jobs in a formal development.
It supplies laws that justify transformations.
It also supplies data representations on which algorithms run.
The two jobs meet when you prove that an implementation respects a law.

This chapter develops three small examples all the way to checked statements:

1. A structure containing an operation, an identity, and associativity.
2. Horner evaluation and a proof connecting it to a sum of powers.
3. Exact matrix multiplication and a checker for proposed linear solutions.

These examples use only the installed Lean 4.35.0 libraries.
They deliberately expose the underlying definitions.
For substantial algebra, use Mathlib's existing hierarchy and representations.
The later sections explain how to make that transition.

All `lean` blocks belong to one file, in their displayed order.
Prepend `import Std` when trying them outside the guide's checker.
Names introduced here remain available to later blocks in this chapter.
The code uses exact natural numbers and integers, never floating point.

## 1. Start from the mathematical question

Suppose a calculation repeatedly reassociates an operation:

$$
(a \star b) \star c = a \star (b \star c).
$$

The proof does not require commutativity.
It does not require an inverse.
It does not require a numerical interpretation of the objects.
Its real requirement is one operation together with associativity.

This observation tells you where to put the abstraction boundary.
Assume the laws the argument uses, and avoid assuming stronger laws by habit.
A theorem about monoids can apply to strings under concatenation.
A theorem requiring a commutative group cannot serve that purpose.

A numerical algorithm raises a different question.
Its representation must let Lean compute the operations it needs.
A theorem about an abstract ring may be perfectly valid without providing an
algorithm that enumerates elements or decides equality between them.
Keep these capabilities separate in your specification.

For example, solving a linear system can mean several different tasks:

- Verify that one proposed vector satisfies the equations.
- Find a vector when one exists.
- Prove that a satisfying vector is unique.
- Describe every satisfying vector.
- Approximate a solution under a stated error bound.

A proof of the first task does not establish the remaining tasks.
Our matrix example makes this distinction visible in its return type.

## 2. Put laws next to operations

A Lean `structure` can store functions and proofs together.
The following structure uses an explicit operation field.
This keeps notation and typeclass search out of the first example.

```lean
structure AddLaw (α : Type) where
  op : α → α → α
  neutral : α
  assoc : ∀ a b c, op (op a b) c = op a (op b c)
  left_neutral : ∀ a, op neutral a = a
  right_neutral : ∀ a, op a neutral = a
```

The name `AddLaw` is local to this lesson.
It is not a replacement for Mathlib's `Monoid` or `AddMonoid`.
The word “add” here suggests how to read the operation.
The structure itself never assumes commutativity.

Read the fields in two groups.
The first two fields provide data.
The remaining fields constrain that data.
Constructing an `AddLaw Nat` requires supplying all five fields.
Lean will reject a missing law or a proof of the wrong equation.

Here is the ordinary addition operation on natural numbers:

```lean
def natAddLaw : AddLaw Nat where
  op := Nat.add
  neutral := 0
  assoc := Nat.add_assoc
  left_neutral := Nat.zero_add
  right_neutral := Nat.add_zero
```

No induction appears here because the needed theorems already exist.
Reusing a theorem is still a proof.
The new structure stores the proof terms under the appropriate fields.
The kernel checks that each field has the required type.

An explicit structure parameter is useful when comparing two operations on the
same carrier type.
For example, natural addition and natural multiplication have different neutral
elements even though both use `Nat` as their underlying type.
An explicit parameter makes that distinction impossible to miss.

Typeclasses reduce repeated parameter passing once the intended structure is
clear from the context.
They do not change the logical role of the laws.
A typeclass field containing associativity is still evidence of associativity.

## 3. Prove a fact at the right level

An identity element is unique.
The proof should depend only on the identity laws it actually uses.
Let `e` be any left identity for the stored operation.
Then

$$
e = e \star 0 = 0.
$$

The first step uses the stored right identity law.
The second step uses the proposed left identity law for `e`.
The neutral element need not be a literal number.

```lean
theorem neutral_unique {α : Type} (A : AddLaw α) (e : α)
    (h : ∀ a, A.op e a = a) : e = A.neutral := by
  calc
    e = A.op e A.neutral := (A.right_neutral e).symm
    _ = A.neutral := h A.neutral
```

The implicit type parameter `{α : Type}` is inferred from `A` and `e`.
The parameter `h` is a function from elements to equality proofs.
Applying it to `A.neutral` produces exactly the final equation.

Notice that the proof does not use `A.assoc`.
That is useful information about the theorem's assumptions.
A production library might generalize the theorem to a weaker structure.
For this lesson, the larger structure keeps the example readable.

Do not erase a hypothesis merely because one proof does not mention it.
First check whether the surrounding theorem statement can be generalized safely.
Changes to a hierarchy can affect inference and many downstream declarations.
Local mathematical minimality and library maintenance are related but distinct.

## 4. Represent a polynomial for computation

Consider

$$
p(x) = 3 + 4x + 5x^2.
$$

We store its coefficients in increasing order of degree:

```text
[3, 4, 5]
```

The first coefficient is the constant term.
The second coefficient multiplies the first power.
The final coefficient multiplies the second power.
The empty list represents the zero polynomial for evaluation purposes.

This representation allows trailing zeroes.
The lists `[3]` and `[3, 0]` therefore have the same evaluation at every input.
They are nevertheless different lists.
That distinction matters if you later want polynomial equality.
An evaluator alone does not provide a canonical polynomial representation.

Mathlib's polynomial type handles the algebraic representation problem.
Our list representation serves a smaller purpose: explaining one algorithm and
proving its evaluation equation without importing a large algebraic library.

## 5. Horner's algorithm

Rearrange the example as

$$
p(x) = 3 + x(4 + x(5 + x\cdot 0)).
$$

This avoids computing each power separately.
The recursion follows the coefficient list directly.
For an empty list the answer is zero.
For `c :: cs`, evaluate the tail, multiply by `x`, and add `c`.

```lean
def horner (x : Nat) : List Nat → Nat
  | [] => 0
  | c :: cs => c + x * horner x cs

#guard horner 2 [3, 4, 5] = 31
```

`#guard` checks the displayed concrete result.
It is a useful regression check for coefficient order.
It does not prove correctness for all coefficient lists.
The general theorem comes next.

For a list of length `n`, this version performs `n` recursive steps.
At the source level, each nonempty step has one multiplication and one addition.
That is an arithmetic operation count, not a machine running-time theorem.
Natural number operations become more expensive as their operands grow.
A bit-complexity analysis must account for those growing sizes.

The implementation also retains recursive calls on the evaluation stack.
An accumulator version can change the execution behavior.
A conventional single-value Horner accumulator needs reversed traversal or
a different coefficient order. Another design can keep both a running sum
and the current power, processing these coefficients from left to right.
State the order before comparing two implementations.

## 6. A small boundary theorem

Evaluation at zero returns the constant coefficient.
If the coefficient list is empty, return zero.
Lean already provides `List.headD` for precisely that defaulting behavior.

```lean
theorem horner_zero (cs : List Nat) : horner 0 cs = cs.headD 0 := by
  cases cs <;> simp [horner]
```

The proof splits into the two constructors of a list.
In the empty case both sides reduce to zero.
In the nonempty case multiplication by zero removes the tail.
The simplifier uses existing natural number laws to finish both cases.

This is a useful model for early tests of a new definition.
Choose boundary values that expose representation choices.
For polynomial evaluation, zero exposes the constant term.
The empty list exposes the chosen identity value.
A list with one coefficient exposes whether the algorithm shifts degrees.

## 7. State the direct mathematical evaluator

To compare Horner evaluation with a sum of powers, define a reference evaluator.
The parameter `k` tells the evaluator the degree of the next coefficient.

$$
E(x,k,[c_0,\ldots,c_{n-1}])
  = \sum_{i=0}^{n-1} c_i x^{k+i}.
$$

The recursion increments `k` at every step.
This is a specification written as executable code.
It is intentionally close to the displayed sum.

```lean
def shiftedEval (x k : Nat) : List Nat → Nat
  | [] => 0
  | c :: cs => c * x ^ k + shiftedEval x (k + 1) cs
```

The reference evaluator is not declared to be faster.
It computes powers in the recursive branches.
Its role is to state the meaning of the coefficient list clearly.
A proof can connect an efficient program with a less efficient specification.
Both programs remain executable.

## 8. Strengthen the induction statement

A direct proof of `horner x cs = shiftedEval x 0 cs` soon encounters degree one
in the recursive branch.
The induction hypothesis with degree zero alone is too weak.
The remedy is a stronger theorem that works at every starting degree:

$$
E(x,k,cs) = x^k H(x,cs).
$$

The proof generalizes `k` before induction.
Its induction hypothesis can therefore be used at `k + 1`.
This is a mathematical design step, not a tactic trick.

```lean
theorem shiftedEval_factor (x k : Nat) (cs : List Nat) :
    shiftedEval x k cs = x ^ k * horner x cs := by
  induction cs generalizing k with
  | nil => simp [shiftedEval, horner]
  | cons c cs ih =>
    simp only [shiftedEval, horner, ih, Nat.pow_succ, Nat.mul_add]
    ac_rfl
```

The empty case is an equality between two zeroes.
The nonempty case uses the induction hypothesis on the tail.
`Nat.pow_succ` expands the extra exponent.
`Nat.mul_add` distributes multiplication over addition.
`ac_rfl` then checks equality using associativity and commutativity.

That last tactic is appropriate here because natural multiplication and addition
have the required laws.
Do not carry the same proof unchanged into a noncommutative coefficient system.
There, the order of factors can affect the result.
You may need a different specification or a commutation hypothesis.

Now specialize the stronger theorem to degree zero:

```lean
theorem horner_spec (x : Nat) (cs : List Nat) :
    horner x cs = shiftedEval x 0 cs := by
  simpa using (shiftedEval_factor x 0 cs).symm
```

This theorem is the general correctness result for our evaluator.
It quantifies over all natural inputs and every finite coefficient list.
It says nothing about negative coefficients, rational inputs, or rounding.
Those extensions require an appropriate coefficient type and its algebraic laws.

## 9. From a list evaluator to Mathlib polynomials

For a research development, decide whether you need the coefficient list itself
or the mathematical polynomial it denotes.
List algorithms are useful for parsing and efficient evaluation.
Polynomial objects are useful for roots, divisibility, degree, and algebraic maps.
Often a project needs both, joined by a representation theorem.

Mathlib exposes polynomial evaluation through `Polynomial.eval` and `eval₂`.
The latter makes the coefficient map explicit.
Consult the [official evaluation definitions](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Algebra/Polynomial/Eval/Defs.html)
for their exact assumptions and current theorem statements.

A practical migration proceeds in four steps:

1. Pin a Mathlib revision with a compatible Lean toolchain.
2. Define how a coefficient list denotes a Mathlib polynomial.
3. Prove that list evaluation agrees with polynomial evaluation.
4. Use the polynomial API for later mathematical results.

The documentation link describes the current online library.
The code in this chapter was checked against the local Lean 4.35.0 installation.
Those are different evidence boundaries.
The online Mathlib build can use a newer Lean version than 4.35.0.
No Mathlib example in this chapter is claimed to have been compiled locally.

## 10. Exact vectors with two coordinates

A fixed two-coordinate vector is enough to explain the next proof pattern.
Using `Int` permits negative coordinates without any rounding model.
The structure stores coordinates explicitly.

```lean
structure Vec2 where
  x : Int
  y : Int
  deriving Repr, DecidableEq

def dot2 (u v : Vec2) : Int := u.x * v.x + u.y * v.y

def add2 (u v : Vec2) : Vec2 := ⟨u.x + v.x, u.y + v.y⟩
```

`deriving Repr` allows readable printed values.
`deriving DecidableEq` supplies a procedure deciding equality of vectors.
Neither derivation supplies an abstract vector-space structure.
We have defined a concrete data type and concrete operations.

The dot product distributes over addition in its first argument:

$$
(u+v)\cdot w = u\cdot w + v\cdot w.
$$

The formal proof expands the definitions and uses integer distributivity.
After that expansion, the remaining problem is linear rearrangement of sums.

```lean
theorem dot2_add_left (u v w : Vec2) :
    dot2 (add2 u v) w = dot2 u w + dot2 v w := by
  simp only [dot2, add2, Int.add_mul]
  omega
```

`omega` is not proving a general nonlinear identity here.
The multiplication terms have already been expanded.
It sees those repeated products as integer expressions within an additive goal.
This division of work makes the proof predictable.

For larger algebraic expressions in a Mathlib project, `ring` can often normalize
commutative polynomial expressions directly.
Choose tactics according to the mathematical structure of the remaining goal.
A failed linear arithmetic tactic may be telling you that an algebraic rewrite
is still missing.

## 11. Matrix multiplication without hidden dimensions

Our matrix representation has four integer entries:

```lean
structure Mat2 where
  a00 : Int
  a01 : Int
  a10 : Int
  a11 : Int
  deriving Repr, DecidableEq

def identity2 : Mat2 := ⟨1, 0, 0, 1⟩

def matMul2 (A B : Mat2) : Mat2 :=
  ⟨A.a00 * B.a00 + A.a01 * B.a10,
   A.a00 * B.a01 + A.a01 * B.a11,
   A.a10 * B.a00 + A.a11 * B.a10,
   A.a10 * B.a01 + A.a11 * B.a11⟩
```

Every output entry is a row-column dot product.
The order of arguments matches the conventional product `AB`.
Dimensions cannot mismatch because the type permits only two-by-two matrices.
That convenience is also the representation's main restriction.

A small theorem checks the right identity law for every matrix:

```lean
theorem matMul2_identity (A : Mat2) : matMul2 A identity2 = A := by
  cases A
  simp [matMul2, identity2]

#guard matMul2 ⟨1, 2, 3, 4⟩ ⟨5, 6, 7, 8⟩ = ⟨19, 22, 43, 50⟩
```

The theorem covers arbitrary integer entries.
The guard checks one ordinary numerical product.
Together they serve different purposes: a general law and a concrete wiring check.
A transposed entry in an implementation may be easier to notice in the latter.

For arbitrary dimensions, a better mathematical representation is a function
from a row index and a column index to an entry.
Finite index types then describe which sums occur in multiplication.
Mathlib's [matrix definitions](https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/Matrix/Defs.html)
provide this representation and entrywise equality tools.

## 12. Separate finding a solution from checking one

Let `A` be a matrix, `b` a target vector, and `x` a candidate solution.
The certificate condition is

$$
Ax=b.
$$

A checker need not know how the candidate was found.
It can verify a result produced by hand, by a computer algebra system, or by a
separate search program.
For exact integer arithmetic, the equality test has an exact meaning.

```lean
def apply2 (A : Mat2) (v : Vec2) : Vec2 :=
  ⟨A.a00 * v.x + A.a01 * v.y,
   A.a10 * v.x + A.a11 * v.y⟩

def solves2 (A : Mat2) (b x : Vec2) : Bool := decide (apply2 A x = b)

theorem solves2_sound (A : Mat2) (b x : Vec2)
    (h : solves2 A b x = true) : apply2 A x = b := by
  simpa [solves2] using h

#guard solves2 ⟨2, 1, 1, 3⟩ ⟨7, 11⟩ ⟨2, 3⟩
#guard !solves2 ⟨2, 1, 1, 3⟩ ⟨7, 11⟩ ⟨3, 2⟩
```

The soundness theorem turns acceptance into the mathematical equation.
It does not prove that a candidate exists.
It does not prove that the candidate is unique.
It does not claim the matrix is invertible over the integers.
Those are separate properties with separate assumptions.

## 13. Choosing the larger linear algebra API

A matrix is a coordinate representation of a linear map.
A linear map is often the better starting point for a coordinate-free theorem.
Use matrices when entries, determinants, or an explicit algorithm matter.
Use linear maps when kernels, images, composition, and subspaces matter.
Connect the two through a chosen basis when needed.

Over the integers, solving equations differs from solving over a field.
Division by a nonzero integer may leave the integers.
Gaussian elimination over a field can divide by pivots.
An integer algorithm needs divisibility reasoning or another representation.
State the coefficient domain before stating solvability.

For a floating-point solver, `Ax = b` is usually the wrong acceptance condition.
You may need a residual bound and a model of arithmetic error.
A small residual alone does not guarantee a small solution error.
The conditioning of the system also matters.
An exact checker and a numerical verifier answer different mathematical questions.

## 14. Worked exercises

**Exercise 1.** Why does the identity uniqueness proof omit associativity?

Both equalities use only a left identity and a right identity.
No expression containing three operands needs reassociation.
This explains why a weaker interface can support the same theorem.

**Exercise 2.** What does `[0, 1]` represent in the Horner encoding?

It represents `0 + 1x`, so its value at `x` is `x`.
The answer tests that coefficients are stored in increasing degree order.
A descending-order convention would interpret the same list differently.

**Exercise 3.** Does `horner_spec` prove equality of two coefficient lists?

No. It proves equality of two evaluations for the same coefficient list.
Even equality of evaluations at one input would be too weak to identify a
polynomial. Distinct polynomials can agree at a particular input.

**Exercise 4.** Can the linear checker certify uniqueness?

No. Acceptance gives one equality `Ax = b`.
To certify uniqueness, additionally prove that `A` has trivial kernel over the
chosen scalar domain, or provide another sufficient condition.

**Exercise 5.** Which part changes first for rectangular matrices?

The representation must carry separate row and column index types.
The multiplication interface then shares the inner index type between factors.
This makes dimension compatibility part of the type rather than a runtime test.

## 15. Evidence and next steps

The executable blocks use Lean 4.35.0 with `import Std`.
The local source tree is
`~/.elan/toolchains/leanprover--lean4---v4.35.0/src/lean`.
Relevant files include `Init/Data/Nat/Basic.lean`,
`Init/Data/Nat/Lemmas.lean`, and `Init/Data/Int/Lemmas.lean`.
Those files supply the arithmetic laws used by the checked proofs.

The Mathlib links are navigation routes for a separate, pinned Mathlib project.
Their displayed APIs should be checked against that project's own revision.
This chapter establishes exact finite algorithms and their stated theorems.
It leaves general polynomial algebra and arbitrary-dimensional linear algebra to
the established library interfaces described above.

[Continue to analysis and optimization](10-analysis-and-optimization.md).
