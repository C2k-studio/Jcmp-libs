# 3.6 Reserved words: the machine

For: someone new to the language. Subject: the reserved words. Assumes: lesson 1.3.
Next: [45-words-types](45-words-types.md)

## Teach

1. Save the program as `layout.jex`.
2. A struct has the size of its fields plus the filling that makes each field start where the CPU likes it.
3. Work out both sizes by hand: `u8` + `u32` loose (1, filling 3, 4 = 8) and packed (1 + 4 = 5).
4. Run it, then read the table: the other words are for kernels and drivers.

**Exercise:** Add a `u16` field to both structs and work out the new sizes.

## Read

These words are for the author of a kernel, a driver or a program that talks to the hardware: `naked` (a function with no prologue), `frame` (a record of saved registers), `interrupt` (a function the CPU calls), `abi` (your own calling convention), `device` (hardware registers as data), `register` and `clobber` and `reg` (use registers yourself), `raw` (a machine word as it is), `asm` (lines of assembly) and `fnos` (the block of an operating system). They need the right machine, so these chapters do not run them (LANGUAGE.md has the sections). Two of the words are safe on every machine and are shown: `packed` and `align(N)`.

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `naked` | a function with no prologue or epilogue (you write all of it) | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `frame` | a record of saved registers, `frame Context { x19..x30; sp; }` | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `interrupt` | a function that the CPU calls on an interrupt (saves x0..x18, ends with `eret`) | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `align` | `align(N)`: place a function or a value at a multiple of N | used in the Show part |
| `abi` | your own calling convention for system calls | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `device` | hardware registers as data | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `register` | `register { }`: a block that uses the registers itself | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `clobber` | the registers an `asm` block changes | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `raw` | `raw<u32>[0x...]`: a machine word written as it is | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `asm` | `asm { }`: lines of assembly | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `reg` | a register name, only before `<` (`reg<int x19>`) | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `fnos` | `fnos NAME { ... }`: the block of an operating system | machine-specific: not run in these chapters (LANGUAGE.md has its section; it needs the right CPU or a bare machine) |
| `packed` | `packed struct`: no filling between the fields | used in the Show part |

## Show

```jex
packed struct Hdr { u8 a; u32 b; }
struct Loose { u8 a; u32 b; }
align(16) i64 g;

void main() {
    jout << sizeof(Hdr) << " " << sizeof(Loose) << "\n";
}
```

Run it: `jexcmp 44-words-lowlevel.jex -o prog && ./prog`. The output is:

```text
5 8
```

The packed struct is 5 bytes; the loose one with the same fields is 8 (3 bytes of filling after the `u8`). `align(16)` put the global `g` at an address that is a multiple of 16 (it prints nothing, it only has to compile and link).
