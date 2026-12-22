# Lesson: a repeatable dice

1. `Rng r = Rng::make(42);`
2. `r.range(1, 7)` is a die.
3. The same seed gives the same game: use it in tests.
