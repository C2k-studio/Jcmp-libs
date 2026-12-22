# Lesson: draw many sprites in order

1. Put the sprites in an atlas: `Atlas a = Atlas::make(256, 256); int id = a.add(sprite);`.
2. `SpriteBatch b = SpriteBatch::make(a);`
3. Each frame: `b.add(id, x, y, layer);` for every sprite.
4. `b.flush(game);` draws layer by layer and empties the batch.
