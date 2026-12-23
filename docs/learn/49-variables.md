# 2.1 Variables, constants, operators and alias

For: someone new to the language. Subject: Language. Assumes: lesson 2.
Next: [50-switch](50-switch.md)

## Teach

1. Save the program as `vars.jex`.
2. Work out each value by hand: `x` after `+= 2`, `++` and `xor= 1`; the `bits`; `c` and `d` after `int c, d = 5;`.
3. Find the three kinds of name for a value: a variable (`int x`), a constant (`#define MAX 100`) and a type name (`alias Count = i64;`).
4. Run it and compare.

**Exercise:** Write `alias Meters = double;` and a variable of that type.

## Read

A variable has a type before its name: `int x = 5;`. The compound forms `+=`, `-=`, `++`, `xor=` change it in place. Operators bind in this order, highest first: `* / %`, `+ -`, `<< >>`, `&`, `xor`, `|`, the comparisons, `&&`, `||`; the bit operators bind tighter than a comparison, so `a & 1 == 0` means `(a & 1) == 0`. `xor` is a word because `^` means pointer. Several names can share one declaration, and a name without a value takes the value of the next name that has one (so `int c, d = 5;` makes both 5: this differs from C). `#define MAX 100` is a constant by text substitution. `alias Count = i64;` gives another name to a type, so that the program says what the number means.

## Show

```jex
alias Count = i64;
#define MAX 100

void main() {
    int x = 5;
    x += 2;
    x++;
    x xor= 1;
    bool ok = x > 3 && x < 100;
    int bits = (x << 2) | 0xFF;
    char letter = 'A';
    int a = 1, b = 2;
    int c, d = 5;
    Count big = 5000000000;
    jout << x << " " << ok << " " << bits << " " << letter << " " << (a + b) << " " << c << " " << d << " " << MAX << " " << big << "\n";
}
```

Run it: `jexcmp 49-variables.jex -o prog && ./prog`. The output is:

```text
9 true 255 A 3 5 5 100 5000000000
```

`x` goes 5, 7, 8 and 8 xor 1 = 9; `ok` is true; `bits` is `(9 << 2) | 0xFF` = 36 | 255 = 255; `a + b` is 3; `c` and `d` are both 5; `MAX` is 100; `Count` holds 5000000000, which does not fit an `int` but fits an `i64`.
