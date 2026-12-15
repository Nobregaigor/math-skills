# From pseudocode to code: hazards and tests

Use when a proved construction is being implemented, reviewed, or debugged.
A proof covers the pseudocode's mathematical operations; each row below is a
place where real operations differ from them. For language rules, read
[program semantics](../../math-code/references/program-semantics.md).

## Hazards that survive a correct proof

| Hazard | What goes wrong | Guard |
| --- | --- | --- |
| Index arithmetic | Off-by-one at an interval end; a loop that stops making progress | One interval convention, stated as the loop invariant |
| Fixed-width integers | Sums, products, midpoints, and differences leave the range | Bound every intermediate value, or widen the type |
| Comparator | Not a strict weak ordering; inconsistent with equality or hashing | Compare with `<` on a key; test irreflexivity and transitivity |
| Hash tables | Expected-time bounds fail on adversarial keys; iteration order is unspecified or varies per run | State the key distribution; sort before any order-dependent output |
| Floating-point keys and tests | Equal reals compare unequal; NaN breaks ordering | Exact or integer keys; a stated tolerance policy |
| Mutation during iteration | Skipped or repeated elements, invalidated iterators | Iterate over a snapshot, or collect changes and apply them after |
| Shared mutable state | A memo key or default argument aliases an object that later changes | Immutable keys; copy at the boundary |
| Stale heap entries | An outdated priority is processed as current | Skip on pop when the entry disagrees with the stored value |
| Recursion depth | Linear-depth recursion exhausts the stack | Explicit stack, or a proved logarithmic depth |
| Hidden cost | A library call inside a loop is linear, so the loop is quadratic | Cost every call in the loop body from its documentation |

## Worked binary search

Find the first index whose value is at least `x` in a sorted array `a` of
length `n`; return `n` if there is none.

```text
lo = 0; hi = n
while lo < hi:
    mid = lo + (hi - lo) / 2      # integer division
    if a[mid] < x: lo = mid + 1
    else:          hi = mid
return lo
```

The invariant is: every index below `lo` holds a value less than `x`, and
every index from `hi` up holds a value at least `x`. It holds at the start
because both ranges are empty. Since `lo <= mid < hi`, the read is in bounds,
sortedness extends the comparison at `mid` to the whole side it settles, and
`hi - lo` strictly decreases. At exit `lo = hi` is the answer. The same
argument fails for the variant `lo = mid`: with `hi = lo + 1` the interval
stops shrinking.

Writing `mid = (lo + hi) / 2` is the same number mathematically and a defect
in 32-bit arithmetic: for `lo = 1500000000`, `hi = 2000000000` the sum is
`3500000000`, above `2^31 - 1`. The displayed form computes `1750000000`
without leaving the range. A comparator written `return a - b` fails the same
way: `2000000000 - (-2000000000)` wraps to a negative value and reports the
larger number as smaller.

## Worked heap with stale entries

A binary heap without a decrease-key handle is commonly used by pushing a new
`(distance, vertex)` pair on each improvement:

```text
dist[s] = 0; push (0, s)
while heap not empty:
    (d, u) = pop minimum
    if d > dist[u]: continue      # stale: u was improved after this push
    for each edge u -> v of weight w >= 0:
        if d + w < dist[v]:
            dist[v] = d + w; push (dist[v], v)
```

For edges `s->b:5`, `s->a:2`, `a->b:1`, the heap holds `(5,b)` and later
`(3,b)`. The pop of `(3,b)` settles `b`; the later pop of `(5,b)` is skipped.
Correctness is the usual settled-label argument applied to the first pop of
each vertex. The cost changes: the heap can hold one entry per edge, so the
bound is `O((n+m) log m)` heap work, and `O(m)` extra memory, not the `O(n)`
entries of a decrease-key heap. Without the skip, the output is still correct
for nonnegative weights but a vertex's edges can be rescanned once per stale
entry.

## Hidden costs in common operations

Check the documented cost of each call inside a loop. Typical surprises:
membership or removal in an unsorted list or array is linear; inserting or
removing at the front of an array-backed list is linear; repeated string
concatenation or slicing copies the string each time; hashing or comparing a
key costs its length, so sorting `n` strings of length `L` can cost
`O(L n log n)` character comparisons; copying a container to pass it by value
is linear. A sort's stability and worst case are properties of the specific
library routine, not of "sort".

## Test what the proof does not cover

A proof of the pseudocode and a test of the code answer different questions;
do both for anything nontrivial.

1. **Exhaustive small inputs.** Enumerate every input up to a small size and
   compare with the [reference construction](../methods/design.md#build-a-clear-reference-first).
   Binary search over all sorted arrays of length at most five with values in
   `0..3` is 126 arrays; boundary defects appear at these sizes.
2. **Randomized differential test.** Generate small random inputs from a
   logged seed, compare with the reference, and on a mismatch shrink the
   input before reading the code. Draw sizes and values from small ranges so
   duplicates, ties, and empty inputs are frequent.
3. **Properties without an oracle.** Check the output relation directly
   (sorted and a permutation of the input; a path whose edges exist and whose
   cost matches) and metamorphic relations: permuting an unordered input,
   relabeling vertices, or scaling all weights by a positive constant changes
   the output in a predicted way.
4. **Adversarial and boundary inputs.** Maximum-magnitude values, already
   sorted and reverse-sorted input, all-equal keys, the largest stated size,
   and malformed encodings.
5. **Scaling check.** Count the dominant operation, or time the run, at sizes
   `n`, `2n`, `4n`. A cost near `c n^k` multiplies by about `2^k` per
   doubling; `n log n` gives about `2.1` at `n = 10^6`, quadratic gives `4`.
   A ratio that does not match the claimed bound exposes a hidden linear call.
   This is Observed evidence for the tested sizes, not a proof of the bound.

Passing tests support the wiring between the proof and the code. They do not
replace the proof, and a test that shares the implementation's recurrence
shares its errors. For a failure, pass the minimized input to
[software debugging](../../math-code/methods/debug.md).
