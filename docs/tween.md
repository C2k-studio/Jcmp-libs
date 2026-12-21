# `<tween>` — a value that moves from one number to another over a time, along an easing curve

Version 0.1.1 · source: [`libs/tween.j`](../libs/tween.j) · license MPL-2.0

## Install and use

```
jex install tween ease        # fetch it (once)
jex list                # every library; a * marks the ones installed
jex remove tween         # take it away
```

In your program:

```
#import <ease>
#import <tween>
```

Build: `jexcmp program.jex -o program`

It uses: [`<ease>`](ease.md) (installed with the same command above).

## Guide

**A value that moves over time**

```
Tween t = Tween::make(0.0, 100.0, 500);  t.curve = 2;      // slow end
t.step(dt_ms);  x = t.value();  if t.done() { ... }
t.back_and_forth(true);                                    // for ever: blink, float
```

## About (the header of the library)

```
tween 0.1.1 -- a value that moves from one number to another over a time, along an easing curve.   #import <tween>   (needs ease; license: MPL-2.0)
using Tween;   // the short form: then write the calls without Tween::   (the full form Tween::name(...) always works)
Tween t = Tween::make(0.0, 100.0, 500);        // from, to, milliseconds
t.curve = 2;                                   // 0 linear, 1 slow start, 2 slow end, 3 both, 4 bounce, 5 back, 6 elastic
each frame:  t.step(dt_ms);   x = t.value();   if t.done() { ... }
t.back_and_forth(true) turns the ends round for ever (a blinking light, a floating coin)
```

## Example

File `examples/tween.jex`; build and run it:

```
jexcmp examples/tween.jex -o tween && ./tween
```

```jex
// a value that moves over time: a menu that slides in
#import <stdlib>
#import <tween>

fnv main() {
    Tween t = Tween::make(0.0, 100.0, 500);       // from 0 to 100 in 500 ms
    t.curve = 2;                                  // slow at the end
    while !t.done() {
        jout << (int)t.value() << " ";
        t.step(100);                              // a game passes the time of the frame
    }
    jout << (int)t.value() << " done\n";
}
```

What it prints:

```
0 48 78 93 99 100 done
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Tween`

| field | type | what it is |
|---|---|---|
| `from` | `double` |  |
| `to` | `double` |  |
| `length` | `i64` |  |
| `at` | `i64` |  |
| `curve` | `i64` |  |
| `pingpong` | `bool` |  |
| `backwards` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `Tween::make(double from, double to, i64 ms)` | `Tween` | a value that goes from `from` to `to` in ms milliseconds |
| `x.back_and_forth(bool on)` | `void` | go there and back for ever |
| `x.restart()` | `void` | start again |
| `x.step(i64 ms)` | `void` | let ms milliseconds pass |
| `x.done()` | `bool` | true when it has arrived |
| `x.value()` | `double` | where the value is now |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
