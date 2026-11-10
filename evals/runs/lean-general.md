# Lean general reasoning checks

Date: 2026-11-02. Artifact: `evals/lean/GeneralProofs.lean` (299 lines).
Source SHA-256: `7f5b18827c263981a7fe4d0fe6619681b10c44768b98293b0fac8c011ec8ea75`.

## Environment and actual command

Only the bundled `Std` library is imported; no Mathlib, new dependency, or
project configuration was installed. Compiler identity:

```text
Lean (version 4.35.0, arm64-apple-darwin24.6.0, commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc, Release)
```

Commands executed from the repository root:

```sh
rtk proxy ~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean --version
rtk proxy ~/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean evals/lean/GeneralProofs.lean
rtk proxy shasum -a 256 evals/lean/GeneralProofs.lean
```

The final target command exited **0**, without errors or warnings. It checked
the actual standalone source, including the application examples and expected
negative diagnostic. These are ordinary Lean kernel-checked proof terms; no
`native_decide`, custom axiom, unchecked external proof, or proof hole is used.
The finite examples use kernel-reduced `by decide`.

## Exact checked declarations and source correspondence

All exports below are in namespace `GeneralProofs`.

### `domain-formal-hidden-premise`: full generic repair pattern

`GoodInput B` is a project-owned proposition record whose sole field is
`estimate : B`. `repairHiddenPremise` has exactly this type:

```lean
{H B C : Prop} → (H → B) → (H → GoodInput B → C) → H → C
```

Its body constructs `GoodInput` from `estimate h` and actually applies the
conditional helper. An independent example applies the export at `H → C`
without adding a `GoodInput` premise to the target. A `#guard_msgs (error)`
probe attempts to use the old `helper` directly at `H → C` and requires this
actual error:

```text
error: Type mismatch
  helper
has type
  H → GoodInput B → C
but is expected to have type
  H → C
```

The guard succeeds only if this rejected elaboration diagnostic matches.
`repairHiddenPremise` has no axioms. This checks the generic logical situation
in the prompt; it does not claim to prove an unspecified concrete estimate B.
Import topology alone still proves nothing about consumption of that estimate.

### `alg-domain-subset-sum`: general recurrence and reconstruction core

`subsetDP` is an executable Boolean recurrence on arbitrary `List Nat` and
`Nat` target. Empty input is true exactly at zero. For a head `a`, the branches
are omit, or include when `a ≤ target` and recursively ask for `target - a`.
The recursion decreases the list structurally, so Lean checks termination.
It uses suffix rather than prefix orientation; each recursive call advances
an explicit original-index offset. Natural inputs include zero and duplicate
values, making the result stronger than the positive-input correctness core.

`Selection offset xs indices total` has constructors that consume exactly one
input position, either skipping it or recording `offset` once and adding its
value. Its independent meaning is exposed by `selection_semantics`: there is
a sublist of the original input tagged with increasing original indices,
whose first projections are exactly `indices` and whose second projections
sum exactly to `total`. Thus witnesses describe input positions and original
values, not merely an abstract reachable sum.

Checked exports:

- `subsetDP_correct (xs) (offset target)`:
  `subsetDP xs target = true ↔ ∃ indices, Selection offset xs indices target`.
  The induction proves both include/exclude directions for all lists/targets.
- `reconstruct_sound (xs) (offset target) (indices)`:
  `reconstruct offset xs target = some indices → Selection offset xs indices target`.
- `reconstruct_complete (xs) (offset target)`:
  `(reconstruct offset xs target).isSome = subsetDP xs target`.
- `selection_semantics`: the tagged sublist and exact sum statement above.
- `selection_bounds`: every returned index lies in
  `[offset, offset + xs.length)`.
- `selection_increasing`: the indices satisfy `List.Pairwise (· < ·)`.
- `selection_nodup`: every selection has distinct indices.

Compiled exact examples establish `Selection 0 [6,9,12,20] [1,3] 29`, the
Boolean true result, `reconstruct 0 [6,9,12,20] 29 = some [1,3]`, and distinct
indices. An exact-type application of `subsetDP_correct xs 0 target` supplies
the general entry meaning at initial offset zero.

**Scope:** this is a general verified executable recurrence and reconstruction,
not a verified O(nT) array implementation. The executable functions recompute
subproblems. Table scheduling, descending in-place updates, preservation of
reconstruction under compression, and binary-input bit complexity are outside
these declarations. This is a core-lemma subset of the complete evaluation
prompt, not a formal proof of all its algorithm-engineering claims.

