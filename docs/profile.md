# `<profile>` — timers by name, for a frame or a function (a start and a stop cost about 0.2 to 0.4 us)

Version 0.2.3 · source: [`libs/profile.j`](../libs/profile.j) · license MPL-2.0

## Install and use

```
jex install profile        # fetch it (once)
jex list             # every library; a * marks the ones installed
jex remove profile         # take it away
```

In your program:

```
#import <profile>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
profile 0.2.3 -- timers by name, for a frame or a function (a start and a stop cost about 0.2 to 0.4 us).   #import <profile>   (needs jexcmp 1.2.1.0; license: MPL-2.0)
using Profile;   // the short form: then write the calls without Profile::   (the full form Profile::name(...) always works)
Profile p = Profile::make();
int t = p.start();   ...work...   p.stop("physics", t);      // adds the time of this run to the timer "physics"
int id = p.timer("physics");  ...  p.stop_id(id, t);         // the same with no search by name (the fastest: for a function that runs a million times)
p.frame();                                                    // call once a frame: counts frames
jout << p.report();                                           // one line a timer: name, calls, total ms, average us, share
p.total_us("physics"), p.calls("physics"), p.average_us("physics"), p.frames, p.reset();
Times are read from the system counter of the CPU (cntvct_el0, no system call: 60 to 120 ns a read on the development phone, where the counter runs at
1.92 MHz: one tick is 0.52 us, so one run shorter than that counts as 0 or 1 tick; the sum over many runs is right) and given in microseconds.
Profile::make_exact() reads the monotonic clock instead (a system call: 0.44 us a read, but the time is in ns): for a few long runs. A timer that does not exist yet is made by its first stop().
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Profile`

| field | type | what it is |
|---|---|---|
| `names` | `String[]` |  |
| `calls_of` | `i64[]` |  |
| `total_ns` | `i64[]` | ticks of the system counter (the name is old: use total_us()) |
| `frames` | `i64` |  |
| `freq` | `i64` | ticks in a second |
| `exact` | `i64` | 1: the ticks are the ns of the monotonic clock |

| call | gives | what it does |
|---|---|---|
| `Profile::make()` | `Profile` |  |
| `Profile::make_exact()` | `Profile` | timers that read the monotonic clock (ns, but slower to read) |
| `x.now()` | `i64` | the start mark to give to stop() |
| `x.start()` | `i64` |  |
| `x.ns_of(i64 ticks)` | `i64` | the nanoseconds of some ticks |
| `x.index(String name)` | `i64` |  |
| `x.stop(String name, i64 t)` | `i64` | adds the time since the mark t to the timer `name`; returns that time in ns |
| `x.timer(String name)` | `i64` | the number of a timer (it is made when it does not exist): give it to stop_id() to skip the search by name |
| `x.stop_id(i64 id, i64 t)` | `i64` | stop() for a timer that has a number |
| `x.add_ticks(String name, i64 d)` | `void` |  |
| `x.add_ns(String name, i64 d)` | `void` | adds a time that was measured somewhere else, in ns |
| `x.frame()` | `void` |  |
| `x.calls(String name)` | `i64` |  |
| `x.total_us(String name)` | `i64` |  |
| `x.average_us(String name)` | `i64` |  |
| `x.reset()` | `void` |  |
| `x.report()` | `String` | one line a timer, in the order they were first used |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
