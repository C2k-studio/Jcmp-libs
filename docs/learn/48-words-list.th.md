# 3.10 คำที่ห้ามใช้เป็นชื่อ

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: คำสงวน ต้องมีมาก่อน: บทที่ 1.3
ต่อไป: บท Part 4 และ Part 5 (ข้อมูลและโครงสร้าง) หรือหน้าของแต่ละไลบรารี (`docs/NAME.md`)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `names.jex`
2. อ่านตารางในส่วน Read: มันรวมทุกคำสงวนของสี่กลุ่ม (107 คำ)
3. ตรวจว่าไม่มีชื่อในโปรแกรมอยู่ในตาราง: `loop_count`, `total_size`, `name_text`
4. เลือกชื่อสามชื่อจากโปรแกรมของคุณแล้วค้นหา

**แบบฝึกหัด:** หาคำ `test`, `view`, `new` ในตารางแล้วอ่านว่าคอมไพเลอร์พูดอะไรเกี่ยวกับมัน

## Read (อ่าน)

ภาษาสงวนไว้ 107 คำใน 4 กลุ่ม: คำของภาษา (58), ชนิด (29), ชื่อที่มีในตัว (20) และบรรทัดที่ขึ้นต้นด้วย `#` (10) รายการสร้างจากสิ่งที่คอมไพเลอร์เองพิมพ์ (`jexcmp -words`) จึงไม่ล้าสมัย กฎคือ: **อย่าใช้คำใดคำหนึ่งเป็นชื่อตัวแปร ฟังก์ชัน หรือ struct** ส่วนสิ่งที่คอมไพเลอร์ทำวันนี้เป็นอีกเรื่อง และผมลองแล้ว: โปรแกรมที่มี `int WORD = 1;` และ `jout << WORD;` สำหรับแต่ละคำ คอมไพล์และรันได้ทุกคำยกเว้น `sizeof` (ใน jexcmp 1.2.49.12) คอมไพเลอร์จึงรับหลายคำเป็นชื่อ แต่มาตรฐานบอกว่าสงวน คอมไพเลอร์รุ่นหลังอาจปฏิเสธ และโปรแกรมที่ใช้มันอ่านยาก: ทำตามกฎ ชื่อที่ดีมีสองคำ: `loop_count` ไม่ใช่ `loop`

(ตารางคือรายการจากคอมไพเลอร์ คำอธิบายเป็นภาษาอังกฤษตามต้นฉบับ)

