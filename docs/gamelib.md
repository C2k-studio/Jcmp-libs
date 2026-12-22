# `<gamelib>` — JARIC ENGINE, a small game engine for the terminal and the Jaric app

Version 0.3.8 · source: [`libs/gamelib.j`](../libs/gamelib.j) · license MPL-2.0

## Install and use

```
jex install gamelib        # fetch it (once)
jex list             # every library; a * marks the ones installed
jex remove gamelib         # take it away
```

In your program:

```
#import <gamelib>
```

Build: `jexcmp program.jex -o program`

## What it is

A small game engine for the terminal and the Jaric app: a picture of pixels (`g.w` x `g.h`), drawing calls (clear, pixel, rect, line, circle, text, art), keys, touch and a frame clock. Each text cell of the terminal is two pixels. `GAME_FRAMES=N` runs N frames with no terminal (for tests).

## The first minute

```
#import <gamelib>
Game g = Game::open("Pong");
while g.running() {
    g.begin();
    g.clear(Game::rgb(16, 24, 32));
    g.rect(10, 10, 8, 4, Game::rgb(255, 255, 255));
    g.end();
}
g.close();
```

## The calls you need

| call | what it does |
|---|---|
| `Game::open(title)` | the game (80 x 48 pixels in a headless run) |
| `g.begin()` / `g.end()` | keys and `g.dt` / draw the frame and wait |
| `g.clear c` `g.pixel` `g.rect` `g.frame_rect` `g.line` `g.circle` | drawing (colours 0xRRGGBB) |
| `g.text(x, y, s, c)` | the 3 x 5 letters, capitals (small letters are drawn as capitals) |
| `g.hit(k)` / `g.held(k)` | pressed since the last frame / seen in the last 180 ms |
| `Game::overlap(...)` | two boxes overlap |

## Mistakes that people make

* A terminal has no key-up message: `held` is "repeated within 0.18 s", not "is down".
* `g.dt` is cut to 0.1 s: a long pause does not throw things through walls, so do not count time with it.
* A `Game` passed to a function by value is moved: keep it in a global or call its methods.
* `Game::overlap` says a box of size 0 inside another one overlaps it (strict comparisons).

## Memory

`w * h` numbers of 8 bytes for the picture and the same for the previous frame (80 x 48: about 61 KB; 160 x 90 in the Jaric app: about 230 KB).

## Cost

`end()` draws only the cells that changed since the last frame and sleeps to the frame time (16 ms). Drawing is plain loops: a `circle` of radius r costs about r * r * 4 steps.

## About (the header of the library)

```
gamelib 0.3.7 -- JARIC ENGINE, a small game engine for the terminal and the Jaric app.   #import <gamelib>   (needs jexcmp 1.1.0.0; license: MPL-2.0)
Game g = Game::open("Pong");                  // the whole terminal is the screen; each text cell is two pixels (half blocks, 24-bit colour)
while g.running() {
g.begin();                                // keys, the time since the last frame (g.dt, seconds)
if g.held(Key::left()) { x -= 40.0 * g.dt; }
g.clear(Game::rgb(16, 24, 32));
g.rect(10, 10, 8, 4, Game::rgb(255, 255, 255));    // x y w h colour (0xRRGGBB)
g.text(2, 2, "SCORE 12", Game::rgb(255, 220, 80));
g.end();                                  // draws the frame and waits for the next one (60 per second)
}
g.close();
Pixels: g.w x g.h. Draw: clear pixel rect frame line circle text art. Keys: hit(k) = pressed since the last frame, held(k) = pressed lately
(a terminal has no key-up message, so a held key is a key that repeated within 0.18 s; the keys row of the Jaric app gives single presses).
Esc and Ctrl-C end the game. GAME_FRAMES=N (environment) runs N frames without a terminal and stops (for tests).
Sound in the Jaric app: g.sound("file.mp3").
In the Jaric app the game draws on a SURFACE (a picture of g.w x g.h pixels, 160 x 90, drawn by the graphics chip and scaled to the screen) and
a touch comes as g.touching() / g.tapped() with g.touch_x, g.touch_y (in pixels). Elsewhere the terminal is the screen. GAMEJ_TERM=1 forces the terminal.
The back key of the app ends a game that has a surface.
In cmf (app 0.1.112 or newer) the picture floats in a window over the terminal by itself, and the terminal behind stays as it is
(move the window, push it into an edge to hide it, the button on the top bar shows it again; its cross ends the game). -popup, the word
of older versions, is still taken. GAMEJ_TERM=1 draws in the terminal instead.
```

## Example

File `examples/gamelib.jex`; build and run it:

```
jexcmp examples/gamelib.jex -o gamelib && ./gamelib
```

```jex
#import <stdlib>
#import <gamelib>
void main() {
    Game g = Game::open("example");                 // in a program that is not in a terminal it runs one turn and stops
    g.begin();
    g.clear(Game::rgb(10, 20, 40));
    g.rect(2, 2, 10, 6, Game::rgb(255, 200, 60));
    g.circle(30, 10, 4, Game::rgb(120, 220, 255));
    g.text(2, 20, "HELLO", Game::rgb(255, 255, 255));
    cout << g.get(3, 3) << " " << Game::overlap(0, 0, 5, 5, 4, 4, 5, 5) << "\n";   // the colour of a pixel; do two boxes touch
    g.end();
    g.close();
}
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Key`

