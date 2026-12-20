# `<jpeg>` — reads JPEG pictures (baseline and extended sequential Huffman, 8 bits)

Version 0.1.0 · source: [`libs/jpeg.j`](../libs/jpeg.j) · license MPL-2.0

## Install and use

```
jex install jpeg       # fetch it (once)
jex info jpeg          # what it is, the version, the source and the SHA-256
jex remove jpeg        # take it away
```

In your program:

```
#import <jpeg>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
jpeg 0.1.0 -- reads JPEG pictures (baseline and extended sequential Huffman, 8 bits: grey and YCbCr, any subsampling, restart markers).   #import <jpeg>   (license: MPL-2.0)
#import <deflate>   #import <png>   #import <jpeg>
bool ok; Image im = Jpeg::decode(Fs::read_bytes("photo.jpg").unwrap(), @ok);   // the same Image as <png>: im.w, im.h, im.px (red, green, blue, alpha)
when ok is false, Jpeg::error() tells why (progressive pictures and CMYK are not read)
The decoder keeps its state in global variables, so one picture is decoded at a time.
```

## Limits

What the header does not say is not promised. The tools of cnf-pkg that used a copy of this file in their own folder (until 2026-12-20) now use this library: see the tests of `cam`, `image`, `authcli`, `denoise`, `mixsf`, `cmsize`, `zipj`, `apkj`, `jex` and `cnf`.
