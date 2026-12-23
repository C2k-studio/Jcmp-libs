# 2.10 Errors you can handle: Result

For: someone new to the language. Subject: Language. Assumes: lesson 5.
Next: [21-option](21-option.md)

## Teach

1. Save the program of the Show part as `errors.jex`; it needs `#import <stdlib>` for `Result`.
2. Read `parse`: it returns a `Result<int, Error>`: either `Ok(number)` or `Err(error)`.
3. Read `add`: `parse(a)?` gives the number when it is `Ok`, and when it is `Err` the function returns that error at once.
4. Run it and match each output line with the call that made it.

**Exercise:** Make `parse` refuse a text longer than 3 letters with the message `too long`, and call `add("1234", "1")`.

## Read

A function that can fail should say so in its type, so that the caller cannot forget. `Result<T, E>` holds either the value (`Ok`) or an error (`Err`); `Error` is the usual error with a `kind` and a `message`. The `?` after a call is the short way to pass an error up: it gives the value, or leaves the function with the same error (and frees what the function owned on the way out). A `Result` that you keep in a variable is opened with `switch`, which makes you handle both cases. Use `Result` when the caller is expected to handle the failure, and `try`/`catch` only where throwing is really better.

## Show

```jex
#import <stdlib>

Result<int, Error> parse(String s) {
    if s.len == 0 { return Result<int, Error>::Err(Error::make(ErrorKind::Invalid, "empty text")); }
    return Result<int, Error>::Ok(s.to_int());
}

Result<int, Error> add(String a, String b) {
    int x = parse(a)?;
    int y = parse(b)?;
    return Result<int, Error>::Ok(x + y);
}

void show(Result<int, Error> r) {
    switch r {
        Result::Ok(v): { jout << "ok " << v << "\n"; }
        Result::Err(e): { jout << "error: " << e.message << "\n"; }
    }
}

void main() {
    show(add("20", "22"));
    show(add("20", ""));
    show(add("", "22"));
}
```

Run it: `jexcmp 20-errors-result.jex -o prog && ./prog`. The output is:

```text
ok 42
error: empty text
error: empty text
```

`add("20", "22")` is `Ok(42)`. In the second call the second text is empty, so `parse` gives `Err`, the `?` leaves `add` and `show` prints the message. In the third the first text is empty: the error comes out at the first `?` and the second `parse` is never run.