| call | gives | what it does |
|---|---|---|
| `Key::up()` | `i64` | the code of the arrow up (for `held` and `hit`) |
| `Key::down()` | `i64` | the code of the arrow down |
| `Key::right()` | `i64` | the code of the arrow right |
| `Key::left()` | `i64` | the code of the arrow left |
| `Key::space()` | `i64` | the code of the space key |
| `Key::enter()` | `i64` | the code of Enter |
| `Key::esc()` | `i64` | the code of Esc (it also ends the game) |

### struct `Game`

| field | type | what it is |
|---|---|---|
| `w` | `i64` |  |
| `h` | `i64` |  |
| `cols` | `i64` |  |
| `rows` | `i64` |  |
| `px` | `i64[]` |  |
| `prev` | `i64[]` |  |
| `key_at` | `i64[]` | the time (ms) each key was last seen |
| `key_hit` | `i64[]` | 1: pressed since the last begin() |
| `alive` | `bool` |  |
| `first` | `bool` |  |
| `frame` | `i64` |  |
| `last_ms` | `i64` |  |
| `target_ms` | `i64` |  |
| `limit` | `i64` | GAME_FRAMES |
| `surf` | `bool` | drawing on the surface of the app |
| `sfd` | `i64` |  |
| `sbuf` | `char^` |  |
| `spath` | `String` |  |
| `touch_x` | `i64` |  |
| `touch_y` | `i64` |  |
| `touch_down` | `bool` |  |
| `touch_hit` | `bool` |  |
| `dt` | `double` |  |
| `font` | `String` |  |

| call | gives | what it does |
|---|---|---|
| `Game::rgb(i64 r, i64 g, i64 b)` | `i64` | a colour from red, green, blue (0 to 255 each) as 0xRRGGBB |
| `Game::open(String title)` | `Game` | start the game: the whole terminal is the screen (a surface of 160 x 90 pixels in the Jaric app) |
| `x.running()` | `bool` | true until the game is ended (Esc, Ctrl-C, `quit`, the back key) |
| `x.quit()` | `void` | end the game after this turn |
| `x.set_fps(i64 fps)` | `void` | turns per second (default 60) |
| `x.close()` | `void` | give the terminal back (call it at the end) |
| `x.note_key(i64 k, i64 now)` | `void` | (internal) record that a key was seen |
| `x.begin()` | `void` | start a turn: read the keys and touches, measure `g.dt` (seconds since the last turn) |
| `x.touching()` | `bool` | true while a finger is on the screen (the Jaric app); `g.touch_x`, `g.touch_y` say where |
| `x.tapped()` | `bool` | true in the turn when a finger touched the screen |
| `x.hit(i64 k)` | `bool` | true if the key was pressed since the last turn (once for each press) |
| `x.held(i64 k)` | `bool` | true if the key was pressed lately (0.18 s): a terminal sends no key release |
| `x.clear(i64 c)` | `void` | fill the picture with one colour |
| `x.pixel(i64 x, i64 y, i64 c)` | `void` | set one pixel |
| `x.get(i64 x, i64 y)` | `i64` | the colour of a pixel (0 outside the picture) |
| `x.rect(i64 x, i64 y, i64 rw, i64 rh, i64 c)` | `void` | a filled rectangle: x, y, width, height, colour |
| `x.frame_rect(i64 x, i64 y, i64 rw, i64 rh, i64 c)` | `void` | the outline of a rectangle |
| `x.line(i64 x0, i64 y0, i64 x1, i64 y1, i64 c)` | `void` | a line between two points |
| `x.circle(i64 cx, i64 cy, i64 r, i64 c)` | `void` | a filled circle: the middle and the radius |
| `x.text(i64 x, i64 y, String s, i64 c)` | `i64` | write a text in the small 3 x 5 font (capitals, digits, signs); gives the x after the last letter |
| `x.text_scaled(i64 x, i64 y, String s, i64 c, i64 scale)` | `i64` | the same, each dot `scale` pixels big |
| `x.art(i64 x, i64 y, String rows, String legend)` | `void` | a picture made of letters: rows separated by new lines, a legend `<letter>#RRGGBB` repeated; '.' and ' ' are empty |
| `Game::overlap(i64 ax, i64 ay, i64 aw, i64 ah, i64 bx, i64 by, i64 bw, i64 bh)` | `bool` | true if two boxes (x, y, width, height) touch |
| `Game::allowed(String name)` | `bool` | The permissions of a program that ex started (JC_PERMS, with commas): a program started another way has all of them. |
| `x.sound(String path)` | `void` | play a sound file (the Jaric app) |
| `x.end()` | `void` | finish the turn: draw the picture (only what changed) and wait for the next turn |
| `x.present()` | `void` | (internal) draw the picture now |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `game_raw_on()` | `void` |  |
| `game_raw_off()` | `void` |  |
| `game_byte(i64 ms)` | `i64` |  |
| `game_font()` | `String` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
