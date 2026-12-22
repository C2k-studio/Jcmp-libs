# Lesson: a game in a terminal

1. `#import <gamelib>` and open the game: `Game g = Game::open("Pong");` (the whole terminal is the picture; each text cell is two pixels).
2. Every frame: `g.begin();` (keys, `g.dt`), draw, `g.end();` (draws and waits for the next frame).
3. Draw: `g.clear(Game::rgb(16, 24, 32));` then `g.rect(x, y, w, h, colour);`, `g.text(2, 2, "SCORE", colour);`.
4. Move with the keys: `if g.held(Key::left()) { x -= 40.0 * g.dt; }` (a key is "held" 0.18 s after it was last seen: a terminal has no key-up).
5. Hit tests: `Game::overlap(ax, ay, aw, ah, bx, by, bw, bh)`.
6. End with `g.close();`. Try it without a terminal: `GAME_FRAMES=3 ./game` runs 3 frames and stops.
