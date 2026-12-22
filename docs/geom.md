# `<geom>` — shapes that touch: boxes, circles, segments, rays and polygons (for games, physics, pickers)

Version 0.1.1 · source: [`libs/geom.j`](../libs/geom.j) · license MPL-2.0

## Install and use

```
jex install geom        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove geom         # take it away
```

In your program:

```
#import <geom>
```

Build: `jexcmp program.jex -o program`

## What it is

Plane geometry for games and tools: distances, areas, intersections of segments, circles and rectangles, a point in a polygon.

## The first minute

```
#import <geom>
double d = Geom::dist(0.0, 0.0, 3.0, 4.0);       // 5
bool in = Geom::point_in_polygon(...);
```
See `docs/geom.md` (the page that is generated from the header) for the calls.

## The calls you need

Every public function of `Geom` has a case in `tests/geom_test.jex` (79 checks): read it as the list of what is promised and how each call answers on its edges.

## Mistakes that people make

* `polygon_area` gives a positive number for points that go clockwise with y up (counter-clockwise on a screen where y points down) and a negative one the other way: take `abs` for an area.
* Intersections of parallel or touching segments follow the rules written in the header; check the edge cases you need in the test.

## Memory

Plain numbers: no allocation in the single calls.

## Cost

Each call is a handful of multiplications; `point_in_polygon` is linear in the number of points.

## About (the header of the library)

```
geom 0.1.1 -- shapes that touch: boxes, circles, segments, rays and polygons (for games, physics, pickers).   #import <geom>   (license: MPL-2.0)
using Geom;   // the short form: then write the calls without Geom::   (the full form Geom::name(...) always works)
bool hit = Geom::rect_hit(ax, ay, aw, ah, bx, by, bw, bh);            // two boxes (x, y = the top left corner; y grows downwards)
Push p = Geom::rect_push(ax, ay, aw, ah, bx, by, bw, bh);             // how far box a must move to leave box b: p.hit, p.x, p.y (the shorter way)
double t = Geom::ray_rect(ox, oy, dx, dy, rx, ry, rw, rh);            // from (ox, oy) in the direction (dx, dy): the distance in lengths of d, or -1
bool in = Geom::point_in_polygon(px, py, xs, ys, n);                  // any polygon: xs and ys are arrays of doubles (a shape that crosses itself too)
Everything is plain numbers (doubles), so it works with any picture or world. Touching edges count as a hit.
```

## Example

File `examples/geom.jex`; build and run it:

```
jexcmp examples/geom.jex -o geom && ./geom
```

```jex
// collisions of a 2D game: do two things touch, and how to push them apart
#import <stdlib>
#import <geom>

fnv main() {
    jout << "distance:        " << Geom::dist(0.0, 0.0, 3.0, 4.0) << "\n";
    jout << "point in box:    " << Geom::point_in_rect(5.0, 5.0, 0.0, 0.0, 10.0, 10.0) << "\n";
    jout << "boxes touch:     " << Geom::rect_hit(0.0, 0.0, 10.0, 10.0, 8.0, 2.0, 10.0, 10.0) << "\n";
    jout << "circles touch:   " << Geom::circle_hit(0.0, 0.0, 2.0, 5.0, 0.0, 2.0) << "\n";
    Push p = Geom::rect_push(0.0, 0.0, 10.0, 10.0, 8.0, 2.0, 10.0, 10.0);
    if p.hit { jout << "push the first box by " << p.x << " , " << p.y << "\n"; }
    jout << "lines cross:     " << Geom::segments_hit(0.0, 0.0, 10.0, 10.0, 0.0, 10.0, 10.0, 0.0) << "\n";
    jout << "ray hits box at: " << Geom::ray_rect(0.0, 5.0, 1.0, 0.0, 20.0, 0.0, 10.0, 10.0) << "\n";
}
```

What it prints:

```
distance:        5.000000
point in box:    true
boxes touch:     true
circles touch:   false
push the first box by -2.000000 , 0.000000
lines cross:     true
ray hits box at: 20.000000
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Push`

| field | type | what it is |
|---|---|---|
| `hit` | `bool` |  |
| `x` | `double` | the move that takes the first shape out of the second (0, 0 when they do not touch) |
| `y` | `double` |  |

### struct `Geom`

| call | gives | what it does |
|---|---|---|
| `Geom::sqr(double v)` | `double` | v * v |
| `Geom::dist(double x0, double y0, double x1, double y1)` | `double` | the distance between two points |
| `Geom::point_in_rect(double px, double py, double rx, double ry, double rw, double rh)` | `bool` | is the point inside the box |
| `Geom::point_in_circle(double px, double py, double cx, double cy, double r)` | `bool` | is the point inside the circle |
| `Geom::rect_hit(double ax, double ay, double aw, double ah, double bx, double by, double bw, double bh)` | `bool` | do two boxes touch |
| `Geom::circle_hit(double ax, double ay, double ar, double bx, double by, double br)` | `bool` | do two circles touch |
| `Geom::circle_rect(double cx, double cy, double r, double rx, double ry, double rw, double rh)` | `bool` | does a circle touch a box |
| `Geom::rect_push(double ax, double ay, double aw, double ah, double bx, double by, double bw, double bh)` | `Push` | do two boxes touch, and the move that takes the first one out |
| `Geom::dist_point_segment(double px, double py, double x0, double y0, double x1, double y1)` | `double` | the distance from a point to a line piece |
| `Geom::segments_hit(double ax, double ay, double bx, double by, double cx, double cy, double dx, double dy)` | `bool` | do two line pieces cross |
| `Geom::cross(double x0, double y0, double x1, double y1, double qx, double qy)` | `double` | which side of a line a point is on (used inside) |
| `Geom::on_segment(double x0, double y0, double x1, double y1, double px, double py)` | `bool` | is a point of the line inside the piece (used inside) |
| `Geom::ray_rect(double ox, double oy, double dx, double dy, double rx, double ry, double rw, double rh)` | `double` | how far along a ray the box is hit (below 0: never) |
| `Geom::ray_circle(double ox, double oy, double dx, double dy, double cx, double cy, double r)` | `double` | how far along a ray the circle is hit (below 0: never) |
| `Geom::point_in_polygon(double px, double py, double^ xs, double^ ys, i64 n)` | `bool` | is the point inside the shape of n corners |
| `Geom::polygon_area(double^ xs, double^ ys, i64 n)` | `double` | the area of the shape |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
