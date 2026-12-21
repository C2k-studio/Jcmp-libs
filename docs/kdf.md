# `<kdf>` — passwords to keys: PBKDF2 (RFC 8018) with HMAC-SHA-256 / 384 / 512

Version 0.1.1 · source: [`libs/kdf.j`](../libs/kdf.j) · license MPL-2.0

## Install and use

```
jex install kdf        # fetch it (once)
jex list         # every library; a * marks the ones installed
jex remove kdf         # take it away
```

In your program:

```
#import <kdf>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
kdf 0.1.1 -- passwords to keys: PBKDF2 (RFC 8018) with HMAC-SHA-256 / 384 / 512.   #import <kdf>   (license: MPL-2.0)
needs: a jexcmp of 2026-12-21 or newer (the library `crypto` of the compiler gives HMAC)
using Kdf;                                              // the short form: pbkdf2_hex(256, "password", "salt", 1, 16)
Kdf::pbkdf2_hex(256, "password", "salt", 1, 16)         // "120fb6cffcf8b32c43e7225256c4f837"  (HMAC-SHA-256, 1 round, 16 bytes)
String key = Kdf::pbkdf2(256, "password", "salt", 100000, 32);   // 32 bytes of key (a String that holds bytes)
Kdf::pbkdf2_hex(100, "a", "b", 1, 16)                    // ""  (a wrong argument gives an empty String)
alg is 256, 384 or 512 (the hash of the HMAC). More iterations make a guess slower: 600000 with SHA-256 is the figure of OWASP (2023) for a password.
A wrong argument (iterations < 1, a length < 1 or more than 1,000,000 bytes, an alg that is not 256, 384 or 512) gives an empty String.
HKDF (RFC 5869) is in the library `crypto` of the compiler (Crypto::hkdf_extract, Crypto::hkdf_expand); scrypt and Argon2 are not here yet.
```

## Example

File `examples/kdf.jex`; build and run it:

```
jexcmp examples/kdf.jex -o kdf && ./kdf
```

```jex
// a password to a key: PBKDF2 with HMAC-SHA-256, 100000 rounds, 32 bytes (a key that a program may use to lock a file)
#import <stdlib>
#import <kdf>

fnv main() {
    String salt = "a different salt for each user";
    String key = Kdf::pbkdf2_hex(256, "correct horse battery staple", salt, 100000, 32);
    jout << "key: " << key << "\n";
    jout << "same password, same salt, same key: " << (Kdf::pbkdf2_hex(256, "correct horse battery staple", salt, 100000, 32) == key) << "\n";
}
```

What it prints:

```
key: 34d8f6975b3760f60a4f52f4f9cb54eb6e50e9ae99b3d97a2b7037241ed9e47c
same password, same salt, same key: true
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Kdf`

| call | gives | what it does |
|---|---|---|
| `Kdf::pbkdf2(i64 alg, String password, String salt, i64 iterations, i64 dklen)` | `String` | PBKDF2: the key of dklen bytes |
| `Kdf::pbkdf2_hex(i64 alg, String password, String salt, i64 iterations, i64 dklen)` | `String` | the same, as hex text |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
