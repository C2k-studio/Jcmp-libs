# `<draw2d>` — more shapes over any Canvas2d (OpenGL, memory, terminal ...): ellipses, rounded boxes, rings, arcs, curves, polygons, gradients, outlines

Version 0.1.1 · source: [`libs/draw2d.j`](../libs/draw2d.j) · license MPL-2.0

## Install and use

```
jex install draw2d canvas2d        # fetch it (once)
jex list                     # every library; a * marks the ones installed
jex remove draw2d         # take it away
```

In your program:

```
#import <canvas2d>
#import <draw2d>
```

Build: `jexcmp program.jex -o program`

It uses: [`<canvas2d>`](canvas2d.md) (installed with the same command above).

## About (the header of the library)

```
draw2d 0.1.1 -- more shapes over any Canvas2d (OpenGL, memory, terminal ...): ellipses, rounded boxes, rings, arcs, curves, polygons, gradients, outlines.
#import <canvas2d>  #import <draw2d>        (license: MPL-2.0)
draw_ellipse(c, cx, cy, rx, ry, colour);            draw_rrect(c, x, y, w, h, radius, colour);        draw_ring(c, cx, cy, r_in, r_out, colour);
draw_arc(c, cx, cy, r, from_rad, to_rad, width, colour);   draw_bezier(c, x0, y0, x1, y1, x2, y2, x3, y3, width, colour);
draw_polygon(c, xs, ys, n, colour)   (convex: the points go round the shape);   draw_gradient_h / draw_gradient_v(c, x, y, w, h, from, to);
draw_gradient_radial(c, cx, cy, r, centre_colour, edge_colour);   draw_rect_stroke(c, x, y, w, h, line_width, colour);   draw_mix(from, to, t)
Everything is made of the triangles, lines and boxes of Canvas2d, so it works on every backend. Colours are 0xAARRGGBB. An opaque colour has no seams;
a see-through colour may show faint lines where two triangles meet (the gradients are made for opaque colours).
```

## Example

File `examples/draw2d.jex`; build and run it:

```
jexcmp examples/draw2d.jex -o draw2d && ./draw2d
```

```jex
// more shapes over any canvas: here into memory
#import <stdlib>
#import <canvas2d>
#import <softcanvas>
#import <draw2d>

fnv main() {
    SoftCanvas c;
    c.make(40, 16);
    c.begin();
    c.clear(Color::rgb(0, 0, 0));
    draw_ellipse(@c, 10.0, 8.0, 8.0, 6.0, Color::rgb(255, 255, 255));
    draw_rrect(@c, 22.0, 2.0, 16.0, 12.0, 4.0, Color::rgb(255, 255, 255));
    c.end();
    for y in 0..16 {
        for x in 0..40 { if c.get(x, y) == Color::rgb(0, 0, 0) { jout << "."; } else { jout << "#"; } }
        jout << "\n";
    }
}
```

What it prints:

```
........................................
........................................
......########.........##############...
....############......################..
...##############.....################..
..################....################..
..################....################..
..################....################..
..################....################..
..################....################..
..################....################..
...##############.....################..
....############......################..
......########.........##############...
........................................
........................................
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `draw_pi()` | `double` |  |
| `draw_mix(i64 a, i64 b, double t)` | `i64` | the colour between two colours: t = 0 gives a, t = 1 gives b (every channel, alpha too) |
| `draw_sides(double r)` | `i64` | how many sides make a round shape of this radius look round |
| `draw_fan(Canvas2d^ c, double cx, double cy, double rx, double ry, double a0, double a1, i64 argb)` | `void` | a piece of a filled ellipse (a fan of triangles from the centre) from angle a0 to a1; an opaque colour overlaps a little so that no seam shows |
| `draw_ellipse(Canvas2d^ c, double cx, double cy, double rx, double ry, i64 argb)` | `void` |  |
| `draw_rrect(Canvas2d^ c, double x, double y, double w, double h, double radius, i64 argb)` | `void` | a box with round corners (radius is cut to half of the shorter side) |
| `draw_ring(Canvas2d^ c, double cx, double cy, double r_in, double r_out, i64 argb)` | `void` | a ring: the part between two circles |
| `draw_joint(Canvas2d^ c, double x, double y, double width, i64 argb)` | `void` | a line made of pieces with round joints (a thick curve has no gaps) |
| `draw_arc(Canvas2d^ c, double cx, double cy, double r, double a0, double a1, double width, i64 argb)` | `void` | a piece of a circle line: from angle a0 to a1 (radians, 0 = right, growing downwards on the screen) |
| `draw_bezier(Canvas2d^ c, double x0, double y0, double x1, double y1, double x2, double y2, double x3, double y3, double width, i64 argb)` | `void` | a cubic Bezier curve: from (x0, y0) to (x3, y3) pulled towards the two control points |
| `draw_polygon(Canvas2d^ c, double^ xs, double^ ys, i64 n, i64 argb)` | `void` | a filled convex polygon: the points (xs[i], ys[i]) go round the shape. An opaque colour: each triangle is turned a little over the next one (no seam) |
| `draw_gradient_h(Canvas2d^ c, double x, double y, double w, double h, i64 from, i64 to)` | `void` | the colours go from `from` on the left to `to` on the right (strips of one dot, at most 256) |
| `draw_gradient_v(Canvas2d^ c, double x, double y, double w, double h, i64 from, i64 to)` | `void` | the colours go from `from` at the top to `to` at the bottom |
| `draw_gradient_radial(Canvas2d^ c, double cx, double cy, double r, i64 centre, i64 edge)` | `void` | a circle that is `centre` in the middle and `edge` at the border (opaque colours) |
| `draw_rect_stroke(Canvas2d^ c, double x, double y, double w, double h, double lw, i64 argb)` | `void` | the outline of a box, drawn inside it |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
