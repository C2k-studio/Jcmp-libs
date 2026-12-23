# Lesson: a form in the terminal

1. `Jextui t = Jextui::make(40, 8);` and add a `window`, an `input`, a `check`, a `button`.
2. In a loop: read a key `Jextui::read(100)`, give it to `t.key(k)`, and look at the event it returns.
3. Draw with `jout << "\x1b[H" << t.render();`.
4. Read the values: `t.text("name")`, `t.checked("remember")`.
