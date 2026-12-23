# Lesson: an app frame by frame

1. Write `void screen(void^ ctx)` that calls the widgets of `g^.ui`.
2. `Jexgui g = Jexgui::make("myapp", 400.0, 300.0);`
3. Each round: put in the touches, then `if g.frame(@canvas, now_ms, screen, @g) { show the canvas }`.
4. Read the events with `while g.app.next() { ... }`.
