# `<termcanvas>` — a Canvas2d that draws in the terminal with half blocks and 24-bit colour

Version 0.1.0 · source: [`libs/termcanvas.j`](../libs/termcanvas.j) · license MPL-2.0

## Install and use

```
jex install termcanvas        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove termcanvas         # take it away
```

In your program:

```
#import <termcanvas>
```

Build: `jexcmp program.jex -o program`

## What it is

The terminal backend of `Canvas2d` that was missing: every character cell is two dots, so code written for `<canvas2d>` (games, `<ui>`) runs in a terminal. It draws like `SoftCanvas` and copies the dots to the cell picture of `<screen>`; `frame()` gives the text for the terminal.

## The first minute

```
#import <termcanvas>
TermCanvas t;  t.make(80, 24);        // 80 x 48 dots
Golden::draw(@t, 0, 80, 48);           // or your own code that takes a Canvas2d^
jout << t.frame();
t.free();
```

## The calls you need

| call | what it does |
|---|---|
| `t.make(cols, rows)` | `cols` x `rows * 2` dots |
| the calls of `Canvas2d` | `begin` `clear` `rect` `tri` `line` `circle` `image` `end` |
| `t.dots()` | the dots, 0xFFRRGGBB |
| `t.frame()` `t.show()` | the text for the terminal / write it |
| `t.free()` | the memory |

## Mistakes that people make

* The terminal must understand 24-bit colour codes (most do; a plain Linux console does not).
* Write `frame()` from the top left each time; it starts with "cursor to the top left" but does not clear the screen.
* No instancing and no shaders (`has_shaders()` is false).
* A cell is about twice as tall as wide: two dots high make a roughly square pixel.

## Memory

The dots of a `SoftCanvas` and the cells of a `Screen`, both of the size you ask.

## Cost

Drawing costs as in `SoftCanvas`; `end()` copies every dot once; `frame()` writes colour codes only where the colour changes.

## See also

`<golden>`, `<softcanvas>`, `<screen>`, `<canvas2d>`, `<gamelib>`.

## About (the header of the library)

```
termcanvas 0.1.0 -- a Canvas2d that draws in the terminal: every character cell is two dots (the half block with a colour for the top and one for the bottom, 24-bit colour), so game and ui code written for <canvas2d> runs in a terminal.   #import <termcanvas>   (license: MPL-2.0)
  using Termcanvas;   // the short form: then write the calls without Termcanvas::   (the full form Termcanvas::name(...) always works)
  TermCanvas t;  t.make(80, 24);                 // 80 columns and 24 rows of characters = 80 x 48 dots
  Golden::draw(@t, 0, 80, 48);                   // any code that takes a Canvas2d^ (begin, rect, circle, line, tri, image, ... end)
  jout << t.frame();                             // the picture as text with colour codes, starting with "cursor to the top left": write it to the terminal; t.dots() are the dots as 0xFFRRGGBB
The dots are drawn the way SoftCanvas draws them (smooth edges, blending, the 3 x 5 text of canvas_text); end() copies them to the cell picture of <screen>. The terminal shows the colours it is given: the
golden test (tests/termcanvas_test.jex and tests/termcanvas_frame_test.py) checks that the dots are the golden dots and that the text of frame() decodes to those dots.
Not here: input (use Term::raw_on and the keys of <gamelib>), a picture file for image() works as in SoftCanvas.
```

## Example

File `examples/termcanvas.jex`; build and run it:

```
jexcmp examples/termcanvas.jex -o termcanvas && ./termcanvas
```

```jex
// the scenes of <golden> drawn into a terminal canvas (a Canvas2d of half blocks); the text is what the terminal would receive
#import <stdlib>
#import <termcanvas>
#import <golden>

fnv main() {
    TermCanvas t;
    t.make(32, 12);
    Golden::draw(@t, 0, 32, 24);
    String f = t.frame();
    jout << "a canvas of " << t.width() << " x " << t.height() << " dots, a frame of " << (f.len > 1000) << " (more than 1000 bytes of colour codes and half blocks)\n";
    i64[] d = t.dots();
    jout << "dot (8, 6) is the box colour: " << (d[6 * 32 + 8] == 0xFFFFC83C) << "\n";
    t.free();
}
```

Output:

```
a canvas of 32 x 24 dots, a frame of true (more than 1000 bytes of colour codes and half blocks)
dot (8, 6) is the box colour: true
```
