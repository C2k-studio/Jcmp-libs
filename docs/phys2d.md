# `<phys2d>` — a body that falls and walks in a world of tiles, and a camera that follows it

Version 0.1.2 · source: [`libs/phys2d.j`](../libs/phys2d.j) · license MPL-2.0

## Install and use

```
jex install phys2d tilemap        # fetch it (once)
jex list                    # every library; a * marks the ones installed
jex remove phys2d         # take it away
```

In your program:

```
#import <tilemap>
#import <phys2d>
```

Build: `jexcmp program.jex -o program`

It uses: [`<tilemap>`](tilemap.md) (installed with the same command above).

## What it is

A body that falls and walks in a world of tiles (`TileMap`), and a camera that follows it. The body moves one axis at a time and is put against the solid tile that it meets.

## The first minute

```
#import <tilemap>
#import <phys2d>
TileMap w = TileMap::make(20, 20, 1);
Body b = Body::make(50.0, 0.0, 8.0, 16.0);
b.step(@w, 0, 16, 99, 1.0 / 60.0, 900.0);       // layer 0, tiles of 16 dots, the numbers 1..99 are solid, gravity 900
```

## The calls you need

| call | what it does |
|---|---|
| `Body::make(x, y, w, h)` | a body (top left corner, size in dots) |
| `b.step(@map, layer, ts, solid_max, dt, gravity)` | moves it; sets `on_ground`, `hit_x`, `hit_y` |
| `b.jump(speed)` | an upward speed, only when it stands on something |
| `Body::blocked(@map, layer, ts, solid_max, x, y, w, h)` | is there a solid tile under the box |
| `Camera::make(vw, vh)`, `c.follow(x, y, smooth)`, `c.limit(ww, wh)` | a camera |
| `c.screen_x(wx)` / `c.world_x(sx)` | the world and the screen |
| `Phys2d::body`, `Phys2d::camera` | the same in the style of the other libraries |

## Mistakes that people make

* **A step of one tile or more** (16 dots at once) puts the body wrongly (the header promises no passing through only below one tile a step): use a smaller `dt` or cap the speed.
* The map goes by pointer (`@map`): a `TileMap` passed by value is moved.
* The left, right and bottom edges of the world are walls; **the top is open** (a negative row is not solid).
* The numbers of tiles `1 .. solid_max` are solid; 0 and bigger numbers are not.

## Cost

One `step` is two box tests; a test looks at the tiles under the box (a few). Nothing is allocated.

## About (the header of the library)

```
phys2d 0.1.2 -- a body that falls and walks in a world of tiles, and a camera that follows it.   #import <tilemap>  #import <phys2d>   (needs jexcmp 1.2.1.0; license: MPL-2.0)
Body b = Body::make(50.0, 0.0, 8.0, 16.0);        // x, y, width, height in dots (the top left corner)
b.vx = 120.0;  b.jump(300.0);                       // speed in dots a second; jump() gives an upward speed when the body stands on something
b.step(world, 0, 16, 99, 1.0 / 60.0, 900.0);       // the tile layer 0; tiles are 16 dots; the numbers 1..99 are solid; dt in seconds; gravity in dots a second a second
b.on_ground, b.hit_x, b.hit_y tell what it touched in the last step.
Camera c = Camera::make(320, 180);   c.follow(b.x, b.y, 0.15);   c.limit(2000 * 16, 600 * 16);   int sx = c.screen_x(wx); int sy = c.screen_y(wy);
The body is moved one axis at a time and put against the tile it meets (no passing through at speeds below one tile in a step).
```

## Example

File `examples/phys2d.jex`; build and run it:

```
jexcmp examples/phys2d.jex -o phys2d && ./phys2d
```

```jex
// a body falls onto a floor, then jumps
#import <stdlib>
#import <tilemap>
#import <phys2d>

fnv main() {
    TileMap m = TileMap::make(20, 20, 1);
    m.fill(0, 0, 10, 20, 1, 1);                       // the floor: its top is at 160 dots
    Body b = Body::make(40.0, 0.0, 8.0, 16.0);
    for i in 0..120 { b.step(m, 0, 16, 99, 1.0 / 60.0, 900.0); }
    jout << "on ground: " << b.on_ground << "\n";
    jout << "feet at:   " << (i64)(b.y + b.h + 0.5) << "\n";
    b.jump(300.0);
    for i in 0..10 { b.step(m, 0, 16, 99, 1.0 / 60.0, 900.0); }
    jout << "after jump, on ground: " << b.on_ground << "\n";
}
```

What it prints:

```
on ground: true
feet at:   160
after jump, on ground: false
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Body`

| field | type | what it is |
|---|---|---|
| `x` | `double` |  |
| `y` | `double` |  |
| `w` | `double` |  |
| `h` | `double` |  |
| `vx` | `double` |  |
| `vy` | `double` |  |
| `on_ground` | `bool` |  |
| `hit_x` | `bool` |  |
| `hit_y` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `Body::make(double x, double y, double w, double h)` | `Body` |  |
| `Body::blocked(TileMap m, i64 layer, i64 ts, i64 solid_max, double bx, double by, double bw, double bh)` | `bool` | is there a solid tile in the world where the box (bx, by, bw, bh) is |
| `x.jump(double speed)` | `void` |  |
| `x.step(TileMap m, i64 layer, i64 ts, i64 solid_max, double dt, double gravity)` | `void` |  |

### struct `Camera`

| field | type | what it is |
|---|---|---|
| `x` | `double` | the top left corner of what is seen, in the dots of the world |
| `y` | `double` |  |
| `vw` | `i64` | the size of the view in dots of the screen |
| `vh` | `i64` |  |
| `max_x` | `double` |  |
| `max_y` | `double` |  |

| call | gives | what it does |
|---|---|---|
| `Camera::make(i64 vw, i64 vh)` | `Camera` |  |
| `x.limit(i64 world_w, i64 world_h)` | `void` | the world is this big: the camera does not show beyond it |
| `x.follow(double tx, double ty, double smooth)` | `void` | goes toward the point that is in the middle of the view: smooth = the part of the way in one call (1.0 at once, 0.1 slowly) |
| `x.screen_x(double wx)` | `i64` |  |
| `x.screen_y(double wy)` | `i64` |  |
| `x.world_x(i64 sx)` | `double` |  |
| `x.world_y(i64 sy)` | `double` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `p2d_floor(double v)` | `i64` | the whole number below or equal (the cast cuts towards zero) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## Memory

**Changed in 0.2.0:** `step` and `blocked` take the map by pointer: `b.step(@m, ...)`.
