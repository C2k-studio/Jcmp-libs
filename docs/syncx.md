# `<syncx>` — what threads use to wait for each other: locks, semaphores, condition variables, barriers

Version 0.1.0 · source: [`libs/syncx.j`](../libs/syncx.j) · license MPL-2.0

## Install and use

```
jex install sync        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove sync         # take it away
```

In your program:

```
#import <syncx>
```

Build: `jexcmp program.jex -o program`

## What it is

The waiting tools of threads, on the atomic operations of the std library: a lock on a whole number, `RwLock` (many readers or one writer), `Semaphore`, `Condvar`, `Barrier` and `Once`. The std `Mutex` of `<cpu>` stays the plain lock; these are what it does not have.

## The first minute

```
#import <syncx>
i64 m = 0;
Syncx::lock(@m);  /* the work */  Syncx::unlock(@m);
Barrier b = Barrier::make(4);
bool last = b.wait();
```

## The calls you need

| call | what it does |
|---|---|
| `Syncx::lock(@m)` `try_lock` `unlock` | a lock on a number (0 is free) |
| `RwLock` `read_lock` `read_unlock` `write_lock` `write_unlock` | readers together or one writer; a waiting writer stops new readers |
| `Semaphore::make(n)` `acquire` `try_acquire` `release` `value` | n places |
| `Condvar` `wait(@m)` `notify_one` `notify_all` | wait for a change |
| `Barrier::make(n)` `wait()` | n threads wait for each other; the last gets true |
| `Once::make()` `first()` | true for the first caller only |

## Mistakes that people make

* Test the condition in a loop around `Condvar::wait`: a wake-up may come with no change.
* Nothing is fair; a thread that waits long may be passed.
* `RwLock`, `Semaphore`, `Condvar`, `Barrier` and `Once` hold arrays: pass them by pointer or keep them global, and call `free()` at the end.
* A lock is not re-entrant: taking it twice in one thread waits for ever.

## Memory

An array of a few numbers for each object.

## Cost

A waiting thread yields (a lock) or sleeps 1 ms between looks (the others).

## See also

`<atomicx>`, `<threadpool>`, `<tasks>`, the std `Mutex` and `Thread`.

## About (the header of the library)

```
sync 0.1.0 -- what threads use to wait for each other: a lock, a lock for many readers or one writer, a semaphore, a condition variable, a barrier, a run-once flag.   #import <syncx>   (license: MPL-2.0)
  using Syncx;   // the short form: then write the calls without Syncx::   (the full form Syncx::name(...) always works)
  i64 m = 0;   Syncx::lock(@m);   ... the work that one thread at a time may do ...   Syncx::unlock(@m);        // a lock is a whole number that is 0 when free: a global, or a place of an array both threads see
  RwLock rw = RwLock::make();   rw.read_lock();   rw.read_unlock();   rw.write_lock();   rw.write_unlock();      // many readers together, or one writer alone; a waiting writer stops new readers
  Semaphore s = Semaphore::make(3);   s.acquire();   s.release();   s.try_acquire();   s.value();                // at most 3 threads in a place
  Condvar cv = Condvar::make();   Syncx::lock(@m);  while !ready { cv.wait(@m); }  Syncx::unlock(@m);   cv.notify_one();   cv.notify_all();   // wait for a change: always test the condition again in a loop
  Barrier b = Barrier::make(4);   bool last = b.wait();                  // the threads wait until 4 have come; the last one gets true; the barrier can be used again
  Once o = Once::make();   if o.first() { ... the setup, once in the whole program ... }
All of them are built on the atomic operations of the std library: a thread that waits yields the processor (the lock) or sleeps 1 ms between looks (condition, semaphore, barrier). Nothing is fair: a thread that waits long
may be passed. The values are shared by copies of the struct (they are arrays), so a copy of an RwLock is the same lock. A Mutex of the std library (<cpu>) is the better lock when you only need a lock.
```

## Example

File `examples/syncx.jex`; build and run it:

```
jexcmp examples/syncx.jex -o sync && ./sync
```

```jex
// a lock, and a barrier: 4 threads count together, wait for each other, and one of them reports
#import <stdlib>
#import <cpu>
#import <atomicx>
#import <syncx>

i64[] shared;
Barrier bar;

void worker(void^ arg) {
    for i in 0..1000 {
        Syncx::lock(@shared[0]);
        shared[1] += 1;
        Syncx::unlock(@shared[0]);
    }
    if bar.wait() { jout << "all 4 threads are done counting: " << shared[1] << "\n"; }
}

fnv main() {
    shared = arr(2);
    shared.push(0);
    shared.push(0);
    bar = Barrier::make(4);
    Thread ts[4];
    for k in 0..4 { ts[k] = Thread::create(worker, (void^)k); }
    for k in 0..4 { ts[k].join(); }
    bar.free();
    shared.free();
}
```

Output:

```
all 4 threads are done counting: 4000
```
