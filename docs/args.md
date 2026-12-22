# `<args>` — read the command line of a tool without writing the loop again: flags, options with a value, plain words

Version 0.1.2 · source: [`libs/args.j`](../libs/args.j) · license MPL-2.0

## Install and use

```
jex install args        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove args         # take it away
```

In your program:

```
#import <args>
```

Build: `jexcmp program.jex -o program`

## Guide

**The command line of a tool**

```
Args a = Args::parse(Env::args());
bool v = a.flag("-v");  String out = a.value("-o", "a.out");  i64 n = a.number("-n", 10);
a.words                               // the plain words that are left
```
Ask for the options (`value`, `number`) before you read `words`.

## About (the header of the library)

```
args 0.1.2 -- read the command line of a tool without writing the loop again: flags, options with a value, plain words.   #import <args>   (license: MPL-2.0)
using Args;   // the short form: then write the calls without Args::   (the full form Args::name(...) always works)
Args a = Args::parse(Env::args());          // looks at the words after the program name
if a.flag("-v") { ... }                      // true when -v (or --verbose, if you ask for "--verbose") is there
String out = a.value("-o", "a.out");         // the word after -o  (or "-o=file" / "--out=file"); the second is the default
i64 n = a.number("-n", 10);                  // like value, as a number; it throws "not a number" when the value is not one (-n abc)
if a.is_number("-n") { }                     // asks without a throw: true when -n is there and its value is a number
a.words.len   a.words[0]                     // the plain words (not flags, not the values of options that you asked for with value/number)
Ask for the options (value / number) before you read words: that is how Args knows that the word after -o belongs to -o.
An Args frees its memory at the end of its block; so it is moved, not copied (pass an Args^ to a function).
```

## Example

File `examples/args.jex`; build and run it:

```
jexcmp examples/args.jex -o args && ./args
```

```jex
// the words of a command line: flags, values and plain words
#import <stdlib>
#import <args>

fnv main() {
    String[] argv = arr(8);                       // a real program passes Env::args()
    argv.push("pack"); argv.push("-v"); argv.push("-o"); argv.push("out.zip"); argv.push("-level=9"); argv.push("a.txt"); argv.push("b.txt");
    Args a = Args::parse(argv);
    jout << "verbose: " << a.flag("-v") << "\n";
    jout << "output:  " << a.value("-o", "a.zip") << "\n";
    jout << "level:   " << a.number("-level", 6) << "\n";
    jout << "files:   " << a.words.len << "\n";
    for i in 0..a.words.len { jout << "  " << a.words[i] << "\n"; }
}
```

What it prints:

```
verbose: true
output:  out.zip
level:   9
files:   2
  a.txt
  b.txt
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Args`

| field | type | what it is |
|---|---|---|
| `all` | `String[]` | every word after the program name |
| `words` | `String[]` | the plain words, after the options were taken |
| `used` | `bool[]` |  |

| call | gives | what it does |
|---|---|---|
| `Args::parse(String[] argv)` | `Args` | sort the words of a command line into flags, values and plain words |
| `x.free()` | `void` |  |
| `x.refresh()` | `void` | read the words again (after changing them) |
| `x.flag(String name)` | `bool` | true when the flag is given |
| `x.value(String name, String fallback)` | `String` | the word after the flag (or after `=`), else the fallback |
| `x.is_number(String name)` | `bool` |  |
| `x.number(String name, i64 fallback)` | `i64` | the same as a whole number |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Read the command line of a tool without writing the loop again: flags, options with a value, plain words.

## The first minute

```
#import <args>
Args a = Args::parse(Env::args());
if a.flag("-v") { jout << "verbose\n"; }
String out = a.value("-o", "a.out");
```

## The calls you need

| call | gives |
|---|---|
| `Args::parse(words)` | the parsed line |
| `a.flag(name)` | true when the flag is there |
| `a.value(name, default)` | the word after the option (or `-o=file`) |
| `a.number(name, default)` `a.is_number(name)` | the value as a number; ask first without a throw |
| the plain words | the rest, in order |

## Mistakes that people make

* `number` throws "not a number" for `-n abc`: ask `is_number` first when the user types the value.
* Words after the program name only: `Env::args()` index 0 is the program.
* A flag and an option with the same name are the same word to the parser.

## Memory

A few arrays of the words.

## Cost

One pass over the words.
