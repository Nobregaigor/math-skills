# Dynamic programming with sufficient state

Use when a finite construction decomposes into overlapping subproblems. Define
the meaning of an entry before choosing its storage. A state is sufficient
only if histories mapped to that state have the same relevant continuations
or a proved dominance relation permits discarding one.

## Derive rather than guess the recurrence

1. Define feasible objects and the requested value: Boolean decision, one
   witness, optimum, count, or complete enumeration.
2. Partition all feasible continuations into disjoint cases when counting;
   for optimization, prove the best choice is represented by one transition.
3. Show every transition produces a legal continuation of the original state.
4. Give base cases and an acyclic dependency order. A cyclic equation needs a
   separate fixed-point/convergence argument.
5. Preserve reconstruction information if a witness, not merely its value,
   is requested. Explain ties and impossible states.

## Worked 0/1 subset-sum construction

Inputs are positive integers `a[0:n]` and an integer target `T>=0`, all encoded
in binary. Each input position can be used at most once. Define

```text
D[i,s] := a subset of the first i positions sums to s, 0<=s<=T.
D[0,0]=true; D[0,s]=false for s>0.
D[i,s] = D[i-1,s] or (s>=a[i-1] and D[i-1,s-a[i-1]]).
```

For soundness, the first branch reuses a prefix subset; the second adds the
new position to a subset excluding it. For completeness, partition any valid
subset by whether it contains position `i-1`. Induction on `i` proves both
directions. Positivity permits discarding sums above `T`; negative inputs
would invalidate that state restriction.

For `[4,7,10]`, `T=17`, the reachable sums at each prefix are

```text
i=0: {0}
i=1: {0,4}
i=2: {0,4,7,11}
i=3: {0,4,7,10,11,14,17}
```

Backtrack from `(3,17)`: include `10`, then `7`, and exclude `4`. The resulting
indexed witness has exact sum seventeen. A checker need only check distinct
valid indices and their sum; that checker does not prove unsuccessful search
is complete without the recurrence proof.

There are `(n+1)(T+1)` entries and constant many transitions per entry.
Thus the full table uses `O(nT)` Boolean/word operations and memory. This is
pseudopolynomial in binary input length: `T` can be exponential in `log T`.
Large-integer arithmetic and addressing require their own bit-cost model.

## Compression and memoization

For decision alone, keep one Boolean row and update `s=T,...,a[i]` descending.
The source entry `s-a[i]` then still represents the previous row. Ascending
updates can reuse the current item: one item `4` would incorrectly reach `8`.
Compression to `O(T)` space does not automatically preserve easy witness
reconstruction; retain decisions, recompute rows, or justify another scheme.

For recursive memoization, a correct state is `(i,s)` with the first `i`
positions decided. The remaining suffix depends on `i`. For `[2,2,5]`, target
four, current sum two at `i=1` can succeed, while the same sum at `i=2` cannot.
Memoizing only the sum merges unequal subproblems.

For counting indexed subsets, replace Boolean OR by addition and use
`C[0,0]=1`. Duplicate values at different positions are distinct choices.
Counting distinct multisets needs another specification. Counts can require
`Theta(n)` bits even when the Boolean algorithm uses constant-size values.

## Worked weighted interval scheduling

Input jobs have half-open intervals `[start,finish)` with `start<finish` and
weights. Sort by finish time. Let `p(j)` be the greatest earlier index whose
finish is at most job `j`'s start; zero means no compatible predecessor.
For an optional empty schedule define

```text
V[0]=0
V[j]=max(V[j-1], weight[j]+V[p(j)]).
```

An optimum either omits `j`, or includes it and has an optimal compatible
prefix. Replacing a suboptimal prefix improves the whole schedule, proving
the second branch. Store the branch to reconstruct a feasible schedule.

```text
jobs in finish order: [0,3):5, [1,4):6, [3,5):5, [4,7):7
p:                     0,       0,       1,       2
V including V[0]: 0,5,6,10,13
chosen jobs: [1,4) and [4,7), total 13
```

The shared endpoint is compatible under the stated convention. Sorting and
binary-search predecessors cost `O(n log n)` comparisons; the recurrence uses
`O(n)` value operations. With signed weights the empty schedule remains valid;
requiring at least one job changes the base/invalid-state treatment.

## When the state is too large

If continuations depend on a visited subset, budget, automaton state, or boundary
assignment, include it. `2^n` subset states remain exponential. A bounded-width
decomposition can reduce a boundary state to width-dependent size only after
the decomposition and separator invariant are supplied. Do not infer such a
bound from the word “dynamic programming.”

Return the state meaning, recurrence proof, evaluation order, reconstruction,
and encoding-aware cost. Use [complexity](complexity-reductions.md) for cost
classification and [verification](../methods/verify.md) for implementation work.

## Source locators

Supplied `math-skills-main` conceptual inputs:

- `research-mathematical-complexity/references/domain-playbook.md`, “Worked
  check,” target-indexed tables and binary encoding.
- `research-combinatorics/references/domain-playbook.md`, “Method branches and
  applicability,” complete/disjoint recurrence decomposition and initial values.
- `research-combinatorics/references/method-selection.md`, recurrence and
  enumeration obligations; `references/acceptance-cases.md`, symmetry changes
  the counted object.

These source inputs motivate the obligations; the interval recurrence and
worked instances above are original derivations, not executed benchmark claims.
