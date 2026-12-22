# `<ui>` — the screens of an app: buttons, switches, sliders, progress bars, tabs and lists, with a modern look: rounded corners, soft shadows,

Version 0.2.2 · source: [`libs/ui.j`](../libs/ui.j) · license MPL-2.0

## Install and use

```
jex install ui canvas2d        # fetch it (once)
jex list                 # every library; a * marks the ones installed
jex remove ui         # take it away
```

In your program:

```
#import <canvas2d>
#import <ui>
```

Build: `jexcmp program.jex -o program`

It uses: [`<canvas2d>`](canvas2d.md) (installed with the same command above).

## About (the header of the library)

```
ui 0.2.1 -- the screens of an app: buttons, switches, sliders, progress bars, tabs and lists, with a modern look: rounded corners, soft shadows,
using Ui;   // the short form: then write the calls without Ui::   (the full form Ui::name(...) always works)
gradients, glow, a background of slow moving light, a light under the finger and small animations. Immediate mode: you call the widgets every
frame, in the order you want them from the top down; a widget draws itself and says what happened.   #import <ui>   (license: MPL-2.0)
Ui u;                                                        // one for the app
game_init:   u.start();                                      game_touch(a, x, y, id):  u.touch(a, x, y);
game_frame:  Canvas2d^ c = glapp_canvas();  c^.begin();
u.begin(c, (double)glapp_w(), (double)glapp_h());      // paints the background too
u.title("MY APP");
if u.button("START") { play = true; }
u.toggle("SOUND", @sound);  u.slider("SPEED", @speed, 0.0, 10.0);  u.progress("LOADING", 0.4);
u.cols(2);  u.button("A");  u.button("B");  u.end_cols();
u.end();  c^.end();
u.fit(400.0) makes the sizes of the UI for a surface 400 dots wide and scales them to the real surface (the touch too).
Looks: u.theme(0) midnight (default), 1 aurora, 2 sunset, 3 light, 4 neon;  u.th.quality 2 (all effects), 1 (fewer), 0 (flat and fast);
u.th.bgstyle 0 flat, 1 gradient, 2 gradient with moving light. Words: u.font(@font, 28.0) gives a <font> (any size, lower case, Thai); without
it the small letters of <canvas2d> are drawn (capitals only).
Sizes are dots of the surface; u.th holds the colours and sizes. Needs the compiler 1.2.12 or newer.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `UiFx`

colour and shape helpers (colours are 0xAARRGGBB)

| call | gives | what it does |
|---|---|---|
| `UiFx::clamp01(double v)` | `double` |  |
| `UiFx::mix(i64 a, i64 b, double t)` | `i64` | the colour between a and b (t = 0 is a, 1 is b), every channel including the alpha |
| `UiFx::alpha(i64 col, double a)` | `i64` | the same colour with the alpha a (0..1) |
| `UiFx::round_rect(Canvas2d^ c, double x, double y, double w, double h, double r, i64 top, i64 bot, double hfrac, double step)` | `void` | a rounded rectangle from the top colour to the bottom colour, drawn as rows (a row of the corner is 1 dot high, a flat part `step` dots); hfrac < 1 draws only the upper part of it (for a gloss) |
| `UiFx::fill(Canvas2d^ c, double x, double y, double w, double h, double r, i64 col)` | `void` |  |
| `UiFx::glow(Canvas2d^ c, double cx, double cy, double r, i64 col, double strength, i64 layers)` | `void` | a soft round light: many circles on top of each other, each with a little alpha; the centre gets `strength` (0..1) |
| `UiFx::shadow(Canvas2d^ c, double x, double y, double w, double h, double r, i64 col, double spread, double dy, i64 layers)` | `void` | a soft shadow under a rounded box: bigger and bigger boxes with a little alpha |

### struct `UiScale`

draws in the units of a design width (400 dots wide, say) on a surface of any size: everything is multiplied by k on its way to the real canvas

| field | type | what it is |
|---|---|---|
| `c` | `Canvas2d^` |  |
| `k` | `double` |  |

| call | gives | what it does |
|---|---|---|
| `x.init()` | `void` |  |
| `x.begin()` | `void` |  |
| `x.end()` | `void` |  |
| `x.clear(i64 argb)` | `void` |  |
| `x.rect(double x, double y, double w, double h, i64 argb)` | `void` |  |
| `x.tri(double x0, double y0, double x1, double y1, double x2, double y2, i64 argb)` | `void` |  |
| `x.line(double x0, double y0, double x1, double y1, double width, i64 argb)` | `void` |  |
| `x.circle(double cx, double cy, double r, i64 argb)` | `void` |  |
| `x.has_instancing()` | `bool` |  |
| `x.has_shaders()` | `bool` |  |
| `x.load(String path)` | `i64` |  |
| `x.image(i64 pic, double x, double y, double w, double h, i64 tint)` | `void` |  |

### struct `UiTheme`

| field | type | what it is |
|---|---|---|
| `bg` | `i64` | the top of the background |
| `bg2` | `i64` | the bottom of the background |
| `panel` | `i64` | the top of a box (a switch, a slider, a list row) |
| `panel2` | `i64` | the bottom of a box |
| `border` | `i64` | the thin line round a box |
| `accent` | `i64` | the main colour (buttons, a switch that is on, a filled bar) |
| `hot` | `i64` | the lighter colour of the same family (a pressed button, the end of a bar) |
| `text` | `i64` |  |
| `dim` | `i64` | quiet text and the track of a bar |
| `glow` | `i64` | the colour of the lights |
| `shadow` | `i64` | the colour of the shadows |
| `blob1` | `i64` | the three lights of the background |
| `blob2` | `i64` |  |
| `blob3` | `i64` |  |
| `pad` | `double` | the space at the edges |
| `gap` | `double` | the space between widgets |
| `row_h` | `double` | the height of a button or a switch |
| `scale` | `double` | the size of a dot of the letters |
| `radius` | `double` | the roundness of the corners |
| `quality` | `i64` | 2: all effects, 1: fewer layers, 0: flat |
| `bgstyle` | `i64` | 0 flat, 1 gradient, 2 gradient with moving light |

### struct `Ui`

| field | type | what it is |
|---|---|---|
| `th` | `UiTheme` |  |
| `c` | `Canvas2d^` |  |
| `w` | `double` |  |
| `h` | `double` |  |
| `x` | `double` | the layout cursor: left edge of the cell, top, width of the cell |
| `y` | `double` |  |
| `cw` | `double` |  |
| `left` | `double` | the left edge and the width of the whole column |
| `full` | `double` |  |
| `ncols` | `i64` | 0: not in a row of columns |
| `col` | `i64` |  |
| `row_top` | `double` |  |
| `row_max` | `double` |  |
| `id` | `i64` | the number of the widget being made in this frame |
| `held` | `i64` | the widget that the finger went down on (0: none) |
| `down` | `bool` | events since the last frame |
| `up` | `bool` |  |
| `moving` | `bool` |  |
| `tx` | `i64` |  |
| `ty` | `i64` |  |
| `state` | `i64` | 1: the finger is down now |
| `t` | `double` | seconds since start (the animations) |
| `dt` | `double` | seconds since the last frame |
| `last_ms` | `i64` |  |
| `auto_time` | `bool` | true: the clock is the real clock; set_time() makes it manual (tests, pictures) |
| `hov[64]` | `double` | 0..1 per widget: how much it is lit (a finger on it), eased |
| `pos[64]` | `double` | 0..1 per widget: a switch that moves |
| `light` | `double` | 0..1: the light under the finger |
| `rip_x` | `double` | a ring that grows where a finger was lifted |
| `rip_y` | `double` |  |
| `rip_t` | `double` | its age in seconds (< 0: none) |
| `fnt` | `Text2d^` | the font of the words (null: the small built-in letters) |
| `fpx` | `double` |  |
| `design` | `double` | the width that the sizes are made for (0: no scaling: one unit is one dot of the surface) |
| `k` | `double` | surface dots for one unit |
| `sc` | `UiScale` |  |
| `real` | `Canvas2d^` | the canvas of the app |

| call | gives | what it does |
|---|---|---|
| `x.start()` | `void` |  |
| `x.theme(i64 n)` | `void` | the colours: 0 midnight, 1 aurora, 2 sunset, 3 light, 4 neon |
| `x.fit(double design_w)` | `void` | the sizes of this UI are made for a surface `design` dots wide (400 is a good number); on a wider surface everything grows (the touch follows) |
| `x.set_time(double seconds)` | `void` | the clock by hand (tests, pictures): seconds since the start |
| `x.touch(i64 action, i64 x, i64 y)` | `void` | call from game_touch: 1 down, 2 move, 3 up |
| `x.begin(Canvas2d^ c, double w, double h)` | `void` | paints the background, advances the clock; call it first in every frame |
| `x.paint_bg()` | `void` |  |
| `x.end()` | `void` | draws the lights that go over the widgets (call it last in the frame); the touch is cleared |
| `x.inside(double bx, double by, double bw, double bh)` | `bool` |  |
| `x.font(Text2d^ f, double px)` | `void` | a font for the words (a <font> Font, or anything that implements Text2d); px is the size of the letters in dots. Without one the 3 x 5 letters of <canvas2d> are used (capitals only). |
| `x.text_w(String s)` | `double` | the width of a text in units |
| `x.text_h()` | `double` | the height of a line of text in units |
| `x.text(double x, double y, String s, i64 color)` | `void` |  |
| `x.advance(double hh)` | `void` | the place of the next widget of height hh: (self.x, self.y, self.cw); advance() moves on |
| `x.cols(i64 n)` | `void` |  |
| `x.end_cols()` | `void` |  |
| `x.spacer(double hh)` | `void` |  |
| `x.lit(i64 wid, bool on)` | `double` | the eased 0..1 value of a widget that is lit while the finger is on it |
| `x.box(double bx, double by, double bw, double bh, double lift)` | `void` | a box with a soft shadow, a gradient and a thin line round it |
| `x.title(String s)` | `void` |  |
| `x.label(String s)` | `void` |  |
| `x.caption(String s)` | `void` | quiet text |
| `x.separator()` | `void` |  |
| `x.button(String s)` | `bool` |  |
| `x.toggle(String s, bool^ v)` | `bool` | a switch: a tap changes *v; returns true when it changed |
| `x.slider(String s, double^ v, double lo, double hi)` | `bool` | a slider from lo to hi: dragging sets *v; returns true when it changed |
| `x.progress(String s, double f)` | `void` | a bar that shows f (0..1) |
| `x.tabs(String names, i64^ sel)` | `bool` | a row of tabs (names are joined with \| in one text, for example "Home\|Search\|Me") with a pill that slides to the chosen one, stretching a little while it moves; a tap on a tab sets *sel; true when it changed |
| `x.item(String s, String sub)` | `bool` | a row of a list: a title, a quiet line under it, and an arrow; true when it was tapped |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## Known limit: immediate mode

`<ui>` is immediate mode: you call the widgets every frame and the whole picture is drawn again, even when nothing changed. This costs power on a phone and makes a static screen as expensive as a busy one. A way out, one step at a time, each with a test first:

1. **Know if a frame changed** — DONE in 0.3.0 (`u.changed()` after `u.end()`, `u.frame_sig()`; `tests/ui_frame_test.jex`):  `Ui` keeps a number that goes up when any widget state, text or position differs from the last frame; a test builds the same screen twice and expects the same number, then changes one value and expects a different one.
2. **Skip the frame** (next step; today the app can already skip `present()` / the swap of the buffers when `!u.changed()`, which saves the transfer but not the drawing) when the number is the same and no animation is running (`u.needs_draw()`); a test counts the draw calls of a `SoftCanvas` over 10 identical frames: 1, not 10.
3. **Dirty regions**: remember the box of each widget and redraw only the boxes that changed (compare with `<golden>`: the partial redraw must give the same dots as a full redraw).
4. **Retained layer** (a tree of widgets that lives between frames) only if 1-3 are not enough: it is a different API and a decision of the owner.


How to use step 1 today:

```
u.begin(c, w, h);  ... the widgets ...  u.end();
if u.changed() { win.present(); }        // nothing moved: the picture on the screen is already right
```

The fingerprint counts every drawing call (kind, place to 1/64 of a dot, colour, the text of the words), so an animation that moves makes `changed()` true and a screen that stands still makes it false.

## Frames that did not change

File `examples/ui.jex`:

```jex
// a screen drawn into memory three times: the second frame is the same as the first, so the app could skip showing it
#import <stdlib>
#import <softcanvas>
#import <ui>

