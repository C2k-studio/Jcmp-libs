# `<table>` — print rows of text in tidy columns (for tools and for the console of a game)

Version 0.1.2 · source: [`libs/table.j`](../libs/table.j) · license MPL-2.0

## Install and use

```
jex install table utf8        # fetch it (once)
jex list                # every library; a * marks the ones installed
jex remove table         # take it away
```

In your program:

```
#import <utf8>
#import <table>
```

Build: `jexcmp program.jex -o program`

It uses: [`<utf8>`](utf8.md) (installed with the same command above).

## Guide

**Tidy columns**

```
Table t = Table::make("name", "price", "left", "", "", "");
t.row("turnip", "35", "7", "", "", "");   t.right(1);   jout << t.render();
```
Up to six columns, as wide as the longest text; Thai and other UTF-8 text is measured in characters.

## About (the header of the library)

```
table 0.1.2 -- print rows of text in tidy columns (for tools and for the console of a game).   #import <table>   (license: MPL-2.0)
using Table;   // the short form: then write the calls without Table::   (the full form Table::name(...) always works)
Table t = Table::make("name", "price", "left");   // up to 6 column titles; or Table::make1 .. for fewer: leave the rest ""
t.row("turnip", "35", "7");   t.row("potato", "80", "2");
t.right(1);                                       // align column 1 to the right (numbers)
jout << t.render();                               // columns as wide as their longest text, two spaces apart, a line under the titles
With every title "" the table has no columns: row() adds nothing and render() gives "".
A Table frees its memory at the end of its block; so it is moved, not copied (pass a Table^ to a function that only reads it).
```

## Example

File `examples/table.jex`; build and run it:

```
jexcmp examples/table.jex -o table && ./table
```

```jex
// tidy columns in a terminal
#import <stdlib>
#import <table>

fnv main() {
    Table t = Table::make("name", "price", "left", "", "", "");
    t.row("turnip", "35", "7", "", "", "");
    t.row("potato", "80", "12", "", "", "");
    t.row("melon", "250", "1", "", "", "");
    t.right(1);
    t.right(2);
    jout << t.render();
}
```

What it prints:

```
name    price  left
------  -----  ----
turnip     35     7
potato     80    12
melon     250     1
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Table`

| field | type | what it is |
|---|---|---|
| `cols` | `i64` |  |
| `cells` | `String[]` | row after row, cols cells each; row 0 is the titles |
| `align_right` | `bool[]` |  |

| call | gives | what it does |
|---|---|---|
| `Table::make(String a, String b, String c, String d, String e, String f)` | `Table` | a table with up to six column titles ("" for no column) |
| `x.free()` | `void` |  |
| `x.right(i64 col)` | `void` | align a column to the right |
| `x.row(String a, String b, String c, String d, String e, String f)` | `void` | add a row |
| `x.render()` | `String` | the table as text |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
