# Remaining algorithm, computation, and formal audit requests

These are guided acceptance checks, not held-out benchmarks. All proofs below are informal mathematical arguments. The exact Python checks in the appendix were executed; no Lean, SMT solver, floating optimizer, or Monte Carlo sampler was run. No external hardness theorem is asserted as independently checked. Input and certificate checking are scoped to the stated finite instances.

Route convention: all paths below are repository-relative, under `$REPO`. Every case loaded its named `skills/<entry>/SKILL.md` and the shared `skills/math-solve/references/contract.md`. The route lists give additional files actually read. Reads used `rtk read <paths>`; `~/.codex/RTK.md` was read first. The only prompt input read was `/tmp/math-eval-remaining-algorithms.json`; no scoring or previous result material was consulted.

## alg-domain-graph-certificates

Route: `skills/math-algorithms/SKILL.md`; shared contract; `skills/math-algorithms/methods/{design,analyze,verify}.md`; `skills/math-algorithms/references/{graph-optimization,certificates}.md`.

A shortest walk is s,a,b,t, using the listed edges, with cost 2+1+2=5. Set p(s)=0, p(a)=2, p(b)=3, p(t)=5. For the five edges in input order, p(v)<=p(u)+w reads 2<=2, 3<=5, 3<=3, 5<=8, 5<=5. Summing these inequalities along any finite s-to-t walk telescopes, including repeated vertices: its cost is at least p(t)-p(s)=5. The displayed walk attains five, proving optimality without relying on its producer.

On the capacity graph use flow values (3,2,1,2,3) in input order. Each lies between zero and its edge capacity. At a, inflow 3 equals outflow 1+2; at b, inflow 2+1 equals outflow 3. Net source flow is five. The cut S={s} has capacity 3+2=5. Summing conservation over S gives value=outflow across the cut minus inflow across it, at most its outward capacity, so every feasible flow has value at most five. This proves maximum flow and minimum cut simultaneously.

An independent checker validates the complete edge inventory and vertex labels, checks every potential inequality, checks that each proposed walk edge exists and its endpoints match, and recomputes the walk cost. For the flow it checks every capacity bound, accumulates conservation balances, checks s in S and t outside S, and recomputes the cut capacity and flow value. Malformed, missing, or extraneous edge IDs are rejected. Cost is O(n+m+ell) arithmetic operations for n vertices, m edges and walk length ell, with O(n) balance storage; exact integer/rational bit cost depends on operand lengths and sum growth. This checker proves a supplied certificate sound; it does not prove that a search routine finds one. The appendix executes these numerical checks on the fixed data; it is not a generic parser verification.

## alg-domain-subset-sum

Route: `skills/math-algorithms/SKILL.md`; shared contract; algorithm methods design/analyze/verify; `skills/math-algorithms/references/{dynamic-programming,complexity-reductions}.md`.

Use zero-based input positions, so a=[6,9,12,20]. D[i,s] means some indexed subset of positions 0,...,i-1 sums to s, for 0<=s<=29. Initialize D[0,0]=true and D[0,s]=false for s>0. Set D[i,s]=D[i-1,s] OR (s>=a[i-1] AND D[i-1,s-a[i-1]]). Evaluate i increasing from one through four, and all sums in each row. Reachable sums in successive rows are {0}; {0,6}; {0,6,9,15}; {0,6,9,12,15,18,21,27}; {0,6,9,12,15,18,20,21,26,27,29}.

Reconstruct from (4,29). If D[i-1,s] is true omit position i-1; otherwise include it and replace s by s-a[i-1]. Decrease i in both branches. Here include position 3 (20), omit position 2 (12), include position 1 (9), omit position 0. The witness is [1,3], or positions [2,4] in one-based indexing, and 9+20=29. Prefer omission on ties. If the final entry is false return no witness.

Induction on i proves the recurrence: a valid prefix subset either excludes the last position or includes it; deleting an included last position yields exactly the second predecessor. Conversely each predecessor supplies a legal subset with distinct indices, and adding the new position preserves that property. The base row is exact. Positive values ensure a feasible target subset never requires a partial sum above T, so truncation loses no solutions. Backtracking preserves the invariant that the selected suffix plus an available prefix solution sums to the original target. All loops are finite; backtracking decreases i, ending at sum zero by D[0,s].

There are (n+1)(T+1) Boolean entries, O(nT) transitions and full-table space, with O(n) backtracking. This counts word/Boolean operations, assuming indices fit a word; a conservative bit accounting charges O(log T + max log a_i + log n) per index arithmetic/comparison, plus storage/addressing costs in the chosen machine model. Input length L includes binary representations of all a_i and T. Since T may be exponential in L, this is pseudopolynomial, not a polynomial bound in L.

One-row decision storage updates s descending from T to a_i. Then the source s-a_i still belongs to the previous prefix, preventing repeated use of the new item. Ascending updates can falsely make 12 reachable using the single item 6 twice. Decision compression alone does not retain the prefix history needed by the backtrack: retain row decisions, recompute preceding rows during reconstruction, or prove a persistent witness scheme. A mutable parent pointer scheme is not automatically valid. The appendix executes the full table and reconstruction and independently compares every prefix sum entry with exhaustive indexed-subset enumeration.

## alg-domain-interval-schedule

