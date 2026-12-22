# Lesson: a window in cmf

1. `PopupCanvas win = PopupCanvas::open(480, 270);` and test `win.ok`.
2. Draw on `win.sc` with the calls of Canvas2d.
3. `win.present(); win.poll(16);` in a loop while `win.alive`.
4. `win.close();`
