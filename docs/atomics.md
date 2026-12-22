# `<atomics>` — the whole set of atomic operations on a whole number that threads share

Version 0.1.0 · source: [`libs/atomics.j`](../libs/atomics.j) · license MPL-2.0

## Install and use

```
jex install atomics        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove atomics         # take it away
```

In your program:

```
#import <atomics>
```

Build: `jexcmp program.jex -o program`

## What it is

Load, store, exchange, add, sub, inc, dec, and, or, xor, min, max and compare-and-swap on an `i64` that threads share, made from the three operations of the std `Atomic` (add, swap, cas).

## The first minute

```
#import <atomics>
i64 n;  i64^ p = @n;
Atomics::inc(p);   Atomics::max(p, 99);   bool ok = Atomics::cas(p, 99, 0);
```

## The calls you need

| call | gives |
|---|---|
| `load` `store` `exchange` | the value / nothing / the old value |
| `add` `sub` `inc` `dec` | the new value |
| `fetch_add` `fetch_sub` `fetch_and` `fetch_or` `fetch_xor` | the old value |
| `min` `max` | the old value; the number keeps the smaller / bigger |
| `cas(p, old, new)` | true when it was `old` |
| `flag_set(p)` | was it set already (a run-once flag, a spin lock) |

## Mistakes that people make

* The number must be shared memory (a global, or an array that outlives the threads), not a local of a function that returns.
* `add` gives the **new** value, `fetch_add` the **old** one.
* `and` `or` `xor` `min` `max` are loops of compare-and-swap: under a heavy fight they retry.

## Memory

None: every call works on a number you own.

## Cost

One atomic instruction for add, sub, load, store, exchange; a few for the loops. The tests run 4 threads x 5000 steps of each.

## See also

`<threadpool>`, `<jobs>`, `<tasks>`, the std `Atomic` and `Mutex`.

## About (the header of the library)

```
atomics 0.1.0 -- the whole set of atomic operations on a whole number that threads share: load, store, add, sub, inc, dec, and, or, xor, min, max, exchange, compare and swap.   #import <atomics>   (license: MPL-2.0)
  using Atomics;   // the short form: then write the calls without Atomics::   (the full form Atomics::name(...) always works)
  i64 count = 0;   i64^ p = @count;                         // the number is shared (a global, or memory from Mem::alloc); every call takes its address
  Atomics::inc(p);   Atomics::add(p, 5);   i64 now = Atomics::load(p);   Atomics::store(p, 0);
  i64 before = Atomics::fetch_or(p, 4);   bool done = Atomics::cas(p, 7, 8);    // fetch_* give the value it had before; cas is true when it was 7 and is 8 now
  Atomics::max(p, 99);   Atomics::min(p, 3);                // keep the biggest / smallest value that any thread offered
The std library has Atomic::add (fetch and add), swap and cas; the others are made from them (and, or, xor, min, max by a loop of compare and swap, which retries when another thread changed the number first).
Every call is one atomic read-modify-write (or a few retries under a fight); there is no memory order to choose: they are all sequentially consistent, as the instructions of the std library are.
```

## Example

File `examples/atomics.jex`; build and run it:

```
jexcmp examples/atomics.jex -o atomics && ./atomics
```

```jex
// a number that threads share: every operation is atomic
#import <stdlib>
#import <cpu>
#import <atomics>

i64 cells[2];
i64^ total;
void work(void^ arg) {
    for i in 0..1000 { Atomics::inc(total); }
    Atomics::max(@total[1], (i64)arg * 10);
}

fnv main() {
    total = @cells[0];
    total[0] = 0;
    total[1] = 0;
    Thread a = Thread::create(work, (void^)1);
    Thread b = Thread::create(work, (void^)2);
    a.join();
    b.join();
    jout << "count " << Atomics::load(total) << ", biggest offered " << Atomics::load(@total[1]) << "\n";
    jout << "cas 2000 -> 0: " << Atomics::cas(total, 2000, 0) << ", now " << Atomics::load(total) << "\n";
}
```

Output:

```
count 2000, biggest offered 20
cas 2000 -> 0: true, now 0
```