Route: `skills/math-algorithms/SKILL.md`; shared contract; algorithm methods design/analyze/verify; `skills/math-algorithms/references/dynamic-programming.md`.

The supplied order is already finish order. Number jobs one through five. The predecessor array, with zero meaning none, is p=(0,0,1,2,3): equality of a prior finish and current start is allowed. V[0]=0 and V[j]=max(V[j-1],w_j+V[p(j)]). This gives V=(0,4,7,10,12,18). Store the maximizing branch, preferring omission on ties. Backtracking from j=5 selects job 5 and moves to 3, selects 3 and moves to 1, selects 1 and moves to 0. The schedule [0,2),[2,5),[5,7) has value 4+6+8=18.

For proof, every compatible schedule in the first j jobs omits j, giving value at most V[j-1], or includes j. In the latter case all earlier selected intervals finish at or before j's start, hence lie in the prefix p(j), and contribute at most V[p(j)]. Conversely an optimal schedule in either prefix extends to a legal schedule in the corresponding branch. Induction proves equality and reconstruction validity. Empty schedules are covered by V[0]=0; the same recurrence works for signed weights with this convention. Reconstruction decreases j strictly, proving termination.

Sorting and predecessor binary searches require O(n log n) comparisons; here no reordering is needed, but a general algorithm must sort. The value recurrence uses O(n) additions and comparisons and O(n) storage. If each weight has B bits, sums have O(B+log n) bits, so exact arithmetic is not a unit bit cost; schoolbook additions and comparisons take O(B+log n) each. Endpoint comparisons incur their own integer/rational encoding costs. The appendix executes both the recurrence and an independent exhaustive check of all 32 job subsets.

## alg-domain-exchange-amortized

Route: `skills/math-algorithms/SKILL.md`; shared contract; algorithm methods design/analyze/verify; `skills/math-algorithms/references/greedy-amortized.md`.

Descending weight order is c:6, a:5, b:4, d:2. Accept c, accept a, reject b since b=c-a, accept d. The set {c,a,d} is independent over Q, with weight 13. For example its determinant in that order is -1, so rank is three.

The relevant structure is a linear matroid. Empty-set independence and heredity hold for linearly independent columns. For augmentation, if independent sets I,J have |I|<|J| and every column of J lay in span(I), then dim(span J)<=dim(span I), contradicting their independent cardinalities. Thus some column in J\I augments I. After each greedy prefix, the selected columns are maximal independent in that prefix: a rejected column was in the current span and remains in the later, larger span. Augmentation shows maximal independent sets attain the prefix rank. If sorted weights are w_1>=...>=w_n>=0, set w_{n+1}=0. For every independent I its weight is sum_j (w_j-w_{j+1})|I intersect prefix_j|. Every coefficient is nonnegative and each prefix cardinality is bounded by the rank that greedy attains. Thus greedy maximizes total weight. All given weights are positive, so no negative-weight selection issue arises. Independence is checked in the stated field Q, not a different characteristic.

For the dynamic array, let size n and capacity C have potential Phi=max(0,2n-C). Initially Phi(0,1)=0. A nonresizing insertion costs one and increases Phi by at most two, so amortized cost is at most three. At a resize, n=C, old potential C; after doubling and insertion, new potential 2; actual cost C+1, so amortized cost is (C+1)+(2-C)=3. Summing actual+potential change telescopes; nonnegative final potential gives total actual cost at most 3k for k insertions. This is an aggregate guarantee, not a worst-case constant cost for one insertion. The exact first nine costs are 1,2,3,1,5,1,1,1,9: nine writes plus copies 1+2+4+8 give total 24. Final capacity is 16 and Phi=2, so total amortized cost is 26<=27. Allocation is charged only as stipulated; variable-sized copying would change the model.

The appendix executes rational rank tests, exhaustively verifies the finite independent-set optimum, and simulates all nine insertions. These tests support the instance; the matroid and potential arguments establish the general guarantees.

## alg-domain-clique-reduction

Route: `skills/math-algorithms/SKILL.md`; shared contract; algorithm methods design/analyze; `skills/math-algorithms/references/complexity-reductions.md`.

For m clauses, make three labeled occurrence vertices (j,k) per clause. Connect two vertices by an undirected edge exactly when they come from distinct clauses and are not complementary literals. Output target k=m. Occurrences with the same literal remain distinct. There are 3m vertices and at most 9m(m-1)/2 edges; a pairwise construction uses O(m^2) literal comparisons. If variable identifiers have at most B bits, the direct representation and comparisons cost polynomially in the source length, for example O(m^2(B+log m)) bit work with straightforward labels. The target needs O(log(m+1)) bits. For m=0 use the empty graph and target zero under the convention that the empty clique exists.

For the displayed clauses, the vertices carry (u,v,w), (not u,v,w), (u,not v,w), respectively, and the edge rule completely specifies the nine-vertex graph. The assignment u=v=w=true satisfies every clause. Choose first:u, second:v, third:w. Each pair lies in different clauses and has no complementary literals, hence is an edge: these occurrences form a three-clique.

For the general forward direction select any true occurrence in each satisfied clause. Complementary literals cannot both be true, so every selected pair is adjacent. Conversely there are no within-clause edges, so any m-clique has exactly one occurrence per clause. Pairwise compatibility excludes contradictory signs for any variable. Assign each selected literal true consistently, and extend arbitrarily on the remaining variables. Every clause is then satisfied. A clique of at least m vertices has exactly m here, since at most one can come from each of m clauses. This proves a polynomial many-one decision transformation in the direction SAT to CLIQUE.

