"""Finite checks of the worked examples in math-algorithms/references/implementation-hazards.md."""

import heapq
import math
import random
import unittest


def lower_bound(a, x):
    lo, hi = 0, len(a)
    while lo < hi:
        mid = lo + (hi - lo) // 2
        if a[mid] < x:
            lo = mid + 1
        else:
            hi = mid
    return lo


def dijkstra(n, adj, s):
    dist = [math.inf] * n
    dist[s] = 0
    heap = [(0, s)]
    while heap:
        d, u = heapq.heappop(heap)
        if d > dist[u]:
            continue  # stale entry
        for v, w in adj[u]:
            if d + w < dist[v]:
                dist[v] = d + w
                heapq.heappush(heap, (dist[v], v))
    return dist


def bellman_ford(n, adj, s):
    dist = [math.inf] * n
    dist[s] = 0
    for _ in range(n - 1):
        for u in range(n):
            for v, w in adj[u]:
                dist[v] = min(dist[v], dist[u] + w)
    return dist


def wrap32(x):
    return (x + 2**31) % 2**32 - 2**31


class AlgorithmHazardTests(unittest.TestCase):
    def test_lower_bound_exhaustive_on_small_inputs(self):
        arrays = set()
        for n in range(6):
            for code in range(4**n):
                a = sorted((code >> (2 * i)) & 3 for i in range(n))
                arrays.add(tuple(a))
                for x in range(-1, 5):
                    self.assertEqual(lower_bound(a, x), sum(v < x for v in a))
        self.assertEqual(len(arrays), 126)

    def test_midpoint_sum_overflows_32_bits(self):
        lo, hi = 1_500_000_000, 2_000_000_000
        self.assertLess(wrap32(lo + hi), 0)
        self.assertEqual(lo + wrap32(hi - lo) // 2, 1_750_000_000)

    def test_subtraction_comparator_overflows_32_bits(self):
        a, b = 2_000_000_000, -2_000_000_000
        self.assertGreater(a, b)
        self.assertLess(wrap32(a - b), 0)

    def test_lazy_deletion_dijkstra_matches_independent_oracle(self):
        rng = random.Random(0)
        for _ in range(300):
            n = rng.randint(1, 7)
            adj = [[(rng.randrange(n), rng.randint(0, 9)) for _ in range(rng.randint(0, 4))] for _ in range(n)]
            self.assertEqual(dijkstra(n, adj, 0), bellman_ford(n, adj, 0))

    def test_worked_relabel_example(self):
        # s=0, a=1, b=2: the first label of b (5) is later improved to 3 through a.
        adj = [[(2, 5), (1, 2)], [(2, 1)], []]
        self.assertEqual(dijkstra(3, adj, 0), [0, 2, 3])

    def test_doubling_ratio_identifies_growth(self):
        n = 10**6
        self.assertAlmostEqual(2 * n * math.log2(2 * n) / (n * math.log2(n)), 2.1, places=1)
        self.assertEqual((2 * n) ** 2 / n**2, 4)

    def test_operation_budget_figures(self):
        n = 10**5
        self.assertEqual(n * n, 10**10)
        self.assertLess(n * math.log2(n), 2 * 10**6)


if __name__ == "__main__":
    unittest.main()
