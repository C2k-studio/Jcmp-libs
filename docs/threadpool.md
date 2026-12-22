# `<threadpool>` — a few threads that stay alive and take jobs one after the other from a queue

Version 0.1.0 · source: [`libs/threadpool.j`](../libs/threadpool.j) · license MPL-2.0

## Install and use

```
jex install threadpool        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove threadpool         # take it away
```

In your program:

```
#import <threadpool>
```

Build: `jexcmp program.jex -o program`

## What it is

A pool of worker threads and a queue of jobs (a function and one argument), for work that keeps coming. `submit` puts a job in; `wait` returns when all have ended; `close` ends the threads.

## The first minute

```
#import <threadpool>
Threadpool p = Threadpool::make(4, 64);
p.submit(job, (void^)7);
p.wait();
p.close();
```

## The calls you need

| call | what it does |
|---|---|
| `Threadpool::make(threads, capacity)` | the pool (1..64 threads) |
| `p.submit(f, arg)` | true when taken; waits while the queue is full; false after `close` |
| `p.pending()` | jobs waiting or running |
| `p.wait()` | until every submitted job has ended |
| `p.close()` | the waiting jobs are done, the threads are joined |

## Mistakes that people make

* Call `close()` before the pool goes out of scope: the threads must end first (`free` only gives the memory back).
* A job must not throw out of its function; shared data needs `<atomics>` or a Mutex.
* Jobs run in the order submitted, but several run at once: do not rely on their end order.

## Memory

The queue is `capacity * 2 + 8` numbers of 8 bytes, plus the threads.

## Cost

An idle thread sleeps 1 ms between looks at the queue; a job costs one lock of a few instructions.

## See also

`<jobs>` (do n jobs now), `<tasks>` (one function on a thread, a Channel), `<atomics>`.

## About (the header of the library)

```
threadpool 0.1.0 -- a few threads that stay alive and take jobs one after the other from a queue, so that a program does not start a thread for every job.   #import <threadpool>   (license: MPL-2.0)
  using Threadpool;   // the short form: then write the calls without Threadpool::   (the full form Threadpool::name(...) always works)
  void job(void^ arg) { i64 n = (i64)arg; ... }                // a job is a function of one argument (a number, or the address of your data)
  Threadpool p = Threadpool::make(4, 64);                      // 4 threads, room for 64 waiting jobs
  p.submit(job, (void^)7);                                     // true when the job was taken; it waits (the caller yields) while the queue is full; false after close()
  p.wait();                                                    // returns when every job that was submitted has ended
  p.close();                                                   // the jobs that are waiting are still done, then the threads end and are joined; the pool cannot be used again
Jobs run in the order they were submitted, on whichever thread is free (a job that takes long does not hold the others). A job must not throw out of its function (catch inside); jobs share memory:
guard shared data with <atomics> or a Mutex. `Jobs::run` (the library jobs) is the better tool for "do n jobs now and be done"; this one is for work that keeps coming (a server, a loader).
The queue is a ring of `capacity` places guarded by a spin lock (a short hold); an idle thread sleeps 1 ms between looks at the queue. At most 64 threads.
```

## Example

File `examples/threadpool.jex`; build and run it:

```
jexcmp examples/threadpool.jex -o threadpool && ./threadpool
```

```jex
// four threads that stay alive and take jobs from a queue
#import <stdlib>
#import <cpu>
#import <atomics>
#import <threadpool>

i64 cell;
i64^ sum;
void add_job(void^ arg) { Atomics::add(sum, (i64)arg); }

fnv main() {
    sum = @cell;
    sum[0] = 0;
    Threadpool p = Threadpool::make(4, 64);
    for i in 1..101 { p.submit(add_job, (void^)i); }
    p.wait();
    jout << "the sum of 1 .. 100 is " << sum[0] << ", pending " << p.pending() << "\n";
    p.close();
    bool taken = p.submit(add_job, (void^)1);
    jout << "after close a job is taken: " << taken << "\n";
}
```

Output:

```
the sum of 1 .. 100 is 5050, pending 0
after close a job is taken: false
```
