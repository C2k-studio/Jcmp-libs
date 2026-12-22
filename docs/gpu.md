# `<gpu>` — the graphics chip through the Jaric app

Version 0.2.7 · source: [`libs/gpu.j`](../libs/gpu.j) · license MPL-2.0

## Install and use

```
jex install gpu canvas2d        # fetch it (once)
jex list                  # every library; a * marks the ones installed
jex remove gpu         # take it away
```

In your program:

```
#import <canvas2d>
#import <gpu>
```

Build: `jexcmp program.jex -o program`

It uses: [`<canvas2d>`](canvas2d.md) (installed with the same command above).

Commands for triangles, rectangles, lines, textures and tints are sent in one batch per picture; the app draws them with OpenGL ES.

## About (the header of the library)

```
gpu 0.2.7 -- the graphics chip for Jex programs.   #import <gpu>   (needs jexcmp 1.1.0.0; license: MPL-2.0)
using Gpu;   // the short form: then write the calls without Gpu::   (the full form Gpu::name(...) always works)
Gpu g = Gpu::open(320, 180);                  // a picture of 320 x 180 logical pixels, scaled to the screen (in the Jaric app)
if !g.ok() { jout << "no graphics chip here\n"; return; }
g.load(1, "ship.png");                        // a picture file becomes the texture 1
while g.running() {
g.begin();                                // touches and keys, g.dt
g.clear(Gpu::rgb(10, 20, 40));
g.rect(10, 10, 50, 30, Gpu::rgb(255, 200, 60));
g.tri(100, 100, 140, 100, 120, 60, Gpu::rgb(255, 0, 0));
g.tri_colors(200, 100, Gpu::rgb(255, 0, 0), 240, 100, Gpu::rgb(0, 255, 0), 220, 60, Gpu::rgb(0, 0, 255));
g.image(1, 150, 90, 32, 32, Gpu::rgb(255, 255, 255));      // the last number tints the picture (white = as it is)
g.end();                                  // sends the picture to the chip and waits for the next one
}
g.close();
The commands are written into a file and the Jaric app draws them with OpenGL ES (the chip does the work, not the processor).
Colours are 0xAARRGGBB (Gpu::rgb is opaque, Gpu::rgba(r,g,b,a) has an alpha). Touch: g.touching() g.tapped() g.touch_x g.touch_y.
Elsewhere (a terminal) Gpu::open gives a Gpu that is not ok(): use the library gamej there. Esc and the back key end the game.
g.renderer is the name of the chip when the app told it (for example "Mali-G76").
```

## Example

File `examples/gpu.jex`; build and run it:

```
jexcmp examples/gpu.jex -o gpu && ./gpu
```

```jex
#import <stdlib>
#import <gpu>
void main() {
    Gpu g = Gpu::open(320, 180);                    // in the Jaric app; elsewhere g.ok() is false
    if !g.ok() { cout << "no graphics chip through the app here\n"; return; }
    while g.running() {
        g.begin();
        g.clear(Gpu::rgb(10, 20, 40));
        g.rect(10, 10, 50, 30, Gpu::rgb(255, 200, 60));
        g.tri(100, 100, 140, 100, 120, 60, Gpu::rgb(255, 0, 0));
        g.circle(200, 90, 20, Gpu::rgba(255, 255, 255, 128));
        g.end();
    }
    g.close();
}
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Gpu`

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `h` | `i64` |  |
| `fd` | `i64` |  |
| `path` | `String` |  |
| `renderer` | `String` |  |
| `cmd` | `i64[]` |  |
| `buf` | `char^` |  |
| `buf_cap` | `i64` |  |
| `good` | `bool` |  |
| `alive` | `bool` |  |
| `frame` | `i64` |  |
| `last_ms` | `i64` |  |
| `target_ms` | `i64` |  |
| `dt` | `double` |  |
| `touch_x` | `i64` |  |
| `touch_y` | `i64` |  |
| `touch_down` | `bool` |  |
| `touch_hit` | `bool` |  |
| `key_at` | `i64[]` |  |
| `key_hit` | `i64[]` |  |

