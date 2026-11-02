# Strategic games and incentive certificates

Use for finite equilibrium calculations, zero-sum guarantees, correlated
recommendations, and sequential decisions. Define players, actions, payoffs,
information, and permitted deviations. Equilibrium, welfare, and an empirical
prediction of play answer different questions.

## Select the equilibrium concept

| Model | Proof obligation | Common incomplete calculation |
| --- | --- | --- |
| Pure Nash | every unilateral action change fails to improve payoff | checking only one player's response |
| Mixed Nash | product distributions and every pure deviation bound | indifference on an incomplete support |
| Zero-sum value | opposing worst-case payoff bounds | one strategy without its guarantee |
| Correlated equilibrium | joint law and all obedience inequalities | treating correlated actions as independent |
| Sequential rationality | admissible strategies and continuation incentives | a normal-form equilibrium with unsupported threats |

Finite games need not have pure equilibria. Mixed-strategy existence theorems
have finite-action and expected-payoff hypotheses; an explicit proposed
equilibrium still needs its own incentive checks.

## Mixed supports and all deviations

For a proposed product profile:

1. Verify each probability vector lies in its simplex.
2. Compute every pure action's expected payoff against the others' strategies.
3. Check supported actions have the attained maximum payoff.
4. Check every unsupported action has no larger payoff.

Linearity then bounds every mixed deviation by the same maximum. Indifference
equations identify candidates; they do not by themselves prove probabilities
are nonnegative or exclude better actions outside the guessed support.

## Worked zero-sum saddle point

Let the row player's payoff matrix be

```text
A = [[3,0],
     [1,2]],
```

and let the column player's payoff be its negative. If row chooses its first
action with probability `p`, its payoffs against the two pure columns are
`1+2p` and `2-2p`. They agree at `p=1/4`, with value `3/2`.
Consequently this row strategy earns exactly `3/2` against every column mixture.

If column chooses its first action with probability `q`, the two pure rows
earn `3q` and `2-q`. At `q=1/2`, both are `3/2`, so no row mixture can
earn more. The two matching guarantees prove the game value is `3/2`, and
the displayed strategies are mutual best responses.

This verification uses no inference from an optimizer's success flag. It also
proves uniqueness here: if `p<1/4`, column one gives less than `3/2`; if
`p>1/4`, column two does. The analogous two inequalities force `q=1/2`.
Uniqueness of this example does not extend to arbitrary zero-sum games.

## Matrix-game certificates

For row-maximizing payoff matrix `A`, distributions `p,q` and scalar `v`
certify value `v` when

```text
p >= 0, sum(p)=1, p^T A >= v 1^T,
q >= 0, sum(q)=1, A q <= v 1.
```

The first inequalities give a lower guarantee for row against any pure column
and hence any mixture. The second give an upper guarantee for row against
the proposed column mixture. Thus the bounds match and prove a saddle point.
Payoff shifts and positive scalings change the numerical value predictably;
negative scaling reverses preference and cannot be silently applied.

For approximate certificates, report the maximum unilateral improvement in the
original payoff units. A numerical feasibility tolerance is not automatically
that incentive bound, especially after scaling the matrix.

## Correlated recommendations

Let `pi(a)` be a joint action distribution. For every player `i`, recommended
action `s`, and alternative `t`, check

```text
sum_{a_-i} pi(s,a_-i) [u_i(s,a_-i)-u_i(t,a_-i)] >= 0.
```

These unconditional obedience inequalities handle zero-probability recommendations
without division. They differ from Nash conditions because conditioning on a
recommendation can change beliefs about the other players' actions.
Normalize and check every relevant recommendation-deviation pair.

A joint distribution supported on efficient outcomes is not automatically
obedient. Conversely, an equilibrium need not maximize welfare. Verify incentives
and any welfare comparison separately under the same feasible action model.

## Sequential and incomplete-information models

For a finite perfect-information tree, backward induction requires terminal
payoffs and choices available at each node. Include every subgame when claiming
subgame perfection. In an imperfect-information game, actions at nodes in one
information set must respect indistinguishability; a strategy cannot observe
the hidden node.

Bayesian or sequential equilibrium claims need specified types, prior, beliefs,
and consistency requirements of the selected concept. A best response computed
with future or unavailable information solves a different game.
Dynamic or infinite-horizon claims require their own convergence and existence
arguments; a finite truncation is not automatically an equilibrium of the limit.

## Verification route

Keep payoff tables, supports, probability vectors, and the full list of deviation
payoffs or inequalities. Rational certificates can be checked exactly; solving
indifference equations and then omitting unused actions is insufficient.
For large finite zero-sum models use the
[certificate guide](../../math-algorithms/references/certificates.md), preserving
the sign conventions and payoff interpretation.

## Source locators read

Original synthesis from `math-skills-main`:

- `research-game-theory/references/domain-playbook.md`
- `research-game-theory/references/method-selection.md`
- `research-game-theory/references/acceptance-cases.md`
