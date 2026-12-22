# `<bpe>` — a tokenizer that learns its words from a text (byte pair encoding)

Version 0.1.0 · source: [`libs/bpe.j`](../libs/bpe.j) · license MPL-2.0

## Install and use

```
jex install bpe        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove bpe         # take it away
```

In your program:

```
#import <bpe>
```

Build: `jexcmp program.jex -o program`

## What it is

Byte pair encoding for language models: learn pieces from a text, turn text into numbers (bytes are 0..255, each learned merge makes the next number) and back, and save the merges as text. Checked against a plain Python version of the method.

## The first minute

```
#import <bpe>
Bpe t = Bpe::train("low lower lowest low low newer newest", 12);
i64[] ids = t.encode("lowest");
jout << t.decode(ids) << "\n";   // lowest
```

## The calls you need

| call | what it does |
|---|---|
| `Bpe::train(text, merges)` | learn at most `merges` merges |
| `t.encode(s)` `t.decode(ids)` | text to numbers and back (any bytes) |
| `t.vocab_size()` `t.piece(id)` | 256 + merges / the bytes of a number |
| `t.save()` `Bpe::load(text, @ok)` | the merges as text and back |

## Mistakes that people make

* The text is not cut into words first: a piece may span a space.
* Training stops early when no pair occurs twice.
* `load` refuses a merge that uses a number that does not exist yet (ok is false).
* Call `free()` on a `Bpe` you made.

## Memory

Two arrays of one number for each merge.

## Cost

Training costs rounds x the length of the text; `encode` costs merges x the length.

## See also

`<xtorch>`, `<llama>`, `<dataset>`, `<utf8>`.

## About (the header of the library)

```
bpe 0.1.0 -- a tokenizer that learns its words from a text: byte pair encoding (bytes 0..255, then each merge makes a new number), to feed a language model.   #import <bpe>   (license: MPL-2.0)
  using Bpe;   // the short form: then write the calls without Bpe::   (the full form Bpe::name(...) always works)
  Bpe t = Bpe::train(text, 300);                   // learn at most 300 merges from a text: the numbers 0..255 are the bytes, 256.. the merged pieces (fewer when no pair is left that occurs twice)
  i64[] ids = t.encode("hello world");              // the text as numbers (the merges are applied in the order they were learned)
  String back = t.decode(ids);                      // the text again: decode(encode(s)) is s, for any bytes
  t.vocab_size();   t.piece(300);                   // 256 + the merges / the bytes of a number
  String saved = t.save();   Bpe u = Bpe::load(saved, @ok);      // the merges as text, one pair of numbers on each line
Each round counts every pair of neighbours in the whole text (overlaps counted: "aaa" has the pair aa twice), takes the pair that occurs most (the smallest pair on a tie: the same text always gives the
same merges), and writes it as a new number everywhere, left to right. The text is not cut into words first, so a piece may span a space. Cost: rounds * length of the text.
```

## Example

File `examples/bpe.jex`; build and run it:

```
jexcmp examples/bpe.jex -o bpe && ./bpe
```

```jex
// learn the pieces of a text and turn text into numbers for a language model
#import <stdlib>
#import <bpe>

fnv main() {
    Bpe t = Bpe::train("low lower lowest low low newer newest", 12);
    jout << "vocabulary " << t.vocab_size() << "\n";
    i64[] ids = t.encode("lowest");
    for i in 0..ids.len { jout << ids[i] << " "; }
    jout << "\n" << t.decode(ids) << "\n";
}
```

Output:

```
vocabulary 265
257 264 
lowest
```
