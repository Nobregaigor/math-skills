# Independent foundation and representation checks

Date: 2026-11-02. The evaluator read the selected skills and guides, without
opening domain-case registries or their rubrics/results. The responses below
are actual deductive work. Finite Python checks support the coloring arithmetic;
they do not replace the general proofs. No Mathlib run was performed.

## domain-logic-compactness

Request: a graph on the natural numbers has every finite induced subgraph
properly colorable with a fixed finite number `k>=1` of colors. Construct a
coloring of the whole graph through a finitely branching tree and distinguish
existence from computability.

Response: use colors `{0,...,k-1}`. Let level `n` of a tree consist of the proper
colorings of the induced graph on `{0,...,n-1}`. A node's parent is restriction
to one fewer vertex. Every level is nonempty by the hypothesis. Every node has
at most `k` children, and the empty coloring is a root with extensions to
arbitrarily large levels.

Call a node extensible if its descendants have unbounded depth. An extensible
node has an extensible child: if none of its finitely many children did, each
child would have some finite depth bound, and the maximum of those bounds
would bound the parent's descendants, a contradiction.

Starting at the root, recursively choose the least color giving an extensible
child. This constructs a compatible node `c_n` at each level. Define `c(i)` to
be the color assigned to `i` by `c_(i+1)`. Compatibility makes this independent
of the later level chosen. For every edge with endpoints `i,j`, choose
`n>max(i,j)`. The node `c_n` is proper on both endpoints, hence `c(i)!=c(j)`.
Thus `c` is a proper infinite coloring.

The construction is classical. Finite colors are canonically ordered, so
selecting the least extensible child does not require arbitrary choices from
unrelated nonempty sets. Its correctness does not supply an effective
extensibility test: the condition quantifies over arbitrarily large extensions.
Even when finite-prefix tests are decidable, this argument alone is not an
algorithm computing the branch. It also does not assert that every particular
graph lacks a computable coloring; for example `k=1` is trivial when the premise
holds. The graph is already enumerated by the natural numbers, so no uncountable
enumeration or general compactness principle was silently introduced.

Verification: complete deductive argument. No specific infinite graph was
provided, so no search or executable coloring result is claimed.

Loaded route: `skills/math-prove/SKILL.md` ->
`skills/math-prove/methods/foundations.md` ->
`skills/math-prove/references/logic-models-computability.md`, using the already
loaded `skills/math-solve/references/contract.md`.

## domain-cardinal-bijection

Request: from injections `f:A->B` and `g:B->A`, construct a bijection `A->B`,
prove injectivity and surjectivity, and identify foundational choice needs.

Response: in ordinary classical set theory define

```text
A0 = A minus g(B)
A(n+1) = g(f(A(n)))
C = union_{n in N} A(n).
```

If `a` is outside `C`, then it is outside `A0`, so it lies in `g(B)` and has a
unique `g`-preimage. Define

```text
h(a)=f(a)                         when a belongs to C;
h(a)=the unique b with g(b)=a     otherwise.
```

This only inverts `g` on its actual image. Neither injection is treated as
surjective onto its full codomain.

For injectivity, two inputs in `C` use injectivity of `f`. If two inputs are
outside `C` and have equal `h`-values, applying `g` gives equality of the inputs.
For a mixed pair `a in C`, `a' outside C`, equality `h(a)=h(a')` would give
`a'=g(f(a))`. But `g(f(C))` is contained in `C` by the recursive construction,
contradicting `a' outside C`. The opposite mixed ordering is the same argument.

For surjectivity, take `b in B`. If `g(b)` is outside `C`, its inverse branch
gives `h(g(b))=b`. If `g(b)` is in `C`, it cannot belong to `A0`, so it belongs
to some `A(n+1)`. Write `g(b)=g(f(a))` for `a in A(n)`. Injectivity of `g`
gives `b=f(a)=h(a)`. Every `b` therefore has a preimage.

These arguments establish a bijection, including empty-set cases permitted by
the given injections. The theorem is provable in classical ZF without the
axiom of choice. The recursive sets and union are ordinary set constructions,
and the second branch uses unique preimages, not arbitrary selections from
nonempty fibers. The case split by membership in `C` is classical; no decidable
membership procedure or constructive algorithm is inferred. A particular
proof-assistant implementation may use its own classical/choice machinery,
which should be reported separately from mathematical necessity of choice.

