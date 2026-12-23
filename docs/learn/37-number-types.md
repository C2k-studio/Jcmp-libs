# 1.6 All the number types and casts

For: someone new to the language. Subject: Language. Assumes: lesson 2.
Next: [38-printing](38-printing.md)

## Teach

1. Save the program as `types.jex`.
2. Work out each of the six numbers by hand before you run: `a + b` for two `i8` of 100; the same stored in an `i8`; a `u8` of 250 plus 10; `(u32)-1`; `(int)7.9`; `(int)` of an `i64` of three billion.
3. Run it and compare.
4. Say why a sum is not cut but a stored value is.

**Exercise:** Predict, then check: `u8 x = 0; x -= 1;`

## Read

A number type is a size and a sign: `i8`, `i16`, `int` (32 bits), `i64`, and the unsigned `u8`, `u16`, `u32`, `u64`; `float` and `double` have a fraction. Arithmetic is done at the full width of the register, and the result is cut to the size of the type only when it is **stored** or **cast**. So `i8 + i8` can be 200 in an `int`, but stored back into an `i8` it becomes -56 (200 - 256). The same wrap gives a `u8` of 250 + 10 the value 4 (260 - 256). Casts are written, never guessed: `(u32)-1` is the biggest 32-bit number, `(int)7.9` cuts the fraction (7, not 8), and `(int)` of 3000000000 keeps only the low 32 bits (3000000000 - 4294967296 = -1294967296). Pick the smallest type that is safe, and `i64` for sizes and counts that may be big.

## Show

```jex
void main() {
    i8 a = 100;
    i8 b = 100;
    int sum = a + b;
    i8 small = a + b;
    u8 c = 250;
    c += 10;
    int n = -1;
    u32 back = (u32)n;
    double d = 7.9;
    int cut = (int)d;
    i64 big = 3000000000;
    int wrapped = (int)big;
    jout << sum << " " << small << " " << c << " " << back << " " << cut << " " << wrapped << "\n";
}
```

Run it: `jexcmp 37-number-types.jex -o prog && ./prog`. The output is:

```text
200 -56 4 4294967295 7 -1294967296
```

The six numbers: 200 (the sum, not cut), -56 (cut when stored in an `i8`), 4 (260 stored in a `u8`), 4294967295 (`(u32)-1`), 7 (`(int)7.9`), -1294967296 (`(int)` of three billion).
