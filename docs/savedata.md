# `<savedata>` — save and load a game: names with values in a text file that can be read by eye

Version 0.1.0 · source: [`libs/savedata.j`](../libs/savedata.j) · license MPL-2.0

## Install and use

```
jex install savedata        # fetch it (once)
jex list              # every library; a * marks the ones installed
jex remove savedata         # take it away
```

In your program:

```
#import <savedata>
```

Build: `jexcmp program.jex -o program`

## Guide

**Save a game**

```
SaveData s = SaveData::make();
s.set_int("day", 12);  s.set("name", "Lan");  s.set_bool("rain", true);
bool ok = s.save("farm.save");                    // written to a .tmp file first, then renamed
SaveData t = SaveData::load("farm.save", @ok);    // ok false: there is no file
i64 day = t.get_int("day", 1);                    // the second number is used when the name is missing or not a number
```
Test of the five libraries below: `t683_game_libs`.

## About (the header of the library)

```
savedata 0.1.0 -- save and load a game: names with values in a text file that can be read by eye.   #import <savedata>   (license: MPL-2.0)
SaveData s = SaveData::make();
s.set_int("day", 12);   s.set("name", "Lan");   s.set_bool("rain", true);
bool ok = s.save("farm.save");                 // written to farm.save.tmp first, then renamed: a crash cannot leave half a file
SaveData t = SaveData::load("farm.save", @ok); // ok false: no file (t is empty)
i64 day = t.get_int("day", 1);  String n = t.get("name", "?");  bool r = t.get_bool("rain", false);
if t.has("day") { ... }   t.remove("day");     t.keys.len
The file: one "name=value" per line; a new line, a backslash and '=' inside a name or a value are written as \n, \\ and \e.
```

## Example

File `examples/savedata.jex`; build and run it:

```
jexcmp examples/savedata.jex -o savedata && ./savedata
```

```jex
// save a game and load it again
#import <stdlib>
#import <savedata>

fnv main() {
    SaveData s = SaveData::make();
    s.set_int("day", 12);
    s.set("name", "Lan");
    s.set_bool("rain", true);
    bool saved = s.save("farm.save");             // written to a second file first, then renamed: never half a file
    jout << "saved: " << saved << "\n";
    bool ok = false;
    SaveData t = SaveData::load("farm.save", @ok);
    jout << "loaded: " << ok << "\n";
    jout << "day " << t.get_int("day", 1) << ", name " << t.get("name", "?") << ", rain " << t.get_bool("rain", false) << "\n";
    jout << "gold " << t.get_int("gold", 100) << " (not saved: the second value)\n";
    Fs::remove("farm.save");
}
```

What it prints:

```
saved: true
loaded: true
day 12, name Lan, rain true
gold 100 (not saved: the second value)
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `SaveData`

| field | type | what it is |
|---|---|---|
| `keys` | `String[]` |  |
| `vals` | `String[]` |  |

| call | gives | what it does |
|---|---|---|
| `SaveData::make()` | `SaveData` | an empty save |
| `x.find(String key)` | `i64` | the number of a name, -1 when it is not there |
| `x.has(String key)` | `bool` | is the name there |
| `x.set(String key, String value)` | `void` | put a text under a name |
| `x.set_int(String key, i64 v)` | `void` | put a whole number |
| `x.set_bool(String key, bool v)` | `void` | put yes / no |
| `x.get(String key, String fallback)` | `String` | the text of a name, else the fallback |
| `x.get_int(String key, i64 fallback)` | `i64` | the whole number, else the fallback |
| `x.get_bool(String key, bool fallback)` | `bool` | yes / no, else the fallback |
| `x.remove(String key)` | `void` | take a name away |
| `SaveData::pack(String s)` | `String` | make a text safe for one line (used inside) |
| `SaveData::unpack(String s)` | `String` | the other way (used inside) |
| `x.text()` | `String` | the whole save as text |
| `SaveData::parse(String text)` | `SaveData` | a save from such a text |
| `x.save(String path)` | `bool` | write to a file (a second file first, then renamed); false when it fails |
| `SaveData::load(String path, bool^ ok)` | `SaveData` | read a file; `ok` is false when it cannot be read |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
