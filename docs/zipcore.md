# `<zipcore>` — CRC-32, DEFLATE (inflate and a compressor), the ZIP format and its old password (ZipCrypto). Bytes live in a String

Version 0.1.0 · source: [`libs/zipcore.j`](../libs/zipcore.j) · license MPL-2.0

## Install and use

```
jex install zipcore        # fetch it (once)
jex list             # every library; a * marks the ones installed
jex remove zipcore         # take it away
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

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `read_bin(String path, bool^ ok)` | `String` | the bytes of a file (Fs::read_text stops at a zero byte); "" with ok = false when it cannot be read |
| `crc_init()` | `void` |  |
| `crc_add(i64 crc, i64 b)` | `i64` |  |
| `crc32_of(String data, i64 from, i64 to)` | `i64` |  |
| `inf_bits(i64 need)` | `i64` |  |
| `huff_build(i64[] lengths, i64 n, i64[] count, i64[] sym)` | `void` |  |
| `huff_decode(i64[] count, i64[] sym)` | `i64` |  |
| `inf_tables()` | `void` |  |
| `inf_codes(i64[] lc, i64[] ls, i64[] dc, i64[] ds)` | `bool` |  |
| `inflate_raw(String src, i64 from, i64 to, bool^ ok)` | `String` | the bytes of src[from, to) are a raw deflate stream; the result is the data, or ok = false |
| `def_put(i64 value, i64 nbits)` | `void` | bits go from the low end |
| `rev_bits(i64 code, i64 n)` | `i64` |  |
| `def_lit(i64 sym)` | `void` | the fixed code of a literal or length symbol (0 .. 287): the code goes from its high bit |
| `deflate_raw(String data)` | `String` |  |
| `zc_update(i64 b)` | `void` |  |
| `zc_start(String password)` | `void` |  |
| `zc_byte()` | `i64` |  |
| `zc_decrypt(String data, i64 from, i64 to)` | `String` |  |
| `zc_encrypt(String data)` | `String` |  |
| `le16(String s, i64 at)` | `i64` | ---------------------------------------------------------------- the ZIP format |
| `le32(String s, i64 at)` | `i64` |  |
| `put16(String s, i64 v)` | `void` |  |
| `put32(String s, i64 v)` | `void` |  |
| `zip_list(String z)` | `bool` | reads the list of entries of a zip file (its bytes in z); false when it is not a zip |
| `zip_data_at(String z, i64 i)` | `i64` | the start of the data of entry i (after its local header) |
| `zip_extract(String z, i64 i, String password)` | `String` |  |
| `zw_start()` | `void` |  |
| `zw_add(String name, String data, bool isdir, String password)` | `void` |  |
| `zw_finish()` | `String` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
