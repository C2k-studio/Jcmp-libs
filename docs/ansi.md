# `<ansi>` — colours, the cursor, a progress bar and questions for programs in a terminal

Version 0.1.2 · source: [`libs/ansi.j`](../libs/ansi.j) · license MPL-2.0

## Install and use

```
jex install ansi        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove ansi         # take it away
```

In your program:

```
#import <ansi>
```

Build: `jexcmp program.jex -o program`

## Guide

**Colours, cursor, bar and questions**

```
jout << Ansi::green("ok") << " " << Ansi::bar(37, 100, 20) << "\n";
bool y = Ansi::yes("Save the game?", true);
i64 n = Ansi::choose("Where?", "farm|river|market");
```

## About (the header of the library)

```
ansi 0.1.2 -- colours, the cursor, a progress bar and questions for programs in a terminal.   #import <ansi>   (license: MPL-2.0)
using Ansi;   // the short form: then write the calls without Ansi::   (the full form Ansi::name(...) always works)
jout << Ansi::red("no") << " " << Ansi::green("yes") << " " << Ansi::bold("big") << "\n";
jout << Ansi::rgb(255, 128, 0) << "orange" << Ansi::reset() << "\n";
jout << Ansi::clear() << Ansi::move(1, 1);          // the whole screen; row 1, column 1
jout << Ansi::bar(37, 100, 20) << "\n";             // [#######.............]  37%
bool y = Ansi::yes("Save the game?", true);         // Enter takes the default
i64 n = Ansi::choose("Where?", "farm|river|market"); // the number of the line, from 0; -1 for nothing
```

## Example

File `examples/ansi.jex`; build and run it:

```
jexcmp examples/ansi.jex -o ansi && ./ansi
```

```jex
// colours, a progress bar and cursor moves in a terminal
#import <stdlib>
#import <ansi>

fnv main() {
    jout << Ansi::green("saved") << "  " << Ansi::red("failed") << "  " << Ansi::yellow("careful") << "\n";
    jout << Ansi::bold("bold") << " " << Ansi::dim("dim") << " " << Ansi::under("underline") << "\n";
    jout << Ansi::rgb(255, 140, 0) << "orange" << Ansi::reset() << "\n";
    for done in 0..5 { jout << Ansi::bar(done, 4, 20) << " " << done << "/4\n"; }
}
```

What it prints:

```
saved  failed  careful
bold dim underline
orange
[....................]   0% 0/4
[#####...............]  25% 1/4
[##########..........]  50% 2/4
[###############.....]  75% 3/4
[####################] 100% 4/4
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Ansi`

| call | gives | what it does |
|---|---|---|
| `Ansi::esc(String tail)` | `String` | the control sequence ESC [ followed by tail |
| `Ansi::reset()` | `String` | back to the normal colour and style |
| `Ansi::wrap(String code, String text)` | `String` | text between a style code and the reset |
| `Ansi::red(String t)` | `String` | the text in red |
| `Ansi::green(String t)` | `String` | the text in green |
| `Ansi::yellow(String t)` | `String` | the text in yellow |
| `Ansi::blue(String t)` | `String` | the text in blue |
| `Ansi::magenta(String t)` | `String` | the text in magenta |
| `Ansi::cyan(String t)` | `String` | the text in cyan |
| `Ansi::gray(String t)` | `String` | the text in gray |
| `Ansi::bold(String t)` | `String` | the text in bold |
| `Ansi::dim(String t)` | `String` | the text dimmed |
| `Ansi::under(String t)` | `String` | the text underlined |
| `Ansi::rgb(i64 r, i64 g, i64 b)` | `String` | the code that sets the text colour to red, green, blue (0 to 255) |
| `Ansi::back(i64 r, i64 g, i64 b)` | `String` | the same for the background colour |
| `Ansi::clear()` | `String` | the code that clears the terminal |
| `Ansi::move(i64 row, i64 col)` | `String` | the code that moves the cursor to a row and column (from 1) |
| `Ansi::hide_cursor()` | `String` | the code that hides the cursor |
| `Ansi::show_cursor()` | `String` | the code that shows it again |
| `Ansi::bar(i64 done, i64 total, i64 width)` | `String` | a progress bar of `width` characters for done of total |
| `Ansi::yes(String question, bool def)` | `bool` | ask a yes / no question; Enter alone gives `def` |
| `Ansi::choose(String question, String options)` | `i64` | ask to pick one of the options written as "a\|b\|c"; gives its number |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Colours, the cursor, a progress bar and questions for programs in a terminal.

## The first minute

```
#import <ansi>
jout << Ansi::red("no") << " " << Ansi::green("yes") << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `red` `green` `bold` ... `rgb(r, g, b)` `reset()` | colour codes |
| `clear()` `move(row, col)` | screen and cursor |
| `bar(done, total, width)` | `[#####.....]  37%` |
| `yes(question, default)` | asks; Enter takes the default |

## Mistakes that people make

* Always `reset()` after a colour that is not wrapped by a helper.
* A file or a pipe does not want colour codes: test `Term` before you print them.
* `yes` waits for a key: do not call it in a script with no terminal.

## Memory

Strings of a few bytes.

## Cost

Nothing but string building.
