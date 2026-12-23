# Lesson: threads that wait for each other

1. `#import <syncx>`; a lock is a number: `i64 m = 0; Syncx::lock(@m); ... Syncx::unlock(@m);`.
2. Many readers, rare writers: `RwLock`.
3. A limit of n at once: `Semaphore::make(n)` with `acquire` / `release`.
4. Wait for a change: `while !ready { cv.wait(@m); }`.
5. Start together: `Barrier::make(n)` and `b.wait()`.