To infer NP hardness one still needs an established NP hardness theorem for the exact three-literal CNF satisfiability source (and its variant conventions); that theorem is a separate dependency, not proved or source-verified in this response. A verifier for a proposed clique checks distinct valid vertex IDs and all pairs in polynomial time, which separately gives target NP membership. Nothing here proves a complexity-class separation.

This transformation is not parsimonious: one satisfying assignment can provide several choices of true literal in a clause, and a clique may extend to several assignments. The appendix exhaustively counts this instance: five satisfying assignments and seventeen size-three cliques. Thus it explicitly fails to preserve solution counts. The source theorem dependency remains unverified; the construction and equivalence proof do not depend on asserting it.

## alg-domain-crt-power

Route: `skills/math-algorithms/SKILL.md`; shared contract; algorithm methods design/analyze/verify; `skills/math-algorithms/references/algebraic-algorithms.md`.

The gcd certificate is g=2, with 2 dividing 8 and 14, and 2*8-14=2. Every common divisor divides that linear combination, proving it is the gcd. Compatibility holds because 2 divides 8-2=6. Write x=2+8k. The second congruence requires 8k=6 mod 14, equivalently 4k=3 mod 7. The reduced inverse of four is two because 2*4-7=1, so k=6 mod 7. Thus all integer solutions are x=50+56q, q in Z. Substitution gives 50 mod 8=2 and 50 mod 14=8. Conversely every original solution yields k=6 mod 7, so this list is complete and unique modulo lcm(8,14)=56. With second residue nine, compatibility fails since two does not divide seven; equivalently an even x cannot be nine modulo the even modulus fourteen. There are no solutions in that modified system.

For power computation initialize (r,b,e)=(1,7,23) and repeat: if e odd set r=rb mod31; set b=b^2 mod31; set e=floor(e/2), using the old exponent for the parity branch. The states after complete iterations are (7,18,11), (2,14,5), (28,10,2), (28,7,1), (10,18,0). Hence 7^23 mod31=10. Invariant: r*b^e=7^23 mod31. Writing old e=2q+d proves preservation by r'=r*b^d and b'=b^2; e decreases to zero, at which point the invariant gives the result. The appendix executes the loop and checks against Python's independent modular-power call.

There are O(log(E+1)) modular multiplications for exponent E, including O(log E) squarings, and O(log m) residue bits after reduction. With B=ceil(log2(m+1)), charge modular multiplication/reduction cost rather than constant bit work; schoolbook arithmetic gives an O(B^2) bound per multiplication plus the cost of reading/reducing the initial base and scanning the exponent. A bit-based exponent scan avoids attributing unit cost to arbitrary-length exponent operations. Euclid's division count is logarithmic, but coefficient arithmetic also has bit costs. The finite checks enumerate residues modulo 56 to corroborate the two CRT outcomes; the argument proves all integer solutions.

## alg-domain-planar-hull

Route: `skills/math-algorithms/SKILL.md`; shared contract; algorithm methods design/analyze/verify; `skills/math-algorithms/references/geometric-algorithms.md`; computation experiment method and `skills/math-compute/references/tools-and-errors.md`.

Deduplicate exact pairs, sort lexicographically, and run the monotone chain. On each scan, pop the last point while orient(second-last,last,new)<=0, then append the new point. The reverse scan supplies the upper chain; omit repeated endpoints when joining. Output is the counterclockwise extreme-vertex hull (0,0),(5,0),(5,2),(0,2), of area 10. The duplicate origin disappears; (2,0) and (5,1) are nonextreme edge points and (3,1) is interior. Shoelace gives signed double area 20.

The lower-scan invariant is that after each sorted prefix its stack is that prefix's lower convex envelope, ordered from lexicographic minimum to the newest endpoint, with strictly left consecutive turns. When a newly extended triple has nonpositive orientation, the middle point is on or above its replacement chord, so it cannot be a strict lower extreme of the extended prefix. Pop repeatedly to restore the lower supporting chain, preserving the envelope and the strict-turn policy. Induction proves this stronger envelope assertion, not just local convexity. Apply the symmetric invariant in reverse for the upper envelope. Finite scans push and pop each distinct point at most once per direction. Handle fewer than three distinct points and all-collinear data separately, returning the extreme endpoints rather than a spurious polygon.

For an independent equality certificate on this instance, all four rectangle vertices belong to the input and every input point satisfies 0<=x<=5 and 0<=y<=2. Thus hull(input) is contained in that rectangle, and the rectangle, being the convex hull of input vertices, is contained in hull(input). They are equal. A general polygon certificate must also validate a simple counterclockwise convex ordering, verify distinct input vertices, and check every input point is in every left edge half-plane. The direct half-plane checks use O(nh) orientations for n points and h hull edges; sorting the input costs O(n log n) comparisons and scanning O(n) orientations.

The exact determinant for (0,0),(1,1),(2,2+1/10^20) is 1/10^20>0, a strict left turn. Use arbitrary integers and rational arithmetic (or signed-denominator-clearing done exactly). Converting the last ordinate to a floating value can round it to two and lose the sign; an arbitrary epsilon cannot restore discarded information. The appendix executes an integer hull and Fraction predicate, checks the enclosure certificate, and calculates exact area. It proves no guarantee about uncertain measurements or a floating filter without an error bound.

