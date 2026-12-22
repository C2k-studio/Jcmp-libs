# Lesson: many small blocks of one size

1. `#import <slab>`; `Slab s = Slab::make(3, 100);`.
2. `i64 id = s.take();` (-1 when full), `i64^ b = s.ptr(id);`.
3. `s.give(id);` when done; a second give is refused.
