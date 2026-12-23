# 3.9 Reserved words: the lines that begin with #

For: someone new to the language. Subject: the reserved words. Assumes: lesson 1.3.
Next: [48-words-list](48-words-list.md)

## Teach

1. Save the program as `config.jex`.
2. `#define LIMIT 4` makes a constant; `#if LIMIT > 3` keeps one of two texts; the other is not read at all.
3. Say which `mode()` is made and what the program prints.
4. Change `LIMIT` to 2 and say what changes.

**Exercise:** Add `#if DEBUG == 1` with a line that prints `debug` and build with `jexcmp -d`.

## Read

A line that begins with `#` is for the compiler, not for the program. `#import` takes a file or a library; `#define NAME value` makes a name for a value or a text; `#if ... #else ... #end` keeps one part of the text and does not even read the other, so it can hold code that does not compile on this machine; the compiler also knows `ARCH`, `VERSION`, `POINTER_BITS`, `BIG_ENDIAN` and `DEBUG`. The others are for special builds: `#reserve` (keep registers), `#multitask` and `#multithread` (run a loop as tasks or threads), `#target` (the block of a machine), `#start` (the first function), `#!library` (this file makes a library), `#!nostd` (no runtime).

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `#import` | take a file or a library | used in the lessons 1.4 and after |
| `#if` | compile only when a condition is true | used in the Show part (with `#else` and `#end`) |
| `#reserve` | keep registers for your own use | a special build (see LANGUAGE.md; not run here) |
| `#multitask` | run a loop as tasks | a special build (see LANGUAGE.md; not run here) |
| `#multithread` | run a loop on threads | a special build (see LANGUAGE.md; not run here) |
| `#target` | the block of a machine (the same as `fnos`) | a special build (see LANGUAGE.md; not run here) |
| `#start` | the function where the program starts | a special build (see LANGUAGE.md; not run here) |
| `#define` | a name for a value or a text | used in the Show part |
| `#!library` | this file makes a library | a special build (see LANGUAGE.md; not run here) |
| `#!nostd` | no runtime in this file | a special build (see LANGUAGE.md; not run here) |

## Show

```jex
#define LIMIT 4

#if LIMIT > 3
fn mode() { return 1; }
#else
fn mode() { return 2; }
#end

void main() {
    jout << LIMIT << " " << mode() << "\n";
}
```

Run it: `jexcmp 47-words-directives.jex -o prog && ./prog`. The output is:

```text
4 1
```

`LIMIT` is 4, which is more than 3, so the first `mode()` (1) is the one that exists. The program prints 4 and 1.
