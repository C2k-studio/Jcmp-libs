# `<difflib>` — what changed between two lists of lines: the shortest edit script and a unified diff

Version 0.1.0 · source: [`libs/difflib.j`](../libs/difflib.j) · license MPL-2.0

## Install and use

```
jex install difflib        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove difflib         # take it away
```

In your program:

```
#import <difflib>
```

Build: `jexcmp program.jex -o program`

## What it is

The difference of two texts as lines: a list of lines kept, taken out and put in (the smallest), and the text of a unified diff that GNU patch reads.

## The first minute

```
#import <difflib>
String[] a = Difflib::lines(old_text);
String[] b = Difflib::lines(new_text);
jout << Difflib::unified(a, b, "a/file", "b/file", 3);
```

## The calls you need

| call | what it gives |
|---|---|
| `Difflib::lines(text)` | the lines (no new line kept) |
| `Difflib::edits(a, b)` | `Edits`: `kind` (0 kept, 1 out, 2 in) and `text` |
| `Difflib::distance(a, b)` | the lines out plus the lines in |
| `Difflib::unified(a, b, name_a, name_b, context)` | the diff ("" when equal) |

## Mistakes that people make

* The table is `(lines of a + 1) * (lines of b + 1)` numbers: over 4 million cells the program stops. Cut long files first.
* With many equal lines there are several shortest diffs; this library picks one (the same count as GNU diff, not always the same lines).
* A text without a new line at its end is the same as one with it (the "no newline" mark is not made).

## Memory

The table of the longest common subsequence: 8 bytes a cell.

## Cost

`O(lines of a * lines of b)` time and memory.

## See also

`<semver>`, `<glob>`, `<template>`.

## About (the header of the library)

```
difflib 0.1.0 -- what changed between two lists of lines: the shortest edit script, and a unified diff that GNU patch reads.   #import <difflib>   (license: MPL-2.0)
  using Difflib;   // the short form: then write the calls without Difflib::   (the full form Difflib::name(...) always works)
  String[] a = Difflib::lines("one\ntwo\nthree\n");   String[] b = Difflib::lines("one\n2\nthree\nfour\n");       // a text cut into lines (no new line kept; none left at the end)
  Edits e = Difflib::edits(a, b);        // e.kind[i]: 0 the line is kept, 1 it is taken out of a, 2 it is put into b;  e.text[i] is the line; kept lines come in both lists, in order
  i64 n = Difflib::distance(a, b);       // the lines taken out plus the lines put in (the smallest number: a longest common subsequence of the lines is kept)
  String d = Difflib::unified(a, b, "a/file.txt", "b/file.txt", 3);        // "" when the lists are equal, else  ---  +++  and the hunks  @@ -1,3 +1,4 @@  with 3 lines of context
The numbers of a hunk follow GNU diff: a count of 1 is written without ",1", an empty side starts at the line before ("-0,0" for an empty file). The tests give the diff to GNU patch.
Cost: the table of the longest common subsequence is (lines of a + 1) * (lines of b + 1) numbers of 8 bytes; over 4 million cells the program stops with a message (cut the lists first).
```

## Example

File `examples/difflib.jex`; build and run it:

```
jexcmp examples/difflib.jex -o difflib && ./difflib
```

```jex
// what changed between two texts: the smallest list of lines taken out and put in, and a unified diff
#import <stdlib>
#import <difflib>

fnv main() {
    String[] a = Difflib::lines("one\ntwo\nthree\nfive\n");
    String[] b = Difflib::lines("one\n2\nthree\nfour\nfive\nsix\n");
    Edits e = Difflib::edits(a, b);
    for i in 0..e.kind.len {
        String sign = " ";
        if e.kind[i] == 1 { sign = "-"; }
        if e.kind[i] == 2 { sign = "+"; }
        jout << sign << e.text[i] << "\n";
    }
    jout << "lines changed: " << Difflib::distance(a, b) << "\n\n";
    jout << Difflib::unified(a, b, "a/file.txt", "b/file.txt", 3);
}
```

Output:

```
 one
-two
+2
 three
+four
 five
+six
lines changed: 4

--- a/file.txt
+++ b/file.txt
@@ -1,4 +1,6 @@
 one
-two
+2
 three
+four
 five
+six
```
