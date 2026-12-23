# `<bitmap>` — a bit map for kernel authors: page frames or ids, with aligned runs, first fit

Version 0.1.0 · source: [`libs/bitmap.j`](../libs/bitmap.j) · license MPL-2.0

## Install and use

```
jex install bitmap        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove bitmap         # take it away
```

In your program:

```
#import <bitmap>
```

Build: `jexcmp program.jex -o program`

## What it is

One bit for each page frame, block or id: set, clear, test, find a free run of a size and an alignment (first fit, lowest address), count, largest free run. It is the logic of a physical memory allocator, written so that it can be tested in user space (against a model in Python) before it is copied into bare-metal code.

## The first minute

```
#import <bitmap>
Bitmap frames = Bitmap::make(32768);
frames.set_range(0, 256);
i64 f = frames.alloc(4, 4);   // 4 frames, the first on a multiple of 4
frames.free_run(f, 4);
```

## The calls you need

| call | what it does |
|---|---|
| `Bitmap::make(n)` | n bits, all free (0) |
| `set(i)` `clear(i)` `test(i)` `set_range(start, n)` `free_run(start, n)` | the bits |
| `alloc(count, align)` | a free run set and its first index, or -1 |
| `first_clear(from)` | the first free bit, skipping full words |
| `count_set()` `count_free()` `largest_run()` | the state |

## Mistakes that people make

* An index outside the map: `test` says "in use", `set` and `clear` do nothing: a bug in the caller shows as a failed alloc, not a crash.
* `alloc` sets the bits: do not set them again.
* First fit from the lowest index: after many frees the map is fragmented; check `largest_run` before a big request.
* Free the bitmap at the end (it is a user-space copy of the kernel logic).

## Memory

n / 64 numbers of 8 bytes.

## Cost

`alloc` and `largest_run` walk the bits; fine for a test and for thousands of frames, a kernel would keep a hint of the first free word.

## See also

`<slab>`, `<pool>`, `<heap>`, `<elf>`, `<os>`.

## About (the header of the library)

```
bitmap 0.1.0 -- a bit map for the author of a kernel: one bit for each page frame (or block, or id): set, clear, test, find a free run of a size and an alignment (first fit, lowest address), count, largest free run.   #import <bitmap>   (license: MPL-2.0)
  using Bitmap;   // the short form: then write the calls without Bitmap::   (the full form Bitmap::name(...) always works)
  Bitmap frames = Bitmap::make(32768);                 // 32768 frames of 4 KB = 128 MB; every bit is 0 (free)
  frames.set_range(0, 256);                            // the kernel image and the tables are in use
  i64 f = frames.alloc(4, 4);                          // 4 frames in a row, the first on a multiple of 4 (a DMA buffer of 16 KB aligned): the number of the first, or -1 when there is no such run; the bits are set
  frames.free_run(f, 4);                               // give them back
  frames.test(f)   frames.count_set()   frames.count_free()   frames.largest_run()   frames.first_clear(from)   frames.set(i)   frames.clear(i)
The bits are kept 64 in a number; an index outside 0 .. n - 1 is refused (test says true, set / clear do nothing, a run that does not fit is not allocated). The search is first fit from the lowest index: the same
calls always give the same frames, which is what a kernel test wants. free_run of bits that are not set is allowed (they stay clear); alloc of 0 frames gives -1.
For a kernel: copy the idea (bits in an array of u64, a `first_clear` that skips full words) into the bare-metal code; this library runs in user space so that the logic can be tested before it is in the kernel.
```

## Example

File `examples/bitmap.jex`; build and run it:

```
jexcmp examples/bitmap.jex -o bitmap && ./bitmap
```

```jex
// the page frames of a small machine: the kernel takes some, a driver asks for an aligned run, frees it, asks again
#import <stdlib>
#import <bitmap>

fnv main() {
    Bitmap frames = Bitmap::make(1024);
    frames.set_range(0, 16);
    i64 dma = frames.alloc(4, 4);
    jout << "a DMA buffer of 4 frames, aligned: frame " << dma << "\n";
    i64 one = frames.alloc(1, 1);
    jout << "one frame: " << one << ", in use " << frames.count_set() << ", largest free run " << frames.largest_run() << "\n";
    frames.free_run(dma, 4);
    jout << "after the free the same request gives frame " << frames.alloc(4, 4) << "\n";
    frames.free();
}
```

Output:

```
a DMA buffer of 4 frames, aligned: frame 16
one frame: 20, in use 21, largest free run 1003
after the free the same request gives frame 16
```
