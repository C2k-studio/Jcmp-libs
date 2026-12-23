# 6.17 A kernel: the frames of memory

For: someone new to the language. Subject: OS kernel. Assumes: lesson 7; a little of what an operating system does.
Next: [09-kernel-objects](09-kernel-objects.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Allocate 16 frames aligned to 16 and say where they are.

## Read

A kernel hands out memory in pages (here: frames, one bit for each). `<bitmap>` keeps one bit for each frame: `set_range(0, 8)` marks frames 0 to 7 as used by the kernel image; `alloc(4, 4)` finds the lowest free run of 4 frames that starts on a multiple of 4 (a buffer that a device needs aligned); `free_run` gives them back. The search is first fit from the lowest frame, so the same calls always give the same frames: you can test the logic here, in user space, before it is in a kernel.

Check the output by hand: frames 0 to 7 are used, so the first aligned run of 4 is at 8; the next single frame is 12; after the run at 8 is freed, a run of 2 goes back to 8; used = 8 + 2 + 1 = 11 of 64; free = 53; the biggest free run is 13 to 63 = 51.

## Show

```jex
#import <stdlib>
#import <bitmap>

void main() {
    Bitmap frames = Bitmap::make(64);
    frames.set_range(0, 8);
    i64 a = frames.alloc(4, 4);
    i64 b = frames.alloc(1, 1);
    frames.free_run(a, 4);
    i64 c = frames.alloc(2, 1);
    jout << a << " " << b << " " << c << " used " << frames.count_set() << " free " << frames.count_free() << " largest " << frames.largest_run() << "\n";
}
```

Run it: `jexcmp 08-kernel-frames.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
8 12 8 used 11 free 53 largest 51
```
