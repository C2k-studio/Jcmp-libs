# `<example>` — a tiny library that shows the format of a library for jex (this file is the whole library)

Version 1.2.0 · source: [`libs/example.j`](../libs/example.j) · license MPL-2.0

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
example 1.2.0 -- a tiny library that shows the format of a library for jex (this file is the whole library).   #import <example>   (license: free to use, copy and change)
Example::greeting("jex")        // "hello, jex"          rule 2: the call is  Name::function(...)
using Example;                  // rule 3 (short form):  greeting("jex")  twice(21)  without  Example::
Example::twice(21)              // 42
needs: jexcmp 0.9.183 or newer.  Install: jex install example.  The rule: docs/LIBRARY-STYLE.md, section 0.
A library is ONE source file. A struct named like the library (CamelCase) holds the functions as static. Nothing here runs when it is installed.
```

## Example

File `examples/example.jex`; build and run it:

```
jexcmp examples/example.jex -o example && ./example
```

```jex
// the model of a library call: the full form and the short form (docs/LIBRARY-STYLE.md, section 0)
#import <stdlib>
#import <example>

fnv main() {
    jout << Example::greeting("jex") << "\n";      // rule 2: Name::function(...)
    using Example;                                  // rule 3: from here the short form
    jout << greeting("jex") << " " << twice(21) << "\n";
}
```

What it prints:

```
hello, jex
hello, jex 42
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Example`

| call | gives | what it does |
|---|---|---|
| `Example::greeting(String who)` | `String` |  |
| `Example::twice(i64 x)` | `i64` |  |

### Functions (not in a type)

| call | gives | what it does |
|---|---|---|
| `example_greeting(String who)` | `String` | the names of version 1 stay (an old program that calls them still builds); a new program writes Example::greeting(...) |
| `example_twice(i64 x)` | `i64` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
