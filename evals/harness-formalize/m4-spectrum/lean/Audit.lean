import Bipartite
example (c : ℝ) :
    (∀ x : Fin 7 → ℝ, Bipartite.total x = 0 →
      c * Bipartite.normSq x ≤ Bipartite.energy x) ↔ c ≤ 6/5 :=
  Bipartite.best_constant c
example (x : Fin 7 → ℝ) (h : Bipartite.total x = 0) :
    Bipartite.energy x = (6/5)*Bipartite.normSq x ↔
    x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0 ∧ x 3+x 4+x 5+x 6 = 0 :=
  Bipartite.equality_vectors x h
example (x : Fin 7 → ℝ) :
    ∃! a : Fin 7 → ℝ, x = fun k => ∑ i, a i*Bipartite.basisVector i k :=
  Bipartite.complete_eigenbasis x
#print axioms Bipartite.basis_eigenvector
#print axioms Bipartite.inner_decode
#print axioms Bipartite.degree_values
#print axioms Bipartite.witness_properties
