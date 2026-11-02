# Find a usable theorem or mathematical source

Use when the obstacle is an external result, unfamiliar terminology, or
library discovery. Apply the [shared contract](../references/contract.md).

## Search by the obligation

Write the exact subclaim and its object types before searching. Search both
the usual name and its mathematical form: a compactness argument may be
expressed as subsequence extraction; an algorithm bound may be a recurrence
or an amortized potential inequality.

Prefer supplied material and pinned project sources for environment-specific
questions. For external research, use original papers, author versions,
official books or documentation, and published corrections. Surveys can
locate the primary result. Check current sources for changing software facts.

Retrieve the relevant statement, not only a search snippet. Record the
theorem number or declaration, version, page or file location, and link.
When sources are inaccessible, label the dependency as unverified and
continue on a conditional basis if useful.

## Check applicability

Compare domains, coefficient fields, topology, regularity, quantifier order,
parameter ranges, constants, and conclusion. Distinguish published theorem,
conjecture, folklore assertion, and empirical observation.

Write the substitution mapping from the source notation to the present
objects and discharge every hypothesis at the use site. A theorem with an
extra condition is a conditional route, not a completed proof of the target.

When sources disagree, compare versions and definitions before choosing one.
An unavailable lemma in a local library may be a version or import mismatch;
use [formalization discovery](../../math-formalize/references/discovery-and-repair.md) for that case.
If applicability depends on a source language, runtime, or translator's supported
features, use [program semantics](../../math-code/references/program-semantics.md)
and [correspondence](../../math-code/references/correspondence.md). Return the
supported semantics and limits to the software caller; a paper's algorithm
theorem does not by itself cover the caller's implementation.

## Return a dependency the argument can consume

Give the exact usable result, source locator, applicability proof, and any
remaining gap. A full survey is warranted only when it serves the request.
Avoid novelty claims based solely on an unsuccessful bounded search.
Return to [proof construction](../../math-prove/methods/construct.md) or the
calling method with the verified dependency and its assumptions.
