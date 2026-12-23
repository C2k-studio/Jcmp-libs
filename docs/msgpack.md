# `<msgpack>` — MessagePack: write and read values, the shortest forms, extension values, a text form

Version 0.1.0 · source: [`libs/msgpack.j`](../libs/msgpack.j) · license MPL-2.0

## Install and use

```
jex install msgpack        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove msgpack         # take it away
```

In your program:

```
#import <msgpack>
```

Build: `jexcmp program.jex -o program`

## What it is

A writer and a reader of MessagePack, the compact binary cousin of JSON. The writer chooses the shortest form of every integer and the 32-bit float when it holds the number exactly; the reader gives the values back in order and `Msgpack::show` prints any value as JSON-like text. Checked against the format tables and the example of the MessagePack specification.

## The first minute

```
#import <msgpack>
MsgpackWriter w = Msgpack::writer();
w.map(1); w.str("a"); w.integer(1);
String b = w.take();                  // 81 a1 61 01
MsgpackReader r = Msgpack::reader(b);
i64 n = r.map_len(); String k = r.str(); i64 v = r.integer();
jout << Msgpack::show(b);             // {"a": 1}
```

## The calls you need

| call | what it does |
|---|---|
| `w.nil` `boolean` `integer` `uint64_bits` `number` `float64` `str` `bin` `array(n)` `map(n)` `ext(type, bytes)` | write one value; arrays and maps are a head, then the items |
| `w.take()` | the bytes so far |
| `r.kind()` | "nil" "bool" "int" "uint64" "float" "str" "bin" "array" "map" "ext" "end" |
| `r.integer()` `number()` `str()` `bin()` `array_len()` `map_len()` `boolean()` `is_nil()` `ext(@type)` `skip()` `done()` | read the next value; look at `r.ok` and `r.error` |
| `Msgpack::show(bytes)` | the text form, or `error: ...` |

## Mistakes that people make

* After an error `r.ok` stays false and every later read gives 0 or "": check it once at the end.
* A number of 2^63 or more has kind "uint64": use `uint64_bits()`.
* A string that is not UTF-8 is an error: use `bin` for bytes.
* `ext(@t)` takes a pointer to one `i64`, not an array.
* Free the writer and the reader.

## Memory

The reader keeps a copy of the data.

## Cost

One pass over the bytes.

## See also

`<cbor>`, `<json>` (in the std).

## About (the header of the library)

```
msgpack 0.1.0 -- MessagePack: write nil, booleans, integers (the shortest form), floats, strings, binary, arrays, maps and extension values; read them back; print any value as text.   #import <msgpack>   (license: MPL-2.0)
  using Msgpack;   // the short form: then write the calls without Msgpack::   (the full form Msgpack::name(...) always works)
  MsgpackWriter w = Msgpack::writer();   w.map(2);   w.str("compact");  w.boolean(true);   w.str("schema");  w.integer(0);   String b = w.take();     // 82 a7 compact c3 a6 schema 00
  MsgpackReader r = Msgpack::reader(b);   i64 n = r.map_len();   String k = r.str();   bool v = r.boolean();         // r.ok is false after the first error (r.error says why)
  String t = Msgpack::show(b);         // {"compact": true, "schema": 0}
  w: nil() boolean(b) integer(v) uint64_bits(bits) number(d) float64(d) str(s) bin(s) array(n) map(n) ext(type, s)      r: kind() integer() number() str() bin() array_len() map_len() ext() boolean() is_nil() skip() done()
kind() says what comes next: "nil" "bool" "int" "uint64" "float" "str" "bin" "array" "map" "ext" or "end". A number of 2^63 or more has kind "uint64": read it with uint64_bits() (the 64 bits in an i64).
Strings are checked to be well-formed UTF-8 when read; lengths are checked against the bytes left; the depth limit is 64. Not here: the timestamp extension as a date (read it as ext -1 and its bytes), map key order.
```

## Example

File `examples/msgpack.jex`; build and run it:

```
jexcmp examples/msgpack.jex -o msgpack && ./msgpack
```

```jex
// write a small map as MessagePack, print the bytes and the text form, read it back
#import <stdlib>
#import <msgpack>

fnv main() {
    MsgpackWriter w = Msgpack::writer();
    w.map(3);
    w.str("name"); w.str("Ann");
    w.str("age"); w.integer(30);
    w.str("ratio"); w.number(1.5);
    String b = w.take();
    jout << Msgpack::hex(b) << "\n" << Msgpack::show(b) << "\n";
    MsgpackReader r = Msgpack::reader(b);
    i64 n = r.map_len();
    for i in 0..n { String k = r.str(); jout << k << " is a " << r.kind() << "\n"; r.skip(); }
    r.free();
    w.free();
}
```

Output:

```
83a46e616d65a3416e6ea36167651ea5726174696fca3fc00000
{"name": "Ann", "age": 30, "ratio": 1.5}
name is a str
age is a int
ratio is a float
```
