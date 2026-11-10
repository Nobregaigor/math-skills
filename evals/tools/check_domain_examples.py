#!/usr/bin/env python3
"""Exact executable oracles for selected domain examples; not an agent benchmark."""

from __future__ import annotations

import itertools
import json
from fractions import Fraction as F
from math import gcd


def weighted_intervals():
    jobs = sorted([(1, 3, 5), (2, 5, 6), (4, 6, 5), (6, 7, 4), (5, 8, 11), (7, 9, 2)], key=lambda j: j[1])
    best = [0]
    for i, (start, _, value) in enumerate(jobs):
        previous = max((j + 1 for j in range(i) if jobs[j][1] <= start), default=0)
        best.append(max(best[-1], value + best[previous]))
    feasible = []
    for flags in itertools.product((0, 1), repeat=len(jobs)):
        chosen = [j for j, flag in zip(jobs, flags) if flag]
        if all(a[1] <= b[0] for a, b in zip(chosen, chosen[1:])):
            feasible.append(sum(j[2] for j in chosen))
    assert best[-1] == max(feasible) == 17


def valid_flow(capacities, flow, source, sink):
    if set(flow) - set(capacities):
        return False
    if any(not 0 <= flow.get(e, 0) <= c for e, c in capacities.items()):
        return False
    vertices = {v for edge in capacities for v in edge}
    balance = {v: sum(flow.get(e, 0) for e in capacities if e[1] == v)
               - sum(flow.get(e, 0) for e in capacities if e[0] == v) for v in vertices}
    return all(balance[v] == 0 for v in vertices - {source, sink}) and balance[source] == -balance[sink]


def flow_cut():
    capacities = {("s", "a"): 3, ("s", "b"): 2, ("a", "b"): 1, ("a", "t"): 2, ("b", "t"): 3}
    flow = dict(capacities)
    assert valid_flow(capacities, flow, "s", "t")
    value = sum(flow[e] for e in capacities if e[0] == "s")
    cut = {"s"}
    cut_value = sum(c for (u, v), c in capacities.items() if u in cut and v not in cut)
    assert value == cut_value == 5
    invalid = dict(flow)
    invalid[("a", "b")] = 0
    assert not valid_flow(capacities, invalid, "s", "t")
    invalid = dict(flow, phantom=1)
    assert not valid_flow(capacities, invalid, "s", "t")


def lp_duality():
    a = [[F(1), F(1)], [F(1), F(0)]]
    b, c = [F(4), F(1)], [F(2), F(3)]
    x, y = [F(4), F(0)], [F(2), F(0)]
    assert all(v >= 0 for v in x + y)
    assert all(sum(ai * xi for ai, xi in zip(row, x)) >= bi for row, bi in zip(a, b))
    assert all(sum(a[i][j] * y[i] for i in range(2)) <= c[j] for j in range(2))
    primal = sum(ci * xi for ci, xi in zip(c, x))
    dual = sum(bi * yi for bi, yi in zip(b, y))
    assert primal == dual == 8
    bad_y = [F(3), F(0)]
    assert sum(a[i][0] * bad_y[i] for i in range(2)) > c[0]