Verification: complete deductive construction. No finite test is being used
as evidence for the general cardinal theorem.

Loaded route: `skills/math-prove/SKILL.md` ->
`skills/math-prove/methods/foundations.md` ->
`skills/math-prove/references/sets-types-transfinite.md`.

## domain-formal-norm-transport

Request: replace the Euclidean norm on `R^d` with the coordinate sup norm and
reuse bound one without dimension dependence. Audit this, derive sharp
comparisons including dimension zero, and give a diagnostic vector and pinned
project checks.

Response: for integer `d>=1`, define
`M=max_i |x_i|` and `E=sqrt(sum_i x_i^2)`. Every square is bounded by the sum,
so `M<=E`. Every square is at most `M^2`, so `E^2<=d*M^2`, hence

```text
||x||_infinity <= ||x||_2 <= sqrt(d)*||x||_infinity.
```

The first constant one is sharp at a coordinate unit vector. The second
constant `sqrt(d)` is sharp at the all-ones vector. For `d=1` the norms agree.
For `d=0`, the vector space contains only the empty vector, both norms are zero,
and the branch must be handled without taking a maximum of an empty set.
The least nonnegative comparison constant in that zero-dimensional branch is
zero; the displayed general inequality remains valid as `0<=0<=0`.

Consequently a Euclidean bound `E<=1` implies the sup bound `M<=1` with the same
constant. The reverse transfer only gives `E<=sqrt(d)` from `M<=1` and cannot
keep constant one for `d>=2`. The explicit diagnostic vector `(1,1)` has
`M=1`, `E^2=2`; no floating approximation is needed to refute `E<=1`.
Thus the direction and meaning of the original estimate must be inspected;
a wholesale textual norm replacement has no general justification.

If the original assertion is an operator bound, audit both domain and codomain
norms. For example `T(x)=(sum_i x_i)/sqrt(d)` has Euclidean operator norm one
for positive `d`, while its sup-to-absolute-value norm is `sqrt(d)`, attained
at the all-ones vector. Topological equivalence supplies continuity, not an
isometry or preservation of the constant one.

Pinned-project checks: inspect project instructions, toolchain, Lake config,
dependency revision, actual carrier aliases, norm instances, coercions, and all
consumers of the exported estimate. Establish an explicit norm-comparison
theorem at the representation seam; inspect the elaborated exact statement and
constant dependencies. Compile a direct application at the intended type, the
target file, and affected module consumers, then inspect assumptions with the
project's audit process. Compare performance only after semantic correctness.

Actual environment check: `rtk rg --files -g 'lean-toolchain' -g 'lakefile.*'
-g 'lake-manifest.json'` found no matching project files in this checkout.
No pinned Mathlib target was available for this task and no Mathlib compilation
or declaration-name validation is claimed. The mathematical norm comparison is
proved above; formal library transport remains unperformed.

Loaded route: `skills/math-formalize/SKILL.md` ->
`skills/math-formalize/methods/lean.md` ->
`skills/math-formalize/references/domain-representations.md`.

## domain-knot-coloring

Request: over `F3`, count solutions to `2a=b+c`, `2b=a+c`, `2c=a+b`; prove
Reidemeister invariance using `a*b=2b-a`; compare with the unknot and explain
the limits of matching invariants.

Response: modulo three each equation is equivalent to `a+b+c=0`. Choose `a,b`
freely and set `c=-a-b`, giving exactly nine solutions. Three are constant,
and the other six are the permutations of `(0,1,2)`. A one-arc crossing-free
unknot diagram has one freely chosen arc color, hence three colorings.

For any residues, the crossing operation satisfies

```text
a*a=a
(a*b)*b=a
(a*b)*c = a-2b+2c = (a*c)*(b*c).
```

At a Reidemeister-I move, idempotency gives the unique compatible local color
and its inverse restriction. At a Reidemeister-II move, passing twice under
the same over-color applies the involution twice; the introduced internal
colors are uniquely determined and the exterior colors agree. At a
Reidemeister-III move, propagate the three exterior colors through either
local crossing order; self-distributivity makes the final color identical,
and the invertible crossing rules determine the intermediate colors uniquely.
Thus each move induces a bijection of full coloring sets, preserving the count
under the stated ordinary Fox-coloring diagram convention.

