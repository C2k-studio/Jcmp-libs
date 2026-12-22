# `<png>` — reads PNG pictures

Version 0.1.3 · source: [`libs/png.j`](../libs/png.j) · license MPL-2.0

## Install and use

```
jex install png deflate        # fetch it (once)
jex list                 # every library; a * marks the ones installed
jex remove png         # take it away
```

In your program:

```
#import <deflate>
#import <png>
```

Build: `jexcmp program.jex -o program`

It uses: [`<deflate>`](deflate.md) (installed with the same command above).

## About (the header of the library)

```
png 0.1.3 -- reads PNG pictures.   #import <deflate>   #import <png>   (needs jexcmp 1.2.1.0; license: MPL-2.0)
using Png;   // the short form: then write the calls without Png::   (the full form Png::name(...) always works)
bool ok; Image im = Png::decode(Fs::read_bytes("hero.png").unwrap(), @ok);   im.w, im.h, im.px (4 bytes for each dot: red, green, blue, alpha)
All the kinds of PNG without interlacing: grey, grey + alpha, red green blue, with alpha, and palettes (also tRNS), 1 to 16 bits for each part (16 bits are cut to 8).
A picture with Adam7 interlacing gives ok = false (it comes later). The bytes live in a String (a byte is s[i] & 255).
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Image`

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `h` | `i64` |  |
| `px` | `String` | w * h * 4 bytes: red, green, blue, alpha of each dot, row by row from the top |

| call | gives | what it does |
|---|---|---|
| `x.red(i64 x, i64 y)` | `i64` | one part of the dot (x, y), 0 to 255 |
| `x.green(i64 x, i64 y)` | `i64` |  |
| `x.blue(i64 x, i64 y)` | `i64` |  |
| `x.alpha(i64 x, i64 y)` | `i64` |  |

### struct `Png`

| call | gives | what it does |
|---|---|---|
| `Png::decode(String data, bool^ ok)` | `Image` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `png_be32(String s, i64 at)` | `i64` |  |
| `png_paeth(i64 a, i64 b, i64 c)` | `i64` |  |
| `png_sample(String raw, i64 row_at, i64 k, i64 depth, bool scale)` | `i64` | one part (sample) number k of the row at row_at: 1, 2, 4, 8 or 16 bits; the result is cut to 0..255 (and scaled when the part has fewer bits) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Reads PNG pictures: all kinds without interlacing (grey, grey + alpha, red green blue, with alpha, palettes with tRNS, 1 to 16 bits). A picture with Adam7 interlacing gives ok = false.

## The first minute

```
#import <png>
bool ok;
Image im = Png::decode(Fs::read_bytes("hero.png").unwrap(), @ok);
jout << im.w << "x" << im.h << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `Png::decode(bytes, @ok)` | an `Image`: `w`, `h`, `px` (4 bytes for each dot: red, green, blue, alpha) |

## Mistakes that people make

* Check `ok` before you use `im`.
* `px` is a String: a byte is `s[i] & 255`.
* 16 bits for each part are cut to 8; interlaced pictures are refused.
* It needs `<deflate>`.

## Memory

`w * h * 4` bytes.

## Cost

Linear in the size of the picture.
