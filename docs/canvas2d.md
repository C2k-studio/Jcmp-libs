# `<canvas2d>` — one interface for drawing 2D, so that a game is written once and runs on every graphics backend

Version 0.2.0 · source: [`libs/canvas2d.j`](../libs/canvas2d.j) · license MPL-2.0

## Install and use

```
jex install canvas2d        # fetch it (once)
jex list              # every library; a * marks the ones installed
jex remove canvas2d         # take it away
```

In your program:

```
#import <canvas2d>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
canvas2d 0.2.0 -- one interface for drawing 2D, so that a game is written once and runs on every graphics backend.   #import <canvas2d>   (license: MPL-2.0)
void draw_scene(Canvas2d^ c) {
c^.begin();  c^.clear(Color::rgb(10, 20, 40));
c^.rect(10.0, 10.0, 50.0, 30.0, Color::rgb(255, 200, 60));
c^.circle(100.0, 60.0, 20.0, Color::rgba(255, 255, 255, 128));
c^.line(0.0, 0.0, 100.0, 100.0, 2.0, Color::rgb(255, 0, 0));
c^.end();                                           // the frame is drawn here
}
The backends (each one is a struct that says  impl Canvas2d ):  GlCanvas (OpenGL ES 3, <glcanvas>), AppCanvas (the commands of the Jaric app, <gpu>).
Text: canvas_text(c, x, y, "SCORE 10", 2.0, colour) draws with a 3 x 5 font (capitals, digits, signs) in squares of `scale` dots, on any backend.
Coordinates are dots of the surface: (0, 0) is the top left, y grows downwards. Colours are 0xAARRGGBB (Color::rgb is opaque).
has_instancing() / has_shaders() tell what the backend can do, so that a game can choose a cheaper way where it cannot.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### itf `Canvas2d`

| call | gives | what it does |
|---|---|---|
| `x.begin()` | `void` |  |
| `x.clear(i64 argb)` | `void` |  |
| `x.rect(double x, double y, double w, double h, i64 argb)` | `void` |  |
| `x.tri(double x0, double y0, double x1, double y1, double x2, double y2, i64 argb)` | `void` |  |
| `x.line(double x0, double y0, double x1, double y1, double width, i64 argb)` | `void` |  |
| `x.circle(double cx, double cy, double r, i64 argb)` | `void` |  |
| `x.end()` | `void` |  |
| `x.has_instancing()` | `bool` |  |
| `x.has_shaders()` | `bool` |  |
| `x.load(String path)` | `i64` | a PNG file becomes a picture number (-1: not loaded) |
| `x.image(i64 pic, double x, double y, double w, double h, i64 tint)` | `void` | the picture in a box; tint 0xFFFFFFFF = as it is |

### itf `Text2d`

text drawn by a font (the library <font> has one): <ui> draws its words through it when you give it one (u.font(...)); y is the top of the line, px the size

| call | gives | what it does |
|---|---|---|
| `x.text_width(String s, double px)` | `double` |  |
| `x.text_height(double px)` | `double` |  |
| `x.text_draw(Canvas2d^ c, double x, double y, String s, double px, i64 color)` | `double` |  |

### struct `Color`

| call | gives | what it does |
|---|---|---|
| `Color::rgb(i64 r, i64 g, i64 b)` | `i64` |  |
| `Color::rgba(i64 r, i64 g, i64 b, i64 a)` | `i64` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `canvas_font()` | `String` | the 3 x 5 font of the letters from ASCII 32 to 95: five digits (one for each row of three dots) for each letter |
| `canvas_text(Canvas2d^ c, double x, double y, String s, double scale, i64 argb)` | `double` | text in squares of `scale` dots; returns the x after the last letter |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
