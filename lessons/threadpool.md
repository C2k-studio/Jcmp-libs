# Lesson: a few threads for many jobs

1. `#import <threadpool>`; `Threadpool p = Threadpool::make(4, 64);`.
2. `p.submit(job, (void^)arg);` for each job.
3. `p.wait();` until all have ended.
4. `p.close();` before the pool goes out of scope, then `p.free();`.
