# `<glob>` — does a name fit a pattern with * (any text), ? (one character) and [abc] / [a-z] (one of)?

Version 0.2.1 · source: [`libs/glob.j`](../libs/glob.j) · license MPL-2.0

## Install and use

```
jex install glob        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove glob         # take it away
```

In your program:

```
#import <glob>
```

Build: `jexcmp program.jex -o program`

## Guide

**Does a name fit a pattern**

```
Glob::matches("*.jex", "main.jex")           // true     * any text, ? one character, [a-c] / [!a-c] one of
```

## About (the header of the library)

```
glob 0.2.1 -- does a name fit a pattern with * (any text), ? (one character) and [abc] / [a-z] (one of)?   #import <glob>   (license: MPL-2.0)
using Glob;   // the short form: then write the calls without Glob::   (the full form Glob::name(...) always works)
Glob::matches("*.jex", "main.jex")      // true
Glob::matches("img_??.png", "img_07.png")   // true
Glob::matches("[a-c]*", "beta")         // true
The whole name must fit (like the shell). Capitals count.
```

## Example

File `examples/glob.jex`; build and run it:

```
jexcmp examples/glob.jex -o glob && ./glob
```

```jex
// does a file name fit a pattern
#import <stdlib>
#import <glob>

fnv main() {
    String[] names = "main.jex notes.txt a1.png a2.png b1.png".split(" ");
    String[] patterns = "*.jex a?.png [!a]*.png".split(" ");
    for p in 0..patterns.len {
        jout << patterns[p] << ":";
        for i in 0..names.len { if Glob::matches(patterns[p], names[i]) { jout << " " << names[i]; } }
        jout << "\n";
    }
}
```

What it prints:

```
*.jex: main.jex
a?.png: a1.png a2.png
[!a]*.png: b1.png
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Glob`

| call | gives | what it does |
|---|---|---|
| `Glob::matches(String pat, String name)` | `bool` | does the name fit the pattern (* any text, ? one character, [a-c] one of) |
| `Glob::one(String p, i64 pi, char c)` | `i64` | match one character of the pattern (used inside) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Does a name fit a pattern with `*`, `?` and `[abc]` / `[a-z]`? The whole name must fit, like the shell.

## The first minute

```
#import <glob>
jout << Glob::matches("*.jex", "main.jex") << "\n";   // true
```

## The calls you need

| call | gives |
|---|---|
| `Glob::matches(pattern, name)` | true when the whole name fits (a `*` may cross a `/`) |
| `Glob::path_matches(pattern, path)` | a path: `*` stays inside one folder, `**` is any number of folders |
| `Glob::filter(pattern, names)` | the names that fit |
| `Glob::expand(pattern)` | the braces of the shell: `a{b,c}d` gives `abd`, `acd` |

## Mistakes that people make

* The whole name must fit: `*.jex` does not match `main.jex.bak`.
* Capitals count.
* It matches one name; to find files use `Host::walk` and filter with it.

## Memory

None.

## Cost

Linear in the pattern and the name.
