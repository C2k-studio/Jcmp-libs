# `<slab>` — memory in blocks of one size: take a block, give it back, take it again

Version 0.1.0 · source: [`libs/slab.j`](../libs/slab.j) · license MPL-2.0

## Install and use

```
jex install slab        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove slab         # take it away
```

In your program:

```
#import <slab>
```

Build: `jexcmp program.jex -o program`

## What it is

Memory in blocks of one size, all made at once: `take` gives the number of a free block, `give` takes it back. No search and no gap; a wrong give (twice, never taken, out of range) is found and refused.

## The first minute

```
#import <slab>
Slab s = Slab::make(3, 100);
i64 id = s.take();
i64^ b = s.ptr(id);   b[0] = 7;
s.give(id);
```

## The calls you need

| call | what it does |
|---|---|
| `Slab::make(words, count)` | the blocks (words of 8 bytes each) |
| `s.take()` | a block number, zeroed; -1 when all are in use |
| `s.give(id)` | true; false when the block is not in use |
| `s.ptr(id)` | the block as numbers (panic when not in use) |
| `s.used()` `s.left()` `s.capacity()` `s.in_use(id)` `s.reset()` | the state |

## Mistakes that people make

* Use of a block after `give`: `ptr` stops the program for a block that is not in use, but a pointer you kept is not checked.
* The pointer is good only while the `Slab` lives.
* Not safe for several threads: guard it with a Mutex.

## Memory

`words * count` numbers of 8 bytes, plus two lists of `count` numbers.

## Cost

`take` zeroes the block (`words` stores) and pops a stack; `give` pushes. Nothing searches.

## See also

`<pool>` (a range of addresses, all given back at once), `<heap>` (any size, free one at a time), the std `Arena`.

## About (the header of the library)

```
slab 0.1.0 -- memory in blocks of one size: take a block, give it back, take it again; no search, no gap, a wrong give is found.   #import <slab>   (license: MPL-2.0)
  using Slab;   // the short form: then write the calls without Slab::   (the full form Slab::name(...) always works)
  Slab s = Slab::make(3, 100);            // 100 blocks of 3 numbers (8 bytes each); all the memory is made at once and belongs to the Slab
  i64 id = s.take();                      // the number of a free block (0 .. 99), or -1 when all are in use; the block is zeroed
  i64^ b = s.ptr(id);   b[0] = 7;   b[2] = 9;                  // the block as numbers: b[0] .. b[2]  (the address is good until the Slab is freed)
  bool ok = s.give(id);                   // false (and nothing changes) when id is not in use: a block that was given twice, or never taken, or a number outside 0 .. 99
  s.used();   s.left();   s.capacity();
The free blocks are a stack: the block that was given last is taken first (the same order every time: 0, 1, 2 ... at the start). Every call costs a few instructions and never allocates.
A Slab is not safe for several threads at once (guard it with a Mutex or use one for each thread). A mistake of the caller (a block size under 1, a count under 1) stops the program with a message.
```

## Example

File `examples/slab.jex`; build and run it:

```
jexcmp examples/slab.jex -o slab && ./slab
```

```jex
// blocks of one size from one piece of memory: take, use, give back
#import <stdlib>
#import <slab>

fnv main() {
    Slab s = Slab::make(3, 4);
    i64 a = s.take();
    i64 b = s.take();
    i64^ pa = s.ptr(a);
    pa[0] = 7;
    pa[2] = 9;
    jout << "blocks " << a << " and " << b << ", used " << s.used() << ", left " << s.left() << "\n";
    jout << "give " << a << ": " << s.give(a) << ", give it again: " << s.give(a) << "\n";
    i64 c = s.take();
    i64^ pc = s.ptr(c);
    jout << "the next block is " << c << " (the one given last), zeroed: " << pc[0] << "\n";
}
```

Output:

```
blocks 0 and 1, used 2, left 2
give 0: true, give it again: false
the next block is 0 (the one given last), zeroed: 0
```
