# Relate state and concurrent execution

Use for mutable data structures, workflows, authorization, caching, batching,
protocols, or parallel operations. Define the abstract state, initial states,
allowed transitions, and environment actions. State how concrete memory or
persistent records represent that state.

## Establish the invariant

Show initialization, preservation by each relevant operation, and the consequence
at observation points. Include error paths, retries, background jobs, and
administrative paths when they can change the protected state. A theorem about
selected endpoints leaves other mutation paths outside its coverage.

For each implementation operation, explain how its concrete steps realize an
abstract transition. A sequential model needs justified atomicity or interference
control before it covers concurrent requests. Linearizability requires every concurrent history
(after completing or dropping pending operations) to have a legal sequential
history that preserves real-time order. Fixed linearization points between
invocation and response are a sufficient proof technique, not the definition;
some correct objects need points that depend on later events. State the
runtime memory and transaction assumptions rather than assuming source order:
order conflicting accesses by happens-before (locks, or atomics with stated
memory orders), not by interleaving source statements. In C/C++ a data race on
a non-atomic location is undefined behavior.

Safety says forbidden states are not reached. Liveness says progress eventually
occurs and may require fairness, delivery, or availability assumptions. A bounded
trace search checks its stated bound; it does not establish arbitrary execution
length or scheduler behavior.

## Check transformation-specific behavior

- Caching needs keys, invalidation, freshness, retained memory, and concurrency
  semantics compatible with the requirement.
- Batching needs ordering, partial-failure, transaction, and visibility behavior.
- Parallelization needs dependencies, synchronization, races, and cancellation
  accounted for; mathematical associativity may fail for implemented arithmetic.

For debugging, minimize a failure trace while preserving causal ordering and
relevant state. For optimization, include contention, coordination, and queueing
costs in [resource models](resource-models.md) and [measurement](measurement.md).
Return the invariant or trace property with its environment assumptions and
the concrete operations whose correspondence has actually been established.
