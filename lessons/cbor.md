# Lesson: a binary message

1. Write a map with `w.map(2)` and its keys and values.
2. `String b = w.take();` and print `Cbor::hex(b)`.
3. Read it back with `r.map_len()`, `r.text()`, `r.integer()`.
4. `Cbor::diag(b)` shows what is inside.
