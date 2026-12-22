# `<zipcore>` — CRC-32, DEFLATE (inflate and a compressor), the ZIP format and its old password

Version 0.1.1 · source: [`libs/zipcore.j`](../libs/zipcore.j) · license MPL-2.0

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

## What it is

CRC-32, DEFLATE (inflate and a small compressor with the fixed codes), the ZIP format (list, extract, write) and the old ZIP password (ZipCrypto). Bytes live in a `String`.

## The first minute

```
#import <zipcore>
zw_start();
zw_add("hello.txt", "hello hello hello", false, "");
String z = zw_finish();
if zip_list(z) { jout << zn_name[0] << " " << zip_extract(z, 0, "") << "\n"; }
```

## The calls you need

| call | what it does |
|---|---|
| `zip_list(z)` | fills `zn_name`, `zn_method`, `zn_usize`, `zn_crc` ...; false when it is not a zip |
| `zip_extract(z, i, password)` | the data; `zip_err` is "" or "password" or a text |
| `zw_start()` `zw_add(name, data, isdir, password)` `zw_finish()` | write an archive |
| `crc32_of(s, from, to)` `inflate_raw` `deflate_raw` | the pieces |
| `Zipcore::crc32` `inflate` `deflate` `read_file` | the same in the style of the other libraries |

## Mistakes that people make

* The list of entries is in global arrays: a second `zip_list` replaces the first.
* Only methods 0 (stored) and 8 (deflated) are read; bzip2, LZMA and zip64 give "method N is not supported" or a failed list.
* ZipCrypto is not strong: use it only for the compatibility with other unzip programs. A wrong password is found by one check byte, so one wrong password in 256 passes the first test and fails the check sum.
* The compressor makes fixed-code blocks only: the files are bigger than with zlib.

## Memory

The whole archive and the whole entry are strings in memory; `deflate_raw` uses tables of 65536 + 32768 numbers.

## Cost

Inflate is fast; the compressor tries up to 48 candidates for each position (a hash chain). CRC-32 uses a table of 256.

## See also

`<deflate>` (the same inflate / deflate, gzip), `<png>` (uses inflate), `<digest>`.

## About (the header of the library)

```
zipcore 0.1.0 -- CRC-32, DEFLATE (inflate and a compressor), the ZIP format and its old password (ZipCrypto). Bytes live in a String   #import <zipcore>   (license: MPL-2.0)
This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
(it may hold any byte); a byte is read as  s[i] & 255.
```

## Limits

What the header does not say is not promised. The tools of cnf-pkg that used a copy of this file in their own folder (until 2026-12-20) now use this library: see the tests of `cam`, `image`, `authcli`, `denoise`, `mixsf`, `cmsize`, `zipj`, `apkj`, `jex` and `cnf`.
