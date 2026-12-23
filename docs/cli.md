# `<cli>` — which word was meant when a command line has a wrong word

Version 0.2.1 · source: [`libs/cli.j`](../libs/cli.j) · license MPL-2.0

## Install and use

```
jex install cli        # fetch it (once)
jex list         # every library; a * marks the ones installed
jex remove cli         # take it away
```

In your program:

```
#import <cli>
```

Build: `jexcmp program.jex -o program`

The wrong-word part of the command line standard: `Cli::cost` and `Cli::nearest` find the word that was meant (at most 2 letters away), `Cli::wrong` prints the message of one level (command, subcommand, flag, value) with the marks under the word, the near word and the valid ones, and returns the exit code 2.

## About (the header of the library)

```
cli 0.2.1 -- the wrong-word part of the command line standard: which word was meant, and which level is wrong.   #import <cli>   (license: MPL-2.0)
using Cli;   // the short form: then write the calls without Cli::   (the full form Cli::name(...) always works)
Cli::cost("lsit", "list")              // letters to add, drop, change or swap to get one word from the other (99 when a word has more than 40 letters)
Cli::nearest("lsit", "list add login") // the word of the list that was probably meant, "" when none is near (2 letters away; 1 for words up to 3 letters)
Cli::wrong("simucli", Cli::SUB(), "simucli distro", "lsit", "list add login", "simucli help distro")   // prints the message to jerr, returns 2
Cli::wrap(text, 38)                    // the text with every line cut at a space so that it is at most 38 columns (the indent of a line is kept for its next lines)
The levels: Cli::COMMAND(), Cli::SUB(), Cli::FLAG(), Cli::VALUE(). The message names the level, marks the word with ^ and lists what is valid there.
```

## Example

File `examples/cli.jex`; build and run it:

```
jexcmp examples/cli.jex -o cli && ./cli
```

```jex
// a wrong word in a command line: which one was meant
#import <stdlib>
#import <cli>

fnv main() {
    jout << "near: " << Cli::nearest("lsit", "list add login remove") << "\n";
    i64 code = Cli::wrong("demo", Cli::FLAG(), "demo distro add", "--frm", "--from --yes --help", "demo help distro");
    jout << "exit code: " << code << "\n";
}
```

What it prints:

```
near: list
exit code: 2
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `Cli`

| call | gives | what it does |
|---|---|---|
| `Cli::COMMAND()` | `i64` |  |
| `Cli::SUB()` | `i64` |  |
| `Cli::FLAG()` | `i64` |  |
| `Cli::VALUE()` | `i64` |  |
| `Cli::cols(String s)` | `i64` | the columns that a letter takes: 0 for a combining mark (Thai above / below marks), else 1 (a wide letter counts 1: the width of the CJK is not looked at) |
| `Cli::wrap(String text, i64 width)` | `String` | the text with each line cut at a space so that no line is longer than width columns (a word longer than width stays whole); the spaces that start a line are kept for the lines that come from it |
| `Cli::cost(String a, String b)` | `i64` |  |
| `Cli::nearest(String w, String words)` | `String` | words are separated by one space |
| `Cli::wrong(String tool, i64 level, String before, String word, String words, String help)` | `i64` | tool: the program; level: Cli::COMMAND ...; before: the words before the wrong one ("simucli distro", for a flag the command path); word: the wrong word; words: the valid ones at this level; help: the line "see: ..." |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)

## What it is

The wrong-word part of the command line standard: which word was meant, and which level (command, subcommand, flag, value) is wrong. The message marks the word with `^` and lists what is valid there.

## The first minute

```
#import <cli>
jout << Cli::nearest("lsit", "list add login") << "\n";   // list
```

## The calls you need

| call | gives |
|---|---|
| `Cli::cost(a, b)` | letters to change to get one word from the other |
| `Cli::nearest(word, list)` | the word probably meant, or "" |
| `Cli::wrong(tool, level, line_before, word, valid_words, help)` | prints the message, returns 2 |
| `Cli::wrap(text, width)` | cut at spaces, indent kept |
| `Cli::COMMAND() SUB() FLAG() VALUE()` | the levels |
| `Cli::window(title, body, width, style)` | a box with a title; the body is wrapped; styles single double round heavy ascii |
| `Cli::beside(a, b, gap)` | two blocks side by side |
| `Cli::pad` `centre` `clip` `width` | by the columns on a terminal (Thai, CJK, emoji) |
| `CliScreen::make(w, h)` | a screen of cells: `look(style, colour)` `window(x, y, w, h, title, body)` `text(x, y, s, colour)` `fill(...)` `render()` `free()`; windows overlap, the later is on top |

## Mistakes that people make

* `wrong` returns 2: use it as the exit code of the tool.
* A word is "near" at 2 letters away (1 for words up to 3 letters): a very different word gets no suggestion.
* For a general measure of likeness use `<fuzzy>`.

## Memory

Small Strings.

## Cost

`cost` is the product of two word lengths (at most 40 letters each).

## Windows

File `examples/cli_windows.jex` (colours are left out here):

```jex
// text windows: boxes with titles that overlap on a screen of cells, in colour
#import <stdlib>
#import <cli>
fnv main() {
    CliScreen sc = CliScreen::make(44, 10);
    sc.look("round", "36");
    sc.window(0, 0, 26, 7, "Files", "a.txt\nb.txt\nสวัสดี 日本語\nc.txt\nd.txt\ne.txt\nf.txt");
    sc.look("double", "33");
    sc.window(16, 4, 28, 5, "Log", "started and ready for work");
    sc.text(2, 9, "q: quit  ก็ ok", "1");
    jout << sc.render() << "\n";
    sc.free();
}
```

Output:

```
╭─ Files ────────────────╮                  
│ a.txt                  │                  
│ b.txt                  │                  
│ สวัสดี 日本語            │                  
│ c.txt         ╔═ Log ════════════════════╗
│ d.txt …       ║ started and ready for    ║
╰───────────────║ work                     ║
                ║                          ║
                ╚══════════════════════════╝
  q: quit  ก็ ok                             
```
