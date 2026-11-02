# Discrete mathematics, probability, and statistical reasoning

Read this for counting, graph structure, randomized constructions, stochastic
limits, and statistical guarantees. Identify the counted object or probability
law before turning an enumeration or simulation into a mathematical statement.

## Counting and finite structures

- Fix whether objects are labeled, ordered, weighted, or identified under an
  equivalence relation. Set cardinality and list length measure different things.
- A bijection proof supplies forward and inverse maps, shows admissibility, and
  verifies both composites. An injection gives an inequality until surjectivity
  is established.
- For a recurrence, partition objects into exhaustive disjoint cases. Give initial
  values and justify that the recurrence determines the quantity on its full domain.
- For generating functions, distinguish formal series from analytic functions.
  Coefficient extraction can be formal; evaluation, singularity arguments, and
  contour methods require convergence or analytic hypotheses.
- For orbit counting, specify the acting finite group and prove it acts on the
  relevant objects. Different stabilizers invalidate division by one common orbit size.
- For extremal bounds, prove the universal bound and give an attaining construction
  or an asymptotically matching family. Sharpness and attainment are separate.
- For finite designs, codes, or matroids, check the full defining incidence,
  distance, rank, or exchange conditions; an aggregate count can miss a local failure.

For integer-weighted generating functions, a useful architecture is: define the
coefficient interpretation; prove multiplication matches the proposed decomposition;
derive the functional identity; extract coefficients; verify the base cases.

## Graphs and discrete certificates

State directedness, loops, parallel edges, weights, and finite or infinite scope.
Define walk, path, and trail using the convention of the problem or chosen library.

- A reachability witness checks endpoints and every directed step. A shortest-path
  claim also needs a lower bound against all permitted alternatives.
- A separating set or cut can certify non-reachability when it contains the source,
  excludes the target, and is closed under all outgoing edges of the actual graph.
- For flow optimality, verify capacity constraints, conservation, and the correct
  source/sink value, then compare with a valid cut or other dual certificate.
- For spectral arguments, state the adjacency or Laplacian convention, weight signs,
  and handling of isolated vertices. A relaxation needs a justified rounding step.
- A finite exhaustive argument requires a complete enumeration, valid rejection
  rules, and coverage of every equivalence class claimed to be represented.
- For infinite graphs, finite induced subgraphs can support local claims without
  settling infinite connectivity or limiting thresholds.

For a greedy structure theorem, locate the exchange property actually used. A
counterexample should preserve the input class; failure outside that class tests
the missing hypothesis rather than refuting the theorem.

## Probabilistic existence and randomized algorithms

Define the probability space or construction, the event of success, and every
dependence assumption. Separate existence of a good outcome from efficient discovery.

- If a nonnegative integer count of bad events has expectation below one, an
  outcome with count zero exists. Justify the count and its expectation.
- A union bound needs no independence, while product probabilities generally do.
  Establish independence, conditional independence, or another sufficient relation.
- For a local-lemma argument, give the dependency structure and verify the selected
  theorem's probability conditions. Pairwise independence is not automatically the
  dependency condition required by that theorem.
- For alteration, bound both the initial construction and the cost of repairing it;
  prove the repair actually removes every forbidden configuration.
- For concentration, identify the independent units, bounded differences, moment,
  or martingale conditions of the chosen bound. State the tail probability and range.
- An expected-cost bound, a high-probability bound, and a bound for every random
  seed have different quantifiers. Retain the claimed failure probability through
  repetitions, adaptive choices, and all union bounds.
- Conditional-expectation derandomization needs a computable conditional objective
  or estimator that preserves the desired guarantee at every decision.

## Probability spaces and limit arguments

Specify the measurable space, law, random variables, filtration where relevant,
and integrability. An equality of random variables may mean almost sure equality.

- For conditional expectation, identify the conditioning sigma-algebra and the
  integrability class. Conditional values on null events need a specified version
  or regular conditional distribution rather than ordinary division by zero.
- For convergence, distinguish almost sure, in probability, in distribution, and
  `L^p` modes. Passing expectations to a limit requires a theorem with its own
  hypotheses, such as domination or uniform integrability.
- For laws of large numbers and central limit theorems, check the selected version's
  dependence, identical-distribution, moment, and normalization assumptions.
- For martingales, verify adaptedness, conditional expectation identities, and
  integrability before applying maximal inequalities or optional stopping.
- For optional stopping, name the stopping-time and integrability/boundedness
  conditions of the particular theorem. Almost sure finite stopping alone is not
  a universal justification for preserving expectation.
- For stochastic differential equations, fix the Ito or Stratonovich convention,
  filtration, coefficient assumptions, and strong or weak solution notion.
- For random matrix or process limits, track the normalization and whether the
  statement concerns distributions, moments, empirical measures, or extreme values.

Finite probability computations can be exact: normalize nonnegative weights,
compute the desired sum, and verify denominator positivity. Simulated frequencies
add sampling uncertainty and depend on the actual sampling mechanism.

## Markov chains and stochastic dynamics

For finite chains, choose row- or column-stochastic conventions and verify each
transition distribution. A stationary law solves the invariance equation.

Irreducibility yields uniqueness of the stationary law in a finite chain; convergence
from every initial law additionally holds under aperiodicity. Reducible chains need
their closed classes analyzed rather than one unqualified convergence assertion.

For infinite chains or continuous state spaces, finite-chain conclusions require
new recurrence, tightness, ergodicity, or mixing arguments. A finite truncation
needs an error or approximation theorem before its conclusions transfer.

For queues and population models, state arrival, service, branching, independence,
and observation conventions before importing a closed formula. Verify stationarity,
stability, and moment hypotheses for the quantity being computed.

## Statistics, learning, and causal questions

Separate a population quantity, an estimator, and the procedure selecting a model.
State the sampling law and the guarantee's source of randomness.

- An identifiability argument asks whether distinct admissible parameters induce
  the same observable law. A precise optimizer does not resolve nonidentifiability.
- For confidence coverage or hypothesis tests, verify the sampling and regularity
  assumptions of the selected finite-sample or asymptotic theorem.
- For simultaneous or adaptive inference, account for selection and multiplicity.
  A bound for a fixed hypothesis does not automatically cover a data-chosen one.
- For generalization, state the hypothesis class, loss, sampling assumptions,
  complexity measure, and confidence level. Training error alone is insufficient.
- Keep training, model selection, and independent assessment distinct. Temporal,
  grouped, or dependent data require a compatible split and inference argument.
- A causal conclusion requires a causal model, intervention target, and identification
  assumptions. An observational association alone leaves competing mechanisms.
- Distinguish posterior probability from repeated-sampling coverage, and model
  uncertainty from uncertainty conditional on one selected model.

## Adversarial checks

Uniformly choosing a position in `[a,a,b]` gives probability `2/3` to `a`.
Uniformly choosing one of its two distinct values gives probability `1/2`.
This tests an unnoticed change of sample space when deduplicating.

The two-state deterministic chain that swaps its state has stationary law
`(1/2,1/2)` but alternates from a point mass. This tests the missing aperiodicity
condition in a finite irreducible convergence claim.

Two independent fair bits `U,V` and their parity give three pairwise independent
bits that are not jointly independent. This tests an invalid product calculation.
