# Lesson: a number that threads share

1. `#import <atomicx>`; keep the number in a global or a shared array.
2. `Atomicx::inc(@n)`, `Atomicx::add(@n, 5)`, `Atomicx::load(@n)`.
3. Keep the biggest value any thread saw: `Atomicx::max(@n, v)`.
4. A flag that only one thread wins: `if !Atomicx::flag_set(@f) { ... }`.
