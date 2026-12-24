// graph 0.1.0 -- nodes and edges: shortest ways (BFS, Dijkstra), order of tasks (topological sort), groups (components, union-find), cheapest tree (Kruskal).   #import <graph>   (license: MPL-2.0)
//   using Graph;   // the short form: then write the calls without Graph::   (the full form Graph::name(...) always works)
//   Graph g = Graph::make(5, false);              // 5 nodes numbered 0 .. 4; false: an edge goes both ways (true: one way, from -> to)
//   g.add_edge(0, 1, 7);  g.add_edge(1, 2, 3);    // from, to, a weight (a whole number; 1 when you only count steps); false when a node is out of range
//   i64[] dist = g.dijkstra(0);                   // the cheapest cost from node 0 to every node, -1 where there is no way; an empty array for a node out of range or a negative weight
//   i64[] hops = g.bfs(0);                        // the fewest edges (weights ignored), -1 where there is no way
//   i64[] way = g.path(0, 2);                     // the nodes of a cheapest way, 0 first and 2 last; empty when there is none
//   i64[] order = g.toposort();                   // directed graph: every edge goes from an earlier node to a later one in the list; fewer than n nodes in the list means a cycle (the smallest free node first)
//   i64[] group = g.components();                 // the group of each node: the smallest node of its group (edges counted both ways)
//   i64 cost = g.kruskal();                       // the weight of the cheapest tree (a forest when the graph is in pieces); edges counted both ways
//   UnionFind u = UnionFind::make(n);  u.union(a, b);  u.same(a, b);  u.find(a);  u.count();      // groups that you join one by one
// Methods only: a Graph holds arrays, so do not pass it by value to a function (it moves): pass it with @g or use it where it lives. Call g.free() when you are done (and u.free()).
// Cost: Dijkstra and toposort take about n * n steps (fine up to some thousands of nodes); BFS, components and Kruskal about n + edges (Kruskal sorts the edges first).
#import <stdlib>

struct UnionFind {
    i64[] parent;
    i64[] size;
    i64 groups;

    void free(self) { self.parent.free(); self.size.free(); }
    static UnionFind make(i64 n) {
        UnionFind u;
        if n < 0 { n = 0; }
        u.parent = arr(n + 1);
        u.size = arr(n + 1);
        for i = 0 < n; i++ { u.parent.push(i); u.size.push(1); }
        u.groups = n;
        return u;
    }
    // the head of the group of a (a itself when it is out of range)
    i64 find(self, i64 a) {
        if a < 0 || a >= self.parent.len { return a; }
        i64 r = a;
        while self.parent[r] != r { r = self.parent[r]; }
        while self.parent[a] != r { i64 nx = self.parent[a]; self.parent[a] = r; a = nx; }
        return r;
    }
    // true when two groups were joined; false when they were one already (or a node is out of range)
    bool union(self, i64 a, i64 b) {
        if a < 0 || b < 0 || a >= self.parent.len || b >= self.parent.len { return false; }
        i64 x = self.find(a);
        i64 y = self.find(b);
        if x == y { return false; }
        if self.size[x] < self.size[y] { i64 t = x; x = y; y = t; }
        self.parent[y] = x;
        self.size[x] += self.size[y];
        self.groups -= 1;
        return true;
    }
    bool same(self, i64 a, i64 b) { return self.find(a) == self.find(b); }
    i64 count(self) { return self.groups; }
}

struct Graph {
    i64 n;
    bool directed;
    i64[] eu;                 // the edges as added: from, to, weight
    i64[] ev;
    i64[] ew;
    i64[] head;               // the first arc of each node (-1: none); an arc 2 e goes eu -> ev, an arc 2 e + 1 goes ev -> eu (undirected only)
    i64[] nxt;                // the next arc of the same node
    bool negative;

    void free(self) { self.eu.free(); self.ev.free(); self.ew.free(); self.head.free(); self.nxt.free(); }

    static Graph make(i64 n, bool directed) {
        Graph g;
        if n < 0 { n = 0; }
        g.n = n;
        g.directed = directed;
        g.eu = arr(8);
        g.ev = arr(8);
        g.ew = arr(8);
        g.nxt = arr(16);
        g.head = arr(n + 1);
        for i = 0 < n; i++ { g.head.push(0 - 1); }
        g.negative = false;
        return g;
    }
    i64 edges(self) { return self.eu.len; }

    bool add_edge(self, i64 u, i64 v, i64 w) {
        if u < 0 || v < 0 || u >= self.n || v >= self.n { return false; }
        i64 e = self.eu.len;
        self.eu.push(u);
        self.ev.push(v);
        self.ew.push(w);
        if w < 0 { self.negative = true; }
        self.nxt.push(self.head[u]);
        self.head[u] = 2 * e;
        self.nxt.push(0 - 1);
        if !self.directed {
            self.nxt[2 * e + 1] = self.head[v];
            self.head[v] = 2 * e + 1;
        }
        return true;
    }
    // the node an arc leads to
    i64 arc_to(self, i64 a) { if a % 2 == 0 { return self.ev[a / 2]; } return self.eu[a / 2]; }

