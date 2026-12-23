# 1.3 Decisions and loops

For: someone new to the language. Subject: Language. Assumes: lesson 2.
Next: [04-arrays-and-structs](04-arrays-and-structs.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Make the first loop print only the odd numbers.

## Read

`if cond { ... } else { ... }` needs no brackets around the condition. `for i = 0 < 5; i++` counts from 0 while `i < 5`. `for k in 1..4` counts 1, 2, 3 (the end is not included). `while` repeats while its condition is true. `+=` adds to a variable.

## Show

```jex
void main() {
    for i = 0 < 5; i++ {
        if i % 2 == 0 { jout << i << " even\n"; } else { jout << i << " odd\n"; }
    }
    int total = 0;
    for k in 1..4 { total += k; }
    int w = 10;
    while w > 1 { w = w / 2; }
    jout << total << " " << w << "\n";
}
```

Run it: `jexcmp 03-decisions-and-loops.jex -o prog && ./prog`. The output is:

```text
0 even
1 odd
2 even
3 odd
4 even
6 1
```
