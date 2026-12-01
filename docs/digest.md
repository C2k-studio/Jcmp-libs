# `<digest>` — MD5 and SHA-1 (old hashes: for file checks, ETags, git object names, the WebSocket handshake; NOT for passwords or secrets)

Version 0.1.0 · source: [`libs/digest.j`](../libs/digest.j) · license MPL-2.0

## Install and use

```
jex install digest        # fetch it (once)
jex list            # every library; a * marks the ones installed
jex remove digest         # take it away
```

In your program:

```
#import <digest>
```

Build: `jexcmp program.jex -o program`

## Guide

**Md5 and sha-1**

```
Md5::hex("abc")    // 900150983cd24fb0d6963f7d28e17f72
Sha1::hex("abc")   // a9993e364706816aba3e25717850c26c9cd0d89d
```
Old hashes, for checking files, ETags, git names and the WebSocket handshake. Not for passwords or secrets: use `Sha256` from stdlib.

## About (the header of the library)

```
digest 0.1.0 -- MD5 and SHA-1 (old hashes: for file checks, ETags, git object names, the WebSocket handshake; NOT for passwords or secrets).   #import <digest>   (license: MPL-2.0)
String h = Md5::hex("abc");     // 900150983cd24fb0d6963f7d28e17f72
String s = Sha1::hex("abc");    // a9993e364706816aba3e25717850c26c9cd0d89d
Both take the bytes of a String (binary text works too). For new work use Sha256 (stdlib).
```

## Example

File `examples/digest.jex`; build and run it:

```
jexcmp examples/digest.jex -o digest && ./digest
```

```jex
// MD5 and SHA-1: for checking files and old protocols (not for passwords: use Sha256 of stdlib)
#import <stdlib>
#import <digest>

fnv main() {
    String s = "hello, jex";
    jout << "text   " << s << "\n";
    jout << "md5    " << Md5::hex(s) << "\n";
    jout << "sha1   " << Sha1::hex(s) << "\n";
    jout << "md5 of nothing  " << Md5::hex("") << "\n";
}
```

What it prints:

```
text   hello, jex
md5    55f265acee389af0dc0938a614f8845d
sha1   b42bf2ffa145ffad849b7dfd68d042afad1219b4
md5 of nothing  d41d8cd98f00b204e9800998ecf8427e
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Md5`

| call | gives | what it does |
|---|---|---|
| `Md5::rotl(i64 x, i64 n)` | `i64` | turn the bits of a 32-bit number (used inside) |
| `Md5::hex(String msg)` | `String` | the MD5 of the bytes of a String, as 32 hex digits |

### struct `Sha1`

| call | gives | what it does |
|---|---|---|
| `Sha1::rotl(i64 x, i64 n)` | `i64` | turn the bits of a 32-bit number (used inside) |
| `Sha1::hex(String msg)` | `String` | the SHA-1 of the bytes of a String, as 40 hex digits |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
