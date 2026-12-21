# `<console>` — text on the console of a machine without an OS (a #target with a console line: a byte register of a UART)

Version 0.1.1 · source: [`libs/console.j`](../libs/console.j) · license MPL-2.0

## Install and use

```
jex install console        # fetch it (once)
jex list             # every library; a * marks the ones installed
jex remove console         # take it away
```

In your program:

```
#import <console>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
console 0.1.1 -- text on the console of a machine without an OS (a #target with a console line: a byte register of a UART).   #import <console>
using Console;   // the short form: then write the calls without Console::   (the full form Console::name(...) always works)

#target virt { entry 0x40000000; ram 0x40100000 1M; console 0x09000000; exit 0x09100000; }     (the #target line comes first in the file)
#import <console>
int main() { Console::line("hello"); Console::num(42); Console::put(10); Console::hex(255); return 0; }

Nothing here calls an operating system: every character is one write to the register at TARGET_CONSOLE.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Console`

| call | gives | what it does |
|---|---|---|
| `Console::put(char c)` | `fnv` |  |
| `Console::print(char^ s)` | `fnv` |  |
| `Console::line(char^ s)` | `fnv` |  |
| `Console::num(i64 n)` | `fnv` | a whole number in decimal (a minus sign for a negative one) |
| `Console::unum(i64 n)` | `fnv` |  |
| `Console::hex(i64 v)` | `fnv` | the number in hexadecimal with 0x in front (the digits of the value only, 0x0 for 0) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
