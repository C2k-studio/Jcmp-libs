# `<spritebatch>` — many sprites drawn in order: a texture atlas and a batch

Version 0.1.2 · source: [`libs/spritebatch.j`](../libs/spritebatch.j) · license MPL-2.0

## Install and use

```
jex install spritebatch sprite        # fetch it (once)
jex list                        # every library; a * marks the ones installed
jex remove spritebatch         # take it away
```

In your program:

```
#import <sprite>
#import <spritebatch>
```

Build: `jexcmp program.jex -o program`

It uses: [`<sprite>`](sprite.md) (installed with the same command above).

## About (the header of the library)

```
spritebatch 0.1.2 -- many sprites drawn in order: a texture atlas and a batch.   #import <deflate> <png> <gamej> <sprite> <spritebatch>   (needs jexcmp 1.2.1.0; license: MPL-2.0)
Atlas a = Atlas::make(256, 256);                 // one big picture; small sprites are packed into it row by row
int hero = a.add(Sprites::load("hero.png", @ok)); int tree = a.add(tree_sprite);     // the number of the sprite, or -1 when the atlas is full
SpriteBatch b = SpriteBatch::make(a);
b.view(cam_x, cam_y, 320, 180);                  // optional: sprites outside this window are dropped
b.add(tree, 100, 40, 1);  b.add(hero, 50, 60, 2);  b.add_flip(hero, 80, 60, 2, true);      // sprite, x, y, layer (0..15; a higher layer is drawn later = in front)
b.flush(game);                                   // draws everything, layer by layer (the same layer in the order of add), then empties the batch
b.count (sprites waiting), b.drawn (sprites drawn by the last flush), b.flush_to(int[] dst, w, h) for any buffer, b.clear().
The atlas keeps the sprites in one Sprite (a.sheet), so a graphics chip can take it as ONE texture and the batch is one draw call.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Atlas`

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `h` | `i64` |  |
| `sheet` | `Sprite` |  |
| `rx` | `i64[]` |  |
| `ry` | `i64[]` |  |
| `rw` | `i64[]` |  |
| `rh` | `i64[]` |  |
| `pen_x` | `i64` |  |
| `pen_y` | `i64` |  |
| `row_h` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `Atlas::make(i64 w, i64 h)` | `Atlas` |  |
| `x.count()` | `i64` |  |
| `x.add(Sprite s)` | `i64` | packs a sprite; the number of it, or -1 when there is no room |

### struct `SpriteBatch`

| field | type | what it is |
|---|---|---|
| `atlas` | `Atlas` |  |
| `items` | `i64[]` | 5 numbers a sprite: layer, id, x, y, flip |
| `count` | `i64` |  |
| `drawn` | `i64` |  |
| `has_view` | `bool` |  |
| `vx` | `i64` |  |
| `vy` | `i64` |  |
| `vw` | `i64` |  |
| `vh` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `SpriteBatch::make(Atlas a)` | `SpriteBatch` |  |
| `x.view(i64 x, i64 y, i64 w, i64 h)` | `void` | only sprites that touch this window are kept |
| `x.add(i64 id, i64 x, i64 y, i64 layer)` | `void` |  |
| `x.add_flip(i64 id, i64 x, i64 y, i64 layer, bool flip)` | `void` |  |
| `x.clear()` | `void` |  |
| `x.order()` | `i64[]` | the order of drawing: layer by layer, inside a layer as added (a counting sort) |
| `x.flush_to(i64[] dst, i64 dw, i64 dh)` | `void` |  |
| `x.flush(Game g)` | `void` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
