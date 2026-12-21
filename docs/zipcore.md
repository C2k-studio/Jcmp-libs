# `<zipcore>` — CRC-32, DEFLATE (inflate and a compressor), the ZIP format and its old password

Version 0.1.0 · source: [`libs/zipcore.j`](../libs/zipcore.j) · license MPL-2.0

## Install and use

```
jex install zipcore       # fetch it (once)
jex info zipcore          # what it is, the version, the source and the SHA-256
jex remove zipcore        # take it away
```

In your program:

```
#import <zipcore>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
zipcore 0.1.0 -- CRC-32, DEFLATE (inflate and a compressor), the ZIP format and its old password (ZipCrypto). Bytes live in a String   #import <zipcore>   (license: MPL-2.0)
This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
(it may hold any byte); a byte is read as  s[i] & 255.
```

## Limits

What the header does not say is not promised. The tools of cnf-pkg that used a copy of this file in their own folder (until 2026-12-20) now use this library: see the tests of `cam`, `image`, `authcli`, `denoise`, `mixsf`, `cmsize`, `zipj`, `apkj`, `jex` and `cnf`.
