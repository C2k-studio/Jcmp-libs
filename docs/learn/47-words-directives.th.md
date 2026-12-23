# 3.9 คำสงวน: บรรทัดที่ขึ้นต้นด้วย #

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: คำสงวน ต้องมีมาก่อน: บทที่ 1.3
ต่อไป: [48-words-list](48-words-list.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `config.jex`
2. `#define LIMIT 4` สร้างค่าคงที่ `#if LIMIT > 3` เก็บข้อความหนึ่งในสองส่วน อีกส่วนไม่ถูกอ่านเลย
3. บอกว่า `mode()` ตัวไหนถูกสร้างและโปรแกรมพิมพ์อะไร
4. เปลี่ยน `LIMIT` เป็น 2 แล้วบอกว่าอะไรเปลี่ยน

**แบบฝึกหัด:** เพิ่ม `#if DEBUG == 1` กับบรรทัดที่พิมพ์ `debug` แล้ว build ด้วย `jexcmp -d`

## Read (อ่าน)

บรรทัดที่ขึ้นต้นด้วย `#` เป็นของคอมไพเลอร์ ไม่ใช่ของโปรแกรม `#import` เอาไฟล์หรือไลบรารีเข้ามา `#define NAME value` ตั้งชื่อให้ค่าหรือข้อความ `#if ... #else ... #end` เก็บข้อความส่วนเดียวและไม่อ่านอีกส่วนเลย จึงมีโค้ดที่คอมไพล์ไม่ได้บนเครื่องนี้ได้ คอมไพเลอร์ยังรู้จัก `ARCH`, `VERSION`, `POINTER_BITS`, `BIG_ENDIAN` และ `DEBUG` ที่เหลือใช้กับการ build พิเศษ: `#reserve` (กันรีจิสเตอร์), `#multitask` และ `#multithread` (รันลูปเป็น task หรือเธรด), `#target` (บล็อกของเครื่อง), `#start` (ฟังก์ชันแรก), `#!library` (ไฟล์นี้สร้างไลบรารี), `#!nostd` (ไม่มี runtime)

(ตารางคือรายการจากคอมไพเลอร์ คำอธิบายเป็นภาษาอังกฤษตามต้นฉบับ)

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `#import` | take a file or a library | used in the lessons 1.4 and after |
| `#if` | compile only when a condition is true | used in the Show part (with `#else` and `#end`) |
| `#reserve` | keep registers for your own use | a special build (see LANGUAGE.md; not run here) |
| `#multitask` | run a loop as tasks | a special build (see LANGUAGE.md; not run here) |
| `#multithread` | run a loop on threads | a special build (see LANGUAGE.md; not run here) |
| `#target` | the block of a machine (the same as `fnos`) | a special build (see LANGUAGE.md; not run here) |
| `#start` | the function where the program starts | a special build (see LANGUAGE.md; not run here) |
| `#define` | a name for a value or a text | used in the Show part |
| `#!library` | this file makes a library | a special build (see LANGUAGE.md; not run here) |
| `#!nostd` | no runtime in this file | a special build (see LANGUAGE.md; not run here) |

## Show (ดู)

```jex
#define LIMIT 4

#if LIMIT > 3
fn mode() { return 1; }
#else
fn mode() { return 2; }
#end

void main() {
    jout << LIMIT << " " << mode() << "\n";
}
```

รัน: `jexcmp 47-words-directives.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
4 1
```

`LIMIT` คือ 4 ซึ่งมากกว่า 3 `mode()` ตัวแรก (1) จึงเป็นตัวที่มีอยู่ โปรแกรมพิมพ์ 4 และ 1

(ฉบับภาษาอังกฤษ: [47-words-directives.md](47-words-directives.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
