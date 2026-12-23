# Decisions and loops

For: someone new to the language. Assumes: lesson 2.
Next: [04-arrays-and-structs](04-arrays-and-structs.md)

`if cond { ... } else { ... }` needs no brackets around the condition. `for i = 0 < 5; i++` counts from 0 while `i < 5`. `for k in 1..4` counts 1, 2, 3 (the end is not included). `while` repeats while its condition is true. `+=` adds to a variable.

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

**Try:** Make the first loop print only the odd numbers.
