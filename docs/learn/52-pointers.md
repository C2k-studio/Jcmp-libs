# 2.13 Pointers and function pointers

For: someone new to the language. Subject: Language. Assumes: lesson 5.
Next: [53-strings](53-strings.md)

## Teach

1. Save the program as `pointers.jex`.
2. `int^ p = @x;` is a pointer to `x`; `p^` is the value it points to; `q[2]` indexes in elements.
3. `int(int, int)^ op = add;` is a pointer to a function; `op(3, 4)` calls it.
4. Work out the five outputs by hand, then run.

**Exercise:** Write `void swap(int^ a, int^ b)` and swap two variables.

## Read

`^` after a type means a pointer to it; `@` takes the address of a variable, an element (`@a[i]`) or a field (`@s.f`); `p^` is the thing pointed to. A pointer lets a function change a caller's variable and lets two parts of a program share one value; `null` is the pointer that points nowhere, and using it for a value is a bug that a `-d` build stops with a message. There is no `p + 1`: index with `p[i]` (counted in elements). A function's name is a value too: `int(int, int)^` is the type "pointer to a function that takes two ints and gives an int", and the compiler checks the signature when you assign.

## Show

```jex
fn add(int a, int b) { return a + b; }
fn mul(int a, int b) { return a * b; }
fn apply(int(int, int)^ f, int x, int y) { return f(x, y); }

void main() {
    int x = 10;
    int^ p = @x;
    p^ = p^ + 5;
    int a[3];
    int^ q = @a;
    q[2] = 7;
    int(int, int)^ op = add;
    jout << x << " " << a[2] << " " << op(3, 4) << " ";
    op = mul;
    jout << apply(op, 3, 4) << "\n";
    int(int, int)^ none = null;
    if none == null { jout << "empty\n"; }
}
```

Run it: `jexcmp 52-pointers.jex -o prog && ./prog`. The output is:

```text
15 7 7 12
empty
```

`x` was 10 and `p^ = p^ + 5` made it 15. `q[2] = 7` wrote into the array `a`: 7. `op` is `add`: 3 + 4 = 7. Then `op = mul` and `apply(op, 3, 4)` is 12. `none` is `null`, so `empty` is printed.
