# `<cbor>` — CBOR (RFC 8949): write and read items, floats in the shortest exact size, the diagnostic notation

Version 0.1.0 · source: [`libs/cbor.j`](../libs/cbor.j) · license MPL-2.0

## Install and use

```
jex install cbor        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove cbor         # take it away
```

In your program:

```
#import <cbor>
```

Build: `jexcmp program.jex -o program`

## What it is

A writer and a reader of CBOR, the binary format of IoT, COSE and WebAuthn. The writer takes integers, byte and text strings, arrays, maps, tags, booleans, null and floats (half, single or double, whichever holds the number exactly); the reader gives the items back in order and `Cbor::diag` prints any item in the notation of the RFC. Checked against the examples of RFC 8949 appendix A.

## The first minute

```
#import <cbor>
CborWriter w = Cbor::writer();
w.map(1); w.text("a"); w.integer(1);
String b = w.take();                 // a1 61 61 01
CborReader r = Cbor::reader(b);
i64 n = r.map_len(); String k = r.text(); i64 v = r.integer();
jout << Cbor::diag(b);               // {"a": 1}
```

## The calls you need

| call | what it does |
|---|---|
| `w.uint` `integer` `bytes` `text` `array(n)` `map(n)` `tag(n)` `boolean` `null()` `undefined()` `simple(n)` `number(double)` `float64` | write one item; arrays and maps are a head, then the items |
| `w.take()` | the bytes so far |
| `r.kind()` | "uint" "negint" "bytes" "text" "array" "map" "tag" "bool" "null" "undefined" "simple" "float" "end" |
| `r.integer()` `bytes()` `text()` `array_len()` `map_len()` `tag()` `boolean()` `number()` `skip()` `done()` | read the next item; look at `r.ok` and `r.error` |
| `Cbor::diag(bytes)` | the diagnostic notation or `error: ...` |

## Mistakes that people make

* After an error `r.ok` stays false and every later read gives 0 or "": check it once at the end.
* `integer()` refuses numbers of 2^63 or more: use `uint_bits()` and `Cbor::u64_text`.
* `array_len()` / `map_len()` give -1 for an indefinite length: read until `at_break()`.
* Text that is not well-formed UTF-8 is an error.
* For a deterministic map use `Cbor::map_builder()` (keys sorted as RFC 8949 4.2.1).
* Free the writer and the reader.

## Memory

The reader keeps a copy of the data.

## Cost

One pass over the bytes; `diag` builds one String.

## See also

`<json>` (in the std), `<mime>`.

## About (the header of the library)

```
cbor 0.1.0 -- CBOR (RFC 8949): write the items of the data model (integers, byte strings, text, arrays, maps, tags, booleans, null, floats in the shortest exact size) and read them back, or print any item in the diagnostic notation.   #import <cbor>   (license: MPL-2.0)
  using Cbor;   // the short form: then write the calls without Cbor::   (the full form Cbor::name(...) always works)
  CborWriter w = Cbor::writer();   w.map(2);   w.text("a");  w.integer(1);   w.text("b");  w.array(2);  w.integer(2);  w.integer(3);   String bytes = w.take();     // a2 61 61 01 61 62 82 02 03
  CborReader r = Cbor::reader(bytes);   i64 n = r.map_len();   String k = r.text();   i64 v = r.integer();    // in the order they were written; r.ok is false after the first error (r.error says why)
  String d = Cbor::diag(bytes);        // {"a": 1, "b": [2, 3]}     the notation of the RFC (section 8)
  w: uint(v>=0) integer(v) bytes(s) text(s) array(n) map(n) tag(n) boolean(b) null() undefined() simple(n) number(double) float64(double)      r: kind() integer() bytes() text() array_len() map_len() tag() boolean() number() skip() done()
kind() tells what comes next without reading it: "uint" "negint" "bytes" "text" "array" "map" "tag" "bool" "null" "undefined" "simple" "float" or "end". A number of 2^63 or more is refused (the i64 limit). Not here: indefinite lengths
(a refusal with a clear text), big numbers as tags 2 and 3 (read them as tag + bytes), a check that text is valid UTF-8, canonical sorting of map keys. Bytes live in a String; the depth limit is 64 and a length is checked against the bytes left.
```

## Example

File `examples/cbor.jex`; build and run it:

```
jexcmp examples/cbor.jex -o cbor && ./cbor
```

```jex
// write a small map as CBOR, print its bytes and its diagnostic notation, read it back
#import <stdlib>
#import <cbor>

fnv main() {
    CborWriter w = Cbor::writer();
    w.map(3);
    w.text("name"); w.text("Ann");
    w.text("age"); w.integer(30);
    w.text("ratio"); w.number(1.5);
    String b = w.take();
    jout << Cbor::hex(b) << "\n" << Cbor::diag(b) << "\n";
    CborReader r = Cbor::reader(b);
    i64 n = r.map_len();
    for i in 0..n { String k = r.text(); jout << k << " is a " << r.kind() << "\n"; r.skip(); }
    r.free();
    w.free();
}
```

Output:

```
a3646e616d6563416e6e63616765181e65726174696ff93e00
{"name": "Ann", "age": 30, "ratio": 1.5}
name is a text
age is a uint
ratio is a float
```
