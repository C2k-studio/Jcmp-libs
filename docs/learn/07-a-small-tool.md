# 6.1 A small tool

For: someone new to the language. Subject: Libraries. Assumes: lesson 6.
Next: [08-kernel-frames](08-kernel-frames.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Use width 10 and work out the lines by hand first.

## Read

A tool is a program that does one thing to its input. Here `<textwrap>` cuts a text into lines of 16 letters at most (the rules are those of Python's `textwrap`; the expected lines below were checked against it). Replace the fixed text with a text that you read from the command line (`Env::args()`) and you have the tool `fold`.

## Show

```jex
#import <stdlib>
#import <textwrap>

void main() {
    String text = "the quick brown fox jumps over the lazy dog";
    String[] lines = Textwrap::wrap(text, 16);
    for i in 0..lines.len { jout << "> " << lines[i] << "\n"; }
}
```

Run it: `jexcmp 07-a-small-tool.jex -o prog && ./prog` (a library lesson also needs the library: `jex install NAME`, or `J2K_PATH=<clone>/libs`). The output is:

```text
> the quick brown
> fox jumps over
> the lazy dog
```
