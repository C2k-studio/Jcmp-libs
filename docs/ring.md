# `<ring>` — a ring of fixed size: new things push out the oldest (the last lines of a log, the last positions of a player)

Version 0.1.2 · source: [`libs/ring.j`](../libs/ring.j) · license MPL-2.0

## Install and use

```
jex install ring        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove ring         # take it away
```

In your program:

```
#import <ring>
```

Build: `jexcmp program.jex -o program`

## Guide

**The newest n things**

```
Ring<String> log = Ring<String>::make(100);  log.push("door open");
log.size()  log.at(0)  log.newest()  log.full()  log.clear()
```

## About (the header of the library)

```
ring 0.1.2 -- a ring of fixed size: new things push out the oldest (the last lines of a log, the last positions of a player).   #import <ring>   (license: MPL-2.0)
using Ring;   // the short form: then write the calls without Ring::   (the full form Ring::name(...) always works)
Ring<String> log = Ring<String>::make(100);    log.push("door open");
log.size()      log.at(0)  (the oldest)      log.newest()      log.full()      log.clear()
```

## Example

File `examples/ring.jex`; build and run it:

```
jexcmp examples/ring.jex -o ring && ./ring
```

```jex
// a ring keeps the newest N things: a log, the last positions of a trail
#import <stdlib>
#import <ring>

fnv main() {
    Ring<i64> r = Ring<i64>::make(3);
    for i in 1..8 {
        r.push(i * 10);
        jout << "push " << i * 10 << " -> size " << r.size() << ", oldest " << r.at(0) << ", newest " << r.newest() << "\n";
    }
    r.clear();
    jout << "after clear: " << r.size() << "\n";
}
```

What it prints:

```
push 10 -> size 1, oldest 10, newest 10
push 20 -> size 2, oldest 10, newest 20
push 30 -> size 3, oldest 10, newest 30
push 40 -> size 3, oldest 20, newest 40
push 50 -> size 3, oldest 30, newest 50
push 60 -> size 3, oldest 40, newest 60
push 70 -> size 3, oldest 50, newest 70
after clear: 0
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Ring`

| field | type | what it is |
|---|---|---|
| `item` | `T[]` |  |
| `cap` | `i64` |  |
| `head` | `i64` | the place of the oldest |
| `count` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `x.free()` | `void` |  |
| `Ring::make(i64 cap)` | `Ring<T>` | a ring that holds cap things |
| `x.push(T v)` | `void` | add one; the oldest is dropped when the ring is full |
| `x.size()` | `i64` | how many it holds now |
| `x.full()` | `bool` | is it full |
| `x.at(i64 i)` | `T` | number i, 0 is the oldest |
| `x.newest()` | `T` | the one added last |
| `x.clear()` | `void` | empty it |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

A ring of fixed size: new things push out the oldest (the last lines of a log, the last positions of a player).

## The first minute

```
#import <ring>
Ring<String> log = Ring<String>::make(100);
log.push("door open");
jout << log.newest() << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `Ring<T>::make(size)` | an empty ring |
| `push(x)` | add; the oldest goes when full |
| `size()` `full()` `clear()` | the state |
| `at(0)` `newest()` | the oldest / the last added |

## Mistakes that people make

* `at(0)` is the oldest, not the newest.
* `at` and `newest` throw "ring: no such place" on a place that is not there (an empty ring): test `size()` first.

## Memory

The size you asked for, made once.

## Cost

Every call takes a few steps.
