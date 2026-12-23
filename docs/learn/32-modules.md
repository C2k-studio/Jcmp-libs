# 2.17 Splitting a program: modules

For: someone new to the language. Subject: Language. Assumes: lesson 6.
Next: [33-processes](33-processes.md)

## Teach

1. Make a folder with two files: `greeting.j` (below) and `modules.jex` (the program of the Show part).
2. `#import "greeting"` (with quotes) means your own file `greeting.j` next to the program; `#import <name>` is a library found by name.
3. Compile `modules.jex` only: the compiler finds `greeting.j` itself.
4. Check by hand: `greet("Ann")` and `twice(21)`.

**Exercise:** Add a function `shout(String s)` to `greeting.j` and call it from the program.

## Read

A program that grows needs more than one file. Put the functions that belong together in a file of their own and import it: the program that uses them stays short, and the module can be used by other programs. The compiler looks for `"name"` next to the file that imports it (then in the `-I` folder), and for `<name>` in `-I`, in `J2K_PATH`, in `~/.j2k/lib` and in the folder of the compiler. A library of this repository is just a module that others can install with `jex install`. The module of this lesson is the file `examples/learn/greeting.j`:

```jex
String greet(String name) { return "Hello, " + name + "!"; }
int twice(int x) { return x * 2; }
```

## Show

```jex
#import <stdlib>
#import "greeting"

void main() {
    jout << greet("Ann") << " " << twice(21) << "\n";
}
```

Run it: `jexcmp 32-modules.jex -o prog && ./prog`. The output is:

```text
Hello, Ann! 42
```

`greet("Ann")` builds `Hello, Ann!` and `twice(21)` is 42; both functions live in the other file.
