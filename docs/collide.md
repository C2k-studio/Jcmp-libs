# `<collide>` — do two shapes touch: boxes, circles, points, segments and rays

Version 0.1.0 · source: [`libs/collide.j`](../libs/collide.j) · license MPL-2.0

## Install and use

```
jex install collide        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove collide         # take it away
```

In your program:

```
#import <collide>
```

Build: `jexcmp program.jex -o program`

## What it is

The tests that a game asks all the time: boxes, circles, points, segments and a ray against a box. Plain numbers (`double`), no allocation.

## The first minute

```
#import <collide>
bool hit = Collide::rect_rect(ax, ay, aw, ah, bx, by, bw, bh);
double t = Collide::ray_rect(ox, oy, dx, dy, rx, ry, rw, rh);   // -1.0 when it misses
```

## The calls you need

| call | what it answers |
|---|---|
| `rect_rect` `circle_circle` `circle_rect` | do the shapes share an area (touching is not enough) |
| `point_rect` `point_circle` | is the point inside (the left / top edge is in, the right / bottom edge is out) |
| `segment_rect` `segments` | do they touch (the box is closed here; segments that meet at an end count) |
| `ray_rect` | the distance where a ray enters a box |

## Mistakes that people make

* Boxes are `x, y, w, h` (the top left corner and the size), not two corners.
* Touching is **not** overlapping for areas, and **is** touching for `segment_rect` and `segments`: read the header.
* A box with `w` or `h` of 0 or less is empty: it touches nothing.
* The ray gives `t` in lengths of `(dx, dy)`: use a unit vector to get the distance.

## Memory

None: every call is a few numbers.

## Cost

A few multiplications each; `segment_rect` makes up to 4 segment tests.

## See also

`<geom>` (areas and polygons), `<phys2d>` (a body in a world of tiles), `<tilemap>`.

## About (the header of the library)

```
collide 0.1.0 -- do two shapes touch: boxes, circles, points, segments and rays, for games.   #import <collide>   (license: MPL-2.0)
  using Collide;   // the short form: then write the calls without Collide::   (the full form Collide::name(...) always works)
  Collide::rect_rect(ax, ay, aw, ah, bx, by, bw, bh)         // boxes (x, y = the top left corner, w, h > 0): true when they share an area; boxes that only touch do not
  Collide::circle_circle(ax, ay, ar, bx, by, br)             // circles (the middle and the radius): true when they share an area
  Collide::circle_rect(cx, cy, r, rx, ry, rw, rh)            // a circle and a box
  Collide::point_rect(px, py, rx, ry, rw, rh)   Collide::point_circle(px, py, cx, cy, r)         // a point is inside when it is on the left / top edge or inside; not on the right / bottom edge
  Collide::segment_rect(x0, y0, x1, y1, rx, ry, rw, rh)      // a line from (x0, y0) to (x1, y1) touches the box (also when it only crosses a corner, or lies inside)
  Collide::segments(ax0, ay0, ax1, ay1, bx0, by0, bx1, by1)  // two segments cross or touch
  double t = Collide::ray_rect(ox, oy, dx, dy, rx, ry, rw, rh);   // a ray from (ox, oy) in the direction (dx, dy): the distance t (in lengths of (dx, dy)) where it enters the box, or -1.0 when it misses
All numbers are double. The y axis may point up or down: nothing here depends on it. A box with w or h of 0 or less is empty: it touches nothing. Cost: a few multiplications each.
```

## Example

File `examples/collide.jex`; build and run it:

```
jexcmp examples/collide.jex -o collide && ./collide
```

```jex
// do two shapes touch: boxes, circles, a point, a segment, a ray
#import <stdlib>
#import <collide>

fnv main() {
    jout << "boxes that share an area: " << Collide::rect_rect(0.0, 0.0, 2.0, 2.0, 1.0, 1.0, 2.0, 2.0) << "\n";
    jout << "boxes that only touch: " << Collide::rect_rect(0.0, 0.0, 2.0, 2.0, 2.0, 0.0, 2.0, 2.0) << "\n";
    jout << "circle and box: " << Collide::circle_rect(0.0 - 1.0, 1.0, 1.5, 0.0, 0.0, 2.0, 2.0) << "\n";
    jout << "a point in a box: " << Collide::point_rect(1.0, 1.0, 0.0, 0.0, 2.0, 2.0) << "\n";
    jout << "a segment through a box: " << Collide::segment_rect(0.0 - 1.0, 1.0, 3.0, 1.0, 0.0, 0.0, 2.0, 2.0) << "\n";
    jout << "two segments cross: " << Collide::segments(0.0, 0.0, 2.0, 2.0, 0.0, 2.0, 2.0, 0.0) << "\n";
    jout << "a ray from (0, 0.5) along (1, 0) meets the box at t = " << Collide::ray_rect(0.0, 0.5, 1.0, 0.0, 2.0, 0.0, 1.0, 1.0) << "\n";
}
```

Output:

```
boxes that share an area: true
boxes that only touch: false
circle and box: true
a point in a box: true
a segment through a box: true
two segments cross: true
a ray from (0, 0.5) along (1, 0) meets the box at t = 2.000000
```
