# `<font>` — real text for apps: reads a TrueType font file (the fonts of the phone are in /system/fonts: Roboto-Regular.ttf, NotoSansThai-Regular.ttf ...),

Version 0.1.0 · source: [`libs/font.j`](../libs/font.j) · license MPL-2.0

## Install and use

```
jex install font       # fetch it (once)
jex info font          # what it is, the version, the source and the SHA-256
jex remove font        # take it away
```

In your program:

```
#import <font>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
font 0.1.0 -- real text for apps: reads a TrueType font file (the fonts of the phone are in /system/fonts: Roboto-Regular.ttf, NotoSansThai-Regular.ttf ...),
draws the letters with smooth edges at any size, and puts them on a <canvas2d> (every backend). Latin, numbers, signs and Thai (the marks
of Thai go over and under their letter). The shape of a letter is made once (a small PNG in a cache folder) and then drawn as a picture.
Font f;  f.open("/system/fonts/Roboto-Regular.ttf");  f.add("/system/fonts/NotoSansThai-Regular.ttf");  f.cache("cache");
double right = f.draw(c, 20.0, 40.0, "Hello สวัสดี", 24.0, 0xffffffff);     // x, y = top of the line, size in dots, colour
double w = f.width("Hello", 24.0);
Needs <canvas2d> (the backend must implement load and image) and a folder where the pictures of the letters can be written.   License: MPL-2.0.
```

## Limits

What the header does not say is not promised. The tools of cnf-pkg that used a copy of this file in their own folder (until 2026-12-20) now use this library: see the tests of `cam`, `image`, `authcli`, `denoise`, `mixsf`, `cmsize`, `zipj`, `apkj`, `jex` and `cnf`.
