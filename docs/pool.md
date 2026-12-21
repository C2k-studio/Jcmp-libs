# `<pool>` — memory without an OS: blocks taken in a row from a range of addresses, all given back at once (no free of one block)

Version 0.1.1 · source: [`libs/pool.j`](../libs/pool.j) · license MPL-2.0

## Install and use

```
jex install pool        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove pool         # take it away
```

In your program:

```
#import <pool>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
pool 0.1.1 -- memory without an OS: blocks taken in a row from a range of addresses, all given back at once (no free of one block).   #import <pool>
using Pool;   // the short form: then write the calls without Pool::   (the full form Pool::name(...) always works)

#target virt { entry 0x40000000; ram 0x40100000 1M; stack 64K; heap 256K; }
#import <pool>
int main() {
Pool p;
p.init(TARGET_HEAP_START, TARGET_HEAP_SIZE);        // the range that the heap line of the target keeps
int^ a = (int^)p.take(40);                           // 8-byte aligned, zeroed, or null when the pool is full
p.reset();                                           // everything is free again
return 0;
}

Same use as Arena (the core library) but over a range that you give: it asks nobody for memory.
```

## Example

File `examples/pool.jex`; build and run it:

```
jexcmp examples/pool.jex -o pool && ./pool
```

```jex
// take blocks from a range, then give all back at once (here the range is a global array, so it runs on a PC)
#import <stdlib>
#import <pool>

i64 room[64];

fnv main() {
    Pool p;
    p.init((i64)@room[0], 512);
    i64^ a = (i64^)p.take(40);
    i64^ b = (i64^)p.take(3);
    a[0] = 11;
    b[0] = 22;
    jout << "values: " << a[0] << " " << b[0] << "\n";
    jout << "left:   " << p.left() << "\n";
    void^ big = p.take(1000);
    if big == null { jout << "too big: null\n"; }
    p.reset();
    jout << "after reset: " << p.left() << "\n";
}
```

What it prints:

```
values: 11 22
left:   464
too big: null
after reset: 512
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Pool`

| field | type | what it is |
|---|---|---|
| `base` | `i64` |  |
| `size` | `i64` |  |
| `used` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `x.init(i64 start, i64 bytes)` | `fnv` |  |
| `x.take(i64 bytes)` | `void^` |  |
| `x.reset()` | `fnv` |  |
| `x.left()` | `i64` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
