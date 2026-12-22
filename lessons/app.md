# Lesson: the loop of an app

1. `#import <app>`; `App a = App::make("myapp");` and `a.push("home");`.
2. Each round: `a.tick(now_ms);` then `while a.next() { ... }` for the events.
3. Turn a touch into `a.post("tap", "button-name", x, y)` and handle it in the loop.
4. Move between screens with `a.push("name")` and `a.back()`.
5. Keep choices with `a.set(...)` and `a.save()`; read them at the start with `a.load()`.
