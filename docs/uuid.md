# `<uuid>` — random identifiers (version 4) for saved things that must not clash

Version 0.1.1 · source: [`libs/uuid.j`](../libs/uuid.j) · license MPL-2.0

## Install and use

```
jex install uuid        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove uuid         # take it away
```

In your program:

```
#import <uuid>
```

Build: `jexcmp program.jex -o program`

## Guide

**Random identifiers**

```
String id = Uuid::v4();   Uuid::from_seed(42)   Uuid::valid(id)
```

## About (the header of the library)

```
uuid 0.1.1 -- random identifiers (version 4) for saved things that must not clash.   #import <uuid>   (license: MPL-2.0)
using Uuid;   // the short form: then write the calls without Uuid::   (the full form Uuid::name(...) always works)
String id = Uuid::v4();                      // from the random bytes of the system
String same = Uuid::from_seed(42);           // the same seed, the same id (for tests and worlds; not secret)
bool ok = Uuid::valid(text);
```

## Example

File `examples/uuid.jex`; build and run it:

```
jexcmp examples/uuid.jex -o uuid && ./uuid
```

```jex
// random identifiers
#import <stdlib>
#import <uuid>

fnv main() {
    String a = Uuid::v4();
    jout << "a new one is 36 long: " << (a.len == 36) << ", valid: " << Uuid::valid(a) << "\n";
    jout << "from the seed 42: " << Uuid::from_seed(42) << "\n";
    jout << "not an id: " << Uuid::valid("1234") << "\n";
}
```

What it prints:

```
a new one is 36 long: true, valid: true
from the seed 42: 8989a575-2045-4d84-a181-5412eed4b530
not an id: false
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Uuid`

| call | gives | what it does |
|---|---|---|
| `Uuid::format(char^ b)` | `String` | 16 bytes as the text of an id (used inside) |
| `Uuid::v4()` | `String` | a new random id |
| `Uuid::from_seed(i64 seed)` | `String` | an id made from a seed (the same seed, the same id) |
| `Uuid::valid(String s)` | `bool` | does the text have the form of an id |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Random identifiers (version 4) for saved things that must not clash.

## The first minute

```
#import <uuid>
jout << Uuid::v4() << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `Uuid::v4()` | a new id from the random bytes of the system |
| `Uuid::from_seed(n)` | the same id for the same seed (tests, worlds) |
| `Uuid::valid(text)` | is it an id |
| `Uuid::v5(ns, name)` `Uuid::v3(ns, name)` | the id of a name in a namespace (`Uuid::ns_dns()` `ns_url()` `ns_oid()` `ns_x500()`); needs `<digest>` |
| `Uuid::v7()` `Uuid::v7_at(ms, seed)` | an id that sorts by time |
| `Uuid::time_ms(id)` `Uuid::version(id)` | read an id |

## Mistakes that people make

* `from_seed` ids are not secret and not unique across seeds you reuse.
* Compare ids as text, in lower case.

## Memory

A String of 36 bytes.

## Cost

One read of random bytes.