## compute-domain-exact-smt

Route: `skills/math-compute/SKILL.md`; shared contract; `skills/math-compute/methods/experiment.md`; `skills/math-compute/references/{tools-and-errors,exact-symbolic-smt}.md`.

For the real equation retain x!=3. On that domain (x^2-9)/(x-3)=x+3, so the equality to five forces x=2. Substitution in the original expression gives (-5)/(-1)=5, and x=2 is allowed. Hence the complete solution set is {2}; x=3 remains excluded even though cancellation produces a polynomial expression defined there.

In Q[x,y] the certificate is x^2-12=(x+2y)(x-2y)+4(y^2-3). Expanding yields x^2-4y^2+4y^2-12. This is an explicit generator combination, so it establishes ideal membership and vanishing at common zeros independently of any ideal-basis producer. It does not assert a real-solution characterization from elimination alone.

For integers, x=7-3y and 0<=x<=4 imply 1<=y<=2 when y is integral. Both y=1 and y=2 meet the bounds and give respectively (x,y)=(4,1),(1,2). This proves these are all pairs. The identity x=1+3(2-y) proves x=1 mod3 even without the box bounds. In particular the validity claim is nonvacuous.

A validity-oriented SMT-LIB query, proposed but not run, is:

```smt2
(set-logic QF_LIA)
(declare-const x Int)
(declare-const y Int)
(assert (and (<= 0 x) (<= x 4) (<= 0 y) (<= y 4) (= (+ x (* 3 y)) 7)))
(assert (not (= (mod x 3) 1)))
(check-sat)
```

The exact arithmetic argument proves that this formula is unsatisfiable. An actual `unsat` result would mean the encoded constraints admit no counterexample, subject to solver/translation trust; a checked proof trace would give a stronger independent assurance route. `sat` would provide a proposed counterexample needing validation in the original model. `unknown`, timeout or unsupported theory settle neither validity nor invalidity. A single satisfiable witness query does not prove the universal claim or enumerate every model. The appendix executes Fraction substitution, exact coefficient cancellation and all 25 integer pairs; no SMT run or proof trace is claimed.

## compute-domain-primal-dual

Route: `skills/math-compute/SKILL.md`; shared contract; computation experiment method; `skills/math-compute/references/{tools-and-errors,numerical-linear-optimization}.md`; `skills/math-algorithms/references/certificates.md`.

Write A=[[1,1],[3,1]], b=(4,6), c=(3,2). For min c^Tz with Az>=b and z>=0, choose nonnegative multipliers lambda=(u,v) and require A^Tlambda<=c. Multiplying primal inequalities by nonnegative multipliers and then the dual inequalities by nonnegative primal coordinates proves b^Tlambda<=lambda^TAz=z^TA^Tlambda<=c^Tz. Thus the compatible dual is maximize 4u+6v with u,v>=0, u+3v<=3, u+v<=2. This derivation fixes the sign convention without assuming strong duality.

Take primal (x,y)=(1,3) and dual (u,v)=(3/2,1/2). Original primal rows are 1+3=4 and 3+3=6; coordinates are nonnegative. Dual rows are 3/2+3/2=3 and 3/2+1/2=2, with nonnegative multipliers. Both objectives are nine: 3+6=9 and 4*(3/2)+6*(1/2)=6+3=9. Weak duality therefore proves exact optimality of both points.

For uniqueness, for any feasible primal point its objective minus nine is (3/2)(x+y-4)+(1/2)(3x+y-6). Both terms are nonnegative and both coefficients strictly positive. Equality forces both rows tight. Subtracting the equalities gives 2x=2, then y=3, so the primal optimum is unique. Equal objective values alone would not have established this.

A floating solver candidate is discovery evidence: map it to exact rational proposed values (or validated enclosures), then check every original inequality and objective independently. Rational reconstruction can fail and produces a new candidate, not a license for a tolerance. With a feasible primal and rigorous dual lower bound, their difference bounds objective error; matching exact values certifies optimum. Solver success or a reported zero gap alone is insufficient. The appendix executes the rational checks; no floating solver was needed or run.

## compute-domain-inverse-statistics

Route: `skills/math-compute/SKILL.md`; shared contract; computation methods experiment/model; `skills/math-compute/references/{tools-and-errors,model-obligations,statistical-inverse-computation,numerical-linear-optimization}.md`.

Let A=[1,2]. The penalized objective has normal equation (A^TA+I)z=A^T*3, namely [[2,2],[2,5]]z=(3,6). Its solution is z=(1/2,1). For any nonzero h, h^T(A^TA+I)h=(h_1+2h_2)^2+h_1^2+h_2^2>0. Expanding the objective about the stationary solution leaves this positive quadratic increment, proving unique global minimality. The data residual is 1/2+2-3=-1/2, squared residual 1/4, penalty 1/4+1=5/4, and objective 3/2. Without the penalty the observation identifies only z_1+2z_2=3. All exact fits are (3-2t,t), t in R; nullspace span{(-2,1)} is invisible. The penalty selects a unique biased fit; it does not make the observation map injective.

