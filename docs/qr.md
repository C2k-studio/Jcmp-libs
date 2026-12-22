# `<qr>` — reads QR codes from a picture (a photo from the camera, a screenshot): the dots in, the text out; and makes them: the text in, the dots out (Qr::make)

Version 0.2.0 · source: [`libs/qr.j`](../libs/qr.j) · license MPL-2.0

## Install and use

```
jex install qr        # fetch it (once)
jex list        # every library; a * marks the ones installed
jex remove qr         # take it away
```

In your program:

```
#import <qr>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
qr 0.2.0 -- reads QR codes from a picture (a photo from the camera, a screenshot): the dots in, the text out; and makes them: the text in, the dots out (Qr::make).   #import <qr>   (license: MPL-2.0)
bool ok; String text = Qr::scan(im.px, im.w, im.h, @ok);        // im.px: 4 bytes for each dot, red green blue alpha (the Image of <png>)
ok = false: no code was found or it could not be read (Qr::error() says which)
Versions 1 to 40, the four levels of error correction (Reed-Solomon, mistakes are repaired), the modes numeric, alphanumeric and bytes (UTF-8 text),
any turning, a tilt that a flat sheet gives (a straight-on view with a little tilt), the light of a photo (a local threshold).
Not yet: mirrored codes, white on black, Kanji mode, the strong perspective of a code seen from the side.
```

## Example

File `examples/qr.jex`; build and run it:

```
jexcmp examples/qr.jex -o qr && ./qr
```

```jex
// make a QR code and print it with two characters for each dot
#import <stdlib>
#import <qr>

fnv main() {
    i64 n = Qr::make("hello jex", 1);
    if n == 0 { jout << Qr::error() << "\n"; return; }
    jout << "size: " << n << "\n";
    for y in 0..n {
        for x in 0..n {
            if Qr::dark(x, y) == 1 { jout << "##"; } else { jout << "  "; }
        }
        jout << "\n";
    }
}
```

What it prints:

```
size: 21
##############  ##    ##    ##############
##          ##        ####  ##          ##
##  ######  ##    ##    ##  ##  ######  ##
##  ######  ##  ######  ##  ##  ######  ##
##  ######  ##  ######  ##  ##  ######  ##
##          ##  ##    ##    ##          ##
##############  ##  ##  ##  ##############
                ##    ####                
##      ##  ######  ####  ##########    ##
##    ##      ##  ########  ##  ########  
######    ####  ##    ##  ##    ##    ##  
  ##  ######  ####        ##  ##          
####  ##########    ##  ##      ##    ##  
                ######  ####    ####  ##  
##############  ####    ##      ####  ##  
##          ##        ####    ####    ##  
##  ######  ##  ##  ####  ####        ##  
##  ######  ##      ######      ####  ####
##  ######  ##      ####    ########      
##          ##    ####    ####            
##############  ##      ##########      ##
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Qr`

