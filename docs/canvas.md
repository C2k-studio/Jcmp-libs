# `<canvas>` — drawing with characters, with a depth buffer

Version 0.9.188 · source: [`libs/canvas.j`](../libs/canvas.j) · license MPL-2.0

## Install and use

```
jex install canvas        # fetch it (once)
jex list            # every library; a * marks the ones installed
jex remove canvas         # take it away
```

In your program:

```
#import <canvas>
```

Build: `jexcmp program.jex -o program`

A grid of characters; the nearest thing drawn in a place wins.

## About (the header of the library)

```
Canvas: a grid of characters to draw on, with a depth buffer (the nearest thing drawn in a place wins).
#import <gfx>   using gfx::canvas;
Canvas c = Canvas::make(100, 37);
c.clear();   c.ball(p, 2.0, ".:-=+*#%@");   c.plot(q, 'E');   c.text(2, 1, "hello");   c.show();
Points are vec3: x to the right, y down, z away from the viewer; plot() looks at them in perspective.
```

## Example

File `examples/canvas.jex`; build and run it:

```
jexcmp examples/canvas.jex -o canvas && ./canvas
```

```jex
#import <stdlib>
#import <gfx>
using gfx::canvas;
void main() {
    Canvas c = Canvas::make(20, 5);
    c.clear();
    c.text(2, 1, "hello");
    c.show();
}
```

What it prints:

```
                    
  hello
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Canvas`

Canvas: a grid of characters to draw on, with a depth buffer (the nearest thing drawn in a place wins). #import <gfx>   using gfx::canvas; Canvas c = Canvas::make(100, 37); c.clear();   c.ball(p, 2.0, ".:-=+*#%@");   c.plot(q, 'E');   c.text(2, 1, "hello");   c.show(); Points are vec3: x to the right, y down, z away from the viewer; plot() looks at them in perspective.

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `h` | `i64` |  |
| `view` | `double` | the distance of the eye: bigger = flatter (default 60) |
| `wide` | `double` | a character is about twice as high as wide: x is scaled by this (default 2) |
| `cells` | `char[]` |  |
| `depth` | `double[]` |  |

| call | gives | what it does |
|---|---|---|
| `Canvas::make(i64 w, i64 h)` | `Canvas` | a canvas of w x h characters (a character is about twice as high as wide) |
| `x.free()` | `void` | give the memory of the canvas back |
| `x.clear()` | `void` | empty the canvas: spaces, and the depth buffer reset |
| `x.put(i64 x, i64 y, char c)` | `void` | put one character at (x, y) |
| `x.get(i64 x, i64 y)` | `char` | the character at (x, y) |
| `x.text(i64 x, i64 y, String s)` | `void` | write a text from (x, y) to the right |
| `x.plot(vec3 p, char c)` | `void` | draw a point p of 3D (vec3) with the character c; a nearer point wins |
| `x.line(vec3 a, vec3 b, char c)` | `void` | a line between two points of 3D |
| `x.ball(vec3 p, double r, String ramp)` | `void` | a ball: the middle p, the radius r, shaded with the characters of `ramp` from dark to light |
| `x.ball_lit(vec3 p, double r, String ramp, vec3 to_light)` | `void` | the same, lit from the direction `to_light` |
| `x.frame()` | `String` | the picture as one String (lines separated by new lines) |
| `x.clear_screen()` | `void` | clear the terminal and move the cursor home |
| `x.show()` | `void` | print the picture on the terminal |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
