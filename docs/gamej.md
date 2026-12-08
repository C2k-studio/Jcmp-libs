# `<gamej>` — Jaric Engine: a small game engine

Version 0.3.0 · source: [`libs/gamej.j`](../libs/gamej.j) · license MPL-2.0

## Install and use

```
jex install gamej gamelib        # fetch it (once)
jex list                   # every library; a * marks the ones installed
jex remove gamej         # take it away
```

In your program:

```
#import <gamelib>
#import <gamej>
```

Build: `jexcmp program.jex -o program`

It uses: [`<gamelib>`](gamelib.md) (installed with the same command above).

The loop, input, time, 2D drawing, text, pictures made of letters, collision, sound and touch; in a terminal or on a surface in the Jaric app.

## Guide

The game engine was renamed to `<gamelib>` (see [gamelib.md](../gamelib.md)): `jex install gamelib`, `#import <gamelib>`. `#import <gamej>` still works and imports `<gamelib>`.

## About (the header of the library)

```
gamej 0.3.0 -- the old name of <gamelib> (the engine was renamed so that the name says what it is). #import <gamej> still works: it only imports <gamelib>.   (license: MPL-2.0)
```

## Example

File `examples/gamej.jex`; build and run it:

```
jexcmp examples/gamej.jex -o gamej && ./gamej
```

```jex
#import <stdlib>
#import <gamej>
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

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
