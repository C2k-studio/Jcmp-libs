# Lesson: a number that threads share

1. `#import <atomics>`; keep the number in a global or a shared array.
2. `Atomics::inc(@n)`, `Atomics::add(@n, 5)`, `Atomics::load(@n)`.
3. Keep the biggest value any thread saw: `Atomics::max(@n, v)`.
4. A flag that only one thread wins: `if !Atomics::flag_set(@f) { ... }`.
