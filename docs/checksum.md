# `<checksum>` — CRC-32, CRC-32C, CRC-16, Adler-32 and Fletcher-16

Version 0.1.0 · source: [`libs/checksum.j`](../libs/checksum.j) · license MPL-2.0

## Install and use

```
jex install checksum        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove checksum         # take it away
```

In your program:

```
#import <checksum>
```

Build: `jexcmp program.jex -o program`

## What it is

The checksums that files and protocols use, checked against Python `zlib` and the published check values: CRC-32 (zlib, PNG, ZIP, gzip), CRC-32C (iSCSI, ext4), CRC-16/CCITT-FALSE, CRC-16/MODBUS, Adler-32, Fletcher-16.

## The first minute

```
#import <checksum>
jout << Checksum::hex(Checksum::crc32("123456789"), 8) << "\n";   // cbf43926
```

## The calls you need

| call | gives |
|---|---|
| `crc32(s)` `crc32c(s)` | 0 .. 4294967295 |
| `crc32_update(crc, s)` | continue over the next piece, start with 0 |
| `crc16(s)` `crc16_modbus(s)` | 0 .. 65535 |
| `adler32(s)` `fletcher16(s)` | the sums |
| `hex(n, width)` | lower-case hex, zero padded |

## Mistakes that people make

* A CRC is not a hash for security: anyone can make a text with the CRC they want. Use `<digest>` for that.
* The text is read as bytes: a Thai letter is 3 bytes.
* Start `crc32_update` with 0, not with 4294967295.
* Different CRC-16 families give different numbers for the same text: pick the one your protocol names.

## Memory

None kept; the text is only read.

## Cost

Bit by bit, about 8 steps for each byte: fine for packets and config files; use a table version for gigabytes.

## See also

`<digest>`, `<deflate>`, `<zipcore>`, `<png>`.

## About (the header of the library)

```
checksum 0.1.0 -- the checksums that files and protocols use: CRC-32, CRC-32C, CRC-16 (CCITT-FALSE and MODBUS), Adler-32, Fletcher-16.   #import <checksum>   (license: MPL-2.0)
  using Checksum;   // the short form: then write the calls without Checksum::   (the full form Checksum::name(...) always works)
  i64 c = Checksum::crc32("123456789");              // 3421780262 (0xCBF43926, the check value of the standard; the same as zlib.crc32 and the crc of a PNG / ZIP / gzip file)
  i64 part = Checksum::crc32_update(0, "1234");   part = Checksum::crc32_update(part, "56789");     // in pieces: start with 0, the result of each piece goes into the next
  Checksum::crc32c(s)   Checksum::crc16(s) (CCITT-FALSE, start 0xFFFF)   Checksum::crc16_modbus(s)   Checksum::adler32(s)   Checksum::fletcher16(s)
  String h = Checksum::hex(c, 8);                    // "cbf43926": a number as lower-case hex, padded with zeros to 8 digits
Every result is a whole number that is not negative (CRC-32: 0 .. 4294967295). The text is read as bytes (a Thai letter is 3 bytes). An empty text gives the start value: crc32 0, adler32 1, crc16 65535.
Bit by bit, no table: about 8 steps for each byte (fine for config files and packets; for gigabytes use a table version).
```

## Example

File `examples/checksum.jex`; build and run it:

```
jexcmp examples/checksum.jex -o checksum && ./checksum
```

```jex
// the checksum of a text, in one piece and in two
#import <stdlib>
#import <checksum>

fnv main() {
    i64 c = Checksum::crc32("123456789");
    jout << "crc32   " << Checksum::hex(c, 8) << "\n";
    i64 part = Checksum::crc32_update(0, "1234");
    part = Checksum::crc32_update(part, "56789");
    jout << "pieces  " << Checksum::hex(part, 8) << "\n";
    jout << "crc32c  " << Checksum::hex(Checksum::crc32c("123456789"), 8) << "\n";
    jout << "adler32 " << Checksum::hex(Checksum::adler32("Wikipedia"), 8) << "\n";
}
```

Output:

```
crc32   cbf43926
pieces  cbf43926
crc32c  e3069283
adler32 11e60398
```
