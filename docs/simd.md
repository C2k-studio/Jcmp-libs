# `<simd>` — vectors of 2 or 4 numbers in one register (NEON)

Version 0.10.0 · source: [`libs/simd.j`](../libs/simd.j) · license MPL-2.0

## Install and use

```
jex install simd        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove simd         # take it away
```

In your program:

```
#import <simd>
```

Build: `jexcmp program.jex -o program`

Several numbers are worked on by one instruction. The lanes are named x y z w.

## About (the header of the library)

```
simd: vectors of 2 or 4 numbers that live in one 128-bit register.   #import <simd>

f64x2 v = {1.0, 2.0};       v.x  v.y                      two doubles
i64x2 n = {1, 2};           n.x  n.y                      two 64-bit whole numbers
f32x4 f = {1.0, 2.0, 3.0, 4.0};   f.x f.y f.z f.w         four floats
i32x4 m = {1, 2, 3, 4};     m.x m.y m.z m.w               four 32-bit whole numbers
i8x16 b = i8x16::load(p, 0);   b.dot(c)                    sixteen bytes; the dot product into four i32 lanes (SDOT)

The lanes are named x y z w as in vec3. Steps S1-S3 of docs/syntax-design.md 59: the types, the operators, the loads and
stores of arrays (f64x2::load(a, i), v.store(a, i)).
```

## Example

File `examples/simd.jex`; build and run it:

```
jexcmp examples/simd.jex -o simd && ./simd
```

```jex
#import <stdlib>
#import <simd>
void main() {
    f64x2 a = {1.0, 2.0};
    f64x2 b = {10.0, 20.0};
    f64x2 c = a + b * a;                 // both lanes at once: (1 + 10 * 1, 2 + 20 * 2)
    cout << c.x << " " << c.y << "\n";
    double data[4];
    data[0] = 1.0; data[1] = 2.0; data[2] = 3.0; data[3] = 4.0;
    f64x2 first = f64x2::load(@data, 0);  // two numbers from the array, starting at index 0
    f64x2 second = f64x2::load(@data, 2);
    f64x2 sum = first + second;
    cout << sum.x << " " << sum.y << "\n";
}
```

What it prints:

```
11.000000 42.000000
4.000000 6.000000
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `f64x2`

| field | type | what it is |
|---|---|---|
| `x` | `double` |  |
| `y` | `double` |  |

| call | gives | what it does |
|---|---|---|
| `f64x2::load(double^ p, i64 i)` | `f64x2` | two doubles from the array `p` starting at index i |
| `x.store(double^ p, i64 i)` | `void` | write the two lanes to an array |
| `x.sum()` | `double` | x + y |
| `x.min()` | `double` | the smaller lane |
| `x.max()` | `double` | the bigger lane |

### struct `i64x2`

| field | type | what it is |
|---|---|---|
| `x` | `i64` |  |
| `y` | `i64` |  |

| call | gives | what it does |
|---|---|---|
| `i64x2::load(i64^ p, i64 i)` | `i64x2` | two whole numbers from an array |
| `x.store(i64^ p, i64 i)` | `void` | write to an array |
| `x.sum()` | `i64` | x + y |
| `x.min()` | `i64` | the smaller lane |
| `x.max()` | `i64` | the bigger lane |

### struct `f32x4`

| field | type | what it is |
|---|---|---|
| `x` | `float` |  |
| `y` | `float` |  |
| `z` | `float` |  |
| `w` | `float` |  |

| call | gives | what it does |
|---|---|---|
| `f32x4::load(float^ p, i64 i)` | `f32x4` | four floats from an array |
| `x.store(float^ p, i64 i)` | `void` | write to an array |
| `x.sum()` | `float` | the sum of the four |
| `x.min()` | `float` | the smallest |
| `x.max()` | `float` | the biggest |

### struct `i32x4`

| field | type | what it is |
|---|---|---|
| `x` | `i32` |  |
| `y` | `i32` |  |
| `z` | `i32` |  |
| `w` | `i32` |  |

| call | gives | what it does |
|---|---|---|
| `i32x4::load(i32^ p, i64 i)` | `i32x4` | four 32-bit numbers from an array |
| `x.store(i32^ p, i64 i)` | `void` | write to an array |
| `x.sum()` | `i32` | the sum of the four |
| `x.min()` | `i32` | the smallest |
| `x.max()` | `i32` | the biggest |

### struct `i8x16`

sixteen bytes in one register (i8x16): the loads and stores are one 16-byte instruction; + and - work lane by lane (wrapping); a.dot(b) is the int8 dot product of the Cortex-A76 (SDOT): every 32-bit lane of the result is the sum of four products of bytes, the four lanes 0-3, 4-7, 8-11, 12-15. It is what a quantised matrix product needs: 16 multiply-adds in one instruction. Index of load/store counts bytes (the array is an i8 or char array).

| field | type | what it is |
|---|---|---|
| `l0` | `i8` |  |
| `l8` | `i8` |  |

| call | gives | what it does |
|---|---|---|
| `i8x16::load(i8^ p, i64 i)` | `i8x16` |  |
| `x.store(i8^ p, i64 i)` | `void` |  |
| `x.dot(i8x16 o)` | `i32x4` | the meaning of dot (the compiler makes SDOT of it on aarch64) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
