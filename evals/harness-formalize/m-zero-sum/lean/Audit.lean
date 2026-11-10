import Game

example (p : Game.Strategy) :
    (Game.Mixed p ∧ ∀ q, Game.Mixed q → 0 ≤ Game.payoff p q) ↔
    p = Game.star := Game.row_optimal_iff p

example (q : Game.Strategy) :
    (Game.Mixed q ∧ ∀ p, Game.Mixed p → Game.payoff p q ≤ 0) ↔
    q = Game.star := Game.col_optimal_iff q

example (p q : Game.Strategy) :
    (Game.Mixed p ∧ Game.Mixed q ∧
      (∀ r, Game.Mixed r → Game.payoff r q ≤ Game.payoff p q) ∧
      (∀ s, Game.Mixed s → Game.payoff p q ≤ Game.payoff p s)) ↔
    p = Game.star ∧ q = Game.star := Game.nash_iff p q
