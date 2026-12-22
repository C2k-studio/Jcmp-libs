# `<heap>` — alloc and free on a machine without an OS: blocks of any size from the heap range of a #target, and free one at a time (first fit, neighbours are joined)

Version 0.1.1 · source: [`libs/heap.j`](../libs/heap.j) · license MPL-2.0

## Install and use

```
jex install heap        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove heap         # take it away
```

In your program:

```
#import <heap>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
heap 0.1.1 -- alloc and free on a machine without an OS: blocks of any size from the heap range of a #target, and free one at a time (first fit, neighbours are joined).   #import <heap>
using Heap;   // the short form: then write the calls without Heap::   (the full form Heap::name(...) always works)

#target virt { entry 0x40000000; ram 0x40100000 1M; stack 64K; heap 0.1.0K; }
#import <heap>
fn main() {
i64^ a = (i64^)Heap::alloc(80);          // zeroed, 16-byte aligned, or null when nothing fits
Heap::free((void^)a);
return 0;
}

It asks nobody for memory and calls nothing: the first alloc takes the range of the heap line of the target (TARGET_HEAP_START, TARGET_HEAP_SIZE); Heap::init(start, bytes) takes another.
A block has a header of 16 bytes in front of it (its size and whether it is used). <pool> is smaller and faster when everything is given back at once.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Heap`

| call | gives | what it does |
|---|---|---|
| `Heap::init(i64 start, i64 bytes)` | `fnv` |  |
| `Heap::ensure()` | `fnv` |  |
| `Heap::alloc(i64 n)` | `void^` |  |
| `Heap::free(void^ p)` | `fnv` |  |
| `Heap::left()` | `i64` | the bytes that can still be taken, in all the free blocks together |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Alloc and free on a machine without an OS: blocks of any size from the heap range of a `#target`, freed one at a time (first fit, neighbours are joined).

## The first minute

```
#import <heap>
i64^ a = (i64^)Heap::alloc(80);
Heap::free(a);
```

## The calls you need

| call | gives |
|---|---|
| `Heap::alloc(n)` | a zeroed block, 16-byte aligned, or null |
| `Heap::free(p)` | gives it back |
| `Heap::left()` | bytes still free |

## Mistakes that people make

* Only for a `#target` program (see `docs/BARE.md`); a normal program uses the runtime allocator.
* Always test for null.
* A block freed twice is a mistake of the caller.

## Memory

The heap range of the target.

## Cost

First fit: a search of the free list.
