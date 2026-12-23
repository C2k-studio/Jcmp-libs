# 4.6 A value that may be missing: Option

For: someone new to the language. Subject: Language. Assumes: lesson 20.
Next: [22-data-enums](22-data-enums.md)

## Teach

1. Save the program as `option.jex`.
2. `index_of` returns `Some(position)` when it finds the number and `None` when it does not.
3. Call `is_some()` or `is_none()` to ask, `unwrap()` to take the value, `or(x)` to take the value or `x`.
4. Run it and say what `unwrap()` would do on `missing` (it throws: do not call it before you ask).

**Exercise:** Write `last_even(int[] a)` that returns an `Option<int>` and test it on an empty array.

## Read

Many languages use a special value (-1, null) for "nothing", and a program forgets to look for it. `Option<T>` makes "maybe nothing" a different type from `T`, so you must open it before you use the value. `None` carries no error: it only says there is no value (use `Result` when you want to say why). `or(fallback)` is the short way to give a default.

## Show

```jex
#import <stdlib>

Option<int> index_of(int[] a, int want) {
    for i in 0..a.len {
        if a[i] == want { return Option<int>::Some(i); }
    }
    return Option<int>::None;
}

void main() {
    int[] a = arr(4);
    a.push(5);
    a.push(8);
    a.push(13);
    Option<int> found = index_of(a, 8);
    Option<int> missing = index_of(a, 99);
    jout << found.is_some() << " " << found.unwrap() << "\n";
    jout << missing.is_none() << " " << missing.or(0 - 1) << "\n";
    a.free();
}
```

Run it: `jexcmp 21-option.jex -o prog && ./prog`. The output is:

```text
true 1
true -1
```

The number 8 is at position 1, so `is_some()` is true and `unwrap()` gives 1. The number 99 is not there, so `is_none()` is true and `or(0 - 1)` gives -1.
