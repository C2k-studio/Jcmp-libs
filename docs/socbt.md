# `<socbt>` — the Bluetooth devices around you: a scan with the name, the address and the strength, and pair / unpair

Version 0.1.0 · source: [`libs/socbt.j`](../libs/socbt.j) · license MPL-2.0

## Install and use

```
jex install socbt exapi        # fetch it (once)
jex list                 # every library; a * marks the ones installed
jex remove socbt         # take it away
```

In your program:

```
#import <exapi>
#import <socbt>
```

Build: `jexcmp program.jex -o program`

It uses: [`<exapi>`](exapi.md) (installed with the same command above).

## About (the header of the library)

```
socbt 0.1.0 -- the Bluetooth devices around you: a scan with the name, the address and the strength, and pair / unpair.   #import <socbt>   (license: MPL-2.0)
using Socbt;   // the short form: then write the calls without Socbt::   (the full form Socbt::name(...) always works)
Socbt b = Socbt::scan();
if !b.ok() { jout << b.why() << "\n"; }
for i in 0..b.count() { jout << b.name(i) << "  " << b.address(i) << "  " << b.dbm(i) << " dBm  " << b.state(i) << "\n"; }
String answer = Socbt::pair("AA:BB:CC:00:11:22");        // the answer of the system in words
It works inside the app cmf (the app has the Bluetooth permission of the phone) and on Linux where bluetoothctl is (BlueZ; it lists the devices that the system knows: the
strength is 0 there). When none works, ok() is false and why() says in words what is needed. The reading of the answers is its own function (parse_app, parse_bluetoothctl)
so that it is tested without a radio. The name of a device may be ""; the state is the word of the system (paired, bonded, new ...).
```

## Example

File `examples/socbt.jex`; build and run it:

```
jexcmp examples/socbt.jex -o socbt && ./socbt
```

```jex
// the Bluetooth devices around: the name, the address, the strength and the state of each (inside the app cmf, or on Linux with bluetoothctl)
#import <stdlib>
#import <socbt>
using Socbt;

fnv main() {
    Socbt b = scan();
    if !b.ok() { jout << b.why() << "\n"; return; }
    for i in 0..b.count() { jout << b.name(i) << "  " << b.address(i) << "  " << b.dbm(i) << " dBm  " << b.state(i) << "\n"; }
}
```

What it prints:

```
a Bluetooth scan needs the app cmf (the phone lets only an app use Bluetooth) or bluetoothctl (BlueZ on Linux); neither is here
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Socbt`

| field | type | what it is |
|---|---|---|
| `nm` | `String[]` | the names |
| `ad` | `String[]` | the addresses (AA:BB:CC:00:11:22) |
| `dbm_` | `i64[]` | the strength in dBm (0: not known) |
| `st` | `String[]` | the state in words |
| `err` | `String` | "" when the scan worked; else why not |

| call | gives | what it does |
|---|---|---|
| `x.free()` | `void` |  |
| `Socbt::empty()` | `Socbt` |  |
| `Socbt::num(String t, i64 fallback)` | `i64` |  |
| `x.add(String name, String address, i64 dbm, String state)` | `fnv` |  |
| `Socbt::parse_app(String text)` | `Socbt` | the lines that the app cmf gives:  NAME\|ADDRESS\|dBm\|STATE  (a line with fewer than 4 parts is skipped) |
| `Socbt::parse_bluetoothctl(String text)` | `Socbt` | the lines of  bluetoothctl devices :  Device AA:BB:CC:00:11:22 Name of the device   (the name may have spaces; no strength is told) |
| `Socbt::have(String prog)` | `bool` |  |
| `Socbt::scan()` | `Socbt` | look around: the app cmf first, then bluetoothctl |
| `Socbt::ask(String verb_app, String verb_linux, String address)` | `String` | pair with a device (or unpair); the answer of the system in words |
| `Socbt::pair(String address)` | `String` |  |
| `Socbt::unpair(String address)` | `String` |  |
| `x.ok()` | `bool` |  |
| `x.why()` | `String` |  |
| `x.count()` | `i64` |  |
| `x.name(i64 i)` | `String` |  |
| `x.address(i64 i)` | `String` |  |
| `x.dbm(i64 i)` | `i64` |  |
| `x.state(i64 i)` | `String` |  |
| `x.strongest()` | `i64` | the number of the strongest device (the largest dBm; the ones with no strength are not counted); -1 when there is none |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
