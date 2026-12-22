# Lesson: errors that say where

1. `#import <errctx>`.
2. When a call fails: `Error e = Errctx::wrap(@inner, "loading the world");` and pass `e` up.
3. At the top print `e.message`: it has the whole way.
4. For a retry loop wait `Errctx::backoff_ms(attempt, 100, 5000)` ms between tries.
