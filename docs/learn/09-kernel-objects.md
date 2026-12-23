# 6.19 A kernel: objects of one size

For: someone new to the language. Subject: OS kernel. Assumes: lesson 8.
Next: [10-kernel-image](10-kernel-image.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Make a slab of 1 block and take twice: what does the second `take` give?

## Read

A kernel creates and destroys many small objects of the same size (tasks, files, timers). `<slab>` makes all the memory at once and hands blocks out with `take()` and back with `give()`: no search, no gap, and a block that is given twice is found (`give` answers `false`). The block that was given last is taken first, and a taken block is zeroed (so `q[0]` is 0 although `p[0]` was 11).

## Show

```jex
#import <stdlib>
#import <slab>

void main() {
    Slab tasks = Slab::make(2, 3);
    i64 t1 = tasks.take();
    i64 t2 = tasks.take();
    i64^ p = tasks.ptr(t1);
    p[0] = 11;
    p[1] = 22;
    tasks.give(t1);
    i64 t3 = tasks.take();
    i64^ q = tasks.ptr(t3);
    jout << t1 << " " << t2 << " " << t3 << " " << q[0] << " " << tasks.used() << " " << tasks.left() << "\n";
    bool once = tasks.give(t3);
    bool twice = tasks.give(t3);
    jout << once << " " << twice << "\n";
    tasks.free();
}
```

Run it: `jexcmp 09-kernel-objects.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
0 1 0 0 2 1
true false
```
