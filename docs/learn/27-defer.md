# Cleaning up for sure: defer

For: someone new to the language. Subject: Language. Assumes: lesson 5.
Next: the page of each library (`docs/NAME.md`), the headers of the libraries, and `docs/LIBRARY-STYLE.md`

## Teach

1. Save the program as `defer.jex`.
2. `defer statement;` runs when the block is left, whichever way it is left (the end, `return`, `break`, an error).
3. Call `work(2)` and `work(7)`: the function leaves by two different ways.
4. Say what each `n` is when the deferred line runs.

**Exercise:** Add a second `defer` that prints `bye` and say the order of the lines before you run it.

## Read

Closing a file, giving a lock back, freeing memory: the line that cleans up is easy to forget when a function has many exits. Write it right after the line that needs it, with `defer`, and it runs on every exit. Several `defer`s run in reverse order, and each one sees the variables as they are at the moment of leaving (not as they were when it was written). A deferred statement cannot `return`, nor `break` or `continue` a loop around it.

## Show

```jex
int work(int n) {
    defer jout << "leaving, n = " << n << "\n";
    n += 1;
    if n > 5 { return n * 10; }
    return n;
}

void main() {
    jout << work(2) << "\n";
    jout << work(7) << "\n";
}
```

Run it: `jexcmp 27-defer.jex -o prog && ./prog`. The output is:

```text
leaving, n = 3
3
leaving, n = 8
80
```

`work(2)`: `n` becomes 3, the function returns 3, and the deferred line prints `n = 3` before the caller prints the result. `work(7)`: `n` becomes 8, which is more than 5, so it returns 80 and the deferred line prints `n = 8`.
