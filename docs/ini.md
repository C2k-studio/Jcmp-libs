# `<ini>` — settings files with [sections] and name = value lines

Version 0.1.2 · source: [`libs/ini.j`](../libs/ini.j) · license MPL-2.0

## Install and use

```
jex install ini        # fetch it (once)
jex list         # every library; a * marks the ones installed
jex remove ini         # take it away
```

In your program:

```
#import <ini>
```

Build: `jexcmp program.jex -o program`

## Guide

**Settings files**

```
Ini c = Ini::parse(text);                         // [section] and name = value lines; # and ; are notes
c.get_int("screen", "width", 80)  c.get_bool("screen", "colour", false)  c.get("", "title", "?")
c.set("screen", "width", "100");  String file = c.text();
```

## About (the header of the library)

```
ini 0.1.2 -- settings files with [sections] and name = value lines.   #import <ini>   (license: MPL-2.0)
using Ini;   // the short form: then write the calls without Ini::   (the full form Ini::name(...) always works)
Ini c = Ini::parse("# note\n[screen]\nwidth = 80\ncolour = on\n");
c.get("screen", "width", "0")      c.get_int("screen", "width", 40)      c.get_bool("screen", "colour", false)
c.set("screen", "width", "100");   String file = c.text();               // names before any [section] are in section ""
Lines that start with # or ; are notes (they are not kept by text()).
```

## Example

File `examples/ini.jex`; build and run it:

```
jexcmp examples/ini.jex -o ini && ./ini
```

```jex
// a settings file: read it, ask for values, change one, write it back
#import <stdlib>
#import <ini>

fnv main() {
    String file = "title = Farm\n[screen]\nwidth = 120\ncolour = yes\n";
    Ini c = Ini::parse(file);
    jout << "title:  " << c.get("", "title", "?") << "\n";
    jout << "width:  " << c.get_int("screen", "width", 80) << "\n";
    jout << "height: " << c.get_int("screen", "height", 24) << " (not in the file: the second value)\n";
    jout << "colour: " << c.get_bool("screen", "colour", false) << "\n";
    c.set("screen", "width", "100");
    jout << "--- new file ---\n" << c.text();
}
```

What it prints:

```
title:  Farm
width:  120
height: 24 (not in the file: the second value)
colour: true
--- new file ---
title = Farm
[screen]
width = 100
colour = yes
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Ini`

| field | type | what it is |
|---|---|---|
| `sec` | `String[]` |  |
| `key` | `String[]` |  |
| `val` | `String[]` |  |

| call | gives | what it does |
|---|---|---|
| `x.free()` | `void` |  |
| `Ini::make()` | `Ini` | an empty settings file |
| `Ini::parse(String text)` | `Ini` | read a settings text |
| `x.find(String section, String name)` | `i64` | the number of a setting, -1 when there is none |
| `x.has(String section, String name)` | `bool` | is the setting there |
| `x.get(String section, String name, String fallback)` | `String` | the value as text, else the fallback |
| `x.get_int(String section, String name, i64 fallback)` | `i64` | the value as a whole number, else the fallback |
| `x.get_bool(String section, String name, bool fallback)` | `bool` | the value as yes / no, else the fallback |
| `x.set(String section, String name, String value)` | `void` | put a value |
| `x.text()` | `String` | the settings as a file text |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Settings files with `[sections]` and `name = value` lines.

## The first minute

```
#import <ini>
Ini c = Ini::parse("[screen]\nwidth = 80\n");
jout << c.get_int("screen", "width", 40) << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `Ini::parse(text)` | the settings |
| `c.get(section, name, default)` `get_int` `get_bool` | a value |
| `c.set(section, name, value)` | change one |
| `c.text()` | the file again |

## Mistakes that people make

* Names before any `[section]` are in the section "".
* Lines that start with `#` or `;` are notes and are not kept by `text()`.
* A missing name gives the default, not an error.

## Memory

One entry for each line.

## Cost

Linear in the text; a lookup walks the list.
