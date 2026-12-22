# `<textwrap>` — cut a text into lines of a width, add or remove an indent, shorten a text to a width

Version 0.1.0 · source: [`libs/textwrap.j`](../libs/textwrap.j) · license MPL-2.0

## Install and use

```
jex install textwrap        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove textwrap         # take it away
```

In your program:

```
#import <textwrap>
```

Build: `jexcmp program.jex -o program`

## Guide

`Textwrap::wrap(text, width)` gives the lines, `fill` the lines joined by a new line, `indent(text, prefix)` and `dedent(text)` add and take away an indent, `shorten(text, width)` keeps whole words and ends with ` [...]`. The rules are those of Python `textwrap` (with tabs as one blank and no break at a hyphen: see the header); the tests compare 470 cases with Python.

## About (the header of the library)

```
textwrap 0.1.0 -- cut a text into lines of a width, add or remove an indent, shorten a text to a width.   #import <textwrap>   (license: MPL-2.0)
  using Textwrap;   // the short form: then write the calls without Textwrap::   (the full form Textwrap::name(...) always works)
  String[] lines = Textwrap::wrap("the quick brown fox", 10);     // "the quick" | "brown fox"
  String s = Textwrap::fill("the quick brown fox", 10);          // the lines joined by \n
  String t = Textwrap::indent("a\nb\n\nc", "> ");                // "> a\n> b\n\n> c"   (a line of only blanks gets no prefix)
  String u = Textwrap::dedent("   a\n    b\n");                  // "a\n b\n"          (the blanks that every line starts with are taken away)
  String v = Textwrap::shorten("Hello  world, this is long", 20);   // "Hello world, [...]"   (blanks become one space; whole words only; the end " [...]")
The rules are those of Python textwrap with: expand_tabs False, replace_whitespace True (a tab, CR, LF, VT, FF is one space), drop_whitespace True,
break_long_words True (a word longer than the width is cut at the width), break_on_hyphens False (a hyphen is not a place to break), fix_sentence_endings False.
The width counts bytes (right for ASCII; a UTF-8 letter of several bytes counts as several). A width below 1 is taken as 1. `shorten` of a width smaller than "[...]" gives "".
```

## Example

File `examples/textwrap.jex`; build and run it:

```
jexcmp examples/textwrap.jex -o textwrap && ./textwrap
```

```jex
// cut a text to a width, indent it, and shorten it
#import <stdlib>
#import <textwrap>

fnv main() {
    String text = "The quick brown fox jumps over the lazy dog.";
    String[] lines = Textwrap::wrap(text, 16);
    for i in 0..lines.len { jout << "<" << lines[i] << ">\n"; }
    jout << Textwrap::indent(Textwrap::fill(text, 20), "  | ") << "\n";
    jout << Textwrap::dedent("    a\n      b\n") << "|\n";
    jout << Textwrap::shorten(text, 24) << "\n";
}
```

Output:

```
<The quick brown>
<fox jumps over>
<the lazy dog.>
  | The quick brown fox
  | jumps over the lazy
  | dog.
a
  b
|
The quick brown [...]
```

## What it is

Cut a text into lines of a width, add or remove an indent, shorten a text to a width: the rules of Python `textwrap`.

## The first minute

```
#import <textwrap>
jout << Textwrap::fill("the quick brown fox", 10) << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `wrap(text, width)` | the lines |
| `fill(text, width)` | the lines joined by a new line |
| `indent(text, prefix)` `dedent(text)` | add / remove the shared indent |
| `shorten(text, width)` | whole words and " [...]" |

## Mistakes that people make

* The width counts bytes, so a UTF-8 letter of several bytes counts as several (use `<utf8>` widths for Thai or Chinese).
* A width below 1 is 1.
* A hyphen is not a place to break.

## Memory

New Strings for the result.

## Cost

One pass over the text.

## See also

`<utf8>`, `<cli>`, `<table>`.