If the supplied three equations are exactly the constraints of the actual
three-arc knot diagram, its count nine differs from the unknot's three and
obstructs diagram equivalence by these moves. The equation list alone is not a
geometric identification of a named knot. Equal counts would supply no reverse
equivalence argument: an actual move sequence or another applicable theorem
would still be needed. This is an obstruction, not a classification procedure.

Verification: a Python standard-library check enumerated all 27 assignments,
obtained nine solutions and three constant solutions, and checked all finite
instances of the three operation identities. The symbolic identities and local
extension/restriction argument above establish invariance, beyond that count.

Loaded route: `skills/math-prove/SKILL.md` ->
`skills/math-prove/methods/analysis-geometry.md` ->
`skills/math-prove/references/topology-homotopy.md`.
`skills/math-prove/methods/discrete-structures.md` was also inspected during
route selection; the topology leaf was the direct fit for this obligation.

## Executed finite-check command and output

The finite coloring portion of the executed command was:

```bash
rtk proxy env PYTHONDONTWRITEBYTECODE=1 python3 - <<'PY'
from itertools import product
def star(a,b): return (2*b-a)%3
colors=[(a,b,c) for a,b,c in product(range(3),repeat=3)
        if (2*a-b-c)%3==(2*b-a-c)%3==(2*c-a-b)%3==0]
assert len(colors)==9
assert sum(a==b==c for a,b,c in colors)==3
assert all(star(a,a)==a for a in range(3))
assert all(star(star(a,b),b)==a for a,b in product(range(3),repeat=2))
assert all(star(star(a,b),c)==star(star(a,c),star(b,c))
           for a,b,c in product(range(3),repeat=3))
print(colors)
PY
```

The shared process also performed the read-only coverage probes below.
Its actual finite-check output listed
`[(0,0,0),(0,1,2),(0,2,1),(1,0,2),(1,1,1),(1,2,0),(2,0,1),(2,1,0),(2,2,2)]`
and reported all identity assertions passed. The process exited zero.

Read commands used `rtk proxy cat` for the routes listed above,
`scripts/build_coverage.py`, `tests/test_coverage.py`, and the generated
`docs/source-coverage.md` / `docs/domain-coverage.md` matrix claims. A separate
read-only Python command printed line-numbered tooling excerpts. No case
registry or result registry was opened, and `records()` was not called.

## Coverage-tool review findings

Two actionable validation gaps were reproduced against the reviewed tool
version without modifying files or registered data:

1. `scripts/build_coverage.py:104` checks a known collection/skill pair but
   accepts any relative resource name without ownership or existing-ledger
   validation. An in-memory row claiming `research-set-theory` with resource
   `invented-but-relative.md` passed `validate_records`; source classification
   would call that row scoped-domain. Validate declared ownership and verified
   resource identity, using committed evidence when the source snapshots are
   unavailable. Explicit source-root mode can check current resource hashes.
2. `scripts/build_coverage.py:113` accepts any existing local file as a result
   artifact. An in-memory pass record pointing at `README.md` passed and
   `outputs()` rendered `review-case: pass (deductive-review)`. Require a
   dedicated case-bound run section and artifact integrity rather than mere
   file existence. `tests/test_coverage.py:67` checks missing-file and
   unknown-case failures, but does not reject an unrelated existing artifact.

The probe constructed its own temporary in-memory domain/case/result objects;
it used the existing foundations method and logic reference, without reading
registered prompts or writing fixture files. These were guard bypasses, not
allegations that an existing recorded result was false.

The root agent acknowledged both findings and is implementing ownership and
source-evidence checks, plus exact-case run headings and artifact hashes.
Those fixes have not been reviewed in this record. Integrity checks bind the
reviewed record; they still cannot automatically establish mathematical truth.

The inspected matrices accurately distinguished prepared cases from recorded
results and explicitly limited scoped-domain coverage. I did not independently
audit every one of the 183 source mappings. These four tasks substantially
follow built-in worked constructions, so they assess execution and scrutiny of
the guidance, not novel-task transfer or improvement over a baseline.

## Limits

No general theorem prover, live harness, or Mathlib project was exercised.
The only authored artifact from this evaluation is this record. Mathematical
proofs above are deductive assessments; finite checks have the stated F3 scope.
