# 2.12 Functions as values: lambdas

For: someone new to the language. Subject: Language. Assumes: lesson 5.
Next: [31-inheritance](31-inheritance.md)

## Teach

1. Save the program as `lambda.jex`.
2. A lambda is a function without a name: the result type, the parameters, the body: `int(int a, int b) { return a + b; }`.
3. Pass one to a function that wants a function pointer `int(int, int)^`, and keep one in a variable `int(int)^ twice`.
4. Call `twice(5)` and `hello()` like ordinary functions.

**Exercise:** Write a lambda that returns the larger of two numbers and pass it to `apply`.

## Read

Sometimes the thing you want to pass is a piece of behaviour: how to compare two items, what to do when a button is pressed. A lambda lets you write it right where you use it. Remember what it is: an ordinary function with a made-up name, so it **cannot use the local variables around it**; it can use its parameters and globals. If you need data, pass it as a parameter or keep it in a struct.

## Show

```jex
int apply(int(int, int)^ f, int x, int y) { return f(x, y); }

void main() {
    jout << apply(int(int a, int b) { return a + b; }, 3, 4) << "\n";
    int(int)^ twice = int(int x) { return x * 2; };
    jout << twice(5) << "\n";
    void()^ hello = void() { jout << "hi\n"; };
    hello();
}
```

Run it: `jexcmp 30-lambdas.jex -o prog && ./prog`. The output is:

```text
7
10
hi
```

`apply` calls the lambda with 3 and 4: 7. `twice(5)` is 10. `hello()` prints `hi`.
