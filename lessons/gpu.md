# Lesson: a picture on the screen

1. `#import <gpu>`; `Gpu g = Gpu::open(320, 180);` and test `g.ok()`.
2. `while g.running() { g.begin(); g.clear(Gpu::rgb(10, 20, 40)); ... }`.
3. Draw `g.rect(x, y, w, h, colour)` and textures with `g.load(1, "ship.png")`, `g.image(1, x, y, w, h, tint)`.
4. Read input with `g.tapped()` and `g.hit(key)`.
