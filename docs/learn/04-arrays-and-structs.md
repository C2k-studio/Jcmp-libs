# 2.5 Arrays, structs and enums

For: someone new to the language. Subject: Language. Assumes: lesson 3.
Next: [05-functions-and-memory](05-functions-and-memory.md)

## Teach

1. Save the program of the Show part as a `.jex` file and compile it with `jexcmp`.
2. Read the Read part line by line and match it with the code.
3. Work out the output by hand before you run it, then compare with the output shown.
4. Do the exercise below.

**Exercise:** Add a field `int z` to `Point` and print it.

## Read

`int[] a = arr(4)` makes a growing array (the 4 is the first room); `push` adds, `a[i]` reads, `a.len` counts. A `struct` groups values; `Point p = {1, 2}` fills it in the order of its fields. An `enum class` is a list of names: `Color::Blue`. Memory that you made with `arr` is given back with `free()`.

## Show

```jex
struct Point { int x; int y; }
enum class Color { Red, Green, Blue };

void main() {
    int[] a = arr(4);
    a.push(10);
    a.push(20);
    a.push(30);
    int sum = 0;
    for i in 0..a.len { sum += a[i]; }
    Point p = {1, 2};
    p.x = 5;
    Color c = Color::Blue;
    String name = "none";
    if c == Color::Blue { name = "blue"; }
    jout << a.len << " " << sum << " " << p.x + p.y << " " << name << "\n";
    a.free();
}
```

Run it: `jexcmp 04-arrays-and-structs.jex -o prog && ./prog`. The output is:

```text
3 60 7 blue
```
