# `<softcanvas>` — a Canvas2d that draws into memory (no screen, no GPU): for tests of screens, for pictures of an interface

Version 0.2.2 · source: [`libs/softcanvas.j`](../libs/softcanvas.j) · license MPL-2.0

## Install and use

```
jex install softcanvas canvas2d deflate png        # fetch it (once)
jex list                                     # every library; a * marks the ones installed
jex remove softcanvas         # take it away
```

In your program:

```
#import <canvas2d>
#import <deflate>
#import <png>
#import <softcanvas>
```

Build: `jexcmp program.jex -o program`

It uses: [`<canvas2d>`](canvas2d.md), [`<deflate>`](deflate.md), [`<png>`](png.md) (installed with the same command above).

## About (the header of the library)

```
softcanvas 0.2.1 -- a Canvas2d that draws into memory (no screen, no GPU): for tests of screens, for pictures of an interface
(save_ppm) and for apps that need a bitmap. Edges are smooth (coverage of a pixel), colours are 0xAARRGGBB and are blended over what is there.
load() and image() work too (a PNG file; for the pictures of <font>).
SoftCanvas sc;  sc.make(400, 800);  Ui u;  u.start();  ...  u.begin(@sc, 400.0, 800.0); ... u.end();   sc.save_ppm("shot.ppm");
It implements the same interface as GlCanvas, so any code written for <canvas2d> draws here. License: MPL-2.0.
```

## Example

File `examples/softcanvas.jex`; build and run it:

```
jexcmp examples/softcanvas.jex -o softcanvas && ./softcanvas
```

```jex
// draw into memory (no screen needed), then save the picture as a .ppm file
#import <stdlib>
#import <canvas2d>
#import <softcanvas>

fnv main() {
    SoftCanvas c;
    c.make(64, 48);
    c.begin();
    c.clear(Color::rgb(10, 20, 40));
    c.rect(8.0, 8.0, 20.0, 12.0, Color::rgb(255, 200, 60));
    c.circle(44.0, 24.0, 10.0, Color::rgb(220, 60, 60));
    c.line(0.0, 47.0, 63.0, 30.0, 2.0, Color::rgb(80, 220, 120));
    c.end();
    jout << "pixel in the box:  " << c.get(10, 10) << "\n";
    jout << "pixel outside:     " << c.get(0, 0) << "\n";
    jout << "saved: " << c.save_ppm("picture.ppm") << "\n";
    Fs::remove("picture.ppm");
}
```

What it prints:

```
pixel in the box:  4294953020
pixel outside:     4278850600
saved: true
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `SoftCanvas`

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `h` | `i64` |  |
| `px` | `i64[]` | w * h pixels, 0xFFRRGGBB |
| `iw` | `i64[]` | the pictures that load() made: width, height and the bytes (red, green, blue, alpha) |
| `ih` | `i64[]` |  |
| `ipx` | `String[]` |  |

| call | gives | what it does |
|---|---|---|
| `x.init()` | `void` | an empty canvas |
| `x.make(i64 width, i64 height)` | `void` | a picture of width x height pixels in memory |
| `x.put(i64 x, i64 y, i64 argb, double cov)` | `void` | mix a colour into one pixel with a coverage 0 .. 1 |
| `x.begin()` | `void` | start a frame |
| `x.end()` | `void` | finish a frame |
| `x.clear(i64 argb)` | `void` | fill with one colour |
| `x.rect(double x, double y, double rw, double rh, i64 argb)` | `void` | a filled box |
| `x.tri_cov(i64 px0, i64 py0, double ax, double ay, double bx, double by, double cx, double cy)` | `double` | how much of a pixel a triangle covers (used inside) |
| `x.tri(double x0, double y0, double x1, double y1, double x2, double y2, i64 argb)` | `void` | a filled triangle |
| `x.line(double x0, double y0, double x1, double y1, double width, i64 argb)` | `void` | a line of a width |
| `x.circle(double cx, double cy, double r, i64 argb)` | `void` | a filled circle |
| `x.has_instancing()` | `bool` | false: not done by this canvas |
| `x.has_shaders()` | `bool` | false: not done by this canvas |
| `x.load(String path)` | `i64` | load a picture file; gives its number |
| `x.sample(i64 pic, double u, double v, i64 ch)` | `double` | one channel of a loaded picture at u, v (used inside) |
| `x.image(i64 pic, double x, double y, double bw, double bh, i64 tint)` | `void` | draw a loaded picture in a box with a tint |
| `x.get(i64 x, i64 y)` | `i64` | the colour of a pixel |
| `x.save_ppm(String path)` | `bool` | save the picture as a .ppm file |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## Memory

`SoftCanvas` frees itself; it is moved, not copied (pass a pointer).

## What it is

A `Canvas2d` that draws into memory: no screen and no GPU. Used for tests of an interface, for pictures of it (`save_ppm`), and by apps that need a bitmap. Edges are smooth and colours are blended over what is there.

## The first minute

```
#import <softcanvas>
SoftCanvas sc;  sc.make(400, 300);
sc.begin();  sc.clear(0xFF202020);  sc.rect(10.0, 10.0, 100.0, 50.0, 0xFFFF8800);  sc.end();
sc.save_ppm("shot.ppm");   sc.free();
```

## The calls you need

| call | what it does |
|---|---|
| `make(w, h)` | the bitmap |
| `begin()` `end()` | one frame |
| `clear(argb)` `rect` `line` `circle` `tri` | drawing, colours `0xAARRGGBB` |
| `load(path)` `image(pic, x, y, w, h, tint)` | a PNG picture |
| `get(x, y)` `save_ppm(path)` | read a pixel / write the picture |
| `free()` | gives the memory back |

## Mistakes that people make

* Colours are `0xAARRGGBB`; an alpha of 0 draws nothing.
* Draw between `begin()` and `end()`.
* `free()` when you are done (the struct holds an array).
* No shaders and no instancing (`has_shaders()` is false): code that needs them must test it.

## Cost

Software drawing: a rectangle costs its area; fine for tests, slow for full-screen animation.
