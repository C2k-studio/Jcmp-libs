# 3.4 Reserved words: errors and truth

For: someone new to the language. Subject: the reserved words. Assumes: lesson 1.3.
Next: [43-words-functions](43-words-functions.md)

## Teach

1. Save the program as `errors2.jex`.
2. `throw "text"` raises an error; `try { } catch (e) { }` takes it: `e` is the text.
3. The first call is fine, the second throws, and the line after it is never run.
4. `true` and `false` are the two values of a `bool`; a comparison gives one of them.

**Exercise:** Divide 7 by 0 inside a `try` in a loop of 3 numbers and print each result or error.

## Read

`try`/`catch`/`throw` handle things that the data can cause, such as a division by zero that the caller asked for by mistake of the input. Only text is thrown. A bug of the program (an index outside an array) is not an exception: the program stops with `panic`. For a failure that the caller is expected to handle, prefer a `Result` (lesson 2.10). `true` and `false` are the values of a `bool`, and `jout` prints them as words.

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `try` | start of error handling | used in the Show part |
| `catch` | handle the error of `try` | used in the Show part |
| `throw` | raise an error | used in the Show part |
| `true` | the value yes | used in the Show part |
| `false` | the value no | used in the Show part |

## Show

```jex
fn divide(int a, int b) {
    if b == 0 { throw "division by zero"; }
    return a / b;
}

void main() {
    try {
        jout << divide(10, 2) << "\n";
        jout << divide(1, 0) << "\n";
    } catch (e) {
        jout << "error: " << e << "\n";
    }
    bool yes = true;
    bool no = false;
    jout << yes << " " << no << " " << (1 < 2) << " " << (2 < 1) << "\n";
}
```

Run it: `jexcmp 42-words-errors.jex -o prog && ./prog`. The output is:

```text
5
error: division by zero
true false true false
```

`divide(10, 2)` is 5. `divide(1, 0)` throws before it gives a value, so the program jumps to `catch` and prints the text. The four truth values: `true`, `false`, `1 < 2` is true, `2 < 1` is false.
