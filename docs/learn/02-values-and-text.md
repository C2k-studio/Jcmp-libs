# 1.2 Numbers and text

For: someone new to the language. Subject: Language. Assumes: lesson 1.
Next: [03-decisions-and-loops](03-decisions-and-loops.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** What does `"hello".slice(1, 3)` give? Check it.

## Read

`+ - * / %` work on whole numbers (`/` drops the fraction: `7 / 2` is 3; `%` is the rest). A `double` has a fraction; `(int)` cuts it to a whole number. A `String` knows its `len`, can `slice(from, to)` (the end is not included), `find` a part (the place, or -1), `split` at a separator and turn digits into a number with `to_int()`.

## Show

```jex
void main() {
    int a = 7;
    int b = 2;
    jout << a + b << " " << a - b << " " << a * b << " " << a / b << " " << a % b << "\n";
    double d = 2.5;
    jout << (int)(d * 4.0) << "\n";
    String s = "hello world";
    jout << s.len << " " << s.slice(0, 5) << " " << s.find("world") << " " << "42".to_int() + 1 << " " << s.split(" ").len << "\n";
}
```

Run it: `jexcmp 02-values-and-text.jex -o prog && ./prog`. The output is:

```text
9 5 14 3 1
10
11 hello 6 43 2
```
