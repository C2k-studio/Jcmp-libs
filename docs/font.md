# `<font>` — real text for apps: reads a TrueType font file (the fonts of the phone are in /system/fonts: Roboto-Regular.ttf, NotoSansThai-Regular.ttf ...),

Version 0.1.1 · source: [`libs/font.j`](../libs/font.j) · license MPL-2.0

## Install and use

```
jex install font canvas2d        # fetch it (once)
jex list                   # every library; a * marks the ones installed
jex remove font         # take it away
```

In your program:

```
#import <canvas2d>
#import <font>
```

Build: `jexcmp program.jex -o program`

It uses: [`<canvas2d>`](canvas2d.md) (installed with the same command above).

## About (the header of the library)

```
font 0.1.1 -- real text for apps: reads a TrueType font file (the fonts of the phone are in /system/fonts: Roboto-Regular.ttf, NotoSansThai-Regular.ttf ...),
using Font;   // the short form: then write the calls without Font::   (the full form Font::name(...) always works)
draws the letters with smooth edges at any size, and puts them on a <canvas2d> (every backend). Latin, numbers, signs and Thai (the marks
of Thai go over and under their letter). The shape of a letter is made once (a small PNG in a cache folder) and then drawn as a picture.
Font f;  f.open("/system/fonts/Roboto-Regular.ttf");  f.add("/system/fonts/NotoSansThai-Regular.ttf");  f.cache("cache");
double right = f.draw(c, 20.0, 40.0, "Hello สวัสดี", 24.0, 0xffffffff);     // x, y = top of the line, size in dots, colour
double w = f.width("Hello", 24.0);
Needs <canvas2d> (the backend must implement load and image) and a folder where the pictures of the letters can be written.   License: MPL-2.0.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Ttf`

---- the file of a font ----

| field | type | what it is |
|---|---|---|
| `d` | `String` | the bytes of the file |
| `glyf` | `i64` |  |
| `loca` | `i64` |  |
| `hmtx` | `i64` |  |
| `cmap4` | `i64` | the offset of the format 4 table of cmap (0: none) |
| `cmap12` | `i64` | the offset of the format 12 table (0: none) |
| `upem` | `i64` | units per em |
| `nglyphs` | `i64` |  |
| `locfmt` | `i64` | 0: short offsets, 1: long |
| `nhm` | `i64` | number of long metrics |
| `asc` | `i64` | ascender and descender in font units |
| `desc` | `i64` |  |
| `ok` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `x.init()` | `void` |  |
| `x.u8(i64 o)` | `i64` |  |
| `x.u16(i64 o)` | `i64` |  |
| `x.i16(i64 o)` | `i64` |  |
| `x.u32(i64 o)` | `i64` |  |
| `x.open(String path)` | `bool` | reads the file; false when it is not a TrueType font that this code can use (.ttf with glyf outlines) |
| `x.glyph(i64 cp)` | `i64` | the glyph number of a character (0: the font has none) |
| `x.advance(i64 g)` | `i64` | the advance width of a glyph, in font units |
| `x.lsb(i64 g)` | `i64` |  |

### struct `Glyph`

---- the shape of a letter: outline -> pixels ---- a bitmap of coverage (0..255), the size of the letter and where it sits relative to the pen (x) and the baseline (y, up is negative)

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `h` | `i64` |  |
| `left` | `i64` | dots from the pen to the left edge of the bitmap |
| `top` | `i64` | dots from the baseline up to the top edge (a letter above the line has a positive top) |
| `adv` | `double` | the advance in dots |
| `a` | `char[]` | w * h bytes of coverage |

### struct `Raster`

collects line segments of an outline in pixel space, then fills them (the area method: each segment adds its signed area to the cells it crosses, and the running sum along a row is the coverage)

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `h` | `i64` |  |
| `acc` | `double[]` | (w + 3) * h cells |
| `px` | `double` | the pen: where the last point of the contour is |
| `py` | `double` |  |
| `sx` | `double` | the start of the contour |
| `sy` | `double` |  |

