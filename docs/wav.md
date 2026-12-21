# `<wav>` — read and write WAV sound files

Version 0.1.0 · source: [`libs/wav.j`](../libs/wav.j) · license MPL-2.0

## Install and use

```
jex install wav       # fetch it (once)
jex info wav          # what it is, the version, the source and the SHA-256
jex remove wav        # take it away
```

In your program:

```
#import <wav>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
wav 0.1.0 -- read and write WAV sound files.   #import <wav>   (license: MPL-2.0)
This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
A sound: rate (frames per second), ch (1 or 2 channels), n (frames), s (the samples one after the other: frame 0 channel 0, frame 0 channel 1, ...)
as numbers from -1.0 to 1.0. Reads 8, 16, 24 and 32 bit whole numbers and 32 / 64 bit floating point, 1 or 2 channels (more are refused).
Writes 16 bit whole numbers.
```

## Limits

What the header does not say is not promised. The tools of cnf-pkg that used a copy of this file in their own folder (until 2026-12-20) now use this library: see the tests of `cam`, `image`, `authcli`, `denoise`, `mixsf`, `cmsize`, `zipj`, `apkj`, `jex` and `cnf`.
