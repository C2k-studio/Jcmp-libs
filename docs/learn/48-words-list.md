# 3.10 The words you may not use as names

For: someone new to the language. Subject: the reserved words. Assumes: lesson 1.3.
Next: the chapters of Part 4 and Part 5 (data and structure), or the page of each library (`docs/NAME.md`)

## Teach

1. Save the program as `names.jex`.
2. Read the table in the Read part: it lists every reserved word of the four groups (107 words).
3. Check that none of the names in the program is in the table: `loop_count`, `total_size`, `name_text`.
4. Pick three names of your own program and look them up.

**Exercise:** Look for the words `test`, `view`, `new` in the table and read what the compiler says about them.

## Read

The language reserves 107 words in four groups: the words of the language (58), the types (29), the names that are built in (20) and the lines that begin with `#` (10). The list is made from what the compiler itself prints (`jexcmp -words`), so it does not go out of date. The rule: **do not use any of them as a name of a variable, a function or a struct.** What the compiler does today is a different thing, and I tried it: a program with `int WORD = 1;` and `jout << WORD;` for each word compiled and ran for all of them except `sizeof` (this was jexcmp 1.2.49.12). So the compiler accepts many of the words as names, but the standard says they are reserved, a later compiler may refuse them, and a program that uses them is hard to read: keep to the rule. A good name has two words: `loop_count`, not `loop`.

| group | word | tried as a variable name |
|---|---|---|
| words of the language | `pool` | accepted |
| words of the language | `if` | accepted |
| words of the language | `else` | accepted |
| words of the language | `while` | accepted |
| words of the language | `for` | accepted |
| words of the language | `in` | accepted |
| words of the language | `return` | accepted |
| words of the language | `break` | accepted |
| words of the language | `continue` | accepted |
| words of the language | `switch` | accepted |
| words of the language | `case` | accepted |
| words of the language | `default` | accepted |
| words of the language | `struct` | accepted |
| words of the language | `enum` | accepted |
| words of the language | `class` | accepted |
| words of the language | `itf` | accepted |
| words of the language | `using` | accepted |
| words of the language | `module` | accepted |
| words of the language | `import` | accepted |
| words of the language | `defer` | accepted |
| words of the language | `try` | accepted |
| words of the language | `catch` | accepted |
| words of the language | `throw` | accepted |
| words of the language | `new` | accepted |
| words of the language | `delete` | accepted |
| words of the language | `true` | accepted |
| words of the language | `false` | accepted |
| words of the language | `null` | accepted |
| words of the language | `sizeof` | refused |
| words of the language | `export` | accepted |
| words of the language | `operator` | accepted |
| words of the language | `loop` | accepted |
| words of the language | `local` | accepted |
| words of the language | `fn` | accepted |
| words of the language | `fnv` | accepted |
| words of the language | `fnf` | accepted |
| words of the language | `fnd` | accepted |
| words of the language | `move` | accepted |
| words of the language | `view` | accepted |
| words of the language | `xor` | accepted |
| words of the language | `shl` | accepted |
| words of the language | `shr` | accepted |
| words of the language | `self` | accepted |
| words of the language | `test` | accepted |
| words of the language | `naked` | accepted |
| words of the language | `frame` | accepted |
| words of the language | `interrupt` | accepted |
| words of the language | `align` | accepted |
| words of the language | `abi` | accepted |
| words of the language | `device` | accepted |
| words of the language | `register` | accepted |
| words of the language | `clobber` | accepted |
| words of the language | `raw` | accepted |
| words of the language | `asm` | accepted |
| words of the language | `reg` | accepted |
| words of the language | `goto` | accepted |
| words of the language | `fnos` | accepted |
| words of the language | `packed` | accepted |
| types | `int` | accepted |
| types | `i64` | accepted |
| types | `i32` | accepted |
| types | `i16` | accepted |
| types | `i8` | accepted |
| types | `u8` | accepted |
| types | `u16` | accepted |
| types | `u32` | accepted |
| types | `u64` | accepted |
| types | `double` | accepted |
| types | `float` | accepted |
| types | `flt` | accepted |
| types | `f32` | accepted |
| types | `f64` | accepted |
| types | `bool` | accepted |
| types | `char` | accepted |
| types | `void` | accepted |
| types | `str` | accepted |
| types | `String` | accepted |
| types | `f32x4` | accepted |
| types | `f64x2` | accepted |
| types | `i32x4` | accepted |
| types | `i64x2` | accepted |
| types | `i8x16` | accepted |
| types | `vec2` | accepted |
| types | `vec3` | accepted |
| types | `vec4` | accepted |
| types | `mat3` | accepted |
| types | `mat4` | accepted |
| built-in names | `jout` | accepted |
| built-in names | `jin` | accepted |
| built-in names | `jerr` | accepted |
| built-in names | `nl` | accepted |
| built-in names | `stg` | accepted |
| built-in names | `arr` | accepted |
| built-in names | `alloc` | accepted |
| built-in names | `free` | accepted |
| built-in names | `Mem` | accepted |
| built-in names | `Fs` | accepted |
| built-in names | `Dir` | accepted |
| built-in names | `Env` | accepted |
| built-in names | `Sys` | accepted |
| built-in names | `Reg` | accepted |
| built-in names | `Syscall` | accepted |
| built-in names | `Bit` | accepted |
| built-in names | `Cpu` | accepted |
| built-in names | `Atomic` | accepted |
| built-in names | `Cache` | accepted |
| built-in names | `Pool` | accepted |
| lines with # | `#import` | not tried (a line that begins with #) |
| lines with # | `#if` | not tried (a line that begins with #) |
| lines with # | `#reserve` | not tried (a line that begins with #) |
| lines with # | `#multitask` | not tried (a line that begins with #) |
| lines with # | `#multithread` | not tried (a line that begins with #) |
| lines with # | `#target` | not tried (a line that begins with #) |
| lines with # | `#start` | not tried (a line that begins with #) |
| lines with # | `#define` | not tried (a line that begins with #) |
| lines with # | `#!library` | not tried (a line that begins with #) |
| lines with # | `#!nostd` | not tried (a line that begins with #) |

## Show

```jex
void main() {
    int loop_count = 3;
    int total_size = loop_count * 2;
    String name_text = "ok";
    jout << name_text << " " << total_size << "\n";
}
```

Run it: `jexcmp 48-words-list.jex -o prog && ./prog`. The output is:

```text
ok 6
```

The three names are made of two words each, none is in the list: the program prints `ok` and 6 (3 * 2).
