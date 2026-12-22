# `<shlex>` — split a command line into words the way a POSIX shell does, and quote a word for a shell

Version 0.1.0 · source: [`libs/shlex.j`](../libs/shlex.j) · license MPL-2.0

## Install and use

```
jex install shlex        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove shlex         # take it away
```

In your program:

```
#import <shlex>
```

Build: `jexcmp program.jex -o program`

## Guide

**Words of a command line.** `Shlex::split(line, @ok)` gives the words; `ok` is false when a quote is open or the text ends with a lone `\`. `Shlex::quote(word)` makes one word safe for a shell; `Shlex::join(words)` quotes and joins, and `split(join(w))` gives `w` back. The rules are those of Python `shlex` in POSIX mode (no comments); the tests compare 273 cases with Python.

## About (the header of the library)

```
shlex 0.1.0 -- split a command line into words the way a POSIX shell does, and quote a word so that a shell reads it back as one word.   #import <shlex>   (license: MPL-2.0)
  using Shlex;   // the short form: then write the calls without Shlex::   (the full form Shlex::name(...) always works)
  bool ok;  String[] w = Shlex::split("cp 'my file' \"a \\\"b\\\"\" x\\ y", @ok);     // cp | my file | a "b" | x y     (ok is false for an open quote or a lone \ at the end)
  String q = Shlex::quote("it's here");          // 'it'"'"'s here'      a word of only safe characters (A-Z a-z 0-9 _ @ % + = : , . / -) is not changed; "" gives ''
  String line = Shlex::join(w);                  // the words quoted and joined by one space: Shlex::split(line) gives the words back
The rules are those of Python shlex.split (POSIX mode, no comments): the blanks are space, tab, CR, LF; 'text' keeps every character; inside "text" a \ escapes only " and \ (another \ stays);
outside quotes a \ escapes the next character (also a blank); '' and "" make an empty word; a word is the pieces next to each other (a'b'"c" is abc). Bytes above 127 go through unchanged.
```

## Example

File `examples/shlex.jex`; build and run it:

```
jexcmp examples/shlex.jex -o shlex && ./shlex
```

```jex
// split a command line like a shell, and quote words back
#import <stdlib>
#import <shlex>

fnv main() {
    bool ok = false;
    String[] w = Shlex::split("cp 'my file' \"a b\" x\\ y", @ok);
    jout << ok << " " << w.len << " words\n";
    for i in 0..w.len { jout << i << ": <" << w[i] << ">\n"; }
    jout << Shlex::quote("it's here") << "\n";
    jout << Shlex::join(w) << "\n";
    Shlex::split("echo 'open", @ok);
    jout << "open quote: ok is " << ok << "\n";
}
```

Output:

```
true 4 words
0: <cp>
1: <my file>
2: <a b>
3: <x y>
'it'"'"'s here'
cp 'my file' 'a b' 'x y'
open quote: ok is false
```

## What it is

Split a command line into words the way a POSIX shell does (the rules of Python `shlex.split`), and quote a word so that a shell reads it back as one word.

## The first minute

```
#import <shlex>
bool ok;
String[] w = Shlex::split("cp 'my file' x", @ok);   // cp | my file | x
jout << Shlex::quote("it's here") << "\n";
```

## The calls you need

| call | gives |
|---|---|
| `split(line, @ok)` | the words; ok false for an open quote or a lone `\` at the end |
| `quote(word)` | the word quoted for a shell (safe words are unchanged) |
| `join(words)` | quoted words joined by a space; `split` gives them back |

## Mistakes that people make

* Quote every word you put in a command line (`quote`/`join`); never join with a plain space.
* No comments, no variables, no `$(...)`: this only cuts words.
* Check `ok`: an open quote gives a partial list.

## Memory

A new array and Strings for the result.

## Cost

One pass over the text.

## See also

`<process>`, `<args>`, `<cli>`.