| call | gives | what it does |
|---|---|---|
| `Qr::error()` | `String` |  |
| `Qr::make(String text, i64 level)` | `i64` | makes the code of a text: the size n (21 to 177) or 0 (Qr::error() says why); level 0 L, 1 M, 2 Q, 3 H (about 7, 15, 25, 30 percent can be lost) |
| `Qr::mask()` | `i64` | after make: the mask (0 to 7) that was chosen |
| `Qr::dark(i64 x, i64 y)` | `i64` | after make: 1 when the dot (x, y) is dark |
| `Qr::scan(String px, i64 w, i64 h, bool^ ok)` | `String` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `qr_rs_table()` | `String` |  |
| `qr_al_table()` | `String` |  |
| `qr_setup()` | `void` |  |
| `qr_mul(i64 a, i64 b)` | `i64` |  |
| `qr_div(i64 a, i64 b)` | `i64` |  |
| `qr_rs_fix(i64^ d, i64 n, i64 ecn)` | `bool` | repairs the n bytes of one block (data and then the ecn bytes of correction); false when it is too damaged |
| `qr_abs(i64 x)` | `i64` |  |
| `qr_binarize(String px, i64 w, i64 h, char^ bin)` | `void` | 1 = dark: a dot is dark when it is clearly darker than the mean of the dots round it (a window of about an eighth of the picture) |
| `qr_ratio(i64 a, i64 b, i64 c, i64 d, i64 e)` | `i64` | the five runs 1 : 1 : 3 : 1 : 1 (dark, light, dark, light, dark): the module size x 1000, or 0 |
| `qr_cross(char^ bin, i64 w, i64 h, i64 x, i64 y, i64 dx, i64 dy, i64^ mid)` | `i64` | along the line through (x, y) in the direction (dx, dy): the runs round a dark dot; the middle of the middle run (x 1000, along the line) and the module size, or -1 |
| `qr_add_cand(i64 cx, i64 cy, i64 m)` | `void` |  |
| `qr_find(char^ bin, i64 w, i64 h)` | `void` | all the places that look like a finder pattern (x 1000 for the centre) |
| `qr_get(i64 x, i64 y, i64 n)` | `i64` |  |
| `qr_mark_function(i64 n, i64 ver)` | `void` |  |
| `qr_popcount(i64 v)` | `i64` |  |
| `qr_format_word(i64 data5)` | `i64` | the 15 bits of the format of the data bits (2 of the level, 3 of the mask) |
| `qr_read_format(i64 n, i64 copy)` | `i64` | the bits 0 or 1 of the format of one of the two copies; -1 when no format is near |
| `qr_mask_hit(i64 mask, i64 row, i64 col)` | `bool` |  |
| `qr_alnum()` | `String` |  |
| `qr_decode_grid(i64 n, bool^ ok)` | `String` | the modules are in qr_m: the text, or ok = false |
| `qr_sample(char^ bin, i64 w, i64 h, i64 n, i64 ax, i64 ay, i64 bx, i64 by, i64 cx, i64 cy)` | `bool` | the grid of n x n modules from the three centres (x 1000) by an affine map, read from the dark / light dots |
| `qr_align(char^ bin, i64 w, i64 h, i64 px, i64 py, double ux, double uy, double vx, double vy, i64^ outx, i64^ outy)` | `i64` | the alignment pattern near the place (px, py) (x 1000) given by the first map: the centre (x 1000) where the 5 x 5 pattern fits best, or -1 |
| `qr_homography(double^ mx, double^ my, double^ pxs, double^ pys, double^ hh)` | `bool` | a projective map from the four points of the code: module coordinates (m[k]) to the picture (p[k]) -> h[8]; false when it is not solvable |
| `qr_sample_h(char^ bin, i64 w, i64 h, i64 n, double^ hh)` | `bool` | the modules sampled through the projective map |
| `qr_try_aligned(char^ bin, i64 w, i64 h, i64 n, i64 ax, i64 ay, i64 bx, i64 by, i64 cx, i64 cy, bool^ ok)` | `String` | the second try: the alignment pattern near the bottom right gives a fourth point, and so the tilt of the code |
| `qr_timing_ok(i64 n)` | `bool` | the timing patterns (the row and the column 6 alternate dark and light) are a check of the size of the grid |
| `qr_dist(i64 x1, i64 y1, i64 x2, i64 y2)` | `i64` |  |
| `qr_bits_add(i64 v, i64 nb)` | `void` |  |
| `qr_al_index(i64 c)` | `i64` |  |
| `qr_capacity(i64 ver, i64 level)` | `i64` | the data bytes of a version and a level (0 L, 1 M, 2 Q, 3 H) |
| `qr_fv_set(i64 n, i64 x, i64 y, i64 v)` | `void` |  |
| `qr_draw_patterns(i64 n, i64 ver)` | `void` |  |
| `qr_put_format(i64 n, i64 level, i64 mask)` | `void` | the 15 bits of the format into the code in qr_try (the two copies) |
| `qr_line_at(i64 n, i64 dir, i64 a, i64 i)` | `i64` |  |
| `qr_penalty(i64 n)` | `i64` |  |
| `qr_make(String text, i64 level)` | `i64` | the text in, the dots out: the size n (21 to 177), or 0 and Qr::error(). level 0 L, 1 M, 2 Q, 3 H |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## Memory

Call `Qr::free()` when you are done to give back the tables.

## What it is

Reads QR codes from a picture (dots in, text out) and makes them (text in, dots out). Versions 1 to 40, four error-correction levels, any turning and a little tilt.

## The first minute

```
#import <qr>
bool ok;
String text = Qr::scan(im.px, im.w, im.h, @ok);
```

## The calls you need

| call | gives |
|---|---|
| `Qr::scan(px, w, h, @ok)` | the text of the code; ok false when none was found |
| `Qr::error()` | why it failed |
| `Qr::make(text, level)` | makes a code at an error-correction level (see the header) and gives a number; read the grid with `Qr::dark` |

## Mistakes that people make

* Not yet: mirrored codes, white on black, Kanji mode, strong perspective.
* `px` is 4 bytes for each dot (the `Image` of `<png>`).
* Always check `ok`.

## Cost

A scan costs a few passes over the picture.
