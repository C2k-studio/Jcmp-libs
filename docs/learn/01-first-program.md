# Your first program

For: someone new to the language. Assumes: nothing: a phone or a computer with `jexcmp`.
Next: [02-values-and-text](02-values-and-text.md)

Every program starts at `main`. `jout << ...` writes text; `<<` chains the pieces. A `String` is text in double quotes; `int` is a whole number. `\n` is a new line.

```jex
void main() {
    String name = "Jex";
    int n = 3;
    jout << "Hello, " << name << "! " << n << " times\n";
}
```

Run it: `jexcmp 01-first-program.jex -o prog && ./prog`. The output is:

```text
Hello, Jex! 3 times
```

**Try:** Change `n` and the name, run again. Then remove the `\n` and see what changes.
