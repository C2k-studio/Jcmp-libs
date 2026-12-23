# `<cpuinfo>` — what CPU the program runs on

Version 0.1.1 · source: [`libs/cpuinfo.j`](../libs/cpuinfo.j) · license MPL-2.0

## Install and use

```
jex install cpuinfo        # fetch it (once)
jex list             # every library; a * marks the ones installed
jex remove cpuinfo         # take it away
```

In your program:

```
#import <cpuinfo>
```

Build: `jexcmp program.jex -o program`

Reads `/proc/cpuinfo` (Linux, WSL, Android) into a struct: the architecture, the vendor, the model, the number of processors, the features, and for ARM the core numbers with a name for the common cores. `Cpuinfo::parse(text)` works on any text, so it can be tested anywhere.

## About (the header of the library)

```
cpuinfo 0.1.1 -- what CPU the program runs on, from /proc/cpuinfo (Linux, WSL, Android).   #import <cpuinfo>   (license: MPL-2.0)
using Cpuinfo;   // the short form: then write the calls without Cpuinfo::   (the full form Cpuinfo::name(...) always works)
needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
Cpuinfo c = Cpuinfo::read();            // c.ok false: the file could not be read or had no processor line
Cpuinfo c = Cpuinfo::parse(text);
c.arch ("x86_64", "aarch64" or ""), c.vendor, c.model, c.cores, c.features, c.implementer, c.part
Cpuinfo::has(@c, "avx2")      Cpuinfo::arm_name(0x41, 0xd05)   // "Cortex-A55"
arch is a guess from the text: x86_64 when the flags have "lm", aarch64 when "CPU architecture" is 8.
Only the first processor's values are kept (on a phone with two kinds of cores, only the first kind). Other lines, "Serial" too, are not kept.
The ARM codes are those of https://github.com/torvalds/linux/blob/master/arch/arm64/include/asm/cputype.h ; anything else is "unknown".
```

## Example

File `examples/cpuinfo.jex`; build and run it:

```
jexcmp examples/cpuinfo.jex -o cpuinfo && ./cpuinfo
```

```jex
// what am I running on?
#import <stdlib>
#import <cpuinfo>

fnv main() {
    Cpuinfo c = Cpuinfo::read();
    if !c.ok { jout << "could not read /proc/cpuinfo\n"; return; }
    jout << "arch:   " << c.arch << "\n";
    jout << "vendor: " << c.vendor << "\n";
    jout << "model:  " << c.model << "\n";
    jout << "cores:  " << c.cores << "\n";
    jout << "avx2:   " << Cpuinfo::has(@c, "avx2") << "\n";
}
```

What it prints:

```
arch:   aarch64
vendor: ARM
model:  AArch64 Processor rev 0 (aarch64)
cores:  8
avx2:   false
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Cpuinfo`

| field | type | what it is |
|---|---|---|
| `ok` | `bool` |  |
| `arch` | `String` |  |
| `vendor` | `String` |  |
| `model` | `String` |  |
| `cores` | `i64` |  |
| `features` | `String[]` |  |
| `implementer` | `i64` |  |
| `part` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `Cpuinfo::parse(String text)` | `Cpuinfo` |  |
| `Cpuinfo::read()` | `Cpuinfo` |  |
| `Cpuinfo::has(Cpuinfo info, String feature)` | `bool` |  |
| `Cpuinfo::arm_name(i64 implementer, i64 part)` | `String` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `cpuinfo_number(String s)` | `i64` | "0xd05" or "65" to a number |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
