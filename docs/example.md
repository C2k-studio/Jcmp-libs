# `<example>` — example

Version 1.1 · source: [`libs/example.j`](../libs/example.j) · license MPL-2.0

## Install and use

```
jex install example        # fetch it (once)
jex list             # every library; a * marks the ones installed
jex remove example         # take it away
```

In your program:

```
#import <example>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
example -- a tiny library that shows the format of a library for jget (this file is the whole library).
library: example      version: 1.1      needs: jexcmp 0.9.183 or newer      license: free to use, copy and change
Install:   jex install example        Use:   #import <example>      then   cout << example_greeting("J2K") << nl;

A library is ONE source file. It declares functions, structs and globals like any J2K file. Names should start with the
name of the library (example_...) so that two libraries do not clash. Nothing here runs when it is installed.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `example_greeting(String who)` | `String` |  |
| `example_twice(i64 x)` | `i64` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
