# 3.5 Reserved words: functions and operators

For: someone new to the language. Subject: the reserved words. Assumes: lesson 1.3.
Next: [44-words-lowlevel](44-words-lowlevel.md)

## Teach

1. Save the program as `funcs.jex`.
2. `fn` gives an `int`, `fnv` gives nothing, `fnf` a `float`, `fnd` a `double`; `=>` makes a function of one expression.
3. `self` is the value that a method works on.
4. Work out `5 xor 3`, `1 shl 4`, `256 shr 2` in bits, then run.

**Exercise:** Write `fn cube(int a) => a * a * a;` and print `cube(3)`.

## Read

The words `fn`, `fnv`, `fnf` and `fnd` start a function and say its result type in one word: a whole number (the usual one, `int`), nothing, a `float`, a `double`. `self` names the object inside a method. `xor`, `shl` and `shr` are the bit operators written as words: there is no `^` for xor, because `^` is the pointer. `5 xor 3` is `101` against `011` = `110` = 6; `1 shl 4` moves the bit four places = 16; `256 shr 2` = 64. `test` is reserved, and this compiler does not accept a `test` block yet.

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `fn` | function that returns `int` | used in the Show part |
| `fnv` | function that returns nothing | used in the Show part |
| `fnf` | function that returns `float` | used in the Show part |
| `fnd` | function that returns `double` | used in the Show part |
| `self` | the object of a method | used in the Show part |
| `test` | a test block | not accepted at the top of a file (it says: a type was expected, but found 'test') |
| `xor` | bit xor (the owner's word; there is no `^` for it) | used in the Show part |
| `shl` | shift left | used in the Show part |
| `shr` | shift right | used in the Show part |

## Show

```jex
struct S {
    int v;
    fn get(self) { return self.v; }
}

fn sq(int a) => a * a;
fnf half(float x) { return x / 2.0; }
fnd third(double x) { return x / 3.0; }
fnv hi() { jout << "hi\n"; }

void main() {
    hi();
    S s = {7};
    jout << sq(5) << " " << s.get() << " " << (5 xor 3) << " " << (1 shl 4) << " " << (256 shr 2) << "\n";
    jout << half(5.0) << " " << third(1.0) << "\n";
}
```

Run it: `jexcmp 43-words-functions.jex -o prog && ./prog`. The output is:

```text
hi
25 7 6 16 64
2.500000 0.333333
```

`hi()` prints `hi`. `sq(5)` is 25, `s.get()` is 7, then 6, 16 and 64. `half(5.0)` is 2.5 and `third(1.0)` is 0.333333 (six decimals).
