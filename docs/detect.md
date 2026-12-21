# `<detect>` — motion, a colour and edges in a picture of plain pixels

Version 0.1.1 · source: [`libs/detect.j`](../libs/detect.j) · license MPL-2.0

## Install and use

```
jex install detect        # fetch it (once)
jex list            # every library; a * marks the ones installed
jex remove detect         # take it away
```

In your program:

```
#import <detect>
```

Build: `jexcmp program.jex -o program`

Works on pictures as `i64[]` of `0xRRGGBB` values: what changed between two pictures, where a colour is (count, box, centre) and the Sobel strength of the edges. No camera is needed: any picture a program has can be looked at.

## About (the header of the library)

```
detect 0.1.1 -- motion, a colour and edges in a picture of plain pixels (0xRRGGBB, row by row).   #import <detect>   (license: MPL-2.0)
using Detect;   // the short form: then write the calls without Detect::   (the full form Detect::name(...) always works)
needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
Found m = Detect::motion(a, b, w, h, 30);          // changed: a channel differs by MORE than threshold
Found c = Detect::blob(pix, w, h, 255, 0, 0, 40);  // near: every channel differs by at most tolerance
i64[] e = Detect::edges(pix, w, h);                // Sobel |gx| + |gy| of the grey, cut at 255; the border is 0
Found: found, count, the box x0 y0 x1 y1 (inclusive) and cx cy (the mean place, rounded down). Nothing found: all 0.
The picture must have w * h places; a shorter one finds nothing (edges gives zeros). Cost: motion and blob look once at each pixel, edges at 9 places for each pixel.
```

## Example

File `examples/detect.jex`; build and run it:

```
jexcmp examples/detect.jex -o detect && ./detect
```

```jex
// find a red dot
#import <stdlib>
#import <detect>

fnv main() {
    i64[] p = arr(64);
    for i in 0..64 { p.push(0); }
    p[3 * 8 + 5] = 16711680;
    Found f = Detect::blob(p, 8, 8, 255, 0, 0, 20);
    jout << "found " << f.count << " at " << f.cx << "," << f.cy << "\n";
}
```

What it prints:

```
found 1 at 5,3
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Found`

| field | type | what it is |
|---|---|---|
| `found` | `bool` |  |
| `count` | `i64` |  |
| `x0` | `i64` |  |
| `y0` | `i64` |  |
| `x1` | `i64` |  |
| `y1` | `i64` |  |
| `cx` | `i64` |  |
| `cy` | `i64` |  |

### struct `Detect`

| call | gives | what it does |
|---|---|---|
| `Detect::scan(i64[] a, i64[] b, i64 w, i64 h, i64 colour, i64 limit, i64 mode)` | `Found` | mode 0: a against b (motion); mode 1: a against one colour (blob) |
| `Detect::motion(i64[] a, i64[] b, i64 w, i64 h, i64 threshold)` | `Found` |  |
| `Detect::blob(i64[] pix, i64 w, i64 h, i64 r, i64 g, i64 b, i64 tolerance)` | `Found` |  |
| `Detect::grey(i64 p)` | `i64` |  |
| `Detect::edges(i64[] pix, i64 w, i64 h)` | `i64[]` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `detect_far(i64 a, i64 b, i64 shift)` | `i64` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