For OLS with an intercept, xbar=3/2, ybar=9/4, Sxx=5 and Sxy=9/2. Thus slope=9/10 and intercept=9/10. Fitted values are (9/10,9/5,27/10,18/5); residuals y-fitted are (1/10,1/5,-7/10,2/5). Their sum is zero and their x-weighted sum is 1/5-14/10+6/5=0. RSS=7/10. The two design columns are independent because x is not constant; expanding least-squares loss about these coefficients yields RSS plus a strictly positive design quadratic for every nonzero coefficient perturbation. Orthogonality therefore certifies the unique empirical least-squares fit. It does not supply causality or a population sampling guarantee.

The Beta(4,5) prior density is proportional to p^3(1-p)^4. Given the stated shared p and conditional independence, three successes and two failures supply likelihood proportional to p^3(1-p)^2. The posterior is Beta(7,7), with mean 1/2 and variance 49/(14^2*15)=1/60. A binomial coefficient for an unordered count is independent of p and cancels in normalization. This is exact conditional inference under the declared prior and sampling mechanism.

Selection bias concerns which observations enter the data relative to the target population or mechanism; fitting more accurately does not repair it. Sampling assumptions concern dependence, representativeness, and the observation/noise law: the OLS numerical minimizer requires none, but classical uncertainty or causal interpretations require additional assumptions, and the Beta update specifically requires the stated conditional Bernoulli likelihood. Monte Carlo error concerns finite random approximation to a chosen posterior or expectation; it would depend on draw dependence, effective sample size and actual computation, and is distinct from posterior uncertainty and model/selection error. No sampler was run: the posterior calculation is analytic, so it has no Monte Carlo approximation error. The appendix verifies stationarity, residual orthogonality, RSS and exact posterior moments with rational arithmetic.

## alg-domain-negative-cycle-scope

Route: `skills/math-algorithms/SKILL.md`; shared contract; algorithm verification method; `skills/math-algorithms/references/graph-optimization.md`.

No: source reachability of a negative cycle alone does not make every target value minus infinity. The cycle at a has cost -1 and is reached at zero cost, so costs to a are unbounded below. But there is no walk from a to t. The only s-to-t walk is the one edge s->t, with cost seven, because choosing s->a traps the walk at a. Thus the exact target value is finite, seven, attained by that edge.

A justified check is reverse reachability from t. Its result is R={s,t}. Every s-to-t walk lies entirely in R, since every visited vertex has the remaining suffix to t. Restricting to R leaves only s->t:7 and excludes the negative loop. Equivalently identify source-reachable negative cycles and test their ability to reach t, rather than declaring all targets unbounded. Reverse traversal uses O(n+m) operations; a target-relevant Bellman-Ford check then takes O(nm) relaxations in general. A global potential on all original edges cannot exist because its self-loop condition would require p(a)<=p(a)-1, but a potential restricted to R with p(s)=0,p(t)=7 does certify this target. The appendix executes reverse closure. The completeness of the listed edges is part of the input assumption, not inferred from a heuristic graph search.

## alg-domain-memo-encoding-audit

Route: `skills/math-algorithms/SKILL.md`; shared contract; algorithm design/analyze methods; `skills/math-algorithms/references/{dynamic-programming,complexity-reductions}.md`.

Caching only the current sum is unsound for ordinary 0/1 recursion, because future options also depend on the next index. On a=[2,2,5], target four, with i denoting the number of positions already decided, state (i=1,s=2) is reachable by taking position zero and can succeed by taking position one. State (i=2,s=2) is reachable by taking position zero and omitting position one, and cannot succeed because only value five remains. The sums agree and feasible suffix answers differ. The appendix checks these two remaining-subset possibilities explicitly.

Use state (i,s), or (i,T-s) with identical semantics, and the recurrence F(i,s)=F(i+1,s) OR F(i+1,s+a_i) with terminal F(n,s)=(s=T). Under positive inputs reject s>T and stop at s=T if only one witness is sought; indexing or residual-target information alone is not redundant. Every call increments i, proving termination. The distinction is about indexed positions even when values repeat; memoized witnesses must retain compatible index histories.

A target-indexed O(nT) table is pseudopolynomial for binary inputs. For example a one-item instance [2^k] with target 2^k has encoded length O(k) but the literal table has Theta(2^k) target cells. Therefore this running-time expression does not establish polynomial time in encoded input length. Faster treatment of special instances does not turn the stated general table bound into a polynomial bound. Word costs also hide arithmetic and addressing costs. These audits refute the two claims as stated; they do not prove that no different polynomial algorithm exists.

## compute-domain-infeasible-dual-audit

Route: `skills/math-compute/SKILL.md`; shared contract; computation experiment method; `skills/math-compute/references/numerical-linear-optimization.md`; `skills/math-algorithms/references/certificates.md`.

Treat x>=0 as the variable sign restriction and x>=1 as the single row. Then c=1,A=[1],b=1, so the dual is maximize y with 0<=y<=1. Candidate x=2 is primal feasible with objective two; candidate y=2 violates A^Ty<=c, since 2<=1 is false. Equal reported objective numbers have no certificate meaning before feasibility. Reject the proposed matching certificate. If the redundant x>=0 row is explicitly included with a second multiplier, that multiplier is also required and the sum of nonnegative row multipliers must still be at most one; setting the x>=1 multiplier to two cannot be repaired that way.

