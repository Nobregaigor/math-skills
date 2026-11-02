# Discover the target program's semantics

Use when mapping source operations or runtime values into a mathematical model.
Inspect the project's language version, compiler/runtime, build options,
dependencies, interfaces, and relevant callers. Use actual project evidence
or authoritative documentation for unfamiliar semantics.

## Preserve meaning at boundaries

| Feature | Questions that affect correspondence |
| --- | --- |
| Integers | Fixed width or arbitrary precision? Signedness, overflow (wrap, trap, saturate, or undefined), shift, division and remainder rules? |
| Equality and keys | Value or identity equality? Hashing contracts, custom methods, NaN, normalization? |
| Collections | Ordering, duplicates, bounds behavior, mutation, shared storage? |
| Memory | Ownership, aliasing, lifetimes, allocation failure, garbage collection, undefined behavior (out-of-bounds, uninitialized reads, use after free)? |
| Control flow | Exceptions, panics, early exit, cancellation, partiality, termination? |
| External behavior | I/O, clocks, randomness, native calls, dependency contracts, configuration? |

Map each relevant operation to its actual semantics. Modeling a machine integer
by an unbounded integer needs an overflow exclusion or a model of the language's
actual rule: wraparound, trap/panic, or saturation, possibly varying by build mode
(Rust panics in debug builds and wraps in release). Where overflow is undefined
behavior (signed integers in C/C++), only exclusion is sound; the compiler may
assume it never occurs, so a modular model does not describe the executable.
A pure model of mutable objects needs a representation of aliasing and effects.
Functions with the same returned value may differ in errors, mutation, ordering,
or termination. Choose observations according to the requirement.

Define valid encodings and decoding failure. Reject malformed or unsupported
inputs explicitly. Distinguish a successful parse from the semantic validity
of the decoded instance. Check dimensions, units, ranges, and normalization
where those affect the claimed property.

## Select deeper obligations

Use [numerical behavior](numerical-behavior.md) for approximate arithmetic and
[state and concurrency](state-and-concurrency.md) for interference and effects.
Use [correspondence](correspondence.md) when a source translator, verified core,
or reference model is proposed. Unsupported operations remain open obligations
or explicitly restricted scope, rather than silently acquiring simpler semantics.

Boundary tests should target the selected assumptions: overflow limits,
duplicate keys, empty inputs, invalid encodings, aliasing, and error propagation
as applicable. Execute in the actual relevant build configuration. Tests support
the wiring; they do not by themselves prove the general semantic relation.