    i64[] bfs(self, i64 src) {
        i64[] d = arr(self.n + 1);
        for i = 0 < self.n; i++ { d.push(0 - 1); }
        if src < 0 || src >= self.n { d.free(); i64[] none = arr(1); return none; }
        i64[] q = arr(self.n + 1);
        q.push(src);
        d[src] = 0;
        i64 at = 0;
        while at < q.len {
            i64 u = q[at];
            at += 1;
            i64 a = self.head[u];
            while a >= 0 {
                i64 v = self.arc_to(a);
                if d[v] < 0 { d[v] = d[u] + 1; q.push(v); }
                a = self.nxt[a];
            }
        }
        q.free();
        return d;
    }

    // the cheapest costs; the parents are put in `par` (a node that nothing leads to has -1)
    i64[] dijkstra_par(self, i64 src, i64[] par) {
        i64[] d = arr(self.n + 1);
        i64[] done = arr(self.n + 1);
        for i = 0 < self.n; i++ { d.push(0 - 1); done.push(0); par[i] = 0 - 1; }
        if src < 0 || src >= self.n || self.negative { d.free(); done.free(); i64[] none = arr(1); return none; }
        d[src] = 0;
        for round = 0 < self.n; round++ {
            i64 u = 0 - 1;
            for i = 0 < self.n; i++ { if done[i] == 0 && d[i] >= 0 && (u < 0 || d[i] < d[u]) { u = i; } }
            if u < 0 { break; }
            done[u] = 1;
            i64 a = self.head[u];
            while a >= 0 {
                i64 v = self.arc_to(a);
                i64 w = self.ew[a / 2];
                if done[v] == 0 && (d[v] < 0 || d[u] + w < d[v]) { d[v] = d[u] + w; par[v] = u; }
                a = self.nxt[a];
            }
        }
        done.free();
        return d;
    }
    i64[] dijkstra(self, i64 src) {
        i64[] par = arr(self.n + 1);
        for i = 0 < self.n; i++ { par.push(0 - 1); }
        i64[] d = self.dijkstra_par(src, par);
        par.free();
        return d;
    }
    i64[] path(self, i64 src, i64 dst) {
        i64[] out = arr(4);
        if dst < 0 || dst >= self.n { return out; }
        i64[] par = arr(self.n + 1);
        for i = 0 < self.n; i++ { par.push(0 - 1); }
        i64[] d = self.dijkstra_par(src, par);
        if d.len > 0 && d[dst] >= 0 {
            i64 at = dst;
            i64[] rev = arr(8);
            rev.push(at);
            while at != src { at = par[at]; rev.push(at); }
            for i = 0 < rev.len; i++ { out.push(rev[rev.len - 1 - i]); }
            rev.free();
        }
        d.free();
        par.free();
        return out;
    }

    i64[] toposort(self) {
        i64[] indeg = arr(self.n + 1);
        for i = 0 < self.n; i++ { indeg.push(0); }
        for e = 0 < self.eu.len; e++ { indeg[self.ev[e]] += 1; if !self.directed { indeg[self.eu[e]] += 1; } }
        i64[] out = arr(self.n + 1);
        i64[] used = arr(self.n + 1);
        for i = 0 < self.n; i++ { used.push(0); }
        for round = 0 < self.n; round++ {
            i64 u = 0 - 1;
            for i = 0 < self.n; i++ { if used[i] == 0 && indeg[i] == 0 { u = i; break; } }
            if u < 0 { break; }
            used[u] = 1;
            out.push(u);
            i64 a = self.head[u];
            while a >= 0 { indeg[self.arc_to(a)] -= 1; a = self.nxt[a]; }
        }
        indeg.free();
        used.free();
        return out;
    }

    i64[] components(self) {
        UnionFind u = UnionFind::make(self.n);
        for e = 0 < self.eu.len; e++ { u.union(self.eu[e], self.ev[e]); }
        i64[] low = arr(self.n + 1);
        for i = 0 < self.n; i++ { low.push(0 - 1); }
        i64[] out = arr(self.n + 1);
        for i = 0 < self.n; i++ {
            i64 r = u.find(i);
            if low[r] < 0 { low[r] = i; }
            out.push(low[r]);
        }
        low.free();
        u.free();
        return out;
    }

    i64 kruskal(self) {
        i64 m = self.eu.len;
        i64[] ord = arr(m + 1);
        for e = 0 < m; e++ { ord.push(e); }
        for i = 1 < m; i++ {          // insertion sort by weight (stable)
            i64 x = ord[i];
            i64 j = i - 1;
            while j >= 0 && self.ew[ord[j]] > self.ew[x] { ord[j + 1] = ord[j]; j -= 1; }
            ord[j + 1] = x;
        }
        UnionFind u = UnionFind::make(self.n);
        i64 total = 0;
        for i = 0 < m; i++ {
            i64 e = ord[i];
            if u.union(self.eu[e], self.ev[e]) { total += self.ew[e]; }
        }
        u.free();
        ord.free();
        return total;
    }
}