| group | word | tried as a variable name |
|---|---|---|
| words of the language | `pool` | accepted |
| words of the language | `if` | accepted |
| words of the language | `else` | accepted |
| words of the language | `while` | accepted |
| words of the language | `for` | accepted |
| words of the language | `in` | accepted |
| words of the language | `return` | accepted |
| words of the language | `break` | accepted |
| words of the language | `continue` | accepted |
| words of the language | `switch` | accepted |
| words of the language | `case` | accepted |
| words of the language | `default` | accepted |
| words of the language | `struct` | accepted |
| words of the language | `enum` | accepted |
| words of the language | `class` | accepted |
| words of the language | `itf` | accepted |
| words of the language | `using` | accepted |
| words of the language | `module` | accepted |
| words of the language | `import` | accepted |
| words of the language | `defer` | accepted |
| words of the language | `try` | accepted |
| words of the language | `catch` | accepted |
| words of the language | `throw` | accepted |
| words of the language | `new` | accepted |
| words of the language | `delete` | accepted |
| words of the language | `true` | accepted |
| words of the language | `false` | accepted |
| words of the language | `null` | accepted |
| words of the language | `sizeof` | refused |
| words of the language | `export` | accepted |
| words of the language | `operator` | accepted |
| words of the language | `loop` | accepted |
| words of the language | `local` | accepted |
| words of the language | `fn` | accepted |
| words of the language | `fnv` | accepted |
| words of the language | `fnf` | accepted |
| words of the language | `fnd` | accepted |
| words of the language | `move` | accepted |
| words of the language | `view` | accepted |
| words of the language | `xor` | accepted |
| words of the language | `shl` | accepted |
| words of the language | `shr` | accepted |
| words of the language | `self` | accepted |
| words of the language | `test` | accepted |
| words of the language | `naked` | accepted |
| words of the language | `frame` | accepted |
| words of the language | `interrupt` | accepted |
| words of the language | `align` | accepted |
| words of the language | `abi` | accepted |
| words of the language | `device` | accepted |
| words of the language | `register` | accepted |
| words of the language | `clobber` | accepted |
| words of the language | `raw` | accepted |
| words of the language | `asm` | accepted |
| words of the language | `reg` | accepted |
| words of the language | `goto` | accepted |
| words of the language | `fnos` | accepted |
| words of the language | `packed` | accepted |
| types | `int` | accepted |
| types | `i64` | accepted |
| types | `i32` | accepted |
| types | `i16` | accepted |
| types | `i8` | accepted |
| types | `u8` | accepted |
| types | `u16` | accepted |
| types | `u32` | accepted |
| types | `u64` | accepted |
| types | `double` | accepted |
| types | `float` | accepted |
| types | `flt` | accepted |
| types | `f32` | accepted |
| types | `f64` | accepted |
| types | `bool` | accepted |
| types | `char` | accepted |
| types | `void` | accepted |
| types | `str` | accepted |
| types | `String` | accepted |
| types | `f32x4` | accepted |
| types | `f64x2` | accepted |
| types | `i32x4` | accepted |
| types | `i64x2` | accepted |
| types | `i8x16` | accepted |
| types | `vec2` | accepted |
| types | `vec3` | accepted |
| types | `vec4` | accepted |
| types | `mat3` | accepted |
| types | `mat4` | accepted |
| built-in names | `jout` | accepted |
| built-in names | `jin` | accepted |
| built-in names | `jerr` | accepted |
| built-in names | `nl` | accepted |
| built-in names | `stg` | accepted |
| built-in names | `arr` | accepted |
| built-in names | `alloc` | accepted |
| built-in names | `free` | accepted |
| built-in names | `Mem` | accepted |
| built-in names | `Fs` | accepted |
| built-in names | `Dir` | accepted |
| built-in names | `Env` | accepted |
| built-in names | `Sys` | accepted |
| built-in names | `Reg` | accepted |
| built-in names | `Syscall` | accepted |
| built-in names | `Bit` | accepted |
| built-in names | `Cpu` | accepted |
| built-in names | `Atomic` | accepted |
| built-in names | `Cache` | accepted |
| built-in names | `Pool` | accepted |
| lines with # | `#import` | not tried (a line that begins with #) |
| lines with # | `#if` | not tried (a line that begins with #) |
| lines with # | `#reserve` | not tried (a line that begins with #) |
| lines with # | `#multitask` | not tried (a line that begins with #) |
| lines with # | `#multithread` | not tried (a line that begins with #) |
| lines with # | `#target` | not tried (a line that begins with #) |
| lines with # | `#start` | not tried (a line that begins with #) |
| lines with # | `#define` | not tried (a line that begins with #) |
| lines with # | `#!library` | not tried (a line that begins with #) |
| lines with # | `#!nostd` | not tried (a line that begins with #) |

## Show (ดู)

```jex
void main() {
    int loop_count = 3;
    int total_size = loop_count * 2;
    String name_text = "ok";
    jout << name_text << " " << total_size << "\n";
}
```

รัน: `jexcmp 48-words-list.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
ok 6
```

ทั้งสามชื่อประกอบด้วยสองคำและไม่มีในรายการ: โปรแกรมพิมพ์ `ok` และ 6 (3 * 2)

(ฉบับภาษาอังกฤษ: [48-words-list.md](48-words-list.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
