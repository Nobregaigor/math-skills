# Find and validate a counterexample

Use for a suspected false statement, necessity of a hypothesis, or a doubtful
proof step. Apply the [shared contract](../references/contract.md).

## Negate the actual claim

Negate quantifiers before searching. Refuting `for every x there exists y,
P(x,y)` requires an `x` for which every permitted `y` fails. One failing pair
only refutes that particular witness. Refuting a proof step need not refute
the theorem it was meant to establish.

Keep all premises. A discontinuous sign-changing function is relevant to a
claim missing continuity; it does not refute the intermediate value theorem
with its continuity hypothesis intact.

## Search a discriminating family

Start with small or extreme objects likely to isolate the missing condition:
singular matrices, noncommuting operators, boundary parameters, disconnected
graphs, noncompact domains, dependent random variables, or degenerate measures.
Use the relevant [proof domain guide](../../math-prove/methods/construct.md)
to identify hidden hypotheses.

Enumeration, symbolic algebra, SMT, or numerical optimization may propose a
witness. Declare the enumerated family, encoding, and bounds. Symmetry
reduction requires a coverage argument; canonicalization must preserve
the property under investigation.

For SMT, validity of `H -> C` is tested by unsatisfiability of `H and not C`.
Check whether `H` itself is satisfiable when vacuity matters. Preserve the
solver's actual status; an unsat core is a set of constraints, not by itself
an independently checked proof. `unknown` is inconclusive.

## Validate and simplify

Verify each premise and the failed conclusion on the original object.
Recompute with exact arithmetic or rigorous bounds where a floating-point
candidate is too close to the threshold. Check that translating a solver
model into mathematical values preserves its sorts and operations.

For a candidate involving actual code, check
[program semantics](../../math-code/references/program-semantics.md) and the
[model correspondence](../../math-code/references/correspondence.md). A model
counterexample becomes a source counterexample only through that connection.
For a reproduced runtime violation whose cause or repair is requested, pass
the input/trace, premises, and failed observation to
[software debugging](../../math-code/methods/debug.md). A diagnosis does not
follow merely from finding a mathematical counterexample.

Reduce dimension, coefficients, graph size, or parameters while keeping all
premises true and the conclusion false. Minimality is optional; correctness
of the witness is essential. If minimality is claimed, prove it relative to
the specified order and search coverage.

Return the explicit witness, premise checks, failed conclusion, and the
scope of any search. Suggest a corrected statement separately when supported.
For a theorem that survives the search, return to
[proof construction](../../math-prove/methods/construct.md) with a different
architecture than the one that failed, using what the search revealed;
survival is evidence for exploration, not a proof.
