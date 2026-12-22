# `<tilemap>` — the world of a 2D game made of tiles (a Terraria or Stardew kind of world): layers, chunks, changes, saving

Version 0.2.2 · source: [`libs/tilemap.j`](../libs/tilemap.j) · license MPL-2.0

## Install and use

```
jex install tilemap        # fetch it (once)
jex list             # every library; a * marks the ones installed
jex remove tilemap         # take it away
```

In your program:

```
#import <tilemap>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
tilemap 0.2.1 -- the world of a 2D game made of tiles (a Terraria or Stardew kind of world): layers, chunks, changes, saving.   #import <tilemap>   (needs jexcmp 1.2.1.0; license: MPL-2.0)
TileMap m = TileMap::make(2000, 600, 2);   m.set(0, 10, 20, 5);   int t = m.get(0, 10, 20);       // 2000 x 600 tiles, 2 layers (0 ground, 1 things on it); a tile is a number 0..65535
if m.dirty(0, 10, 20) { ... }   m.clean();                                                        // which chunks changed since the last clean (to draw or save only those)
m.save("world.jw"); TileMap w = TileMap::load("world.jw", @ok);
The tiles are kept in chunks of 16 x 16 for each layer (a chunk that was never changed takes no room), so a big world is small in memory and a change marks one chunk.
The numbers mean what the game says; 0 is empty. Outside the world every tile is 0 and set() does nothing.
```

## Example

File `examples/tilemap.jex`; build and run it:

```
jexcmp examples/tilemap.jex -o tilemap && ./tilemap
```

```jex
// a small world: draw a floor, look at what changed
#import <stdlib>
#import <tilemap>

fnv main() {
    TileMap m = TileMap::make(64, 32, 1);
    m.fill(0, 0, 10, 20, 2, 5);
    jout << "tile (3,10): " << m.get(0, 3, 10) << "\n";
    jout << "tile (3,9):  " << m.get(0, 3, 9) << "\n";
    jout << "outside:     " << m.get(0, 100, 100) << "\n";
    jout << "chunks used: " << m.used_chunks() << "\n";
    m.clean();
    m.set(0, 40, 20, 7);
    jout << "dirty (40,20): " << m.dirty(0, 40, 20) << "\n";
    jout << "dirty (3,10):  " << m.dirty(0, 3, 10) << "\n";
}
```

What it prints:

```
tile (3,10): 5
tile (3,9):  0
outside:     0
chunks used: 2
dirty (40,20): true
dirty (3,10):  false
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `TileMap`

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `h` | `i64` |  |
| `layers` | `i64` |  |
| `cw` | `i64` | chunks across |
| `ch` | `i64` | chunks down |
| `chunk_of` | `i64[]` | layer * cw * ch + chunk -> index in data + 1 (0: the chunk is empty) |
| `data` | `i64[]` | the chunks that exist, 256 tiles each |
| `dirty_flag` | `i64[]` | layer * cw * ch + chunk -> 1 when changed since clean() |
| `nchunks` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `TileMap::make(i64 w, i64 h, i64 layers)` | `TileMap` |  |
| `x.inside(i64 layer, i64 x, i64 y)` | `bool` |  |
| `x.get(i64 layer, i64 x, i64 y)` | `i64` |  |
| `x.set(i64 layer, i64 x, i64 y, i64 tile)` | `void` |  |
| `x.dirty(i64 layer, i64 x, i64 y)` | `bool` | changed since the last clean() |
| `x.clean()` | `void` |  |
| `x.used_chunks()` | `i64` | how many chunks hold something (the memory is this * 256 * 8 bytes) |
| `x.fill(i64 layer, i64 x, i64 y, i64 rw, i64 rh, i64 tile)` | `void` | a rectangle of one layer |
| `x.save(String path)` | `void` | the world as text: a header, then for each chunk that exists  layer chunk  and its 256 numbers (the file of a save; small, readable) |
| `TileMap::load(String path, bool^ ok)` | `TileMap` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## Memory

`TileMap` frees itself; it is moved, not copied (pass a pointer).

## What it is

The world of a 2D game made of tiles: layers, chunks of 16 x 16, a mark of what changed, saving and loading.

## The first minute

```
#import <tilemap>
TileMap m = TileMap::make(2000, 600, 2);
m.set(0, 10, 20, 5);
jout << m.get(0, 10, 20) << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `TileMap::make(w, h, layers)` | an empty world |
| `m.set(layer, x, y, tile)` `m.get(layer, x, y)` | a tile is 0..65535; 0 is empty |
| `m.dirty(layer, x, y)` `m.clean()` | which chunks changed |
| `m.save(path)` `TileMap::load(path, @ok)` | the world on disk |

## Mistakes that people make

* Outside the world every tile is 0 and `set` does nothing.
* The numbers mean what your game says.
* A chunk that was never changed takes no room: a big empty world is small.

## Cost

One chunk lookup for each tile.
