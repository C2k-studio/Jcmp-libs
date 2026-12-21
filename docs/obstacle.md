# `<obstacle>` — go, slow or stop from distance readings (a robot car, no hardware)

Version 0.1.1 · source: [`libs/obstacle.j`](../libs/obstacle.j) · license MPL-2.0

## Install and use

```
jex install obstacle        # fetch it (once)
jex list              # every library; a * marks the ones installed
jex remove obstacle         # take it away
```

In your program:

```
#import <obstacle>
```

Build: `jexcmp program.jex -o program`

Turns distance readings into a decision: the median of the last few readings, with a hysteresis so the answer does not flicker, bad readings ignored and counted, the echo time of an HC-SR04 to centimetres, and the freer side to steer to.

## About (the header of the library)

```
obstacle 0.1.1 -- from distance readings decide go / slow / stop (a robot car; no hardware).   #import <obstacle>   (license: MPL-2.0)
using Obstacle;   // the short form: then write the calls without Obstacle::   (the full form Obstacle::name(...) always works)
needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
Obstacle o = Obstacle::make(20, 50, 5, 5);     // stop_cm, slow_cm, window, hysteresis_cm
o.feed(Obstacle::us_to_cm(1160));              // 20 cm
o.state()                                      // 0 GO, 1 SLOW, 2 STOP
Obstacle::steer(30, 80)                        // -1 left, 0 either, 1 right: the freer side
us_to_cm is us / 58 (HC-SR04 data sheet: https://cdn.sparkfun.com/datasheets/Sensors/Proximity/HCSR04.pdf).
A reading of 0 or less, or above 400, is ignored and counted in the field bad.
Stop when the median <= stop_cm; leave STOP only above stop_cm + hysteresis_cm. Slow when the median <= slow_cm (no hysteresis there).
With an even number of readings the median is the lower of the two middle ones. With no reading yet the state is STOP.
```

## Example

File `examples/obstacle.jex`; build and run it:

```
jexcmp examples/obstacle.jex -o obstacle && ./obstacle
```

```jex
// a wall comes near
#import <stdlib>
#import <obstacle>

fnv main() {
    Obstacle o = Obstacle::make(20, 50, 3, 5);
    for i in 0..8 {
        i64 cm = 100 - i * 13;
        o.feed(cm);
        jout << cm << " cm -> " << o.state() << "\n";
    }
    jout << "turn: " << Obstacle::steer(30, 80) << "\n";
}
```

What it prints:

```
100 cm -> 0
87 cm -> 0
74 cm -> 0
61 cm -> 0
48 cm -> 0
35 cm -> 1
22 cm -> 1
9 cm -> 1
turn: 1
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Obstacle`

| field | type | what it is |
|---|---|---|
| `stop_cm` | `i64` |  |
| `slow_cm` | `i64` |  |
| `window` | `i64` |  |
| `hyst` | `i64` |  |
| `last` | `i64[]` |  |
| `now` | `i64` |  |
| `bad` | `i64` |  |
| `stopped` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `Obstacle::us_to_cm(i64 echo_us)` | `i64` |  |
| `Obstacle::make(i64 stop_cm, i64 slow_cm, i64 window, i64 hysteresis_cm)` | `Obstacle` |  |
| `x.feed(i64 cm)` | `void` |  |
| `x.state()` | `i64` |  |
| `x.reset()` | `void` |  |
| `Obstacle::steer(i64 left_cm, i64 right_cm)` | `i64` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
