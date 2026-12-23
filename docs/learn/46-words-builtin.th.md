# 3.8 คำสงวน: ชื่อที่มีในตัว

สำหรับ: ผู้เริ่มต้นกับภาษานี้ หัวข้อ: คำสงวน ต้องมีมาก่อน: บทที่ 1.3
ต่อไป: [47-words-directives](47-words-directives.th.md)

## Teach (สอน)

1. บันทึกโปรแกรมเป็น `builtin.jex` `alloc`, `Dir` และ `Env` ต้อง `#import <stdlib>` และ `using stdlib;`
2. `alloc(16)` ขอ 16 ไบต์ `stg(7)` แปลงเลขเป็นข้อความ `free` คืนไบต์
3. `Dir::exists(".")` ถามว่ามีโฟลเดอร์หรือไม่ `Env::args()` คือรายการอาร์กิวเมนต์ (ตัวแรกคือโปรแกรม)
4. รันโดยไม่มีอาร์กิวเมนต์: `Env::args().len` คือ 1

**แบบฝึกหัด:** รันด้วยสองอาร์กิวเมนต์แล้วบอกว่าเลขตัวที่สองคืออะไร

## Read (อ่าน)

ชื่อเหล่านี้มีอยู่แล้วตั้งแต่เริ่ม `jout`, `jin`, `jerr` และ `nl` คือหน้าจอ แป้นพิมพ์ ช่องแสดงข้อผิดพลาด และขึ้นบรรทัดใหม่ `stg` แปลงเลขเป็นข้อความ `arr`, `alloc` และ `free` สร้างและคืนหน่วยความจำ `Fs`, `Dir`, `Env`, `Sys`, `Mem`, `Reg`, `Syscall`, `Bit`, `Cpu`, `Atomic`, `Cache` และ `Pool` คือกลุ่มฟังก์ชัน (ชื่อ `::` ฟังก์ชัน): ไฟล์ โฟลเดอร์ สภาพแวดล้อม ระบบ คำเกี่ยวกับหน่วยความจำ รีจิสเตอร์ บิต CPU การดำเนินการ atomic แคช pool อย่าใช้เป็นชื่อของคุณเอง: ตัวแปรชื่อ `Dir` จะบังฟังก์ชันโฟลเดอร์

(ตารางคือรายการจากคอมไพเลอร์ คำอธิบายเป็นภาษาอังกฤษตามต้นฉบับ)

| word | what it means (from the compiler's list) | state in jexcmp 1.2.49.12 |
|---|---|---|
| `jout` | print | used in the Show part |
| `jin` | read | used in lesson 1.5 |
| `jerr` | print to the error output | used in lesson 1.7 |
| `nl` | a new line | used in the Show part |
| `stg` | a number as text | used in the Show part |
| `arr` | make a growing array | used in the Show part |
| `alloc` | get memory | used in the Show part |
| `free` | give memory back | used in the Show part |
| `Mem` | memory words (barriers, copy) | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Fs` | files | used in lesson 6.2 (files) |
| `Dir` | folders | used in the Show part |
| `Env` | environment and arguments | used in the Show part |
| `Sys` | system calls and the machine | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Reg` | registers | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Syscall` | a system call | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Bit` | bit words (count, scan, rotate) | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Cpu` | words of the CPU (wait, isb, counter, irq) | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Atomic` | atomic operations | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Cache` | cache words | built-in name (see LANGUAGE.md; not run in this chapter) |
| `Pool` | a pool of objects | built-in name (see LANGUAGE.md; not run in this chapter) |

## Show (ดู)

```jex
#import <stdlib>
using stdlib;

void main() {
    int^ p = (int^)alloc(16);
    p[0] = 7;
    String s = stg(p[0]);
    jout << s << nl;
    free(p);
    jout << Dir::exists(".") << " " << Env::args().len << nl;
}
```

รัน: `jexcmp 46-words-builtin.jex -o prog && ./prog` ผลลัพธ์คือ:

```text
7
true 1
```

`stg(7)` คือข้อความ `7` โฟลเดอร์ `.` มีอยู่จึง `true` และโปรแกรมมี 1 อาร์กิวเมนต์ (ตัวมันเอง)

(ฉบับภาษาอังกฤษ: [46-words-builtin.md](46-words-builtin.md) โปรแกรมและผลลัพธ์เหมือนกันทุกตัวอักษร)
