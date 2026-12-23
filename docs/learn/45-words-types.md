# 3.7 Reserved words: the types

For: someone new to the language. Subject: the reserved words. Assumes: lesson 1.3.
Next: [46-words-builtin](46-words-builtin.md)

## Teach

1. Save the program as `sizes.jex`.
2. Write down the size in bytes that you expect for each type: 8 bits is 1 byte.
3. Run it and compare line by line.
4. Say which types hold negative numbers.

**Exercise:** Print `sizeof(String)` and say why it is not the length of a text.

## Read

A type word is a name for a size and a meaning. The whole numbers are `i8 i16 int(i32) i64` with a sign and `u8 u16 u32 u64` without; `float` (4 bytes) and `double` (8) have a fraction; `bool` and `char` are one byte; `void` is no value; `String` is text that grows; `str` is text in a program that has no runtime. The SIMD and vector types (`f32x4`, `vec3`, `mat4` ...) need `#import <simd>` or `#import <math>` and are not run here. The old names `flt`, `f32`, `f64` still work.

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `int` | 32-bit whole number | size printed in the Show part |
| `i64` | 64-bit whole number | size printed in the Show part |
| `i32` | 32-bit whole number | the same as `int` |
| `i16` | 16-bit whole number | size printed in the Show part |
| `i8` | 8-bit whole number | size printed in the Show part |
| `u8` | unsigned 8-bit | size printed in the Show part |
| `u16` | unsigned 16-bit | size printed in the Show part |
| `u32` | unsigned 32-bit | size printed in the Show part |
| `u64` | unsigned 64-bit | size printed in the Show part |
| `double` | 64-bit float | size printed in the Show part |
| `float` | 32-bit float | size printed in the Show part |
| `flt` | old name of `float` | old name of `float` |
| `f32` | old name of `float` (deprecated) | old name of `float` (deprecated) |
| `f64` | old name of `double` (deprecated) | old name of `double` (deprecated) |
| `bool` | true or false | size printed in the Show part |
| `char` | one byte of text | size printed in the Show part |
| `void` | no value | used as the result type of every function without a result |
| `str` | text in a program that has no runtime | a type word (SIMD and vector types need `#import <simd>` or `#import <math>`; not run here) |
| `String` | text that can grow | used in lessons 1.1 to 1.7 |
| `f32x4` | 4 floats in one SIMD register | a type word (SIMD and vector types need `#import <simd>` or `#import <math>`; not run here) |
| `f64x2` | 2 doubles in one SIMD register | a type word (SIMD and vector types need `#import <simd>` or `#import <math>`; not run here) |
| `i32x4` | 4 ints in one SIMD register | a type word (SIMD and vector types need `#import <simd>` or `#import <math>`; not run here) |
| `i64x2` | 2 i64 in one SIMD register | a type word (SIMD and vector types need `#import <simd>` or `#import <math>`; not run here) |
| `i8x16` | 16 bytes in one SIMD register | a type word (SIMD and vector types need `#import <simd>` or `#import <math>`; not run here) |
| `vec2` | 2 floats | a type word (SIMD and vector types need `#import <simd>` or `#import <math>`; not run here) |
| `vec3` | 3 floats | a type word (SIMD and vector types need `#import <simd>` or `#import <math>`; not run here) |
| `vec4` | 4 floats | a type word (SIMD and vector types need `#import <simd>` or `#import <math>`; not run here) |
| `mat3` | 3x3 matrix | a type word (SIMD and vector types need `#import <simd>` or `#import <math>`; not run here) |
| `mat4` | 4x4 matrix | a type word (SIMD and vector types need `#import <simd>` or `#import <math>`; not run here) |

## Show

```jex
void main() {
    jout << sizeof(i8) << " " << sizeof(i16) << " " << sizeof(int) << " " << sizeof(i64) << "\n";
    jout << sizeof(u8) << " " << sizeof(u16) << " " << sizeof(u32) << " " << sizeof(u64) << "\n";
    jout << sizeof(float) << " " << sizeof(double) << " " << sizeof(bool) << " " << sizeof(char) << "\n";
}
```

Run it: `jexcmp 45-words-types.jex -o prog && ./prog`. The output is:

```text
1 2 4 8
1 2 4 8
4 8 1 1
```

The signed whole numbers are 1, 2, 4, 8 bytes; the unsigned are the same; `float` is 4 and `double` 8; `bool` and `char` are 1 each.
