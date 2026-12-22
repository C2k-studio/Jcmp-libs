# `<utf8>` — text as characters, not bytes: count, read, cut, change case, and how many columns a text takes on a screen

Version 0.2.2 · source: [`libs/utf8.j`](../libs/utf8.j) · license MPL-2.0

## Install and use

```
jex install utf8        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove utf8         # take it away
```

In your program:

```
#import <utf8>
```

Build: `jexcmp program.jex -o program`

## About (the header of the library)

```
utf8 0.2.2 -- text as characters, not bytes: count, read, cut, change case, and how many columns a text takes on a screen.   #import <utf8>   (license: MPL-2.0)
using Utf8;   // the short form: then write the calls without Utf8::   (the full form Utf8::name(...) always works)
int n = Utf8::len("สวัสดี");              // 6 characters (the .len of a str is 18 bytes)
int c = Utf8::at(s, 1);                   // the code point of the second character (U+0E27 is 3623)
str t = Utf8::slice(s, 1, 4);             // the characters 1, 2 and 3 (not the bytes)
str u = Utf8::upper("straße ñ é");        // letters of ASCII, Latin-1, Greek and Cyrillic (other letters stay as they are)
int n2 = Utf8::count(s);  int[] cs = Utf8::chars(s);  str one = Utf8::text_at(s, 2);  int k = Utf8::cols(s, pos);   // count, all the code points, one character as a text, its columns
int w = Utf8::text_width(s);              // the columns on a terminal: a Thai mark that sits over a letter takes 0, a Chinese character 2
A text that is not valid UTF-8 is read byte by byte (every bad byte is one character, U+FFFD); nothing stops or fails.
The functions work on a str and give new texts; positions are byte positions where the name says `pos`, character numbers everywhere else.
```

## Example

File `examples/utf8.jex`; build and run it:

```
jexcmp examples/utf8.jex -o utf8 && ./utf8
```

```jex
// text as characters, not bytes
#import <stdlib>
#import <utf8>

fnv main() {
    str s = "สวัสดี jex";
    jout << "bytes      " << s.len << "\n";
    jout << "characters " << Utf8::len(s) << "\n";
    jout << "columns    " << Utf8::text_width(s) << "\n";
    jout << "the second " << Utf8::at(s, 1) << "\n";
    jout << "1..4       " << Utf8::slice(s, 1, 4) << "\n";
    jout << Utf8::upper("straße ñ é abc") << "\n";
    jout << "valid      " << Utf8::valid(s) << "\n";
}
```

What it prints:

```
bytes      22
characters 10
columns    8
the second 3623
1..4       วัส
STRAßE Ñ É ABC
valid      true
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Utf8`

| call | gives | what it does |
|---|---|---|
| `Utf8::size(int lead)` | `int` | the bytes of a character that starts with this byte |
| `Utf8::width_at(str s, int pos)` | `int` | the bytes of the character at a byte position |
| `Utf8::decode(str s, int pos)` | `int` | the code point at a byte position |
| `Utf8::next(str s, int pos)` | `int` | the byte position of the next character |
| `Utf8::encode(int cp)` | `str` | a code point as text |
| `Utf8::len(str s)` | `int` | the number of characters |
| `Utf8::count(str s)` | `int` | the same as len: how many characters (the name of option ก of the language: count, chars, at) |
| `Utf8::chars(str s)` | `int[]` | all the characters as code points, in order: for c in Utf8::chars(s) { ... } |
| `Utf8::text_at(str s, int index)` | `str` | the character number index as a text of its own (the bytes of that one character), or "" when there is none |
| `Utf8::cols(str s, int pos)` | `int` | the columns of the character that starts at the byte position pos (0, 1 or 2): the one table for fcode, jsh, less and the others |
| `Utf8::valid(str s)` | `bool` | is it good UTF-8 |
| `Utf8::pos_of(str s, int index)` | `int` | the byte position of character number index |
| `Utf8::at(str s, int index)` | `int` | the code point of character number index |
| `Utf8::slice(str s, int from, int to)` | `str` | the characters from .. to (not bytes) |
| `Utf8::reverse(str s)` | `str` | the characters in the other order |
| `Utf8::is_thai(int cp)` | `bool` | is it a Thai code point |
| `Utf8::is_mark(int cp)` | `bool` | a mark that sits on another letter (width 0) |
| `Utf8::is_wide(int cp)` | `bool` | a character that takes two columns |
| `Utf8::width(int cp)` | `int` | the columns one character takes |
| `Utf8::text_width(str s)` | `int` | the columns the text takes on a terminal |
| `Utf8::lower_cp(int c)` | `int` | the small letter of a code point |
| `Utf8::upper_cp(int c)` | `int` | the capital letter of a code point |
| `Utf8::lower(str s)` | `str` | the text in small letters |
| `Utf8::upper(str s)` | `str` | the text in capitals |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

Text as characters, not bytes: count, read, cut, reverse and change the case of a UTF-8 text, and tell how many columns it takes on a terminal (a Thai mark over a letter takes 0, a Chinese character 2).

## The first minute

```
#import <utf8>
str s = "สวัสดี jex";
jout << Utf8::len(s) << " " << Utf8::text_width(s) << " " << Utf8::slice(s, 1, 4) << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `len(s)` `count(s)` | the characters (not `s.len`, the bytes) |
| `at(s, i)` `text_at(s, i)` | the code point / the text of the i-th character |
| `slice(s, from, to)` `reverse(s)` | by characters |
| `chars(s)` `encode(cp)` `valid(s)` | all the code points / one code point as text / is it valid UTF-8 |
| `upper` `lower` | ASCII, Latin-1, Greek, Cyrillic |
| `text_width(s)` `width(cp)` `cols(s, pos)` | columns on a terminal |

## Mistakes that people make

* `s.len` is bytes, `Utf8::len(s)` is characters.
* Indexes of `at` and `slice` count characters and each costs a walk from the start: use `chars(s)` once for a loop.
* Letters outside ASCII, Latin-1, Greek and Cyrillic keep their case in `upper` / `lower`.
* A bad byte is read as one character U+FFFD; nothing fails: check `valid(s)` when it matters.

## Memory

Every call that gives a text or an array makes a new one; `chars` makes 8 bytes for each character.

## Cost

A walk over the bytes: `len`, `valid`, `text_width` are linear; `at` and `slice` are linear up to the index.
