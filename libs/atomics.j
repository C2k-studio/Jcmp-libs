// atomics 0.1.0 -- the whole set of atomic operations on a whole number that threads share: load, store, add, sub, inc, dec, and, or, xor, min, max, exchange, compare and swap.   #import <atomics>   (license: MPL-2.0)
//   using Atomics;   // the short form: then write the calls without Atomics::   (the full form Atomics::name(...) always works)
//   i64 count = 0;   i64^ p = @count;                         // the number is shared (a global, or memory from Mem::alloc); every call takes its address
//   Atomics::inc(p);   Atomics::add(p, 5);   i64 now = Atomics::load(p);   Atomics::store(p, 0);
//   i64 before = Atomics::fetch_or(p, 4);   bool done = Atomics::cas(p, 7, 8);    // fetch_* give the value it had before; cas is true when it was 7 and is 8 now
//   Atomics::max(p, 99);   Atomics::min(p, 3);                // keep the biggest / smallest value that any thread offered
// The std library has Atomic::add (fetch and add), swap and cas; the others are made from them (and, or, xor, min, max by a loop of compare and swap, which retries when another thread changed the number first).
// Every call is one atomic read-modify-write (or a few retries under a fight); there is no memory order to choose: they are all sequentially consistent, as the instructions of the std library are.
#import <stdlib>
#import <cpu>

struct Atomics {
    // the value now
    static i64 load(i64^ p) { return Atomic::add(p, 0); }
    static void store(i64^ p, i64 v) { Atomic::swap(p, v); }
    // the value it had before
    static i64 exchange(i64^ p, i64 v) { return Atomic::swap(p, v); }
    static i64 fetch_add(i64^ p, i64 v) { return Atomic::add(p, v); }
    static i64 fetch_sub(i64^ p, i64 v) { return Atomic::add(p, 0 - v); }
    // the value it has now
    static i64 add(i64^ p, i64 v) { return Atomic::add(p, v) + v; }
    static i64 sub(i64^ p, i64 v) { return Atomic::add(p, 0 - v) - v; }
    static i64 inc(i64^ p) { return Atomic::add(p, 1) + 1; }
    static i64 dec(i64^ p) { return Atomic::add(p, 0 - 1) - 1; }

    // true when the number was `old` and is `nw` now
    static bool cas(i64^ p, i64 old, i64 nw) { return Atomic::cas(p, old, nw) == old; }

    static i64 fetch_and(i64^ p, i64 v) {
        i64 old = Atomics::load(p);
        while true {
            i64 seen = Atomic::cas(p, old, old & v);
            if seen == old { return old; }
            old = seen;
        }
        return old;
    }
    static i64 fetch_or(i64^ p, i64 v) {
        i64 old = Atomics::load(p);
        while true {
            i64 seen = Atomic::cas(p, old, old | v);
            if seen == old { return old; }
            old = seen;
        }
        return old;
    }
    static i64 fetch_xor(i64^ p, i64 v) {
        i64 old = Atomics::load(p);
        while true {
            i64 seen = Atomic::cas(p, old, old xor v);
            if seen == old { return old; }
            old = seen;
        }
        return old;
    }
    // the new value is the bigger / the smaller of the old one and v; the result is the value it had before
    static i64 max(i64^ p, i64 v) {
        i64 old = Atomics::load(p);
        while old < v {
            i64 seen = Atomic::cas(p, old, v);
            if seen == old { return old; }
            old = seen;
        }
        return old;
    }
    static i64 min(i64^ p, i64 v) {
        i64 old = Atomics::load(p);
        while old > v {
            i64 seen = Atomic::cas(p, old, v);
            if seen == old { return old; }
            old = seen;
        }
        return old;
    }

    // a flag: set it and know whether it was set already (a simple "run once" or a spin lock: while Atomics::flag_set(p) { Thread::yield(); } ... Atomics::store(p, 0);)
    static bool flag_set(i64^ p) { return Atomic::swap(p, 1) != 0; }
}
