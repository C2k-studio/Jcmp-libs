# `<wav>` — read and write WAV sound files

Version 0.1.1 · source: [`libs/wav.j`](../libs/wav.j) · license MPL-2.0

## Install and use

```
jex install wav        # fetch it (once)
jex list         # every library; a * marks the ones installed
jex remove wav         # take it away
```

In your program:

```
#import <wav>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
wav 0.1.1 -- read and write WAV sound files.   #import <wav>   (license: MPL-2.0)
using Wav;   // the short form: then write the calls without Wav::   (the full form Wav::name(...) always works)
This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
A sound: rate (frames per second), ch (1 or 2 channels), n (frames), s (the samples one after the other: frame 0 channel 0, frame 0 channel 1, ...)
as numbers from -1.0 to 1.0. Reads 8, 16, 24 and 32 bit whole numbers and 32 / 64 bit floating point, 1 or 2 channels (more are refused).
Writes 16 bit whole numbers.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Wav`

| field | type | what it is |
|---|---|---|
| `rate` | `i64` |  |
| `ch` | `i64` |  |
| `n` | `i64` |  |
| `s` | `double[]` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `wav_u16(String d, i64 at)` | `i64` |  |
| `wav_u32(String d, i64 at)` | `i64` |  |
| `wav_decode(String d, Wav^ out)` | `String` | the sound in the bytes of a file; the error text is "" when it worked |
| `wav_load(String path, Wav^ out)` | `String` |  |
| `wav_put16(String o, i64 v)` | `void` |  |
| `wav_put32(String o, i64 v)` | `void` |  |
| `wav_encode(Wav w)` | `String` | the bytes of a 16 bit WAV file (a sample outside -1..1 is cut) |
| `wav_peak(Wav w)` | `double` | the largest sample, 0.0 to 1.0 or more |
| `wav_number(String t)` | `double` | "1.5" as a double; -1.0 when it is not a number of this kind (digits, one dot) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
