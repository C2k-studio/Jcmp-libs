# Lesson: a first screen

1. `#import <ui>`; `Ui u; u.start();` once.
2. Every frame: `u.begin(c, w, h);` then the widgets, then `u.end();`.
3. `if u.button("START") { ... }`, `u.toggle("SOUND", @sound);`.
4. Pass touches with `u.touch(1, x, y)` (down), 2 (move), 3 (up).
5. Skip showing the frame when `!u.changed()`.
