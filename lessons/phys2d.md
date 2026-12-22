# Lesson: a character that falls and walks

1. Make a world: `TileMap w = TileMap::make(100, 40, 1);` and put solid tiles (`w.set(0, x, y, 1)`).
2. Make a body: `Body b = Body::make(50.0, 0.0, 8.0, 16.0);`.
3. Every frame: `b.vx = 120.0;` (from the keys), then `b.step(@w, 0, 16, 99, dt, 900.0);` (layer, tile size, the biggest solid number, seconds, gravity).
4. Jump: `b.jump(300.0);` (only when `b.on_ground`).
5. Follow it: `Camera c = Camera::make(320, 180); c.follow(b.x, b.y, 0.15);` and draw at `c.screen_x(wx)`.
6. Keep each step under one tile (16 dots): a small `dt` (1 / 60) and a limit on the speed.
