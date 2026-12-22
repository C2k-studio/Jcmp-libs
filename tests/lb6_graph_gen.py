# Cases for tests/graph_test.jex: plain Python (heapq Dijkstra, queue BFS, Kahn's topological sort with the smallest free node first, union-find for groups and Kruskal) on 60 random graphs.
# Usage: python3 -I tests/lb6_graph_gen.py > tests/fixtures/graph_cases.txt
import random, heapq
rnd = random.Random(44)
def uf(n):
    p = list(range(n))
    def f(x):
        while p[x] != x: p[x] = p[p[x]]; x = p[x]
        return x
    return p, f
def comp(n, E):
    p, f = uf(n)
    for u, v, w in E: p[f(u)] = f(v)
    low = {}; out = []
    for i in range(n):
        r = f(i); low.setdefault(r, i); out.append(low[r])
    return out
def kr(n, E):
    p, f = uf(n); t = 0
    for u, v, w in sorted(E, key=lambda e: e[2]):
        a, b = f(u), f(v)
        if a != b: p[a] = b; t += w
    return t
def adj(n, E, directed):
    A = [[] for _ in range(n)]
    for u, v, w in E:
        A[u].append((v, w))
        if not directed: A[v].append((u, w))
    return A
def dij(n, A, s):
    d = [-1] * n; d[s] = 0; h = [(0, s)]
    while h:
        x, u = heapq.heappop(h)
        if x > d[u]: continue
        for v, w in A[u]:
            if d[v] < 0 or x + w < d[v]: d[v] = x + w; heapq.heappush(h, (d[v], v))
    return d
def bfs(n, A, s):
    d = [-1] * n; d[s] = 0; q = [s]
    for u in q:
        for v, w in A[u]:
            if d[v] < 0: d[v] = d[u] + 1; q.append(v)
    return d
def topo(n, E):
    indeg = [0] * n; A = [[] for _ in range(n)]
    for u, v, w in E: indeg[v] += 1; A[u].append(v)
    used = [0] * n; out = []
    for _ in range(n):
        u = next((i for i in range(n) if not used[i] and indeg[i] == 0), None)
        if u is None: break
        used[u] = 1; out.append(u)
        for v in A[u]: indeg[v] -= 1
    return out
for t in range(60):
    n = rnd.randrange(1, 13); m = rnd.randrange(0, n * 3)
    directed = t % 2 == 0
    E = [(rnd.randrange(n), rnd.randrange(n), rnd.randrange(0, 20)) for _ in range(m)]
    if t % 3 == 0 and directed: E = [(min(u, v), max(u, v), w) for u, v, w in E if u != v]
    A = adj(n, E, directed); s = rnd.randrange(n)
    print("graph %d %d %s" % (n, 1 if directed else 0, ",".join("%d:%d:%d" % e for e in E) or "-"))
    print("expect %d %s | %s | %s | %s | %d" % (s, ",".join(map(str, dij(n, A, s))), ",".join(map(str, bfs(n, A, s))), ",".join(map(str, topo(n, E))) if directed else "-", ",".join(map(str, comp(n, E))), kr(n, E)))