### `alg-domain-memo-encoding-audit`: checked state counterexample

`memo_prefix_reachable` constructs legal prefix choices of original total 2
at consumed prefix lengths one and two in `[2,2,5]`. Their remaining suffixes
are `[2,5]` and `[5]`. `memoCollision` proves the remaining-target-two decision
is respectively true and false. `memo_sum_not_sufficient` proves there cannot
exist `cache : Nat → Bool` whose entry at current sum 2 equals both decisions.
All three exports have no axioms. This is a reachable-state counterexample,
not an arbitrary comparison of unrelated input instances.

**Scope:** the state-insufficiency portion is checked. The pseudopolynomial
versus binary-input complexity argument is not formalized here.

### `alg-domain-negative-cycle-scope`: full exact graph/walk case

`Vertex` has exactly `s,a,t`; `Edge` has exactly constructors for `s→a:0`,
`a→a:-1`, and `s→t:7`. `Walk` includes the empty walk and arbitrary edge
concatenation, with integer cost; it imposes no length bound.

- `target_walk_classification`: every walk ending at `t` starts at `s` and has
  cost 7, or starts at `t` and has cost 0.
- `exact_target_distance`:
  `Walk s t 7 ∧ ∀ c, Walk s t c → c = 7`.
- `negative_cycle_reachable`: a source-to-a walk of cost 0 and an a-to-a walk
  of cost -1 both exist.
- `negative_branch_arbitrarily_low (n : Nat)`: `Walk s a (-(n : Int))`.

These universal walk statements jointly prove the target-specific value 7
while exhibiting the source-reachable negative cycle and arbitrarily low
walk costs on its separate branch. They cover the exact graph in the prompt,
not merely walks up to a fixed number of edges. Exact-type application
examples compile for the target-distance and arbitrary-n results. No generic
Bellman-Ford implementation or graph parser is verified.

## Axiom output from the final successful target

```text
repairHiddenPremise: none
subsetDP_correct: propext, Quot.sound
reconstruct_sound: propext, Quot.sound
reconstruct_complete: propext
selection_semantics: propext
selection_bounds: propext, Classical.choice, Quot.sound
selection_increasing: propext, Classical.choice, Quot.sound
selection_nodup: propext, Classical.choice, Quot.sound
memoCollision: none
memo_prefix_reachable: none
memo_sum_not_sufficient: none
target_walk_classification: propext, Quot.sound
exact_target_distance: propext, Quot.sound
negative_cycle_reachable: none
negative_branch_arbitrarily_low: propext, Quot.sound
```

These are Lean's standard logical axioms only. The output contains no
`sorryAx`; axiom inspection is in addition to actual target compilation,
not a substitute for it.

## Actual diagnosis and repair history

1. Initial compile exited 1. The intentionally invalid old-export application
   produced the expected type mismatch, but `#guard_msgs` initially lacked its
   required expected-message documentation. That caused an additional guard
   mismatch. The diagnostic was copied into the guard and the final guard
   subsequently passed. This was a test-fixture correction, not acceptance of
   the invalid theorem application.
2. The initial witness constructor name `omit` conflicted with Lean syntax
   in tactic alternatives. It was renamed to `skip`. An attempted use of a
   nonexistent `Selection.noConfusion` simplification was replaced by explicit
   constructor inversion for the empty-list case. After these fixes the
   general recurrence/index file compiled with exit 0.
3. Adding arbitrary negative walks initially used `convert`, a tactic not
   supplied by this `Std` environment. That compile exited 1. Replacing it by
   an explicit integer equality proved with `omega`, then rewriting the walk
   proof through that equality, restored exit 0.
4. The reconstruction, tagged-sublist semantics and cache-impossibility proofs
   were added and each actual target compile exited 0. The final successful
   target includes every export listed above. Failed intermediate axiom
   reports contained elaboration-generated `sorryAx`; those reports were
   rejected and are not evidence for the delivered source.

Routes read: `skills/math-formalize/SKILL.md`, its Lean adapter, shared claim
contract, proof-dependencies-and-audit reference, and the algorithm
`dynamic-programming.md` reference. The case prompts were read from
`evals/cases/domain-foundations.json` and `evals/cases/domain-algorithms.json`.

Not formalized here: rational support reduction, cyclic derived functors,
optimized table storage, input parsing, runtime performance, or bit complexity.
