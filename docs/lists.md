# `<lists>` — the things done to a list again and again: add up, find, turn round, no doubles, join

Version 0.1.1 · source: [`libs/lists.j`](../libs/lists.j) · license MPL-2.0

## Install and use

```
jex install lists        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove lists         # take it away
```

In your program:

```
#import <lists>
```

Build: `jexcmp program.jex -o program`

## Guide

**The things done to a list again and again**

```
i64[] a = Lists::range(1, 6);                     // 1 2 3 4 5
Lists::sum(a)  Lists::min(a)  Lists::max(a)  Lists::average(a)
Lists::index_of(a, 3)  Lists::has(a, 3)  Lists::count(a, 3)
Lists::reverse(a);  Lists::shuffle(a, 42);        // in place; the same seed, the same order
i64[] u = Lists::unique(a);  i64 at = Lists::search(sorted, 7);
String s = Lists::join(words, ", ");  Lists::join_ints(a, " ");
```
Test of the six libraries below: `t684_general_libs`.

## About (the header of the library)

```
lists 0.1.1 -- the things done to a list again and again: add up, find, turn round, no doubles, join.   #import <lists>   (license: MPL-2.0)
using Lists;   // the short form: then write the calls without Lists::   (the full form Lists::name(...) always works)
i64[] a = Lists::range(1, 6);                 // 1 2 3 4 5
Lists::sum(a)  Lists::min(a)  Lists::max(a)  Lists::average(a)      // min / max of an empty list: 0
Lists::index_of(a, 3)  Lists::has(a, 3)  Lists::count(a, 3)
Lists::reverse(a);  Lists::shuffle(a, 42);    // in place; the same seed gives the same order
i64[] u = Lists::unique(a);  i64 at = Lists::search(sorted, 7);      // -1: not there (the list must be in order)
String s = Lists::join(words, ", ");  String t = Lists::join_ints(a, " ");  Lists::find_text(words, "x")
```

## Example

File `examples/lists.jex`; build and run it:

```
jexcmp examples/lists.jex -o lists && ./lists
```

```jex
// what is done to a list again and again
#import <stdlib>
#import <lists>

fnv main() {
    i64[] a = Lists::range(1, 11);
    jout << "range:    " << Lists::join_ints(a, " ") << "\n";
    jout << "sum " << Lists::sum(a) << "  min " << Lists::min(a) << "  max " << Lists::max(a) << "  average " << Lists::average(a) << "\n";
    Lists::shuffle(a, 7);
    jout << "shuffled: " << Lists::join_ints(a, " ") << "\n";
    Lists::reverse(a);
    jout << "reversed: " << Lists::join_ints(a, " ") << "\n";
    jout << "where is 3: " << Lists::index_of(a, 3) << "  has 99: " << Lists::has(a, 99) << "\n";
    String[] w = "rice,corn,bean".split(",");
    jout << Lists::join(w, " + ") << "\n";
}
```

What it prints:

```
range:    1 2 3 4 5 6 7 8 9 10
sum 55  min 1  max 10  average 5.500000
shuffled: 8 7 4 3 1 9 2 10 6 5
reversed: 5 6 10 2 9 1 3 4 7 8
where is 3: 6  has 99: false
rice + corn + bean
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Lists`

| call | gives | what it does |
|---|---|---|
| `Lists::range(i64 from, i64 to)` | `i64[]` | the numbers from `from` up to but not `to` |
| `Lists::sum(i64[] a)` | `i64` | the sum |
| `Lists::min(i64[] a)` | `i64` | the smallest |
| `Lists::max(i64[] a)` | `i64` | the biggest |
| `Lists::average(i64[] a)` | `double` | the average |
| `Lists::index_of(i64[] a, i64 v)` | `i64` | where v is first, -1 when it is not there |
| `Lists::has(i64[] a, i64 v)` | `bool` | is v there |
| `Lists::count(i64[] a, i64 v)` | `i64` | how many times v is there |
| `Lists::reverse(i64[] a)` | `void` | turn the list around (in place) |
| `Lists::shuffle(i64[] a, i64 seed)` | `void` | mix the list (in place; the same seed gives the same order) |
| `Lists::unique(i64[] a)` | `i64[]` | the values without repeats |
| `Lists::search(i64[] a, i64 v)` | `i64` | find v in a sorted list |
| `Lists::join(String[] a, String sep)` | `String` | the Strings with `sep` between them |
| `Lists::join_ints(i64[] a, String sep)` | `String` | the numbers as text with `sep` between them |
| `Lists::find_text(String[] a, String v)` | `i64` | where the text is, -1 when it is not there |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
