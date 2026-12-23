# 3.8 Reserved words: the built-in names

For: someone new to the language. Subject: the reserved words. Assumes: lesson 1.3.
Next: [47-words-directives](47-words-directives.md)

## Teach

1. Save the program as `builtin.jex`; `alloc`, `Dir` and `Env` need `#import <stdlib>` and `using stdlib;`.
2. `alloc(16)` gets 16 bytes; `stg(7)` turns a number into text; `free` gives the bytes back.
3. `Dir::exists(".")` asks if a folder is there; `Env::args()` is the list of the arguments (the first is the program).
4. Run it with no arguments: `Env::args().len` is 1.

**Exercise:** Run it with two arguments and say what the second number is.

## Read

These are names that are already there when you start. `jout`, `jin`, `jerr` and `nl` are the screen, the keyboard, the error output and the new line; `stg` turns a number into text; `arr`, `alloc` and `free` make and give back memory. `Fs`, `Dir`, `Env`, `Sys`, `Mem`, `Reg`, `Syscall`, `Bit`, `Cpu`, `Atomic`, `Cache` and `Pool` are groups of functions (a name, `::`, a function): files, folders, the environment, the system, memory words, registers, bit words, the CPU, atomic operations, caches, pools. Do not use them as your own names: a variable called `Dir` would hide the folder functions.

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `jout` | print | used in the Show part |
| `jin` | read | used in lesson 1.5 |
| `jerr` | print to the error output | used in lesson 1.7 |
| `nl` | a new line | used in the Show part |
| `stg` | a number as text | used in the Show part |
| `arr` | make a growing array | used in the Show part |
| `alloc` | get memory | used in the Show part |
| `free` | give memory back | used in the Show part |
| `Mem` | memory words (barriers, copy) | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Fs` | files | used in lesson 6.2 (files) |
| `Dir` | folders | used in the Show part |
| `Env` | environment and arguments | used in the Show part |
| `Sys` | system calls and the machine | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Reg` | registers | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Syscall` | a system call | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Bit` | bit words (count, scan, rotate) | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Cpu` | words of the CPU (wait, isb, counter, irq) | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Atomic` | atomic operations | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Cache` | cache words | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Pool` | a pool of objects | built-in name (see LANGUAGE.md; not run in this chapter) |

## Show

```jex
#import <stdlib>
using stdlib;

void main() {
    int^ p = (int^)alloc(16);
    p[0] = 7;
    String s = stg(p[0]);
    jout << s << nl;
    free(p);
    jout << Dir::exists(".") << " " << Env::args().len << nl;
}
```

Run it: `jexcmp 46-words-builtin.jex -o prog && ./prog`. The output is:

```text
7
true 1
```

`stg(7)` is the text `7`. The folder `.` exists, so `true`, and the program has 1 argument (itself).
