# `<rng>` — random numbers that you own: each Rng has its own series, the same seed gives the same series (for games, tests, AI)

Version 0.1.1 · source: [`libs/rng.j`](../libs/rng.j) · license MPL-2.0

## Install and use

```
jex install rng        # fetch it (once)
jex list         # every library; a * marks the ones installed
jex remove rng         # take it away
```

In your program:

```
#import <rng>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
rng 0.1.1 -- random numbers that you own: each Rng has its own series, the same seed gives the same series (for games, tests, AI).   #import <rng>   (license: MPL-2.0)
using Rng;   // the short form: then write the calls without Rng::   (the full form Rng::name(...) always works)
Rng r = Rng::make(42);              // the same number: the same numbers, on every phone
i64 d = r.range(1, 7);              // 1 .. 6          double u = r.unit();      // 0 up to (not including) 1
double g = r.normal(0.0, 1.0);      // a bell curve (mean, spread)           bool b = r.chance(0.25);      // true one time in four
r.shuffle(list, n);                 // the n numbers of an array of i64 in a new order          i64 k = r.pick(n);      // an index 0 .. n - 1
The series is SplitMix64 (a number goes in, a well mixed number comes out: no weak seeds, 2^64 different series); Random:: (the global one) is for quick use.
```

## Example

File `examples/rng.jex`; build and run it:

```
jexcmp examples/rng.jex -o rng && ./rng
```

```jex
// random numbers with a seed: the same seed gives the same game
#import <stdlib>
#import <rng>

fnv main() {
    Rng r = Rng::make(2026);
    jout << "dice:   ";
    for i in 0..10 { jout << r.range(1, 7) << " "; }
    jout << "\n";
    jout << "unit:   " << r.unit() << "\n";
    jout << "between " << r.between(5.0, 10.0) << "\n";
    int rare = 0;
    for i in 0..1000 { if r.chance(0.1) { rare += 1; } }
    jout << "1 in 10, tried 1000 times: " << rare << "\n";
    i64 a[6];
    for i in 0..6 { a[i] = i; }
    r.shuffle(@a[0], 6);
    String line = "";
    for i in 0..6 { line = line + stg(a[i]) + " "; }      // (a number printed alone with jout ends the line)
    jout << "shuffled: " << line << "\n";
}
```

What it prints:

```
dice:   2 6 3 1 4 4 1 2 3 3 
unit:   0.335139
between 9.509341
1 in 10, tried 1000 times: 88
shuffled: 5 2 1 0 3 4
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Rng`

| field | type | what it is |
|---|---|---|
| `state` | `u64` |  |

| call | gives | what it does |
|---|---|---|
| `Rng::make(i64 seed)` | `Rng` | random numbers that start from a seed |
| `x.bits()` | `u64` | 64 random bits |
| `x.range(i64 lo, i64 hi)` | `i64` | a whole number from lo up to but not hi |
| `x.pick(i64 n)` | `i64` | a whole number from 0 up to but not n |
| `x.unit()` | `double` | a number from 0.0 up to 1.0 |
| `x.between(double lo, double hi)` | `double` | a number between lo and hi |
| `x.chance(double p)` | `bool` | true with the probability p |
| `x.normal(double mean, double spread)` | `double` | a number from a bell curve (middle, spread) |
| `x.shuffle(i64^ a, i64 n)` | `void` | mix n numbers in place |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Random numbers that you own: each `Rng` has its own series and the same seed gives the same series (for games, tests, AI). SplitMix64.

## The first minute

```
#import <rng>
Rng r = Rng::make(42);
jout << r.range(1, 7) << " " << r.unit() << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `Rng::make(seed)` | a series |
| `range(a, b)` | a..b-1 |
| `unit()` | 0 up to but not 1 |
| `normal(mean, spread)` `chance(p)` | bell curve / true with probability p |
| `shuffle(list, n)` `pick(n)` | a new order / an index |

## Mistakes that people make

* The same seed gives the same numbers on every machine: do not seed from a fixed number when you want a different game each time.
* It is not for secrets (use `<kdf>` / `Sys::random`).

## Memory

Eight bytes of state.

## Cost

A few operations for each number.
