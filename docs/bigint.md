# `<bigint>` — whole numbers of any length (0 and up): add, subtract, multiply, divide by a small number

Version 0.1.2 · source: [`libs/bigint.j`](../libs/bigint.j) · license MPL-2.0

## Install and use

```
jex install bigint        # fetch it (once)
jex list            # every library; a * marks the ones installed
jex remove bigint         # take it away
```

In your program:

```
#import <bigint>
```

Build: `jexcmp program.jex -o program`

## Guide

**Whole numbers of any length (0 and up)**

```
BigInt f = BigInt::from(1);
for i in 1..31 { BigInt n = BigInt::from(i); BigInt g = f.mul(@n); f = g; }
jout << f.text() << "\n";                         // 265252859812191058636308480000000
```
`parse`, `add`, `sub` (0 when the answer would be below 0), `mul`, `div_small(d, @rest)`, `compare`, `digits`.

## About (the header of the library)

```
bigint 0.1.1 -- whole numbers of any length (0 and up): add, subtract, multiply, divide by a small number.   #import <bigint>   (license: MPL-2.0)
using BigInt;   // the short form: then write the calls without BigInt::   (the full form BigInt::name(...) always works)
BigInt a = BigInt::parse("123456789012345678901234567890");
BigInt b = BigInt::from(42);
BigInt c = a.add(@b);   BigInt d = a.mul(@b);   BigInt e = a.sub(@b);          // sub: b must not be larger than a (then the answer is 0)
i64 rest = 0;  BigInt q = a.div_small(7, @rest);                            // divide by 1 .. 1000000000
a.compare(@b)  (-1, 0, 1)    a.text()    a.digits()    a.is_zero()
Kept as groups of 9 digits, lowest first.
```

## Example

File `examples/bigint.jex`; build and run it:

```
jexcmp examples/bigint.jex -o bigint && ./bigint
```

```jex
// whole numbers of any length: 30 factorial does not fit in 64 bits
#import <stdlib>
#import <bigint>

fnv main() {
    BigInt f = BigInt::from(1);
    for i in 1..31 {
        BigInt n = BigInt::from(i);
        BigInt g = f.mul(@n);
        f = g;
    }
    jout << "30! = " << f.text() << "  (" << f.digits() << " digits)\n";
    BigInt a = BigInt::parse("123456789012345678901234567890");
    BigInt b = BigInt::parse("987654321098765432109876543210");
    BigInt s = a.add(@b);
    BigInt d = b.sub(@a);
    jout << "a + b = " << s.text() << "\n";
    jout << "b - a = " << d.text() << "\n";
    jout << "compare: " << a.compare(@b) << "\n";
    i64 rest = 0;
    BigInt q = a.div_small(97, @rest);
    jout << "a / 97 = " << q.text() << " rest " << rest << "\n";
}
```

What it prints:

```
30! = 265252859812191058636308480000000  (33 digits)
a + b = 1111111110111111111011111111100
b - a = 864197532086419753208641975320
compare: -1
a / 97 = 1272750402189130710322005854 rest 52
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `BigInt`

| field | type | what it is |
|---|---|---|
| `part` | `i64[]` |  |

| call | gives | what it does |
|---|---|---|
| `BigInt::zero()` | `BigInt` | the number 0 |
| `BigInt::from(i64 v)` | `BigInt` | a whole number (0 or more) as a BigInt |
| `BigInt::parse(String s)` | `BigInt` | a number from its digits |
| `x.trim()` | `void` | drop zeros in front (used inside) |
| `x.is_zero()` | `bool` | true when it is 0 |
| `x.compare(BigInt^ o)` | `i64` | -1, 0 or 1: smaller, equal or bigger |
| `x.add(BigInt^ o)` | `BigInt` | the sum |
| `x.sub(BigInt^ o)` | `BigInt` | the difference (0 when the answer would be below 0) |
| `x.mul(BigInt^ o)` | `BigInt` | the product |
| `x.div_small(i64 d, i64^ rest)` | `BigInt` | divide by a small number; the remainder is stored through `rest` |
| `x.text()` | `String` | the digits as a String |
| `x.digits()` | `i64` | how many digits it has |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
