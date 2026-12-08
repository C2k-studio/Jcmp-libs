# `<os>` — the upper layer of a machine without an operating system (a #target program, docs/BARE.md): Console, Pool and Heap

Version 0.2.0 · source: [`libs/os.j`](../libs/os.j) · license MPL-2.0

## Install and use

```
jex install os        # fetch it (once)
jex list        # every library; a * marks the ones installed
jex remove os         # take it away
```

In your program:

```
#import <os>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
os 0.2.0 -- the upper layer of a machine without an operating system (a #target program, docs/BARE.md): Console, Pool and Heap.   #import <os>   using Console;

#target virt { entry 0x40000000; ram 0x40100000 1M; stack 64K; heap 256K; console 0x09000000; exit 0x09100000; }     (the #target line comes first in the file)
#import <os>
using Console;
fn main() {
line("hello");                                  // Console::line  (using Console; makes the name short)
i64^ a = (i64^)Heap::alloc(80);                 // zeroed, 16-byte aligned, or null; Heap::free(a) gives it back
Pool p;  p.init(TARGET_HEAP_START, 4096);       // blocks in a row, all given back at once (Pool::reset)
return 0;
}

These are services that you may use instead of jout and alloc: they ask nobody and call nothing, so they work even when the lower layer (os_write, os_map ...)
is not written yet, or in a program that must not use the runtime. Console writes to the console register of the target (nothing when there is none), Pool gives
blocks in a row from a range and takes them all back, Heap is alloc and free from a range of your own.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Console`

| call | gives | what it does |
|---|---|---|
| `Console::put(char c)` | `fnv` |  |
| `Console::get()` | `i64` | the next byte from the input line (waits until one comes); -1 when the target has no input line |
| `Console::print(char^ s)` | `fnv` |  |
| `Console::line(char^ s)` | `fnv` |  |
| `Console::num(i64 n)` | `fnv` | a whole number in decimal (a minus sign for a negative one) |
| `Console::unum(i64 n)` | `fnv` |  |
| `Console::hex(i64 v)` | `fnv` | the number in hexadecimal with 0x in front (the digits of the value only, 0x0 for 0) |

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
