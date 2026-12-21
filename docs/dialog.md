# `<dialog>` — conversations with choices, written in a plain text file

Version 0.1.1 · source: [`libs/dialog.j`](../libs/dialog.j) · license MPL-2.0

## Install and use

```
jex install dialog        # fetch it (once)
jex list            # every library; a * marks the ones installed
jex remove dialog         # take it away
```

In your program:

```
#import <dialog>
```

Build: `jexcmp program.jex -o program`

## Guide

**Talks with choices**

```
== start
Lan: Good morning!
> Yes -> thanks
> Bye -> end
== thanks
Lan: You are kind.
```
`Dialog::parse(text)`, `d.go("start")`, `d.lines`, `d.choices`, `d.choose(i)`, `d.over()`, and `d.check()` names the first choice that goes to a missing place.

## About (the header of the library)

```
dialog 0.1.1 -- conversations with choices, written in a plain text file.   #import <dialog>   (license: MPL-2.0)
using Dialog;   // the short form: then write the calls without Dialog::   (the full form Dialog::name(...) always works)
== start                      a place in the talk
Lan: Good morning!            lines to show, one after the other
Lan: Did you water the field?
> Yes -> thanks               a choice: the text, "->", the place it goes to
> Not yet -> remind
== thanks
Lan: You are kind.            a place with no choices ends the talk  (or "> Bye -> end")

Dialog d = Dialog::parse(text);
d.go("start");                       // false when there is no such place
while !d.over() {
for i in 0..d.lines.len { jout << d.lines[i] << "\n"; }
for i in 0..d.choices.len { jout << i + 1 << ". " << d.choices[i] << "\n"; }
if d.choices.len == 0 { break; }
d.choose(Input::line().to_int() - 1);
}
String bad = d.check();              // "" when every "->" goes to a place that is there
```

## Example

File `examples/dialog.jex`; build and run it:

```
jexcmp examples/dialog.jex -o dialog && ./dialog
```

```jex
// a talk with choices, written as text
#import <stdlib>
#import <dialog>

fnv main() {
    String text = "== start\nLan: Good morning!\nLan: Nice day for the field.\n> Yes it is -> thanks\n> I must go -> end\n== thanks\nLan: Take this seed.\n";
    Dialog d = Dialog::parse(text);
    jout << "check: [" << d.check() << "]\n";
    d.go("start");
    int turn = 0;
    while !d.over() && turn < 5 {
        for i in 0..d.lines.len { jout << d.lines[i] << "\n"; }
        if d.choices.len == 0 { break; }
        for i in 0..d.choices.len { jout << "  " << i << ") " << d.choices[i] << "\n"; }
        d.choose(0);                              // a game takes the number the player picked
        turn += 1;
    }
}
```

What it prints:

```
check: []
Lan: Good morning!
Lan: Nice day for the field.
  0) Yes it is
  1) I must go
Lan: Take this seed.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Dialog`

| field | type | what it is |
|---|---|---|
| `all` | `String[]` | the lines of the file |
| `places` | `String[]` | the names after == |
| `starts` | `i64[]` | the line after the name |
| `lines` | `String[]` | what is shown now |
| `choices` | `String[]` |  |
| `targets` | `String[]` |  |
| `ended` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `Dialog::parse(String text)` | `Dialog` | read a talk from its text (== place, lines, > choice -> place) |
| `x.find(String place)` | `i64` | the number of a place, -1 when there is none |
| `x.go(String place)` | `bool` | go to a place; false when there is none |
| `x.over()` | `bool` | true when the talk has ended |
| `x.choose(i64 n)` | `bool` | take choice n |
| `x.check()` | `String` | the first choice that goes to a missing place ("" when all are good) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
