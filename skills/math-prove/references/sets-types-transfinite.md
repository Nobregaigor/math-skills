# Sets, types, cardinal maps, and transfinite constructions

Use when the missing argument concerns a cardinal comparison, a quotient,
foundational choice, or a well-founded construction. Keep equality of values,
isomorphism of structures, and equivalence of presentations distinct.

## Choose a map before manipulating cardinal symbols

An injection, surjection, and bijection supply different evidence. State the
ambient foundational assumptions before converting one kind into another.
Existence of a surjection onto a set need not give a chosen section without an
appropriate selection principle. A quotient construction needs no chosen global
representative merely to state its elements.

For countable unions, record how the component enumerations are obtained.
One explicitly given sequence of enumerators differs from a family of unrelated
existence statements when choice is restricted.

## Worked proof: two injections give a bijection

Let `f:A->B` and `g:B->A` be injective. Define subsets of `A` by

```text
A_0 = A \ g(B)
A_(n+1) = g(f(A_n))
C = union over n>=0 of A_n.
```

For `a` outside `C`, `a` belongs to `g(B)`, since `A_0` is contained in `C`.
Its preimage under the injective map `g` is unique. Define

```text
h(a) = f(a),                 if a is in C;
h(a) = the unique b with g(b)=a, otherwise.
```

To prove injectivity, two inputs in `C` use injectivity of `f`; two outside
`C` use the inverse relation to `g`. If `a` is in `C` and `a'` is outside `C`
but `h(a)=h(a')`, then `a'=g(f(a))`. Closure `g(f(C)) subset C` contradicts
`a'` outside `C`. This also handles the opposite mixed case.

To prove surjectivity, take arbitrary `b` in `B`. If `g(b)` is outside `C`,
then `h(g(b))=b`. If `g(b)` is in `C`, it cannot lie in `A_0`, so it belongs
to some `A_(n+1)`. Thus `g(b)=g(f(a))` for some `a` in `A_n`. Injectivity
of `g` gives `b=f(a)=h(a)`.

This constructs a bijection. The inverse used on the second branch is uniquely
determined; no simultaneous arbitrary selection from nonempty fibers is needed.
The argument establishes the Cantor–Bernstein theorem in the usual set setting.

## Quotients: descend the construction

For `Q=A/~`, prove `~` is an equivalence relation. To define `F:Q->B` from
`f:A->B`, prove `a~a' -> f(a)=f(a')`. Then prove the desired equation after
precomposition with the quotient map. For operations with several arguments,
check representative independence in each argument jointly or successively.

If the target is another quotient, equality of outputs may be replaced by the
target relation before descending. A normal form additionally needs coverage
and uniqueness for the equivalence classes. Termination of rewriting alone
does not provide that uniqueness.

## Well-founded and transfinite arguments

Specify a set-sized well-founded relation and the exact recursion theorem.
At a stage, recursive calls may depend only on predecessors. At a limit ordinal,
say how earlier objects are combined and verify compatibility of inclusions,
operations, or transition maps.

For an increasing transfinite chain of subobjects, a union at a limit stage
preserves a finitary closure condition because finitely many arguments occur
together at an earlier stage. Infinitary operations need a separate argument.
For a descending chain, intersections preserve some conditions but can destroy
nonemptiness or dimension; inspect the actual property rather than dualizing
the union argument by analogy.

Ordinal addition records concatenation of well-orders. `1+omega=omega`, while
`omega+1` has a largest element and is not order-isomorphic to `omega`.
Both are countably infinite as sets. Cardinal equality does not identify orders.

## Types and witnesses

A subtype stores a value together with its invariant; a dependent pair can
retain an index and indexed data. A theorem in a proof-only universe need not
provide executable data in the chosen assistant. Check elimination rules,
erasure, and any noncomputable choice before advertising an algorithm.

Universe levels and smallness are part of an interface when quantifying over
all objects or forming functor collections. Use a stated universe or class
convention rather than a purported set of all sets.

For formal carrier transport, use
[domain representations](../../math-formalize/references/domain-representations.md).
For categorical quotients or universal constructions, use
[categories and homology](categories-homological.md).

## Source trail and limits

Original synthesis using supplied `math-skills-main`:
`research-set-theory/references/domain-playbook.md`,
`research-set-theory/references/acceptance-cases.md`, and
`research-mathematical-logic/references/domain-playbook.md`.
The explicit Cantor–Bernstein derivation and quotient procedure develop the
source's cardinal-map and foundation checks. Forcing, inner-model theory, and
large-cardinal consistency need separate subject-specific arguments; this leaf
does not supply those constructions.
