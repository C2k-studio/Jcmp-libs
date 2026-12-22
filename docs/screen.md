# `<screen>` — a picture of colour dots in the terminal

Version 0.9.189 · source: [`libs/screen.j`](../libs/screen.j) · license MPL-2.0

## Install and use

```
jex install screen        # fetch it (once)
jex list            # every library; a * marks the ones installed
jex remove screen         # take it away
```

In your program:

```
#import <screen>
```

Build: `jexcmp program.jex -o program`

Two dots share one character cell (half blocks), 24-bit colour.

## What it is

A picture of colour dots (0xRRGGBB) shown in the terminal with the upper half block: two dots in one character cell. It has drawing (line, rect, circle, gradient) and effects (glow, vignette, scanlines, brightness, invert).

## The first minute

```
#import <screen>
Screen s = Screen::make(Term::cols(), (Term::rows() - 1) * 2);
s.clear(0, 0, 0);
s.set(10, 5, 255, 120, 40);
s.glow(0.6);
s.show();
```

## The calls you need

| call | what it does |
|---|---|
| `Screen::make(w, h)` | the picture (h is made even) |
| `s.set` `s.add` `s.blend` `s.get` | one dot (colours are cut to 0..255) |
| `s.line` `s.rect` `s.fill_rect` `s.circle` `s.fill_circle` | shapes (Bresenham, midpoint) |
| `s.gradient_v` `s.vignette` `s.scanlines` `s.brightness` `s.invert` `s.glow` | effects on the whole picture |
| `s.frame()` / `s.show()` | the text with the colour codes / write it |

## Mistakes that people make

* `glow` was not symmetric before 0.9.189 (a bug fixed): use a current version.
* A dot outside the picture is ignored, not an error; `get` outside gives 0.
* `show()` moves the cursor to the top left each time: call `begin()` once to clear the terminal, and `end()` to give the colours back.
* A `Screen` passed by value is moved.

## Memory

8 bytes a dot: 100 x 80 dots is 64 KB. `glow` makes two more pictures of the same size while it runs.

## Cost

`glow` blurs three times along x and y: about 14 reads a dot per round. `frame()` builds the whole text (up to 30 bytes a cell); write it with one call.

## About (the header of the library)

```
Screen: a picture of colour dots (rgb) shown in the terminal. Two dots sit in one character cell (the upper half
block with a colour for the top and a colour for the bottom), so a terminal of 100 x 40 characters gives 100 x 80 dots.
#import <gfx>   using gfx::screen;
Screen s = Screen::make(Term::cols(), (Term::rows() - 1) * 2);
s.clear(0, 0, 0);   s.set(10, 5, 255, 120, 40);   s.glow(0.6);   s.show();
A colour is three numbers 0..255, or one packed number from Screen::rgb(r, g, b).
```

## Example

File `examples/screen.jex`; build and run it:

```
jexcmp examples/screen.jex -o screen && ./screen
```

```jex
#import <stdlib>
#import <gfx>
using gfx::screen;
void main() {
    Screen s = Screen::make(8, 4);
    s.clear(0, 0, 0);
    s.set(2, 1, 255, 120, 40);
    cout << s.w << "x" << s.h << " dots, rgb(255,120,40) = " << Screen::rgb(255, 120, 40) << "\n";
}
```

What it prints:

```
8x4 dots, rgb(255,120,40) = 16742440
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Screen`

Screen: a picture of colour dots (rgb) shown in the terminal. Two dots sit in one character cell (the upper half block with a colour for the top and a colour for the bottom), so a terminal of 100 x 40 characters gives 100 x 80 dots. #import <gfx>   using gfx::screen; Screen s = Screen::make(Term::cols(), (Term::rows() - 1) * 2); s.clear(0, 0, 0);   s.set(10, 5, 255, 120, 40);   s.glow(0.6);   s.show(); A colour is three numbers 0..255, or one packed number from Screen::rgb(r, g, b).

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `h` | `i64` | in dots (an even number) |
| `pix` | `i64[]` | 0xRRGGBB for each dot |

| call | gives | what it does |
|---|---|---|
| `Screen::make(i64 w, i64 h)` | `Screen` | a picture of w x h dots (h even; two dots share a character) |
| `x.free()` | `void` | give the memory back |
| `Screen::rgb(i64 r, i64 g, i64 b)` | `i64` | pack red, green, blue into one number 0xRRGGBB |
| `x.clear(i64 r, i64 g, i64 b)` | `void` | fill with a colour |
| `x.set(i64 x, i64 y, i64 r, i64 g, i64 b)` | `void` | set a dot |
| `x.set_packed(i64 x, i64 y, i64 c)` | `void` | set a dot with a packed colour |
| `x.add(i64 x, i64 y, i64 r, i64 g, i64 b)` | `void` | add a colour to a dot (light adds up) |
| `x.get(i64 x, i64 y)` | `i64` | the packed colour of a dot |
| `x.blend(i64 x, i64 y, i64 r, i64 g, i64 b, double a)` | `void` | mix a colour into a dot with an opacity a (0.0 to 1.0) |
| `x.line(i64 x0, i64 y0, i64 x1, i64 y1, i64 r, i64 g, i64 b)` | `void` | a line |
| `x.rect(i64 x, i64 y, i64 w, i64 h, i64 r, i64 g, i64 b)` | `void` | the outline of a rectangle |
| `x.fill_rect(i64 x, i64 y, i64 w, i64 h, i64 r, i64 g, i64 b)` | `void` | a filled rectangle |
| `x.circle(i64 cx, i64 cy, i64 rad, i64 r, i64 g, i64 b)` | `void` | the outline of a circle |
| `x.fill_circle(i64 cx, i64 cy, i64 rad, i64 r, i64 g, i64 b)` | `void` | a filled circle |
| `x.gradient_v(i64 r0, i64 g0, i64 b0, i64 r1, i64 g1, i64 b1)` | `void` | a vertical gradient from one colour to another |
| `x.vignette(double strength)` | `void` | darken the edges |
| `x.scanlines(double strength)` | `void` | darken every second row |
| `x.brightness(double f)` | `void` | multiply all colours |
| `x.invert()` | `void` | negative colours |
| `x.lit()` | `i64` | the number of dots that are not black |
| `x.glow(double strength)` | `void` | a soft glow around the light dots |
| `x.frame()` | `String` | the picture as text with the colour codes |
| `x.show()` | `void` | print the picture |
| `x.begin()` | `void` | clear the terminal and hide the cursor |
| `x.end()` | `void` | show the cursor again |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