bool sound = true;

fnv main() {
    SoftCanvas sc;
    sc.make(400, 300);
    Ui u;
    u.start();
    for f in 0..3 {
        u.set_time(1.0);
        u.th.bgstyle = 0;
        u.begin(@sc, 400.0, 300.0);
        u.title("HOME");
        u.toggle("SOUND", @sound);
        u.end();
        jout << "frame " << f << ": changed " << u.changed() << "\n";
    }
    sound = false;
    u.set_time(1.2);
    u.begin(@sc, 400.0, 300.0);
    u.title("HOME");
    u.toggle("SOUND", @sound);
    u.end();
    jout << "after the switch was turned off and time moved: changed " << u.changed() << "\n";
    sc.free();
}
```

Output:

```
frame 0: changed true
frame 1: changed false
frame 2: changed false
after the switch was turned off and time moved: changed true
```

## What it is

The screens of an app: buttons, switches, sliders, progress bars, tabs and lists with a modern look (rounded corners, soft shadows, gradients, glow, a moving background, a light under the finger). Immediate mode: you call the widgets every frame, top down, and each draws itself and says what happened. It draws on any `Canvas2d` (SoftCanvas, GlCanvas, AppCanvas, TermCanvas).

## The first minute

```
#import <ui>
Ui u;  u.start();                       // once
// every frame:
u.begin(c, w, h);                       // paints the background; c is a Canvas2d^
u.title("MY APP");
if u.button("START") { play = true; }
u.toggle("SOUND", @sound);
u.end();
if u.changed() { /* show the picture */ }
```

## The calls you need

| call | what it does |
|---|---|
| `u.start()` `u.theme(n)` `u.fit(design_w)` | set up; 5 themes; a design width so sizes scale |
| `u.touch(action, x, y)` | 1 down, 2 move, 3 up (from the touch event) |
| `u.begin(c, w, h)` `u.end()` | one frame |
| `u.title` `label` `caption` `separator` `spacer` | text and space |
| `u.button(s)` `toggle(s, @bool)` `slider(s, @double, lo, hi)` `tabs(names, @sel)` `item(s, sub)` `progress(s, f)` | the widgets; they say what happened |
| `u.cols(n)` `u.end_cols()` | a row of n columns |
| `u.font(f, px)` | a font from `<font>` instead of the small letters |
| `u.set_time(s)` | a manual clock (tests, pictures) |
| `u.changed()` `u.frame_sig()` | did the frame change (0.3.0) |

## Mistakes that people make

* Call `begin` and `end` once in each frame and the widgets between them, in the order you want them from the top down: the number of a widget is its place in the order.
* Pass `@var` to `toggle` and `slider`: they change your variable.
* Without `u.fit(design_w)` a size is a dot of the surface; with it the picture scales to any surface.
* Redrawing every frame costs power: skip showing a frame when `!u.changed()` (see "Known limit" below).
* Do not pass a `Ui` to a function by value; use `Ui^`.

## Memory

A `Ui` holds the theme, 64 easing numbers for the widgets and a few numbers; it makes no big arrays.

## Cost

Every frame draws the whole screen: rounded boxes with gradients, glow and shadow are many small rectangles; `quality` of the theme (0 to 2) trades looks for speed.
