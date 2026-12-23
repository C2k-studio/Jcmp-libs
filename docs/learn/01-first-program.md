# 1.1 Your first program

For: someone new to the language. Subject: Language. Assumes: nothing: a phone or a computer with `jexcmp`.
Next: [02-values-and-text](02-values-and-text.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Change `n` and the name, run again. Then remove the `\n` and see what changes.

## Read

Every program starts at `main`. `jout << ...` writes text; `<<` chains the pieces. A `String` is text in double quotes; `int` is a whole number. `\n` is a new line.

## Show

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
