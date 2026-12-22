# Lesson: memory without an OS

1. In a `#target` program: `i64^ a = (i64^)Heap::alloc(80);`
2. Test for null.
3. `Heap::free(a);` when done.
