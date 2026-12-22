# `<deflate>` — CRC-32, DEFLATE and gzip

Version 0.1.2 · source: [`libs/deflate.j`](../libs/deflate.j) · license MPL-2.0

## Install and use

```
jex install deflate        # fetch it (once)
jex list             # every library; a * marks the ones installed
jex remove deflate         # take it away
```

In your program:

```
#import <deflate>
```

Build: `jexcmp program.jex -o program`

Compress and decompress data in memory, make and open `.gz` data.

## What it is

CRC-32, DEFLATE (RFC 1951: inflate and a compressor with the fixed codes) and gzip (RFC 1952). Bytes live in a `String`.

## The first minute

```
#import <deflate>
String z = Deflate::compress("hello hello hello");
bool ok; String d = Deflate::decompress(z, @ok);
String g = Gzip::pack("text");   String t = Gzip::unpack(g, @ok);
```

## The calls you need

| call | what it does |
|---|---|
| `Deflate::compress(data)` | a raw deflate stream |
| `Deflate::decompress(z, @ok)` | the data; `ok` false for a bad stream |
| `Gzip::pack(data)` / `Gzip::unpack(g, @ok)` | a .gz file; the CRC and the length are checked |
| `Crc32::of(data)` | the CRC-32 (0xCBF43926 for "123456789") |

## Mistakes that people make

* The compressor writes one block with the fixed codes: it is valid, but bigger than zlib's.
* `decompress` of a cut stream gives `ok = false` and an empty string, not the part that was read.
* The decoder keeps its state in global variables: one stream at a time (not from two threads).

## Memory

The output string grows as it is made; the compressor allocates a hash table of 65536 numbers and a chain of 32768.

## Cost

Inflate is linear; the compressor looks at up to 48 earlier places for each byte.

## About (the header of the library)

```
deflate 0.1.2 -- CRC-32, DEFLATE (inflate + a compressor) and gzip.   #import <deflate>   (needs jexcmp 1.1.0.0; license: MPL-2.0)
using Deflate;   // the short form: then write the calls without Deflate::   (the full form Deflate::name(...) always works)
String z = Deflate::compress(data);   bool ok; String d = Deflate::decompress(z, ok);      // raw RFC 1951 bytes
String g = Gzip::pack(data);   String d2 = Gzip::unpack(g, ok);                             // .gz (RFC 1952), CRC checked
int c = Crc32::of(data);
Bytes live in a String (it may hold any byte); read a byte as  s[i] & 255.  The compressor uses LZ77 with the fixed codes.
```

## Example

File `examples/deflate.jex`; build and run it:

```
jexcmp examples/deflate.jex -o deflate && ./deflate
```

```jex
#import <stdlib>
#import <deflate>
void main() {
    String text = "";
    for i in 0..100 { text.append("hello hello hello "); }
    String gz = Gzip::pack(text);                   // a .gz made in memory (write it with Fs::write_bytes to a file)
    bool ok = false;
    String back = Gzip::unpack(gz, @ok);            // ok is false when the data is damaged
    cout << text.len << " bytes -> " << gz.len << " bytes, back " << ok << " " << (back == text) << "\n";
    cout << Crc32::of("123456789") << "\n";
}
```

What it prints:

```
1800 bytes -> 39 bytes, back true true
3421780262
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Crc32`

| call | gives | what it does |
|---|---|---|
| `Crc32::of(String data)` | `i64` | the CRC-32 of the bytes of a String (the check number zip and gzip use) |

### struct `Deflate`

| call | gives | what it does |
|---|---|---|
| `Deflate::compress(String data)` | `String` | compress the bytes of a String (raw DEFLATE, RFC 1951) |
| `Deflate::decompress(String z, bool^ ok)` | `String` | open DEFLATE data; `ok[0]` is false when the data is damaged (pass `@ok`) |

### struct `Gzip`

| call | gives | what it does |
|---|---|---|
| `Gzip::pack(String data)` | `String` | a .gz (RFC 1952) of the bytes of a String: header, DEFLATE, CRC-32, length |
| `Gzip::unpack(String g, bool^ ok)` | `String` | open a .gz; the CRC and the length are checked; `ok` (pass `@ok`) is false when the data is bad |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `dfl_crc_init()` | `void` |  |
| `dfl_crc_add(i64 crc, i64 b)` | `i64` |  |
| `dfl_crc32_of(String data, i64 from, i64 to)` | `i64` |  |
| `dfl_inf_bits(i64 need)` | `i64` |  |
| `dfl_huff_build(i64[] lengths, i64 n, i64[] count, i64[] sym)` | `void` |  |
| `dfl_huff_decode(i64[] count, i64[] sym)` | `i64` |  |
| `dfl_inf_tables()` | `void` |  |
| `dfl_inf_codes(i64[] lc, i64[] ls, i64[] dc, i64[] ds)` | `bool` |  |
| `dfl_inflate_raw(String src, i64 from, i64 to, bool^ ok)` | `String` | the bytes of src[from, to) are a raw deflate stream; the result is the data, or ok = false |
| `dfl_def_put(i64 value, i64 nbits)` | `void` | bits go from the low end |
| `dfl_rev_bits(i64 code, i64 n)` | `i64` |  |
| `dfl_def_lit(i64 sym)` | `void` | the fixed code of a literal or length symbol (0 .. 287): the code goes from its high bit |
| `dfl_deflate_raw(String data)` | `String` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