def combine_crt(a, m, b, n):
    if m <= 0 or n <= 0:
        raise ValueError("positive moduli required")
    g = gcd(m, n)
    if (b - a) % g:
        return None
    reduced = n // g
    step = 0 if reduced == 1 else ((b - a) // g * pow(m // g, -1, reduced)) % reduced
    modulus = m * reduced
    return (a + m * step) % modulus, modulus


def crt_coverage():
    assert combine_crt(4, 6, 6, 8) == (22, 24)
    assert combine_crt(4, 6, 5, 8) is None
    for m in range(1, 8):
        for n in range(1, 8):
            modulus = m * n // gcd(m, n)
            for a in range(m):
                for b in range(n):
                    expected = [v for v in range(modulus) if v % m == a and v % n == b]
                    result = combine_crt(a, m, b, n)
                    assert (result is None) == (not expected)
                    if result is not None:
                        assert result == (expected[0], modulus)
    try:
        combine_crt(0, 0, 1, 2)
    except ValueError:
        pass
    else:
        raise AssertionError("zero modulus accepted")


def rank_f2(matrix):
    work = [row[:] for row in matrix]
    pivot = 0
    for col in range(len(work[0]) if work else 0):
        candidate = next((i for i in range(pivot, len(work)) if work[i][col] % 2), None)
        if candidate is None:
            continue
        work[pivot], work[candidate] = work[candidate], work[pivot]
        for i in range(len(work)):
            if i != pivot and work[i][col] % 2:
                work[i] = [(a + b) % 2 for a, b in zip(work[i], work[pivot])]
        pivot += 1
    return pivot


def finite_homology():
    boundary_one = [[1, 0, 1], [1, 1, 0], [0, 1, 1]]
    boundary_two = [[1], [1], [1]]
    assert all(sum(row[j] * boundary_two[j][0] for j in range(3)) % 2 == 0 for row in boundary_one)
    assert rank_f2(boundary_one) == 2
    assert 3 - rank_f2(boundary_one) == 1  # Boundary cycle, no two-cell.
    assert 3 - rank_f2(boundary_one) - rank_f2(boundary_two) == 0  # Filled triangle.
    assert 3 - rank_f2(boundary_one) == 1  # H_0 dimension.


def cyclic_tensor():
    for m in range(1, 12):
        for n in range(1, 12):
            image = {(m * x) % n for x in range(n)}
            kernel = {x for x in range(n) if (m * x) % n == 0}
            assert len(kernel) == gcd(m, n)
            assert n // len(image) == gcd(m, n)
    assert gcd(6, 4) == 2


def finite_element_energy():
    h = F(1, 2)
    stiffness = 2 / h
    load = h
    coefficient = load / stiffness
    assert coefficient == F(1, 8)
    energy = F(1, 2) * stiffness * coefficient ** 2 - load * coefficient
    assert energy == -F(1, 32)
    for perturbation in (F(-1), F(-1, 3), F(0), F(2, 7), F(1)):
        altered = coefficient + perturbation
        altered_energy = F(1, 2) * stiffness * altered ** 2 - load * altered
        assert altered_energy - energy == F(1, 2) * stiffness * perturbation ** 2
    assert energy - (-F(1, 24)) == F(1, 96)


def regression_normal_equations():
    xs, ys = [F(0), F(1), F(2)], [F(1), F(2), F(2)]
    intercept, slope = F(7, 6), F(1, 2)
    residuals = [y - intercept - slope * x for x, y in zip(xs, ys)]
    assert sum(residuals) == 0 and sum(x * r for x, r in zip(xs, residuals)) == 0
    assert len(xs) * sum(x * x for x in xs) - sum(xs) ** 2 == 6
    loss = sum(r * r for r in residuals)
    for da, db in itertools.product((F(-1), F(0), F(1, 3)), repeat=2):
        perturbed = sum((y - (intercept + da) - (slope + db) * x) ** 2 for x, y in zip(xs, ys))
        assert perturbed - loss == sum((da + db * x) ** 2 for x in xs)


def conditional_cut():
    edges = {(0, 1): 3, (1, 2): 2, (2, 3): 5, (3, 0): 4, (0, 2): 1}
    assigned = {}

    def conditional_value(labels):
        return sum(F(weight) * (int(labels[u] != labels[v]) if u in labels and v in labels else F(1, 2))
                   for (u, v), weight in edges.items())

    initial = conditional_value(assigned)
    for vertex in range(4):
        before = conditional_value(assigned)
        scores = [conditional_value(assigned | {vertex: color}) for color in (0, 1)]
        assert sum(scores) / 2 == before
        assigned[vertex] = int(scores[1] > scores[0])
        assert conditional_value(assigned) >= before
    assert conditional_value(assigned) >= initial == F(sum(edges.values()), 2)


def reviewed_hypothesis_counterexamples():
    laplacian = [[3, 0, -1, -2], [0, 7, -3, -4], [-1, -3, 4, 0], [-2, -4, 0, 6]]
    vector = [1, -1, 0, 0]
    image = [sum(a * b for a, b in zip(row, vector)) for row in laplacian]
    assert image == [3, -7, 2, 2]  # Arbitrary bipartite weights destroy the claimed subspace.
    signed_triangle = [[F(3, 4), F(1, 4), F(-1)], [F(1, 4), F(3, 4), F(-1)], [F(-1), F(-1), F(2)]]
    for eigenvalue, eigenvector in ((F(0), [1, 1, 1]), (F(1, 2), [1, -1, 0]), (F(3), [1, 1, -2])):
        assert [sum(a * b for a, b in zip(row, eigenvector)) for row in signed_triangle] == [eigenvalue * v for v in eigenvector]
    b = [[1, 1], [0, 0]]
    transpose = [list(row) for row in zip(*b)]
    gram = [[sum(transpose[i][k] * b[k][j] for k in range(2)) for j in range(2)] for i in range(2)]
    norm_one = lambda matrix: max(sum(abs(v) for v in column) for column in zip(*matrix))
    assert norm_one(b) == 1 and norm_one(gram) == 2
    assert F(norm_one(gram), 2) > F(norm_one(b) ** 2, 2)
    assert norm_one(gram) <= norm_one(transpose) * norm_one(b)
    gamma = -1
    second_stage_costs = [0, 1]
    claimed_recursion = gamma * min(second_stage_costs)
    actual_minimum = min(gamma * value for value in second_stage_costs)
    assert claimed_recursion == 0 and actual_minimum == -1


def fox_coloring():
    operation = lambda a, b: (2 * b - a) % 3
    for a, b, c in itertools.product(range(3), repeat=3):
        assert operation(a, a) == a
        assert operation(operation(a, b), b) == a
        assert operation(operation(a, b), c) == operation(operation(a, c), operation(b, c))
    colorings = [(a, b, c) for a, b, c in itertools.product(range(3), repeat=3)
                 if (2 * a - b - c) % 3 == (2 * b - a - c) % 3 == (2 * c - a - b) % 3 == 0]
    assert len(colorings) == 9
    assert sum(a == b == c for a, b, c in colorings) == 3


CHECKS = [weighted_intervals, flow_cut, lp_duality, crt_coverage, finite_homology,
          cyclic_tensor, finite_element_energy, regression_normal_equations, conditional_cut,
          reviewed_hypothesis_counterexamples, fox_coloring]


def main():
    for check in CHECKS:
        check()
    print(json.dumps({"verification": "exact-standard-library-self-checks", "checks": [f.__name__ for f in CHECKS],
                      "scope": "finite examples and independent small oracles, not general agent performance"}))


if __name__ == "__main__":
    main()