The actual optimum is x=1 with value one: every feasible x is at least one, and x=1 is feasible. The matching dual y=1 is feasible and has value one. The appendix checks the proposed primal feasibility and dual violation; the scalar inequality argument proves the exact optimum and uniqueness. No solver output was accepted as evidence.

## domain-formal-hidden-premise

Route: `skills/math-formalize/SKILL.md`; shared contract; `skills/math-formalize/methods/lean.md`; `skills/math-formalize/references/{statement-and-trust,proof-dependencies-and-audit}.md`.

The source theorem is not complete. An export H -> GoodInput -> C is a theorem with an additional premise, and a project-owned record can hide mathematical content B just as an explicit B binder can. A proof H -> B elsewhere, or its import path, does not discharge that premise until the final proof constructs the required record and applies the helper. A clean build and only standard axioms show neither exact-type correspondence nor that the missing proof was consumed.

The repair is to publish a final theorem of exactly H -> C. Introduce h:H, obtain b:B from the already established estimate theorem applied to h, build a value g:GoodInput using b and proofs of every other field from the original permitted premises, then return helper h g. If any other record fields cannot be supplied from H and accepted standing assumptions, those remain open obligations. Do not replace them with a new source theorem premise. The unused helper may remain as a conditional lemma, but it is not the final result.

Illustrative Lean application shape, not executed and with schematic names/fields:

```lean
-- If GoodInput has exactly the field estimate : B:
theorem final : H → C := by
  intro h
  have b : B := estimateFromH h
  exact helper h { estimate := b }

-- In a separate audit file importing the actual export:
example : H → C := final
#print axioms final
```

Checking obligations: reconstruct the exact intended H,C and all meaning-carrying definitions independently; expand GoodInput, aliases, implicit binders and relevant instances; check that the estimate theorem has the needed type, carrier and witness dependencies; ensure no circular use of final; compile final and an actual application at the independently recorded type H -> C; explicitly check its file/module and affected consumers in the pinned environment; inspect transitive axioms against policy and any required kernel replay route. Axiom output is a dependency report, not independent replay, and type checking cannot rescue redefined meanings of H or C.

Source dependency topology records which mathematical statements the source argument needs. Formal proof status records which exact declarations are established and actually applied. A complete topology can have unresolved proofs; a proved but unused estimate does not close the final theorem's application edge. Record the proof of B and its consumption distinctly. No project Lean source or pinned toolchain was supplied by this hypothetical request; zero Lean targets were executed, so the snippet is a repair specification, not a formally checked result.

## domain-formal-regression-predicate

Route: `skills/math-formalize/SKILL.md`; shared contract; Lean method; `skills/math-formalize/references/{discovery-and-repair,elaboration-and-regressions}.md`.

The minimized file is not a valid reproduction of the original dependent rewrite problem: an unknown identifier is an earlier, unrelated obstruction that can prevent the relevant rewrite from elaborating at all. The bisect at most locates a change in its chosen error-text predicate within the tested range, assuming the endpoints and intermediate runs were classified reliably. A Mathlib checkout pinned to another compiler can introduce compatibility failures. Consequently it establishes neither the first dependent-rewrite regression nor its cause; wording changes also need not reflect semantic behavior changes.

Preserve the original failing file, compiler identity, lean-toolchain, Lake configuration, exact dependency revisions, full diagnostic, command, exit status, and conditions. In isolated temporary checkouts recreate a baseline where the actual dependent rewrite error occurs. Keep all imports, declarations, binders, dependent types and instances needed for that expression to reach elaboration. Remove one part at a time and rerun a predicate that requires the relevant original diagnostic at the intended command, and rejects unknown identifiers, missing imports and dependency-build failures as invalid candidates. Check surrounding declarations separately so an unrelated parse/name failure cannot masquerade as the target. If supported in that pinned environment, a Lean diagnostic guard around the target may encode the expected message; verify it on the original before minimizing. Retain the original until the minimized behavior is validated.

For bisection first define the actual question. For a semantic regression, use a target that compiles at the good endpoint and fails specifically at the dependent rewrite at the bad endpoint, with any downstream obligations arranged so they do not create unrelated failures. A three-outcome predicate is GOOD when the intended target succeeds under its checks, BAD when the same validated dependent-rewrite failure occurs, SKIP/INVALID when dependencies fail, identifiers disappear, infrastructure errors occur or timeouts do not distinguish the behavior. For a diagnostic-wording investigation define a distinct text predicate and report only that conclusion; do not infer semantic success from different wording.

Verify both endpoints with the identical reproduction and predicate before starting. Use compatible compiler/library revision pairs in isolated project environments, or minimize away Mathlib so the reproduction depends only on compatible bundled libraries. If compiler and library both change, the conclusion concerns that tested pair sequence; to attribute a compiler-only regression hold a compatible library source fixed and rebuild its artifacts locally under each compiler. Do not reuse binary artifacts from another compiler. A first-change claim is relative to the tested ordered range/predicate and assumes monotonicity; if behavior toggles, enumerate or verify the relevant interval rather than treating binary search as proof of the earliest change.

Proposed per-checkout commands are `rtk lake env lean --version` and `rtk lake env lean Repro.lean`, with the dependency identities and full stdout/stderr recorded and classified by the wrapper; they were not executed here. Select a toolchain per isolated project or explicit already-installed executable; do not modify a global default or delete caches. Preserve the original pins and caches. No compiler revision, diagnostic text or reproduction source was actually supplied, so no real regression revision or executed Lean result is claimed.

