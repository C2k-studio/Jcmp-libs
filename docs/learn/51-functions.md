# 2.4 Functions: fn, fnv, => and default arguments

For: someone new to the language. Subject: Language. Assumes: lesson 5.
Next: [52-pointers](52-pointers.md)

## Teach

1. Save the program as `funcs2.jex`.
2. `fn` returns an `int`; `fnv` returns nothing; `=>` makes a function of one expression, also for a method.
3. Default arguments: `add(1)` is `add(1, 10, 100)`; a parameter without a default cannot come after one with a default.
4. Work out the five numbers by hand, then run.

**Exercise:** Give `sq` a second form `cube` with `=>` and print `cube(3)`.

## Read

A function has a result type, a name, parameters and a body. `fn` and `fnv` are short ways to write `int` and `void` at the start. When the body is just one expression, write `=> expression;` instead of braces. The last parameters may have a default (a constant: a number, a bool, a char, `null`, an enum member): the caller may leave them out and the compiler puts the value in. A function may be used above the place where it is written. Parameters are copied (a struct is copied too): give the address with `@x` and take `T^` when the function must change the caller's variable (chapter 2.13).

## Show

```jex
fn add(int a, int b = 10, int c = 100) { return a + b + c; }
fn sq(int a) => a * a;

struct Box {
    int w;
    int h;
    fn area(self) => self.w * self.h;
}

fnv hello(str who) { jout << "hello " << who << "\n"; }

void main() {
    hello("fn");
    Box b = {3, 4};
    jout << add(1) << " " << add(1, 2) << " " << add(1, 2, 3) << " " << sq(7) << " " << b.area() << "\n";
}
```

Run it: `jexcmp 51-functions.jex -o prog && ./prog`. The output is:

```text
hello fn
111 103 6 49 12
```

`hello("fn")` prints `hello fn`. `add(1)` is 1 + 10 + 100 = 111; `add(1, 2)` is 1 + 2 + 100 = 103; `add(1, 2, 3)` is 6; `sq(7)` is 49; the box 3 by 4 has area 12.
