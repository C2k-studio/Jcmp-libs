# A kernel: counters that two CPUs share

For: someone new to the language. Assumes: lesson 10; threads are the CPUs here.
Next: [12-kernel-locks](12-kernel-locks.md)

With two CPUs (here: two threads) a plain `count += 1` loses updates: both read the same value and both write the same result. The kernel's counters (a reference count, a ticks count, a free-frame count) must change in one step, and `<atomicx>` gives that: `Atomicx::inc(p)` adds 1 to the number that `p` points to as one indivisible step; `max` keeps the biggest value that any CPU offered; `cas(p, old, new)` writes `new` only if the number is still `old` (the base of every lock). Each thread adds 1000, so the total is 2000 whatever the order; the biggest offered value is 20 (thread 2 offers 2 * 10); `cas` finds 2000 and writes 0, so it answers true.

```jex
#import <stdlib>
#import <cpu>
#import <atomicx>

i64 cells[2];
i64^ total;

void work(void^ arg) {
    for i in 0..1000 { Atomicx::inc(total); }
    Atomicx::max(@total[1], (i64)arg * 10);
}

void main() {
    total = @cells[0];
    total[0] = 0;
    total[1] = 0;
    Thread a = Thread::create(work, (void^)1);
    Thread b = Thread::create(work, (void^)2);
    a.join();
    b.join();
    jout << "count " << Atomicx::load(total) << ", biggest offered " << Atomicx::load(@total[1]) << "\n";
    jout << "cas 2000 -> 0: " << Atomicx::cas(total, 2000, 0) << ", now " << Atomicx::load(total) << "\n";
}
```

Run it: `jexcmp 11-kernel-counters.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
count 2000, biggest offered 20
cas 2000 -> 0: true, now 0
```

**Try:** Replace `Atomicx::inc(total)` by `total[0] = total[0] + 1` and run it several times: what do you see?