# Reproducible exact check artifact

The complete script below was written in isolated `/tmp/math-remaining-algorithms/check.py` and executed with `rtk proxy python3 /tmp/math-remaining-algorithms/check.py`. Python version and stdout are retained below. It uses only standard-library arbitrary integers, Fraction, and exhaustive finite combinations. Its assertions check concrete instances; the general proofs appear above. To rerun, save the fenced Python block to a file and invoke it with Python 3 (without `-O`, which disables assertions).

Execution history: the first scratch run terminated at an incorrect hand-entered expected clique count of 22. A second run printed the exhaustive result of 17 cliques and completed the later checks. The corrected final script asserts 17, was rerun successfully with exit code zero, and is reproduced below. The incorrect expectation was in this run's scratch checker, not in a guide; no guide defect was identified. No later success is used to conceal the initial assertion failure.

```python
from fractions import Fraction as F
from itertools import combinations, product
import sys
print(sys.version.split()[0])
# Graph certificates
E=[('s','a',2),('s','b',5),('a','b',1),('a','t',6),('b','t',2)]
p={'s':0,'a':2,'b':3,'t':5}
assert all(p[v]<=p[u]+w for u,v,w in E)
assert sum(dict(((u,v),w) for u,v,w in E)[e] for e in [('s','a'),('a','b'),('b','t')])==5
C=[('s','a',3),('s','b',2),('a','b',1),('a','t',2),('b','t',3)]
f=[3,2,1,2,3]
assert all(0<=z<=c for z,(_,_,c) in zip(f,C))
assert all(sum(z for z,(u,v,c) in zip(f,C) if v==q)==sum(z for z,(u,v,c) in zip(f,C) if u==q) for q in ['a','b'])
assert sum(c for u,v,c in C if u=='s')==5
# Subset DP with reconstruction and independent enumeration
A=[6,9,12,20]; T=29
D=[[False]*(T+1) for _ in range(len(A)+1)]; D[0][0]=True
for i,a in enumerate(A,1):
 for s in range(T+1): D[i][s]=D[i-1][s] or (s>=a and D[i-1][s-a])
s=T; witness=[]
for i in range(len(A),0,-1):
 if not D[i-1][s]: witness.append(i-1); s-=A[i-1]
witness.reverse()
assert witness==[1,3] and s==0
for i in range(5):
 brute={sum(A[j] for j in range(i) if mask>>j&1) for mask in range(1<<i)}
 assert all(D[i][s]==(s in brute) for s in range(T+1))
print('subset',witness,[[s for s in range(T+1) if row[s]] for row in D])
# Interval schedule
jobs=[(0,2,4),(1,4,7),(2,5,6),(4,6,5),(5,7,8)]
pred=[max([i+1 for i in range(j) if jobs[i][1]<=a]+[0]) for j,(a,b,w) in enumerate(jobs)]
V=[0]
for j,(_,_,w) in enumerate(jobs): V.append(max(V[-1],w+V[pred[j]]))
j=5; selected=[]
while j:
 if V[j]==V[j-1]: j-=1
 else: selected.append(j); j=pred[j-1]
selected.reverse()
best=0
for mask in range(32):
 J=[jobs[i] for i in range(5) if mask>>i&1]
 if all(a[1]<=b[0] or b[1]<=a[0] for a,b in combinations(J,2)): best=max(best,sum(w for a,b,w in J))
assert pred==[0,0,1,2,3] and V==[0,4,7,10,12,18] and selected==[1,3,5] and best==18
print('interval',pred,V,selected)
# Exact rational rank, finite independent-set oracle
cols=[(1,0,0),(0,1,0),(1,1,0),(0,0,1)]; weights=[5,4,6,2]
def rank(vectors):
 M=[list(map(F,v)) for v in vectors]; r=0
 for c in range(3):
  q=next((i for i in range(r,len(M)) if M[i][c]),None)
  if q is None: continue
  M[r],M[q]=M[q],M[r]; t=M[r][c]; M[r]=[x/t for x in M[r]]
  for i in range(len(M)):
   if i!=r:
    t=M[i][c]; M[i]=[x-t*y for x,y in zip(M[i],M[r])]
  r+=1
 return r
G=[]
for i in sorted(range(4),key=lambda i:-weights[i]):
 if rank([cols[k] for k in G+[i]])==len(G)+1: G.append(i)
best=max(sum(weights[i] for i in I) for n in range(5) for I in combinations(range(4),n) if rank([cols[i] for i in I])==n)
assert G==[2,0,3] and best==13
n=0; cap=1; costs=[]
for _ in range(9):
 cost=1
 if n==cap: cost+=cap; cap*=2
 n+=1; costs.append(cost)
assert costs==[1,2,3,1,5,1,1,1,9] and sum(costs)==24
print('greedy',G,best,'array',costs,sum(costs))
# Clause occurrence reduction; literals signed 1-based variable IDs
clauses=[(1,2,3),(-1,2,3),(1,-2,3)]
vertices=[(i,l) for i,C in enumerate(clauses) for l in C]
def edge(a,b): return a[0]!=b[0] and a[1]!=-b[1]
cliques=[I for I in combinations(vertices,3) if all(edge(a,b) for a,b in combinations(I,2))]
satisfying=[bits for bits in product([False,True],repeat=3) if all(any(bits[abs(l)-1]==(l>0) for l in C) for C in clauses)]
assert all(edge(a,b) for a,b in combinations([(0,1),(1,2),(2,3)],2))
assert len(satisfying)==5 and len(cliques)==17
print('reduction counts',len(satisfying),len(cliques))
# CRT and modular exponentiation
assert 2*8-14==2 and 8%2==14%2==0
assert [x for x in range(56) if x%8==2 and x%14==8]==[50]
assert not [x for x in range(56) if x%8==2 and x%14==9]
r,b,e=1,7,23; states=[(r,b,e)]
while e:
 if e%2: r=r*b%31
 b=b*b%31; e//=2; states.append((r,b,e))
assert r==pow(7,23,31)==10
print('power',states)
# Exact monotone hull and certificate
P=[(0,0),(5,0),(5,2),(0,2),(3,1),(2,0),(5,1),(0,0)]
def cross(a,b,c): return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
def chain(points):
 S=[]
 for q in points:
  while len(S)>=2 and cross(S[-2],S[-1],q)<=0: S.pop()
  S.append(q)
 return S
Q=sorted(set(P)); H=chain(Q)[:-1]+chain(Q[::-1])[:-1]
assert H==[(0,0),(5,0),(5,2),(0,2)]
assert all(cross(a,b,q)>=0 for a,b in zip(H,H[1:]+H[:1]) for q in P)
area=F(sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(H,H[1:]+H[:1])),2)
assert area==10 and cross((0,0),(1,1),(2,F(2)+F(1,10**20)))==F(1,10**20)
print('hull',H,'area',area)
# Exact equation, polynomial coefficient identity, integer enumeration
assert F(2**2-9,2-3)==5
# (x+2y)(x-2y)+4(y^2-3), coefficient dict
certificate={(2,0):1,(0,2):-4+4,(0,0):-12}
assert {k:v for k,v in certificate.items() if v}=={(2,0):1,(0,0):-12}
pairs=[(x,y) for x in range(5) for y in range(5) if x+3*y==7]
assert pairs==[(1,2),(4,1)] and all(x%3==1 for x,y in pairs)
print('integer pairs',pairs)
# LP exact certificates
x,y=F(1),F(3); u,v=F(3,2),F(1,2)
assert x+y>=4 and 3*x+y>=6 and x>=0 and y>=0
assert u>=0 and v>=0 and u+3*v<=3 and u+v<=2
assert 3*x+2*y==4*u+6*v==9
# Inverse normal equation; OLS exact
z=(F(1,2),F(1)); residual=z[0]+2*z[1]-3
assert residual==-F(1,2)
assert (2*z[0]+2*z[1],2*z[0]+5*z[1])==(F(3),F(6))
assert residual**2+sum(q*q for q in z)==F(3,2)
X=list(map(F,[0,1,2,3])); Y=list(map(F,[1,2,2,4])); slope=F(9,10); intercept=F(9,10)
R=[b-intercept-slope*a for a,b in zip(X,Y)]
assert R==[F(1,10),F(1,5),-F(7,10),F(2,5)]
assert sum(R)==sum(a*r for a,r in zip(X,R))==0
assert sum(r*r for r in R)==F(7,10)
assert F(7,14)==F(1,2) and F(7*7,14**2*15)==F(1,60)
print('LP',3*x+2*y,'inverse',z,'OLS',intercept,slope,R)
# Negative-cycle relevance closure
E2=[('s','a',0),('a','a',-1),('s','t',7)]
R={'t'}
while True:
 N=R|{u for u,v,w in E2 if v in R}
 if N==R: break
 R=N
assert R=={'s','t'}
# Memoized states have distinct continuations
assert any(sum([2,5][i] for i in range(2) if m>>i&1)==2 for m in range(4))
assert not any(sum([5][i] for i in range(1) if m>>i&1)==2 for m in range(2))
# Invalid LP candidate dual
assert 2>=1 and not 2<=1 and 1==1
print('all exact checks completed')
```

Final executed stdout (exit 0; stderr empty):

```text
3.14.5
subset [1, 3] [[0], [0, 6], [0, 6, 9, 15], [0, 6, 9, 12, 15, 18, 21, 27], [0, 6, 9, 12, 15, 18, 20, 21, 26, 27, 29]]
interval [0, 0, 1, 2, 3] [0, 4, 7, 10, 12, 18] [1, 3, 5]
greedy [2, 0, 3] 13 array [1, 2, 3, 1, 5, 1, 1, 1, 9] 24
reduction counts 5 17
power [(1, 7, 23), (7, 18, 11), (2, 14, 5), (28, 10, 2), (28, 7, 1), (10, 18, 0)]
hull [(0, 0), (5, 0), (5, 2), (0, 2)] area 10
integer pairs [(1, 2), (4, 1)]
LP 9 inverse (Fraction(1, 2), Fraction(1, 1)) OLS 9/10 9/10 [Fraction(1, 10), Fraction(1, 5), Fraction(-7, 10), Fraction(2, 5)]
all exact checks completed
```

No Lean targets, solver proof traces, floating calculations, or sampling runs were checked. External theorem provenance and the generic input parser/runtime are outside this evidence.