| call | gives | what it does |
|---|---|---|
| `Gpu::rgb(i64 r, i64 g, i64 b)` | `i64` | an opaque colour 0xFFRRGGBB |
| `Gpu::rgba(i64 r, i64 g, i64 b, i64 a)` | `i64` | a colour with an alpha (0 clear, 255 solid) |
| `Gpu::open(i64 w, i64 h)` | `Gpu` | open a picture of w x h logical pixels (scaled to the screen); `ok()` is false when there is no app |
| `x.ok()` | `bool` | true when the graphics chip can be used |
| `x.running()` | `bool` | true until the game is ended |
| `x.quit()` | `void` | end after this turn |
| `x.set_fps(i64 fps)` | `void` | turns per second |
| `x.load(i64 id, String file)` | `void` | a png / jpeg file becomes the texture `id` (files of the game are found through JC_ASSETS) |
| `x.clear(i64 argb)` | `void` | clear the picture |
| `x.tri(i64 x0, i64 y0, i64 x1, i64 y1, i64 x2, i64 y2, i64 argb)` | `void` | a triangle with one colour |
| `x.rect(i64 x, i64 y, i64 rw, i64 rh, i64 argb)` | `void` | a rectangle |
| `x.tri_colors(i64 x0, i64 y0, i64 c0, i64 x1, i64 y1, i64 c1, i64 x2, i64 y2, i64 c2)` | `void` | a triangle with a colour at each corner (blended) |
| `x.image(i64 tex, i64 x, i64 y, i64 iw, i64 ih, i64 tint)` | `void` | draw a texture in a rectangle; `tint` multiplies the colours (white = as it is) |
| `x.image_part(i64 tex, i64 x, i64 y, i64 iw, i64 ih, i64 u0, i64 v0, i64 u1, i64 v1, i64 tint)` | `void` | draw a part of a texture (u0 v0 u1 v1 in millionths) |
| `x.line(i64 x0, i64 y0, i64 x1, i64 y1, i64 width, i64 argb)` | `void` | a line of a width |
| `x.circle(i64 cx, i64 cy, i64 r, i64 argb)` | `void` | a circle (made of triangles) |
| `x.note_key(i64 k, i64 now)` | `void` | (internal) |
| `x.hit(i64 k)` | `bool` | a key pressed since the last turn |
| `x.held(i64 k)` | `bool` | a key pressed lately |
| `x.touching()` | `bool` | a finger is on the screen |
| `x.tapped()` | `bool` | a finger touched the screen in this turn |
| `x.begin()` | `void` | start a turn: touches, keys, `dt` |
| `x.end()` | `void` | send the commands of the turn to the chip and wait for the next turn |
| `x.close()` | `void` | close the picture |

### struct `AppCanvas`

The Canvas2d interface (<canvas2d>) on the commands of the Jaric app: a game written for Canvas2d draws through this one in the app. Gpu g = Gpu::open(320, 180);   AppCanvas c; c.init(); c.g = @g;      Canvas2d^ cv = @c;     (begin / end are the loop of the Gpu: g.begin(), g.end())

| field | type | what it is |
|---|---|---|
| `g` | `Gpu^` |  |
| `next_pic` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `x.init()` | `void` |  |
| `x.begin()` | `void` |  |
| `x.clear(i64 argb)` | `void` |  |
| `x.rect(double x, double y, double w, double h, i64 argb)` | `void` |  |
| `x.tri(double x0, double y0, double x1, double y1, double x2, double y2, i64 argb)` | `void` |  |
| `x.line(double x0, double y0, double x1, double y1, double width, i64 argb)` | `void` |  |
| `x.circle(double cx, double cy, double r, i64 argb)` | `void` |  |
| `x.end()` | `void` |  |
| `x.has_instancing()` | `bool` |  |
| `x.has_shaders()` | `bool` |  |
| `x.load(String path)` | `i64` | the pictures are loaded by the app: the picture number is the one of g.load(id, file) |
| `x.image(i64 pic, double x, double y, double w, double h, i64 tint)` | `void` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `gpu_byte(i64 ms)` | `i64` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

The graphics chip for Jex programs: a picture of logical pixels that the app scales to the screen, with textures, rectangles, triangles, lines, circles, touch and keys.

## The first minute

```
#import <gpu>
Gpu g = Gpu::open(320, 180);
if !g.ok() { jout << "no graphics chip here\n"; return; }
while g.running() { g.begin(); g.clear(Gpu::rgb(10, 20, 40)); g.rect(10, 10, 50, 30, Gpu::rgb(255, 200, 0)); }
```

## The calls you need

| call | what it does |
|---|---|
| `Gpu::open(w, h)` `g.ok()` `g.running()` `g.quit()` | the window |
| `g.begin()` | one frame: reads touches and keys, sets `g.dt` |
| `g.clear(argb)` `rect` `tri` `line` `circle` | shapes |
| `g.load(id, file)` `image` `image_part` | textures |
| `g.hit(k)` `held(k)` `tapped()` `touching()` | input |
| `Gpu::rgb(r, g, b)` `Gpu::rgba(...)` | colours |

## Mistakes that people make

* Outside the Jaric app `ok()` is false: always test it.
* Colours are `0xAARRGGBB`.
* Draw after `begin()` in every loop; one `begin()` for each frame.

## Memory

Textures live in the app; the program holds only the numbers.

## Cost

One call to the app for each shape; batch many sprites with `<spritebatch>`.
