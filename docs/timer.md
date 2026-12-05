# `<timer>` — a stopwatch and a countdown for games and tools (monotonic time: not changed by the clock of the phone)

Version 0.1.0 · source: [`libs/timer.j`](../libs/timer.j) · license MPL-2.0

## Install and use

```
jex install timer        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove timer         # take it away
```

In your program:

```
#import <timer>
```

Build: `jexcmp program.jex -o program`

## Guide

**Stopwatch, countdown, every**

```
Stopwatch s = Stopwatch::start();  i64 ms = s.ms();
Countdown c = Countdown::make(1500);  if c.done() { ... }
Every e = Every::make(100);  if e.tick() { ... }      // once per 100 ms
```
Monotonic time: the clock of the phone changing does not disturb it.

## About (the header of the library)

```
timer 0.1.0 -- a stopwatch and a countdown for games and tools (monotonic time: not changed by the clock of the phone).   #import <timer>   (license: MPL-2.0)
Stopwatch s = Stopwatch::start();   ...   i64 ms = s.ms();   double sec = s.seconds();   s.reset();
Countdown c = Countdown::make(1500);        // 1500 ms
if c.done() { ... }   i64 left = c.left_ms();   c.restart();
Every::  Every e = Every::make(100);  while running { if e.tick() { /* runs once per 100 ms */ } }
```

## Example

File `examples/timer.jex`; build and run it:

```
jexcmp examples/timer.jex -o timer && ./timer
```

```jex
// a stopwatch, a countdown and "every so often"
#import <stdlib>
#import <timer>

fnv main() {
    Stopwatch s = Stopwatch::start();
    Countdown c = Countdown::make(50);
    Every e = Every::make(10);
    int ticks = 0;
    while !c.done() { if e.tick() { ticks += 1; } }
    jout << "countdown of 50 ms done\n";
    jout << "at least 50 ms passed: " << (s.ms() >= 50) << "\n";
    jout << "ticks every 10 ms: " << (ticks >= 3) << "\n";
}
```

What it prints:

```
countdown of 50 ms done
at least 50 ms passed: true
ticks every 10 ms: true
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Stopwatch`

| field | type | what it is |
|---|---|---|
| `began` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `Stopwatch::start()` | `Stopwatch` | a stopwatch that starts now |
| `x.ms()` | `i64` | milliseconds since the start |
| `x.seconds()` | `double` | seconds since the start |
| `x.reset()` | `void` | start again |

### struct `Countdown`

| field | type | what it is |
|---|---|---|
| `began` | `i64` |  |
| `length` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `Countdown::make(i64 ms)` | `Countdown` | a countdown of ms milliseconds |
| `x.left_ms()` | `i64` | milliseconds left |
| `x.done()` | `bool` | true when the time is over |
| `x.restart()` | `void` | start again |

### struct `Every`

| field | type | what it is |
|---|---|---|
| `last` | `i64` |  |
| `gap` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `Every::make(i64 ms)` | `Every` | something every ms milliseconds |
| `x.tick()` | `bool` | true once each time the time has passed |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
