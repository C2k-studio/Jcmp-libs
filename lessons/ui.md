# Lesson: the screen of an app

1. `Ui u;` and `u.start();` once. In every frame: `u.begin(canvas, w, h);` ... widgets ... `u.end();`.
2. Widgets are calls in the order of the screen from the top: `u.title("MY APP");`, `if u.button("START") { ... }`, `u.toggle("SOUND", @sound);`, `u.slider("SPEED", @speed, 0.0, 10.0);`.
3. Send the touches to it: in `game_touch(a, x, y, id)` call `u.touch(a, x, y);` (1 down, 2 move, 3 up). A button gives true one frame after the finger is lifted on it.
4. Columns: `u.cols(2); u.button("A"); u.button("B"); u.end_cols();`.
5. For a surface of any width: `u.fit(400.0);` makes the sizes for 400 dots and scales them.
6. Looks: `u.theme(3)` (light), `u.th.quality = 0` (flat and fast).
