# 3.7 คำสงวน: ชนิดข้อมูล

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: คำสงวน ต้องมีมาก่อน: บทที่ 1.3
ต่อไป: [46-words-builtin](46-words-builtin.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `sizes.jex`
2. เขียนขนาดเป็นไบต์ที่คุณคาดไว้ของแต่ละชนิด: 8 บิตคือ 1 ไบต์
3. รันแล้วเทียบทีละบรรทัด
4. บอกว่าชนิดไหนเก็บเลขลบได้

**แบบฝึกหัด:** พิมพ์ `sizeof(String)` แล้วบอกว่าทำไมมันไม่ใช่ความยาวของข้อความ

## Read (อ่าน)

คำชนิดคือชื่อของขนาดและความหมาย จำนวนเต็มคือ `i8 i16 int(i32) i64` แบบมีเครื่องหมาย และ `u8 u16 u32 u64` แบบไม่มี `float` (4 ไบต์) และ `double` (8) มีเศษ `bool` และ `char` ยาวหนึ่งไบต์ `void` คือไม่มีค่า `String` คือข้อความที่ขยายได้ `str` คือข้อความในโปรแกรมที่ไม่มี runtime ชนิด SIMD และเวกเตอร์ (`f32x4`, `vec3`, `mat4` ...) ต้อง `#import <simd>` หรือ `#import <math>` และไม่รันที่นี่ ชื่อเก่า `flt`, `f32`, `f64` ยังใช้ได้

(ตารางคือรายการจากคอมไพเลอร์ คำอธิบายเป็นภาษาอังกฤษตามต้นฉบับ)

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

## Show (ดู)

```jex
void main() {
    jout << sizeof(i8) << " " << sizeof(i16) << " " << sizeof(int) << " " << sizeof(i64) << "\n";
    jout << sizeof(u8) << " " << sizeof(u16) << " " << sizeof(u32) << " " << sizeof(u64) << "\n";
    jout << sizeof(float) << " " << sizeof(double) << " " << sizeof(bool) << " " << sizeof(char) << "\n";
}
```

รัน: `jexcmp 45-words-types.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
1 2 4 8
1 2 4 8
4 8 1 1
```

จำนวนเต็มแบบมีเครื่องหมายยาว 1, 2, 4, 8 ไบต์ แบบไม่มีเครื่องหมายเหมือนกัน `float` คือ 4 และ `double` 8 `bool` และ `char` ตัวละ 1

(ฉบับภาษาอังกฤษ: [45-words-types.md](45-words-types.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
