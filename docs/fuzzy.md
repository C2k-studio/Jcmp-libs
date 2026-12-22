# `<fuzzy>` — how much two texts look alike: edit distance, Jaro-Winkler, "did you mean"

Version 0.1.0 · source: [`libs/fuzzy.j`](../libs/fuzzy.j) · license MPL-2.0

## Install and use

```
jex install fuzzy        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove fuzzy         # take it away
```

In your program:

```
#import <fuzzy>
```

Build: `jexcmp program.jex -o program`

## What it is

Measures of likeness between two texts, counted in characters (not bytes): Levenshtein distance, optimal-string-alignment distance (a swap is one step), a ratio from 0 to 1, Hamming distance, Jaro and Jaro-Winkler, and `closest` for "did you mean".

## The first minute

```
#import <fuzzy>
jout << Fuzzy::distance("kitten", "sitting") << "\n";   // 3
```

## The calls you need

| call | gives |
|---|---|
| `distance(a, b)` | Levenshtein steps |
| `osa(a, b)` | the same with a swap of neighbours as one step |
| `ratio(a, b)` | 1 - distance / longer length |
| `hamming(a, b)` | the places that differ; -1 if the lengths differ |
| `jaro(a, b)` `jaro_winkler(a, b)` | 0 .. 1; Winkler counts a shared start |
| `closest(q, words, max)` | the index of the nearest word, or -1 |

## Mistakes that people make

* Case counts: lower both texts first for a case-free match.
* `hamming` is -1 for different lengths, not 0.
* `closest` takes the first word on a tie.
* Jaro-Winkler is for short names; for long texts use `<difflib>`.

## Memory

Two rows of numbers for `distance`, a table for `osa`; all freed before the call returns.

## Cost

`distance` and `osa` take (length a) x (length b) steps: keep texts under a few thousand characters.

## See also

`<difflib>`, `<utf8>`, `<retrieve>`, `<cli>` (the "did you mean" of commands).

## About (the header of the library)

```
fuzzy 0.1.0 -- how much two texts look alike: edit distance, Jaro-Winkler, "did you mean", counted in characters (not bytes).   #import <fuzzy>   (license: MPL-2.0)
  using Fuzzy;   // the short form: then write the calls without Fuzzy::   (the full form Fuzzy::name(...) always works)
  i64 d = Fuzzy::distance("kitten", "sitting");           // 3: the fewest insertions, deletions and changes of one character that turn one text into the other (Levenshtein)
  i64 o = Fuzzy::osa("ca", "ac");                         // 1: the same, and swapping two neighbours counts as one step (optimal string alignment)
  double r = Fuzzy::ratio("kitten", "sitting");           // 0.571..: 1 - distance / the length of the longer text (1.0 is equal, 0.0 is nothing in common)
  double j = Fuzzy::jaro_winkler("martha", "marhta");     // 0.961..: 0 .. 1, a good match for names (the same start counts more)
  i64 h = Fuzzy::hamming("karolin", "kathrin");           // 3: the places that differ; -1 when the lengths are not the same
  String[] words = ...;  i64 k = Fuzzy::closest("sart", words, 2);     // the index of the nearest word within 2 steps ("did you mean"), the first one on a tie, -1 when none is near
Characters are UTF-8 code points (a Thai letter is one character, so one step); a text that is not valid UTF-8 is read byte by byte (see <utf8>). Case counts: lower the texts first if you do not want that.
Cost: distance and osa take (length a) x (length b) steps and 2 rows of memory; keep texts under a few thousand characters.
```

## Example

File `examples/fuzzy.jex`; build and run it:

```
jexcmp examples/fuzzy.jex -o fuzzy && ./fuzzy
```

```jex
// how much two texts look alike, and "did you mean"
#import <stdlib>
#import <fuzzy>

fnv main() {
    jout << "distance kitten sitting: " << Fuzzy::distance("kitten", "sitting") << "\n";
    jout << "swap ca ac: " << Fuzzy::osa("ca", "ac") << "\n";
    jout << "ratio: " << Fuzzy::ratio("kitten", "sitting") << "\n";
    jout << "jaro-winkler martha marhta: " << Fuzzy::jaro_winkler("martha", "marhta") << "\n";
    String[] commands = arr(3);
    commands.push("build");
    commands.push("install");
    commands.push("remove");
    i64 k = Fuzzy::closest("instal", commands, 2);
    jout << "did you mean: " << commands[k] << "\n";
}
```

Output:

```
distance kitten sitting: 3
swap ca ac: 1
ratio: 0.571429
jaro-winkler martha marhta: 0.961111
did you mean: install
```