| call | gives | what it does |
|---|---|---|
| `x.make(i64 width, i64 height)` | `void` |  |
| `x.line(double x0, double y0, double x1, double y1)` | `void` | one segment, in pixel units with y down; the part above row 0 or below the bitmap is ignored |
| `x.move_to(double x, double y)` | `void` |  |
| `x.line_to(double x, double y)` | `void` |  |
| `x.quad_to(double cx, double cy, double x, double y)` | `void` | a quadratic curve through the control point (cx, cy): cut into short lines |
| `x.close()` | `void` |  |
| `x.to_bytes(char[] out)` | `void` | the coverage of the cells, 0..255 |

### struct `Outline`

the points of one glyph in font units: x, y, on-curve flag; the ends of the contours

| field | type | what it is |
|---|---|---|
| `x` | `double[]` |  |
| `y` | `double[]` |  |
| `on` | `i64[]` |  |
| `ends` | `i64[]` | the index of the last point of each contour |

| call | gives | what it does |
|---|---|---|
| `x.init()` | `void` |  |
| `x.clear()` | `void` |  |

### struct `Font`

---- the font: one or two files (the second one has what the first one lacks, for example Thai) ----

| field | type | what it is |
|---|---|---|
| `a` | `Ttf` |  |
| `b` | `Ttf` |  |
| `has_b` | `bool` |  |
| `dir` | `String` | where the pictures of the letters are kept |
| `keys` | `i64[]` | the pictures that were made: face * 2^40 + size * 2^20 + glyph + 1 -> picture number |
| `pics` | `i64[]` |  |
| `ready` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `x.init()` | `void` |  |
| `x.open(String path)` | `bool` | the main font; false when the file cannot be used |
| `x.add(String path)` | `bool` | a font for the characters that the main one lacks |
| `x.cache(String path)` | `void` | the folder for the pictures of the letters (made when it is missing) |
| `Font::next_cp(String s, i64 i, i64^ len)` | `i64` | the next character of a UTF-8 text at i, and its length in bytes |
| `Font::above_vowel(i64 cp)` | `bool` | Thai marks that sit over the letter before them, and the tone marks that go higher when a vowel is already there |
| `Font::tone(i64 cp)` | `bool` |  |
| `x.pick(i64 cp, i64^ face, i64^ g)` | `void` | which face (0, 1) has the character, and its glyph; (0, 0) for a character that no face has |
| `x.width(String s, double px)` | `double` | the width of a text at `px` dots per em |
| `x.ascent(double px)` | `double` | how far the letters go above and below the line at `px` (the bigger of the faces: Thai marks are taller than Latin letters) |
| `x.descent(double px)` | `double` |  |
| `x.height(double px)` | `double` | the height of a line at `px` |
| `x.text_width(String s, double px)` | `double` | the interface of <canvas2d> (u.font(@f, 28.0) in <ui>) |
| `x.text_height(double px)` | `double` |  |
| `x.text_draw(Canvas2d^ c, double x, double y, String s, double px, i64 color)` | `double` |  |
| `x.picture(Canvas2d^ c, i64 face, i64 g, i64 ipx, Glyph^ gl)` | `i64` | the picture number of a glyph at a size: from the memory, else from the cache folder, else made now; -1 when it has nothing to draw |
| `x.draw(Canvas2d^ c, double x, double y, String s, double px, i64 color)` | `double` | draws the text with its top at y and the pen at x; returns the x after the last letter |
| `x.measure(i64 face, i64 g, i64 ipx, Glyph^ gl)` | `void` | the box of a glyph (without the pixels): the same numbers as ttf_render, for a picture that is already made |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `ttf_outline(Ttf^ t, i64 g, Outline^ o, double ma, double mb, double mc, double md, double dx, double dy, i64 depth)` | `void` | the outline of glyph g of the font, appended to o (a composite glyph is built of its parts, with the shift and the scale they ask for) |
| `ttf_render(Ttf^ t, i64 g, double px, Glyph^ out)` | `bool` | the picture of glyph g at `px` dots per em: the bitmap and its place; ok is false for a glyph with nothing to draw (a space) |
| `font_crc_init()` | `void` |  |
| `font_be32(String s, i64 v)` | `void` |  |
| `font_chunk(String png, String type, String data)` | `void` | one chunk: length, type, data, crc |
| `font_write_png(String path, i64 w, i64 h, char[] alpha)` | `bool` | white pixels with the coverage as alpha: the colour of the text comes from the tint of the picture |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
