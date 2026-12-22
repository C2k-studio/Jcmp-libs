# Lesson: the cheapest way on a map

1. `#import <graph>`; `Graph g = Graph::make(n, false);`.
2. For every road: `g.add_edge(a, b, length);`.
3. `i64[] d = g.dijkstra(start);` then `d[place]` is the cost (-1: no way).
4. The way itself: `i64[] way = g.path(start, place);`.
5. `d.free(); way.free(); g.free();`
