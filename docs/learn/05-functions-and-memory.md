# Functions, pointers and memory

For: someone new to the language. Assumes: lesson 4.
Next: [06-using-libraries](06-using-libraries.md)

A function has a type, a name and parameters; `return` gives a value. Parameters are copied: to let a function change your variable, give its address with `@n` and take it as `int^ v` (a pointer; `v[0]` is the value it points to). A `String` you build with `+` owns its memory: give it back with `free()` when you do not need it any more (a program run with `jexcmp -d` tells you what you forgot).

```jex
int square(int x) { return x * x; }
void bump(int^ v) { v[0] = v[0] + 1; }

void main() {
    int n = 4;
    bump(@n);
    jout << square(n) << "\n";
    String s = "ab";
    String t = s + "cd";
    jout << t << " " << t.len << "\n";
    s.free();
    t.free();
}
```

Run it: `jexcmp 05-functions-and-memory.jex -o prog && ./prog`. The output is:

```text
25
abcd 4
```

**Try:** Write `void twice(int^ v)` that doubles a number.
