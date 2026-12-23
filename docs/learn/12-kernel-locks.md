# 6.22 A kernel: a lock and a one-time setup

For: someone new to the language. Subject: OS kernel. Assumes: lesson 11.
Next: [13-kernel-hardware](13-kernel-hardware.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Take the lock out of `work` and run it several times: what is the total?

## Read

When a change is bigger than one number (a list, a table), a counter is not enough: a lock lets one CPU at a time into the place. `<syncx>` makes a lock of a whole number that is 0 when free: `Syncx::lock(@lock)` waits until it can take it, `Syncx::unlock(@lock)` gives it back. Here two threads add 1000 times each to a plain `shared` number inside the lock, so the total is exactly 2000. `Once` runs a setup once in the whole program: `once.first()` is true for the first caller only, so the setup ran 1 time although both threads asked. (Real kernel code uses the same idea with the instructions of the machine; this library lets you test the logic in user space first.)

## Show

```jex
#import <stdlib>
#import <cpu>
#import <syncx>

i64 lock;
i64 shared;
i64 setups;
Once once;

void work(void^ arg) {
    if once.first() { setups += 1; }
    for i in 0..1000 {
        Syncx::lock(@lock);
        shared += 1;
        Syncx::unlock(@lock);
    }
}

void main() {
    once = Once::make();
    Thread a = Thread::create(work, (void^)1);
    Thread b = Thread::create(work, (void^)2);
    a.join();
    b.join();
    jout << "total " << shared << ", setup ran " << setups << " time\n";
}
```

Run it: `jexcmp 12-kernel-locks.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
total 2000, setup ran 1 time
```
