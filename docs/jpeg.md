# `<jpeg>` — reads JPEG pictures (baseline and extended sequential Huffman, 8 bits: grey and YCbCr, any subsampling, restart markers)

Version 0.1.1 · source: [`libs/jpeg.j`](../libs/jpeg.j) · license MPL-2.0

## Install and use

```
jex install jpeg        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove jpeg         # take it away
```

In your program:

```
#import <jpeg>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
jpeg 0.1.1 -- reads JPEG pictures (baseline and extended sequential Huffman, 8 bits: grey and YCbCr, any subsampling, restart markers).   #import <jpeg>   (license: MPL-2.0)
using Jpeg;   // the short form: then write the calls without Jpeg::   (the full form Jpeg::name(...) always works)
#import <deflate>   #import <png>   #import <jpeg>
bool ok; Image im = Jpeg::decode(Fs::read_bytes("photo.jpg").unwrap(), @ok);   // the same Image as <png>: im.w, im.h, im.px (red, green, blue, alpha)
when ok is false, Jpeg::error() tells why (progressive pictures and CMYK are not read)
The decoder keeps its state in global variables, so one picture is decoded at a time.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Jpeg`

| call | gives | what it does |
|---|---|---|
| `Jpeg::error()` | `String` |  |
| `Jpeg::decode(String data, bool^ ok)` | `Image` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `jp_be16(String s, i64 at)` | `i64` |  |
| `jp_setup()` | `void` |  |
| `jp_bit()` | `i64` | one bit of the entropy-coded data (a stuffed FF 00 is a data byte FF; a marker ends the data and gives zeros) |
| `jp_receive(i64 n)` | `i64` |  |
| `jp_extend(i64 v, i64 n)` | `i64` |  |
| `jp_huff(i64 t)` | `i64` | the next symbol of the Huffman table t |
| `jp_build(i64 t)` | `void` | the table t is ready: the first and the last code of each length |
| `jp_block(char^ plane, i64 stride, i64 px, i64 py, i64 dct, i64 act, i64 q, i64^ pred)` | `bool` | the block of the component with the quantisation table q: decoded, de-quantised and inverse transformed into the plane at (px, py) |
| `jp_samp(char^ pl, i64 stride, i64 pw, i64 ph, i64 x, i64 y, i64 sh, i64 sv, i64 hmax, i64 vmax)` | `double` | a part of the picture at the place (x, y) of the full size: the plane has fewer dots when it is subsampled, so the value is the linear mix of the 4 nearest dots (the centre of a dot of the plane is between the dots of the picture) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
