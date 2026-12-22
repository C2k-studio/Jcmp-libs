# `<graph>` — nodes and edges: shortest ways, order of tasks, groups, cheapest tree

Version 0.1.0 · source: [`libs/graph.j`](../libs/graph.j) · license MPL-2.0

## Install and use

```
jex install graph        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove graph         # take it away
```

In your program:

```
#import <graph>
```

Build: `jexcmp program.jex -o program`

## What it is

A graph of numbered nodes and weighted edges (directed or not) with the usual questions answered: cheapest way (Dijkstra), fewest edges (BFS), an order for tasks (topological sort), groups (components) and the cheapest tree (Kruskal), plus a `UnionFind` for joining groups one by one.

## The first minute

```
#import <graph>
Graph g = Graph::make(3, false);
g.add_edge(0, 1, 7);  g.add_edge(1, 2, 3);
i64[] d = g.dijkstra(0);      // 0, 7, 10
g.free();
```

## The calls you need

| call | gives |
|---|---|
| `Graph::make(n, directed)` `g.add_edge(u, v, w)` | build |
| `g.dijkstra(src)` | cheapest costs, -1 where no way |
| `g.bfs(src)` | fewest edges |
| `g.path(src, dst)` | the nodes of a cheapest way, or empty |
| `g.toposort()` | an order; shorter than n means a cycle |
| `g.components()` | the smallest node of each node's group |
| `g.kruskal()` | the weight of the cheapest tree or forest |
| `UnionFind::make(n)` `union` `same` `find` `count` | groups |

## Mistakes that people make

* Do not pass a `Graph` by value to a function (it holds arrays and moves): use methods where it lives.
* `dijkstra` gives an empty array when a weight is negative; use `bfs` for steps only.
* `toposort` of an undirected graph is not meaningful.
* Call `free()` on the graph, on each array you got back, and on a `UnionFind`.

## Memory

Arrays of one number for each node and each edge, plus the answers you ask for.

## Cost

Dijkstra and toposort about n * n steps (some thousands of nodes are fine); BFS, components and Kruskal about n + edges.

## See also

`<astar>`, `<heap>`, `<tilemap>`, `<obstacle>`.

## About (the header of the library)

```
graph 0.1.0 -- nodes and edges: shortest ways (BFS, Dijkstra), order of tasks (topological sort), groups (components, union-find), cheapest tree (Kruskal).   #import <graph>   (license: MPL-2.0)
  using Graph;   // the short form: then write the calls without Graph::   (the full form Graph::name(...) always works)
  Graph g = Graph::make(5, false);              // 5 nodes numbered 0 .. 4; false: an edge goes both ways (true: one way, from -> to)
  g.add_edge(0, 1, 7);  g.add_edge(1, 2, 3);    // from, to, a weight (a whole number; 1 when you only count steps); false when a node is out of range
  i64[] dist = g.dijkstra(0);                   // the cheapest cost from node 0 to every node, -1 where there is no way; an empty array for a node out of range or a negative weight
  i64[] hops = g.bfs(0);                        // the fewest edges (weights ignored), -1 where there is no way
  i64[] way = g.path(0, 2);                     // the nodes of a cheapest way, 0 first and 2 last; empty when there is none
  i64[] order = g.toposort();                   // directed graph: every edge goes from an earlier node to a later one in the list; fewer than n nodes in the list means a cycle (the smallest free node first)
  i64[] group = g.components();                 // the group of each node: the smallest node of its group (edges counted both ways)
  i64 cost = g.kruskal();                       // the weight of the cheapest tree (a forest when the graph is in pieces); edges counted both ways
  UnionFind u = UnionFind::make(n);  u.union(a, b);  u.same(a, b);  u.find(a);  u.count();      // groups that you join one by one
Methods only: a Graph holds arrays, so do not pass it by value to a function (it moves): pass it with @g or use it where it lives. Call g.free() when you are done (and u.free()).
Cost: Dijkstra and toposort take about n * n steps (fine up to some thousands of nodes); BFS, components and Kruskal about n + edges (Kruskal sorts the edges first).
```

## Example

File `examples/graph.jex`; build and run it:

```
jexcmp examples/graph.jex -o graph && ./graph
```

```jex
// the cheapest way on a small map, and the order of tasks
#import <stdlib>
#import <graph>

fnv main() {
    Graph g = Graph::make(5, false);
    g.add_edge(0, 1, 7);
    g.add_edge(1, 2, 3);
    g.add_edge(0, 2, 20);
    i64[] d = g.dijkstra(0);
    jout << "cost 0 -> 2: " << d[2] << ", node 3: " << d[3] << " (-1: no way)\n";
    i64[] way = g.path(0, 2);
    jout << "way:";
    for i in 0..way.len { jout << " " << way[i]; }
    jout << "\ncheapest tree: " << g.kruskal() << "\n";
    Graph t = Graph::make(4, true);
    t.add_edge(2, 0, 1);
    t.add_edge(3, 2, 1);
    t.add_edge(1, 0, 1);
    i64[] order = t.toposort();
    jout << "order:";
    for i in 0..order.len { jout << " " << order[i]; }
    jout << "\n";
    d.free();
    way.free();
    order.free();
    g.free();
    t.free();
}
```

Output:

```
cost 0 -> 2: 10, node 3: -1 (-1: no way)
way: 0 1 2
cheapest tree: 10
order: 1 3 2 0
```
