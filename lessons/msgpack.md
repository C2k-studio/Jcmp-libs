# Lesson: a compact message

1. `w.map(2)` and write the keys and values.
2. `String b = w.take();` and print `Msgpack::hex(b)`.
3. Read it with `r.map_len()`, `r.str()`, `r.integer()`.
4. `Msgpack::show(b)` shows what is inside.
