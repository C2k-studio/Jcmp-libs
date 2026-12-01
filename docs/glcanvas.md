# `<glcanvas>` — the Canvas2d interface on OpenGL ES 3 (and on ES 2): every shape of a frame goes into one buffer and is drawn with ONE call

Version 0.2.2 · source: [`libs/glcanvas.j`](../libs/glcanvas.j) · license MPL-2.0

## Install and use

```
jex install glcanvas opengl3 canvas2d deflate png        # fetch it (once)
jex list                                           # every library; a * marks the ones installed
jex remove glcanvas         # take it away
```

In your program:

```
#import <opengl3>
#import <canvas2d>
#import <deflate>
#import <png>
#import <glcanvas>
```

Build: `jexcmp program.jex -o program`

It uses: [`<opengl3>`](opengl3.md), [`<canvas2d>`](canvas2d.md), [`<deflate>`](deflate.md), [`<png>`](png.md) (installed with the same command above).

## About (the header of the library)

```
glcanvas 0.2.2 -- the Canvas2d interface on OpenGL ES 3 (and on ES 2): every shape of a frame goes into one buffer and is drawn with ONE call.   #import <opengl3> <canvas2d> <glcanvas>   (license: MPL-2.0)
0.2.1: image_rot (a picture turned about its middle; a method of GlCanvas, not of the interface).
0.2.0: pictures (load a PNG, image()), the same code on an OpenGL ES 2 context (Gl::open(w, h, 2, 0)): no vertex arrays, shaders of GLSL 100.
Gl gl = Gl::open(320, 180, 3, 1);                      // off-screen; in an app: Gl::attach(w, h)
GlCanvas c; c.init(); c.setup(gl, 320.0, 180.0);       // sets the shader, the buffer and the size of the surface in dots
Canvas2d^ cv = @c;   cv^.begin(); cv^.rect(...); cv^.end();       // c.draws counts the draw calls of the last frame (1 for a whole frame)
The batch holds 8192 triangles; when it is full it is drawn and started again (one more call).
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `GlCanvas`

| field | type | what it is |
|---|---|---|
| `gl` | `Gl` |  |
| `prog` | `i64` |  |
| `vao` | `i64` |  |
| `vbo` | `i64` |  |
| `loc_size` | `i64` |  |
| `buf` | `Floats` |  |
| `n` | `i64` | floats in the batch |
| `draws` | `i64` | draw calls made by the last end() |
| `w` | `double` |  |
| `h` | `double` |  |
| `ready` | `bool` |  |
| `clear_color` | `i64` |  |
| `wants_clear` | `bool` |  |
| `es3` | `bool` | false: OpenGL ES 2 (no vertex arrays, GLSL 100) |
| `prog_tex` | `i64` | the shader of the pictures |
| `vbo_tex` | `i64` |  |
| `loc_tex_size` | `i64` |  |
| `loc_tex_tint` | `i64` |  |
| `loc_tex_sampler` | `i64` |  |
| `pics` | `i64[]` | picture number -> GL texture |
| `a_pos` | `i64` | the places of the attributes (ES 2 gives them out itself) |
| `a_col` | `i64` |  |
| `t_pos` | `i64` |  |
| `t_uv` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `x.init()` | `void` |  |
| `x.setup(Gl gl, double w, double h)` | `void` |  |
| `x.attribs()` | `void` | the two attributes of the shape shader: pos (2 floats) and col (4 floats) in the bound buffer |
| `x.vertex(double x, double y, i64 argb)` | `void` | one vertex: x, y, r, g, b, a (the colour as numbers from 0 to 1) |
| `x.flush()` | `void` | send the batch to the chip and draw it |
| `x.begin()` | `void` |  |
| `x.clear(i64 argb)` | `void` |  |
| `x.rect(double x, double y, double w, double h, i64 argb)` | `void` |  |
| `x.tri(double x0, double y0, double x1, double y1, double x2, double y2, i64 argb)` | `void` |  |
| `x.line(double x0, double y0, double x1, double y1, double width, i64 argb)` | `void` | a line of the given width: a thin rectangle along the line |
| `x.circle(double cx, double cy, double r, i64 argb)` | `void` | a fan of 32 triangles |
| `x.end()` | `void` |  |
| `x.has_instancing()` | `bool` |  |
| `x.has_shaders()` | `bool` |  |
| `x.load(String path)` | `i64` | a PNG file becomes a picture number (-1 when the file cannot be read) |
| `x.image(i64 pic, double x, double y, double w, double h, i64 tint)` | `void` | the picture in the box (x, y, w, h); drawn at once (the shapes before it are drawn first, so the order is kept) |
| `x.image_rot(i64 pic, double cx, double cy, double w, double h, double angle, i64 tint)` | `void` | the picture in a box of w x h dots whose middle is (cx, cy), turned by `angle` radians (clockwise on the screen, about the middle) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
