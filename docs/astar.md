# `<astar>` — the shortest way on a grid of tiles (A*): for characters that walk around walls

Version 0.2.1 · source: [`libs/astar.j`](../libs/astar.j) · license MPL-2.0

## Install and use

```
jex install astar        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove astar         # take it away
```

In your program:

```
#import <astar>
```

Build: `jexcmp program.jex -o program`

## Guide

**The shortest way around walls**

```
i64[] way = Astar::path(blocked, w, h, startx, starty, goalx, goaly);   // places y * w + x; empty when there is no way
```
`blocked` has `w * h` numbers (0 free, anything else a wall). The walk is 4 directions. For a villager that walks to the well.

## About (the header of the library)

```
astar 0.2.1 -- the shortest way on a grid of tiles (A*): for characters that walk around walls.   #import <astar>   (license: MPL-2.0)
using Astar;   // the short form: then write the calls without Astar::   (the full form Astar::name(...) always works)
i64[] blocked = ...;                        // w * h numbers: 0 = free, anything else = a wall (the tile at x,y is at y * w + x)
i64[] way = Astar::path(blocked, w, h, sx, sy, gx, gy);   // the places y * w + x from start to goal; empty when there is no way
i64 steps = way.len - 1;                    // the walk is 4 directions (no diagonals); the start and the goal are in the way
```

## Example

File `examples/astar.jex`; build and run it:

```
jexcmp examples/astar.jex -o astar && ./astar
```

```jex
// the shortest way around walls on a map of tiles
#import <stdlib>
#import <astar>

fnv main() {
    int w = 7;
    int h = 5;
    i64[] wall = arr(w * h);                      // 0 free, anything else a wall; the place of (x, y) is y * w + x
    for i in 0..w * h { wall.push(0); }
    for y in 0..4 { wall[y * w + 3] = 1; }        // a wall with a gap at the bottom
    i64[] way = Astar::path(wall, w, h, 0, 0, 6, 0);
    jout << "steps: " << way.len << "\n";
    for i in 0..way.len { wall[(int)way[i]] = 2; }
    for y in 0..h {
        for x in 0..w {
            i64 v = wall[y * w + x];
            if v == 1 { jout << "#"; } else if v == 2 { jout << "*"; } else { jout << "."; }
        }
        jout << "\n";
    }
}
```

What it prints:

```
steps: 15
***#***
..*#*..
..*#*..
..*#*..
..***..
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Astar`

| call | gives | what it does |
|---|---|---|
| `Astar::iabs(i64 a)` | `i64` | the number without its sign (used inside) |
| `Astar::put(i64[] heap, i64 key)` | `void` | put a number into the queue (used inside) |
| `Astar::take(i64[] heap)` | `i64` | take the smallest number out of the queue (used inside) |
| `Astar::path(i64[] blocked, i64 w, i64 h, i64 sx, i64 sy, i64 gx, i64 gy)` | `i64[]` | the places y * w + x from the start to the goal; empty when there is no way |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
