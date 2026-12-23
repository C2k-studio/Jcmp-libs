# 3.1 Reserved words: control

For: someone new to the language. Subject: the reserved words. Assumes: lesson 1.3.
Next: [40-words-declaration](40-words-declaration.md)

## Teach

1. Save the program of the Show part as `control.jex`.
2. Find each of the words `loop`, `continue`, `break`, `for`, `in`, `while`, `if`, `else`, `switch`, `return` in it and say what it does.
3. Work out the three numbers by hand: the sum of the loop that skips 2 and stops after 5; the sum of 0, 1, 2; the countdown from 3.
4. Run it and compare.

**Exercise:** Make the loop leave at 4 instead of 6 and say the new total before you run.

## Read

These words say what the program does next: choose (`if`, `else`, `switch`), repeat (`while`, `for ... in`, `loop`), leave (`return`, `break`, `continue`). `loop` is an endless loop: you leave it yourself with `break`. `for k in 0..3` counts 0, 1, 2 (the end is left out). A `switch` on an enum has one branch for each member `Name:` and `_:` for all the others. Three words of the list are reserved but this compiler does not accept them in a statement: `case`, `default` and `goto`; the table says what it answered when I tried each one.

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `if` | condition | used in the Show part |
| `else` | the other branch of `if` | used in the Show part |
| `while` | loop while a condition is true | used in the Show part |
| `for` | counting loop, `for i in 0..n` | used in the Show part |
| `in` | part of `for x in ...` | used in the Show part |
| `return` | leave a function with a value | used in the Show part |
| `break` | leave a loop | used in the Show part |
| `continue` | next turn of a loop | used in the Show part |
| `switch` | choose by a value | used in the Show part |
| `case` | one choice of `switch` | this compiler (1.2.49.12) does not accept `case 1:` (it says: a constant was expected); the `switch` of Jex chooses with `Name:` and `_:` |
| `default` | the other choice of `switch` | not accepted as `default:` (it says: unknown type 'default'); the other choice of a `switch` is `_:` |
| `loop` | an endless loop | used in the Show part |
| `goto` | jump to a label | not accepted (it says: unknown name 'goto') |

## Show

```jex
enum class Op { Add, Sub };

int apply(Op o, int a, int b) {
    switch o {
        Op::Add: return a + b;
        Op::Sub: return a - b;
    }
    return 0;
}

void main() {
    int total = 0;
    int i = 0;
    loop {
        i += 1;
        if i == 2 { continue; }
        if i > 5 { break; }
        total += i;
    }
    for k in 0..3 { total += k; }
    int w = 3;
    while w > 0 { w -= 1; }
    if total > 10 { jout << "big "; } else { jout << "small "; }
    jout << total << " " << w << " " << apply(Op::Sub, 9, 4) << "\n";
}
```

Run it: `jexcmp 39-words-control.jex -o prog && ./prog`. The output is:

```text
big 16 0 5
```

The loop adds 1, 3, 4, 5 (it skips 2 with `continue` and leaves at 6 with `break`): 13. The `for` adds 0 + 1 + 2 = 3: 16 in all. 16 is more than 10, so the `if` prints `big`. The `while` counts 3 down to 0. `apply(Op::Sub, 9, 4)` is 5.
