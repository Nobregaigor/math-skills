# Probability, stopping, and stochastic structure

Use for random limits, martingales, branching, connectivity probabilities, or
stationary models. Specify the probability space, measurable variables,
filtration, dependence, integrability, and convergence mode relevant to the claim.

## Select a mechanism

| Goal | Mechanism | Gate |
| --- | --- | --- |
| Exchange expectation and a limit | domination or uniform integrability | correct convergence mode and tail control |
| Stop a martingale | bounded stopping or an applicable extension | adaptedness, stopping-time property, integrability |
| Extinction probability | offspring generating function | actual independence and minimal fixed-point selection |
| Nonpercolation bound | count paths and union bound | graph degree and bond/site law |
| Stationary queue | balance and normalization | arrival/service assumptions and positive recurrence |
| Ergodic average | exact finite decomposition or named theorem | invariant measure and correct invariant projection |

Stationarity is a property of joint laws under time shifts. It does not imply
independence, mixing, or that one trajectory's averages equal ensemble means.
Similarly, probability convergence alone does not imply convergence of means.

## Worked bounded-stopping proof

Let `(M_k,F_k)` be an integrable discrete-time martingale and `tau<=N` a
nonnegative stopping time. Pathwise,

```text
M_tau = M_0 + sum_(k=0)^(N-1) 1_{tau>k}(M_(k+1)-M_k).
```

The event `{tau>k}` belongs to `F_k`, and its indicator is bounded. Conditional
expectation and the martingale identity therefore give expectation zero for
each summand. The sum is finite and every term integrable, so
`E[M_tau]=E[M_0]`. No independence of the increments was used.

The finite bound is not cosmetic. With independent fair bits, let
`M_n=2^n` if the first `n` bits are all heads, and zero otherwise; `M_0=1`.
Conditioning on the next bit proves it is a nonnegative martingale. If `tau`
is the first tail, then `P(tau>n)=2^(-n)` and `tau` is finite almost surely,
but `M_tau=0`. Thus `E[M_tau]=0!=1`. An extension from bounded stopping must
control the limiting expectations; almost sure finite stopping is insufficient.

## Worked branching extinction construction

Take iid offspring with probability `1/3` of zero children and `2/3` of two,
starting from one ancestor. Its generating function is `f(s)=1/3+2s^2/3`.
Let `q_n` be the probability the population is zero by generation `n`, with
`q_0=0`. Conditioning on the ancestor's offspring and independent descendant
trees gives `q_(n+1)=f(q_n)`.

These probabilities increase and stay in `[0,1]`; their limit `q` is the
eventual extinction probability by continuity from below of probability.
Continuity of this polynomial gives `q=f(q)`. For any fixed point `r in [0,1]`,
induction gives `q_n<=r`, so the limit is the smallest fixed point.

```text
2q^2-3q+1=0, with roots 1/2 and 1.
```

Hence extinction probability is `1/2`. From `k` independent ancestors it is
`2^(-k)`. The mean offspring is `4/3`, yet survival is not certain.
The deterministic one-child law has mean one and never dies out from a
positive population; retain that exception in critical-extinction claims.

## A graph probability bound with declared scope

Consider independent bond percolation with edge probability `p` on a simple
graph of maximum degree `D>=2`. At most `D(D-1)^(n-1)` self-avoiding paths
of length `n>=1` start at a fixed vertex. Each specified path is open with
probability `p^n`, so the union bound gives

```text
P(an open self-avoiding path of length n starts here)
  <= D*p * (p*(D-1))^(n-1).
```

If `p(D-1)<1`, this tends to zero. An infinite cluster containing the vertex
would contain paths of every length, because the degree bound makes each
finite-radius ball finite. Thus its probability is zero. This is a sufficient
nonpercolation range, not an exact critical threshold for every graph.
Dependence between edges invalidates the path product unless separately justified.

## Stationarity and queue normalization

For an M/M/1 queue, assume independent Poisson arrivals of rate `lambda>0`,
exponential service rate `mu>0`, one server, and infinite capacity. Balance
suggests `pi_(n+1)=rho*pi_n`, where `rho=lambda/mu`. Normalization is possible
when `rho<1`, giving `pi_n=(1-rho)rho^n` and mean occupancy `rho/(1-rho)`.
Verify these probabilities satisfy the generator's stationarity equations.
For `rho>=1` this geometric construction cannot be normalized; the same
stationary probability formula is unavailable.

Other service laws require a different model. A mean service duration alone
does not determine waiting-time moments. Little's relation needs compatible
long-run quantities and a justified stable regime, including effective arrivals
when customers can be rejected.

For an invariant permutation of a finite probability space, decompose it into
cycles with equal point weights within each supported cycle. A single supported
cycle is ergodic, but a cycle of length above one is not mixing: its return
correlations repeat periodically. Zero-mass cycles do not change that
measure-theoretic conclusion.

## Distinguish pricing measures in finite abstract models

For a frictionless one-period two-state stock model with initial price `s>0`,
terminal prices `s*d` and `s*u`, and risk-free gross return `R`, assume
`R>0`, `d<R<u`, and unrestricted trading. Matching both payoffs of a replicable claim
gives its discounted expectation under weight `q=(R-d)/(u-d)` on the up state.
This follows from linear replication: a stock payoff has expectation `R*s`
under those weights, and a bond payoff has its usual discounted value.
It identifies the model's replication price, not the historical probability
of an up move. Trading constraints or incomplete payoff spans change the claim.

## Verification and limits

Compute finite probabilities exactly where possible; verify all transition
rows and normalizations. For a limiting theorem, record the actual probability
mode and moment hypotheses. Simulations neither certify an infinite cluster
nor establish optional stopping or almost-sure convergence.

This guide supplies the constructions above, not arbitrary stochastic-integral,
continuous-time pricing, or queueing limit theorems. Those require their exact
admissibility, domain, and integrability conditions from an inspected source.

## Source files read

In `math-skills-main`, each of `research-probability-theory`,
`research-stochastic-processes`, `research-branching-processes`,
`research-percolation-theory`, `research-queueing-theory`, and
`research-financial-mathematics`: `references/domain-playbook.md`,
`references/method-selection.md`, and `references/acceptance-cases.md`.
Also `research-ergodic-theory/references/playbook.md`.
