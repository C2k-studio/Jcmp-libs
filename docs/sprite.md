# `<sprite>` — pictures for games: a Sprite is a picture with see-through dots; draw it, a part of it (a sprite sheet), turned, scaled

Version 0.1.3 · source: [`libs/sprite.j`](../libs/sprite.j) · license MPL-2.0

## Install and use

```
jex install sprite png gamej        # fetch it (once)
jex list                      # every library; a * marks the ones installed
jex remove sprite         # take it away
```

In your program:

```
#import <png>
#import <gamej>
#import <sprite>
```

Build: `jexcmp program.jex -o program`

It uses: [`<png>`](png.md), [`<gamej>`](gamej.md) (installed with the same command above).

## About (the header of the library)

```
sprite 0.1.3 -- pictures for games: a Sprite is a picture with see-through dots; draw it, a part of it (a sprite sheet), turned, scaled.
using Sprite;   // the short form: then write the calls without Sprite::   (the full form Sprite::name(...) always works)
#import <deflate>  #import <png>  #import <gamej>  #import <sprite>   (needs jexcmp 1.2.1.0; license: MPL-2.0)
bool ok; Sprite hero = Sprites::load("hero.png", @ok);   hero.draw(g, 10, 20);   hero.draw_part(g, 16, 0, 16, 16, 40, 40, false);   // the second tile of a sheet
Sprite tile = hero.cut(32, 0, 16, 16);   tile.draw_scaled(g, 0, 0, 3);
The dots are numbers 0xAARRGGBB (alpha 255 = solid, 0 = see-through, between = mixed with what is on the screen). The drawing is clipped to the screen.
blit* draw on any int[] of w * h dots (0xRRGGBB, like the screen of <gamej>), so that they can be used and tested without a window.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Sprite`

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `h` | `i64` |  |
| `argb` | `i64[]` |  |

| call | gives | what it does |
|---|---|---|
| `Sprite::put(i64[] dst, i64 dw, i64 dh, i64 x, i64 y, i64 c)` | `void` | one dot of the sprite on the screen buffer: alpha 0 skips it, 255 puts it, between mixes it with what was there |
| `x.blit(i64[] dst, i64 dw, i64 dh, i64 x, i64 y)` | `void` | the whole sprite at (x, y) |
| `x.blit_part(i64[] dst, i64 dw, i64 dh, i64 sx, i64 sy, i64 sw, i64 sh, i64 x, i64 y, bool flip)` | `void` | the part (sx, sy, sw, sh) of the sprite at (x, y); flip turns it left to right |
| `x.blit_scaled(i64[] dst, i64 dw, i64 dh, i64 x, i64 y, i64 scale)` | `void` | the whole sprite made bigger by a whole number (pixels stay sharp) |
| `x.draw(Game g, i64 x, i64 y)` | `void` |  |
| `x.draw_part(Game g, i64 sx, i64 sy, i64 sw, i64 sh, i64 x, i64 y, bool flip)` | `void` |  |
| `x.draw_scaled(Game g, i64 x, i64 y, i64 scale)` | `void` |  |
| `x.cut(i64 sx, i64 sy, i64 sw, i64 sh)` | `Sprite` | a new sprite made of a part of this one (a tile of a sheet) |

### struct `Sprites`

| call | gives | what it does |
|---|---|---|
| `Sprites::from_image(Image im)` | `Sprite` | the sprite of a decoded picture |
| `Sprites::load(String path, bool^ ok)` | `Sprite` | a PNG file; ok = false when it cannot be read |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
