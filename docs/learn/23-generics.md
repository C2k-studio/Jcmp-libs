# 2.9 One function for many types: generics

For: someone new to the language. Subject: Language. Assumes: lesson 22.
Next: [24-interfaces](24-interfaces.md)

## Teach

1. Save the program as `generic.jex`.
2. `largest<T>` has a type parameter `T` in `<>` after its name.
3. Call it with whole numbers and with doubles: the compiler works out `T` from the arguments.
4. Make a `Pair<int, double>`: a struct always has its types written.

**Exercise:** Write `T smallest<T>(T a, T b)` and use it on two doubles.

## Read

Without generics you would write `largest_int` and `largest_double`, the same text twice. A generic is written once and the compiler makes one real copy for every combination you use (`largest<int>` becomes the function `largest__int`), so there is no run-time cost. The types must agree: `largest(1, 2.5)` is an error, because `T` cannot be both; write `largest<double>(1.0, 2.5)` or cast. A generic must be written before the first place that uses it.

## Show

```jex
T largest<T>(T a, T b) { if a > b { return a; } return b; }
struct Pair<A, B> { A first; B second; }

void main() {
    jout << largest(3, 9) << " " << largest<int>(12, 4) << " " << largest(2.5, 1.5) << "\n";
    Pair<int, double> p = {1, 2.5};
    p.first = p.first + 10;
    jout << p.first << " " << p.second << "\n";
}
```

Run it: `jexcmp 23-generics.jex -o prog && ./prog`. The output is:

```text
9 12 2.500000
11 2.500000
```

`largest(3, 9)` is 9; `largest<int>(12, 4)` is 12 (the type written); `largest(2.5, 1.5)` is 2.5, and a `double` prints with six decimals. The pair starts as `{1, 2.5}`, the first part gets 10 more: 11 and 2.500000.
