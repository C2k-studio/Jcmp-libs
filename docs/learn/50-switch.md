# 2.3 Choosing by value: switch

For: someone new to the language. Subject: Language. Assumes: lesson 22.
Next: [51-functions](51-functions.md)

## Teach

1. Save the program as `switch.jex`.
2. Read `apply`: each branch is `Value:` then a statement or a block `{ }`; `_:` is all the others.
3. Read `word`: one branch can have several values, `1, 2, 3:`.
4. Work out the six outputs, then run.

**Exercise:** Add a branch `4, 5:` that returns `medium` and test `word(5)`.

## Read

`switch x { ... }` chooses a branch by the value of `x`. There is no fall-through: only the chosen branch runs, and no `break` is needed. `_` is the branch for every other value. A branch may list several values (`1, 2, 3:`). On an enum, a `switch` that misses a member and has no `_` gets a warning (`-Wswitch`), so adding a member to the enum shows you every place that must be changed. (The C words `case` and `default` are reserved but do not work as statements in this compiler: see chapter 3.1.)

## Show

```jex
enum class Kind { Num, Plus, Minus };

int apply(Kind k, int a, int b) {
    int r = 0;
    switch k {
        Kind::Plus: r = a + b;
        Kind::Minus: { r = a - b; r += 0; }
        _: r = -1;
    }
    return r;
}

String word(int n) {
    switch n {
        1, 2, 3: return "small";
        10: return "ten";
        _: return "other";
    }
    return "";
}

void main() {
    jout << apply(Kind::Plus, 3, 4) << " " << apply(Kind::Minus, 9, 4) << " " << apply(Kind::Num, 1, 1) << "\n";
    jout << word(2) << " " << word(10) << " " << word(7) << "\n";
}
```

Run it: `jexcmp 50-switch.jex -o prog && ./prog`. The output is:

```text
7 5 -1
small ten other
```

`Plus` gives 3 + 4 = 7; `Minus` gives 9 - 4 = 5; `Num` has no branch, so `_` gives -1. For the numbers: 2 is in `1, 2, 3`, so `small`; 10 is `ten`; 7 is `other`.
