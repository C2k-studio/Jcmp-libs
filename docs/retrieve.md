# `<retrieve>` — search in your own texts (BM25): the documents, the READMEs, the examples

Version 0.1.1 · source: [`libs/retrieve.j`](../libs/retrieve.j) · license MPL-2.0

## Install and use

```
jex install retrieve        # fetch it (once)
jex list              # every library; a * marks the ones installed
jex remove retrieve         # take it away
```

In your program:

```
#import <retrieve>
```

Build: `jexcmp program.jex -o program`

## Guide

Search in your own texts with BM25. `#import <retrieve>`.

| call | gives | what it does |
|---|---|---|
| `Retrieve::make()` | `Retrieve` | an empty index |
| `r.add(name, text)` | | add a document; it is cut into passages at blank lines and before lines that start with `#` |
| `r.build()` | | call once after the last `add` |
| `r.search(question, k)` | `Hits` | the best `k` passages |
| `h.n`, `h.names[i]`, `h.texts[i]`, `h.scores[i]` | | the number of hits and, for each, its document, text and score |

```
#import <retrieve>
int main() {
    Retrieve r = Retrieve::make();
    r.add("files.md", "# Files\n\nTo open a file use Fs::read.\n");
    r.add("math.md", "# Math\n\nMath::sqrt is the square root.\n");
    r.build();
    Hits h = r.search("open a file", 1);
    cout << h.names[0] << "\n";           // files.md
    return 0;
}
```

Words are lower-case letters, digits and `_`. Text without spaces (Thai) is cut into pairs of characters, so a Thai question finds a Thai passage. A word in every passage counts for nothing; a rare word counts a lot. `Retrieve` holds arrays, so keep it in a global or pass it by reference, not by value. The tool `ask` (Jcmp-Tools) is built on it.

## About (the header of the library)

```
retrieve 0.1.0 -- search in your own texts (BM25): the documents, the READMEs, the examples.   #import <retrieve>
Retrieve r = Retrieve::make();
r.add("LANGUAGE.md", text_of_the_file);           // cut into passages at blank lines and at lines that start with #
r.build();                                        // once, after the last add
Hits h = r.search("how do I open a file", 3);     // the best 3 passages
for i in 0..h.n { jout << h.names[i] << "  " << h.scores[i] << "\n" << h.texts[i] << "\n"; }
Words are lower-case letters and digits (and _); Thai and other text without spaces is cut into pairs of characters, so a Thai question finds a Thai passage.
A word that is in every passage counts for nothing; a word that is in few passages counts a lot (BM25 with k1 = 1.5, b = 0.75).
```

## Example

File `examples/retrieve.jex`; build and run it:

```
jexcmp examples/retrieve.jex -o retrieve && ./retrieve
```

```jex
// search three short texts
#import <stdlib>
#import <retrieve>

fnv main() {
    Retrieve r = Retrieve::make();
    r.add("files.md", "How to open a file and read the text in it.");
    r.add("loops.md", "A loop repeats a block while a condition holds.");
    r.add("net.md", "A socket connects two programs over a network.");
    r.build();
    Hits h = r.search("open a file", 1);
    for i in 0..h.n { jout << h.names[i] << ": " << h.texts[i] << "\n"; }
}
```

What it prints:

```
files.md: How to open a file and read the text in it.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Hits`

| field | type | what it is |
|---|---|---|
| `names` | `String[]` |  |
| `texts` | `String[]` |  |
| `scores` | `double[]` |  |
| `n` | `i64` |  |

### struct `Retrieve`

| field | type | what it is |
|---|---|---|
| `pname` | `String[]` | the document of a passage |
| `ptext` | `String[]` |  |
| `pstart` | `i64[]` | the passage p has the terms tok[pstart[p] .. pstart[p + 1] - 1] |
| `tok` | `i64[]` |  |
| `ids` | `Map<String, i64>` | a term -> its number |
| `df` | `i64[]` | in how many passages a term is |
| `nterms` | `i64` |  |
| `avglen` | `double` |  |
| `built` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `Retrieve::make()` | `Retrieve` |  |
| `x.term_id(String t, bool create)` | `i64` |  |
| `x.terms_of(String text, i64[] out, bool create)` | `void` | the terms of a text, pushed into out (as term numbers; unknown terms are made when create is true, else skipped) |
| `x.push_term(String w, i64[] out, bool create)` | `void` |  |
| `x.flush_run(String[] run, i64[] out, bool create)` | `void` | pairs of the characters of a run (one character alone when the run has one) |
| `x.add_passage(String doc, String text)` | `void` |  |
| `x.add(String doc, String text)` | `void` | a document is cut into passages at blank lines and before every line that starts with # |
| `x.build()` | `void` |  |
| `x.search(String query, i64 k)` | `Hits` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## Memory

`Retrieve` and `Hits` free themselves; they are moved, not copied.

## What it is

Search in your own texts (BM25): documents, READMEs, examples. Thai text without spaces is cut into pairs of characters so a Thai question finds a Thai passage.

## The first minute

```
#import <retrieve>
Retrieve r = Retrieve::make();
r.add("a.md", text);
r.build();
Hits h = r.search("how do I open a file", 3);
```

## The calls you need

| call | gives |
|---|---|
| `Retrieve::make()` | an empty index |
| `r.add(name, text)` | cut into passages at blank lines and `#` lines |
| `r.build()` | once, after the last `add` |
| `r.search(question, n)` | `Hits`: `names`, `scores`, `texts`, `n` |

## Mistakes that people make

* Call `build()` after the last `add` and before `search`.
* A word that is in every passage counts for nothing.
* It matches words, not meaning.

## Cost

`search` looks at the passages that share a word with the question.
